"""GDN render service, a tiny web app for Render.com (or any Python host).


Run locally (from the repo root):  python server/server.py   -> http://localhost:8000/
On Render:                          gunicorn server.server:app
"""
import os
import threading
import time
from collections import defaultdict, deque
from pathlib import Path

from flask import Flask, Response, abort, g, jsonify, request
from werkzeug.middleware.proxy_fix import ProxyFix

from gdn.starhost import (StarError, StarTimeout, app_meta, app_page_count,
                          esp_endpoint)
from gdn.starhost.forked import run_star_app_forked
from gdn.starhost.http_client import DIRECT_SUFFIXES
from gdn.scene import SceneError, render_scene

# This file is at <repo>/server/server.py, so the apps live one level up.
ROOT = Path(__file__).resolve().parent.parent
APPS = ROOT / "apps"

app = Flask(__name__)

# Two proxies sit in front of us on Render: Cloudflare, then Render's own router. So
# X-Forwarded-For ends "<real caller>, <Cloudflare address>". Trusting one hop made
# request.remote_addr the CLOUDFLARE address: the rate limit was shared by everyone on
# that address and RATE_ALLOWLIST could never match. Trust exactly two; anything a
# caller adds to the header itself sits further left and is still ignored.
app.wsgi_app = ProxyFix(app.wsgi_app, x_for=int(os.environ.get("PROXY_HOPS", "2")), x_proto=1, x_host=1)

# ---- per-IP rate limiting -------------------------------------------------
# One render = one sandboxed subprocess, so a flood of /render calls from a single
# IP can tie up the worker pool. Cap how many an IP may make per time window. It's
# an in-process sliding window (no Redis); with a single gunicorn worker that's an
# exact count, and with N workers the effective limit is about N x RATE_LIMIT,
# still a hard ceiling on abuse. Tune on the host without a code change:
#   RATE_LIMIT      max /render requests per IP per window (0 disables the limiter)
#   RATE_WINDOW     window length in seconds
#   RATE_ALLOWLIST  comma-separated IPs that skip the limit (e.g. your own backend)
RATE_LIMIT = int(os.environ.get("RATE_LIMIT", "120"))
RATE_WINDOW = float(os.environ.get("RATE_WINDOW", "60"))
RATE_ALLOWLIST = {ip.strip() for ip in os.environ.get("RATE_ALLOWLIST", "").split(",") if ip.strip()}

# ---- render wall time -------------------------------------------------------
# The LED servers hang up after 10 s. A render that runs on past that draws for nobody
# while holding one of the server's threads, and enough of them starve the health check.
#   RENDER_WALL_S   seconds a /render may run before its process is killed (504)
RENDER_WALL_S = float(os.environ.get("RENDER_WALL_S", "9.5"))

#   RENDER_SLOTS    renders one server worker runs at once. Keep it BELOW gunicorn's
#                   --threads (8) so a thread is always free to answer /healthz: Render
#                   restarts the whole service when that goes 5 s without an answer.
RENDER_SLOTS = int(os.environ.get("RENDER_SLOTS", "7"))
_render_slots = threading.BoundedSemaphore(RENDER_SLOTS)

_hits = defaultdict(deque)      # ip -> deque of recent request timestamps
_hits_lock = threading.Lock()
_last_sweep = [0.0]


def _client_ip():
    return request.remote_addr or "unknown"


def _rate_check(ip, now):
    """Sliding-window counter. Returns (allowed, remaining, retry_after_seconds)."""
    cutoff = now - RATE_WINDOW
    with _hits_lock:
        dq = _hits[ip]
        while dq and dq[0] < cutoff:      # drop timestamps older than the window
            dq.popleft()
        if len(dq) >= RATE_LIMIT:
            retry = max(1, int(RATE_WINDOW - (now - dq[0])) + 1)
            allowed, remaining = False, 0
        else:
            dq.append(now)
            allowed, remaining, retry = True, RATE_LIMIT - len(dq), 0
        # keep memory bounded: every so often drop IPs idle for a whole window
        if now - _last_sweep[0] > RATE_WINDOW:
            _last_sweep[0] = now
            for k in [k for k, v in _hits.items() if k != ip and (not v or v[-1] < cutoff)]:
                del _hits[k]
    return allowed, remaining, retry


