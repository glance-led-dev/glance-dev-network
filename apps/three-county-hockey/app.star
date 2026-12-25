DEFAULT_TEAM = "Ennismore Eagles White"
TEAMS = {
  "Brock Township Wild White": [
    "https://brockminorhockey.com",
    "1342",
    "Brock White",
    "BRK"
  ],
  "Sturgeon Lake Thunder Red": [
    "https://sturgeonthunderhockey.ca",
    "1376",
    "Sturgeon Lake Red",
    "SLT"
  ],
  "Brock Township Wild Red": [
    "https://brockminorhockey.com",
    "1344",
    "Brock Red",
    "BRK"
  ],
  "Brock Township Wild Green": [
    "https://brockminorhockey.com",
    "1341",
    "Brock Green",
    "BRK"
  ],
  "Sturgeon Lake Thunder White": [
    "https://sturgeonthunderhockey.ca",
    "1378",
    "Sturgeon Lake White",
    "SLT"
  ],
  "Kawartha Coyotes": [
    "https://kawarthacoyotes.ca",
    "1351",
    "Kawartha",
    "KAW"
  ],
  "Highland Storm": [
    "https://highlandstorm.org",
    "1397",
    "Highland",
    "HLS"
  ],
  "Lindsay Muskies Teal": [
    "https://lindsayminorhockey.com",
    "1685",
    "Lindsay Teal",
    "LIN"
  ],
  "Mariposa Lightning": [
    "https://mariposaminorhockey.com",
    "1372",
    "Mariposa",
    "MAR"
  ],
  "Woodville Hurricanes": [
    "https://woodvillehockey.com",
    "1099",
    "Woodville",
    "WDV"
  ],
  "Ennismore Eagles Green": [
    "https://ennismoreeagles.ca",
    "1476",
    "Ennismore Green",
    "ENN"
  ],
  "Durham Crusaders Green": [
    "https://durhamcrusaders.ca",
    "1268",
    "Durham Green",
    "DUR"
  ],
  "Durham Crusaders Blue": [
    "https://durhamcrusaders.ca",
    "1267",
    "Durham Blue",
    "DUR"
  ],
  "Millbrook Stars Green": [
    "https://millbrookhockey.com",
    "1847",
    "Millbrook Green",
    "MIL"
  ],
  "Ennismore Eagles White": [
    "https://ennismoreeagles.ca",
    "1483",
    "Ennismore White",
    "ENN"
  ],
  "Orono Leafs White": [
    "https://oaaa.ca",
    "1480",
    "Orono White",
    "ORO"
  ],
  "Millbrook Stars White": [
    "https://millbrookhockey.com",
    "1846",
    "Millbrook White",
    "MIL"
  ],
  "Orono Leafs Blue": [
    "https://oaaa.ca",
    "1479",
    "Orono Blue",
    "ORO"
  ],
  "Manvers Mustangs Red": [
    "https://manvershockey.com",
    "1198",
    "Manvers Red",
    "MAN"
  ],
  "Manvers Mustangs White": [
    "https://manvershockey.com",
    "1210",
    "Manvers White",
    "MAN"
  ],
  "Manvers Mustangs Black": [
    "https://manvershockey.com",
    "1199",
    "Manvers Black",
    "MAN"
  ]
}
MONTHS = ["JAN","FEB","MAR","APR","MAY","JUN","JUL","AUG","SEP","OCT","NOV","DEC"]
WEEK = [0,3,2,5,0,3,5,1,4,6,2,4]
DAYS = [31,28,31,30,31,30,31,31,30,31,30,31]

def digits(s):
    if not s:
        return False
    for i in range(len(s)):
        if s[i] not in "0123456789":
            return False
    return True

def clip(s, limit):
    normal = s.upper()
    out = ""
    for i in range(min(len(normal),limit)):
        ch = normal[i]
        out += ch if ch in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 @-:./" else " "
    return out

