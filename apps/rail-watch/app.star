# Rail Watch (192x32)
#
# A window onto a working railway, live. Thirteen public cameras pointed
# at track -- the Bernina and the Albula, two German steam lines, a Keihan
# platform in Osaka and two American museums -- and the panel shows
# whichever one the sun is highest over right now.
#
# WHY THESE THIRTEEN AND NOT THE FAMOUS ONES. Every camera here answers a
# plain GET with a still JPEG. That rules out almost every well-known
# railfan camera in America: Virtual Railfan, Railstream, Flagstaff, La
# Plata, Rockville Bridge, the Truckee depot caboose and Galesburg are all
# live *video*, on YouTube or behind a subscription. Pulling frames out of
# those means separating the picture from the player, which is against
# YouTube's terms and takes the return away from the small operators who
# paid for the camera. European railfans put a refreshing JPEG on a club
# website instead, which is why the roster leans the way it does.
#
# HALF OF EVERY DIRECTORY IS A CORPSE. Checked when this was written:
# Finnentrop last changed in January 2024, a Swiss camera at Arth in April
# 2021, a Rhine-valley camera at Kaub in October 2023 -- all three still
# answering 200 with a perfectly valid photograph. The Illinois Railway
# Museum serves one 300x300 placeholder from five different camera paths.
# A Caltrans camera at Cleghorn Road and a PennDOT camera in District 6
# both return a card reading IMAGE TEMPORARILY UNAVAILABLE as image/jpeg.
# The sharpest example is Portola's old URL, wplives.org/prm.jpg: 200, a
# clean 58 KB photograph, last modified 2 September 2020. The same museum
# runs the two cameras this app does use. One organisation, one live feed
# and one corpse, and nothing but the date tells them apart.
# So every camera on this list was verified by watching its pixels actually
# change, or by reading the timestamp burned into its own frame -- never by
# trusting a status code.
#
# AND THE APP CANNOT RE-CHECK ANY OF THAT. http.get here returns
# status_code, body, json and error. There are no response headers, so an
# app cannot read Last-Modified even from the cameras that send one -- and
# the Brocken camera shows why that would not save you anyway: its file is
# rewritten every few minutes while the picture inside it sits five hours
# old. What the app can do is weigh the frame against where the sun
# actually is, which is arithmetic and cannot be faked.
#
# TRAFFIC CAMERAS ARE NOT RAILWAY CAMERAS. Two mountain passes were tried
# where the Union Pacific main line runs yards from the interstate -- Cajon
# and Donner. Caltrans publishes 504 and 274 cameras there with stable JPEG
# URLs, all working, none with a rail in shot. A traffic camera is aimed
# along the carriageway because that is its job.
#
# THE PACIFIC, AND WHY IT TOOK TWO ATTEMPTS. Run the sun arithmetic below
# over a December day with only the European and American cameras on the
# list and the panel goes dark from 01:10 to 06:10 UTC -- five hours when
# nothing is lit, because the Pacific is the half of the world those two
# continents miss. Finding one camera to close that window was harder than
# finding the other twelve put together.
#
# The first attempt failed completely. ELC, which supplied most of Europe,
# lists eleven cameras for Japan and every one of them is gone: two it
# marks offline itself, three hosts that no longer answer, two 404s, two on
# a cache host that has vanished, one MJPEG stream, and one serving a
# zero-byte JPEG stamped with the current minute -- a camera switched off
# behind a script still dutifully touching the file. New Zealand has no
# entries. Australia has three, of which two now want an API key, which
# this app will not take.
#
# The second attempt worked, and the reason is worth writing down:
# railwebcams.net files every camera by refresh speed, so its "11 to 30
# sec" and "2 to 4 min" categories are lists of still images and
# "Streaming" is the video to skip. That is the index this app wanted.
# It still took sixteen more corpses to get through. Lyttelton Port in New
# Zealand had a camera actually named CDRail; it is a 404, and the one
# image still answering on that host was last modified in May 2025.
# Chibune, on the Hanshin main line, advertises a twenty-second refresh on
# a page that is still up, and serves a frame from March 2020 -- and says
# in its own small print that the owner swings the camera around anyway.
# Kyobashi answered with the current minute burned into the picture.

# WHAT A TRAIN LOOKS LIKE FROM HERE. The panel draws one still every five
# minutes, so it can only catch a train that happens to be in frame at that
# instant. What makes it worth watching anyway is that the cache gives the
# app a memory: the current frame is fetched fresh, the previous one comes
# back from the render host's cache for nothing, and the two are compared.
# See `moved()` for what that can and cannot tell you.


WESERV = "https://images.weserv.nl/"
UA = "GDN-Rail-Watch (glance-led-panel)"

# Rhaetian Railway country. Le Prese is on the Bernina, Berguen on the
# Albula -- both UNESCO main line, both an hourly passenger service all year,
# which is the main reason the roster is not all heritage lines.
HM = "http://wsc.hotelmedia.ch/"
SKY = "http://www.sky-cam.ch/"

# Two German steam railways that run their own cameras properly. Bertsdorf
# was rewriting its frame twenty-one seconds before this list was made.
ZSB = "https://www.zittauer-schmalspurbahn.de/webcam/picbertsdorf/Still/073003_SNCPeriodic.jpg"
HSB = "https://www.hsb-wr.de/out/pictures/webcam/BRO/CAM-PIC-BRO.jpg"

WHR = "http://www.webcam.whr.co.uk/"

