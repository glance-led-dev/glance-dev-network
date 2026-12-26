# Campus Stadium Tour (64x32): college football stadiums on game day.
# Five stadiums a pass. Each one fills two pages in a row, so it stays up about
# six seconds. The second page is the same place a moment later: fans jump, lights
# swing, fireworks move on. Then the next stadium comes on. The next refresh brings five new ones,
# in a shuffled order that visits every school.
# All art is original pixel art. No network needed.
SCHOOLS = [
    ("SEC", "ALABAMA", "assets/alabama"),
    ("SEC", "ARKANSAS", "assets/arkansas"),
    ("SEC", "AUBURN", "assets/auburn"),
    ("SEC", "FLORIDA", "assets/florida"),
    ("SEC", "GEORGIA", "assets/georgia"),
    ("SEC", "KENTUCKY", "assets/kentucky"),
    ("SEC", "LSU", "assets/lsu"),
    ("SEC", "MISS STATE", "assets/missst"),
    ("SEC", "MISSOURI", "assets/missouri"),
    ("SEC", "OKLAHOMA", "assets/oklahoma"),
    ("SEC", "OLE MISS", "assets/olemiss"),
    ("SEC", "CAROLINA", "assets/carolina"),
    ("SEC", "TENNESSEE", "assets/tennessee"),
    ("SEC", "TEXAS", "assets/texas"),
    ("SEC", "TEXAS A&M", "assets/tamu"),
    ("SEC", "VANDERBILT", "assets/vandy"),
    ("Big Ten", "MICHIGAN", "assets/michigan"),
    ("Big Ten", "PENN STATE", "assets/pennst"),
    ("Big Ten", "OHIO STATE", "assets/ohiost"),
    ("Big Ten", "UCLA", "assets/ucla"),
    ("Big Ten", "NEBRASKA", "assets/nebraska"),
    ("Big Ten", "WISCONSIN", "assets/wisconsin"),
    ("Big Ten", "USC", "assets/usc"),
    ("Big Ten", "MICHIGAN ST", "assets/michst"),
    ("Big Ten", "WASHINGTON", "assets/washington"),
    ("Big Ten", "IOWA", "assets/iowa"),
    ("Big Ten", "ILLINOIS", "assets/illinois"),
    ("Big Ten", "PURDUE", "assets/purdue"),
    ("Big Ten", "OREGON", "assets/oregon"),
    ("Big Ten", "INDIANA", "assets/indiana"),
    ("Big Ten", "RUTGERS", "assets/rutgers"),
    ("Big Ten", "MARYLAND", "assets/maryland"),
    ("Big Ten", "MINNESOTA", "assets/minnesota"),
    ("Big Ten", "NORTHWESTERN", "assets/northwestern"),
    ("ACC", "CLEMSON", "assets/clemson"),
    ("ACC", "PITT", "assets/pitt"),
    ("ACC", "FLORIDA STATE", "assets/fsu"),
    ("ACC", "VIRGINIA TECH", "assets/vtech"),
    ("ACC", "MIAMI", "assets/miami"),
    ("ACC", "CAL", "assets/cal"),
    ("ACC", "VIRGINIA", "assets/virginia"),
    ("ACC", "LOUISVILLE", "assets/louisville"),
    ("ACC", "NC STATE", "assets/ncstate"),
    ("ACC", "GEORGIA TECH", "assets/gatech"),
    ("ACC", "N CAROLINA", "assets/unc"),
    ("ACC", "STANFORD", "assets/stanford"),
    ("ACC", "SYRACUSE", "assets/syracuse"),
    ("ACC", "BOSTON COLL.", "assets/bc"),
    ("ACC", "DUKE", "assets/duke"),
    ("ACC", "SMU", "assets/smu"),
    ("ACC", "WAKE FOREST", "assets/wake"),
    ("Big 12", "ARIZONA ST", "assets/asu"),
    ("Big 12", "BYU", "assets/byu"),
    ("Big 12", "IOWA STATE", "assets/iowast"),
    ("Big 12", "TEXAS TECH", "assets/ttech"),
    ("Big 12", "W. VIRGINIA", "assets/wvu"),
    ("Big 12", "OKLAHOMA ST", "assets/okstate"),
    ("Big 12", "UTAH", "assets/utah"),
    ("Big 12", "ARIZONA", "assets/arizona"),
    ("Big 12", "COLORADO", "assets/colorado"),
    ("Big 12", "KANSAS ST", "assets/kstate"),
    ("Big 12", "KANSAS", "assets/kansas"),
    ("Big 12", "TCU", "assets/tcu"),
    ("Big 12", "BAYLOR", "assets/baylor"),
    ("Big 12", "UCF", "assets/ucf"),
    ("Big 12", "CINCINNATI", "assets/cincinnati"),
    ("Big 12", "HOUSTON", "assets/houston"),
    ("Independent", "NOTRE DAME", "assets/notredame"),
]

def school(ctx, slot):
    want = ctx.inputs.get("conference", "All")
    pool = [s for s in SCHOOLS if want == "All" or s[0] == want]
    if not pool:
        pool = SCHOOLS
    n = len(pool)
    step = 1
    for k in (29, 7, 5, 3):
        # a step that shares no factor with n reaches every school
        if k < n and n % k != 0:
            step = k
            break
    return pool[((ctx.now.unix // 60 * 5 + slot) * step) % n]

def s1a(c, ctx):
    c.image(school(ctx, 0)[2] + "_a.png", 0, 0)

def s1b(c, ctx):
    c.image(school(ctx, 0)[2] + "_b.png", 0, 0)

def s2a(c, ctx):
    c.image(school(ctx, 1)[2] + "_a.png", 0, 0)

def s2b(c, ctx):
    c.image(school(ctx, 1)[2] + "_b.png", 0, 0)

def s3a(c, ctx):
    c.image(school(ctx, 2)[2] + "_a.png", 0, 0)

def s3b(c, ctx):
    c.image(school(ctx, 2)[2] + "_b.png", 0, 0)

def s4a(c, ctx):
    c.image(school(ctx, 3)[2] + "_a.png", 0, 0)

def s4b(c, ctx):
    c.image(school(ctx, 3)[2] + "_b.png", 0, 0)

def s5a(c, ctx):
    c.image(school(ctx, 4)[2] + "_a.png", 0, 0)

def s5b(c, ctx):
    c.image(school(ctx, 4)[2] + "_b.png", 0, 0)
