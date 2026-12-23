# An approved, fixed feed URL may be configured in source only after rights review.
# Bundled display marks are documented in ASSET_SOURCES.md.
APPROVED_FEED = ""
GOLD = "#FFD05C"
WHITE = "#F7F4FB"
DIM = "#C8BDD4"
GREEN = "#7EE5A3"
BG = "#08070B"
BAND = "#171220"
LINE = "#392A4B"
PANEL = "#21182D"
MN = "#6C459B"
SAFE = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 -:+'"
SPORTS = {"nfl":"PRO FOOTBALL","college":"COLLEGE FOOTBALL","soccer":"FOOTBALL","rugby":"RUGBY","nba":"PRO BASKETBALL"}
FAVS = {"nfl":["MIN"],"college":["TEX","ARMY"],"soccer":["DER","ENG"],"rugby":["ENG"],"nba":["LAL"]}

def safe(text, n):
    if type(text) != "string":
        return ""
    return "".join([c for c in text.upper()[:n].elems() if c in SAFE]).strip()

def numeric(v):
    return type(v) == "int" or type(v) == "float" and int(v) == v

def scoreok(v):
    return numeric(v) and v >= 0 and v <= 399

VIKINGS_FACTS = [
    ["1998 REGULAR SEASON", "15 WINS / 1 LOSS"],
    ["RANDY MOSS / 1998", "17 ROOKIE TD CATCHES"],
    ["MINNEAPOLIS MIRACLE", "DIGGS / 61-YARD TD IN 2018"],
    ["PAUL KRAUSE", "81 CAREER INTERCEPTIONS"],
    ["VIKINGS DEBUT", "FIRST NFL SEASON / 1961"],
]

def situation(row,a,h):
    drive = row.get("situation")
    if type(drive) != "dict":
        return ""
    down, togo, yard = drive.get("down"),drive.get("to_go"),drive.get("yard_line")
    side,pos = safe(drive.get("yard_team"),4),safe(drive.get("possession"),4)
    if not numeric(down) or down < 1 or down > 4 or pos not in [a,h] or not numeric(yard) or yard < 1 or yard > 50 or (yard != 50 and side not in [a,h]):
        return ""
    goal = drive.get("goal_to_go") == True
    if not goal and (not numeric(togo) or togo < 1 or togo > 99):
        return ""
    spot = "50" if yard == 50 else side + " " + str(int(yard))
    pace = "G" if goal else str(int(togo))
    return pos + " " + ["1ST","2ND","3RD","4TH"][int(down)-1] + "-" + pace + " / " + spot

# Optional normalized NFL detail. Confirmed records only; missing data remains unknown.
def nfl_drive_detail(row,a,h,start,now):
    details=object(row.get("drive_summary"))
    latest=object(row.get("latest_play"))
    team=safe(details.get("team"),4)
    pos=safe(object(row.get("situation")).get("possession"),4)
    seen=details.get("observed_unix")
    summary={}
    if details.get("confirmed")==True and team in [a,h] and team==pos and numeric(seen) and now-seen<=360 and seen<=now+60:
        yard=details.get("start_yard_line")
        side=safe(details.get("start_yard_team"),4)
        plays=details.get("plays")
        yards=details.get("yards")
        summary={"team":team}
        if numeric(yard) and yard>=1 and yard<=50 and (yard==50 or side in [a,h]):
            summary["start"]="50" if yard==50 else side+" "+str(int(yard))
        if numeric(plays) and plays>=0 and plays<=50:
            summary["plays"]=int(plays)
        if numeric(yards) and yards>=-99 and yards<=160:
            summary["yards"]=int(yards)
    stamp=latest.get("occurred_unix")
    headline=safe(latest.get("headline"),58)
    if latest.get("confirmed")==True and headline and numeric(stamp) and stamp>=start and stamp<=now and now-stamp<=900:
        summary["play"]=headline
        summary["detail"]=safe(latest.get("detail"),58)
        summary["clock"]=safe(latest.get("clock"),8)
    return summary

NFL_STAT_ROWS=[["passing_yards","PASS YDS",-150,999],["rushing_yards","RUSH YDS",-150,999],
               ["first_downs","1ST DOWNS",0,99],["turnovers","TURNOVERS",0,25],
               ["total_yards","TOTAL YDS",-150,1500],["possession_seconds","POSS TIME",0,5400],
               ["sacks","SACKS",0,30]]

def nfl_game_stats(row,a,h,now):
    block=object(row.get("game_stats"))
    seen=block.get("observed_unix")
    if block.get("confirmed")!=True or not numeric(seen) or seen>now+60 or now-seen>(360 if row.get("state")=="live" else 64800):
        return {}
    selected={}
    teams=object(block.get("teams"))
    for team in [a,h]:
        vals=object(teams.get(team))
        selected[team]={}
        for key,label,lo,hi in NFL_STAT_ROWS:
            v=vals.get(key)
            if numeric(v) and v>=lo and v<=hi:
                selected[team][key]=int(v)
    return selected

def vikings_live_drive(c,g,demo_mode):
    d=g.get("drive_detail",{})
    owner=d.get("team","")
    moment=g.get("moment",{})
    if not d.get("play") and moment:
        scoring_detail(c,moment,"LAST SCORE",demo_mode)
        return
    title=(owner+" DRIVE / LAST PLAY") if owner else "LATEST PLAY"
    rail(c,title,d.get("clock","") or "LIVE",demo_mode,identity_colour(g["sport"],owner or g["h"]),"#100919")
    if d.get("start") or "plays" in d or "yards" in d:
        left="START "+d["start"] if d.get("start") else "START N/A"
        plays=str(d["plays"])+" PLAYS" if "plays" in d else ""
        yards=str(d["yards"])+" YDS" if "yards" in d else ""
        c.text(left,9,10,font="4x5",color=DIM)
        if plays:
            c.text(plays,96,10,font="4x5",color=WHITE,align="center")
        if yards:
            c.text(yards,182,10,font="4x5",color=GOLD,align="right")
    else:
        c.text(clipped(c,g["drive"] or "DRIVE INFO NOT AVAILABLE",174,"4x5"),9,10,font="4x5",color=DIM)
    if d.get("play"):
        headline=d["play"]
        face="5x7" if c.text_width(headline,font="5x7")<=174 else "4x5"
        c.text(clipped(c,headline,174,face),9,17,font=face,color=WHITE)
        if d.get("detail"):
            c.text(clipped(c,d["detail"],174,"4x5"),9,26,font="4x5",color=GOLD)
    else:
        c.text("LATEST PLAY NOT AVAILABLE",96,20,font="4x5",color=DIM,align="center")