# The two American sources that survived. Portola refreshed on every one of
# six samples taken seventy seconds apart -- the liveliest camera on this
# list, either continent. Mid-Continent runs seven cameras and only three of
# them move; 1, 5, 6 and 7 held one frame for seven minutes and are left out.
# Osaka, and the only camera on this list that proves itself. Its frame
# carries a clock burned into the top right corner, so the picture states
# its own age in a way that touching a file cannot fake. See THE PACIFIC
# below for the sixteen that were tried before it.
KB = "http://live.toyocollege.com/kyobashi/image/live/licam.jpg"

WP = "https://webcam.wplives.org/stable_latest_web_camera_image_desktop_"
MC = "https://museum.midcontinent.org/netcam/"

# [name, line, url, lat, lon, vertical focal %, UTC offset, DST rule]
#
# The focal point is the one number set by eye per camera. A 4:3 frame cut
# to 6:1 keeps under a quarter of it, and most of these carry a burned-in
# caption bar top or bottom, so the crop is held near the middle to miss
# them rather than centred on the prettiest part of the picture.
CAMS = [
    # 78 rather than 55: at 55 the band sits on the far hillside and the
    # lake, and the railway is not in it at all. The Bernina line runs
    # along the near shore at about three quarters down the frame -- a
    # daylight capture caught a red railcar there that 55 cropped away.
    ["LE PRESE", "RHB BERNINA", HM + "webcamleprese/current.jpg",
     46.29, 10.08, 78, 1, "EU"],
    # 46 rather than 52: the lower half of this frame is an unbroken ski
    # piste, so 52 filled most of the band with blank snow. 46 lifts it
    # onto the village, the catenary masts and the sunlit valley side.
    ["BERGUEN", "RHB ALBULA", SKY + "berguen/assets/images/cam1.jpg",
     46.63, 9.74, 46, 1, "EU"],
    # GOLDAU IS NOT HERE, AND IT IS THE REASON FOR ALL THE CHECKS ABOVE.
    # webcamgoldau.g2w.ch answered 200 with a Last-Modified five minutes old
    # and a 640x480 photograph of a Swiss village under daylight: mean 87,
    # fifty distinct colours, a real landscape by every measure this app can
    # take. Opened at full size it is a farewell card -- "nach fast 10 Jahren
    # sagen wir mit diesem letzten Bild dankeschoen ... die Webcam ist nun in
    # die USA / Florida gezogen". A dead camera serving one perfect daylight
    # frame forever. honest() cannot catch that and neither can a header.
    # Only a person looking at the picture can, which is why every camera on
    # this list has to be looked at and not merely measured.
    # 48 rather than 55: 55 centres the track but leaves the bottom third
    # blank snow. 48 keeps the track inside the band and brings in the
    # chalets and the red shed above it, which is where the contrast is.
    ["REALP", "FURKA", "https://webcam.dieselcrew.ch/realp.jpg",
     46.60, 8.49, 48, 1, "EU"],
    # SCHEIDEGG IS NOT HERE EITHER, for a dumber reason that is worth
    # writing down. bahnhof-scheidegg.ch/livecam/scheidegg_big.jpg answers
    # 200 with a Last-Modified an hour old and 330 KB of body, and every one
    # of those numbers looked like a healthy camera. The body begins
    # "<!DOCTYPE html>". It is a web page wearing a .jpg on the end of its
    # URL, and checking response headers alone will never tell you that.
    ["BERTSDORF", "ZITTAU STEAM", ZSB, 50.88, 14.76, 55, 1, "EU"],
    # 45 rather than the 55 the rest use: the Harz camera carries a MOBOTIX
    # bar across the top and the railway's own logo across the bottom, and
    # the summit station sits low in the frame between them.
    ["BROCKEN", "HARZ STEAM", HSB, 51.80, 10.62, 45, 1, "EU"],
    ["PORTHMADOG", "WELSH HIGHLAND", WHR + "porthmadog/webcam-small.jpg",
     52.93, -4.13, 50, 0, "EU"],
    ["CNICHT", "WELSH HIGHLAND", WHR + "cnicht/webcam-small.jpg",
     52.97, -4.05, 50, 0, "EU"],
    # 68 rather than the 55 most of these use: the line crosses the lower
    # third of a 640x352 frame, and the top of it is a caption bar.
    ["KYOBASHI", "KEIHAN OSAKA", KB, 34.70, 135.53, 68, 9, "JP"],
    # 26 rather than 55: the stored cars fill the top half of this frame
    # and the bottom half is the concrete apron of a shed. 55 was almost
    # entirely apron.
    ["PORTOLA", "WESTERN PACIFIC", WP + "0.jpg",
     39.81, -120.47, 26, -8, "US"],
    # 44 rather than 55: lifts the band off a single flat orange boxcar
    # side and onto the yellow maintenance plant standing beside it.
    ["PORTOLA SHOP", "WESTERN PACIFIC", WP + "1.jpg",
     39.81, -120.47, 44, -8, "US"],
    # 21 rather than 55, and this one was the worst of the roster. Every
    # piece of railway in this 1920x1080 frame -- a boxcar, two steam
    # locomotives, the yard throat, the depot -- is in the top quarter.
    # The other three quarters are a gravel car park, and 55 showed the
    # car park: two parked cars and some gravel, no railway at all.
    ["NORTH FREEDOM", "MID-CONTINENT", MC + "webcam2.jpg",
     43.47, -89.86, 21, -6, "US"],
    ["COACH SHED", "MID-CONTINENT", MC + "webcam3.jpg",
     43.47, -89.86, 55, -6, "US"],
    ["ENGINE HOUSE", "MID-CONTINENT", MC + "webcam4.jpg",
     43.47, -89.86, 55, -6, "US"],
]