@app.before_request
def _rate_limit():
    # Only the render endpoint spawns a sandbox, so that's the only thing worth
    # throttling; health checks and the app list stay unlimited.
    if RATE_LIMIT <= 0 or not request.path.startswith("/render/"):
        return
    ip = _client_ip()
    if ip in RATE_ALLOWLIST:
        return
    allowed, remaining, retry = _rate_check(ip, time.time())
    g.rate_remaining = remaining
    if not allowed:
        resp = jsonify({"error": "rate limit exceeded, slow down",
                        "limit": RATE_LIMIT, "window_seconds": int(RATE_WINDOW)})
        resp.status_code = 429
        resp.headers["Retry-After"] = str(retry)
        return resp


@app.after_request
def _rate_headers(resp):
    if hasattr(g, "rate_remaining"):
        resp.headers["X-RateLimit-Limit"] = str(RATE_LIMIT)
        resp.headers["X-RateLimit-Remaining"] = str(g.rate_remaining)
    return resp


def _apps():
    if not APPS.is_dir():
        return []
    return sorted(p.name for p in APPS.iterdir() if (p / "app.star").exists())


@app.get("/healthz")
def healthz():
    # direct_egress answers "which build is this box running?" — an ops box
    # still routing .gov traffic through the proxy pool is one missing this
    # field (pre-direct-egress build) or one that isn't this service at all.
    return {"ok": True, "apps": len(_apps()),
            "direct_egress": list(DIRECT_SUFFIXES)}


@app.get("/api/apps")
def api_apps():
    # The catalogue used to be ids and nothing else, so anything showing an app
    # to a person had to go and read the manifests itself. It now carries the
    # name, the blurb, the category and -- the point of this -- help_url, so an
    # "how do I set this up?" link has somewhere to go.
    out = []
    for a in _apps():
        meta = app_meta(APPS / a)
        meta["descriptor"] = esp_endpoint(APPS / a)
        meta["pages"] = app_page_count(APPS / a)
        meta["render"] = f"/render/{a}?page=1"
        out.append(meta)
    # Featured apps (manifest `featured: true`) lead the catalogue; the rest
    # stay alphabetical, so consumers that just render the list in order put
    # the showcase apps up front.
    out.sort(key=lambda m: (not m.get("featured", False), m["name"].lower()))
    return jsonify(out)


@app.get("/render/<app_id>")
def render(app_id):
    app_dir = APPS / app_id
    if not (app_dir / "app.star").exists():
        abort(404, description=f"no app '{app_id}'")
    try:
        page = int(request.args.get("page", 1))
    except ValueError:
        page = 1
    inputs = {k: v for k, v in request.args.items() if k != "page"}
    # never wait here: a waiting request would hold the very thread being kept free
    if not _render_slots.acquire(blocking=False):
        return {"error": "all render slots busy, retry"}, 503, {"Retry-After": "2"}
    try:
        scene = run_star_app_forked(app_dir, inputs, timeout=RENDER_WALL_S, only_page=page)
        canvas = next(iter(render_scene(scene, asset_dir=app_dir).values()))
        return Response(canvas.to_png_bytes(), mimetype="image/png",
                        headers={"Cache-Control": "public, max-age=60"})
    except StarTimeout as e:
        # 504, not 400: callers park a 400 for 10+ minutes as a bad config, but a
        # timeout is usually a slow data source that deserves a normal retry.
        return {"error": e.message}, 504
    except StarError as e:
        return {"error": e.message}, 400
    except SceneError as e:
        return {"error": "; ".join(e.errors)}, 400
    finally:
        _render_slots.release()


@app.get("/")
def home():
    return jsonify({
        "service": "GDN render",
        "apps": "/api/apps",
        "example": "/render/local-aqi?page=1&zip=90210",
    })


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", 8000)))