def stat_value(v,key):
    if v==None:
        return "--"
    if key=="possession_seconds":
        return str(v//60)+":"+("0" if v%60<10 else "")+str(v%60)
    return str(v)

def vikings_live_stats(c,g,demo_mode,tick):
    data=g.get("game_stats",{})
    away,home=g["a"],g["h"]
    av,hv=data.get(away,{}),data.get(home,{})
    c.fill("#09090D")
    c.text(away,9,1,font="4x5",color=identity_colour(g["sport"],away))
    c.text("GAME STATS",96,1,font="4x5",color=WHITE,align="center")
    c.text(home,151 if demo_mode else 183,1,font="4x5",color=identity_colour(g["sport"],home),align="right")
    if demo_mode:
        c.text("DEMO",183,1,font="4x5",color=GOLD,align="right")
    c.line(8,7,183,7,"#382A47")
    if not av and not hv:
        c.text("NO VERIFIED GAME STATS",96,18,font="4x5",color=DIM,align="center")
        return
    # Passing, rushing and turnovers stay visible. Rotate other provided metrics.
    optional=[r for r in NFL_STAT_ROWS[2:] if r[0]!="turnovers" and (r[0] in av or r[0] in hv)]
    fixed=[NFL_STAT_ROWS[0],NFL_STAT_ROWS[1],optional[tick%len(optional)] if optional else NFL_STAT_ROWS[2],NFL_STAT_ROWS[3]]
    for i in range(len(fixed)):
        key,label,_,_=fixed[i]
        y=9+i*6
        if i%2==0:
            c.rect(8,y,183,y+4,fill="#17131D")
        c.text(stat_value(av.get(key),key),30,y,font="4x5",color=identity_colour(g["sport"],away),align="center")
        c.text(label,96,y,font="4x5",color=DIM,align="center")
        c.text(stat_value(hv.get(key),key),162,y,font="4x5",color=identity_colour(g["sport"],home),align="center")

def nfl_td_scorers(row,a,h,av,hv,now):
    summary=object(row.get("touchdown_scorers"))
    seen=summary.get("observed_unix")
    if summary.get("confirmed")!=True or not numeric(seen) or seen>now+60 or now-seen>64800:
        return {}
    teams=object(summary.get("teams"))
    result={}
    for team,score in [(a,av),(h,hv)]:
        if team not in teams or type(teams[team])!="list":
            continue
        grouped={}
        for r in teams[team]:
            item=object(r)
            name=safe(item.get("name"),28)
            count=item.get("count")
            if name and numeric(count) and count>=1 and count<=20:
                grouped[name]=grouped.get(name,0)+int(count)
        total=0
        for count in grouped.values():
            total+=count
        if total*6<=score:
            result[team]=[[n,grouped[n]] for n in grouped]
    return result

def td_sort(row):
    return [-row[1],row[0]]

def vikings_final_summary(c,g,demo_mode,turn):
    scorers=g.get("td_scorers",{})
    stat=g.get("game_stats",{})
    has_stats=bool(stat.get(g["a"],{})) or bool(stat.get(g["h"],{}))
    if not scorers or (has_stats and turn%2==1):
        vikings_live_stats(c,g,demo_mode,turn//2)
        return
    left=sorted(scorers.get(g["a"],[]),key=td_sort)
    right=sorted(scorers.get(g["h"],[]),key=td_sort)
    pages=max(1,(max(len(left),len(right))+3)//4)
    page=(turn//2 if has_stats else turn)%pages
    c.fill("#100919")
    c.line(8,7,183,7,"#382A47")
    c.line(95,9,95,31,"#382A47")
    c.text(g["a"],9,1,font="4x5",color=identity_colour(g["sport"],g["a"]))
    c.text("TD SCORERS",96,1,font="4x5",color=WHITE,align="center")
    c.text(g["h"],151 if demo_mode else 183,1,font="4x5",color=identity_colour(g["sport"],g["h"]),align="right")
    if demo_mode:
        c.text("DEMO",183,1,font="4x5",color=GOLD,align="right")
    if pages>1:
        c.text(str(page+1)+"/"+str(pages),42,1,font="3x4",color=DIM,align="right")
    for team,rows,x in [(g["a"],left,9),(g["h"],right,102)]:
        visible=rows[page*4:page*4+4]
        if not visible:
            status="NO MORE LISTED" if rows else "NO TD" if team in scorers else "NOT AVAILABLE"
            c.text(status,x,17,font="4x5",color=DIM)
        for i,(name,count) in enumerate(visible):
            y=9+i*6
            if i%2==0:
                c.rect(x-1,y,x+80,y+4,fill="#1A1123")
            c.text(clipped(c,name,64,"4x5"),x,y,font="4x5",color=WHITE)
            c.text(str(count),x+80,y,font="4x5",color=identity_colour(g["sport"],team),align="right")

def goal_time_key(row):
    return [row[0],row[1],row[2]]

def football_scorers(row,a,h,av,hv,now):
    rugby=row.get("sport")=="rugby"
    payload=object(row.get("rugby_scores" if rugby else "goal_scorers"))
    weights={"try":5,"conversion":2,"penalty_goal":3,"drop_goal":3,"penalty_try":7} if rugby else {"goal":1,"penalty_goal":1,"own_goal":1}
    seen=payload.get("observed_unix")
    if payload.get("confirmed")!=True or not numeric(seen) or seen>now+60 or now-seen>(360 if row.get("state")=="live" else 64800):
        return {}
    teams={a:[],h:[]}
    used={}
    for raw in array(payload.get("goals")):
        event=object(raw)
        team=safe(event.get("team"),4)
        name=safe(event.get("player"),28)
        minute=event.get("minute")
        extra=event.get("stoppage",0)
        ident=event.get("id")
        kind=event.get("kind","try" if rugby else "goal")
        if kind=="penalty_try" and not name:
            name="PEN-TRY"
        if event.get("confirmed")!=True or team not in teams or not name or type(ident)!="string" or not ident or ident in used or not numeric(minute) or minute<1 or minute>120 or not numeric(extra) or extra<0 or extra>30 or kind not in weights:
            continue
        used[ident]=True
        teams[team].append([int(minute),int(extra),name,kind])
    for team,score in [(a,av),(h,hv)]:
        points=0
        for entry in teams[team]:
            points+=weights[entry[3]]
        if points>score:
            teams.pop(team)
    return teams

def football_goal_card(c,g,demo_mode,turn):
    data=g.get("goal_scorers",{})
    if not data and g.get("moment"):
        scoring_detail(c,g["moment"],"LAST SCORE" if g["sport"]=="rugby" else "LAST GOAL",demo_mode)
        return
    a,h=g["a"],g["h"]
    rugby=g["sport"]=="rugby"
    left=sorted(data.get(a,[]),key=goal_time_key)
    right=sorted(data.get(h,[]),key=goal_time_key)
    count=max(1,(max(len(left),len(right))+3)//4)
    page=turn%count
    c.fill("#090E10")
    c.line(8,7,183,7,"#354340")
    c.line(95,9,95,31,"#354340")
    c.text(a,9,1,font="4x5",color=identity_colour(g["sport"],a))
    c.text("RUGBY SCORERS" if rugby else "GOAL SCORERS",96,1,font="4x5",color=WHITE,align="center")
    c.text(h,151 if demo_mode else 183,1,font="4x5",color=identity_colour(g["sport"],h),align="right")
    if demo_mode:
        c.text("DEMO",183,1,font="4x5",color=GOLD,align="right")
    if count>1:
        c.text(str(page+1)+"/"+str(count),42,1,font="3x4",color=DIM,align="right")
    for team,rows,x,score in [(a,left,9,g["as"]),(h,right,102,g["hs"])]:
        visible=rows[page*4:page*4+4]
        if not visible:
            c.text(("NO POINTS" if rugby else "NO GOALS") if score==0 else "NO MORE LISTED" if rows else "NOT AVAILABLE",x,17,font="4x5",color=DIM)
        for i,(minute,extra,name,kind) in enumerate(visible):
            y=9+i*6
            if i%2==0:
                c.rect(x-1,y,x+80,y+4,fill="#172026")
            suffix={"try":"T","conversion":"C","penalty_goal":"P","drop_goal":"D","penalty_try":"PT"}.get(kind,"") if rugby else ("P" if kind=="penalty_goal" else "OG" if kind=="own_goal" else "")
            stamp=str(minute)+("+"+str(extra) if extra else "")+"'"+suffix
            spare=78-c.text_width(stamp,font="4x5")-4
            c.text(clipped(c,name,spare,"4x5"),x,y,font="4x5",color=WHITE)
            c.text(stamp,x+80,y,font="4x5",color=GOLD,align="right")

def redzone_position(row,a,h):
    if not situation(row,a,h):
        return ""
    st=object(row.get("situation"))
    poss=safe(st.get("possession"),4)
    side=safe(st.get("yard_team"),4)
    yard=st.get("yard_line")
    if poss in [a,h] and side in [a,h] and poss!=side and numeric(yard) and yard>=1 and yard<=20:
        return poss+" @ "+side+" "+str(int(yard))
    return ""

def lakers_conference(row,now):
    info = row.get("nba_conference_position")
    if type(info)!="dict" or info.get("team")!="LAL" or info.get("conference")!="west":
        return ""
    n,t = info.get("position"),info.get("observed_unix")
    if not numeric(n) or n<1 or n>15 or not numeric(t) or now-t>86400 or t>now+60:
        return ""
    return "LAKERS / WEST " + ("T" if info.get("tied")==True else "") + str(int(n))

# Original compact redraws of circuit outlines, not tracking or imported artwork.
TRACKS = {
    "BAHRAIN": [[1,13],[3,10],[5,2],[7,0],[12,3],[17,4],[17,6],[23,9],[21,10],[11,10],[8,12],[31,12],[32,10],[30,8],[25,7],[24,5],[27,1],[30,2],[42,12],[40,13],[1,13]],
    "YAS MARINA": [[0,12],[2,9],[8,5],[14,3],[17,0],[41,9],[42,10],[37,11],[27,10],[24,11],[23,13],[19,13],[19,3],[15,3],[13,5],[13,10],[11,10],[10,8],[7,8],[4,13],[1,13],[0,12]],
    "SILVERSTONE": [[11,0],[21,4],[22,6],[21,7],[25,10],[22,11],[26,12],[37,4],[34,3],[33,2],[35,2],[39,3],[42,5],[43,10],[41,11],[31,13],[28,13],[25,12],[23,13],[21,13],[18,11],[5,8],[1,6],[1,5],[8,3],[8,2],[11,0]],
}

def f1_verified_table(row,key,now):
    table=object(row.get(key))
    seen=table.get("observed_unix")
    if table.get("confirmed")!=True or not numeric(seen) or seen>now+60 or now-seen>(3*86400 if key=="starting_grid" else 14*86400):
        return []
    rows=[]
    used={}
    codes={}
    for raw in array(table.get("rows"))[:30]:
        q=object(raw)
        rank=q.get("rank",q.get("position"))
        name=safe(q.get("name",q.get("driver","")),22)
        code=safe(q.get("code"),3)
        points=q.get("points")
        if not numeric(rank) or rank<1 or rank>30 or rank in used or not name:
            continue
        code=code or ("HAM" if name in ["HAMILTON","LEWIS HAMILTON"] else name if key=="constructors_standings" else name[:3])
        if code in codes:
            continue
        if key!="starting_grid" and (not numeric(points) or points<0 or points>2000):
            continue
        used[rank]=True
        codes[code]=True
        rows.append([int(rank),code,name,int(points) if key!="starting_grid" else None])
    return sorted(rows)

def f1_weather(row,now):
    data=object(row.get("weather"))
    seen=data.get("observed_unix")
    if data.get("confirmed")!=True or not numeric(seen) or seen>now+60 or now-seen>600:
        return {}
    out={}
    for key in ["air_c","track_c"]:
        val=data.get(key)
        if numeric(val) and val>=-20 and val<=95:
            out[key]=int(val)
    if type(data.get("rain"))=="bool":
        out["rain"]=data["rain"]
    chance=data.get("rain_chance_pct")
    if numeric(chance) and chance>=0 and chance<=100:
        out["rain_chance"]=int(chance)
    return out

def f1_gap_text(q,pos,session):
    if session=="qualifying":
        if pos==1:
            return "BEST"
        gap=q.get("qualifying_gap_ms")
        if not numeric(gap) or gap<0 or gap>120000:
            return "--"
        sec=int(gap)//1000
        ms=int(gap)%1000
        return "+"+str(sec)+"."+("00" if ms<10 else "0" if ms<100 else "")+str(ms)
    if pos==1:
        return "LEAD"
    laps=q.get("laps_down")
    if numeric(laps) and laps>=1 and laps<=100:
        return "+"+str(int(laps))+"L"
    ms=q.get("gap_leader_ms")
    if not numeric(ms) or ms<0 or ms>7200000:
        return "--"
    seconds=int(ms)//1000
    if seconds>=60:
        return "+"+str(seconds//60)+":"+("0" if seconds%60<10 else "")+str(seconds%60)
    return "+"+str(seconds)+"."+str((int(ms)%1000)//100)+"S"

def f1_candidate(row,now,focus,pre_window=86400):
    session=row.get("session")
    if focus!="Auto" or session not in ["race","qualifying","sprint"] or row.get("cancelled")==True or row.get("postponed")==True:
        return None
    state,title = row.get("state"),safe(row.get("race_name"),24)
    start,seen=row.get("start_unix"),row.get("updated_unix")
    if state not in ["pre","live","final"] or not title or not numeric(start) or not numeric(seen) or seen>now+60:
        return None
    if state=="live" and (now-seen>360 or now-start>21600 or start-now>900):
        return None
    if state=="pre" and (start<now or start-now>pre_window):
        return None
    if state=="final" and (start>now or now-seen>64800):
        return None
    total,done=row.get("scheduled_laps"),row.get("laps_completed")
    lap_ok=numeric(total) and numeric(done) and 1<=total and total<=100 and 0<=done and done<=total
    phase=row.get("race_status")
    names=[]
    ranks=[]
    top={}
    order={}
    gaps={}
    ham=None
    for pos in array(row.get("positions"))[:24]:
        q=object(pos)
        n,driver,tag=q.get("position"),safe(q.get("driver"),16),safe(q.get("code"),3)
        if not numeric(n) or not 1<=n or n>24 or not driver or n in ranks:
            continue
        ranks.append(n)
        names.append(driver)
        order[int(n)]=tag or ("HAM" if driver in ["HAMILTON","LEWIS HAMILTON"] else driver[:3])
        gaps[int(n)]=f1_gap_text(q,int(n),session)
        if n<=3:
            top[int(n)]=driver
        if (tag=="HAM" and driver in ["HAMILTON","LEWIS HAMILTON"]) or driver=="LEWIS HAMILTON":
            ham=int(n)
    base_rank=2 if state=="live" else 8 if state=="pre" else 9
    if state=="live" and row.get("importance")=="major":
        base_rank=1
    return {"sport":"f1","state":state,"rank":base_rank,"order":start if state=="pre" else -seen,
        "start":start,"session":session,"session_clock":safe(row.get("session_clock"),10),
        "segment":safe(row.get("segment"),12),
        "a":"","h":"","key":False,"race":title,"top":top,"order_grid":order,"ham":ham,"gaps":gaps,
        "grid":f1_verified_table(row,"starting_grid",now),
        "driver_table":f1_verified_table(row,"drivers_standings",now),
        "constructor_table":f1_verified_table(row,"constructors_standings",now),
        "weather":f1_weather(row,now),"localdate":safe(row.get("local_date"),12),
        "laps":[int(done),int(total)] if lap_ok else [],"kickoff":safe(row.get("kickoff_uk"),12),
        "phase":phase if phase in ["SC","VSC","RED"] else "",
        "mapkey":safe(row.get("circuit_id"),24),"outline":row.get("outline")}

NBA_LEADER_STATS=[["points","PTS",150],["rebounds","REB",70],["assists","AST",60],["steals","STL",25],["blocks","BLK",25]]

def nba_game_leaders(row,a,h,now):
    block=object(row.get("nba_leaders"))
    seen=block.get("observed_unix")
    if block.get("confirmed")!=True or not numeric(seen) or seen>now+60 or now-seen>(360 if row.get("state")=="live" else 64800):
        return {}
    out={}
    teams=object(block.get("teams"))
    for team in [a,h]:
        info=object(teams.get(team))
        out[team]={}
        for key,label,maximum in NBA_LEADER_STATS:
            record=object(info.get(key))
            name=safe(record.get("name"),30)
            value=record.get("value")
            if name and numeric(value) and value>=0 and value<=maximum:
                out[team][key]=[name,int(value)]
    return out

def nba_leader_name(c,name,limit):
    if c.text_width(name,font="4x5")<=limit:
        return name
    names=name.split(" ",1)
    reduced=names[0][0]+" "+names[1] if len(names)>1 else name
    return clipped(c,reduced,limit,"4x5")

def lakers_leaders_card(c,g,demo_mode,turn):
    data=g.get("nba_leaders",{})
    a,h=g["a"],g["h"]
    left,right=data.get(a,{}),data.get(h,{})
    c.fill("#100D0A")
    c.text(a,9,1,font="4x5",color=identity_colour("nba",a))
    c.text("STAT LEADERS",96,1,font="4x5",color=WHITE,align="center")
    c.text(h,151 if demo_mode else 183,1,font="4x5",color=identity_colour("nba",h),align="right")
    if demo_mode:
        c.text("DEMO",183,1,font="4x5",color=GOLD,align="right")
    c.line(8,7,183,7,"#514536")
    if not left and not right:
        c.text("NO VERIFIED PLAYER STATS",96,18,font="4x5",color=DIM,align="center")
        return
    extra=[r for r in NBA_LEADER_STATS[3:] if r[0] in left or r[0] in right]
    display=NBA_LEADER_STATS[:3]+([extra[turn%len(extra)]] if extra else [])
    for i,(key,label,_) in enumerate(display):
        y=9+i*6
        if i%2==0:
            c.rect(8,y,183,y+4,fill="#211C16")
        arow=left.get(key)
        hrow=right.get(key)
        c.text(label,96,y,font="4x5",color=DIM,align="center")
        if arow:
            c.text(nba_leader_name(c,arow[0],45),9,y,font="4x5",color=WHITE)
            c.text(str(arow[1]),74,y,font="4x5",color=identity_colour("nba",a),align="right")
        else:
            c.text("--",74,y,font="4x5",color=DIM,align="right")
        if hrow:
            c.text(nba_leader_name(c,hrow[0],45),118,y,font="4x5",color=WHITE)
            c.text(str(hrow[1]),183,y,font="4x5",color=identity_colour("nba",h),align="right")
        else:
            c.text("--",183,y,font="4x5",color=DIM,align="right")

def track(g):
    points=TRACKS.get(g["mapkey"])
    if points!=None:
        return points
    raw=array(g["outline"])
    if len(raw)<4 or len(raw)>48:
        return []
    for pt in raw:
        if type(pt)!="list" or len(pt)!=2 or not numeric(pt[0]) or not numeric(pt[1]) or pt[0]<0 or pt[0]>43 or pt[1]<0 or pt[1]>13:
            return []
    return raw if raw[0]==raw[-1] else raw+[raw[0]]

def draw_f1(c,g,demo_mode):
    state=g["state"]
    laps=g["laps"]
    status="RACE DAY" if state=="pre" else "RACE RESULT" if state=="final" else (g["phase"] or "LIVE")
    if state=="live" and laps:
        status=(g["phase"]+" / " if g["phase"] else "")+str(laps[1]-laps[0])+" TO GO"
    if state in ["pre","final"]:
        rail(c,g["race"],status,demo_mode,"#F37B67","#0E090A")
        c.image("assets/marks/f1-series.png",8,15,42,11)
        c.line(57,10,57,29,LINE)
        if state=="pre":
            shape=track(g)
            if shape:
                for i in range(1,len(shape)):
                    a,b=shape[i-1],shape[i]
                    c.line(int(a[0])+65,int(a[1])+12,int(b[0])+65,int(b[1])+12,"#FFAA92")
            else:
                c.text("MAP N/A",88,18,font="4x5",color=DIM,align="center")
            c.text("RACE START",148,11,font="4x5",color=DIM,align="center")
            c.text(g["kickoff"] or "TIME TBD",148,21,font="5x7",color=WHITE,align="center")
        else:
            for pos in [1,2,3]:
                if pos in g["top"]:
                    y=10+(pos-1)*7
                    c.text("P"+str(pos),63,y,font="4x5",color=GOLD)
                    c.text(clipped(c,g["order_grid"].get(pos,g["top"][pos]),50,"4x5"),81,y,font="4x5",color=WHITE)
            if not g["top"]:
                c.text("RESULT N/A",99,17,font="4x5",color=DIM,align="center")
            c.text("HAMILTON",164,11,font="4x5",color=DIM,align="center")
            c.text("P"+str(g["ham"]) if g["ham"]!=None else "--",164,19,font="7x10",color=GOLD,align="center")
        return
    rail(c,g["race"],status,demo_mode,"#F37B67","#0E090A","assets/marks/f1-series.png")
    c.line(58,11,58,29,LINE)
    c.line(140,11,140,29,LINE)
    shape=track(g)
    if shape:
        for i in range(1,len(shape)):
            a,b=shape[i-1],shape[i]
            c.line(int(a[0])+8,int(a[1])+10,int(b[0])+8,int(b[1])+10,"#FFAA92")
        c.rect(int(shape[0][0])+8,int(shape[0][1])+10,int(shape[0][0])+9,int(shape[0][1])+11,fill=GOLD)
    else:
        c.text("MAP N/A",31,16,font="4x5",color=DIM,align="center")
    lap_line=("LAPS "+str(laps[0])+"/"+str(laps[1])) if laps and state!="pre" else ""
    c.text(lap_line or ("LAPS N/A" if state=="live" else "CIRCUIT"),31,26,font="4x5",color=GOLD if lap_line else DIM,align="center")
    if state=="pre":
        c.text(g["kickoff"] or "TIME TBD",99,17,font="5x7",color=WHITE,align="center")
    elif g["top"]:
        for i in range(1,4):
            if i in g["top"]:
                c.text("P"+str(i),63,10+(i-1)*7,font="4x5",color=GOLD)
                c.text(clipped(c,g["top"][i],58,"4x5"),78,10+(i-1)*7,font="4x5",color=WHITE)
    else:
        c.text("ORDER N/A",99,17,font="4x5",color=DIM,align="center")
    c.text("HAMILTON",164,11,font="4x5",color=DIM,align="center")
    c.text("P"+str(g["ham"]) if g["ham"]!=None and state!="pre" else "--",164,19,font="7x10",color=WHITE,align="center")

def f1_sample(now):
    drivers=[["NOR","NORRIS"],["LEC","LECLERC"],["PIA","PIASTRI"],["RUS","RUSSELL"],["HAM","LEWIS HAMILTON"],["VER","VERSTAPPEN"],["ANT","ANTONELLI"],["ALB","ALBON"],
             ["SAI","SAINZ"],["ALO","ALONSO"]]
    return {"sport":"f1","session":"race","state":"live","importance":"major","race_name":"SILVERSTONE",
            "circuit_id":"SILVERSTONE","start_unix":now-4600,"updated_unix":now-10,
            "scheduled_laps":52,"laps_completed":32,"kickoff_uk":"15:00 BST","local_date":"12 JUL",
            "positions":[{"driver":name,"code":code,"position":i+1,"gap_leader_ms":[0,1730,4200,6800,10200,13300,16500,21600,27800,32200][i],"qualifying_gap_ms":[0,120,185,267,314,402,511,618,823,997][i]} for i,(code,name) in enumerate(drivers)],
            "starting_grid":{"confirmed":True,"observed_unix":now-3600,"rows":[{"rank":i+1,"name":name,"code":code} for i,(code,name) in enumerate(drivers)]},
            "drivers_standings":{"confirmed":True,"observed_unix":now-300,"rows":[{"rank":i+1,"name":name,"code":code,"points":[203,191,185,163,142,139,87,65,49,37][i]} for i,(code,name) in enumerate(drivers)]},
            "constructors_standings":{"confirmed":True,"observed_unix":now-300,"rows":[{"rank":i+1,"name":name,"points":pts} for i,(name,pts) in enumerate([("MCLAREN",388),("FERRARI",333),("MERCEDES",250),("RED BULL",186),("WILLIAMS",114),("ASTON MARTIN",54),("ALPINE",36),("HAAS",31),("RACING BULLS",29),("AUDI",18),("CADILLAC",10)])]},
            "weather":{"confirmed":True,"observed_unix":now-45,"air_c":24,"track_c":36,"rain":False}}

def f1_progress(c,g,demo_mode):
    if g==None:
        neutral(c,"F1","SELECT AUTO COVERAGE",demo_mode)
        return
    state,laps=g["state"],g["laps"]
    phase={"SC":"SAFETY CAR","VSC":"VIRTUAL SC","RED":"RED FLAG"}.get(g["phase"],"LIVE") if state=="live" else ("FINAL" if state=="final" else "PRE-RACE")
    rail(c,"RACE PROGRESS",phase,demo_mode,"#F37B67","#0E090A")
    if state=="pre":
        c.text(g["race"],96,11,font="5x7",color=WHITE,align="center")
        c.text(g["kickoff"] or "UK TIME TBD",96,23,font="5x7",color=GOLD,align="center")
        return
    c.text(clipped(c,g["race"],112,"5x7"),9,12,font="5x7",color=WHITE)
    if not laps:
        c.text("LAP DATA UNAVAILABLE",9,24,font="4x5",color=DIM)
        return
    done,total=laps
    weather=g.get("weather",{})
    if state=="live" and weather:
        c.fill("#0E090A")
        rail(c,"RACE PROGRESS",phase,demo_mode,"#F37B67","#0E090A")
        c.text(str(done)+"/"+str(total)+" LAPS",9,11,font="4x5",color=GOLD)
        c.text(str(total-done)+" LEFT",113,11,font="4x5",color=WHITE,align="right")
        c.rect(9,22,113,28,fill=LINE)
        if done:
            c.rect(9,22,8+105*done//total,28,fill="#F37B67")
        c.line(121,10,121,29,LINE)
        if "air_c" in weather:
            c.text("AIR "+str(weather["air_c"])+"C",128,10,font="4x5",color=WHITE)
        if "track_c" in weather:
            c.text("TRACK "+str(weather["track_c"])+"C",128,17,font="4x5",color=WHITE)
        if "rain" in weather:
            c.text("WET" if weather["rain"] else "DRY",128,24,font="4x5",color="#8EB7FF" if weather["rain"] else GOLD)
        elif "rain_chance" in weather:
            c.text("RAIN "+str(weather["rain_chance"])+"%",128,24,font="4x5",color=GOLD)
        return
    c.text(str(done)+"/"+str(total)+" LAPS",182,12,font="5x7",color=GOLD,align="right")
    c.rect(9,23,123,28,fill=LINE)
    if done:
        c.rect(9,23,8+115*done//total,28,fill="#F37B67")
    c.text(str(total-done)+" TO GO" if state=="live" else "FINISH",182,23,font="4x5",color=WHITE,align="right")

def f1_order(c,g,demo_mode,title=""):
    if g==None:
        neutral(c,"F1","SELECT AUTO COVERAGE",demo_mode)
        return
    state=g["state"]
    rail(c,title or ("F1 RUNNING ORDER" if state!="final" else "F1 CLASSIFICATION"),"TOP 8",demo_mode,"#F37B67","#0E090A")
    order=g["order_grid"]
    if state in ["live","final"] and g["session"]=="qualifying" and order:
        rows=[[pos,order[pos],g.get("gaps",{}).get(pos,"--")] for pos in sorted(order.keys())]
        f1_compact_table(c,"QUALIFYING ORDER","GAP TO BEST",rows,demo_mode,True)
        return
    if state=="live" and g["session"] in ["race","sprint"] and order:
        rows=[[pos,order[pos],g.get("gaps",{}).get(pos,"--")] for pos in sorted(order.keys())]
        f1_compact_table(c,"RUNNING ORDER","GAP TO P1",rows,demo_mode,True)
        return
    if state=="pre" or not order:
        c.text("ORDER NOT AVAILABLE YET",96,18,font="5x7",color=DIM,align="center")
        return
    for i in range(8):
        pos=i+1
        x=9+(i%4)*44
        y=12+(i//4)*10
        if pos in order:
            highlighted=pos==g["ham"]
            if highlighted:
                c.rect(x-1,y-2,x+41,y+6,fill="#30201C")
            c.text("P"+str(pos),x,y,font="4x5",color=GOLD if highlighted else DIM)
            c.text(clipped(c,order[pos],22,"4x5"),x+15,y,font="4x5",color=GOLD if highlighted else WHITE)

def f1_compact_table(c,title,status,rows,demo_mode,hamilton=False,turn=0,rotate=False):
    if not rows:
        neutral(c,title,"NOT VERIFIED YET",demo_mode)
        return
    display=rows[:8]
    pages=max(1,(max(0,len(rows)-4)+3)//4) if rotate else 1
    page=turn%pages if rotate else 0
    if rotate and len(rows)>4:
        tail=rows[4:]
        first=max(0,min(page*4,len(tail)-4))
        display=rows[:4]+tail[first:first+4]
    elif hamilton and not any([r[1]=="HAM" for r in display]):
        ham=[r for r in rows if r[1]=="HAM"]
        if ham:
            display=display[:7]+ham[:1]
    rail(c,title,(status+" "+str(page+1)+"/"+str(pages)) if rotate and pages>1 else status,demo_mode,"#F37B67","#0E090A")
    c.line(95,8,95,31,LINE)
    for i,(rank,code,value) in enumerate(display):
        x=9+(i//4)*93
        y=9+(i%4)*6
        highlighted=hamilton and code=="HAM"
        if i%2==0 or highlighted:
            c.rect(x-1,y,x+80,y+4,fill="#3B2921" if highlighted else "#211719")
        c.text(str(rank),x+11,y,font="4x5",color=GOLD if highlighted else DIM,align="right")
        c.text(clipped(c,code,44 if value!="" else 66,"4x5"),x+16,y,font="4x5",color=GOLD if highlighted else WHITE)
        if value!="":
            c.text(clipped(c,value,37,"4x5"),x+80,y,font="4x5",color=GOLD if highlighted else DIM,align="right")

def f1_championship(c,g,demo_mode,constructors=False,turn=0):
    field="constructor_table" if constructors else "driver_table"
    rows=g.get(field,[])
    display=[[rank,code if not constructors else name,str(points)] for rank,code,name,points in rows]
    f1_compact_table(c,"CONSTRUCTORS" if constructors else "DRIVERS STANDINGS","PTS",display,demo_mode,not constructors,turn,constructors)

def f1_grid_card(c,g,demo_mode):
    rows=[[rank,code,""] for rank,code,name,_ in g.get("grid",[])]
    f1_compact_table(c,"STARTING GRID","RACE GRID",rows,demo_mode,True)

def f1_next_races(c,env,g,now,turn,demo_mode):
    known={}
    rows=[]
    for item in array(env.get("f1_calendar"))[:40]:
        row=object(item)
        start=row.get("start_unix")
        name=safe(row.get("race_name"),24)
        if row.get("confirmed")!=True or not numeric(start) or start<now or start-now>370*86400 or not name or name in known:
            continue
        known[name]=True
        rows.append([int(start),name,safe(row.get("local_date"),12),safe(row.get("kickoff_uk"),12)])
    if not rows and g["state"]=="pre":
        rows.append([int(g["start"]),g["race"],g.get("localdate",""),g["kickoff"]])
    rows=sorted(rows)
    pages=max(1,(len(rows)+3)//4)
    page=turn%pages
    first=max(0,min(page*4,len(rows)-4))
    rail(c,"F1 RACE CALENDAR",str(page+1)+"/"+str(pages) if pages>1 else "UK TIMES",demo_mode,"#F37B67","#0E090A")
    for i,(_,race,date,when) in enumerate(rows[first:first+4]):
        y=9+i*6
        if i%2==0:
            c.rect(8,y,183,y+4,fill="#211719")
        c.text(clipped(c,race,89,"4x5"),9,y,font="4x5",color=WHITE)
        c.text(clipped(c,date or "DATE TBD",42,"4x5"),118,y,font="4x5",color=DIM,align="center")
        c.text(clipped(c,when or "TBD",48,"4x5"),182,y,font="4x5",color=GOLD,align="right")

def f1_offseason_card(c,env,g,card,now,demo_mode):
    data=object(env.get("f1_offseason"))
    season=data.get("season")
    last=data.get("previous_season")
    verified=data.get("confirmed")==True and numeric(season) and numeric(last) and last==season-1 and season>=1951 and season<=2100
    if card==0:
        rail(c,"FORMULA 1","OFFSEASON",demo_mode,"#F37B67","#0E090A")
        c.image("assets/marks/f1-series.png",8,15,42,11)
        start=data.get("start_unix")
        if verified and numeric(start) and start>=now and start-now<=370*86400:
            c.text(str((start-now+86399)//86400)+" DAYS",111,10,font="9x12",color=GOLD,align="center")
            c.text(clipped(c,str(int(season))+" OPENER / "+safe(data.get("opener"),24),132,"4x5"),111,25,font="4x5",color=WHITE,align="center")
        else:
            c.text("SEASON START NOT SET",116,18,font="4x5",color=DIM,align="center")
        return
    title="DRIVERS CHAMPION" if card==1 else "CONSTRUCTORS CHAMPION"
    rail(c,title,str(int(last)) if verified else "FINAL",demo_mode,"#3EDACB","#0B1114")
    item=object(data.get("driver" if card==1 else "constructor"))
    name=safe(item.get("name"),32)
    points=item.get("points")
    if not verified or not name:
        c.text("CHAMPION NOT VERIFIED",96,18,font="4x5",color=DIM,align="center")
        return
    mercedes=(card==1 and safe(item.get("team"),22)=="MERCEDES") or (card==2 and name=="MERCEDES")
    antonelli=card==1 and safe(item.get("code"),3)=="ANT" and last==2026
    if antonelli:
        c.image("assets/f1-antonelli.png",8,9)
    elif card==2 and mercedes:
        c.image("assets/f1-mercedes-mark.png",8,9,22,22)
    if mercedes and last==2026:
        c.image("assets/f1-mercedes-w17.png",119,12,64,18)
    middle=76 if mercedes and last==2026 else 105
    top=name.split(" ")
    display_name=top[-1] if card==1 and len(top)>1 else name
    c.text(clipped(c,display_name,82 if mercedes and last==2026 else 130,"6x8"),middle,11,font="6x8",color="#3EDACB" if mercedes else WHITE,align="center")
    line=(safe(item.get("team"),22)+" / " if card==1 else "")+(str(int(points))+" PTS" if numeric(points) and points>=0 and points<=2000 else "CHAMPION")
    c.text(clipped(c,line,86 if mercedes and last==2026 else 135,"4x5"),middle,25,font="4x5",color=GOLD,align="center")

def f1_next_head(c,g,now,phase,demo_mode):
    rail(c,"FORMULA 1","OFFSEASON" if phase=="offseason" else "NEXT RACE",demo_mode,"#F37B67","#0E090A")
    c.image("assets/marks/f1-series.png",8,15,42,11)
    c.text(clipped(c,g["race"],130,"6x8"),55,11,font="6x8",color=WHITE)
    days=max(0,(g["start"]-now+86399)//86400)
    c.text(clipped(c,str(days)+" DAYS TO GO / "+(g["kickoff"] or "UK TIME TBD"),128,"4x5"),55,25,font="4x5",color=GOLD)

def candidate(row, now, focus, pre_window=86400, college_all=False, final_window=64800):
    if type(row) != "dict":
        return None
    sport, state = row.get("sport"), row.get("state")
    if sport=="f1":
        return f1_candidate(row,now,focus,pre_window)
    if sport not in SPORTS or state not in ["pre", "live", "final"] or row.get("cancelled")==True or row.get("postponed")==True:
        return None
    a, h = safe(row.get("away"),4), safe(row.get("home"),4)
    if not a or not h or a == h:
        return None
    key = sport == "nfl" and "MIN" in [a,h]
    if (focus == "Minnesota" and not key) or (focus == "Pro football" and sport != "nfl"):
        return None
    starred = a in FAVS[sport] or h in FAVS[sport]
    tier = row.get("importance", "ordinary")
    major = tier == "major"
    if sport in ["soccer","rugby","nba","college"] and not starred and not major and not (sport=="college" and college_all):
        return None
    start, seen = row.get("start_unix"), row.get("updated_unix")
    if not numeric(start) or not numeric(seen) or seen > now + 60:
        return None
    av, hv = row.get("away_score"), row.get("home_score")
    if state == "live":
        if now - seen > 360 or start > now + 900 or now - start > 21600 or not scoreok(av) or not scoreok(hv):
            return None
        p = row.get("period")
        close = sport == "nfl" and numeric(p) and p >= 4 and abs(av - hv) <= 8
        rank = 0 if key else 1 if major else 2 if sport == "soccer" and starred else 3 if close else 4 if starred else 5
    elif state == "pre":
        if now > start or start - now > pre_window:
            return None
        rank = 6 if key else 8 if starred or major else 10
    else:
        if now < start or now - seen > final_window or not scoreok(av) or not scoreok(hv):
            return None
        rank = 7 if key else 9 if starred or major else 11
    gridiron_detail=key or (sport=="college" and ("TEX" in [a,h] or "ARMY" in [a,h]))
    return {"rank":rank,"sport":sport,"state":state,"a":a,"h":h,"as":av,"hs":hv,"key":key,
        "venue_id":safe(row.get("venue"),20),
        "when":safe(row.get("kickoff_uk"),9),"localdate":safe(row.get("local_date"),12),
        "period":safe(row.get("period_label"),6),"clock":safe(row.get("clock"),7),
        "venue":row.get("venue") == "minneapolis","start":start,"order":start if state == "pre" else -seen,
        "drive":situation(row,a,h) if state=="live" and sport in ["nfl","college"] else "",
        "redzone":redzone_position(row,a,h) if state=="live" and sport in ["nfl","college"] else "",
        "drive_detail":nfl_drive_detail(row,a,h,start,now) if state=="live" and gridiron_detail else {},
        "game_stats":nfl_game_stats(row,a,h,now) if state in ["live","final"] and gridiron_detail else {},
        "td_scorers":nfl_td_scorers(row,a,h,av,hv,now) if state=="final" and gridiron_detail else {},
        "goal_scorers":football_scorers(row,a,h,av,hv,now) if sport in ["soccer","rugby"] and state in ["live","final"] else {},
        "nba_leaders":nba_game_leaders(row,a,h,now) if sport=="nba" and state in ["live","final"] else {},
        "game_note":college_game_note(row,now) if sport=="college" else "",
        "moment":scoring_play(row,sport,a,h,av,hv,start,seen,now) if state in ["live","final"] else {},
        "pregame_notes":nfl_game_notes(row,a,h,now) if state=="pre" and gridiron_detail else {},
        "matchup":matchup_info(row,a,h,start,now) if state=="pre" else {},
        "extra":lakers_conference(row,now) if sport=="nba" and "LAL" in [a,h] else ""}

def sortkey(g):
    return [g["rank"],g["order"],g["sport"],g["a"],g["h"]]

def pick(rows,now,focus):
    games = []
    for row in rows[:40]:
        g = candidate(row,now,focus)
        if g != None:
            games.append(g)
    if not games:
        return None
    return sorted(games,key=sortkey)[0]

def rail(c,title,status,demo,accent=MN,base=BG,mark=""):
    c.fill(base)
    c.line(8,8,183,8,LINE)
    c.line(8,8,29,8,accent)
    right = 147 if demo else 183
    title_x=35 if mark else 8
    avail = right - c.text_width(status,font="4x5") - title_x - 14
    clipped=title
    for k in range(len(title)):
        if c.text_width(clipped,font="4x5") <= avail:
            break
        clipped=title[:len(title)-k-1]
    if mark:
        c.image(mark,8,0)
    c.text(clipped,title_x,1,font="4x5",color=DIM)
    c.text(status,right,1,font="4x5",align="right",color=GREEN if status=="LIVE" else DIM)
    if status == "LIVE":
        dot=right-c.text_width(status,font="4x5")-7
        c.rect(dot,2,dot+2,4,fill=GREEN)
    if demo:
        c.line(153,1,153,5,LINE)
        c.text("DEMO",183,1,font="4x5",color=GOLD,align="right")

# Screen-tuned contrast colours, not a claim to reproduce official brand palettes.
# Each side's identity area is independent from the score, so a cleared asset can be
# designed for it later without moving the clock or scores.
TEAM_ACCENTS = {
    "nfl":{"MIN":"#C0A5F8","DET":"#7DD6FF","GB":"#FFD862","CHI":"#FF9A70","PHI":"#85DEC9","DAL":"#A9BDF4",
           "BUF":"#8EB7FF","KC":"#FF9B96","LAR":"#F9D662","SEA":"#ADDF85","TB":"#FF9C9C","BAL":"#C0A5F8"},
    "nba":{"LAL":"#FFDB76","GS":"#8EB7FF","GSW":"#8EB7FF"},
    "soccer":{"DER":"#E7E8EA","ENG":"#FF9B96"},
    "rugby":{"ENG":"#FF9B96"},
    "college":{"TEX":"#FFAC77","ARMY":"#E9D097","NAVY":"#9AB5FA"},
}
TEAM_CAPTIONS = {
    "nfl":{"MIN":"VIKINGS","DET":"LIONS","GB":"PACKERS","CHI":"BEARS","PHI":"EAGLES",
           "DAL":"COWBOYS","BUF":"BILLS","KC":"CHIEFS","LAR":"RAMS","SEA":"SEAHAWKS","TB":"BUCS","BAL":"RAVENS"},
    "nba":{"LAL":"LAKERS","GS":"WARRIORS","GSW":"WARRIORS"},
    "soccer":{"DER":"DERBY","ENG":"ENGLAND"},
    "rugby":{"ENG":"ENGLAND"},
}
# Screen-tuned name and rail colours preserve the team's hue without muddying scores.
NFL_TINTS={
 "ARI":"#F45B73","ATL":"#E74D68","BAL":"#BAA0FF","BUF":"#72A7FF","CAR":"#60CAFF","CHI":"#FF922D","CIN":"#FF792D","CLE":"#FF8342",
 "DAL":"#B0C3E9","DEN":"#FF8A4F","DET":"#63C7FF","GB":"#FFD44C","HOU":"#EF657A","IND":"#84B4FF","JAX":"#59D2CA","KC":"#FF5769",
 "LAC":"#77D6FF","LAR":"#FFDD55","LV":"#D0D3D6","MIA":"#60E2D5","MIN":"#C8A6FF","NE":"#BCC8E0","NO":"#DAC28D","NYG":"#719AFF",
 "NYJ":"#78C6A2","PHI":"#7CCFC5","PIT":"#FFCF39","SEA":"#9DD856","SF":"#FF6772","TB":"#FF6368","TEN":"#81C6FC","WSH":"#E8B749"}
EXTRA_TINTS={
 "nba":{"LAL":"#FFCE48","GSW":"#7AA6FF","BOS":"#62D295","CHI":"#F65169","NYK":"#FFA748",
 "BKN":"#EDF0F3","PHI":"#7EA8FF","MIA":"#F66280","CLE":"#FDBB52","MIL":"#78BDA0","DET":"#F2677A","IND":"#FFD866",
 "TOR":"#EF5977","ATL":"#FF6374","ORL":"#73BFFF","WAS":"#EF6980","CHA":"#82D9DB","DEN":"#FFD26C","MIN":"#83C5FC",
 "OKC":"#73C6FF","POR":"#FF626E","UTA":"#D1F162","PHX":"#FBA65C","LAC":"#F96377","SAC":"#B398FF","DAL":"#83BCFF",
 "HOU":"#F8607B","MEM":"#99BEF1","NOP":"#EDD18F","SAS":"#D4D9E1"},
 "college":{"TEX":"#F39246","ARMY":"#E6C787","NAVY":"#D5AF59","OU":"#DE5874","OSU":"#F05B6E","MICH":"#FFD85F","ORE":"#7CD885","UGA":"#F35D72","ALA":"#F2778D","PSU":"#9EB8F3"},
 "soccer":{"DER":"#EEF0F2","WBA":"#9FB9E8","ENG":"#F2F4FB","FRA":"#9FB7FF"},
 "rugby":{"ENG":"#F3F4F8","FRA":"#9CB9FF"}}

def identity_colour(sport,name):
    key=MARK_ALIASES.get(sport,{}).get(name,name)
    if sport=="nfl":
        return NFL_TINTS.get(key,WHITE)
    return EXTRA_TINTS.get(sport,{}).get(key,TEAM_ACCENTS.get(sport,{}).get(name,WHITE))

# Bundled, panel-sized marks. Missing crests keep the readable type treatment.
TEAM_MARKS = {
    'college':['AFA', 'AKR', 'ALA', 'APP', 'ARIZ', 'ARK', 'ARMY', 'ARST', 'ASU', 'AUB', 'BALL', 'BAY', 'BC', 'BGSU', 'BOIS', 'BUFF', 'BYU', 'CAL', 'CCU', 'CIN', 'CLEM', 'CLT', 'CMU', 'COLO', 'CONN', 'CSU', 'DEL', 'DUKE', 'ECU', 'EMU', 'FAU', 'FIU', 'FLA', 'FRES', 'FSU', 'GASO', 'GAST', 'GT', 'HAW', 'HOU', 'ILL', 'IOWA', 'ISU', 'IU', 'JMU', 'JXST', 'KENN', 'KENT', 'KSU', 'KU', 'LIB', 'LOU', 'LSU', 'LT', 'MASS', 'MD', 'MEM', 'MIA', 'MICH', 'MINN', 'MISS', 'MIZ', 'MOH', 'MOST', 'MRSH', 'MSST', 'MSU', 'MTSU', 'NAVY', 'NCSU', 'ND', 'NDSU', 'NEB', 'NEV', 'NIU', 'NMSU', 'NU', 'ODU', 'OHIO', 'OKST', 'ORE', 'ORST', 'OSU', 'OU', 'PITT', 'PSU', 'PUR', 'RICE', 'RUTG', 'SAC', 'SC', 'SDSU', 'SHSU', 'SJSU', 'SMU', 'STAN', 'SYR', 'TAMU', 'TCU', 'TEM', 'TENN', 'TEX', 'TLSA', 'TOL', 'TROY', 'TTU', 'TULN', 'TXST', 'UAB', 'UCF', 'UCLA', 'UGA', 'UK', 'UL', 'ULM', 'UNC', 'UNLV', 'UNM', 'UNT', 'USA', 'USC', 'USF', 'USM', 'USU', 'UTAH', 'UTEP', 'UTSA', 'UVA', 'VAN', 'VT', 'WAKE', 'WASH', 'WIS', 'WKU', 'WMU', 'WSU', 'WVU', 'WYO'],
    'nba':['ATL', 'BKN', 'BOS', 'CHA', 'CHI', 'CLE', 'DAL', 'DEN', 'DET', 'GSW', 'HOU', 'IND', 'LAC', 'LAL', 'MEM', 'MIA', 'MIL', 'MIN', 'NOP', 'NYK', 'OKC', 'ORL', 'PHI', 'PHX', 'POR', 'SAC', 'SAS', 'TOR', 'UTA', 'WAS'],
    'nfl':['ARI', 'ATL', 'BAL', 'BUF', 'CAR', 'CHI', 'CIN', 'CLE', 'DAL', 'DEN', 'DET', 'GB', 'HOU', 'IND', 'JAX', 'KC', 'LAC', 'LAR', 'LV', 'MIA', 'MIN', 'NE', 'NO', 'NYG', 'NYJ', 'PHI', 'PIT', 'SEA', 'SF', 'TB', 'TEN', 'WSH'],
    'rugby':['ENG', 'FRA', 'IRE', 'SCO'],
    'soccer':['GER', 'ITA', 'NED', 'BIR', 'BLK', 'BOL', 'BRC', 'BUR', 'CAR', 'CHA', 'DER', 'ENG', 'LCN', 'MID', 'MIL', 'NOR', 'PNE', 'POR', 'QPR', 'SHU', 'SOU', 'STK', 'SWA', 'WAT', 'WBA', 'WHU', 'WOL', 'WXM', 'FRA'],
}
MARK_ALIASES = {"nfl":{"JAC":"JAX","WAS":"WSH","OAK":"LV","SD":"LAC","STL":"LAR"},
                "nba":{"GS":"GSW","NO":"NOP","NY":"NYK","SA":"SAS","UTAH":"UTA"},
                "soccer":{"DCFC":"DER","DERB":"DER"}}

def team_mark(sport,name,full=False):
    code=MARK_ALIASES.get(sport,{}).get(name,name)
    mark_dir="assets/marks/full/" if full else "assets/marks/"
    return mark_dir+sport+"-"+code+".png" if code in TEAM_MARKS.get(sport,[]) else ""

def team_name(c, name, away, layout, sport):
    path=team_mark(sport,name,True)
    if path:
        if layout in ["score-wide","score"]:
            c.image(path,7 if away else 158,9,27,18)
        else:
            c.image(path,8 if away else 154,9)
        c.text(name,23 if away else 169,28,font="3x4",color=identity_colour(sport,name),align="center")
        return
    x = 8 if away else 183
    align = "left" if away else "right"
    colour = identity_colour(sport,name)
    nickname = TEAM_CAPTIONS.get(sport,{}).get(name)
    if layout == "pregame":
        font = "9x12" if len(name) <= 3 else "6x8"
        y = 12 if len(name) <= 3 else 15
        c.text(name,x,y,font=font,color=colour,align=align)
        if nickname and c.text_width(nickname,font="4x5")<=34:
            c.text(nickname,x,25,font="4x5",color=DIM,align=align)
    else:
        font = "7x10" if len(name) <= 3 else "6x8"
        c.text(name,x,12 if len(name)<=3 else 14,font=font,color=colour,align=align)
        if nickname and c.text_width(nickname,font="3x4")<=31:
            c.text(nickname,x,24,font="3x4",color=DIM,align=align)
        else:
            width=c.text_width(name,font=font)
            c.line(x if away else x-width+1,27,x+width-1 if away else x,27,colour)

def score_pair(c,g):
    av,hv=int(g["as"]),int(g["hs"])
    face="16x20_bold" if av<100 and hv<100 else "10x14"
    y=10 if av<100 and hv<100 else 13
    c.text(str(av),70,y,font=face,color=WHITE,align="right")
    c.text(str(hv),121,y,font=face,color=WHITE)
    c.line(77,14,77,26,LINE)
    c.line(114,14,114,26,LINE)

def draw(c,g,demo,head=""):
    if g["sport"]=="f1":
        draw_f1(c,g,demo)
        return
    state=g["state"]
    title="MINNEAPOLIS / HOME" if state=="pre" and g["venue"] else SPORTS[g["sport"]]
    status="GAME DAY" if state=="pre" else "LIVE" if state=="live" else "FINAL"
    if state=="pre" and g["key"]:
        vikings_game_day(c,g,demo)
        return
    accent,base = (GOLD,"#100919") if g["key"] else {
        "nfl":("#89C9C0","#090E10"), "nba":("#F5BC54","#100D0A"),
        "college":("#DB895D","#130C08"), "soccer":("#79C2A3","#09120E"),
        "rugby":("#EF8794","#150B10")}.get(g["sport"],(MN,BG))
    # Black negative space keeps the franchises distinct without split-colour backdrops.
    rail(c,head or g["drive"] or g["extra"] or title,status,demo,accent,"#050506")
    c.line(8,8,37,8,identity_colour(g["sport"],g["a"]))
    c.line(154,8,183,8,identity_colour(g["sport"],g["h"]))
    if state=="pre":
        team_name(c,g["a"],True,"pregame",g["sport"])
        team_name(c,g["h"],False,"pregame",g["sport"])
        if g["venue"]:
            c.image("assets/minneapolis-venue.png",46,11)
        mid=116 if g["venue"] else 96
        time=g["when"].split(" ",1)
        stamp=g["localdate"]+(" "+time[1] if len(time)>1 else "")
        c.text(time[0] or "TBD",mid,11,font="7x10",color=WHITE,align="center")
        c.text(stamp,mid,24,font="3x7",color=GOLD if g["key"] else DIM,align="center")
        return
    badge_slot="score-wide" if g["as"]>=100 or g["hs"]>=100 else "score"
    team_name(c,g["a"],True,badge_slot,g["sport"])
    team_name(c,g["h"],False,badge_slot,g["sport"])
    score_pair(c,g)
    c.text("FULL" if state=="final" else g["period"] or "PLAY",96,12,font="4x5",color=DIM if state=="final" else GREEN,align="center")
    timing = "TIME" if state=="final" else g["clock"]
    timing_font = "5x7" if c.text_width(timing,font="5x7") <= 30 else "3x7"
    c.text(timing,96,21,font=timing_font,color=WHITE,align="center")

def neutral(c,title,line,demo):
    rail(c,title,"",demo)
    face="5x7" if c.text_width(line,font="5x7")<=174 else "4x5"
    c.text(clipped(c,line,174,face),96,18,font=face,color=WHITE,align="center")

def sample(now, sport, a, h, state, major=False, home=False):
    game={"sport":sport,"away":a,"home":h,"state":state,
        "situation":{"possession":h,"down":3,"to_go":7,"yard_team":a,"yard_line":23},"start_unix":now+7200 if state=="pre" else now-6500,
        "updated_unix":now-15,"away_score":108 if sport=="nba" else 31 if sport=="college" else 17 if state=="final" else 21,
        "home_score":110 if sport=="nba" else 28 if sport=="college" else 24,
        "period":4,"period_label":"Q4","clock":"06:42","kickoff_uk":"20:25 GMT","local_date":"24 JAN",
        "importance":"major" if major else "ordinary","venue":"minneapolis" if home else ""}
    if sport=="nfl" and "MIN" in [a,h] and state in ["live","final"]:
        game["game_stats"]={"confirmed":True,"observed_unix":now-20,"teams":{
            a:{"passing_yards":193,"rushing_yards":87,"total_yards":280,"first_downs":15,"turnovers":1,"possession_seconds":1537,"sacks":2},
            h:{"passing_yards":245,"rushing_yards":106,"total_yards":351,"first_downs":20,"turnovers":0,"possession_seconds":1681,"sacks":3}}}
        if state=="final":
            game["touchdown_scorers"]={"confirmed":True,"observed_unix":now-20,"teams":{
                a:[{"name":"A ST BROWN","count":1},{"name":"J GIBBS","count":1}],
                h:[{"name":"J JEFFERSON","count":2},{"name":"T HOCKENSON","count":1}]}}
        if state=="live":
            game["drive_summary"]={"confirmed":True,"team":h,"observed_unix":now-16,"start_yard_team":h,"start_yard_line":25,"plays":7,"yards":52}
            game["latest_play"]={"confirmed":True,"occurred_unix":now-25,"clock":"06:42",
                "headline":"3-YD PASS TO J JEFFERSON","detail":"J MCCARTHY / BACK TO DET 23"}
    return game

def demo_match(now,sport,away,home):
    match=sample(now,sport,away,home,"live",major=True)
    match["away_score"]=17 if sport=="rugby" else 1
    match["home_score"]=24 if sport=="rugby" else 2
    match["period_label"]="2H"
    match["clock"]="67:42"
    if sport=="soccer":
        scorers=["J WALLACE","J YATES","N MENDEZ"] if "DER" in [away,home] else ["K MBAPPE","H KANE","B SAKA"]
        match["goal_scorers"]={"confirmed":True,"observed_unix":now-12,"goals":[
            {"id":"demo-g1","team":away,"player":scorers[0],"minute":22,"confirmed":True},
            {"id":"demo-g2","team":home,"player":scorers[1],"minute":38,"confirmed":True},
            {"id":"demo-g3","team":home,"player":scorers[2],"minute":61,"kind":"penalty_goal","confirmed":True}]}
    elif sport=="rugby":
        plays=[(away,"A DUPONT",12,"try"),(away,"T RAMOS",13,"conversion"),(away,"T RAMOS",26,"penalty_goal"),
               (away,"D PENAUD",47,"try"),(away,"T RAMOS",48,"conversion"),
               (home,"T FREEMAN",8,"try"),(home,"F SMITH",9,"conversion"),(home,"M ITOJE",21,"try"),
               (home,"F SMITH",22,"conversion"),(home,"F SMITH",34,"penalty_goal"),(home,"I F WABOSO",60,"try"),(home,"F SMITH",61,"conversion")]
        match["rugby_scores"]={"confirmed":True,"observed_unix":now-12,"goals":[
            {"id":"demo-r"+str(i),"team":team,"player":name,"minute":minute,"kind":kind,"confirmed":True} for i,(team,name,minute,kind) in enumerate(plays)]}
    return match

def demo(c,ctx,focus):
    scene=ctx.inputs.get("scene","Game day")
    now=ctx.now.unix
    secondary = sample(now,"nba","LAL","GS","live")
    if scene=="Offline":
        neutral(c,"FEED OFFLINE","SCORE FEED UNAVAILABLE",True)
        return
    if scene=="Empty":
        neutral(c,"NO FIXTURES","NO FEATURED GAMES",True)
        return
    if scene=="Derby":
        entries=[demo_match(now,"soccer","WBA","DER")]
    elif scene=="England football":
        entries=[demo_match(now,"soccer","FRA","ENG")]
    elif scene=="England rugby":
        entries=[demo_match(now,"rugby","FRA","ENG")]
    elif scene=="Formula 1":
        entries=[f1_sample(now)]
    elif scene=="Lakers":
        secondary["nba_conference_position"]={"team":"LAL","conference":"west","position":3,"observed_unix":now-180}
        entries=[secondary]
    elif scene=="NFL Pulse":
        entries=nfl_demo(now)["events"]
    elif scene=="NFL drive":
        entries=[sample(now,"nfl","GB","CHI","live")]
    elif scene in ["Midweek","Offseason"]:
        entries=[]
    elif scene=="Final":
        entries=[sample(now,"nfl","DET","MIN","final",home=True)]
    else:
        entries=[game_day_sample(now)]
    game=pick(entries,now,focus)
    if game==None:
        neutral(c,"NO FIXTURES","NO FEATURED GAMES",True)
    else:
        draw(c,game,True)

def object(v):
    return v if type(v) == "dict" else {}

def array(v):
    return v if type(v) == "list" else []

def feed(ctx):
    if not APPROVED_FEED:
        return [None,"NOT CONFIGURED","AWAITING APPROVED FEED"]
    ttl = 90
    reply=http.get(APPROVED_FEED,ttl_seconds=ttl)
    envelope=reply.get("json")
    if reply.get("status_code")!=200 or type(envelope)!="dict" or envelope.get("schema") not in [1,2] or type(envelope.get("events"))!="list":
        return [None,"FEED OFFLINE","SCORE FEED UNAVAILABLE"]
    now=ctx.now.unix
    stamped=envelope.get("generated_unix")
    if not numeric(stamped) or stamped>now+60 or now-stamped>360:
        return [None,"FEED STALE","SCORE FEED NOT CURRENT"]
    return [envelope,"",""]

def future_games(envelope,now):
    by_time={}
    for raw in (array(envelope.get("min_schedule")) + array(envelope.get("events")))[:80]:
        row=object(raw)
        start=row.get("start_unix")
        if row.get("sport") != "nfl" or row.get("state") != "pre" or row.get("cancelled") == True or not numeric(start) or start<now or start-now>32*86400*30:
            continue
        a,h=safe(row.get("away"),4),safe(row.get("home"),4)
        if a==h or not a or not h or "MIN" not in [a,h]:
            continue
        by_time[(int(start),a,h)]={"a":a,"h":h,"date":safe(row.get("local_date"),16),"time":safe(row.get("kickoff_uk"),12)}
    return [by_time[k] for k in sorted(by_time.keys())]

def clipped(c,value,maxw,font):
    for i in range(len(value),0,-1):
        if c.text_width(value[:i],font=font) <= maxw:
            return value[:i]
    return ""

# Optional per-event, normalized provider data. TV is US only; kickoff stays UK.
def form_line(form,team):
    results=array(form.get(team))[:5]
    return "".join(results) if results and all([r in ["W","L","D","T"] for r in results]) else ""

def meeting_time(row):
    return -row["start_unix"]

def record_line(teams,team):
    row=object(teams.get(team))
    wins,losses,ties=row.get("wins"),row.get("losses"),row.get("ties",0)
    if not all([type(n)=="int" and n>=0 and n<=25 for n in [wins,losses,ties]]):
        return ""
    return str(wins)+"-"+str(losses)+("-"+str(ties) if ties else "")

def matchup_info(event,a,h,start,now):
    block=object(event.get("matchup"))
    region="UK" if event.get("sport") in ["soccer","rugby"] and ("DER" in [a,h] or "ENG" in [a,h]) else "US"
    tv=object(block.get("uk_tv" if region=="UK" else "us_tv"))
    seen=tv.get("observed_unix")
    channel=""
    if tv.get("region")==region and tv.get("confirmed")==True and numeric(seen) and now-172800<=seen and seen<=now+60:
        channel=safe(tv.get("name"),26)
    form=object(block.get("form"))
    seen=form.get("observed_unix")
    af,hf="",""
    if numeric(seen) and now-172800<=seen and seen<=now+60:
        teams=object(form.get("teams"))
        af,hf=form_line(teams,a),form_line(teams,h)
    history=[]
    used={}
    for raw in array(block.get("meetings"))[:16]:
        row=object(raw)
        ra,rh=safe(row.get("away"),4),safe(row.get("home"),4)
        ts=row.get("start_unix")
        av,hv=row.get("away_score"),row.get("home_score")
        if row.get("state")!="final" or not numeric(ts) or ts<=0 or ts>=min(now,start) or ts in used:
            continue
        if ((ra!=a or rh!=h) and (ra!=h or rh!=a)) or not scoreok(av) or not scoreok(hv):
            continue
        used[ts]=True
        history.append({"start_unix":ts,"a":ra,"h":rh,"as":int(av),"hs":int(hv),"date":safe(row.get("date_label"),13)})
    records=object(block.get("records"))
    seen=records.get("observed_unix")
    teams=object(records.get("teams")) if numeric(seen) and seen>=now-9*86400 and seen<=now+60 else {}
    return {"tv":channel,"tv_region":region,"af":af,"hf":hf,"ar":record_line(teams,a),"hr":record_line(teams,h),
            "history":sorted(history,key=meeting_time)[:2]}

def game_day_sample(now):
    g=sample(now,"nfl","DET","MIN","pre",home=True)
    g["matchup"]={
        "us_tv":{"region":"US","confirmed":True,"name":"FOX","observed_unix":now-100},
        "records":{"observed_unix":now-100,"teams":{"DET":{"wins":9,"losses":5},"MIN":{"wins":10,"losses":4}}},
        "form":{"observed_unix":now-100,"teams":{"DET":["W","L","W","W","W"],"MIN":["W","W","L","W","W"]}},
        "meetings":[
            {"state":"final","away":"DET","home":"MIN","away_score":24,"home_score":27,"start_unix":now-100*86400,"date_label":"14 SEP"},
            {"state":"final","away":"MIN","home":"DET","away_score":20,"home_score":31,"start_unix":now-370*86400,"date_label":"08 DEC"},
        ],
    }
    g["nfl_game_notes"]={"observed_unix":now-300,"injuries":[
        {"team":"MIN","name":"STARTING WR","status":"QUESTIONABLE","confirmed":True},
        {"team":"DET","name":"STARTING CB","status":"OUT","confirmed":True},
        {"team":"MIN","name":"STARTING LT","status":"DOUBTFUL","confirmed":True},
        {"team":"DET","name":"ROTATION DE","status":"QUESTIONABLE","confirmed":True},
        {"team":"MIN","name":"BACKUP LB","status":"QUESTIONABLE","confirmed":True},
        {"team":"DET","name":"BACKUP TE","status":"QUESTIONABLE","confirmed":True},
        {"team":"MIN","name":"ROTATION DT","status":"QUESTIONABLE","confirmed":True},
        {"team":"DET","name":"BACKUP RB","status":"QUESTIONABLE","confirmed":True}],
        "stakes":{"confirmed":True,"text":"WIN TO CLINCH PLAYOFF SPOT"}}
    return g

def vikings_game_day(c,g,demo_mode):
    sport=g["sport"]
    home=g["venue"] and g["h"]=="MIN"
    venue="U.S. BANK STADIUM" if home else "VIKINGS MATCHUP"
    backdrop="assets/us-bank-gameday.png" if home else ""
    if sport=="college":
        venue=("TEXAS MATCHUP" if "TEX" in [g["a"],g["h"]] else "ARMY MATCHUP")
        if g.get("venue_id")=="DKR" and g["h"]=="TEX":
            venue,backdrop="DKR MEMORIAL","assets/dkr-gameday.png"
        elif g.get("venue_id")=="MICHIE" and g["h"]=="ARMY":
            venue,backdrop="MICHIE STADIUM","assets/michie-gameday.png"
    rail(c,venue,"GAME DAY",demo_mode,GOLD,"#07060A")
    if backdrop:
        c.image(backdrop,0,9)
    c.line(8,8,37,8,identity_colour(sport,g["a"]))
    c.line(154,8,183,8,identity_colour(sport,g["h"]))
    m=g["matchup"]
    for away,tag,record in [(True,g["a"],m.get("ar","")),(False,g["h"],m.get("hr",""))]:
        path=team_mark(sport,tag,True)
        if path:
            c.image(path,7 if away else 155,11)
        x=42 if away else 150
        align="left" if away else "right"
        c.text(tag,x,12,font="5x7",color=identity_colour(sport,tag),align=align)
        if record:
            c.text(record,x,23,font="4x5",color=WHITE,align=align)
    when=g["when"].split(" ",1)
    c.text(when[0] or "TBD",96,9,font="7x10",color=WHITE,align="center")
    date=(g["localdate"]+" "+(when[1] if len(when)>1 else "UK")).strip()
    c.text(clipped(c,date,66,"3x4"),96,20,font="3x4",color=DIM,align="center")
    tv="TV "+m["tv"] if m.get("tv") else "US TV TBD"
    c.text(clipped(c,tv,66,"4x5"),96,26,font="4x5",color=GOLD,align="center")

def vikings_pregame_context(c,g,demo_mode):
    m=g["matchup"]
    stakes=g.get("pregame_notes",{}).get("stakes","")
    history=m.get("history",[])
    rail(c,"MATCH CONTEXT","PREGAME",demo_mode,GOLD,"#100919")
    y=10
    if stakes:
        c.text(clipped(c,stakes,176,"4x5"),9,y,font="4x5",color=GOLD)
        y+=7
    if m.get("af") or m.get("hf"):
        c.text("FORM",9,y,font="4x5",color=DIM)
        for team,form,x in [(g["a"],m.get("af",""),46),(g["h"],m.get("hf",""),115)]:
            if form:
                c.text(team+" "+form,x,y,font="4x5",color=identity_colour(g["sport"],team))
        y+=7
    for row in history:
        if y>26:
            break
        line=row["a"]+" "+str(row["as"])+"-"+str(row["hs"])+" "+row["h"]
        c.text("LAST H2H" if row==history[0] else "PREV H2H",9,y,font="4x5",color=DIM)
        c.text(line,68,y,font="4x5",color=WHITE)
        c.text(row["date"],182,y,font="4x5",color=DIM,align="right")
        y+=7
    if y==10:
        c.text("NO VERIFIED MATCH CONTEXT",96,17,font="4x5",color=DIM,align="center")

def game_day_info(c,g,demo_mode):
    m=g["matchup"]
    rail(c,"GAME DAY GUIDE","PREGAME",demo_mode,GOLD,"#100919")
    if m["tv"]:
        c.rect(8,10,183,19,fill=PANEL)
        c.text(m.get("tv_region","US")+" TV",11,12,font="4x5",color=DIM)
        c.text(clipped(c,m["tv"],122,"5x7"),54,11,font="5x7",color=GOLD)
    if m["af"] or m["hf"]:
        y=23 if m["tv"] else 16
        c.text("FORM",11,y+1,font="4x5",color=DIM)
        if m["af"]:
            c.text(g["a"]+" "+m["af"],54,y,font="4x5",color=identity_colour(g["sport"],g["a"]))
        if m["hf"]:
            c.text(g["h"]+" "+m["hf"],120,y,font="4x5",color=identity_colour(g["sport"],g["h"]))

def recent_meetings(c,g,demo_mode):
    rail(c,"RECENT MEETINGS","H2H",demo_mode,GOLD,"#100919")
    rows=g["matchup"]["history"]
    for i in range(len(rows)):
        row=rows[i]
        y=11+i*10
        if i==0:
            c.rect(8,10,183,19,fill=PANEL)
        c.text(row["a"],11,y,font="5x7",color=identity_colour(g["sport"],row["a"]))
        c.text(str(row["as"])+" - "+str(row["hs"]),42,y,font="5x7",color=WHITE)
        c.text(row["h"],110,y,font="5x7",color=identity_colour(g["sport"],row["h"]))
        c.text(clipped(c,row["date"],54,"4x5"),181,y+1,font="4x5",color=DIM,align="right")

def fact(c,now,is_demo):
    title,line = VIKINGS_FACTS[(now // 120) % len(VIKINGS_FACTS)]
    rail(c,"VIKINGS HISTORY","DID YOU KNOW",is_demo)
    c.text(clipped(c,title,174,"6x8"),96,11,font="6x8",color=WHITE,align="center")
    c.text(clipped(c,line,174,"4x5"),96,25,font="4x5",color=GOLD,align="center")

def schedule(c,games,demo_mode):
    rail(c,"VIKINGS SCHEDULE","UK TIME",demo_mode)
    if not games:
        c.text("NO ANNOUNCED FIXTURES",96,17,font="5x7",color=WHITE,align="center")
        return
    for i in range(min(2,len(games))):
        g=games[i]
        y=12+10*i
        opponent=g["h"] if g["a"]=="MIN" else g["a"]
        fixture=("AWAY " if g["a"]=="MIN" else "HOME ")+opponent
        c.text(fixture,9,y,font="5x7",color=WHITE)
        c.text(clipped(c,(g["date"] or "DATE TBD")+" "+(g["time"] or "TIME TBD"),112,"4x5"),182,y+1,font="4x5",align="right",color=GOLD)

def vikings_offseason_head(c,env,demo_mode):
    rail(c,"MINNESOTA VIKINGS","OFFSEASON",demo_mode,GOLD,"#100919")
    team_intro_mark(c,"nfl","MIN")
    nfc=object(env.get("nfc"))
    record=""
    if nfc.get("phase")=="final":
        for row in array(nfc.get("north")):
            if row.get("team")=="MIN":
                record=safe(row.get("record"),8)
    if record:
        c.text(record,103,10,font="7x10",color=WHITE,align="center")
        c.text("LAST SEASON RECORD",103,24,font="4x5",color=GOLD,align="center")
    else:
        c.text("LOOKING AHEAD",103,15,font="6x8",color=WHITE,align="center")

def pick_order(row):
    return row[0]

def vikings_offseason_card(c,env,now,turn,demo_mode,intro=False):
    games=future_games(env,now)
    if games:
        pages=(len(games)+3)//4
        page=turn%pages
        first=max(0,min(page*4,len(games)-4))
        rail(c,"VIKINGS SCHEDULE",("UK "+str(page+1)+"/"+str(pages)) if pages>1 else "UK TIME",demo_mode,GOLD)
        if intro:
            team_intro_mark(c,"nfl","MIN")
        for i,g in enumerate(games[first:first+4]):
            y=9+i*6
            opponent=g["h"] if g["a"]=="MIN" else g["a"]
            mark=team_mark("nfl",opponent)
            if i%2==0:
                c.rect(48 if intro else 8,y,183,y+4,fill="#1A1123")
            if mark and not intro:
                c.image(mark,9,y,8,5)
            c.text(("AT " if g["a"]=="MIN" else "VS ")+opponent,50 if intro else 24,y,font="4x5",color=identity_colour("nfl",opponent))
            c.text(clipped(c,g["date"] or "DATE TBD",48,"4x5"),112 if intro else 97,y,font="4x5",color=WHITE,align="center")
            c.text(clipped(c,g["time"] or "TIME TBD",76,"4x5"),182,y,font="4x5",align="right",color=GOLD)
        return
    draft=object(env.get("nfl_draft"))
    date=draft.get("observed_unix")
    year=draft.get("year")
    rnd=draft.get("round")
    rows=[]
    used={}
    if draft.get("confirmed")==True and numeric(date) and date<=now+60 and now-date<=30*86400 and numeric(year) and year>=1900 and year<=2100 and numeric(rnd) and rnd>=1 and rnd<=7:
        for item in array(draft.get("picks")):
            row=object(item)
            pick,team=row.get("pick"),safe(row.get("team"),4)
            if numeric(pick) and pick>=1 and pick<=300 and team in TEAM_MARKS["nfl"] and pick not in used:
                used[pick]=True
                rows.append([int(pick),team])
    if not rows:
        neutral(c,"VIKINGS OFFSEASON","SCHEDULE / DRAFT ORDER PENDING",demo_mode)
        return
    ordered=sorted(rows,key=pick_order)
    mine=[i for i in range(len(ordered)) if ordered[i][1]=="MIN"]
    first=max(0,min(len(ordered)-4,(mine[turn%len(mine)] if mine else 0)-1))
    display=ordered[first:first+4]
    rail(c,str(int(year))+" NFL DRAFT","ROUND "+str(int(rnd)) if mine else "MIN PICK N/A",demo_mode,GOLD)
    for i,(pick,team) in enumerate(display):
        x=29+i*44
        c.text(str(pick),x,11,font="5x7",color=GOLD if team=="MIN" else DIM,align="center")
        mark=team_mark("nfl",team)
        if mark:
            c.image(mark,x-7,20,15,10)
        else:
            c.text(team,x,23,font="4x5",color=WHITE,align="center")

def sample_context(now,offseason=False):
    games=[]
    for days,a,h in [(5,"MIN","GB"),(12,"CHI","MIN")]:
        s=sample(now,"nfl",a,h,"pre")
        s["start_unix"]=now+days*86400 if not offseason else now+(190+days)*86400
        s["local_date"]=("18 JUL" if days==5 else "25 JUL") if offseason else ("24 DEC" if days==5 else "31 DEC")
        games.append(s)
    return {"min_schedule":games,"nfc":{"season":2026,"phase":"final" if offseason else "current","as_of_unix":now-300,
        "north":[{"team":"DET","record":"12-4","rank":1},{"team":"MIN","record":"11-5","rank":2},{"team":"GB","record":"10-6","rank":3},{"team":"CHI","record":"6-10","rank":4}],
        "seeds":[{"team":"DET","rank":1},{"team":"PHI","rank":2},{"team":"LAR","rank":3},{"team":"TB","rank":4},{"team":"MIN","rank":5},{"team":"GB","rank":6},{"team":"SEA","rank":7}], "min_nfc_rank":5}}

def ranked(rows,limit,allowed=None):
    seen_teams=[]
    seen_ranks=[]
    out=[]
    for row in array(rows)[:32]:
        g=object(row)
        team=safe(g.get("team"),4)
        rank=g.get("rank")
        if not team or (allowed != None and team not in allowed) or not numeric(rank) or rank<1 or rank>limit or team in seen_teams or rank in seen_ranks:
            return []
        seen_teams.append(team)
        seen_ranks.append(rank)
        out.append([int(rank),team,safe(g.get("record"),8)])
    return sorted(out)

def standings_cells(c,sport,rows,large=False,highlight=""):
    stride=2 if large else 4
    for i,(rank,team,record) in enumerate(rows[:4] if large else rows[:8]):
        x=9+(i//stride)*93
        y=(10+(i%stride)*11) if large else (9+(i%stride)*6)
        h=10 if large else 6
        if i%2==0 or team==highlight:
            c.rect(x-1,y,x+80,y+h-2,fill="#30251C" if team==highlight else "#172026")
        colour=GOLD if team==highlight else identity_colour(sport,team)
        c.text(str(rank),x+11,y+2 if large else y,font="4x5",color=colour,align="right")
        mark=team_mark(sport,team,True)
        if mark:
            c.image(mark,x+13,y,16 if large else 12,h)
        c.text(clipped(c,team,22,"4x5"),x+31 if large else x+27,y+2 if large else y,font="4x5",color=colour)
        if record:
            c.text(clipped(c,record,32 if large else 38,"4x5"),x+80,y+2 if large else y,font="4x5",color=WHITE,align="right")

def draw_table(c,env,now,demo_mode,forced="",turn=None):
    nfc=object(env.get("nfc"))
    season,updated,phase=nfc.get("season"),nfc.get("as_of_unix"),nfc.get("phase")
    historical = phase=="final"
    valid = numeric(season) and 1920<=season and season<=2100 and numeric(updated) and updated<=now+60 and phase in ["current","final"] and (historical or now-updated<=9*86400)
    north = ranked(nfc.get("north"),4,["MIN","DET","GB","CHI"]) if valid else []
    seeds = ranked(nfc.get("seeds"),7) if valid else []
    mode = forced or ("North" if (now//120 if turn==None else turn)%2==0 else "Playoff")
    if not forced and (len(seeds)!=7 and len(north)==4 or len(north)!=4 and len(seeds)==7):
        mode = "North" if len(north)==4 else "Playoff"
    status = str(int(season)) + (" FINAL" if historical else " SEASON") if valid else "UNAVAILABLE"
    if mode=="North":
        rail(c,"NFC NORTH",status,demo_mode)
        if len(north)!=4:
            c.text("NO VERIFIED DIVISION TABLE",96,17,font="4x5",color=WHITE,align="center")
            return
        standings_cells(c,"nfl",north,True,"MIN")
        return
    rail(c,"NFC PLAYOFF",status,demo_mode)
    if len(seeds)!=7:
        c.text("NO VERIFIED PLAYOFF SEEDS",96,17,font="4x5",color=WHITE,align="center")
        return
    rank=nfc.get("min_nfc_rank")
    display=seeds[:]
    if "MIN" not in [g[1] for g in seeds] and numeric(rank) and 8<=rank and rank<=16:
        display=display+[[int(rank),"MIN","OUT"]]
    standings_cells(c,"nfl",display,False,"MIN")

def main(c,ctx):
    if rotation_mode(ctx):
        render_rotation(c,ctx,0)
    elif ctx.inputs.get("scene")=="Offseason":
        schedule(c,future_games(sample_context(ctx.now.unix,True),ctx.now.unix),True)
    else:
        demo(c,ctx,ctx.inputs.get("focus","Auto"))

def league_games(env,now,headline=None):
    seen={}
    buckets={"live":[],"final":[],"pre":[]}
    for raw in (array(env.get("events"))[:64] + array(env.get("nfl_schedule"))[:96]):
        row=object(raw)
        if row.get("sport")!="nfl" or row.get("cancelled")==True or row.get("postponed")==True:
            continue
        game=candidate(row,now,"Pro football",pre_window=8*86400)
        if game==None or game["key"]:
            continue
        if headline!=None and headline["sport"]=="nfl" and game["a"]==headline["a"] and game["h"]==headline["h"]:
            continue
        k=(game["a"],game["h"],int(game["start"]))
        if k in seen:
            continue
        seen[k]=True
        buckets[game["state"]].append(game)
    return [sorted(buckets[k],key=sortkey) for k in ["live","final","pre"]]

def nfl_rows(live,final,upcoming,tick):
    if live:
        first = live[0] if len(live)==1 or tick%2==0 else live[1+(tick//2)%(len(live)-1)]
        if final and tick%3==2:
            return [first,final[(tick//3)%len(final)]]
        if upcoming:
            return [first,upcoming[(tick - tick//3 if final else tick)%len(upcoming)]]
        if final:
            return [first,final[tick%len(final)]]
        others=[g for g in live if g!=first]
        return [first]+([others[tick%len(others)]] if others else [])
    if final and upcoming:
        return [final[tick%len(final)],upcoming[tick%len(upcoming)]]
    source=upcoming or final
    return [source[(tick*2+i)%len(source)] for i in range(min(2,len(source)))] if source else []

def nfl_pulse(c,games,demo_mode):
    rail(c,"AROUND THE NFL","NFL PULSE",demo_mode,"#89C9C0","#090E10")
    for i in range(len(games)):
        game=games[i]
        y=12+10*i
        if i==0:
            c.rect(8,10,183,20,fill=PANEL)
        state=game["state"]
        if state=="pre":
            info=game["a"]+" @ "+game["h"]
            note=(game["localdate"] or "DATE TBD")+" "+(game["when"] or "TIME TBD")
            color=GOLD
        else:
            info=game["a"]+" "+str(int(game["as"]))+" - "+str(int(game["hs"]))+" "+game["h"]
            note="FINAL" if state=="final" else ((game["period"]+" "+game["clock"]).strip() or "LIVE")
            color=GREEN if state=="live" else DIM
        branded=mini_marks(c,game,y)
        face="4x5" if branded else "5x7"
        c.text(clipped(c,info,74 if branded else 90,face),39 if branded else 11,y+1 if branded else y,font=face,color=WHITE)
        c.text(clipped(c,note,79,"4x5"),181,y+1,font="4x5",color=color,align="right")

def nfl_demo(now):
    a=sample(now,"nfl","GB","CHI","live")
    b=sample(now,"nfl","PHI","DAL","final")
    u=sample(now,"nfl","BUF","KC","pre")
    u["start_unix"]=now+2*86400
    u["local_date"]="22 DEC"
    u["kickoff_uk"]="21:25 GMT"
    return {"events":[sample(now,"nfl","DET","MIN","live"),a,b],"nfl_schedule":[u]}

def context(c,ctx):
    if rotation_mode(ctx):
        render_rotation(c,ctx,1)
        return
    now=ctx.now.unix
    focus=ctx.inputs.get("focus","Auto")
    scene=ctx.inputs.get("scene","Game day")
    if scene=="Formula 1":
        f1_progress(c,f1_candidate(f1_sample(now),now,focus),True)
    elif scene=="Game day":
        game_day_info(c,candidate(game_day_sample(now),now,focus),True)
    elif scene=="NFL Pulse" and focus!="Minnesota":
        demo_league=league_games(nfl_demo(now),now)
        nfl_pulse(c,nfl_rows(demo_league[0],demo_league[1],demo_league[2],0),True)
    elif scene in ["Derby","England football","England rugby","Lakers"]:
        neutral(c,"MATCH CENTRE","SAMPLE SCORE ON MAIN",True)
    else:
        fact(c,now,True)

def table(c,ctx):
    if rotation_mode(ctx):
        render_rotation(c,ctx,2)
        return
    now=ctx.now.unix
    scene=ctx.inputs.get("scene","Game day")
    focus=ctx.inputs.get("focus","Auto")
    if scene=="Formula 1":
        f1_order(c,f1_candidate(f1_sample(now),now,focus),True)
    elif scene=="Game day":
        recent_meetings(c,candidate(game_day_sample(now),now,focus),True)
    elif scene in ["Derby","England football","England rugby","Lakers"]:
        neutral(c,"STANDINGS","NO LIVE TABLE CONNECTED",True)
    else:
        draw_table(c,sample_context(now,scene=="Offseason"),now,True,"Playoff" if scene=="Offseason" else "")


# Auto rotates complete scenes. Each live sport owns one slot per pass of the lineup;
# team and league profiles take turns *within* that sport's slot.
SPORT_ORDER=["nfl","soccer","rugby","f1","cycling","nba","college"]
PROFILE_ORDER=["vikings","nfl","derby","eng-rugby","eng-football","f1","cycling","college","texas","army","lakers","football","rugby","nba"]
PROFILE_TITLES={"vikings":"VIKINGS","nfl":"AROUND THE NFL","derby":"DERBY COUNTY",
    "eng-football":"ENGLAND FOOTBALL","football":"FOOTBALL","eng-rugby":"ENGLAND RUGBY","rugby":"RUGBY",
    "f1":"FORMULA 1","lakers":"LAKERS","nba":"NBA","texas":"TEXAS LONGHORNS","army":"ARMY FOOTBALL",
    "college":"COLLEGE FOOTBALL","cycling":"CYCLING"}
ROTATION_DEMOS=["Game day","Priority","Test - simultaneous live events","College Saturday","Between events","Texas profile","Army profile","Scoring moment","Cycling race","Auto preview"]

REVIEW_PROFILES={"Vikings": "vikings", "Wider NFL": "nfl", "Derby County": "derby", "England Rugby": "eng-rugby", "England Football": "eng-football", "F1": "f1", "Cycling": "cycling", "Wider College Football": "college", "Texas": "texas", "Army": "army", "Lakers": "lakers"}
REVIEW_PHASES={"Game Day": "game day", "Live": "live", "Final": "final", "Between Events": "between", "Offseason": "offseason", "Offseason (Draft)": "offseason draft", "Qualifying": "qualifying"}
REVIEW_TESTS={"Test — Simultaneous Live": "Test - simultaneous live events", "Test — Vikings + Wider NFL": "Review NFL overlap", "Test — No Live Events": "Between events", "Test — College Overlap": "College Saturday", "Test — Fresh Vikings Touchdown": "Scoring moment", "Test — Fresh Vikings Rushing TD": "Review rushing TD", "Test — Fresh Vikings Return TD": "Review return TD", "Test — Fresh Vikings Field Goal": "Review field goal", "Test — Fresh Derby Goal": "Review Derby goal", "Test — Fresh England Goal": "Review England goal", "Test — Fresh England Try": "Review England try", "Test — England Rugby Penalty": "Review England penalty", "Test — After the Touchdown": "Review expired score", "Test — Kickoff Inside 24 Hours": "Review inside 24", "Test — Kickoff Outside 24 Hours": "Review outside 24"}

def review_choice(value):
    fields=value.split(" — ",1)
    if len(fields)==2 and fields[0] in REVIEW_PROFILES and fields[1] in REVIEW_PHASES:
        return [REVIEW_PROFILES[fields[0]],REVIEW_PHASES[fields[1]]]
    return []

def rotation_mode(ctx):
    value=ctx.inputs.get("scene","Auto preview")
    return ctx.inputs.get("source","Auto preview")!="Demo" or value in ROTATION_DEMOS or value in REVIEW_TESTS or bool(review_choice(value))

def game_profile(g):
    sport=g["sport"]
    teams=[g["a"],g["h"]]
    if sport=="nfl":
        return "vikings" if g["key"] else "nfl"
    if sport=="soccer":
        return "derby" if "DER" in teams else "eng-football" if "ENG" in teams else "football"
    if sport=="rugby":
        return "eng-rugby" if "ENG" in teams else "rugby"
    if sport=="nba":
        return "lakers" if "LAL" in teams else "nba"
    if sport=="college":
        return "texas" if "TEX" in teams else "army" if "ARMY" in teams else "college"
    return "f1"

def build_groups(env,now,focus):
    groups={}
    known={}
    # The dedicated schedules make future matches eligible even on quiet days.
    rows=array(env.get("events"))[:120]+array(env.get("min_schedule"))[:36]+array(env.get("nfl_schedule"))[:48]+array(env.get("college_schedule"))[:48]
    for row in rows:
        g=candidate(row,now,focus,pre_window=370*86400,college_all=True,final_window=8*86400 if object(row).get("sport") in ["nfl","college"] else 64800)
        if g==None:
            continue
        profile=game_profile(g)
        key=(g["sport"],g["a"],g["h"],g.get("session",""),g.get("race",""),int(g["start"]))
        if key in known:
            continue
        known[key]=True
        if profile not in groups:
            groups[profile]={"sport":g["sport"],"live":[],"pre":[],"final":[]}
        groups[profile][g["state"]].append(g)
    if focus=="Auto":
        for raw in array(env.get("cycling_events"))[:24]:
            cycling=cycling_stage(raw,now)
            if cycling==None:
                continue
            if "cycling" not in groups:
                groups["cycling"]={"sport":"cycling","live":[],"pre":[],"final":[]}
            groups["cycling"][cycling["state"]].append(cycling)
        for raw in array(env.get("cycling_calendar"))[:24]:
            row=object(raw)
            start=row.get("start_unix")
            race=safe(row.get("name"),28)
            if not race or not numeric(start) or start<now or start-now>370*86400 or row.get("state")!="pre" or row.get("cancelled")==True or row.get("postponed")==True:
                continue
            if "cycling" not in groups:
                groups["cycling"]={"sport":"cycling","live":[],"pre":[],"final":[]}
            groups["cycling"]["pre"].append({
                "start":start,"order":start,"rank":8,"sport":"cycling","state":"pre","a":"","h":"",
                "race":race,"when":safe(row.get("start_uk"),22),"profile":safe(row.get("profile"),30),
                "riders":safe(row.get("riders"),30),"venue":safe(row.get("venue"),26),
                "points":cycling_profile_points(row.get("profile_y")),
                "stage_m":cycle_metres(row.get("stage_m")),
                "climbing_m":cycle_metres(row.get("climbing_m")),
                "gc":cycling_gc(row,now)})
    return groups

def by_start(g):
    return [g["start"],g["sport"],g["a"],g["h"]]

def rotation_pick(groups,env,now,tick,focus):
    active={}
    for profile in PROFILE_ORDER:
        block=groups.get(profile)
        if block and block["live"]:
            sport=block["sport"]
            if sport not in active:
                active[sport]=[]
            active[sport].append(profile)
    sports=[sport for sport in SPORT_ORDER if sport in active]
    if sports:
        total=len(sports)
        sport=sports[tick%total]
        lap=tick//total
        profiles=active[sport]
        profile=profiles[lap%len(profiles)]
        live=sorted(groups[profile]["live"],key=sortkey)
        return [profile,"live",live[(lap//len(profiles))%len(live)],lap//len(profiles)//len(live)]
    quiet=[]
    urgent=[]
    phases=object(env.get("profile_status"))
    for profile in PROFILE_ORDER:
        block=groups.get(profile)
        if profile in ["vikings","texas","army","nfl","college","f1"] and phases.get(profile)=="offseason" and (not block or not block["pre"]):
            quiet.append([profile,"offseason",None])
            continue
        if not block:
            continue
        coming=sorted(block["pre"],key=by_start)
        finals=sorted(block["final"],key=sortkey)
        # No dedicated cycling offseason scene. Resume race-day coverage inside 24h.
        if profile=="cycling" and phases.get(profile)=="offseason" and (not coming or coming[0]["start"]-now>86400):
            continue
        if coming and coming[0]["start"]-now<=86400:
            scene=[profile,"game day",coming[0]]
            if coming[0]["start"]-now<=10800:
                urgent.append(scene)
            else:
                quiet.append(scene)
        elif finals and (not coming or now+86400<coming[0]["start"]) and now+finals[0]["order"]<=5400:
            quiet.append([profile,"final",finals[0]])
        elif coming:
            quiet.append([profile,"offseason" if phases.get(profile)=="offseason" else "between",coming[0]])
        elif finals:
            quiet.append([profile,"between",finals[0]])
    if urgent and quiet:
        pool=urgent if tick%2==0 else quiet
        slot=tick//2
        return pool[slot%len(pool)]+[slot//len(pool)]
    mix=urgent or quiet
    if mix:
        return mix[tick%len(mix)]+[tick//len(mix)]
    return ["vikings","quiet",None]

def timed_demo_game(now,sport,a,h,days):
    row=demo_match(now,sport,a,h) if sport in ["soccer","rugby"] else sample(now,sport,a,h,"pre")
    row["state"]="pre"
    row["start_unix"]=now+days*86400
    return row

def review_fixture(profile,phase,now):
    if profile=="vikings" and phase=="offseason draft":
        return {"events":[],"profile_status":{"vikings":"offseason"},"nfc":sample_context(now,True)["nfc"],
            "nfl_draft":{"confirmed":True,"observed_unix":now-900,"year":2027,"round":1,
                "picks":[{"pick":19,"team":"LAR"},{"pick":20,"team":"MIN"},{"pick":21,"team":"GB"},{"pick":22,"team":"PHI"}]}}
    if profile in ["texas","army"]:
        return college_demo(profile,phase,now)
    if profile in ["nfl","college"] and phase!="offseason":
        return wide_league_demo(profile,phase,now)
    state="live" if phase in ["live","qualifying"] else "final" if phase=="final" else "pre"
    offset=7200 if phase=="game day" else 6*86400 if phase=="between" else 95*86400
    env={"events":[],"profile_status":{profile:"offseason"} if phase=="offseason" else {}}
    if profile in ["nfl","college"] and phase=="offseason":
        env["league_offseason"]={profile:{"confirmed":True,"observed_unix":now-900,
            "season_start_unix":now+(250 if profile=="nfl" else 238)*86400,
            "news":[{"confirmed":True,"published_unix":now-600,"source":"DEMO NEWS","headline":"EXAMPLE SEASON SCHEDULE RELEASE PREVIEW"},
                    {"confirmed":True,"published_unix":now-1800,"source":"DEMO NEWS","headline":"EXAMPLE OFFSEASON ROSTER UPDATE"}]}}
    if profile=="cycling":
        if state=="pre":
            row={"state":"pre","name":"TOUR DE FRANCE","start_unix":now+offset,
                 "start_uk":"12:30 BST","venue":"STAGE 12" if phase=="game day" else "STAGE 1",
                 "profile":"MOUNTAIN - 174 KM","riders":"PIDCOCK - GB WATCH","stage_m":174000,
                 "climbing_m":3850,"profile_y":[1,2,4,3,9,13,4,2,5,12,15,7,5,3,6,12,15,14]}
            if phase=="game day":
                row["gc"]={"confirmed":True,"observed_unix":now-3600,"rows":[
                    {"rank":1,"rider":"T POGACAR","gap_seconds":0},
                    {"rank":2,"rider":"J VINGEGAARD","gap_seconds":34},
                    {"rank":3,"rider":"R EVENEPOEL","gap_seconds":122},
                    {"rank":4,"rider":"T PIDCOCK","gap_seconds":195}]}
            env["cycling_calendar"]=[row]
        else:
            stage=demo_cycling_live(now)
            stage["state"]=state
            if state=="final":
                stage["results"]=["TOM PIDCOCK","BEN HEALY","MATEJ MOHORIC","W VAN AERT","M VAN DER POEL","T POGACAR","J VINGEGAARD","R EVENEPOEL"]
                stage["focus"]="PIDCOCK WINS STAGE"
                stage["gc"]={"confirmed":True,"observed_unix":now-15,"rows":[
                    {"rank":1,"rider":"T POGACAR","gap_seconds":0},
                    {"rank":2,"rider":"J VINGEGAARD","gap_seconds":38},
                    {"rank":3,"rider":"R EVENEPOEL","gap_seconds":127},
                    {"rank":4,"rider":"T PIDCOCK","gap_seconds":179}]}
            env["cycling_events"]=[stage]
        return env
    if profile=="f1":
        f=f1_sample(now)
        f["state"]=state
        if state=="pre":
            f["start_unix"]=now+offset
            f["positions"]=[]
            f["laps_completed"]=None
        if phase=="qualifying":
            f["session"]="qualifying"
            f["segment"]="Q3"
            f["session_clock"]="05:18"
        elif phase=="final":
            f["laps_completed"]=52
        if phase=="offseason":
            opener=1805036400 if now<1805036400 else now+82*86400
            f["start_unix"]=opener
            f["race_name"]="BAHRAIN"
            f["circuit_id"]="BAHRAIN"
            f["kickoff_uk"]="15:00 GMT"
            env["f1_offseason"]={"confirmed":True,"season":2027,"start_unix":opener,"opener":"BAHRAIN",
                "previous_season":2026,
                "driver":{"code":"ANT","name":"KIMI ANTONELLI","team":"MERCEDES","points":442},
                "constructor":{"name":"MERCEDES","points":736}}
        env["events"]=[f]
        if phase=="between":
            env["f1_calendar"]=[{"confirmed":True,"race_name":race,"start_unix":now+offset+i*14*86400,
                "local_date":date,"kickoff_uk":when} for i,(race,date,when) in enumerate([("SILVERSTONE","12 JUL","15:00 BST"),("SPA","26 JUL","14:00 BST"),("HUNGARORING","09 AUG","14:00 BST"),("ZANDVOORT","23 AUG","14:00 BST")])]
        return env
    sport,a,h={
        "vikings":["nfl","DET","MIN"],"nfl":["nfl","GB","CHI"],
        "derby":["soccer","WBA","DER"],"eng-football":["soccer","FRA","ENG"],
        "eng-rugby":["rugby","FRA","ENG"],"lakers":["nba","GS","LAL"],"college":["college","ORE","OSU"],
    }[profile]
    g=game_day_sample(now) if profile=="vikings" and phase=="game day" else (
        demo_match(now,sport,a,h) if sport in ["soccer","rugby"] else sample(now,sport,a,h,state,home=profile=="vikings"))
    g["state"]=state
    if state=="pre":
        g["start_unix"]=now+offset
        if profile!="vikings":
            g["matchup"]={"us_tv":{"region":"US","confirmed":True,"name":"ESPN" if sport in ["nba","college"] else "FOX","observed_unix":now-100},
                "form":{"observed_unix":now-100,"teams":{a:["W","L","W","W","W"],h:["W","W","L","W","W"]}},
                "meetings":[{"state":"final","away":a,"home":h,"away_score":g["away_score"],"home_score":g["home_score"],"start_unix":now-40*86400,"date_label":"14 SEP"}]}
    if profile in ["derby","eng-football","eng-rugby"] and state=="pre":
        g["matchup"]["uk_tv"]={"region":"UK","confirmed":True,"name":"SKY SPORTS" if profile=="derby" else "ITV1","observed_unix":now-100}
    if profile=="lakers":
        g["nba_conference_position"]={"team":"LAL","conference":"west","position":3,"observed_unix":now-180}
        if state in ["live","final"]:
            g["nba_leaders"]={"confirmed":True,"observed_unix":now-20,"teams":{
              a:{"points":{"name":"S CURRY","value":31},"rebounds":{"name":"D GREEN","value":10},"assists":{"name":"S CURRY","value":7},"steals":{"name":"D GREEN","value":3},"blocks":{"name":"D GREEN","value":2}},
              h:{"points":{"name":"L DONCIC","value":32},"rebounds":{"name":"D AYTON","value":12},"assists":{"name":"L DONCIC","value":9},"steals":{"name":"A REAVES","value":2},"blocks":{"name":"D AYTON","value":3}}}}
    env["events"]=[g]
    if profile=="lakers" and phase in ["between","offseason"]:
        first=6 if phase=="between" else 95
        dates=["28 DEC","30 DEC","01 JAN","03 JAN","05 JAN","07 JAN","09 JAN","11 JAN"] if phase=="between" else ["20 OCT","22 OCT","24 OCT","26 OCT","28 OCT","30 OCT","01 NOV","03 NOV"]
        zone="GMT" if phase=="between" else "BST"
        schedule=[("GS","LAL","03:30"),("LAL","BOS","00:30"),("PHX","LAL","03:00"),("LAL","DEN","02:00"),("DAL","LAL","03:30"),("LAL","OKC","01:00"),("LAC","LAL","03:30"),("LAL","SAC","03:00")]
        for i,(away,home,time) in enumerate(schedule):
            fixture=g if i==0 else timed_demo_game(now,"nba",away,home,first+i*2)
            fixture["local_date"]=dates[i]
            fixture["kickoff_uk"]=time+" "+zone
            if i>0:
                env["events"].append(fixture)
    if profile in ["derby","eng-football","eng-rugby"] and phase=="final":
        upcoming={"derby":[("DER","MID","26 DEC","15:00 GMT"),("NOR","DER","29 DEC","19:45 GMT"),("DER","STK","01 JAN","15:00 GMT"),("WBA","DER","04 JAN","12:30 GMT")],
            "eng-football":[("ENG","GER","21 MAR","19:45 GMT"),("ITA","ENG","25 MAR","19:45 GMT"),("ENG","FRA","06 JUN","20:00 BST"),("NED","ENG","10 JUN","20:00 BST")],
            "eng-rugby":[("ENG","IRE","06 FEB","16:45 GMT"),("SCO","ENG","13 FEB","15:00 GMT"),("ITA","ENG","27 FEB","14:10 GMT"),("ENG","WAL","06 MAR","16:45 GMT")]}[profile]
        for i,(away,home,date,time) in enumerate(upcoming):
            fixture=timed_demo_game(now,sport,away,home,4+i*7)
            fixture["local_date"]=date
            fixture["kickoff_uk"]=time
            env["events"].append(fixture)
    if profile in ["vikings","nfl"]:
        env["nfc"]=sample_context(now,phase=="offseason")["nfc"]
        if profile=="vikings" and phase in ["between","offseason"]:
            env["min_schedule"]=sample_context(now,phase=="offseason")["min_schedule"]
            if phase=="between":
                env["events"]=[]
                env["min_schedule"]=[]
                for i,(a,h,date) in enumerate([("MIN","GB","27 DEC"),("CHI","MIN","03 JAN"),("MIN","DET","10 JAN"),("PHI","MIN","17 JAN")]):
                    row=timed_demo_game(now,"nfl",a,h,5+i*7)
                    row["local_date"]=date
                    env["min_schedule"].append(row)
            if phase=="offseason":
                env["events"]=[]
                env["min_schedule"]=[]
                opponents=["DET","GB","CHI","PHI","BUF","DAL","DET","SEA","GB","SF","LAR","ARI","NYG","CHI","KC","NO","TB"]
                dates=["12 SEP","19 SEP","26 SEP","03 OCT","10 OCT","17 OCT","24 OCT","31 OCT","07 NOV","14 NOV","21 NOV","28 NOV","05 DEC","12 DEC","19 DEC","26 DEC","02 JAN"]
                for i,opponent in enumerate(opponents):
                    away,home=(opponent,"MIN") if i%2==0 else ("MIN",opponent)
                    gs=sample(now,"nfl",away,home,"pre",home=home=="MIN")
                    gs["start_unix"]=now+(265+i*7)*86400
                    gs["local_date"]=dates[i]
                    gs["kickoff_uk"]=["18:00 GMT","21:25 GMT","01:20 GMT"][i%3]
                    env["min_schedule"].append(gs)
        if profile=="nfl":
            env["events"].append(sample(now,"nfl","PHI","DAL","final"))
            env["nfl_schedule"]=[timed_demo_game(now,"nfl","BUF","KC",7)]
            if phase=="live":
                env["events"].append(sample(now,"nfl","LAR","SEA","live"))
    if profile=="college":
        env["cfp"]=sample_cfp(now)
        env["college_schedule"]=[timed_demo_game(now,"college","UGA","ALA",7)]
        env["events"].append(sample(now,"college","MICH","PSU","live" if phase=="live" else "final"))
    if profile in ["derby","eng-football","eng-rugby","lakers"]:
        sample_tables={"derby":["CHAMPIONSHIP",[("WBA","36 PTS"),("DER","34 PTS"),("MID","33 PTS"),("NOR","31 PTS")]],
            "eng-football":["ENGLAND GROUP",[("ENG","6 PTS"),("FRA","4 PTS"),("GER","3 PTS"),("ITA","1 PT")]],
            "eng-rugby":["SIX NATIONS",[("FRA","15 PTS"),("ENG","12 PTS"),("IRE","10 PTS"),("SCO","8 PTS")]],
            "lakers":["WESTERN CONFERENCE",[("OKC","24-7"),("DEN","22-9"),("LAL","20-10"),("GS","19-12")]]}
        title,teams=sample_tables[profile]
        base=7 if profile=="derby" else 1
        env["profile_tables"]={profile:{"title":title,"observed_unix":now-200,
             "rows":[{"rank":base+i,"team":code,"record":record} for i,(code,record) in enumerate(teams)]}}
        past=demo_match(now,sport,h,a) if sport in ["soccer","rugby"] else sample(now,sport,h,a,"final")
        past["state"]="final"
        past["start_unix"]=now-2*86400
        past["updated_unix"]=now-7200
        env["events"].append(past)
    return env

def rotation_fixture(name,now):
    if name in ["Review inside 24","Review outside 24"]:
        env=review_fixture("vikings","game day",now)
        env["events"][0]["start_unix"]=now+(86340 if name=="Review inside 24" else 86460)
        env.pop("min_schedule",None)
        return env
    if name=="Review NFL overlap":
        env=wide_league_demo("nfl","live",now)
        env["events"].append(sample(now,"nfl","DET","MIN","live"))
        env["nfc"]=sample_context(now)["nfc"]
        return env
    if name in ["Review England try","Review England penalty"]:
        game=demo_match(now,"rugby","FRA","ENG")
        try_scored=name=="Review England try"
        game["latest_scoring_play"]={"confirmed":True,"id":"demo-eng-try" if try_scored else "demo-eng-penalty","kind":"try" if try_scored else "penalty_goal","occurred_unix":now-20,"team":"ENG","minute":60 if try_scored else 67,"scorer":"IMMANUEL FEYI-WABOSO" if try_scored else "FIN SMITH","away_score":17,"home_score":22 if try_scored else 24}
        return {"events":[game]}
    if name in ["Review Derby goal","Review England goal"]:
        derby=name=="Review Derby goal"
        away,home=("WBA","DER") if derby else ("FRA","ENG")
        game=demo_match(now,"soccer",away,home)
        game["latest_scoring_play"]={"confirmed":True,"id":"demo-derby-goal" if derby else "demo-england-goal","kind":"goal",
            "occurred_unix":now-20,"team":home,"minute":68,"scorer":"JERRY YATES" if derby else "BUKAYO SAKA",
            "assist":"EBOU ADAMS" if derby else "JUDE BELLINGHAM","away_score":1,"home_score":2}
        return {"events":[game,sample(now,"nfl","DET","MIN","live",home=True),f1_sample(now)]}
    if name in ["Scoring moment","Review expired score","Review rushing TD","Review return TD","Review field goal"]:
        game=sample(now,"nfl","DET","MIN","live",home=True)
        game["situation"]={}
        game["drive_summary"]={}
        game["latest_play"]={}
        game["period_label"]="Q3"
        game["clock"]="08:16"
        game["latest_scoring_play"]={"confirmed":True,"id":"demo-min-touchdown","kind":"touchdown","style":"pass",
             "occurred_unix":now-30,"team":"MIN","yards":37,
             "scorer":"Justin Jefferson","assist":"Kirk Cousins","away_score":21,"home_score":24}
        if name in ["Review rushing TD","Review return TD","Review field goal"]:
            play=game["latest_scoring_play"]
            play["id"]=name
            play["assist"]=""
            play["style"]="rush" if name=="Review rushing TD" else "return" if name=="Review return TD" else ""
            play["scorer"]="Aaron Jones" if name=="Review rushing TD" else "Brandon Powell" if name=="Review return TD" else "Will Reichard"
            play["yards"]=12 if name=="Review rushing TD" else 72 if name=="Review return TD" else 52
            if name=="Review field goal":
                play["kind"]="field_goal"
        expired=name=="Review expired score"
        if expired:
            game["latest_scoring_play"]["occurred_unix"]=now-130
        return {"events":[game,demo_match(now,"soccer","WBA","DER"),f1_sample(now)],
                "nfc":sample_context(now)["nfc"]}
    if name=="Test - simultaneous live events":
        qualifying=f1_sample(now)
        qualifying["session"]="qualifying"
        qualifying["segment"]="Q3"
        qualifying["session_clock"]="05:18"
        qualifying["scheduled_laps"]=None
        qualifying["laps_completed"]=None
        derby=review_fixture("derby","live",now)
        rugby=review_fixture("eng-rugby","live",now)
        return {"events":derby["events"]+rugby["events"]+[qualifying],
                "profile_tables":{"derby":derby["profile_tables"]["derby"],"eng-rugby":rugby["profile_tables"]["eng-rugby"]}}
    if name=="Cycling race":
        return {"events":[],"cycling_events":[demo_cycling_live(now)]}
    if name in ["Vikings preview","Game day"]:
        g=game_day_sample(now)
        g["start_unix"]=now+3600
        return {"events":[g],"nfc":sample_context(now)["nfc"]}
    college=[sample(now,"college","TEX","OU","live"),sample(now,"college","ARMY","NAVY","live"),
             sample(now,"college","OSU","MICH","live"),sample(now,"college","UGA","ALA","live")]
    if name=="College Saturday":
        env=college_demo("texas","live",now)
        army=college_demo("army","live",now)
        env["college_teams"]["ARMY"]=army["college_teams"]["ARMY"]
        slate=wide_league_demo("college","live",now)
        env["events"]+=army["events"]+slate["events"]
        env["cfp"]=slate["cfp"]
        env["college_schedule"]=slate["college_schedule"]
        env["league_tables"]=slate["league_tables"]
        return env
    if name=="Between events":
        env=sample_context(now)
        f1=f1_sample(now)
        f1["state"]="pre"
        f1["start_unix"]=now+5*86400
        env["f1_calendar"]=[{"confirmed":True,"race_name":race,"start_unix":now+(5+i*14)*86400,"local_date":date,"kickoff_uk":"15:00 BST"} for i,(race,date) in enumerate([("SILVERSTONE","12 JUL"),("SPA","26 JUL"),("HUNGARORING","09 AUG"),("ZANDVOORT","23 AUG")])]
        env["cycling_calendar"]=[{"state":"pre","name":"TOUR DE FRANCE","start_unix":now+5*86400,
             "start_uk":"12:30 BST","venue":"STAGE 1","profile":"MOUNTAIN - 174 KM","riders":"PIDCOCK - GB WATCH",
             "stage_m":174000,"climbing_m":3850,"profile_y":[1,2,4,3,9,13,4,2,5,12,15,7,5,3,6,12,15,14]}]
        env["events"]=[timed_demo_game(now,"nfl","BUF","KC",3),timed_demo_game(now,"soccer","WBA","DER",4),
            timed_demo_game(now,"soccer","FRA","ENG",5),timed_demo_game(now,"rugby","FRA","ENG",6),
            timed_demo_game(now,"college","TEX","OU",5),
            timed_demo_game(now,"college","ARMY","NAVY",5),timed_demo_game(now,"college","OSU","MICH",5),f1]
        env["profile_tables"]={}
        for profile in ["derby","eng-rugby","eng-football","lakers"]:
            fixture=review_fixture(profile,"between",now)
            env["profile_tables"][profile]=fixture["profile_tables"][profile]
            if profile=="lakers":
                env["events"]+=fixture["events"]
            else:
                env["events"].append(fixture["events"][-1])
        env["college_teams"]={}
        for profile,team in [("texas","TEX"),("army","ARMY")]:
            env["college_teams"][team]=college_demo(profile,"between",now)["college_teams"][team]
        nfl_wide=wide_league_demo("nfl","between",now)
        cfb_wide=wide_league_demo("college","between",now)
        env["nfl_schedule"]=nfl_wide["events"]+nfl_wide["nfl_schedule"]
        env["college_schedule"]=cfb_wide["events"]+cfb_wide["college_schedule"]
        env["league_tables"]={"nfl":nfl_wide["league_tables"]["nfl"],"college":cfb_wide["league_tables"]["college"]}
        env["cfp"]=cfb_wide["cfp"]
        return env
    env=nfl_demo(now)
    env["nfc"]=sample_context(now)["nfc"]
    env["events"] += college+[f1_sample(now)]
    return env

def same_game(a,b):
    return a["a"]==b["a"] and a["h"]==b["h"] and a.get("start")==b.get("start")

def mini_marks(c,g,y):
    a,h=team_mark(g["sport"],g["a"]),team_mark(g["sport"],g["h"])
    if a and h:
        c.image(a,10,y,12,8)
        c.image(h,23,y,12,8)
        return True
    return False

def scene_rows(c,title,status,rows,demo_mode):
    rail(c,title,status,demo_mode,"#89C9C0","#090E10")
    if not rows:
        c.text("NO VERIFIED UPDATE",96,18,font="5x7",color=DIM,align="center")
        return
    for i in range(min(2,len(rows))):
        g=rows[i]
        y=11+i*10
        if i==0:
            c.rect(8,10,183,19,fill=PANEL)
        if g["state"]=="pre":
            left=g["a"]+" @ "+g["h"]
            right=((g["localdate"]+" "+g["when"]).strip() or "TIME TBD")
        else:
            left=g["a"]+" "+str(int(g["as"]))+"-"+str(int(g["hs"]))+" "+g["h"]
            right="FINAL" if g["state"]=="final" else (g["period"]+" "+g["clock"]).strip() or "LIVE"
        branded=mini_marks(c,g,y)
        face="4x5" if branded else "5x7"
        c.text(clipped(c,left,65 if branded and g["state"]=="pre" else 75 if branded else 95,face),39 if branded else 11,y+1 if branded else y,font=face,color=WHITE)
        c.text(clipped(c,right,82 if g["state"]=="pre" else 69,"4x5"),181,y+1,font="4x5",color=GOLD if g["state"]=="pre" else GREEN if g["state"]=="live" else DIM,align="right")

TEAM_PROFILE_CODES={"vikings":"MIN","derby":"DER","eng-rugby":"ENG","eng-football":"ENG","lakers":"LAL","texas":"TEX","army":"ARMY"}

def team_intro_mark(c,sport,team):
    path=team_mark(sport,team,True)
    if path:
        c.image(path,7,9,36,22)
    else:
        c.text(team,25,13,font="7x10",color=identity_colour(sport,team),align="center")

def branded_final_score(c,profile,g,demo_mode,status="FINAL"):
    team=TEAM_PROFILE_CODES[profile]
    sport=g["sport"]
    rail(c,PROFILE_TITLES[profile],status,demo_mode,identity_colour(sport,team),"#050506")
    team_intro_mark(c,sport,team)
    c.line(48,9,48,30,LINE)
    c.text(str(int(g["as"])),88,10,font="10x14",color=WHITE,align="center")
    c.text(str(int(g["hs"])),151,10,font="10x14",color=WHITE,align="center")
    c.text("FT",119,14,font="4x5",color=DIM,align="center")
    c.text(g["a"],88,26,font="4x5",color=identity_colour(sport,g["a"]),align="center")
    c.text(g["h"],151,26,font="4x5",color=identity_colour(sport,g["h"]),align="center")
    opponent=g["h"] if g["a"]==team else g["a"]
    mark=team_mark(sport,opponent)
    if mark:
        c.image(mark,125 if g["a"]==team else 62,25,9,6)

def profile_schedule(c,profile,g,phase,demo_mode):
    team=TEAM_PROFILE_CODES.get(profile)
    rail(c,PROFILE_TITLES[profile],"OFFSEASON" if phase=="offseason" else "BETWEEN",demo_mode)
    if team:
        team_intro_mark(c,g["sport"],team)
        opponent=g["h"] if g["a"]==team else g["a"]
        mark=team_mark(g["sport"],opponent,True)
        if mark:
            c.image(mark,154,10)
        c.text(("AT " if g["a"]==team else "VS ")+opponent,99,12,font="5x7",color=WHITE,align="center")
        when=(g["localdate"]+" "+g["when"]).strip() or "KICKOFF TBD"
        c.text(clipped(c,when,105,"4x5"),99,25,font="4x5",color=GOLD,align="center")
    else:
        c.text(g["a"]+" @ "+g["h"],96,11,font="5x7",color=WHITE,align="center")
        c.text(clipped(c,g["when"] or "KICKOFF TBD",174,"4x5"),96,24,font="4x5",color=GOLD,align="center")

def team_fixture_card(c,profile,games,turn,demo_mode,intro=False):
    team={"derby":"DER","eng-rugby":"ENG","eng-football":"ENG","texas":"TEX","army":"ARMY"}[profile]
    sport="college" if profile in ["texas","army"] else "rugby" if profile=="eng-rugby" else "soccer"
    count=max(1,(len(games)+3)//4)
    page=turn%count
    title={"DER":"DERBY FIXTURES","ENG":"ENGLAND FIXTURES","TEX":"TEXAS SCHEDULE","ARMY":"ARMY SCHEDULE"}[team]
    rail(c,title,"UK "+str(page+1)+"/"+str(count) if count>1 else "UK TIMES",demo_mode,identity_colour(sport,team),"#090E10")
    if not games:
        c.text("NO CONFIRMED FIXTURES",96,18,font="4x5",color=DIM,align="center")
        return
    if intro:
        team_intro_mark(c,sport,team)
    first=max(0,min(page*4,len(games)-4))
    for i,g in enumerate(games[first:first+4]):
        y=9+i*6
        opponent=g["h"] if g["a"]==team else g["a"]
        mark=team_mark(sport,opponent)
        if i%2==0:
            c.rect(48 if intro else 8,y,183,y+4,fill="#172026")
        if mark and not intro:
            c.image(mark,9,y,8,5)
        c.text(("AT " if g["a"]==team else "VS ")+opponent,50 if intro else 24,y,font="4x5",color=identity_colour(sport,opponent))
        c.text(clipped(c,g["localdate"] or "DATE TBD",48,"4x5"),112 if intro else 97,y,font="4x5",color=WHITE,align="center")
        c.text(clipped(c,g["when"] or "TIME TBD",76,"4x5"),182,y,font="4x5",align="right",color=GOLD)

def lakers_fixture_card(c,games,turn,demo_mode):
    count=max(1,(len(games)+7)//8)
    page=turn%count
    rail(c,"LAKERS UPCOMING",("UK "+str(page+1)+"/"+str(count)) if count>1 else "UK TIMES",demo_mode,"#FFCE48","#09090D")
    if not games:
        c.text("NO CONFIRMED FIXTURES",96,18,font="4x5",color=DIM,align="center")
        return
    c.line(95,9,95,31,LINE)
    for i,g in enumerate(games[page*8:page*8+8]):
        x=8 if i<4 else 98
        y=9+(i%4)*6
        if i%2==0:
            c.rect(x,y,x+84,y+4,fill="#191622")
        opponent=g["h"] if g["a"]=="LAL" else g["a"]
        mark=team_mark("nba",opponent)
        if mark:
            c.image(mark,x,y,9,5)
        c.text(clipped(c,("@ " if g["a"]=="LAL" else "V ")+opponent,24,"4x5"),x+11,y,font="4x5",color=identity_colour("nba",opponent))
        c.text(clipped(c,g["localdate"].replace(" ","") or "TBD",24,"4x5"),x+37,y,font="4x5",color=WHITE)
        when=g["when"].split(" ")[0] if g["when"] else "TBD"
        c.text(clipped(c,when,23,"4x5"),x+84,y,font="4x5",color=GOLD,align="right")

def f1_qualifying(c,g,card,demo_mode):
    if card==2:
        f1_order(c,g,demo_mode,"F1 QUALIFYING ORDER")
        return
    status=g["segment"] or ("LIVE" if g["state"]=="live" else "FINAL" if g["state"]=="final" else "PRE-SESSION")
    if card==0:
        rail(c,g["race"],status,demo_mode,"#F37B67","#0E090A","assets/marks/f1-series.png")
        c.line(58,11,58,29,LINE)
        c.line(140,11,140,29,LINE)
        shape=track(g)
        if shape:
            for i in range(1,len(shape)):
                a,b=shape[i-1],shape[i]
                c.line(int(a[0])+8,int(a[1])+10,int(b[0])+8,int(b[1])+10,"#FFAA92")
            c.rect(int(shape[0][0])+8,int(shape[0][1])+10,int(shape[0][0])+9,int(shape[0][1])+11,fill=GOLD)
            c.text("CIRCUIT",31,26,font="4x5",color=DIM,align="center")
        else:
            c.text("MAP N/A",31,18,font="4x5",color=DIM,align="center")
        if g["state"]=="pre":
            c.text("UK START",99,11,font="4x5",color=DIM,align="center")
            c.text(g["kickoff"] or "TIME TBD",99,20,font="4x5",color=GOLD,align="center")
        elif g["top"]:
            for pos in [1,2,3]:
                if pos in g["top"]:
                    y=10+(pos-1)*7
                    c.text("P"+str(pos),63,y,font="4x5",color=GOLD)
                    c.text(clipped(c,g["top"][pos],58,"4x5"),78,y,font="4x5",color=WHITE)
        else:
            c.text("ORDER N/A",99,18,font="4x5",color=DIM,align="center")
        c.text("HAMILTON",164,11,font="4x5",color=DIM,align="center")
        c.text("P"+str(g["ham"]) if g["ham"]!=None and g["state"]!="pre" else "--",164,19,font="7x10",color=GOLD,align="center")
        return
    rail(c,"QUALIFYING SESSION",status,demo_mode,"#F37B67","#0E090A")
    state=g["state"]
    weather=g.get("weather",{})
    if state=="live" and g["session_clock"]:
        c.text(g["session_clock"],60,10,font="9x12",color=WHITE,align="center")
        c.text("TIME LEFT",60,25,font="4x5",color=GOLD,align="center")
    elif state=="final":
        c.text("SESSION OVER",60,14,font="5x7",color=GOLD,align="center")
    elif state=="pre":
        c.text(g["kickoff"] or "TIME TBD",60,14,font="5x7",color=WHITE,align="center")
        c.text("UK START",60,25,font="4x5",color=GOLD,align="center")
    else:
        c.text("SESSION CLOCK N/A",60,17,font="4x5",color=DIM,align="center")
    c.line(121,10,121,29,LINE)
    if "air_c" in weather:
        c.text("AIR "+str(weather["air_c"])+"C",128,10,font="4x5",color=WHITE)
    if "track_c" in weather:
        c.text("TRACK "+str(weather["track_c"])+"C",128,17,font="4x5",color=WHITE)
    if "rain" in weather:
        c.text("WET" if weather["rain"] else "DRY",128,24,font="4x5",color="#8EB7FF" if weather["rain"] else GOLD)
    elif "rain_chance" in weather:
        c.text("RAIN "+str(weather["rain_chance"])+"%",128,24,font="4x5",color=GOLD)
    elif not weather:
        c.text("WEATHER N/A",128,18,font="4x5",color=DIM)


def rotation_rows(games,tick):
    return [games[(tick*2+i)%len(games)] for i in range(min(2,len(games)))] if games else []

def scene_card(c,env,groups,scene,card,now,tick,demo_mode):
    profile,phase,g=scene[:3]
    if profile in ["nfl","college"] and phase=="offseason":
        league_offseason_card(c,env,profile,card,now,scene[3] if len(scene)>3 else tick,demo_mode)
        return
    if profile=="vikings" and phase=="offseason":
        if card==0:
            vikings_offseason_head(c,env,demo_mode)
        elif card==1:
            fact(c,now,demo_mode)
        else:
            vikings_offseason_card(c,env,now,scene[3] if len(scene)>3 else tick,demo_mode)
        return
    if g==None and profile=="f1" and phase=="offseason":
        f1_offseason_card(c,env,g,card,now,demo_mode)
        return
    if g==None and profile in ["texas","army"] and phase=="offseason":
        college_team_scene(c,env,groups,profile,phase,g,card,now,scene[3] if len(scene)>3 else tick,demo_mode)
        return
    if g==None:
        if card==0 and future_games(env,now):
            schedule(c,future_games(env,now),demo_mode)
        elif card==2:
            draw_table(c,env,now,demo_mode)
        else:
            fact(c,now,demo_mode)
        return
    if profile in ["texas","army"]:
        college_team_scene(c,env,groups,profile,phase,g,card,now,scene[3] if len(scene)>3 else tick,demo_mode)
        return
    if profile=="college":
        wide_gridiron_scene(c,env,"college",phase,card,now,scene[3] if len(scene)>3 else tick,demo_mode)
        return
    if profile=="cycling":
        if g["state"]=="live" or g["state"]=="final":
            cycling_stage_card(c,g,card,demo_mode,tick)
            return
        if phase in ["game day","between"] and card==1:
            cycling_pregame_profile(c,g,demo_mode)
            return
        if phase=="game day" and card==2:
            cycling_pregame_gc(c,g,demo_mode,scene[3] if len(scene)>3 else tick)
            return
        rail(c,"CYCLING CALENDAR",{"game day":"RACE DAY","between":"NEXT RACE","offseason":"OFFSEASON"}.get(phase,"NEXT RACE"),demo_mode,"#8EE1AF","#091415")
        if card==0:
            timing=g["when"] or "UK TIME TBD"
            if phase=="between" and g["start"]-now>86400:
                days=(g["start"]-now+86399)//86400
                timing=str(days)+" DAYS TO GO / "+timing
            c.image("assets/cyclist-icon.png",7,9)
            if g["race"]=="TOUR DE FRANCE":
                c.image("assets/marks/cycling-tour.png",151,10)
                c.text(clipped(c,g["race"],101,"5x7"),46,11,font="5x7",color=WHITE)
                c.text(clipped(c,timing,135,"4x5"),46,25,font="4x5",color=GOLD)
            else:
                c.text(clipped(c,g["race"],135,"6x8"),46,11,font="6x8",color=WHITE)
                c.text(clipped(c,timing,135,"4x5"),46,25,font="4x5",color=GOLD)
        elif card==1:
            c.text(clipped(c,g["venue"] or "VENUE NOT CONFIRMED",174,"5x7"),96,11,font="5x7",color=WHITE,align="center")
            c.text(clipped(c,g["profile"] or "ROUTE NOT CONFIRMED",174,"4x5"),96,24,font="4x5",color=GOLD,align="center")
        else:
            c.text("RIDERS TO WATCH",96,11,font="5x7",color=WHITE,align="center")
            c.text(clipped(c,g["riders"] or "START LIST NOT CONFIRMED",174,"4x5"),96,24,font="4x5",color=GOLD,align="center")
        return
    if profile=="f1":
        turn=scene[3] if len(scene)>3 else tick
        if phase=="offseason":
            f1_offseason_card(c,env,g,card,now,demo_mode)
        elif phase=="between" and g["state"]=="pre":
            if card==0:
                f1_next_head(c,g,now,phase,demo_mode)
            elif card==1:
                f1_championship(c,g,demo_mode,turn=turn)
            else:
                f1_next_races(c,env,g,now,turn,demo_mode)
        elif g["session"]=="qualifying":
            f1_qualifying(c,g,card,demo_mode)
        elif card==0:
            draw_f1(c,g,demo_mode)
        elif phase=="game day":
            if card==1:
                f1_grid_card(c,g,demo_mode)
            else:
                f1_championship(c,g,demo_mode,turn=turn)
        elif phase=="final":
            f1_championship(c,g,demo_mode,constructors=card==2,turn=turn)
        elif card==1:
            f1_progress(c,g,demo_mode)
        else:
            f1_order(c,g,demo_mode)
        return
    if profile=="vikings":
        if card==0:
            if phase=="between" and future_games(env,now):
                vikings_offseason_card(c,env,now,scene[3] if len(scene)>3 else tick,demo_mode,True)
            elif phase=="between" and g["state"]=="pre":
                profile_schedule(c,profile,g,phase,demo_mode)
            elif phase=="final" or (phase=="between" and g["state"]=="final"):
                branded_final_score(c,profile,g,demo_mode,"FINAL" if phase=="final" else "LAST RESULT")
            else:
                draw(c,g,demo_mode)
        elif card==1:
            if phase=="game day":
                vikings_injuries(c,g["a"],g["h"],g.get("pregame_notes",{}).get("injuries",[]),demo_mode,scene[3] if len(scene)>3 else tick)
            elif phase=="live":
                vikings_live_drive(c,g,demo_mode)
            elif phase=="final":
                vikings_final_summary(c,g,demo_mode,scene[3] if len(scene)>3 else tick)
            else:
                fact(c,now,demo_mode)
        elif phase=="game day":
            vikings_pregame_context(c,g,demo_mode)
        elif phase=="live":
            vikings_live_stats(c,g,demo_mode,tick)
        elif phase=="final":
            draw_table(c,env,now,demo_mode,turn=scene[3] if len(scene)>3 else tick)
        else:
            draw_table(c,env,now,demo_mode)
        return
    if profile=="nfl":
        wide_gridiron_scene(c,env,"nfl",phase,card,now,scene[3] if len(scene)>3 else tick,demo_mode)
        return
    block=groups[profile]
    if card==0:
        if phase in ["between","offseason"] and g["state"]=="pre":
            profile_schedule(c,profile,g,phase,demo_mode)
        elif profile in TEAM_PROFILE_CODES and g["state"]=="final":
            branded_final_score(c,profile,g,demo_mode,"FINAL" if phase=="final" else "LAST RESULT")
        else:
            draw(c,g,demo_mode,PROFILE_TITLES[profile] if g["sport"]=="college" else "")
        return
    future=sorted(block["pre"],key=sortkey)
    final=sorted(block["final"],key=sortkey)
    m=g["matchup"]
    if card==1 and phase=="game day" and m and (m["tv"] or m["af"] or m["hf"]):
        game_day_info(c,g,demo_mode)
        return
    if card==2 and phase=="game day" and m and m["history"]:
        recent_meetings(c,g,demo_mode)
        return
    if card==1 and phase in ["between","offseason"] and profile=="lakers":
        lakers_fixture_card(c,sorted(block["pre"],key=by_start),scene[3] if len(scene)>3 else tick,demo_mode)
    elif card==1 and phase in ["live","final"] and profile=="lakers":
        lakers_leaders_card(c,g,demo_mode,scene[3] if len(scene)>3 else tick)
    elif card==1 and phase=="final" and profile in ["derby","eng-football","eng-rugby"]:
        team_fixture_card(c,profile,sorted(block["pre"],key=by_start),scene[3] if len(scene)>3 else tick,demo_mode)
    elif card==1 and phase=="live" and profile in ["derby","eng-football","eng-rugby"]:
        football_goal_card(c,g,demo_mode,scene[3] if len(scene)>3 else tick)
    elif card==1 and phase=="live":
        scene_rows(c,PROFILE_TITLES[profile],"MATCH", [g],demo_mode)
    elif card==2 and sports_table(c,env,profile,now,demo_mode):
        return
    elif future or final:
        scene_rows(c,PROFILE_TITLES[profile],"NEXT / FINAL",rotation_rows((final+future if card==1 else future+final),tick),demo_mode)
    elif card==2 and g["extra"]:
        neutral(c,"WEST TABLE",g["extra"],demo_mode)
    else:
        neutral(c,"MATCH CONTEXT","NO VERIFIED UPDATE",demo_mode)

def render_rotation(c,ctx,card):
    now=ctx.now.unix
    tick=now//120
    focus=ctx.inputs.get("focus","Auto")
    demo_mode=ctx.inputs.get("source","Scores" if APPROVED_FEED else "Auto preview")!="Scores"
    pinned=[]
    if demo_mode:
        display=ctx.inputs.get("scene","Auto preview")
        automatic=display=="Auto preview" or ctx.inputs.get("source","Scores" if APPROVED_FEED else "Auto preview")=="Auto preview"
        if automatic:
            demo_slot=tick%35
            # Exercise a whole scene lineup before the next demo situation.
            # All dates/scores are illustrative and the confirmed-score test lasts one turn.
            if focus=="Minnesota":
                phase=["game day","live","final","between","offseason"][tick%5]
                display="Vikings — "+{"game day":"Game Day","live":"Live","final":"Final","between":"Between Events","offseason":"Offseason"}[phase]
            elif focus=="Pro football":
                display=["Vikings preview","Review NFL overlap","Review NFL overlap","Scoring moment","Review expired score","Between events"][tick%6]
            elif demo_slot==0:
                display="Vikings preview"
                tick=0
            elif demo_slot<4:
                display="Test - simultaneous live events"
                tick=demo_slot-1
            elif demo_slot<6:
                display="Review NFL overlap"
                tick=demo_slot-4
            elif demo_slot==6:
                display="Scoring moment"
                tick=0
            elif demo_slot<10:
                display="Review expired score"
                tick=demo_slot-7
            elif demo_slot<13:
                display="Cycling race"
                tick=demo_slot-10
            elif demo_slot<24:
                display="Between events"
                tick=demo_slot-13
            elif demo_slot<27:
                display="College Saturday"
                tick=demo_slot-24
            elif demo_slot<29:
                display="Vikings — Final"
                tick=demo_slot-27
            else:
                display=["Review rushing TD","Review return TD","Review field goal","Review Derby goal","Review England goal","Review England try"][demo_slot-29]
                tick=0
        pinned=review_choice(display)
        if pinned:
            focus="Auto"
            env=review_fixture(pinned[0],pinned[1],now)
        elif display in ["Texas profile","Army profile"]:
            profile="texas" if display=="Texas profile" else "army"
            phase=["game day","live","final","between","offseason"][tick%5]
            env=college_demo(profile,phase,now)
        else:
            env=rotation_fixture(REVIEW_TESTS.get(display,display),now)
    else:
        env,error,line=feed(ctx)
        if env==None:
            if card==0:
                neutral(c,error,line,False)
            elif card==1:
                fact(c,now,False)
            else:
                draw_table(c,{},now,False)
            return
    groups=build_groups(env,now,focus)
    if pinned:
        profile,phase=pinned
        state="live" if phase in ["live","qualifying"] else "final" if phase=="final" else "pre"
        rows=groups.get(profile,{}).get(state,[])
        if rows or phase=="offseason draft":
            if card==0:
                print("Preview: "+display)
            mode="live" if phase=="qualifying" else "offseason" if phase=="offseason draft" else phase
            scene_card(c,env,groups,[profile,mode,rows[0] if rows else None],card,now,tick,True)
        else:
            neutral(c,"DEMO FIXTURE ERROR","NO "+profile.upper()+" SCENE",True)
        return
    urgent=fresh_scoring_game(groups,now)
    if urgent!=None:
        scoring_scene(c,urgent,urgent["moment"],card,demo_mode)
        return
    scene=rotation_pick(groups,env,now,tick,focus)
    if demo_mode and card==0:
        print("Auto turn: "+PROFILE_TITLES.get(scene[0],scene[0])+" / "+scene[1].upper())
    game=scene[2]
    moment=game.get("moment") if game!=None and scene[1]=="live" else None
    if moment and card==1 and scene[0] not in ["vikings","derby","eng-football","eng-rugby","texas","army","nfl","college"]:
        scoring_detail(c,moment,"LAST SCORE",demo_mode)
        return
    scene_turn=tick
    if scene[0]=="cycling" and scene[1]=="live":
        active_sports={}
        for block in groups.values():
            if block["live"]:
                active_sports[block["sport"]]=True
        scene_turn=tick//max(1,len(active_sports))
    scene_card(c,env,groups,scene,card,now,scene_turn,demo_mode)

def fresh_scoring_game(groups,now):
    # One actual refresh window, independent of the current rotation slot.
    # The freshest significant play wins; if exactly tied, favour a Minnesota score.
    best=None
    best_key=None
    for profile in PROFILE_ORDER:
        gset=groups.get(profile)
        if not gset:
            continue
        for g in gset["live"]:
            m=g.get("moment")
            if not m or (not m["big"] and not (m["kind"]=="field_goal" and m["sport"]=="nfl" and m["team"]=="MIN")) or now-m["occurred"]>=120:
                continue
            # Dedicated followed games can take over the next refresh. Other league
            # scores stay in the wider league scoring card so busy slates cannot starve other sports.
            if profile in ["nfl","college"]:
                continue
            if profile not in ["vikings","texas","army","derby","eng-football","eng-rugby"]:
                continue
            tie=0 if g["sport"]=="nfl" and m["team"]=="MIN" else 1
            key=[-m["occurred"],tie,g["sport"],g["a"],g["h"]]
            if best_key==None or key<best_key:
                best,best_key=g,key
    return best



def college_game_note(row,now):
    info=object(row.get("college_detail"))
    seen=info.get("observed_unix")
    if info.get("confirmed")!=True or not numeric(seen) or seen>now+60 or now-seen>3600:
        return ""
    return safe(info.get("summary"),34)

def cfb_valid_team(env,code,now):
    record=object(object(env.get("college_teams")).get(code))
    stamp,season=record.get("observed_unix"),record.get("season")
    if not numeric(stamp) or stamp>now+60 or not numeric(season) or not (1900<=season and season<=2100):
        return {}
    if record.get("season_final")!=True and now-stamp>9*86400:
        return {}
    return record

def cfb_team_summary(c,title,code,record,demo_mode,intro=False):
    if not record:
        neutral(c,title,"NO VERIFIED TEAM TABLE",demo_mode)
        return
    season=str(int(record["season"]))
    rail(c,title,season+" FINAL" if record.get("season_final")==True else "TEAM TABLE",demo_mode,identity_colour("college",code))
    form=safe(record.get("record"),12)
    conf=safe(record.get("conference"),18)
    rank=record.get("conference_rank")
    rank=numeric(rank) and 1<=rank and rank<=24 and int(rank)
    poll=record.get("poll_rank")
    poll=numeric(poll) and 1<=poll and poll<=25 and int(poll)
    row1=conf+(" "+str(rank) if rank else "") if conf else ""
    row2="RECORD "+form if form else ""
    if poll:
        row2+=(" / " if row2 else "")+"AP "+str(poll)
    mark=team_mark("college",code)
    if intro:
        team_intro_mark(c,"college",code)
    elif mark:
        c.image(mark,9,11)
    c.text(clipped(c,row1 or "CONFERENCE PLACE N/A",124,"5x7"),106,12,font="5x7",color=GOLD,align="center")
    c.text(clipped(c,row2 or "RECORD AND POLL N/A",124,"4x5"),106,24,font="4x5",color=DIM,align="center")

def college_team_scene(c,env,groups,profile,phase,g,card,now,tick,demo_mode):
    code="TEX" if profile=="texas" else "ARMY"
    title=PROFILE_TITLES[profile]
    record=cfb_valid_team(env,code,now)
    block=groups.get(profile,{"pre":[],"final":[]})
    next_up=sorted(block["pre"],key=by_start)
    if phase=="offseason":
        if card==0:
            cfb_team_summary(c,title,code,record,demo_mode,True)
        elif card==1:
            recruit=object(object(env.get("college_recruiting")).get(code))
            seen=recruit.get("observed_unix")
            summary=safe(recruit.get("summary"),40)
            if recruit.get("confirmed")==True and numeric(seen) and seen<=now+60 and now-seen<=9*86400 and summary:
                neutral(c,code+" RECRUITING",summary,demo_mode)
            else:
                neutral(c,code+" / HOME TRADITION","DKR-TEXAS MEMORIAL" if code=="TEX" else "MICHIE STADIUM",demo_mode)
        elif next_up:
            team_fixture_card(c,profile,next_up,tick,demo_mode)
        else:
            neutral(c,code+" SCHEDULE","NO CONFIRMED FIXTURES",demo_mode)
        return
    if card==0:
        if phase=="game day":
            vikings_game_day(c,g,demo_mode)
        elif phase=="between":
            team_fixture_card(c,profile,next_up,tick,demo_mode,True)
        elif phase=="final":
            branded_final_score(c,profile,g,demo_mode)
        else:
            draw(c,g,demo_mode,title)
        return
    if card==1:
        if phase=="game day":
            vikings_injuries(c,g["a"],g["h"],g.get("pregame_notes",{}).get("injuries",[]),demo_mode,tick,"college")
        elif phase=="live":
            vikings_live_drive(c,g,demo_mode)
        elif phase=="final":
            vikings_final_summary(c,g,demo_mode,tick)
        else:
            if block["final"]:
                scene_rows(c,title,"RECENT",sorted(block["final"],key=sortkey)[:2],demo_mode)
            else:
                neutral(c,code+" HISTORY","DKR-TEXAS MEMORIAL" if code=="TEX" else "MICHIE STADIUM",demo_mode)
        return
    if phase=="game day":
        vikings_pregame_context(c,g,demo_mode)
    elif phase=="live":
        vikings_live_stats(c,g,demo_mode,tick)
    elif phase=="final" and tick%2==1 and sports_table(c,env,profile,now,demo_mode):
        return
    else:
        cfb_team_summary(c,title,code,record,demo_mode)


def gridiron_league_games(env,sport,now):
    known={}
    buckets={"live":[],"final":[],"pre":[]}
    schedule_key="nfl_schedule" if sport=="nfl" else "college_schedule"
    history_key="nfl_results" if sport=="nfl" else "college_results"
    for raw in array(env.get("events"))[:180]+array(env.get(schedule_key))[:180]+array(env.get(history_key))[:180]:
        row=object(raw)
        if row.get("sport")!=sport:
            continue
        g=candidate(row,now,"Auto",pre_window=14*86400,college_all=True,final_window=8*86400)
        if g==None:
            continue
        key=(g["a"],g["h"],int(g["start"]))
        if key in known:
            continue
        known[key]=True
        buckets[g["state"]].append(g)
    return [sorted(buckets["live"],key=score_margin_key),sorted(buckets["final"],key=sortkey),sorted(buckets["pre"],key=by_start)]

def score_margin_key(g):
    return [abs(g["as"]-g["hs"]),g["rank"],g["a"],g["h"]]

def latest_score_key(g):
    return [-g["moment"]["occurred"],g["a"],g["h"]]

def league_page(rows,turn,size):
    count=max(1,(len(rows)+size-1)//size)
    page=turn%count
    first=max(0,min(page*size,len(rows)-size))
    return [rows[first:first+size],str(page+1)+"/"+str(count) if count>1 else ""]

def wide_match_identity(c,g,y):
    sport=g["sport"]
    away,home=g["a"],g["h"]
    a,h=team_mark(sport,away,True),team_mark(sport,home,True)
    if a:
        c.image(a,8,y,12,6)
    if h:
        c.image(h,104,y,12,6)
    c.text(clipped(c,away,23,"4x5"),22,y,font="4x5",color=identity_colour(sport,away))
    c.text(clipped(c,home,22,"4x5"),101,y,font="4x5",color=identity_colour(sport,home),align="right")
    score="V" if g["state"]=="pre" else str(int(g["as"]))+"-"+str(int(g["hs"]))
    c.text(clipped(c,score,33,"4x5"),63,y,font="4x5",color=WHITE,align="center")

def short_uk_time(value):
    parts=value.split(" ",1)
    return parts[0] if len(parts)>1 and parts[1] in ["GMT","BST"] else value

def wide_grid_rows(c,title,status,rows,turn,demo_mode,redzone=False):
    visible,page=league_page(rows,turn,4)
    has_fixtures=bool(visible) and visible[0]["state"]=="pre"
    rail(c,title,("UK "+page) if has_fixtures and page else "UK TIMES" if has_fixtures else page or status,demo_mode,"#F27D77" if redzone else "#89C9C0","#090E10")
    if not visible:
        c.text("NO VERIFIED "+("RED-ZONE GAMES" if redzone else "GAMES"),96,18,font="4x5",color=DIM,align="center")
        return
    for i,g in enumerate(visible):
        y=9+i*6
        if i%2==0:
            c.rect(8,y,183,y+4,fill="#172026")
        wide_match_identity(c,g,y)
        if g["state"]=="pre":
            note=(g["localdate"]+" "+short_uk_time(g["when"])).strip() or "TIME TBD"
        elif g["state"]=="final":
            note=(g["localdate"]+" FINAL").strip() if g["localdate"] else "FINAL"
        else:
            note=g["redzone"] if redzone else (g["period"]+" "+g["clock"]).strip() or "LIVE"
        c.text(clipped(c,note,65,"4x5"),182,y,font="4x5",color=GOLD if redzone or g["state"]=="pre" else DIM,align="right")

def wide_recent_scores(c,sport,recent,turn,demo_mode):
    visible,page=league_page(recent,turn,2)
    rail(c,"NFL SCORING" if sport=="nfl" else "CFB SCORING",page or "RECENT",demo_mode,GOLD,"#100919")
    if not visible:
        c.text("NO VERIFIED RECENT SCORES",96,18,font="4x5",color=DIM,align="center")
        return
    for i,g in enumerate(visible):
        y=9+i*11
        play=g["moment"]
        wide_match_identity(c,g,y)
        event=str(play["yards"])+"-YD "+("TD" if play["kind"]=="touchdown" else "FG" if play["kind"]=="field_goal" else play["label"]) if play["yards"] else play["label"]
        c.text(clipped(c,event,65,"4x5"),182,y,font="4x5",color=identity_colour(sport,play["team"]),align="right")
        person=play["team"]+" "+(play["scorer"] or "SCORER N/A")
        if play["assist"]:
            person+=" FROM "+play["assist"]
        c.text(clipped(c,person,174,"4x5"),9,y+6,font="4x5",color=DIM)

def wide_league_standings(c,env,sport,now,turn,demo_mode):
    data=object(object(env.get("league_tables")).get(sport))
    seen=data.get("observed_unix")
    tables=[]
    if data.get("confirmed")==True and numeric(seen) and seen<=now+60 and now-seen<=9*86400:
        for name,items in object(data.get("conferences")).items():
            title=safe(name,20)
            if sport=="nfl" and title not in ["AFC","NFC"]:
                continue
            rows=ranked(items,32 if sport=="nfl" else 40)
            if title and rows:
                tables.append([title,rows])
    if sport=="college":
        cfp=object(env.get("cfp"))
        stamp=cfp.get("observed_unix")
        if numeric(stamp) and stamp<=now+60 and (cfp.get("season_final")==True or now-stamp<=9*86400):
            rows=ranked(cfp.get("rankings"),25)
            if rows:
                tables.insert(0,["CFP RANKINGS",rows])
    if not tables:
        neutral(c,"NFL STANDINGS" if sport=="nfl" else "CFB STANDINGS","NO VERIFIED LEAGUE TABLE",demo_mode)
        return
    title,rows=tables[turn%len(tables)]
    visible,page=league_page(rows,turn//len(tables),8)
    rail(c,title+" STANDINGS" if title!="CFP RANKINGS" else title,page or "TABLE",demo_mode,"#89C9C0","#090E10")
    standings_cells(c,sport,visible)

def wide_gridiron_scene(c,env,sport,phase,card,now,turn,demo_mode):
    name="NFL" if sport=="nfl" else "CFB"
    live,final,upcoming=gridiron_league_games(env,sport,now)
    if phase!="live":
        if card==0:
            wide_grid_rows(c,name+" RESULTS","FINAL",final,turn,demo_mode)
        elif card==1:
            wide_grid_rows(c,name+" FIXTURES","UK TIMES",upcoming,turn,demo_mode)
        else:
            wide_league_standings(c,env,sport,now,turn,demo_mode)
        return
    red=[g for g in live if g.get("redzone")]
    latest=sorted([g for g in live+final if g.get("moment") and now-g["moment"]["occurred"]<=720],key=latest_score_key)
    other=[g for g in live if g not in red and g not in latest]
    fallback=other[:4] if not red else []
    remaining=[g for g in other if g not in fallback]
    if card==0:
        if red:
            wide_grid_rows(c,name+" RED ZONE","INSIDE 20",red,turn,demo_mode,True)
        elif fallback:
            wide_grid_rows(c,name+" LIVE","NO RZ",fallback,turn,demo_mode)
        else:
            rail(c,name+" RED ZONE","LIVE",demo_mode,"#F27D77","#090E10")
            c.text("NO VERIFIED RED-ZONE GAMES",96,18,font="4x5",color=DIM,align="center")
    elif card==1:
        if latest:
            wide_recent_scores(c,sport,latest,turn,demo_mode)
        elif final:
            wide_grid_rows(c,name+" RECENT FINALS","FINAL",final,turn,demo_mode)
        else:
            wide_recent_scores(c,sport,latest,turn,demo_mode)
    elif remaining:
        wide_grid_rows(c,name+" OTHER LIVE","LIVE",remaining,turn,demo_mode)
    elif upcoming:
        wide_grid_rows(c,name+" NEXT UP","UK TIMES",upcoming,turn,demo_mode)
    elif final:
        wide_grid_rows(c,name+" RESULTS","FINAL",final,turn,demo_mode)
    else:
        neutral(c,name+" SCOREBOARD","NO OTHER LIVE GAMES",demo_mode)

def demo_league_table(sport,now):
    if sport=="nfl":
        items={"AFC":["KC","BUF","BAL","HOU","DEN","LAC","PIT","CIN","IND","MIA","JAX","NE","NYJ","LV","CLE","TEN"],
               "NFC":["DET","PHI","LAR","TB","MIN","GB","SEA","WSH","DAL","SF","CHI","ATL","ARI","NO","CAR","NYG"]}
    else:
        items={"SEC":["UGA","TEX","ALA","LSU","TAMU","OU","ARK","FLA"],"BIG TEN":["OSU","ORE","PSU","MICH","IOWA","USC","WIS","NEB"],
               "ACC":["CLEM","MIA","FSU","DUKE","PITT","UNC","VT","SYR"],"BIG 12":["BYU","ASU","KU","KSU","TTU","TCU","BAY","ISU"],
               "AMERICAN":["TULN","NAVY","ARMY","RICE","TEM","ECU","UAB","USF"]}
    tables={}
    for title,teams in items.items():
        tables[title]=[{"rank":i+1,"team":team,"record":str((13 if sport=="nfl" else 11)-i//2)+"-"+str((3 if sport=="nfl" else 1)+i//2)} for i,team in enumerate(teams)]
    return {"confirmed":True,"observed_unix":now-300,"conferences":tables}

def wide_league_demo(sport,phase,now):
    result_pairs=[("PHI","DAL"),("BUF","KC"),("GB","CHI"),("LAR","SEA")] if sport=="nfl" else [("ORE","PSU"),("OSU","MICH"),("UGA","ALA"),("TAMU","LSU")]
    red_pairs=[("BAL","PIT"),("SF","ARI"),("HOU","JAX"),("DEN","LAC")] if sport=="nfl" else [("CLEM","MIA"),("OU","UGA"),("PSU","IOWA"),("BYU","ASU")]
    move_pairs=[("NYJ","MIA"),("NO","TB"),("ATL","CAR")] if sport=="nfl" else [("USC","UCLA"),("FSU","DUKE"),("KSU","KU")]
    other_pairs=[("NE","IND"),("CLE","CIN"),("LV","TEN"),("WSH","NYG"),("GB","SEA")] if sport=="nfl" else [("WIS","NEB"),("PITT","SYR"),("TTU","BAY"),("ECU","UAB"),("UNC","VT")]
    upcoming_pairs=[("CHI","MIN"),("KC","BAL"),("PHI","NYG"),("SEA","LAR"),("HOU","TEN")] if sport=="nfl" else [("TEX","ARK"),("ARMY","NAVY"),("OSU","ORE"),("CLEM","FSU"),("TULN","RICE")]
    events=[]
    for i,(a,h) in enumerate(result_pairs):
        g=sample(now,sport,a,h,"final")
        g["start_unix"]=now-(2+i)*86400
        g["updated_unix"]=now-(1+i)*86400
        g["away_score"]=17+i*3
        g["home_score"]=24+i*2
        g["local_date"]=["21 DEC","20 DEC","19 DEC","18 DEC"][i]
        if phase=="final" and i==0:
            g["updated_unix"]=now-100
        events.append(g)
    if phase=="live":
        scorers=["J WADDLE","C MCLAUGHLIN","C HUBBARD"] if sport=="nfl" else ["J WILLIAMS","T JOHNSON","A DAVIS"]
        passer="T TAGOVAILOA" if sport=="nfl" else "N IAMALEAVA"
        for i,(a,h) in enumerate(red_pairs):
            g=sample(now,sport,a,h,"live")
            g["situation"]["yard_line"]=4+i*4
            g["away_score"]=14+i*3
            g["home_score"]=17+i*3
            events.append(g)
        for i,(a,h) in enumerate(move_pairs):
            g=sample(now,sport,a,h,"live")
            g["latest_scoring_play"]={"id":"wide-demo-"+str(i),"confirmed":True,"team":h,
                "kind":"touchdown" if i!=1 else "field_goal","style":"pass" if i==0 else "rush" if i==2 else "",
                "yards":37 if i==0 else 48 if i==1 else 8,"scorer":scorers[i],
                "assist":passer if i==0 else "","away_score":g["away_score"],"home_score":g["home_score"],
                "occurred_unix":now-(180+i*70)}
            events.append(g)
        for i,(a,h) in enumerate(other_pairs):
            g=sample(now,sport,a,h,"live")
            g["away_score"]=10+i*3
            g["home_score"]=13+i*4
            events.append(g)
    future=[]
    for i,(a,h) in enumerate(upcoming_pairs):
        g=timed_demo_game(now,sport,a,h,(0 if phase=="game day" else 3)+i)
        if phase=="game day" and i==0:
            g["start_unix"]=now+7200
        g["local_date"]=["24 DEC","25 DEC","26 DEC","27 DEC","28 DEC"][i]
        g["kickoff_uk"]=["18:00 GMT","21:25 GMT","01:20 GMT"][i%3]
        future.append(g)
    # At least one non-favorite scheduled matchup is present even in a quiet scenario.
    key="nfl_schedule" if sport=="nfl" else "college_schedule"
    env={"events":events,key:future,"league_tables":{sport:demo_league_table(sport,now)}}
    if sport=="nfl":
        env["nfc"]=sample_context(now)["nfc"]
    else:
        env["cfp"]=sample_cfp(now)
    return env

def news_order(row):
    return -row[0]

def league_offseason_card(c,env,profile,card,now,turn,demo_mode):
    label="NFL" if profile=="nfl" else "COLLEGE FOOTBALL"
    data=object(object(env.get("league_offseason")).get(profile))
    stamp=data.get("observed_unix")
    fresh=data.get("confirmed")==True and numeric(stamp) and stamp<=now+60 and now-stamp<=30*86400
    if card==0:
        rail(c,label,"OFFSEASON",demo_mode,GOLD,"#090E10")
        start=data.get("season_start_unix")
        if fresh and numeric(start) and start>=now and start-now<=370*86400:
            days=(start-now+86399)//86400
            c.text(str(days)+" DAYS",96,10,font="9x12",color=GOLD,align="center")
            c.text("UNTIL SEASON KICKOFF",96,25,font="4x5",color=WHITE,align="center")
        else:
            c.text("SEASON START NOT CONFIRMED",96,18,font="4x5",color=DIM,align="center")
        return
    news=[]
    if fresh:
        for raw in array(data.get("news"))[:20]:
            item=object(raw)
            published=item.get("published_unix")
            headline=safe(item.get("headline"),85)
            if item.get("confirmed")==True and headline and numeric(published) and published<=now+60 and now-published<=3*86400:
                news.append([published,headline,safe(item.get("source"),20),safe(item.get("detail"),85)])
    news=sorted(news,key=news_order)
    rail(c,"NFL NEWS" if profile=="nfl" else "CFB NEWS","LATEST",demo_mode,"#89C9C0","#090E10")
    if not news:
        c.text("NO VERIFIED NEWS UPDATE",96,18,font="4x5",color=DIM,align="center")
        return
    entry=news[0 if card==1 else min(1+turn%max(1,len(news)-1),len(news)-1)]
    content=entry[3] if card==2 and len(news)==1 and entry[3] else entry[1]
    words=content.split(" ")
    lines=["",""]
    idx=0
    for word in words:
        trial=(lines[idx]+" "+word).strip()
        if c.text_width(trial,font="5x7")>174:
            if idx==1:
                break
            idx=1
            trial=word
        lines[idx]=clipped(c,trial,174,"5x7")
    c.text(lines[0],96,10,font="5x7",color=WHITE,align="center")
    if lines[1]:
        c.text(lines[1],96,19,font="5x7",color=WHITE,align="center")
    if entry[2]:
        c.text(clipped(c,entry[2],174,"4x5"),96,27,font="4x5",color=DIM,align="center")

def college_wide_scene(c,env,groups,phase,g,card,now,tick,demo_mode):
    all_live,all_final,all_pre=[],[],[]
    for name in ["college","texas","army"]:
        other=groups.get(name)
        if other:
            all_live.extend(other["live"])
            all_final.extend(other["final"])
            all_pre.extend(other["pre"])
    if card==0:
        if phase=="live":
            draw(c,g,demo_mode,"COLLEGE FOOTBALL")
        elif phase=="final" and all_final:
            scene_rows(c,"COLLEGE FOOTBALL","FINALS",rotation_rows(sorted(all_final,key=sortkey),tick),demo_mode)
        else:
            scene_rows(c,"COLLEGE FOOTBALL","UK KICKOFF",rotation_rows(sorted(all_pre,key=sortkey),tick),demo_mode)
        return
    if card==1:
        for_scene=[x for x in all_live if not same_game(x,g)] if phase=="live" else all_final
        rows=for_scene or all_final or all_pre
        scene_rows(c,"AROUND COLLEGE","LIVE" if for_scene and phase=="live" else "CFB",rotation_rows(sorted(rows,key=sortkey),tick),demo_mode)
        return
    cfp=object(env.get("cfp"))
    seen,season=cfp.get("observed_unix"),cfp.get("season")
    if numeric(seen) and seen<=now+60 and numeric(season) and 1900<=season and season<=2100 and (cfp.get("season_final")==True or now-seen<=9*86400):
        leaders=ranked(cfp.get("rankings"),25)
        if leaders:
            rail(c,"CFP RANKINGS",str(int(season))+(" FINAL" if cfp.get("season_final")==True else "CFP"),demo_mode)
            rows=rotation_rows(leaders,tick)
            for i in range(len(rows)):
                pos,team,record=rows[i]
                y=11+i*10
                c.text(str(pos)+" "+team,10,y,font="5x7",color=GOLD if team in ["TEX","ARMY"] else WHITE)
                c.text(record,181,y+1,font="4x5",color=DIM,align="right")
            return
    scene_rows(c,"COLLEGE SCHEDULE","UK TIMES",rotation_rows(sorted(all_pre,key=sortkey),tick),demo_mode)

def sample_cfp(now):
    teams=["OSU","TEX","ORE","UGA","PSU","ALA","MICH","CLEM","TAMU","LSU","MIA","BYU","ND","ASU","OU","IOWA","NAVY","ARMY","USC","SMU","TULN","KSU","TTU","WIS","DUKE"]
    return {"observed_unix":now-300,"season":2026,"rankings":[{"rank":i+1,"team":team,"record":str(max(8,12-i//5))+"-"+str(1+i//5)} for i,team in enumerate(teams)]}

def college_demo(profile,phase,now):
    code,opp,conf=("TEX","TAMU","SEC") if profile=="texas" else ("ARMY","RICE","AMERICAN")
    state="live" if phase=="live" else "final" if phase=="final" else "pre"
    game=sample(now,"college",opp,code,state,home=False)
    game["venue"]="dkr" if code=="TEX" else "michie"
    if phase=="between":
        game["start_unix"]=now+4*86400
        game["local_date"]="17 OCT"
    elif phase=="offseason":
        game["start_unix"]=now+100*86400
        game["local_date"]="05 SEP"
    game["college_detail"]={"observed_unix":now-40,"confirmed":True,"summary":"TWO SECOND HALF TOUCHDOWNS"}
    game["matchup"]={
        "us_tv":{"region":"US","confirmed":True,"name":"ABC" if code=="TEX" else "CBS","observed_unix":now-180},
        "records":{"observed_unix":now-180,"teams":{code:{"wins":9 if code=="TEX" else 8,"losses":2 if code=="TEX" else 3},opp:{"wins":7,"losses":4}}},
        "form":{"observed_unix":now-180,"teams":{code:["W","W","L","W","W"],opp:["W","L","W","L","W"]}},
        "meetings":[{"state":"final","away":opp,"home":code,"away_score":17,"home_score":31,"start_unix":now-370*86400,"date_label":"12 OCT"}],
    }
    game["football_game_notes"]={"observed_unix":now-300,"injuries":[
        {"team":code,"name":"STARTING WR","status":"QUESTIONABLE","confirmed":True},
        {"team":code,"name":"STARTING LT","status":"DOUBTFUL","confirmed":True},
        {"team":opp,"name":"STARTING CB","status":"OUT","confirmed":True},
        {"team":opp,"name":"BACKUP LB","status":"QUESTIONABLE","confirmed":True}],
        "stakes":{"confirmed":True,"text":"CONFERENCE TITLE RACE"}}
    if state in ["live","final"]:
        game["game_stats"]={"confirmed":True,"observed_unix":now-20,"teams":{
            opp:{"passing_yards":205,"rushing_yards":101,"total_yards":306,"first_downs":16,"turnovers":1,"possession_seconds":1500},
            code:{"passing_yards":238 if code=="TEX" else 82,"rushing_yards":143 if code=="TEX" else 276,"total_yards":381 if code=="TEX" else 358,"first_downs":21,"turnovers":0,"possession_seconds":1740}}}
    if state=="live":
        game["drive_summary"]={"confirmed":True,"team":code,"observed_unix":now-16,"start_yard_team":code,"start_yard_line":25,"plays":7,"yards":52}
        game["latest_play"]={"confirmed":True,"occurred_unix":now-25,"clock":"06:42",
            "headline":"3-YD PASS / SHORT RIGHT" if code=="TEX" else "3-YD QB KEEP / RIGHT",
            "detail":"GAIN TO OPPONENT 23"}
    if state=="final":
        game["touchdown_scorers"]={"confirmed":True,"observed_unix":now-20,"teams":{
            opp:[{"name":"STARTING RB","count":2},{"name":"STARTING WR","count":2}],
            code:[{"name":"STARTING QB","count":1},{"name":"STARTING RB","count":2},{"name":"STARTING WR","count":1}]}}
    record={"observed_unix":now-360,"season":2026,"season_final":phase=="offseason",
            "conference":conf,"conference_rank":2 if code=="TEX" else 3,"record":"9-2" if code=="TEX" else "8-3"}
    if code=="TEX":
        record["poll_rank"]=7
    games=[game]
    if phase in ["between","offseason"]:
        opponents=["ARK","OU","UGA","FLA","TAMU","LSU"] if code=="TEX" else ["RICE","NAVY","TEM","TULN","ECU","UAB"]
        dates=["05 SEP","12 SEP","19 SEP","26 SEP","03 OCT","10 OCT"] if phase=="offseason" else ["17 OCT","24 OCT","31 OCT","07 NOV","14 NOV","21 NOV"]
        games=[]
        for i,o in enumerate(opponents):
            a,h=(o,code) if i%2==0 else (code,o)
            fixture=timed_demo_game(now,"college",a,h,(100 if phase=="offseason" else 4)+7*i)
            fixture["local_date"]=dates[i]
            fixture["kickoff_uk"]=["17:00 BST","20:30 BST","00:30 BST"][i%3]
            games.append(fixture)
    tables={"texas":[("UGA","10-1"),("TEX","9-2"),("ALA","8-3"),("LSU","8-3")],
        "army":[("TULN","10-1"),("NAVY","9-2"),("ARMY","8-3"),("RICE","7-4")]}
    return {"events":games,"profile_status":{profile:"offseason"} if phase=="offseason" else {},
            "college_teams":{code:record},
            "profile_tables":{profile:{"title":"SEC STANDINGS" if code=="TEX" else "AMERICAN TABLE","observed_unix":now-100,
                "rows":[{"team":tag,"record":rec,"rank":i+1} for i,(tag,rec) in enumerate(tables[profile])]}},
            "college_recruiting":{code:{"confirmed":True,"observed_unix":now-300,"summary":"EXAMPLE RECRUITING CLASS UPDATE"}}}



SCORE_LABELS={
    "nfl":{"touchdown":"TOUCHDOWN","field_goal":"FIELD GOAL","extra_point":"EXTRA POINT","two_point_conversion":"2PT CONVERSION","safety":"SAFETY"},
    "college":{"touchdown":"TOUCHDOWN","field_goal":"FIELD GOAL","extra_point":"EXTRA POINT","two_point_conversion":"2PT CONVERSION","safety":"SAFETY"},
    "soccer":{"goal":"GOAL","penalty_goal":"PENALTY GOAL","own_goal":"OWN GOAL"},
    "rugby":{"try":"TRY","penalty_try":"PENALTY TRY","penalty_goal":"PENALTY GOAL","drop_goal":"DROP GOAL"},
}
BIG_SCORES=["touchdown","goal","penalty_goal","own_goal","try","penalty_try"]

def scoring_play(game,sport,away,home,av,hv,start,seen,now):
    play=object(game.get("latest_scoring_play"))
    kind=play.get("kind")
    team=safe(play.get("team"),4)
    label=SCORE_LABELS.get(sport,{}).get(kind) if type(kind)=="string" else None
    stamp=play.get("occurred_unix")
    result_a,result_h=play.get("away_score"),play.get("home_score")
    event_id=play.get("id")
    if not label or type(event_id)!="string" or not event_id or play.get("confirmed")!=True or team not in [away,home]:
        return {}
    if not numeric(stamp) or stamp<start or stamp>now or stamp>seen+60 or now-stamp>720:
        return {}
    if not scoreok(result_a) or not scoreok(result_h):
        return {}
    lag=av-result_a if team==away else hv-result_h
    theirs_match=hv==result_h if team==away else av==result_a
    points=result_a if team==away else result_h
    # A conversion may already be reflected on the main scoreboard.
    extra=2 if kind in ["touchdown","try"] else 0
    minimum=6 if kind=="touchdown" else 5 if kind=="try" else 7 if kind=="penalty_try" else 3 if kind in ["field_goal","drop_goal"] or (sport=="rugby" and kind=="penalty_goal") else 2 if kind in ["two_point_conversion","safety"] else 1
    if not theirs_match or points<minimum or lag<0 or lag>extra:
        return {}
    yards=play.get("yards")
    yards=int(yards) if sport in ["nfl","college"] and numeric(yards) and 1<=yards and yards<=109 else None
    style=play.get("style")
    if type(style)!="string" or style not in ["pass","rush","return"]:
        style=""
    return {"sport":sport,"team":team,"label":label,"kind":kind,
            "big":kind in BIG_SCORES and not (sport=="rugby" and kind=="penalty_goal"),
            "occurred":int(stamp),"yards":yards,"style":style,
            "minute":int(play.get("minute")) if sport in ["soccer","rugby"] and numeric(play.get("minute")) and play.get("minute")>=1 and play.get("minute")<=120 else None,
            "scorer":safe(play.get("scorer"),25),"assist":safe(play.get("assist"),25)}

def play_icon_ball(c,x,y):
    for i in range(5):
        length=[4,6,8,6,4][i]
        c.line(x-length//2,y+i,x+length//2,y+i,"#C27A38" if i<4 else "#86502B")
    c.line(x-2,y+2,x+2,y+2,"#FFEDBA")
    c.line(x,y+1,x,y+3,"#FFEDBA")

def gridiron_play_icon(c,m,accent):
    style=m["style"]
    key="field" if m["kind"]=="field_goal" else {"pass":"receive","rush":"rush","return":"return"}.get(style,"")
    if key:
        path={"receive":"assets/play-icons/receive.png","rush":"assets/play-icons/rush.png","return":"assets/play-icons/return.png","field":"assets/play-icons/field.png"}[key]
        c.image(path,6,8,37,23)
    else:
        play_icon_ball(c,24,16)
        c.line(12,14,17,14,accent)
        c.line(11,24,17,24,accent)

def gridiron_scoring_detail(c,m,demo_mode):
    style=m["style"]
    label={"pass":"RECEIVING TD","rush":"RUSHING TD","return":"RETURN TD"}.get(style,"TOUCHDOWN") if m["kind"]=="touchdown" else m["label"]
    title=(str(m["yards"])+"-YD " if m["yards"] else "")+label
    accent="#FFD33D" if m["team"]=="MIN" else identity_colour(m["sport"],m["team"])
    retro={"pass":"assets/play-icons/receive-retro.png","rush":"assets/play-icons/rush-retro.png","return":"assets/play-icons/return-retro.png"}.get(style,"") if m["kind"]=="touchdown" else ""
    if m["kind"]=="field_goal":
        retro="assets/play-icons/field-full.png"
    if retro:
        c.fill("#150D21")
        c.rect(3,1,43,30,fill="#32174D")
        c.image(retro,4,1,40,30)
        c.line(45,1,45,30,"#4D3263")
        c.text(clipped(c,title,101 if demo_mode else 135,"4x5"),49,1,font="4x5",color=DIM)
        c.line(49,8,183,8,LINE)
        c.line(49,8,70,8,accent)
        if demo_mode:
            c.text("DEMO",183,1,font="4x5",color=GOLD,align="right")
    else:
        rail(c,title,"PLAY",demo_mode,accent,"#150D21" if m["team"]=="MIN" else BG)
        gridiron_play_icon(c,m,accent)
        c.line(44,10,44,29,"#4D3263" if m["team"]=="MIN" else LINE)
    name=m["scorer"] or m["team"]
    font="7x10" if c.text_width(name,font="7x10")<=137 else "5x7"
    c.text(clipped(c,name,137,font),114,11,font=font,color=WHITE,align="center")
    detail=("FROM " if style=="pass" else "ASSIST ")+m["assist"] if m["assist"] else "KICK IS GOOD!" if m["kind"]=="field_goal" else "INTO THE END ZONE!" if m["kind"]=="touchdown" else m["label"]
    c.text(clipped(c,detail,137,"4x5"),114,25,font="4x5",color=accent,align="center")

def football_rugby_scoring_detail(c,m,demo_mode):
    rugby=m["sport"]=="rugby"
    derby=m["team"]=="DER"
    asset="assets/play-icons/england-try-retro.png" if rugby else "assets/play-icons/derby-goal-retro.png" if derby else "assets/play-icons/england-goal-retro.png"
    base,mid,accent=("#0B1017","#353B45","#F4EEDE") if derby else ("#1B0A0E","#6B2630","#FFE4E4")
    c.fill(base)
    c.rect(3,1,43,30,fill=mid)
    c.image(asset,4,1,40,30)
    c.line(45,1,45,30,mid)
    title=(str(m["minute"])+" MIN " if m.get("minute") else "")+m["label"]
    c.text(clipped(c,title,101 if demo_mode else 135,"4x5"),49,1,font="4x5",color=accent)
    c.line(49,8,183,8,LINE)
    c.line(49,8,70,8,accent)
    if demo_mode:
        c.text("DEMO",183,1,font="4x5",color=GOLD,align="right")
    name=m["scorer"] or ("PENALTY TRY" if m["kind"]=="penalty_try" else m["team"])
    font="7x10" if c.text_width(name,font="7x10")<=137 else "5x7"
    c.text(clipped(c,name,137,font),114,11,font=font,color=WHITE,align="center")
    detail="ASSIST "+m["assist"] if m["assist"] else "OVER THE TRY LINE!" if rugby and m["kind"]=="try" else "TRY AWARDED" if rugby else "FIND THE NET!"
    c.text(clipped(c,detail,137,"4x5"),114,25,font="4x5",color=accent,align="center")

def scoring_detail(c,m,status,demo_mode):
    if m["sport"]=="nfl" and m["team"]=="MIN":
        gridiron_scoring_detail(c,m,demo_mode)
        return
    if (m["sport"]=="soccer" and m["team"] in ["DER","ENG"]) or (m["sport"]=="rugby" and m["team"]=="ENG" and m["kind"] in ["try","penalty_try"]):
        football_rugby_scoring_detail(c,m,demo_mode)
        return
    text=m["label"]
    if m["yards"]:
        text=str(m["yards"])+"-YARD "+("TD" if m["kind"]=="touchdown" else m["label"])
    if m.get("minute"):
        text=str(m["minute"])+" MIN "+text
    rail(c,text,status,demo_mode,identity_colour(m["sport"],m["team"]))
    if m["scorer"]:
        c.text(clipped(c,m["scorer"],174,"6x8"),96,11,font="6x8",color=WHITE,align="center")
    else:
        c.text(m["team"],96,11,font="6x8",color=WHITE,align="center")
    detail=""
    if m["assist"]:
        detail=("FROM " if m["style"]=="pass" else "ASSIST ") +m["assist"]
    elif m["kind"]=="touchdown" and m["style"]:
        detail={"pass":"PASSING TD","rush":"RUSHING TD","return":"RETURN TD"}[m["style"]]
    if detail:
        c.text(clipped(c,detail,174,"4x5"),96,24,font="4x5",color=GOLD,align="center")

def celebration_ball(c,gridiron,accent):
    if gridiron:
        # Original low-resolution football, tilted into the end zone.
        for i in range(11):
            length=[5,9,13,17,19,19,19,17,13,9,5][i]
            cx=165+(5-i)//2
            c.line(cx-length//2,14+i,cx+length//2,14+i,"#B26732" if i<8 else "#784024")
        c.line(160,17,170,20,"#FFF1CD")
        for i in range(4):
            c.line(161+i*2,16+i,160+i*2,18+i,"#FFF1CD")
        c.line(154,16,157,22,"#FFE4AC")
        c.line(172,16,175,20,"#FFE4AC")
        c.line(145,13,151,13,accent)
        c.line(142,17,150,17,accent)
        c.line(146,24,152,24,accent)
    else:
        # Original pixel-art football with dark polygon panels and motion trails.
        for i in range(15):
            length=[5,9,11,13,13,15,15,15,15,15,13,13,11,9,5][i]
            c.line(165-length//2,12+i,165+length//2,12+i,"#F6F4EF" if i<10 else "#BFC2C7")
        c.rect(163,17,167,21,fill="#13171E")
        c.line(162,19,168,19,"#13171E")
        c.line(163,13,165,14,"#13171E")
        c.line(158,17,160,19,"#13171E")
        c.line(171,16,171,19,"#13171E")
        c.line(161,23,163,25,"#13171E")
        c.line(169,23,170,22,"#13171E")
        c.line(144,14,155,14,accent)
        c.line(140,19,154,19,accent)
        c.line(145,25,155,25,accent)

def celebration_card(c,m,demo_mode):
    team=m["team"]
    skol=team=="MIN" and m["kind"]=="touchdown" and m["sport"]=="nfl"
    england=team=="ENG" and m["sport"]=="soccer"
    derby=team=="DER" and m["sport"]=="soccer"
    base,mid,accent=("#31105D","#612AA5","#FFD33D") if skol else ("#630C19","#A92C3A","#FFFFFF") if england else ("#171B20","#434B55","#F4EEDE")
    c.fill(base)
    # Angular end-zone floodlights, framing the lettering without obscuring it.
    for i in range(4):
        c.line(0,7+i*7,40-i*2,31,mid)
        c.line(191,7+i*7,151+i*2,31,mid)
    c.line(0,0,191,0,accent)
    c.line(0,31,191,31,accent)
    c.rect(43,8,141,28,fill=base)
    c.line(44,8,140,8,mid)
    c.line(44,29,140,29,mid)
    title="VIKINGS / TOUCHDOWN" if skol else "ENGLAND / GOAL" if england else "DERBY COUNTY / GOAL"
    c.text(title,9,2,font="4x5",color=accent)
    if demo_mode:
        c.text("DEMO",182,2,font="4x5",color="#FFD77E",align="right")
    mark=team_mark(m["sport"],team,True)
    if mark:
        c.image(mark,6,8,35,22)
    c.text("SKOL!" if skol else "GOAL!",92,9,font="16x20_bold",color=accent,align="center")
    celebration_ball(c,skol,accent)
    for x,y in [(46,11),(133,25),(180,11),(180,26)]:
        c.line(x-2,y,x+2,y,accent)
        c.line(x,y-2,x,y+2,accent)

def vikings_field_goal_hero(c,m,demo_mode):
    # Same purple-gold broadcast identity as SKOL, without touchdown fireworks.
    c.fill("#24123F")
    c.line(0,0,191,0,"#FFD33D")
    c.line(0,31,191,31,"#FFD33D")
    c.line(0,12,39,31,"#48246C")
    c.line(0,25,19,31,"#48246C")
    c.line(191,12,153,31,"#48246C")
    c.line(191,25,173,31,"#48246C")
    c.text("VIKINGS / FIELD GOAL",9,2,font="4x5",color="#FFD33D")
    if demo_mode:
        c.text("DEMO",182,2,font="4x5",color="#FFD77E",align="right")
    c.image(team_mark("nfl","MIN",True),6,8,35,22)
    c.text("3 PTS",92,9,font="16x20_bold",color="#FFD33D",align="center")
    c.image("assets/play-icons/field-full.png",148,8,35,22)

def england_try_hero(c,m,demo_mode):
    c.fill("#560C1C")
    for i in range(4):
        c.line(0,7+i*7,40-i*2,31,"#A92C3A")
        c.line(191,7+i*7,151+i*2,31,"#A92C3A")
    c.line(0,0,191,0,WHITE)
    c.line(0,31,191,31,WHITE)
    c.rect(43,8,141,28,fill="#560C1C")
    c.text("ENGLAND RUGBY / "+m["label"],9,2,font="4x5",color=WHITE)
    if demo_mode:
        c.text("DEMO",182,2,font="4x5",color="#FFD77E",align="right")
    c.image(team_mark("rugby","ENG",True),6,8,35,22)
    c.text("TRY!",92,9,font="16x20_bold",color=WHITE,align="center")
    # Oval rugby ball with England red/blue panels, not a stitched gridiron ball.
    for i in range(13):
        width=[5,9,13,17,19,21,21,21,19,17,13,9,5][i]
        c.line(165-width//2,13+i,165+width//2,13+i,"#F4F1E9" if i<10 else "#C6C3C5")
    c.line(158,16,169,24,"#C62138")
    c.line(159,16,170,23,"#C62138")
    c.line(165,14,174,21,"#273C7A")
    c.line(166,14,175,21,"#273C7A")
    c.line(143,15,152,15,WHITE)
    c.line(140,20,152,20,WHITE)
    c.line(145,25,154,25,WHITE)
    for x,y in [(46,11),(133,25),(181,11),(181,26)]:
        c.line(x-2,y,x+2,y,WHITE)
        c.line(x,y-2,x,y+2,WHITE)

def scoring_scene(c,g,m,card,demo_mode):
    if card==2:
        draw(c,g,demo_mode,"UPDATED SCORE")
    elif card==1:
        scoring_detail(c,m,"SCORING PLAY",demo_mode)
    else:
        team=m["team"]
        skol=team=="MIN" and m["kind"]=="touchdown" and m["sport"]=="nfl"
        if m["sport"]=="nfl" and team=="MIN" and m["kind"]=="field_goal":
            vikings_field_goal_hero(c,m,demo_mode)
            return
        if m["sport"]=="rugby" and team=="ENG" and m["kind"] in ["try","penalty_try"]:
            england_try_hero(c,m,demo_mode)
            return
        if skol or (m["sport"]=="soccer" and team in ["DER","ENG"] and m["big"]):
            celebration_card(c,m,demo_mode)
            return
        title=team
        accent=identity_colour(m["sport"],team)
        rail(c,title,"SCORE",demo_mode,accent,"#190D25" if skol else BG)
        mark=team_mark(m["sport"],team)
        if mark:
            c.image(mark,11,11)
        c.text(clipped(c,m["label"],142,"9x12"),108 if mark else 96,13,font="9x12",color=accent,align="center")



# Optional normalized stage feed. Unknown gaps, counts and names are not inferred.
def cycle_metres(value):
    return int(value) if numeric(value) and 0<=value and value<=500000 else None

def cycle_gap(seconds,value):
    parts=[]
    if numeric(seconds) and 0<=seconds and seconds<=7200:
        mins,secs=int(seconds)//60,int(seconds)%60
        parts.append("+"+str(mins)+":"+("0" if secs<10 else "")+str(secs))
    if value!=None:
        parts.append(str(value)+"M")
    return " ".join(parts) or "GAP N/A"

def cycling_profile_points(raw):
    points=[]
    for value in array(raw)[:96]:
        if not numeric(value) or value<0 or value>15:
            return []
        points.append(int(value))
    return points if len(points)>=2 else []

def gc_rank(row):
    return row[0]

def cycling_gc(row,now):
    block=object(row.get("gc"))
    seen=block.get("observed_unix")
    if block.get("confirmed")!=True or not numeric(seen) or seen>now+60 or now-seen>172800:
        return []
    ranks={}
    riders={}
    out=[]
    for raw in array(block.get("rows"))[:220]:
        entry=object(raw)
        rank=entry.get("rank")
        rider=safe(entry.get("rider"),26)
        gap=entry.get("gap_seconds")
        if not numeric(rank) or rank<1 or rank>220 or rank in ranks or not rider or rider in riders:
            continue
        ranks[rank]=True
        riders[rider]=True
        out.append([int(rank),rider,int(gap) if numeric(gap) and gap>=0 and gap<=259200 else None])
    return sorted(out,key=gc_rank)

def cycling_pregame_profile(c,g,demo_mode):
    rail(c,"STAGE PROFILE",g["venue"] or "RACE DAY",demo_mode,"#8EE1AF","#091415")
    points=g.get("points",[])
    if points:
        n=len(points)
        # Filled elevation trace is original display geometry; no invented route samples.
        for i in range(1,n):
            x0=8+(i-1)*106//(n-1)
            x1=8+i*106//(n-1)
            y0=29-points[i-1]
            y1=29-points[i]
            for x in range(x0,x1+1):
                y=y0+(y1-y0)*(x-x0)//max(1,x1-x0)
                c.line(x,y,x,29,"#1C3D37")
            c.line(x0,y0,x1,y1,"#8EE1AF")
        c.line(8,30,114,30,"#43564F")
    else:
        c.text("PROFILE N/A",8,18,font="4x5",color=DIM)
    km=g.get("stage_m")
    climb=g.get("climbing_m")
    if km:
        c.text(str(km//1000)+" KM",183,10,font="6x8",color=WHITE,align="right")
    else:
        c.text("DIST N/A",183,10,font="4x5",color=DIM,align="right")
    if climb!=None:
        c.text(str(climb)+" M UP",183,25,font="4x5",color=GOLD,align="right")
    elif g["profile"]:
        c.text(clipped(c,g["profile"],65,"4x5"),183,25,font="4x5",color=DIM,align="right")

def gc_gap(n):
    if n==None:
        return "--"
    if n==0:
        return "SAME TIME"
    hours,mins,secs=n//3600,(n%3600)//60,n%60
    return "+"+(str(hours)+":"+("0" if mins<10 else "") if hours else "")+str(mins)+":"+("0" if secs<10 else "")+str(secs)

def cycling_pregame_gc(c,g,demo_mode,turn):
    rows=g.get("gc",[])
    if not rows:
        rail(c,"RIDERS TO WATCH","RACE DAY",demo_mode,"#8EE1AF","#091415")
        c.text(clipped(c,g["riders"] or "START LIST NOT CONFIRMED",174,"5x7"),96,18,font="5x7",color=WHITE,align="center")
        return
    total=(len(rows)+3)//4
    page=turn%total
    rail(c,"GENERAL CLASSIFICATION",str(page+1)+"/"+str(total) if total>1 else "GC",demo_mode,GOLD,"#091415")
    for i,(rank,rider,gap) in enumerate(rows[page*4:page*4+4]):
        y=9+i*6
        if i%2==0:
            c.rect(8,y,183,y+4,fill="#14231F")
        colour=GOLD if rank==1 else "#8EE1AF" if "PIDCOCK" in rider else WHITE
        c.text(str(rank),18,y,font="4x5",color=colour,align="right")
        c.text(clipped(c,rider,105,"4x5"),28,y,font="4x5",color=colour)
        c.text("LEADER" if rank==1 and gap==0 else gc_gap(gap),182,y,font="4x5",color=DIM,align="right")

def cycling_stage(row,now):
    row=object(row)
    state=row.get("state")
    start,seen=row.get("start_unix"),row.get("updated_unix")
    name=safe(row.get("name"),28)
    if state not in ["live","final"] or not name or row.get("cancelled")==True or row.get("postponed")==True:
        return None
    if not numeric(start) or not numeric(seen) or start>now or seen<start or seen>now+60 or now-seen>(360 if state=="live" else 64800):
        return None
    metres=cycle_metres(row.get("remaining_m"))
    total=cycle_metres(row.get("stage_m"))
    if metres!=None and total!=None and metres>total:
        metres=None
    source=array(row.get("groups"))
    groups=[]
    chain_ok=True
    for i in range(min(32,len(source))):
        raw=object(source[i])
        label=safe(raw.get("name"),12)
        if not label:
            chain_ok=False
            continue
        count=raw.get("riders_total")
        count=int(count) if numeric(count) and 1<=count and count<=220 else None
        riders=[]
        for item in array(raw.get("riders"))[:32]:
            rider=safe(item,22)
            if rider and rider not in riders:
                riders.append(rider)
        if count!=None and len(riders)>count:
            riders=[]
        jerseys="".join([j for j in array(raw.get("jerseys"))[:8] if j in ["Y","G","P","W"]])
        secs=raw.get("gap_prev_s")
        secs=int(secs) if numeric(secs) and secs>=0 and secs<=7200 else None
        distance=cycle_metres(raw.get("gap_prev_m"))
        role=safe(raw.get("role"),12) or label
        groups.append({"name":label,"role":role,"total":count,"riders":riders,"jerseys":jerseys,"gap_s":secs,"gap_m":distance,
                       "gap":cycle_gap(secs,distance) if i else "LEAD"})
    points=[]
    for value in array(row.get("profile_y"))[:32]:
        if not numeric(value) or not 0<=value or value>15:
            points=[]
            break
        points.append(int(value))
    results=[]
    for item in array(row.get("results"))[:220]:
        name_=safe(item,28)
        if name_ and name_ not in results:
            results.append(name_)
    return {"sport":"cycling","state":state,"a":"","h":"","rank":2,"order":-seen,"start":start,"race":name,
            "stage":safe(row.get("stage_label"),12),"metres":metres,"total":total,"groups":groups,
            "points":points,"results":results,"focus":safe(row.get("focus_rider"),25),
            "gc":cycling_gc(row,now),"race_type":safe(row.get("race_type"),15),
            "break_gap":cycling_break_gap(groups,chain_ok)}

def cycling_break_gap(groups,chain_ok):
    if not chain_ok or not groups or groups[0]["role"] not in ["BREAK","BREAKAWAY","LEAD"]:
        return ""
    seconds,metres=0,0
    seconds_valid,metres_valid=True,True
    for r in groups[1:]:
        if r["gap_s"]==None:
            seconds_valid=False
        else:
            seconds+=r["gap_s"]
        if r["gap_m"]==None:
            metres_valid=False
        else:
            metres+=r["gap_m"]
        if r["role"]=="PELOTON" or r["name"]=="PELOTON":
            return cycle_gap(seconds if seconds_valid and seconds<=7200 else None,metres if metres_valid and metres<=500000 else None)
    return ""

def cycling_stage_card(c,g,card,demo_mode,turn):
    status=g["stage"] or ("LIVE" if g["state"]=="live" else "FINAL")
    accent="#8EE1AF"
    if g["state"]=="final":
        rows=g["results"]
        if card==0:
            rail(c,g["race"],"RACE FINAL" if g.get("race_type")=="ONE-DAY" else "STAGE FINAL",demo_mode,accent)
            if rows:
                c.image("assets/cyclist-icon.png",7,9)
                c.text(clipped(c,rows[0],135,"7x10"),112,12,font="7x10",color=GOLD,align="center")
                c.text("RACE WINNER" if g.get("race_type")=="ONE-DAY" else "STAGE WINNER",112,26,font="4x5",color=DIM,align="center")
            else:
                c.text("WINNER NOT VERIFIED",96,18,font="4x5",color=DIM,align="center")
        elif card==1:
            pages=max(1,(len(rows)+7)//8)
            page=turn%pages
            rail(c,"STAGE CLASSIFICATION" if g.get("race_type")!="ONE-DAY" else "RACE CLASSIFICATION",str(page+1)+"/"+str(pages) if pages>1 else "TOP 8",demo_mode,accent,"#091415")
            if not rows:
                c.text("RESULTS NOT VERIFIED",96,18,font="4x5",color=DIM,align="center")
            for i,rider in enumerate(rows[page*8:page*8+8]):
                x=9+(i//4)*93
                y=9+(i%4)*6
                pos=page*8+i+1
                if i%2==0:
                    c.rect(x-1,y,x+80,y+4,fill="#14231F")
                colour=GOLD if pos==1 else accent if "PIDCOCK" in rider else WHITE
                c.text(str(pos),x+10,y,font="4x5",color=colour,align="right")
                c.text(clipped(c,rider,64,"4x5"),x+16,y,font="4x5",color=colour)
        elif g.get("gc"):
            cycling_pregame_gc(c,g,demo_mode,turn)
        else:
            rail(c,"RACE RESULT","FINAL",demo_mode,accent,"#091415")
            line="NO GC IN ONE-DAY RACE" if g.get("race_type")=="ONE-DAY" else g["focus"] or "GC NOT VERIFIED"
            c.text(clipped(c,line,174,"5x7"),96,18,font="5x7",color=DIM,align="center")
        return
    if card==0:
        rail(c,g["race"],status,demo_mode,accent)
        d=g["metres"]
        km=(str(d//1000)+"."+str((d%1000)//100)+" KM") if d!=None else "KM N/A"
        c.text(km,182,14,font="7x10",align="right",color=GOLD)
        c.text("TO GO",182,25,font="4x5",align="right",color=DIM)
        n=len(g["points"])
        if n>=2:
            for i in range(1,n):
                c.line(8+(i-1)*96//(n-1),29-g["points"][i-1],8+i*96//(n-1),29-g["points"][i],accent)
            if d!=None and g["total"]:
                x=8+(g["total"]-d)*96//g["total"]
                c.line(x,12,x,29,GOLD)
        else:
            c.text("PROFILE N/A",8,17,font="4x5",color=DIM)
        return
    groups=g["groups"]
    if not groups:
        neutral(c,"CYCLING LIVE","NO VERIFIED GROUP DATA",demo_mode)
        return
    if card==1:
        lead=groups[0]
        count=str(lead["total"])+" RIDERS" if lead["total"]!=None else "COUNT N/A"
        rail(c,lead["name"],count,demo_mode,accent)
        if lead["role"] in ["BREAK","BREAKAWAY","LEAD"]:
            c.text("AHEAD OF PELOTON",9,10,font="4x5",color=DIM)
            c.text(g.get("break_gap") or "GAP N/A",182,10,font="4x5",color=GOLD,align="right")
        else:
            c.text("FIRST REPORTED GROUP",9,10,font="4x5",color=DIM)
        roster=lead["riders"]
        if not roster:
            c.text("NAMES NOT AVAILABLE",96,22,font="4x5",color=DIM,align="center")
            return
        for i in range(min(4,len(roster))):
            x=9+(i%2)*88
            y=17+(i//2)*7
            idx=(turn*4+i)%len(roster)
            c.text(clipped(c,roster[idx],84,"4x5"),x,y,font="4x5",color=GOLD if roster[idx]==g["focus"] else WHITE)
        return
    pages=max(1,(len(groups)+3)//4)
    page=turn%pages
    rail(c,"GROUPS / GAP AHEAD",str(page+1)+"/"+str(pages) if pages>1 else "LIVE",demo_mode,accent)
    rows=groups[page*4:page*4+4]
    for i,r in enumerate(rows):
        y=9+i*6
        count=str(r["total"]) if r["total"]!=None else "?"
        if i%2==0:
            c.rect(8,y,183,y+4,fill="#172A23")
        c.text(clipped(c,r["name"]+" "+count,73,"4x5"),9,y,font="4x5",color=WHITE)
        c.text(clipped(c,r["gap"],73,"4x5"),84,y,font="4x5",color=GOLD)
        for j in range(min(len(r["jerseys"]),4)):
            tag=r["jerseys"][j]
            color={"Y":"#FFD05C","G":"#7EE5A3","P":"#FF8C9B","W":"#F7F4FB"}[tag]
            c.text(tag,161+6*j,y,font="3x4",color=color)

def demo_cycling_live(now):
    return {"state":"live","name":"TOUR DE FRANCE","stage_label":"STAGE 14","start_unix":now-7200,
            "updated_unix":now-20,"remaining_m":37100,"stage_m":164000,"focus_rider":"PIDCOCK",
            "profile_y":[2,3,1,4,9,12,6,5,9,15,7,4,8,13,12,11,7],
            "groups":[
                {"name":"BREAK","riders_total":5,"riders":["PIDCOCK","HEALY","MOHORIC","POWLESS","HOULE"]},
                {"name":"CHASE","riders_total":8,"gap_prev_s":55,"gap_prev_m":680,"jerseys":["P"]},
                {"name":"PELOTON","riders_total":112,"gap_prev_s": 90,"gap_prev_m":1200,"jerseys":["Y","G","W"]}]}


def nfl_game_notes(row,away,home,now):
    data=object(row.get("football_game_notes",row.get("nfl_game_notes")))
    seen=data.get("observed_unix")
    if not numeric(seen) or seen>now+60 or now-seen>86400:
        return {}
    injuries=[]
    for raw in array(data.get("injuries")):
        r=object(raw)
        name=safe(r.get("name"),22)
        team=safe(r.get("team"),4)
        status=r.get("status")
        if r.get("confirmed")==True and name and team in [away,home] and status in ["OUT","QUESTIONABLE","DOUBTFUL","INACTIVE"]:
            injuries.append([team,name,status])
    stake=object(data.get("stakes"))
    return {"injuries":injuries,"stakes":safe(stake.get("text"),30) if stake.get("confirmed")==True else ""}

def injury_priority(row):
    return {"INACTIVE":0,"OUT":0,"DOUBTFUL":1,"QUESTIONABLE":2}.get(row[2],3)

def injury_card_name(c,name):
    if c.text_width(name,font="4x5")<=55:
        return name
    parts=name.split(" ",1)
    short=parts[0][0]+". "+parts[1] if len(parts)>1 else name
    return clipped(c,short,55,"4x5")

def vikings_injuries(c,away,home,injuries,demo_mode,tick,sport="nfl"):
    left=sorted([r for r in injuries if r[0]==away],key=injury_priority)
    right=sorted([r for r in injuries if r[0]==home],key=injury_priority)
    count=max(1,(max(len(left),len(right))+3)//4)
    page=tick%count
    c.fill("#100919")
    c.line(8,7,183,7,"#382A47")
    c.line(95,9,95,31,"#382A47")
    if demo_mode:
        c.text("DEMO",183,1,font="4x5",color=GOLD,align="right")
    c.text(away,9,1,font="4x5",color=identity_colour(sport,away))
    c.text("INJURIES",96,1,font="4x5",color=WHITE,align="center")
    c.text(home,151 if demo_mode else 183,1,font="4x5",color=identity_colour(sport,home),align="right")
    if count>1:
        c.text(str(page+1)+"/"+str(count),47,1,font="3x4",color=DIM,align="right")
    for team,rows,x in [(away,left,9),(home,right,102)]:
        visible=rows[page*4:page*4+4]
        if not visible:
            c.text("NO MORE LISTED" if rows else "NO VERIFIED LIST",x,17,font="4x5",color=DIM)
        for i in range(len(visible)):
            _,name,status=visible[i]
            y=9+i*6
            if i%2==0:
                c.rect(x-1,y,x+80,y+4,fill="#1A1123")
            c.text(injury_card_name(c,name),x,y,font="4x5",color=WHITE)
            label={"QUESTIONABLE":"QUEST","DOUBTFUL":"DOUBT","INACTIVE":"INACT"}.get(status,status)
            c.text(label,x+80,y,font="4x5",color="#FF9B96" if status in ["OUT","INACTIVE"] else GOLD,align="right")

def sports_table(c,env,profile,now,demo_mode):
    snapshot=object(object(env.get("profile_tables")).get(profile))
    updated=snapshot.get("observed_unix")
    title=safe(snapshot.get("title"),22)
    if not title or not numeric(updated) or updated>now+60 or now-updated>9*86400:
        return False
    rows=ranked(snapshot.get("rows"),32)
    if not rows:
        return False
    rail(c,title,"TABLE",demo_mode)
    sport="nba" if profile=="lakers" else "rugby" if profile=="eng-rugby" else "college" if profile in ["texas","army"] else "soccer"
    standings_cells(c,sport,rows[:4],True,TEAM_PROFILE_CODES.get(profile,""))
    return True
