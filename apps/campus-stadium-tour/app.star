# Campus Stadium Tour (64x32): one college football stadium at a time.
# Pages: the stadium and its name, the town, then the team on the field.
# A new school each minute, in a shuffled order that visits every one.
# All art is original pixel art; no network needed.
SCHOOLS = [
    ("SEC", "ALABAMA", "assets/sec_alabama_a.png", "assets/sec_alabama_b.png", "assets/sec_alabama_c.png"),
    ("SEC", "ARKANSAS", "assets/sec_arkansas_a.png", "assets/sec_arkansas_b.png", "assets/sec_arkansas_c.png"),
    ("SEC", "AUBURN", "assets/sec_auburn_a.png", "assets/sec_auburn_b.png", "assets/sec_auburn_c.png"),
    ("SEC", "FLORIDA", "assets/sec_florida_a.png", "assets/sec_florida_b.png", "assets/sec_florida_c.png"),
    ("SEC", "GEORGIA", "assets/sec_georgia_a.png", "assets/sec_georgia_b.png", "assets/sec_georgia_c.png"),
    ("SEC", "KENTUCKY", "assets/sec_kentucky_a.png", "assets/sec_kentucky_b.png", "assets/sec_kentucky_c.png"),
    ("SEC", "LSU", "assets/sec_lsu_a.png", "assets/sec_lsu_b.png", "assets/sec_lsu_c.png"),
    ("SEC", "MISS STATE", "assets/sec_missst_a.png", "assets/sec_missst_b.png", "assets/sec_missst_c.png"),
    ("SEC", "MISSOURI", "assets/sec_missouri_a.png", "assets/sec_missouri_b.png", "assets/sec_missouri_c.png"),
    ("SEC", "OKLAHOMA", "assets/sec_oklahoma_a.png", "assets/sec_oklahoma_b.png", "assets/sec_oklahoma_c.png"),
    ("SEC", "OLE MISS", "assets/sec_olemiss_a.png", "assets/sec_olemiss_b.png", "assets/sec_olemiss_c.png"),
    ("SEC", "CAROLINA", "assets/sec_carolina_a.png", "assets/sec_carolina_b.png", "assets/sec_carolina_c.png"),
    ("SEC", "TENNESSEE", "assets/sec_tennessee_a.png", "assets/sec_tennessee_b.png", "assets/sec_tennessee_c.png"),
    ("SEC", "TEXAS", "assets/sec_texas_a.png", "assets/sec_texas_b.png", "assets/sec_texas_c.png"),
    ("SEC", "TEXAS A&M", "assets/sec_tamu_a.png", "assets/sec_tamu_b.png", "assets/sec_tamu_c.png"),
    ("SEC", "VANDERBILT", "assets/sec_vandy_a.png", "assets/sec_vandy_b.png", "assets/sec_vandy_c.png"),
    ("Big Ten", "MICHIGAN", "assets/b1g_michigan_a.png", "assets/b1g_michigan_b.png", "assets/b1g_michigan_c.png"),
    ("Big Ten", "PENN STATE", "assets/b1g_pennst_a.png", "assets/b1g_pennst_b.png", "assets/b1g_pennst_c.png"),
    ("Big Ten", "OHIO STATE", "assets/b1g_ohiost_a.png", "assets/b1g_ohiost_b.png", "assets/b1g_ohiost_c.png"),
    ("Big Ten", "UCLA", "assets/b1g_ucla_a.png", "assets/b1g_ucla_b.png", "assets/b1g_ucla_c.png"),
    ("Big Ten", "NEBRASKA", "assets/b1g_nebraska_a.png", "assets/b1g_nebraska_b.png", "assets/b1g_nebraska_c.png"),
    ("Big Ten", "WISCONSIN", "assets/b1g_wisconsin_a.png", "assets/b1g_wisconsin_b.png", "assets/b1g_wisconsin_c.png"),
    ("Big Ten", "USC", "assets/b1g_usc_a.png", "assets/b1g_usc_b.png", "assets/b1g_usc_c.png"),
    ("Big Ten", "MICHIGAN ST", "assets/b1g_michst_a.png", "assets/b1g_michst_b.png", "assets/b1g_michst_c.png"),
    ("Big Ten", "WASHINGTON", "assets/b1g_washington_a.png", "assets/b1g_washington_b.png", "assets/b1g_washington_c.png"),
    ("Big Ten", "IOWA", "assets/b1g_iowa_a.png", "assets/b1g_iowa_b.png", "assets/b1g_iowa_c.png"),
    ("Big Ten", "ILLINOIS", "assets/b1g_illinois_a.png", "assets/b1g_illinois_b.png", "assets/b1g_illinois_c.png"),
    ("Big Ten", "PURDUE", "assets/b1g_purdue_a.png", "assets/b1g_purdue_b.png", "assets/b1g_purdue_c.png"),
    ("Big Ten", "OREGON", "assets/b1g_oregon_a.png", "assets/b1g_oregon_b.png", "assets/b1g_oregon_c.png"),
    ("Big Ten", "INDIANA", "assets/b1g_indiana_a.png", "assets/b1g_indiana_b.png", "assets/b1g_indiana_c.png"),
    ("Big Ten", "RUTGERS", "assets/b1g_rutgers_a.png", "assets/b1g_rutgers_b.png", "assets/b1g_rutgers_c.png"),
    ("Big Ten", "MARYLAND", "assets/b1g_maryland_a.png", "assets/b1g_maryland_b.png", "assets/b1g_maryland_c.png"),
    ("Big Ten", "MINNESOTA", "assets/b1g_minnesota_a.png", "assets/b1g_minnesota_b.png", "assets/b1g_minnesota_c.png"),
    ("Big Ten", "NORTHWESTERN", "assets/b1g_northwestern_a.png", "assets/b1g_northwestern_b.png", "assets/b1g_northwestern_c.png"),
    ("ACC", "CLEMSON", "assets/acc_clemson_a.png", "assets/acc_clemson_b.png", "assets/acc_clemson_c.png"),
    ("ACC", "PITT", "assets/acc_pitt_a.png", "assets/acc_pitt_b.png", "assets/acc_pitt_c.png"),
    ("ACC", "FLORIDA STATE", "assets/acc_fsu_a.png", "assets/acc_fsu_b.png", "assets/acc_fsu_c.png"),
    ("ACC", "VIRGINIA TECH", "assets/acc_vtech_a.png", "assets/acc_vtech_b.png", "assets/acc_vtech_c.png"),
    ("ACC", "MIAMI", "assets/acc_miami_a.png", "assets/acc_miami_b.png", "assets/acc_miami_c.png"),
    ("ACC", "CAL", "assets/acc_cal_a.png", "assets/acc_cal_b.png", "assets/acc_cal_c.png"),
    ("ACC", "VIRGINIA", "assets/acc_virginia_a.png", "assets/acc_virginia_b.png", "assets/acc_virginia_c.png"),
    ("ACC", "LOUISVILLE", "assets/acc_louisville_a.png", "assets/acc_louisville_b.png", "assets/acc_louisville_c.png"),
    ("ACC", "NC STATE", "assets/acc_ncstate_a.png", "assets/acc_ncstate_b.png", "assets/acc_ncstate_c.png"),
    ("ACC", "GEORGIA TECH", "assets/acc_gatech_a.png", "assets/acc_gatech_b.png", "assets/acc_gatech_c.png"),
    ("ACC", "N CAROLINA", "assets/acc_unc_a.png", "assets/acc_unc_b.png", "assets/acc_unc_c.png"),
    ("ACC", "STANFORD", "assets/acc_stanford_a.png", "assets/acc_stanford_b.png", "assets/acc_stanford_c.png"),
    ("ACC", "SYRACUSE", "assets/acc_syracuse_a.png", "assets/acc_syracuse_b.png", "assets/acc_syracuse_c.png"),
    ("ACC", "BOSTON COLL.", "assets/acc_bc_a.png", "assets/acc_bc_b.png", "assets/acc_bc_c.png"),
    ("ACC", "DUKE", "assets/acc_duke_a.png", "assets/acc_duke_b.png", "assets/acc_duke_c.png"),
    ("ACC", "SMU", "assets/acc_smu_a.png", "assets/acc_smu_b.png", "assets/acc_smu_c.png"),
    ("ACC", "WAKE FOREST", "assets/acc_wake_a.png", "assets/acc_wake_b.png", "assets/acc_wake_c.png"),
    ("Big 12", "ARIZONA ST", "assets/b12_asu_a.png", "assets/b12_asu_b.png", "assets/b12_asu_c.png"),
    ("Big 12", "BYU", "assets/b12_byu_a.png", "assets/b12_byu_b.png", "assets/b12_byu_c.png"),
    ("Big 12", "IOWA STATE", "assets/b12_iowast_a.png", "assets/b12_iowast_b.png", "assets/b12_iowast_c.png"),
    ("Big 12", "TEXAS TECH", "assets/b12_ttech_a.png", "assets/b12_ttech_b.png", "assets/b12_ttech_c.png"),
    ("Big 12", "W. VIRGINIA", "assets/b12_wvu_a.png", "assets/b12_wvu_b.png", "assets/b12_wvu_c.png"),
    ("Big 12", "OKLAHOMA ST", "assets/b12_okstate_a.png", "assets/b12_okstate_b.png", "assets/b12_okstate_c.png"),
    ("Big 12", "UTAH", "assets/b12_utah_a.png", "assets/b12_utah_b.png", "assets/b12_utah_c.png"),
    ("Big 12", "ARIZONA", "assets/b12_arizona_a.png", "assets/b12_arizona_b.png", "assets/b12_arizona_c.png"),
    ("Big 12", "COLORADO", "assets/b12_colorado_a.png", "assets/b12_colorado_b.png", "assets/b12_colorado_c.png"),
    ("Big 12", "KANSAS ST", "assets/b12_kstate_a.png", "assets/b12_kstate_b.png", "assets/b12_kstate_c.png"),
    ("Big 12", "KANSAS", "assets/b12_kansas_a.png", "assets/b12_kansas_b.png", "assets/b12_kansas_c.png"),
    ("Big 12", "TCU", "assets/b12_tcu_a.png", "assets/b12_tcu_b.png", "assets/b12_tcu_c.png"),
    ("Big 12", "BAYLOR", "assets/b12_baylor_a.png", "assets/b12_baylor_b.png", "assets/b12_baylor_c.png"),
    ("Big 12", "UCF", "assets/b12_ucf_a.png", "assets/b12_ucf_b.png", "assets/b12_ucf_c.png"),
    ("Big 12", "CINCINNATI", "assets/b12_cincinnati_a.png", "assets/b12_cincinnati_b.png", "assets/b12_cincinnati_c.png"),
    ("Big 12", "HOUSTON", "assets/b12_houston_a.png", "assets/b12_houston_b.png", "assets/b12_houston_c.png"),
    ("Independent", "NOTRE DAME", "assets/ind_notredame_a.png", "assets/ind_notredame_b.png", "assets/ind_notredame_c.png"),
]

def school(ctx):
    want = ctx.inputs.get("conference", "All")
    pool = [s for s in SCHOOLS if want == "All" or s[0] == want]
    if not pool:
        pool = SCHOOLS
    n = len(pool)
    step = 1
    for k in (29, 7, 5, 3):
        # a step that shares no factor with n reaches every school
        if n % k != 0 and k < n:
            step = k
            break
    return pool[((ctx.now.unix // 60) * step) % n]

def stadium(c, ctx):
    c.image(school(ctx)[2], 0, 0)

def town(c, ctx):
    c.image(school(ctx)[3], 0, 0)

def team(c, ctx):
    c.image(school(ctx)[4], 0, 0)
