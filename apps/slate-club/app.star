# Public client code only. No member data or credentials included.
GOLD = "#e7be70"
WHITE = "#eff2eb"
GREEN = "#59e08b"
AMBER = "#ffb93e"
RED = "#ff5f64"
GRAY = "#95a397"
API = "https://slate-club-glance-api.goodlyjasmine256.chatgpt.site/v1/feed"
LABELS = {"met":"MET","missed":"MISSED","void":"VOID","pending":"PENDING","won":"WON","lost":"LOST","adjusted":"ADJUSTED"}
def status_color(s):
    if s in ["met","won"]:
        return GREEN
    if s in ["missed","lost"]:
        return RED
    if s == "void":
        return GRAY
    return AMBER
def message(c, text, detail):
    c.clear()
    c.text_center("SLATE CLUB", 0, font="5x7", color=GOLD)
    c.text_center(text, 10, font="7x12", color=WHITE)
    c.text_center(detail, 24, font="5x7", color=GRAY)
def display(c, ctx, n):
    key = ctx.inputs.get("apikey", "")
    if not key:
        message(c, "PAIR TO CONNECT", "THE BOARD > CONNECT GLANCE")
        return
    r = http.get(API, headers={"x-slate-pairing":key}, ttl_seconds=300)
    if r["status_code"] == 401:
        message(c, "PAIRING INVALID", "GENERATE A NEW KEY")
        return
    if r["status_code"] != 200 or r["json"] == None:
        message(c, "FEED UNAVAILABLE", "WILL RETRY")
        return
    d = r["json"]
    frames = d.get("frames", [])
    if not frames:
        message(c, "NO ACTIVE TICKETS", "SLATE CLUB")
        return
    # Eight pages per refresh; advance in order across all frames on the next refresh.
    i = ((ctx.now.unix // 300) * 8 + n) % len(frames)
    f = frames[i]
    s = f.get("status","pending")
    c.clear()
    if f.get("kind") == "combo":
        c.text_center("SLATE CLUB  " + str(i+1) + "/" + str(len(frames)), 0,font="5x7",color=GOLD)
        c.text_center("COMBO "+str(f["combo"])+"  "+str(f["met"])+"/"+str(f["total"]),10,font="7x12",color=WHITE)
        tag = "IN PROCESS" if s == "pending" else LABELS.get(s,"PENDING")
        c.text_center(tag + (" / SYNC" if d.get("syncing",False) else ""),24,font="5x7",color=status_color(s))
    else:
        c.text("C"+str(f["combo"])+" LEG "+str(f["leg"])+"/"+str(f["total"]),3,0,font="5x7",color=GOLD)
        c.text(LABELS.get(s,"PENDING"),139,0,font="5x7",color=status_color(s))
        c.text_center(f.get("name","")[:24].upper(),10,font="7x12",color=WHITE)
        current = f.get("current")
        v = "--" if current == None else str(current)
        prefix = "LAST " if f.get("stale",False) and current != None else ""
        c.text_center((prefix+v+" / "+f.get("target","")+" "+f.get("stat",""))[:31].upper(),24,font="5x7",color=GRAY)
def frame1(c,ctx): display(c,ctx,0)
def frame2(c,ctx): display(c,ctx,1)
def frame3(c,ctx): display(c,ctx,2)
def frame4(c,ctx): display(c,ctx,3)
def frame5(c,ctx): display(c,ctx,4)
def frame6(c,ctx): display(c,ctx,5)
def frame7(c,ctx): display(c,ctx,6)
def frame8(c,ctx): display(c,ctx,7)