AUTO = "FOLLOW THE SUN"
NEXT = "THE NEXT BEST LIT"

REFRESH = 300               # the manifest's refresh, in seconds. Keep in step.
TRIES = 3                   # how many cameras to try before giving up
MAX_LIT = 3                 # rows the board has room for

DAY = 0.09                  # sin(altitude) above this is proper daylight
DUSK = -0.10                # below this the sun is past civil twilight

DARK_FLOOR = 14             # a daylit frame this dim is a dead camera
BRIGHT_CEIL = 95            # a night frame this bright is a stale one
LEAN = 8                    # fewer colours than this and there is no picture

# How hard a block of the frame has to change before it counts as movement.
#
# Set against the quiet case rather than the exciting one. Sampling these
# cameras five minutes apart with nothing on the track, the blocks drift by
# one or two points as the light shifts and the trees move. A train is the
# full height of the band and a different colour from the ballast, so it
# moves its blocks by tens. Eighteen sits well clear of the noise without
# needing the train to be dark against snow.
STIR = 18

# A train is somewhere in the frame, not everywhere in it. Cloud crossing
# the sun changes every block at once and is the main thing that would
# otherwise read as a train, so a change that wide is thrown away.
WIDE = 16

SHARP = "3"

BG = "#05070C"
INK = "#F4F7FF"
SOFT = "#C3CEE4"
DIM = "#7C879E"
GOLD = "#FFC94A"
AMBER = "#FFB300"
GREEN = "#2BD66A"
SHADOW = "#000000"

RAD = 3.141592653589793 / 180.0

ALPHA = ("0123456789" +
         "ABCDEFGHIJKLMNOPQRSTUVWXYZ" +
         "abcdefghijklmnopqrstuvwxyz" +
         "!#$%&()*+-/:;<=>?@")
NB = 80

# Twenty colours a page, for the same reason parks-live holds to twenty:
# every distinct colour costs one bitmap per chunk, the whole app gets
# 1 MiB of scene JSON, and two photographic pages at twenty is about
# three-quarters of it. Rendering one page at a time never shows this.
CAP = 20

# Blocks across the frame that the movement test works in. Twenty-four at
# 192 pixels wide is eight pixels a block -- wide enough that a block is
# not just sensor noise, narrow enough that a locomotive covers two or three.
SIGN = 24

B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
B64_VAL = {B64[i]: i for i in range(64)}
# ---------- small helpers ----------

def pad(n, width):
    s = str(n)
    for _ in range(width):
        if len(s) >= width:
            break
        s = "0" + s
    return s

def ymd(unix):
    z = unix // 86400 + 719468
    era = (z if z >= 0 else z - 146096) // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + 3 if mp < 10 else mp - 9
    return [yoe + era * 400 + (1 if m <= 2 else 0), m, d]

