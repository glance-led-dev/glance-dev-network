# Campus Stadium Tour (64x32): college football stadiums on game day.
# Five stadiums a pass. Each one fills two pages in a row, so it stays up about
# six seconds, then the next one comes on. The next refresh brings five new ones,
# in a shuffled order that visits every school.
# All art is original pixel art. No network needed.
SCHOOLS = [
    ("SEC", "ALABAMA", "assets/alabama.png"),
    ("SEC", "ARKANSAS", "assets/arkansas.png"),
    ("SEC", "AUBURN", "assets/auburn.png"),
    ("SEC", "FLORIDA", "assets/florida.png"),
    ("SEC", "GEORGIA", "assets/georgia.png"),
    ("SEC", "KENTUCKY", "assets/kentucky.png"),
    ("SEC", "LSU", "assets/lsu.png"),
    ("SEC", "MISS STATE", "assets/missst.png"),
    ("SEC", "MISSOURI", "assets/missouri.png"),
    ("SEC", "OKLAHOMA", "assets/oklahoma.png"),
    ("SEC", "OLE MISS", "assets/olemiss.png"),
    ("SEC", "CAROLINA", "assets/carolina.png"),
    ("SEC", "TENNESSEE", "assets/tennessee.png"),
    ("SEC", "TEXAS", "assets/texas.png"),
    ("SEC", "TEXAS A&M", "assets/tamu.png"),
    ("SEC", "VANDERBILT", "assets/vandy.png"),
    ("Big Ten", "MICHIGAN", "assets/michigan.png"),
    ("Big Ten", "PENN STATE", "assets/pennst.png"),
    ("Big Ten", "OHIO STATE", "assets/ohiost.png"),
    ("Big Ten", "UCLA", "assets/ucla.png"),
    ("Big Ten", "NEBRASKA", "assets/nebraska.png"),
    ("Big Ten", "WISCONSIN", "assets/wisconsin.png"),
    ("Big Ten", "USC", "assets/usc.png"),
    ("Big Ten", "MICHIGAN ST", "assets/michst.png"),
    ("Big Ten", "WASHINGTON", "assets/washington.png"),
    ("Big Ten", "IOWA", "assets/iowa.png"),
    ("Big Ten", "ILLINOIS", "assets/illinois.png"),
    ("Big Ten", "PURDUE", "assets/purdue.png"),
    ("Big Ten", "OREGON", "assets/oregon.png"),
    ("Big Ten", "INDIANA", "assets/indiana.png"),
    ("Big Ten", "RUTGERS", "assets/rutgers.png"),
    ("Big Ten", "MARYLAND", "assets/maryland.png"),
    ("Big Ten", "MINNESOTA", "assets/minnesota.png"),
    ("Big Ten", "NORTHWESTERN", "assets/northwestern.png"),
    ("ACC", "CLEMSON", "assets/clemson.png"),
    ("ACC", "PITT", "assets/pitt.png"),
    ("ACC", "FLORIDA STATE", "assets/fsu.png"),
    ("ACC", "VIRGINIA TECH", "assets/vtech.png"),
    ("ACC", "MIAMI", "assets/miami.png"),
    ("ACC", "CAL", "assets/cal.png"),
    ("ACC", "VIRGINIA", "assets/virginia.png"),
    ("ACC", "LOUISVILLE", "assets/louisville.png"),
    ("ACC", "NC STATE", "assets/ncstate.png"),
    ("ACC", "GEORGIA TECH", "assets/gatech.png"),
    ("ACC", "N CAROLINA", "assets/unc.png"),
    ("ACC", "STANFORD", "assets/stanford.png"),
    ("ACC", "SYRACUSE", "assets/syracuse.png"),
    ("ACC", "BOSTON COLL.", "assets/bc.png"),
    ("ACC", "DUKE", "assets/duke.png"),
    ("ACC", "SMU", "assets/smu.png"),
    ("ACC", "WAKE FOREST", "assets/wake.png"),
    ("Big 12", "ARIZONA ST", "assets/asu.png"),
    ("Big 12", "BYU", "assets/byu.png"),
    ("Big 12", "IOWA STATE", "assets/iowast.png"),
    ("Big 12", "TEXAS TECH", "assets/ttech.png"),
    ("Big 12", "W. VIRGINIA", "assets/wvu.png"),
    ("Big 12", "OKLAHOMA ST", "assets/okstate.png"),
    ("Big 12", "UTAH", "assets/utah.png"),
    ("Big 12", "ARIZONA", "assets/arizona.png"),
    ("Big 12", "COLORADO", "assets/colorado.png"),
    ("Big 12", "KANSAS ST", "assets/kstate.png"),
    ("Big 12", "KANSAS", "assets/kansas.png"),
    ("Big 12", "TCU", "assets/tcu.png"),
    ("Big 12", "BAYLOR", "assets/baylor.png"),
    ("Big 12", "UCF", "assets/ucf.png"),
    ("Big 12", "CINCINNATI", "assets/cincinnati.png"),
    ("Big 12", "HOUSTON", "assets/houston.png"),
    ("Independent", "NOTRE DAME", "assets/notredame.png"),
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
    c.image(school(ctx, 0)[2], 0, 0)

def s1b(c, ctx):
    c.image(school(ctx, 0)[2], 0, 0)

def s2a(c, ctx):
    c.image(school(ctx, 1)[2], 0, 0)

def s2b(c, ctx):
    c.image(school(ctx, 1)[2], 0, 0)

def s3a(c, ctx):
    c.image(school(ctx, 2)[2], 0, 0)

def s3b(c, ctx):
    c.image(school(ctx, 2)[2], 0, 0)

def s4a(c, ctx):
    c.image(school(ctx, 3)[2], 0, 0)

def s4b(c, ctx):
    c.image(school(ctx, 3)[2], 0, 0)

def s5a(c, ctx):
    c.image(school(ctx, 4)[2], 0, 0)

def s5b(c, ctx):
    c.image(school(ctx, 4)[2], 0, 0)