def first_sunday(y,m):
    yr = y - (1 if m < 3 else 0)
    return 1 + (7 - (yr + yr//4 - yr//100 + yr//400 + WEEK[m-1] + 1)%7)%7

def eastern(stamp):
    year = int(stamp[:4])
    m = int(stamp[4:6])
    d = int(stamp[6:8])
    h = int(stamp[9:11])
    spring = first_sunday(year,3)+7
    fall = first_sunday(year,11)
    dst = (3 < m and m < 11) or (m==3 and (d>spring or (d==spring and h>=7))) or (m==11 and (d<fall or (d==fall and h<6)))
    h -= 4 if dst else 5
    if h < 0:
        h += 24
        d -= 1
        if d == 0:
            m = m-1 if m>1 else 12
            leap = year%4==0 and (year%100!=0 or year%400==0)
            d = DAYS[m-1] + (1 if m==2 and leap else 0)
    return "%s %s  %s:%s %s ET" % (MONTHS[m-1],d,(h%12 or 12),stamp[11:13],("PM" if h>=12 else "AM"))

def calendar(ctx):
    base,ident = selected(ctx)
    if base == "INVALID":
        return ["CHECK TEAM PAGE LINK", [], ""]
    response = http.get(base + "/webcal.ashx", params={"IDs":ident}, ttl_seconds=900)
    if response["status_code"] != 200 or "BEGIN:VCALENDAR" not in response["body"]:
        return ["FEED UNAVAILABLE", [], ""]
    body = response["body"].replace("\r\n","\n").replace("\n ","").replace("\n\t","")
    out = []
    label = ""
    for event in body.split("BEGIN:VEVENT")[1:300]:
        stamp = ""
        desc = ""
        for line in event.split("\n"):
            if line.startswith("DTSTART:"):
                stamp=line[8:].strip()
            if line.startswith("SUMMARY:"):
                desc=line[8:].strip()
        if not stamp or len(stamp)!=16 or stamp[8]!="T" or stamp[-1]!="Z":
            continue
        if not digits(stamp[:8]+stamp[9:15]) or int(stamp[4:6])<1 or int(stamp[4:6])>12 or int(stamp[6:8])<1 or int(stamp[6:8])>31 or int(stamp[9:11])>23 or int(stamp[11:13])>59:
            continue
        parts=desc.split(" - Game ",1)
        if len(parts)!=2 or "CANCELLED" in desc.upper() or "POSTPONED" in desc.upper() or "STATUS:CANCELLED" in event.upper():
            continue
        team = parts[0].split(" - ")[-1]
        if not label:
            label = team
        split = parts[1].split(" [",1)
        if len(split)!=2 or (not override(ctx)[0] and not split[1].startswith("U11TCRS-")):
            continue
        opponent = split[0]
        home = opponent.startswith("vs ")
        if not home and not opponent.startswith("@ "):
            continue
        opponent = opponent[3:] if home else opponent[2:]
        score = ""
        if len(split)==2 and "](" in split[1] and split[1].endswith(")"):
            result = split[1].split("](",1)[1][:-1].strip().split()
            if len(result)==2 and result[0] in ["W","L","T"]:
                nums = result[1].split("-")
                if len(nums)==2 and digits(nums[0]) and digits(nums[1]) and len(nums[0])<=2 and len(nums[1])<=2:
                    visitor = int(nums[0])
                    host = int(nums[1])
                    us = host if home else visitor
                    them = visitor if home else host
                    expected = "W" if us>them else ("L" if us<them else "T")
                    if expected==result[0]:
                        score="%s %s-%s" % (expected,us,them)
        out.append([stamp,opponent,home,score])
    return ["",out,label]

CLUBS = ['https://brockminorhockey.com', 'https://durhamcrusaders.ca', 'https://ennismoreeagles.ca', 'https://highlandstorm.org', 'https://kawarthacoyotes.ca', 'https://lindsayminorhockey.com', 'https://manvershockey.com', 'https://mariposaminorhockey.com', 'https://millbrookhockey.com', 'https://oaaa.ca', 'https://sturgeonthunderhockey.ca', 'https://woodvillehockey.com']

def override(ctx):
    url=(ctx.inputs.get("teamlink","") or "").strip().split("?")[0].split("#")[0]
    if not url:
        return ["",""]
    for base in CLUBS:
        p=base+"/Teams/"
        if url.startswith(p):
            rest=url[len(p):].strip("/").split("/")
            if len(rest[0])<=8 and digits(rest[0]):
                return [base,rest[0]]
    return ["INVALID",""]

def selected(ctx):
    base,ident=override(ctx)
    if base:
        return [base,ident]
    return TEAMS[name_now(ctx)][:2]

def club_title(ctx,label):
    if override(ctx)[0]:
        return short(label) if label else "TEAM LINK"
    return TEAMS[name_now(ctx)][2]

def name_now(ctx):
    v = ctx.inputs.get("team", DEFAULT_TEAM)
    return v if v in TEAMS else DEFAULT_TEAM

def two(n):
    return ("0"+str(n))[-2:]

def stamp_now(ctx):
    n = ctx.now
    return str(n.year)+two(n.month)+two(n.day)+"T"+two(n.hour)+two(n.minute)+two(n.second)+"Z"

def tag(c, name, page, ctx):
    info = TEAMS[name]
    c.clear()
    base=selected(ctx)[0]
    if base == "https://ennismoreeagles.ca":
        c.image("eagle-head.png",8,4,w=24,h=24)
    else:
        c.text(info[3] if not override(ctx)[0] else "HCK",9,12,font="5x7",color="#A4C8D9")
    c.text(clip(page,24),39,2,font="6x8",color="#E7D783")

def line(c,a,b,ink="white"):
    c.text(clip(a,23),39,12,font="6x8",color=ink)
    c.text(clip(b,28),39,23,font="5x7",color="#C9DAE6")

def matchup(c,ctx):
    name = name_now(ctx)
    error,games,label = calendar(ctx)
    tag(c,name,club_title(ctx,label)[:17]+" / NEXT",ctx)
    next_game = []
    now = stamp_now(ctx)
    for g in games:
        if g[0]>now and (not next_game or g[0]<next_game[0]):
            next_game=g
    if error or not next_game:
        line(c,error or "NO GAME SCHEDULED","THREE COUNTY U11")
        return
    dt,opp,home,score=next_game
    line(c,("VS " if home else "AT ")+short(opp),eastern(dt))

def review(c,ctx):
    name=name_now(ctx)
    error,games,label=calendar(ctx)
    tag(c,name,club_title(ctx,label)[:17]+" / FINAL",ctx)
    last=[]
    now=stamp_now(ctx)
    for g in games:
        if g[3] and g[0]<=now and (not last or g[0]>last[0]):
            last=g
    if error or not last:
        line(c,error or "NO POSTED FINAL","THREE COUNTY U11")
        return
    line(c,last[3]+" "+short(last[1]),eastern(last[0]).split("  ")[0], "#63EE9D" if last[3].startswith("W ") else "white")

def standings(c,ctx):
    name=name_now(ctx)
    base,ident=override(ctx)
    tag(c,name,("TEAM LINK" if base else TEAMS[name][2])+" / TABLE",ctx)
    if base=="INVALID":
        line(c,"CHECK TEAM PAGE LINK","")
        return
    bits=[]
    for group in (["1084","1085"] if base else ["1084"]):
        r=http.get("https://threecountyhockey.ca/Groups/"+group+"/Standings/",ttl_seconds=900)
        if r["status_code"]!=200:
            continue
        if base:
            target='href="'+base+'/Teams/'+ident+'/Schedule/"'
            match=r["body"].split(target,1)
            if len(match)==2 and "</a>" in match[1]:
                bits=match[1].split("</a>",1)
        else:
            bits=r["body"].split(">"+name+"</a>",1)
        if len(bits)==2:
            break
    if len(bits)!=2:
        line(c,"TABLE UNAVAILABLE","THREE COUNTY U11 / U13")
        return
    cols=bits[1].split("</tr>",1)[0].split("</td>")
    nums=[]
    for col in cols[:5]:
        val=col.split(">")[-1].strip()
        if digits(val):
            nums.append(val)
    if len(nums)!=5:
        line(c,"TABLE UNAVAILABLE","THREE COUNTY U11")
        return
    line(c,"%s-%s-%s  /  %s PTS" % (nums[1],nums[2],nums[3],nums[4]),nums[0]+" GP  /  LEAGUE ONLY")

# A tournament is independent of the league feed. Read the organizer's
# public Sportsheadz tournament site; never bake a score or a team ID into it.
TOURNAMENT_HOSTS = CLUBS + ["https://lakefieldminorhockey.ca", "https://georgianbayminorhockey.ca", "https://wasagaminorhockey.com"]

def tournament_source(ctx):
    url=(ctx.inputs.get("tournamentlink","") or "").strip().split("?")[0].split("#")[0]
    if not url:
        return ["","",""]
    for base in TOURNAMENT_HOSTS:
        prefix=base+"/Tournaments/"
        if url.startswith(prefix):
            rest=url[len(prefix):].strip("/").split("/")
            if not rest or not digits(rest[0]) or len(rest[0])>8:
                return ["INVALID","",""]
            if len(rest)>=2 and rest[1]=="Teams":
                if len(rest)>=3 and digits(rest[2]) and len(rest[2])<=8:
                    return [base,rest[0],rest[2]]
                if len(rest)>2:
                    return ["INVALID","",""]
            return [base,rest[0],""]
    return ["INVALID","",""]

def unescape(s):
    return s.replace("&amp;","&").replace("&nbsp;"," ").replace("&#160;"," ").replace("&#39;","'").replace("&apos;","'").replace("&quot;","\"").strip()

def fld(body,marker):
    parts=body.split(marker,1)
    if len(parts)!=2:
        return ""
    tag=parts[1].split(">",1)
    if len(tag)!=2:
        return ""
    return unescape(tag[1].split("<",1)[0])

def canonical_team(s):
    # Preserve colour/number distinctions. Do not fuzzy match ambiguous teams.
    s=s.upper().replace("U11LL"," ").replace("U11 LL"," ").replace(" U11 "," ").replace(" TOWNSHIP "," ").replace(" LL "," ")
    return " ".join(s.split())

def tournament_team_id(listing, event_id, name):
    wanted=canonical_team(name)
    matches=[]
    prefix='/Tournaments/'+event_id+'/Teams/'
    # Separate U11 from U13, even if a team shares a name in both groups.
    for section in listing.split('class="card themed level-0"')[1:60]:
        division=fld(section,'class="flex-child-grow h4"').upper()
        if not division.startswith("U11"):
            continue
        for anchor in section.split('class="cell callout team text-center"')[1:90]:
            link=anchor.split('href="'+prefix,1)
            title=anchor.split('title="View team details for ',1)
            if len(link)!=2 or len(title)!=2:
                continue
            ident=link[1].split("/",1)[0]
            label=unescape(title[1].split('"',1)[0])
            if digits(ident) and len(ident)<=8 and canonical_team(label)==wanted and ident not in matches:
                matches.append(ident)
    return matches[0] if len(matches)==1 else ""

def cup_team_title(body):
    title=fld(body,'<h1 class="hidden"')
    parts=title.split(", Teams, ",1)
    return [parts[0],parts[1].split(" (",1)[0]] if len(parts)==2 else ["",""]

def cup_games(body, team):
    out=[]
    for day in body.split('id="day-')[1:90]:
        date=day.split('"',1)[0].split("-")
        if len(date)!=3 or date[0].upper() not in MONTHS or not digits(date[1]+date[2]) or len(date[2])!=4:
            continue
        if int(date[1])<1 or int(date[1])>31:
            continue
        month=MONTHS.index(date[0].upper())+1
        daykey=date[2]+two(month)+two(int(date[1]))
        for row in day.split('class="content hover-function-links"')[1:100]:
            away=fld(row,'class="subject-owner ')
            home=fld(row,'class="subject-text ')
            if not away or not home.startswith("@ "):
                continue
            home=home[2:].strip()
            if away==home or (away!=team and home!=team):
                continue
            # The score is always away-home. An explicit W marker on the
            # correct side confirms a non-tied result is actually posted.
            nums=fld(row,'class="game_score"').split("-")
            if len(nums)!=2 or not digits(nums[0]) or not digits(nums[1]) or len(nums[0])>2 or len(nums[1])>2:
                continue
            av=int(nums[0])
            hv=int(nums[1])
            left=row.split('class="subject-owner ',1)[1].split('class="subject-text ',1)[0]
            right=row.split('class="subject-text ',1)[1].split('class="location ',1)[0]
            aw='class="game_result win"' in left
            hw='class="game_result win"' in right
            if (av>hv and (not aw or hw)) or (hv>av and (not hw or aw)) or (av==hv and (aw or hw)):
                continue
            clock=fld(row,'class="time-primary"').split()
            if len(clock)!=2 or clock[1] not in ["AM","PM"]:
                continue
            hm=clock[0].split(":")
            if len(hm)!=2 or not digits(hm[0]+hm[1]) or int(hm[0])<1 or int(hm[0])>12 or int(hm[1])>59:
                continue
            hour=int(hm[0])%12+(12 if clock[1]=="PM" else 0)
            us=av if away==team else hv
            them=hv if away==team else av
            result="W" if us>them else ("L" if us<them else "T")
            stage=fld(row,'class="tag division_').upper()
            out.append([daykey+two(hour)+two(int(hm[1])),result,str(us)+"-"+str(them),home if away==team else away,"%s %s" % (date[0].upper(),int(date[1])),stage])
    return out

def cup_short(s):
    s=s.replace("U11LL ","").replace("U13LL ","").replace("U11 LL ","").replace("U13 LL ","").replace("U11 ","").replace("U13 ","").replace("Lightning ","").replace("Wild ","")
    return short(s)

def cup_event(s):
    s=s.replace("U11/U13 LL ","").replace("The ","",1) if s.startswith("The ") or s.startswith("U11/U13 LL ") else s
    return s.split(":",1)[0].strip()

def cup_header(c,team,record=None):
    c.clear()
    if team.upper().startswith("ENNISMORE "):
        c.image("eagle-head.png",8,4,w=24,h=24)
    else:
        c.text("HCK",9,12,font="5x7",color="#A4C8D9")
    title=cup_short(team)
    if record:
        counts=str(record["W"])+"-"+str(record["L"])+"-"+str(record["T"])
        title=title[:max(1,24-len(counts)-1)]+" "+counts
    else:
        title=title[:17]+" / CUP"
    c.text(clip(title,24),39,2,font="6x8",color="#E7D783")

def tournament_calendar(c,ctx):
    base,ident=selected(ctx)
    if base=="INVALID":
        line(c,"CHECK TEAM PAGE LINK","")
        return
    r=http.get(base+"/Teams/"+ident+"/Schedule/",ttl_seconds=900)
    if r["status_code"]!=200:
        line(c,"EVENT FEED UNAVAILABLE","ADD TOURNAMENT LINK")
        return
    events=[]
    for row in r["body"].split('class="content hover-function-links"')[1:100]:
        if 'class="tag tournament"' not in row:
            continue
        name=fld(row,'class="subject-text larger"')
        date=fld(row,'class="time-primary"')
        if name and date:
            events.append([name,date])
    if events:
        event=events[-1]
        line(c,cup_event(event[0]),event[1]+" / ADD CUP LINK")
    else:
        line(c,"NO TOURNAMENT LISTED","ADD LINK FOR CUP SCORES")

def tournaments(c,ctx):
    name=name_now(ctx)
    tag(c,name,("TEAM LINK" if override(ctx)[0] else TEAMS[name][2])+" / CUP",ctx)
    base,event_id,team_id=tournament_source(ctx)
    if not base:
        tournament_calendar(c,ctx)
        return
    if base=="INVALID":
        line(c,"CHECK TOURNAMENT LINK","SUPPORTED CLUB HTTPS URL")
        return
    root=base+"/Tournaments/"+event_id
    if not team_id:
        if override(ctx)[0]:
            line(c,"USE CUP TEAM PAGE LINK","FOR CUSTOM TEAM OVERRIDE")
            return
        roster=http.get(root+"/Teams/",ttl_seconds=900)
        if roster["status_code"]!=200:
            line(c,"CUP TEAMS UNAVAILABLE","CHECK ORGANIZER LINK")
            return
        team_id=tournament_team_id(roster["body"],event_id,name)
        if not team_id:
            line(c,"TEAM NOT MATCHED","PASTE CUP TEAM PAGE LINK")
            return
    response=http.get(root+"/Teams/"+team_id+"/",ttl_seconds=900)
    if response["status_code"]!=200:
        line(c,"CUP SCORES UNAVAILABLE","CHECK ORGANIZER LINK")
        return
    team,event=cup_team_title(response["body"])
    if not team:
        line(c,"CUP PAGE NOT RECOGNIZED","PASTE CUP TEAM PAGE LINK")
        return
    # Always display the actual team on the organizer's page, not the selected
    # league team: an explicitly linked tournament may use a different name.
    cup_header(c,team)
    games=cup_games(response["body"],team)
    if not games:
        line(c,"NO POSTED CUP SCORE",event)
        return
    latest=games[0]
    record={"W":0,"L":0,"T":0}
    for game in games:
        record[game[1]]+=1
        if game[0]>latest[0]:
            latest=game
    suffix=" FINAL" if latest[5]=="CHAMPIONSHIP" else (" SEMI" if "SEMI" in latest[5] else "")
    cup_header(c,team,record)
    date_stage=latest[4]+suffix
    label=cup_event(event)
    footer=label[:max(1,28-len(date_stage)-1)]+" "+date_stage
    line(c,latest[1]+" "+latest[2]+" "+cup_short(latest[3]),footer,"#63EE9D" if latest[1]=="W" else "white")

def short(name):
    normalized = name.replace("Township Wild ","").replace("Thunder ","").replace("Mustangs ","").replace("Crusaders ","").replace("Muskies ","").replace("Stars ","").replace("Leafs ","").replace("Eagles ","").replace("U11 LL ","")
    return normalized.strip()


