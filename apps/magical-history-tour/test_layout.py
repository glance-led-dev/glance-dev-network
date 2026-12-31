"""Offline layout and content checks using the official GDN host."""
import datetime as dt
import json
from pathlib import Path
from gdn.starhost import run_star_app
from gdn.fonts import get_glyphs,text_width,font_height

p=Path(__file__).resolve().parent
data=json.loads((p/"content.json").read_text())
modes=["All","History","Hits","Albums","Facts","Members","Discover","Trivia"]
all_kinds=["History","Hits","Albums","Facts","Members","Discover","Trivia","Trivia"]
base=dt.datetime(2027,1,1,12,tzinfo=dt.timezone.utc)
dates=[base+dt.timedelta(days=i) for i in range(40)]+[dt.datetime.fromisoformat(e["date"]+"T12:00:00+00:00").replace(year=2027) for e in data["History"]]
count=0
issues=set()
for now in dates:
 day=int(now.timestamp())//86400
 for mode in modes:
  scene=run_star_app(p,{"mode":mode},now=now)
  for i,page in enumerate(scene["pages"]):
   count+=1
   texts=[op for op in page["ops"] if op["op"]=="text"]
   boxes=[]
   for op in texts:
    t,f,x,y=op["text"],op["font"],op["x"],op["y"]
    w,h=text_width(f,t),font_height(f)
    if any(ch not in get_glyphs(f) for ch in t):issues.add(("unsupported glyph",t,f))
    if not (10<=x and x+w<=181 and 0<=y and y+h<=32):issues.add(("outside",t,f,x,y))
    boxes.append((x,y,x+w,y+h,t))
   for a in boxes:
    for b in boxes:
     if a!=b and a[0]<b[2] and b[0]<a[2] and a[1]<b[3] and b[1]<a[3]:issues.add(("overlap",a,b))
   kind=all_kinds[i] if mode=="All" else mode
   off=0 if mode=="All" else i
   if kind=="Trivia":
    q=data[kind][(day+(0 if mode=="All" else i//2))%len(data[kind])]
    expected=q["a" if i%2 else "q"]
   else:
    row=data[kind][(day+off)%len(data[kind])]
    if kind=="History" and off==0:
     matches=[e for e in data[kind] if e["date"][5:]==now.strftime("%m-%d")]
     if matches:row=matches[day%len(matches)]
    expected=row["title"]
   title=" ".join(op["text"] for op in texts if 9<=op["y"]<25)
   if title != expected.replace("|","/"):issues.add(("truncated title",title,expected))
print(f"{count} pages; {len(issues)} layout / content issues")
for v in sorted(issues,key=str):print(v)
assert not issues