def days_from_civil(y, m, d):
    y = y - 1 if m <= 2 else y
    era = (y if y >= 0 else y - 399) // 400
    yoe = y - era * 400
    mp = (m + 9) % 12
    doy = (153 * mp + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468

def clip(c, s, font, maxw):
    if c.text_width(s, font) <= maxw:
        return s
    out = s
    for _ in range(len(s)):
        if out == "" or c.text_width(out, font) <= maxw:
            break
        out = out[:len(out) - 1]
    return out

# ---------- clocks ----------

def us_dst(t):
    # Second Sunday in March to the first Sunday in November. The changeover
    # hour itself is not split hairs over; nothing here turns on it.
    p = ymd(t)
    y = p[0]
    m = p[1]
    d = p[2]
    if m < 3 or m > 11:
        return False
    if m > 3 and m < 11:
        return True
    w = (days_from_civil(y, m, 1) + 4) % 7       # 0 = Sunday
    first_sun = 1 + (7 - w) % 7
    if m == 3:
        return d >= first_sun + 7
    return d < first_sun

def eu_dst(t):
    # Last Sunday in March to the last Sunday in October. Europe and the UK
    # change on the same date, so Porthmadog and Berguen share this one;
    # only their standing offset differs. Without it the whole European half
    # of the roster would quote the wrong hour from April to October, which
    # is the sort of thing nobody notices until summer.
    p = ymd(t)
    y = p[0]
    m = p[1]
    d = p[2]
    if m < 3 or m > 10:
        return False
    if m > 3 and m < 10:
        return True
    w = (days_from_civil(y, m, 1) + 4) % 7       # 0 = Sunday
    last_sun = 1 + (7 - w) % 7
    for _ in range(5):
        if last_sun + 7 <= 31:                   # March and October both
            last_sun += 7
    if m == 3:
        return d >= last_sun
    return d < last_sun

def clock(unix, cam, h24):
    t = unix + cam[6] * 3600
    rule = cam[7]
    if rule == "US" and us_dst(t):
        t += 3600
    elif rule == "EU" and eu_dst(t):
        t += 3600
    s = t % 86400
    hh = s // 3600
    mm = (s % 3600) // 60
    if h24:
        return pad(hh, 2) + ":" + pad(mm, 2)
    h12 = hh % 12
    return (str(12 if h12 == 0 else h12) + ":" + pad(mm, 2) +
            (" AM" if hh < 12 else " PM"))

def spell(hours):
    if hours < 0:
        return ""
    h = int(hours)
    m = int((hours - h) * 60.0)
    if h <= 0:
        return str(m) + " MIN"
    return str(h) + "H " + pad(m, 2) + "M"

# ---------- where the sun is ----------

def sun(lat, lon, unix):
    """[sin(altitude), hour angle in degrees, sin(dec), cos(dec)].

    The low-precision solar position from the Astronomical Almanac: good to
    a hundredth of a degree, which is a great deal finer than deciding which
    of eight cameras has the best light."""
    d = (unix - 946728000) / 86400.0                  # days from J2000.0
    g = (357.529 + 0.98560028 * d) * RAD
    q = 280.459 + 0.98564736 * d
    lam = (q + 1.915 * math.sin(g) + 0.020 * math.sin(2.0 * g)) * RAD
    e = (23.439 - 0.00000036 * d) * RAD
    sin_dec = math.sin(e) * math.sin(lam)
    cos_dec = math.sqrt(1.0 - sin_dec * sin_dec)
    ra = math.atan2(math.cos(e) * math.sin(lam), math.cos(lam)) / RAD
    gmst = 18.697374558 + 24.06570982441908 * d
    lst = math.fmod(gmst + lon / 15.0, 24.0)
    if lst < 0.0:
        lst += 24.0
    h = math.fmod(lst * 15.0 - ra + 540.0, 360.0)
    if h < 0.0:
        h += 360.0
    h -= 180.0                                        # -180..180, 0 at noon
    la = lat * RAD
    alt = (math.sin(la) * sin_dec +
           math.cos(la) * cos_dec * math.cos(h * RAD))
    return [alt, h, sin_dec, cos_dec]

def to_sunrise(lat, s):
    """Hours until the sun next clears the horizon here, or -1."""
    la = lat * RAD
    den = math.cos(la) * s[3]
    if den == 0.0:
        return -1.0
    cs = (-0.01454 - math.sin(la) * s[2]) / den
    if cs > 1.0 or cs < -1.0:
        return -1.0                                   # polar day or night
    h0 = math.acos(cs) / RAD
    return math.fmod(-h0 - s[1] + 720.0, 360.0) / 15.0

def ranked(unix):
    """Every camera with its sun, brightest first."""
    out = []
    for cam in CAMS:
        out.append([cam, sun(cam[3], cam[4], unix)])
    return sorted(out, key = lambda r: -r[1][0])

def by_sunrise(unix):
    out = []
    for cam in CAMS:
        s = sun(cam[3], cam[4], unix)
        out.append([cam, s, to_sunrise(cam[3], s)])
    return sorted(out, key = lambda r: r[2] if r[2] >= 0.0 else 999.0)

# ---------- base64 and PNG ----------

def b64_bytes(text):
    out = []
    acc = 0
    bits = 0
    for ch in text.elems():
        v = B64_VAL.get(ch)
        if v == None:
            continue
        acc = (acc << 6 | v) & 0xFFFFFF
        bits += 6
        if bits >= 8:
            bits -= 8
            out.append((acc >> bits) & 0xFF)
    return out

def _u32(b, i):
    return (b[i] << 24) | (b[i + 1] << 16) | (b[i + 2] << 8) | b[i + 3]

def bucket(r, g, b):
    mx = r if r > g else g
    if b > mx:
        mx = b
    mn = r if r < g else g
    if b < mn:
        mn = b
    lum = (r * 77 + g * 151 + b * 28) >> 8
    if mx - mn < 28:
        return lum >> 3
    if mx == r:
        h6 = 0 if g >= b else 5
    elif mx == g:
        h6 = 1 if b >= r else 2
    else:
        h6 = 3 if r >= g else 4
    return 32 + h6 * 8 + (lum >> 6) * 2 + (1 if mx - mn >= 70 else 0)

def squeeze(rows, sums, cap):
    """Hold the page to `cap` colours, and return [rows, legend].

    The buckets are fixed, but how many of them a photograph reaches is not,
    so the cost of a page is whatever the weather decides. This puts a
    ceiling on it: the most populous buckets survive, each thin one is folded
    into the survivor nearest it in colour, and that survivor's mean is
    recomputed over everything it now holds -- so the kept colours shift
    slightly to cover the pixels they inherited rather than staying put.

    Nothing is searched per pixel. The fold is decided once, over at most
    eighty buckets, and applied to the rows as a character substitution.
    """
    used = []
    for i in range(NB):
        if sums[i][3] > 0:
            used.append(i)

    if len(used) > cap:
        order = sorted(used, key = lambda i: -sums[i][3])
        keep = order[:cap]
        swap = {}
        for d in order[cap:]:
            s = sums[d]
            dr = s[0] // s[3]
            dg = s[1] // s[3]
            db = s[2] // s[3]
            best = keep[0]
            bd = -1
            for k in keep:
                t = sums[k]
                er = dr - t[0] // t[3]
                eg = dg - t[1] // t[3]
                eb = db - t[2] // t[3]
                e = er * er + eg * eg + eb * eb
                if bd < 0 or e < bd:
                    bd = e
                    best = k
            swap[ALPHA[d]] = ALPHA[best]
            t = sums[best]
            t[0] += s[0]
            t[1] += s[1]
            t[2] += s[2]
            t[3] += s[3]
        out = []
        for r in rows:
            out.append("".join([swap.get(ch, ch) for ch in r.elems()]))
        rows = out
        used = keep

    legend = {}
    for i in used:
        s = sums[i]
        legend[ALPHA[i]] = [s[0] // s[3], s[1] // s[3], s[2] // s[3]]
    return [rows, legend]

def png_quant(b, want_w, cap):
    """[rows of legend chars, legend, brightest channel, mean, signature]."""
    if len(b) < 33 or b[1] != 80 or b[2] != 78 or b[3] != 71:
        return None
    w = _u32(b, 16)
    h = _u32(b, 20)
    if w != want_w or b[24] != 8 or (b[25] != 2 and b[25] != 6) or b[28] != 0:
        return None
    bpp = 3 if b[25] == 2 else 4

    z = []
    i = 8
    for _ in range(64):
        if i + 8 > len(b):
            break
        n = _u32(b, i)
        if b[i + 4] == 73 and b[i + 5] == 68 and b[i + 6] == 65 and b[i + 7] == 84:
            z += b[i + 8:i + 8 + n]
        i += 12 + n

    raw = []
    j = 2
    for _ in range(4096):
        if j + 5 > len(z):
            break
        hdr = z[j]
        if (hdr >> 1) & 3 != 0:
            return None
        ln = z[j + 1] | (z[j + 2] << 8)
        raw += z[j + 5:j + 5 + ln]
        j += 5 + ln
        if hdr & 1:
            break

    stride = w * bpp
    if len(raw) < h * (stride + 1):
        return None

    sums = []
    for _ in range(NB):
        sums.append([0, 0, 0, 0])

    rows = []
    mx = 0
    tot = 0

    # A coarse brightness signature, accumulated while the pixels are already
    # in hand so it costs one add per pixel rather than a second pass. The
    # top six rows and the bottom six are left out: that is where these
    # cameras burn in their captions and logos, and a clock ticking over in
    # the corner would otherwise read as movement every single refresh.
    sig = [0] * SIGN
    sigc = [0] * SIGN
    bw = w // SIGN
    if bw < 1:
        bw = 1

    prev = [0] * stride
    for y in range(h):
        f = raw[y * (stride + 1)]
        line = raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)]
        cur = []
        for k in range(stride):
            a = cur[k - bpp] if k >= bpp else 0
            up = prev[k]
            if f == 0:
                v = line[k]
            elif f == 1:
                v = line[k] + a
            elif f == 2:
                v = line[k] + up
            elif f == 3:
                v = line[k] + (a + up) // 2
            else:
                ul = prev[k - bpp] if k >= bpp else 0
                pp = a + up - ul
                pa = abs(pp - a)
                pb = abs(pp - up)
                pc = abs(pp - ul)
                v = line[k] + (a if pa <= pb and pa <= pc else (up if pb <= pc else ul))
            cur.append(v & 0xFF)

        chars = []
        for x in range(w):
            r = cur[x * bpp]
            g = cur[x * bpp + 1]
            bl = cur[x * bpp + 2]
            idx = bucket(r, g, bl)
            s = sums[idx]
            s[0] += r
            s[1] += g
            s[2] += bl
            s[3] += 1
            tot += r + g + bl
            if y >= 6 and y < 26:
                bi = x // bw
                if bi >= SIGN:
                    bi = SIGN - 1
                sig[bi] += (r * 77 + g * 151 + bl * 28) >> 8
                sigc[bi] += 1
            if r > mx:
                mx = r
            if g > mx:
                mx = g
            if bl > mx:
                mx = bl
            chars.append(ALPHA[idx])
        rows.append("".join(chars))
        prev = cur

    band = []
    for i in range(SIGN):
        band.append(sig[i] // sigc[i] if sigc[i] > 0 else 0)

    held = squeeze(rows, sums, cap)
    return [held[0], held[1], mx, tot // (w * h * 3), band]

def paint(c, got, x0, y0, chunk):
    rows = got[0]
    legend = got[1]
    w = len(rows[0])
    n = (w + chunk - 1) // chunk
    for ci in range(n):
        a = ci * chunk
        part = []
        for r in rows:
            part.append(r[a:a + chunk])
        c.sprite(part, x0 + a, y0, legend = legend)

# ---------- the cameras ----------

def shot(cam, stamp, ttl):
    """One frame, cut to the panel and handed back as quantised rows.

    `stamp` is the clock rounded down to the refresh period, sent as a param
    weserv ignores. Without it the request URL never varies and weserv hands
    back a copy it processed once and cached, which is how a camera that is
    working perfectly ends up showing the same minute for days.

    It is also what gives this app a memory. Asking for the *previous*
    stamp with a long TTL returns the frame the last render fetched, out of
    the render host's cache, and a cache hit is checked before the request
    counter moves -- so the second look costs nothing against the budget of
    eight. Two pictures of the same track, five minutes apart, for one fetch.
    """
    resp = http.get(WESERV, headers = {"User-Agent": UA}, ttl_seconds = ttl,
                    params = {"url": cam[2], "w": "192", "h": "32",
                              "fit": "cover", "a": "crop-50-" + str(cam[5]),
                              "sharp": SHARP, "cb": str(stamp),
                              "output": "png", "l": "0", "encoding": "base64"})
    if resp["status_code"] != 200:
        return None
    body = resp.get("body", "")
    if not body.startswith("data:image/png;base64,") or len(body) < 2000:
        return None
    return png_quant(b64_bytes(body[22:]), 192, CAP)

def honest(got, alt):
    """Is there a picture here, and does it match where the sun actually is?

    Three ways a camera lies and none of them is an HTTP error. It can be
    dead and serve black. It can be frozen and serve yesterday's sunshine at
    midnight. And it can serve a flat card -- IMAGE TEMPORARILY UNAVAILABLE
    is what Caltrans and PennDOT both hand back as a valid JPEG -- which is
    bright, plausible and has no landscape in it whatever.

    The first two are caught by comparing the frame with the sun. The third
    is caught by counting colours: the quantiser is allowed twenty and a
    real scene uses all of them, while a flat card uses a handful.

    BRIGHT_CEIL is set low on purpose, and the whole roster measured at
    03:30 UTC says why. Portola at half past seven in the evening is a
    floodlit yard, genuinely live, with its own clock burned into the
    frame -- mean 99. Berguen at the same moment is a frame that stopped
    updating five and a half hours earlier -- mean 104. Kyobashi in real
    Osaka daylight -- mean 113. A live night yard, a stale daylight frame
    and honest daylight sit within fourteen points of each other, so mean
    brightness cannot separate them and no threshold here ever will.

    Given that, this errs toward silence: a stale sunlit frame served at
    three in the morning is the lie this whole app exists to refuse, and
    losing a floodlit yard is the price. The cost is paid in pinned(),
    which is why a pinned camera that fails this test after dusk is
    reported as dark rather than as dead.
    """
    if got[2] == 0:
        return False
    if len(got[1]) < LEAN:
        return False        # a flat card, a white-out, or a lens cap
    if alt > DAY and got[3] < DARK_FLOOR:
        return False        # broad daylight and the lens is black
    if alt < DUSK and got[3] > BRIGHT_CEIL:
        return False        # long past dusk and still sunlit: a stale frame
    return True

def moved(now, before):
    """Blocks of the frame that changed since the last refresh, or -1.

    This is the honest limit of the whole idea, so it is worth being plain
    about what it is. It compares two stills five minutes apart and reports
    where the picture changed. A train standing in the frame moves a run of
    blocks by a lot and reads clearly. A train that passed between the two
    refreshes leaves nothing at all -- the panel never sees it. And a van
    parked in shot, a shadow crossing a platform or a gate swinging will all
    count. It can tell you that something is happening on this track right
    now. It cannot tell you it was a train, and the panel does not claim to.

    Cloud crossing the sun moves every block at once, which is the one false
    positive worth spending code on, so a change wider than WIDE is dropped.

    MEASURED, at Kyobashi: twelve frames 55 seconds apart across eleven
    minutes of Osaka midday. Eleven adjacent pairs, no block moved by more
    than 13, so the quiet case sits clear of STIR with room to spare. Four
    pairs a real refresh apart: two empty frames stayed silent, an empty
    frame against one with a train fired on two blocks, and a blue EMU
    replaced by a red one fired on four. No false positives either way.

    The number to watch is drift. Over those eleven minutes the mean frame
    brightness climbed from 93 to 109, and across a five-minute pair the
    whole signature rose 9 to 12 points before any train was involved.
    STIR is 18, so on a brightening morning the sky has already spent two
    thirds of the threshold. Subtracting the median drift and testing what
    is left is the obvious repair, and it is deliberately NOT done here: at
    STIR 18 it would have silenced the empty-to-train pair above, which is
    a real train correctly caught. It needs a lower threshold chosen
    against more than one camera on one morning, so it waits for that.
    """
    if now == None or before == None:
        return -1
    a = now[4]
    b = before[4]
    n = 0
    for i in range(SIGN):
        d = a[i] - b[i]
        if d < 0:
            d = -d
        if d >= STIR:
            n += 1
    if n > WIDE:
        return 0
    return n

def best(order, start, stamp):
    """The first camera from `start` that answers with a believable frame."""
    for k in range(TRIES):
        i = start + k
        if i >= len(order):
            break
        got = shot(order[i][0], stamp, 240)
        if got != None and honest(got, order[i][1][0]):
            return [order[i][0], order[i][1], got]
    return None

# ---------- the screens ----------

def nodata(c, title, sub):
    c.fill(BG)
    c.rect(0, 0, 191, 31, outline = AMBER)
    c.text(title, 96, 8, font = "6x8", color = AMBER, align = "center")
    c.text(clip(c, sub, "4x5", 184), 96, 20, font = "4x5", color = DIM,
           align = "center")

def caption(c, cam, unix, h24, lit):
    left = cam[0] + "  " + cam[1]
    c.text_stroke(clip(c, left, "4x5", 118), 1, 26, font = "4x5",
                  color = SOFT, stroke = SHADOW)
    c.text_stroke(clock(unix, cam, h24), 190, 26, font = "4x5",
                  color = SOFT if lit else GOLD, stroke = SHADOW,
                  align = "right")

def stir_chip(c, n):
    """The movement flag, drawn over the picture rather than beside it.

    There are thirty-two pixels and the photograph has earned all of them,
    so this sits in the top right corner on its own block of colour. It is
    only drawn when there is something to say.
    """
    if n <= 0:
        return
    label = "MOVING"
    w = c.text_width(label, "4x5")
    x0 = 190 - w - 5
    c.rect(x0, 1, 190, 9, fill = GREEN)
    c.text(label, (x0 + 190) // 2, 3, font = "4x5", color = "#05240F",
           align = "center")

def night_card(c, ctx, h24):
    # Nothing on the list is lit. Say so, and say what is next.
    c.fill(BG)
    q = by_sunrise(ctx.now.unix)
    c.text("EVERY LINE IS DARK", 96, 3, font = "5x7", color = GOLD,
           align = "center")
    row = q[0]
    if row[2] < 0.0:
        c.text("THE SUN IS A WHILE OFF", 96, 15, font = "4x5", color = DIM,
               align = "center")
        return
    c.text(clip(c, "FIRST LIGHT AT " + row[0][0] + " " + row[0][1], "4x5", 188),
           96, 14, font = "4x5", color = INK, align = "center")
    # The clock here is the hour the sun arrives there, not the hour it is
    # there now. Showing the current local time beside "IN 4H 43M" reads as
    # though that is when first light comes, and it is four hours out.
    c.text(clip(c, "IN " + spell(row[2]) + "  -  " +
                clock(ctx.now.unix + int(row[2] * 3600.0), row[0], h24) +
                " THERE", "4x5", 188),
           96, 23, font = "4x5", color = DIM, align = "center")

def sunrise_board(c, ctx, h24):
    c.fill(BG)
    c.text("NEXT LIGHT", 1, 1, font = "4x5", color = GOLD)
    c.line(0, 7, 191, 7, "#1B2436")
    q = by_sunrise(ctx.now.unix)
    for i in range(MAX_LIT):
        if i >= len(q):
            break
        row = q[i]
        y = 10 + i * 7
        c.text(clip(c, row[0][0] + " " + row[0][1], "4x5", 130), 1, y,
               font = "4x5", color = INK if i == 0 else DIM)
        c.text(spell(row[2]) if row[2] >= 0.0 else "-", 190, y,
               font = "4x5", color = GOLD if i == 0 else DIM, align = "right")

# ---------- pages ----------

def h24_on(ctx):
    return str(ctx.inputs.get("clock", "12 HOUR")).strip().upper().startswith("24")

def named(ctx, key, fallback):
    """The camera a setting names, or None for 'let the sun decide'.

    The dropdown reads "USA - NORTH FREEDOM" so a stranger can tell where
    each of these places is, but the roster is keyed on the bare name, and
    a setting saved before the countries were added holds the bare name
    too. Both have to resolve, so the country is split off and discarded.
    Nothing is matched on a prefix: PORTOLA and PORTOLA SHOP are different
    cameras, and a prefix test would send one to the other.
    """
    want = str(ctx.inputs.get(key, fallback)).strip().upper()
    if " - " in want:
        want = want.split(" - ")[-1].strip()
    if want == "" or want == AUTO or want == NEXT:
        return None
    for cam in CAMS:
        if cam[0] == want:
            return cam
    return None

def watch_it(c, ctx, cam, got, s, h24, look):
    """Draw one camera full-bleed, with its caption and movement flag."""
    paint(c, got, 0, 0, 64)
    if look:
        stir_chip(c, moved(got, shot(cam, ctx.now.unix // REFRESH - 1,
                                     3 * REFRESH)))
    caption(c, cam, ctx.now.unix, h24, s > DUSK)

def pinned(c, ctx, cam, h24, look):
    """A camera the viewer asked for by name, shown whatever the light."""
    s = sun(cam[3], cam[4], ctx.now.unix)
    got = shot(cam, ctx.now.unix // REFRESH, 240)
    if got == None:
        nodata(c, "NO PICTURE", cam[0] + " DID NOT ANSWER")
        return
    if not honest(got, s[0]):
        # A pinned camera that fails the check at night has almost certainly
        # not failed at all -- it is three in the morning and the lens is
        # looking at nothing. Bertsdorf rewrites its frame every twenty
        # seconds all night long and still comes back as three colours and a
        # mean of 21, which is a black rectangle by any measure. Calling that
        # a stopped feed sends somebody to check a camera that is working.
        if s[0] < DUSK:
            nodata(c, "DARK AT " + cam[0],
                   "FIRST LIGHT IN " + spell(to_sunrise(cam[3], s)))
        else:
            nodata(c, "NOT LIVE", "THE " + cam[0] + " FEED HAS STOPPED")
        return
    watch_it(c, ctx, cam, got, s[0], h24, look)

def show(c, ctx, slot):
    c.fill(BG)
    h24 = h24_on(ctx)

    # The movement test costs a second decode and, on a cold cache, a second
    # fetch. The hero page is worth that; the other window is not, and
    # spending it twice would put a three-camera search over the budget.
    look = slot == 0

    pick = named(ctx, "place", AUTO) if slot == 0 else named(ctx, "second", NEXT)
    if pick != None:
        pinned(c, ctx, pick, h24, look)
        return

    order = ranked(ctx.now.unix)
    start = slot
    # Whatever the other page is showing is not a candidate here, or a
    # viewer who pinned one window would see it twice.
    other = named(ctx, "second", NEXT) if slot == 0 else named(ctx, "place", AUTO)
    if other != None:
        order = [r for r in order if r[0][0] != other[0]]
        start = 0

    # Is there anything left for *this* page to show? The second page starts
    # one camera down, so the question is whether the sun is up over
    # order[start] rather than over order[0].
    if order[min(start, len(order) - 1)][1][0] < DUSK:
        if slot == 0:
            night_card(c, ctx, h24)
        else:
            sunrise_board(c, ctx, h24)
        return

    found = best(order, start, ctx.now.unix // REFRESH)
    if found == None:
        nodata(c, "NO PICTURE", "NO CAMERA ANSWERED WITH A LIVE FRAME")
        return
    watch_it(c, ctx, found[0], found[2], found[1][0], h24, look)

# ---------- the splash ----------
# Apps rotate in a shared stream, and a full-bleed photograph of a railway
# could be anything until you are told what you are looking at. The board
# page carries the name, but it is the third of three, so a viewer landing
# on a picture had no way in. This page is the way in.
#
# Vertical budget: smoke 6-11, loco 12-29, RAIL WATCH 3-16 with its shadow
# to 17, the strap 21-25, the rail 30-31. The accent rule IS the rail the
# locomotive is standing on, so the page costs no pixels to say so twice.
LOCO = [
    "..................WWWWWWW.....................",
    "...........WWW...WWWWWWWWW..WWW...............",
    "..........WWWWW..WWWWWWWWW.WWWWW..............",
    ".........WWWWWWW.WWWWWWWWWWWWWWWW.............",
    "...WWW...WWWWWWW..WWWWWWW.WWWWWWW.WWW.........",
    "..WWWWW..WWWWWWW...WWWWW..WWWWWWWWWWWW........",
    ".WWWWWWW..WWWWW.....WWW....WWWWWWWWWWWW.......",
    ".WWWWWWW...WWW..............WWWKKKKKKKK.......",
    ".KKKKKKKKKKKKKK.................KKKKKKW.......",
    ".KKKKKKKKKKKKKK........KKKKK....KKKKKK........",
    "...KKKKKKKKKKK.........KKKKK....KKKKKK........",
    "...KAAAAAAKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKK..",
    "...KAAAAAAKKKKMKKKKKKKKKKKKKMKKKKKKKKKKKKKKK..",
    "...KAAAAAAKKKKMKKKKKKKKKKKKKMKKKKKKKKKKKKKKA..",
    "...KKKKKKKKKKKMKKKKKKKKKKKKKMKKKKKKKKKKKKKKK..",
    "...KAAAKKKKKKKMKKKKKKKKKKKKKMKKKKKKKKKKKKKKK..",
    "...KAAAKKKKKKKMKKKKKKKKKKKKKMKKKKKKKKKKKKKKK..",
    ".MMMMMKKKMMMMMMMKKKSKKKMMMMMKKKSKKKMMMMMMMMMM.",
    "..KKKKKKKKKKKKKKKKSSSKKKKKKKKKSSSKKKKKKKKKKK..",
    "....KKKSKKK....KKSSMMMMMMMMMMMMMSSKK..........",
    "....KKSSSKK....KKKSSSKKK...KKKSSSKKK..........",
    "....KKKSKKK.....KKKSKKK.....KKKSKKK...........",
    ".....KKKKK.......KKKKK.......KKKKK............",
    "......KKK.........KKK.........KKK.............",
]

LOCO_LEGEND = {"K": "#49566B", "M": DIM, "W": "#8A94A8", "A": AMBER, "S": "#1A2130"}


def splash(c, ctx):
    """The break page: who this is, before the pictures start."""
    c.fill(BG)
    c.sprite(LOCO, 0, 6, legend = LOCO_LEGEND)

    # One line, not two. MOTO AMERICA fills the width stacked; RAIL WATCH is
    # three characters shorter and stacking it left the panel half empty, so
    # it runs across with a strap under it instead.
    c.text("RAIL WATCH", 57, 4, font = "11x14", color = SHADOW)
    c.text("RAIL WATCH", 56, 3, font = "11x14", color = INK)
    c.text("THIRTEEN CAMERAS ON TRACK", 56, 21, font = "4x5", color = DIM)

    # A semaphore off, as the right-hand bookend: post, arm, spectacle lamp.
    c.rect(186, 4, 187, 29, fill = DIM)
    c.rect(177, 9, 187, 11, fill = INK)
    c.rect(177, 9, 178, 11, fill = AMBER)
    c.rect(185, 14, 187, 16, fill = GREEN)

    c.rect(0, 30, 191, 31, fill = AMBER)


def watch(c, ctx):
    show(c, ctx, 0)

def elsewhere(c, ctx):
    show(c, ctx, 1)

def board(c, ctx):
    """Which of the thirteen are in daylight, without fetching anything.

    Solar position is arithmetic, so this page costs no requests at all and
    draws even when every camera on the list is unreachable.
    """
    c.fill(BG)
    h24 = h24_on(ctx)
    order = ranked(ctx.now.unix)

    lit = 0
    for r in order:
        if r[1][0] > DUSK:
            lit += 1

    c.text("RAIL WATCH", 1, 1, font = "4x5", color = GOLD)
    c.text(str(lit) + " OF " + str(len(CAMS)) + " IN LIGHT", 190, 1,
           font = "4x5", color = DIM if lit == 0 else SOFT, align = "right")
    c.line(0, 7, 191, 7, "#1B2436")

    if lit == 0:
        q = by_sunrise(ctx.now.unix)
        c.text("EVERY LINE IS DARK", 96, 12, font = "5x7", color = DIM,
               align = "center")
        if len(q) > 0 and q[0][2] >= 0.0:
            c.text(clip(c, "FIRST LIGHT AT " + q[0][0][0] + " IN " +
                        spell(q[0][2]), "4x5", 188), 96, 23, font = "4x5",
                   color = GOLD, align = "center")
        return

    for i in range(MAX_LIT):
        if i >= len(order):
            break
        row = order[i]
        if row[1][0] < DUSK:
            break
        y = 10 + i * 7
        c.text(clip(c, row[0][0] + "  " + row[0][1], "4x5", 128), 1, y,
               font = "4x5", color = INK if i == 0 else DIM)
        c.text(clock(ctx.now.unix, row[0], h24), 190, y, font = "4x5",
               color = GOLD if i == 0 else DIM, align = "right")
