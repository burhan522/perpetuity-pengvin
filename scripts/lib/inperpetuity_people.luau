local cliModule=require
local Figure=(if type(vise)=="table" then require("inperpetuity_crew")else cliModule("./inperpetuity_crew")).figure

local Features=(function()
local F={}
local rows={
{"only","Contracts only","Keep John Dog's jobs, guards, search tools and payments. Pause other activity, cancel scheduled raids and hide unrelated names and site markers. Turn this off to restore your settings."},
{"contracts","Hitman contracts","Receive jobs from John Dog. Turning this off holds an unanswered letter and stops new offers. You can finish an accepted job and collect your money."},
{"sites","Operations","Master switch for gang sites. Off lets GTA run them and pauses crew spawns, takeovers, handoffs, gang wars, leadership changes and income. It cancels planned raids and hides site markers. You keep your territory and assignments."},
{"claims","Site takeovers","Taking out a leader can win their site when you leave. Off lets the family appoint a successor. Existing claims and handoffs still finish. Wars can still change ownership.","sites"},
{"wars","Gang wars","Allow turf wars, raid tips and crew raid orders. Off cancels scheduled attacks. A battle already underway plays out.","sites"},
{"raids","Raids on your crew","Let rival gangs target your operations. Home stays protected. Off cancels planned attacks on your crew. Active fights still finish.","wars"},
{"income","Operation income","Turning this off pauses site income and Trust gains. You get no back pay for missed cycles. Pending BuckMe payments and contract rewards still arrive.","sites"},
{"intrigue","Leadership challenges","Allow veterans to replace a living leader. Vacant posts still get filled when a family loses a leader.","sites"},
{"street","Street encounters","Allow random meetings, patrols, deals and other street scenes. Turning this off ends the current encounter. Contract parties are separate."},
{"revenge","Reprisals","Let old enemies stage ambushes and revenge attacks. They keep their histories and can still appear in peaceful reunions.","street"},
{"drive","Drive-bys","Allow drive-bys during street encounters. Off keeps new encounters on foot.","street"},
{"funerals","Funerals","Let families gather after a death. Off also removes funeral tips and markers.","street"},
{"questions","Questioning","Show the prompt and allow questioning with U or L2 / LT + D-pad Right. Other interactions still work."},
{"ambient","Bystander records","Record people and wildlife you meet in free roam. Off skips new bystanders and hides their labels. Your crew, contracts and encounters still keep their records."},
{"news","News feed","Collect new stories about gang activity and events in Leonida. Your archive and personal history stay saved."},
}
local index={}
for _,r in ipairs(rows)do index[r[1]]=r end
function F.on(w,key)
local f=w.features
if key=="only" then return f~=nil and f.only==true end
if not f then return true end
if f.only==true then return key=="contracts" end
local parent=index[key][4]
return f[key]~=false and(not parent or F.on(w,parent))
end
local function locked(w,row)
if row[1]~="only" and F.on(w,"only")then return "Turn off Contracts only to edit individual settings." end
if row[4]and not F.on(w,row[4])then return "Turn on "..index[row[4]][2].." first." end
end
local function busy(w,key)
if(key=="sites" and F.on(w,key))or(key=="only" and not F.on(w,key))then
if w.war then return "Wait for the current battle to finish." end
if w.claim then return "Leave the site to resolve your takeover first." end
end
end
function F.change(w,i,cfg,save,crew)
local row=rows[i]
local key=row[1]
local reason=locked(w,row)or busy(w,key)
if reason then return false,reason end
local prev,plan,clock=w.features,w.plan,w.warAt
local hadWars=F.on(w,"wars")
local f=table.clone(prev or{})
w.features=f
if key=="only" then f.only=not f.only else f[key]=f[key]==false end
if(hadWars and not F.on(w,"wars"))or(plan and w.bases[plan.site].owner==crew and not F.on(w,"raids"))then
w.plan=nil
w.warAt=w.t+cfg.warGap
end
if not save()then
w.features,w.plan,w.warAt=prev,plan,clock
return false,"Could not save. Your previous settings are still in effect."
end
return true
end
function F.view(v,ui,w)
v.settings={}
v.featureGroups={[1]="Play style",[3]="Territory",[9]="Encounters",[13]="Interaction and news"}
v.selected=ui.features
v.tabs=false v.nav="Feature" v.back="Options"
for i,row in ipairs(rows)do
local reason=locked(w,row)or busy(w,row[1])
v.settings[i]={row[2],if F.on(w,row[1])then "On" else "Off",row[3],reason}
if i==ui.features then
v.featureNote=ui.featureError or reason
if not reason then v.primary="Toggle" end
end
end
end
function F.move(i,dy)
return math.clamp(i+dy,1,#rows)
end
return F
end)()

local Options=(function()
local M={}
local installed="0.5.16"
local checkRow=17

local function version(s)
local a,b,c=s:match("^(%d+)%.(%d+)%.(%d+)$")
if a and#a<=5 and#b<=5 and#c<=5 then return(tonumber(a)*100000+tonumber(b))*100000+tonumber(c)end
end
local function excerpt(notes)
if type(notes)~="string" or#notes>4096 then return nil end
local plain=notes:gsub("%[([^%]]+)%]%([^%)]*%)","%1"):gsub("[*#\096]","")
plain=plain:match("^Already have Setup .-\r?\n\r?\n(.+)")or plain
plain=plain:gsub("[%c%s]+"," "):match("^%s*(.-)%s*$")
return if plain~="" then plain else nil
end
function M.updates(vise)
local events=vise.events
local seq=0
local u={state="In PengVIn",latest="See mod list",hint="Updates for this version come through the mod list of PengVIn. Nothing is checked from here."}
local function fail(message)
u.waiting=nil
u.changed=true
u.state="Unavailable"
u.hint=message
end
local function response(r)
if not u.waiting or type(r)~="table" or r.id~=seq then return end
u.waiting=nil
u.changed=true
local tag=if type(r.tag)=="string" and#r.tag<=24 then r.tag else ""
local number=tag:match("^v([%d.]+)%-alpha$")or tag:match("^v([%d.]+)$")
local latest=number and version(number)
if not latest then
fail(if r.error=="package" then "The latest Windows release isn't ready. Try again later."
else "Couldn't check GitHub. You can keep playing offline and try again later.")
return
end
u.latest=number..(if tag:find("-alpha",1,true)then " Alpha" else "")
u.notes=excerpt(r.notes)
if latest>version(installed)then
u.state="Update available"
u.hint="Close GTA and your runner, then run the Perpetuity installer again to update."
elseif latest==version(installed)then
u.state="Up to date"
u.hint="You're running the latest release of Perpetuity."
else
u.state="Newer build"
u.hint="Your installed build is newer than the latest public release."
end
end
local ready,listener=false,nil
if events and events.on and events.emit then
ready,listener=pcall(events.on,"inperpetuity.update.result",response)
end
function u.check()
if true then return end
if u.waiting then return end
u.latest=nil u.notes=nil
seq+=1
u.state="Checking..."
u.hint="Checking GitHub. You can leave this menu and come back."
u.waiting=vise.perf.now_ms()+18000
if ready and listener~=false then
local ok,result=pcall(events.emit,"inperpetuity.update.check",{id=seq})
if ok and result~=false then return end
end
fail("Update check unavailable. You can still check from Install Perpetuity.exe.")
end
function u.refresh()
if u.waiting and vise.perf.now_ms()>=u.waiting then
fail("No response. Try again later or check from Install Perpetuity.exe.")
end
local changed=u.changed
u.changed=nil
return changed
end
return u
end
function M.load(w,padInput,C)
local o=if type(w.options)=="table" then w.options else{}
local prev=tonumber(o.names)or 2
local names=if o.labelVersion==3 then prev elseif prev==1 then 1 elseif o.labelVersion==2 and prev>2 then 3 else 2
local who=if o.labelVersion==3 then tonumber(o.who)or 1 elseif o.labelVersion~=2 then 1 elseif prev==3 then 4 elseif prev==4 then 3 else 1
w.options={sites=o.sites~=false,names=math.clamp(math.floor(names),1,3),who=math.clamp(math.floor(who),1,4),labelVersion=3,alerts=o.alerts~=false,receipts=o.receipts~=false}
w.options.opacity=math.clamp(math.floor((tonumber(o.opacity)or 100)/10+.5)*10,20,100)
w.options.nameRange=C.nameRanges[table.find(C.nameRanges,o.nameRange)or 1]
w.options.nameSize=C.nameSizes[table.find(C.nameSizes,o.nameSize)or 3]
w.options.nameHeight=C.nameHeights[table.find(C.nameHeights,o.nameHeight)or 3]
w.options.discovered=o.discovered==true
w.options.searchTips=o.searchTips~=false
w.options.easy=o.easy==true
w.options.near=o.near==true
w.options.diagnostics=o.diagnostics==true
w.options.sounds=o.sounds~=false
w.options.menuKey=padInput.bind(o.menuKey)
end
function M.view(v,w,S,cfg,ui,slot,operations,padInput)
if ui.features then Features.view(v,ui,w)return end
local o=ui.setting or w.options
v.editing=ui.setting~=nil
v.title="Options"
v.slot=slot
v.installed=installed
local u=ui.updates
v.hotkeys,v.activeKey=padInput.hotkeys,padInput.keyName
local seen=0
for _,i in ipairs(operations)do if S.discovered(w,i)then seen+=1 end end
v.settings={
{"Gameplay","Open","Choose Contracts only or switch features on and off individually for this campaign."},
{"Operation icons",if o.near then "Nearby or tracked" elseif o.sites then "All locations" else "Tracked only","Nearby or tracked keeps icons over 150 m away off the minimap, except attacks on your own bases. The pause map keeps them all."},
{"Floating names",({"Off","During Focus","Constant"})[o.names],"Hold binoculars steady to record a person in People. Their name stays visible within your normal range. Off hides labels and stops new sightings."},
{"Show names for",({"Everyone nearby","Gang members","Nearby leaders","Contract targets"})[o.who],"Choose whose names you see. Gang members includes your crew. Everyone nearby also includes civilians and animals you interact with."},
{"Label opacity",o.opacity.."%","Adjust names, roles and disposition together. Lower values make the text more transparent."},
{"Name distance",o.nameRange.." m","Applies after lowering binoculars. Binocular range starts at 150 m and increases with zoom up to 300 m. Both require a clear view."},
{"Label size",o.nameSize.."%","Resize floating names and details, including through binoculars. The default is 90%. Choose 100% for the original size."},
{"Label height",if o.nameHeight==0 then "0" else string.format("%+d",o.nameHeight),"Raise or lower the whole label above each head. Positive values move it up. Zero restores the usual position."},
{"Brief alerts",if o.alerts then "On" else "Off","Show jobs, disputes and takeovers. At hostile sites, see the owner and remaining defenders."},
{"Last credit",if o.receipts then "On" else "Off","Show the latest confirmed BuckMe deposit in the corner of Contracts."},
if cfg.hunts then{"Search reminders",if o.searchTips==false then "Off" else "On","Show a reminder when you enter a contract area."}else{"Contract sites",if o.discovered then "Discovered only" else "All "..#operations,seen.." of "..#operations.." discovered. Visit a site in free roam and let its local gang appear. Existing offers and jobs stay open."},
{"Easy contract mode",if o.easy then "On" else "Off","Show the crosshair as soon as you accept a contract. It points to the search area from a distance and follows the target once they appear."},
{"Site diagnostics",if o.diagnostics then "On" else "Off","Show nearby ownership, GTA objectives, regrouping and guard counts in the lower right."},
{"Menu and event sounds",if o.sounds~=false then "On" else "Off","Play a short sound when you open the menu, receive a contract or hear major news."},
{"Map Key","Open","See which gang owns each crest and how to recognize raids, encounters and contract markers."},
{"Menu hotkey",o.menuKey,"Choose the key that opens and closes Perpetuity in this save slot. The controller shortcut stays the same."},
{"Updates",u.state,u.hint},
{"Restart mod",if ui.restartConfirm then "Confirm restart" else "Perpetuity",
ui.restartError or(if ui.restartConfirm then "Restart now? Your campaign will be saved. Nearby characters may return in new positions. Go back to cancel."
else "Save and restart Perpetuity without leaving GTA. Contracts, territory and earnings carry over. Nearby encounters can restart."),true},
}
if not Features.on(w,"sites")then
v.settings[2][3]="Operations are paused. Your choice takes effect when you turn them back on in Gameplay."
v.settings[13][3]=v.settings[2][3]
end
if Features.on(w,"only")then
v.settings[4][3]="Contracts only limits labels to targets. Turn it off in Gameplay to use this selection."
end
v.selected=ui.option
v.nav="Setting"
v.primary=if ui.option==#v.settings then(if ui.restartConfirm then "Confirm" else "Restart")elseif ui.option==1 or ui.option==15 then "Open" elseif ui.option>=3 and ui.option<=8 or ui.option==16 then "Choose" else "Toggle"
if ui.option==checkRow then
v.update=u
v.primary=nil
end
if ui.setting then v.nav="Value" v.primary="Apply" v.back="Cancel" end
if ui.restartConfirm then v.back="Cancel" end
end
function M.apply(ui,w,S,cfg,map,save,padInput,rt)
local o=w.options
if ui.option==2 then o.near,o.sites=o.sites and not o.near,not o.near map.resetSites(w.job and w.job.active and w.job.site)
elseif ui.option>=3 and ui.option<=8 or ui.option==16 then
if not ui.setting then ui.setting=table.clone(o)return end
w.options=ui.setting
if ui.option==16 then
if not save()then w.options=o return end
padInput.bind(w.options.menuKey,rt.notices)
ui.setting=nil
return
end
ui.setting=nil
elseif ui.option==9 then o.alerts=not o.alerts rt.notices=nil
elseif ui.option==10 then o.receipts=not o.receipts
elseif ui.option==11 then
if cfg.hunts then o.searchTips=o.searchTips==false else S.filterOffers(w,not o.discovered)end
elseif ui.option==12 then o.easy=not o.easy
elseif ui.option==13 then o.diagnostics=not o.diagnostics
elseif ui.option==14 then o.sounds=not o.sounds
else return end
save()
end
function M.input(ui,dy,dx,enter,padInput,C,action)
if dy~=0 then ui.restartConfirm=nil ui.restartError=nil end
if ui.setting then
local temp=ui.setting
if enter then action(true)
elseif dx~=0 then
if ui.option==3 then temp.names=(temp.names-1+dx)%3+1
elseif ui.option==4 then temp.who=(temp.who-1+dx)%4+1
elseif ui.option==5 then temp.opacity=20+(temp.opacity-20+dx*10)%90
elseif ui.option==16 then
local keys=padInput.hotkeys
temp.menuKey=keys[(table.find(keys,temp.menuKey)-1+dx)%#keys+1]
else
local field=({"nameRange","nameSize","nameHeight"})[ui.option-5]
local values=C[field.."s"]
temp[field]=values[(table.find(values,temp[field])-1+dx)%#values+1]
end
end
elseif dy<0 and ui.option==1 then ui.tabs=true
elseif dy~=0 then ui.option=math.clamp(ui.option+dy,1,checkRow+1)
elseif ui.option==1 then
if enter then ui.features=1 padInput.gate()end
elseif ui.option==15 then
if enter then ui.legend=true padInput.gate()end
elseif ui.option==checkRow then
if enter then ui.updates.check()end
elseif ui.option==checkRow+1 then
if enter then
ui.restartError=nil
if ui.restartConfirm then ui.restartConfirm=nil ui.restart=true
else ui.restartConfirm=true end
end
elseif enter then action(true)end
end
return M
end)()

local SiteView=(function()
local M={}
local shore,landColor={.52,.64,.61},{.19,.27,.255}
local coastline={
{145,9,154,10,162,18,176,21,191,20,202,27,217,48,222,60,221,73,228,81,239,86,
245,96,249,115,259,131,253,140,243,139,240,153,233,166,237,174,247,177,241,184,
244,199,237,211,240,221,235,228,219,234,216,248,206,256,197,258,192,266,197,282,
190,288,178,289,174,301,164,310,151,311,144,305,131,307,126,301,129,289,115,282,
106,275,105,267,113,259,102,245,107,226,98,217,85,216,64,206,65,196,78,182,67,172,
48,169,41,157,49,147,68,139,76,132,74,117,63,106,62,96,78,85,95,81,99,65,108,49,
128,41,136,30,137,16,145,9},
{261,145,270,146,279,161,283,186,280,207,272,219,263,207,253,194,252,170,261,145},
{185,313,193,322,188,334,168,350,154,359,138,362,130,356,151,351,166,341,172,325,185,313},
{97,336,97,348,79,366,66,361,80,349,87,336,97,336},
{159,54,170,44,187,46,190,52,181,61,164,60,159,54}
}
local landBands={}
do
local cuts={}
for y=1.5,369,3 do
table.clear(cuts)
for _,p in ipairs(coastline)do
for k=3,#p,2 do
local lo,hi=p[k-1],p[k+1]
if(lo<=y)~=(hi<=y)then
table.insert(cuts,p[k-2]+(p[k]-p[k-2])*(y-lo)/(hi-lo))
end
end
end
table.sort(cuts)
for j=2,#cuts,2 do
table.insert(landBands,{cuts[j-1],y-1.5,cuts[j]-cuts[j-1]})
end
end
end
M.coastline,M.bands,M.shore,M.land=coastline,landBands,shore,landColor

function M.locator(rect,line,label,face,muted,x,y,w,h,z)
local ox,oy=x+w*.5-152*z,y+h*.5-190*z
rect(x,y,w,h,{.078,.12,.134},15)
for _,b in ipairs(landBands)do rect(ox+z*b[1],oy+z*b[2],z*b[3],3*z+.46,landColor)end
for u=x+20,x+w-10,44 do rect(u,y+12,1,h-24,shore,0,.09)end
for t=y+24,y+h-10,44 do rect(x+12,t,w-24,1,shore,0,.09)end
for _,p in ipairs(coastline)do
for j=3,#p,2 do line(ox+z*p[j-2],oy+z*p[j-1],ox+z*p[j],oy+z*p[j+1],shore,1.5*z)end
end
local u,t=x+w-32,y+46
label("N",u-21,t-26,42,muted,face(18,true),.5)
line(u,t,u,t+20,muted,2)
line(u-6,t+9,u,t,muted,2)
line(u+6,t+9,u,t,muted,2)
u,t=x+w-22,y+h-25
label("2 km",u-22*z-31,t-27,62,muted,face(18),.5)
line(u-44*z,t,u,t,muted,2)
line(u-44*z,t-5,u-44*z,t+1,muted,2)
line(u,t-5,u,t+1,muted,2)
return function(s)return ox+z*(231+s.x*.022),oy+z*(204-s.y*.022)end
end

function M.operation(w,C,S,map,rt,i,dist,timeLeft)
local p,b=C.sites[i],w.bases[i]
local kind=map.kind(w,i,rt.pin)
local status=if kind=="War" then "Turf war" elseif kind=="Planned" then "Raid tip" elseif kind=="Intel" then "Officer located" elseif kind=="Operation" then "" else kind
return{id=i,owned=b.owner==C.player,site=p.label,store=p.storefront,owner=b.owner,
label=if b.vacantUntil then "Secured" else C.groups[b.owner].label,kind=kind,timing=map.timing(w,i,kind),
leader=if kind=="Objectives" then "Finish GTA objectives ("..(b.tasks or w.claim.tasks)..") before the 24h handoff."
elseif b.vacantUntil then timeLeft(b.vacantUntil)elseif b.head.due then "Vacant   /   "..timeLeft(b.head.due)
elseif S.located(w,i)then S.rank(w,i).."   /   "..S.displayName(b.head)else "Officer unidentified",
rate=S.crew.rate(w,i),distance=dist(i),status=if w.hq==i and status=="" then "Home" else status}
end

local cached
function M.pins(C,land)
if cached and cached.world==C and#land==#cached.land then
local same=true
for k,i in ipairs(land)do
if i~=cached.land[k]then same=false break end
end
if same then return cached.pins end
end
local pins={}
for _,i in ipairs(land)do
local site=C.sites[i]
table.insert(pins,{id=i,x=site.x,y=site.y,dx=0,dy=0})
end
local spacing=if#pins>8 then 14 else 21
for pass=1,16 do
local moved=false
for k,p in ipairs(pins)do
for j=1,k-1 do
local q=pins[j]
local x=(p.x-q.x)*.022+p.dx-q.dx
local y=(q.y-p.y)*.022+p.dy-q.dy
local d=x*x+y*y
if d>=spacing*spacing then continue end
if d==0 then x=1 d=1 end
d=math.sqrt(d)
local push=(spacing+.1-d)*.5/d
p.dx+=x*push p.dy+=y*push
q.dx-=x*push q.dy-=y*push
moved=true
end
end
if not moved then break end
end
table.sort(pins,function(p,q)
local a,b=p.y*.022-p.dy,q.y*.022-q.dy
return if a==b then p.x<q.x else a>b
end)
cached={world=C,land=land,pins=pins}
return pins
end
local function findPin(pins,id)
for k,p in ipairs(pins)do if p.id==id then return k end end
end
function M.familyInput(ui,w,S,C,rt,dx,dy,enter,action,leave)
if dx==0 and dy==0 and not enter then return end
ui.routeWarning=nil
if dx<0 then
if ui.treeFocus then ui.treeFocus=false else leave()end
return
end
local id=S.teams[ui.fam]
local land=S.command(w,id)
if#land==0 then return end
if dx>0 then
ui.treeFocus=true
elseif ui.treeFocus then
if enter then action(true)
else ui.branch=land[math.clamp((table.find(land,ui.branch)or 1)+dy,1,#land)]end
else
local pins=M.pins(C,land)
local k=findPin(pins,ui.familySite)
if not k then return end -- never route a confirmation to a different site
if enter then rt.gpsSite={id=ui.familySite,owner=id}
else ui.familySite=pins[(k-1+dy)%#pins+1].id end
end
end
function M.familySites(v,ui,w,S,C,rt,map,land,dist,timeLeft)
local pins=M.pins(C,land)
local k=findPin(pins,ui.familySite)
if not k then
ui.routeWarning=nil
ui.familySite=pins[1]and pins[1].id
k=1
end
v.tree.pins=pins
if not ui.familySite then return end
local info=M.operation(w,C,S,map,rt,ui.familySite,dist,timeLeft)
v.tree.operation=info
if not ui.treeFocus and ui.lastFamilySite~=info.id and S.located(w,info.id)then
ui.branch=info.id
v.tree.selected=table.find(land,ui.branch)
v.tree.pinned=rt.pin==ui.branch
end
ui.lastFamilySite=info.id
info.index=k
local original=C.sites[info.id].owner
if original~=info.owner then info.origin="Originally held by "..C.groups[original].label end
info.warning=ui.routeWarning
if not ui.treeFocus then
v.nav="Site "..k.." / "..#pins
v.primary="Set GPS"
end
end
function M.requestedSite(request,ui,w,S,operations)
if not request or not ui.open or ui.tab~=4 or ui.tabs then return end
if type(request)=="number" then
if not ui.fam and operations[ui.ops]==request then return request end
elseif ui.fam and not ui.treeFocus and S.teams[ui.fam]==request.owner and ui.familySite==request.id then
if w.bases[request.id].owner==request.owner then return request.id end
end
end

function M.raidCounts(war,s,actors)
local attackers,defenders=0,0
for _,p in ipairs(actors)do
if p.down or p.prone or p.killed then continue end
if p.role=="raider" then
if p.owner==war.attacker then attackers+=1 end
elseif p.owner==s.owner then defenders+=1 end
end
local due=math.max(0,war.wave-(s.priorLosses or war.defeated or 0)-(s.raiders or 0))
return attackers,defenders,due
end

local fullCard
function M.card(w,rt,C,S,cfg,d)
local info=fullCard(w,rt,C,S,cfg,d)
local s=rt.scene
if not info or not cfg.fade or info.attackers then return info end
local key=tostring(info.action)..tostring(info.status)..tostring(info.remaining)
if s.cardKey~=key then s.cardKey=key s.cardTill=w.t+8 end
return if w.t<s.cardTill then info else nil
end
function fullCard(w,rt,C,S,cfg,d)
local s=rt.scene
local i=s.i
local b=w.bases[i]
local claim=w.claim and w.claim.site==i and w.claim
local war=w.war and w.war.site==i and w.war
if b.owner~=s.owner or b.vacantUntil or b.owner=="Vacant" or s.handoff then return end
if s.owner==C.player and not war then return end
local range=if claim then cfg.exitRange elseif war then cfg.spawnRange else cfg.radius
if d>range+(if s.hudInside and not claim then 18 else 0)then s.hudInside=nil return end
s.hudInside=true
local info={title=s.center.label,id=s.owner,owner=C.groups[s.owner].label}
if claim then
local odds,n,total=S.odds(claim)
s.closed=true
info.remaining=total-n+(if s.others then s.others()else 0)
info.action=if claim.tasks then "Objectives "..claim.tasks else "Takeover "..odds.."%"
info.status=if claim.tasks then "Finish the objectives" else "Leave to claim"
return info
elseif b.tasks then
info.action="Objectives "..b.tasks
info.status="Claim pending"
info.pending=true
return info
end

local standing,guards,leader=0,{},nil
for _,p in ipairs(rt.actors)do
if p.owner~=s.owner or p.role=="raider" then continue end
local uid=if p.role=="head" then s.uid elseif p.identity then p.identity.uid else nil
if not uid or guards[uid]then continue end
if p.role=="head" then leader=if p.killed then "down" elseif p.down then nil elseif war and p.prone then "wounded" else "active" end
if p.down or p.killed or(p.prone and p.role~="head" and cfg.countIncapacitated)then continue end
guards[uid]=true
standing+=1
end
standing+=if s.others then s.others()else 0
if war and war.leaderDown then leader="down" end
if leader or standing>0 or b.head.due then info.remaining=standing end
info.status=if leader=="down" then "Leader down" elseif b.head.due then "Leader post vacant"
elseif leader=="wounded" then "Leader wounded" elseif leader then "Leader active" else "Leader unconfirmed"
if war then
info.action="Turf war"
if war.wave and s.battle==war.attacker then
info.attackers,info.remaining,info.incoming=M.raidCounts(war,s,rt.actors)
end
elseif s.alert then info.action="Alerted" end
return info
end

function M.draw(info,face,width,rect,dot,line,label,emblems,colors,night,white,body,mint,red,gold)
local tone=colors[info.id]or body
local small=face(18)
rect(0,0,378,if info.attackers then 145 else 119,night,16,.91)
emblems.draw(info.id,28,24,11,tone,rect,dot,line)
label(info.owner,47,12,175,tone,face(20,true))
label(info.action,223,13,139,if info.action=="Alerted" then red else gold,face(18,true),1)
label(info.title,17,41,344,white,if width(info.title,face(24,true))>344 then face(20,true)else face(24,true))
line(17,76,361,76,{.25,.27,.32})
if info.attackers then
local left=info.attackers..(if info.attackers==1 then " raider standing" else " raiders standing")
local right=info.remaining..(if info.remaining==1 then " defender standing" else " defenders standing")
label(left,17,86,160,white,if width(left,small)>160 then face(16)else small)
label(right,180,86,181,white,if width(right,small)>181 then face(16)else small,1)
label(info.status,17,114,181,body,small)
if info.incoming>0 then label(info.incoming.." incoming",201,114,160,gold,small,1)end
return
end
label(info.status,17,88,184,body,small)
local n=info.remaining
local count=if n then n..(if n==1 then " defender left" else " defenders left")elseif info.pending then "Handoff on hold" else "Assessing"
label(count,199,87,162,if n==0 then mint else white,face(18,true),1)
end
return M
end)()

local Funds=(function()
local M={}
local presets={25,50,100,250,500,1000,2500,5000,10000,15000,20000}
local function money(n)
local digits=tostring(math.abs(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
return(if n<0 then "-$" else "$")..digits
end
local function limits(w,S,C,rt)
local f=w.families[C.player]
if rt.noSave then return 0,0,"Transfers paused until the campaign can save." end
if w.transfer or rt.awaiting then return 0,0,"Wait for the current BuckMe payment to clear." end
local available=w.pending
for _,c in ipairs(w.johnCredits or{})do available-=c.amount end
return math.max(0,math.floor(math.min(available,S.bank.cap-f.funds))),math.floor(f.funds)
end
local function quote(w,S,C,rt,add)
local incoming,outgoing,why=limits(w,S,C,rt)
if why then return 0,why end
if add then
if outgoing>=S.bank.cap then return 0,"Crew reserves are full." end
if incoming<1 then return 0,"Earn money from a contract or operation before adding funds." end
return incoming
end
if outgoing<1 then return 0,"There is no money in crew reserves." end
return outgoing
end
function M.back(t)
local q=t.funds
if not q then return false end
if q.confirm then q.confirm=nil else t.funds=nil end
return true
end
local function receipt(t,w,msg,ok)
t.funds=nil
t.cashReceipt={text=msg,ok=ok,untilTime=w.t+7}
end
function M.input(t,w,S,C,rt,dy,enter,save)
if not enter and dy==0 then return end
t.cashReceipt=nil
local q=t.funds
if not q then
if dy<0 and t.at==1 then t.cursor=5 return end
t.at=math.clamp(t.at+dy,1,2)
if not enter then return end
local add=t.at==1
local limit,why=quote(w,S,C,rt,add)
if why then return end
local amounts={}
for _,n in ipairs(presets)do
if n>=limit then break end
table.insert(amounts,n)
end
table.insert(amounts,limit)
t.funds={add=add,amounts=amounts,index=math.min(3,#amounts)}
return
end
if dy~=0 then
q.confirm=nil
q.index=math.clamp(q.index+dy,1,#q.amounts)
return
end
local amount=q.amounts[q.index]
local limit,why=quote(w,S,C,rt,q.add)
if why or not amount or amount<=0 or amount>limit or amount%1~=0 or(t.at==1)~=q.add then
receipt(t,w,why or "The balance changed. Choose a new amount.",false)
return
end
local f=w.families[C.player]
if not q.confirm then
q.confirm={amount=amount,balance=f.funds,pending=w.pending}
return
end
local approved=q.confirm
if approved.amount~=amount or approved.balance~=f.funds or approved.pending~=w.pending then
receipt(t,w,"The balance changed. Review the new totals.",false)
return
end
local delta=if q.add then amount else -amount
local change,reason=f.change,f.reason
S.bank.post(f,delta,if q.add then "Added from BuckMe" else "Moved to BuckMe")
w.pending-=delta
if not save(true)then
w.pending=approved.pending
f.funds,f.change,f.reason=approved.balance,change,reason
receipt(t,w,"Could not save. No money moved.",false)
return
end
receipt(t,w,money(amount)..(if q.add then " added to crew reserves." else " added to your next BuckMe payout."),true)
end

function M.view(v,t,w,S,C,rt)
local a=v.team
local pick=t.preview or t
local q=pick.funds
local f=w.families[C.player]
local incoming,outgoing=limits(w,S,C,rt)
local add=pick.at==1
if q then add=q.add end
local limit,why=quote(w,S,C,rt,add)
local amount=q and q.amounts[q.index]
local msg=pick.cashReceipt
if msg and w.t>=msg.untilTime then msg=nil end
if amount and amount>limit and not why then why="The balance changed. Choose a smaller amount." end
local cash={
incoming=incoming,outgoing=outgoing,cap=S.bank.cap,pending=w.pending,reserves=f.funds,
reason=f.reason,change=f.change,pay=if rt.noClock then "Waiting for clock" else S.payTime(w),
add=add,picking=q~=nil,confirm=q and q.confirm~=nil,amounts=q and q.amounts,index=q and q.index,
delta=if amount and not why then(if add then amount else -amount)else 0,
message=if msg then msg.text else why,success=msg and msg.ok,limit=limit
}
a.cash=cash
if t.cursor or v.tabs then return end
if q then v.back=if q.confirm then "Amount" else "Cancel" end
v.primary=if why then nil elseif cash.confirm then "Confirm" elseif q then "Review" else "Choose amount"
end

local blue,fill,amber={.086,.427,.859},{.105,.111,.14},{1,.77,.32}
function M.draw(a,rect,dot,line,label,paragraph,face,heading,colors,night,rule,white,muted,pink,mint,lilac,rail,listRow,width,atTabs)
local c=a.cash
local small,bold=face(20),face(22,true)
local focused=not a.cursor and not atTabs
label("Transfer",60,219,350,muted,small)
label("Available",424,219,202,muted,small,1)
local function action(y,add,title,detail,amount)
local active=c.add==add
local focus=active and focused and not c.picking
local color=if focus then white elseif add then mint else pink
if active then rect(40,y,610,88,if focus then blue else rule,15)end
dot(82,y+44,20,color)
local sign=if focus then blue else night
line(73,y+44,91,y+44,sign,3)
if add then line(82,y+35,82,y+53,sign,3)end
label(title,122,y+13,346,white,face(24,true))
label(detail,122,y+48,350,if focus then white else lilac,small)
label(money(amount),472,y+30,154,color,bold,1)
end
action(259,true,"Add to reserves","From pending BuckMe earnings",c.incoming)
action(357,false,"Withdraw","To your next BuckMe payout",c.outgoing)
if c.picking then
label(if c.confirm then "Selected amount" else "Amount",60,476,362,muted,small)
label(c.index.." / "..#c.amounts,442,476,183,muted,small,1)
local first=math.clamp(c.index-2,1,math.max(1,#c.amounts-4))
for i=first,math.min(first+4,#c.amounts)do
local y=514+(i-first)*49
local selected=i==c.index
if selected then rect(40,y,610,46,if c.confirm then rule else blue,12)end
label(money(c.amounts[i]),64,y+10,352,if selected then white else lilac,bold)
if c.amounts[i]==c.limit then label("Max",464,y+11,160,if selected then white else muted,small,1)end
end
rail(663,514,242,5,first,#c.amounts)
else
line(60,483,626,483,rule)
label("Last reserve transaction",60,510,557,muted,small)
if c.reason and c.change then
label(c.reason,60,548,370,white,bold)
label((if c.change>0 then "+" else "")..money(c.change),438,548,188,if c.change>0 then mint else lilac,bold,1)
else
label("No transactions yet",60,548,551,lilac,small)
end
end

label(a.name,722,132,665,mint,bold)
label(if c.confirm then "Review transfer" else "Crew funds",721,167,662,white,face(37,true))
local projected=c.reserves+c.delta
label("Reserves",723,239,320,muted,small)
label("Limit "..money(c.cap),1043,239,350,muted,small,1)
label(money(c.reserves),722,267,345,white,face(32,true))
if c.delta~=0 then
label((if c.delta>0 then "+" else "")..money(c.delta),1060,272,333,if c.add then mint else amber,face(28,true),1)
end
local filled=670*math.min(projected,c.reserves)/c.cap
local change=670*math.abs(c.delta)/c.cap
rect(723,321,670,11,rule,5)
if filled>0 then rect(723,321,filled,11,mint,5)end
if change>0 then rect(723+filled,321,change,11,if c.add then pink else amber,3)end
rect(720,368,676,184,fill,18)
local function row(y,key,now,after)
label(key,743,y,248,lilac,small)
if c.picking then label(money(now),1000,y,159,muted,small,1)end
local value=money(after)
label(value,1164,y-2,207,if after>now then mint else white,if width(value,bold)>207 then small else bold,1)
end
if c.picking then label("Now",1000,387,159,muted,small,1)end
label(if c.picking then "After transfer" else "Balance",1164,387,207,muted,small,1)
row(439,"Crew reserves",c.reserves,projected)
line(743,481,1370,481,rule)
row(502,"Pending BuckMe",c.pending,c.pending-c.delta)
label("Next payout",723,584,234,muted,small)
label(c.pay,962,582,429,white,bold,1)
if c.message then
paragraph(c.message,723,640,665,if c.success then mint else amber,bold,28,3)
elseif c.confirm then
paragraph((if c.add then "Move " else "Withdraw ")..money(math.abs(c.delta))..
(if c.add then " from pending BuckMe earnings to crew reserves?" else " from crew reserves for your next BuckMe payout?"),
723,640,665,white,bold,28,3)
else
paragraph(if c.add then "Set aside unpaid earnings for raids. Only money still waiting for a BuckMe payout can go into reserves."
else "Withdrawals join your next BuckMe payout. Taking money out leaves less for raids.",
723,640,665,lilac,face(22),29,4)
end
end
return M
end)()

local Orders=(function()
local M={}
local window=360
local function dollars(n)
local m=tostring(math.abs(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
return(if n<0 then "-$" else "$")..m
end
function M.quote(w,S,C,i)
local b=w.bases[i]
if not b or not C.sites[i]or C.sites[i].retired or b.owner==C.player or b.owner=="Vacant" then return end
return{i=i,owner=b.owner,uid=b.head.uid,price=S.bank.raidCost(w.families[C.player])}
end
local function blocked(q,w,S,C,rt)
local site=C.sites[q.i]
local b=w.bases[q.i]
local f=w.families[C.player]
if not site or site.retired or not b or b.owner~=q.owner or b.head.uid~=q.uid or b.owner=="Vacant" or b.owner==C.player then
return "The site changed hands or leadership. Select a site again."
end
if not S.enabled(w,"wars")then return "Enable Gang wars in Options > Gameplay to order a raid." end
if rt.noSave or rt.blocked then return "Crew funds are locked until your campaign can save." end
if w.war or w.plan then return "A turf war is underway or planned. Wait for it to end." end
if w.claim then return "Finish your current takeover first." end
if b.head.due or b.tasks or b.vacantUntil then return "Wait for this operation to reopen." end
if w.job and w.job.site==q.i then return "This operation is tied to a contract. Finish or pass it first." end
if w.event and w.event.site==q.i then return "Finish the encounter at this site first." end
local source=false
for k,own in ipairs(w.bases)do
if own.owner==C.player and not C.sites[k].retired and not own.head.due and not own.tasks and not own.vacantUntil then
source=true break
end
end
if not source then return "Take an operation before sending a raid." end
if f.funds<q.price then return "Short by "..dollars(q.price-f.funds)..". Add money in Crew > Funds." end
if q.price~=S.bank.raidCost(f)then return "The deployment cost changed. Reopen the order to review it." end
end
function M.view(v,q,w,S,C,rt,dist)
local b=blocked(q,w,S,C,rt)
local funds=w.families[C.player].funds
v.order={site=C.sites[q.i],distance=dist(q.i),owner=q.owner,label=C.groups[q.owner].label,
funds=funds,price=q.price,message=b or q.error}
v.back="Cancel"
if not b then v.primary="Send raid" end
end
function M.commit(ui,w,S,C,rt,save)
local q=ui.raidOrder
if not q or blocked(q,w,S,C,rt)then return false end
local f=w.families[C.player]
local funds,change,reason=f.funds,f.change,f.reason
w.war={site=q.i,uid=q.uid,attacker=C.player,ends=w.t+window,defeated=0,lost=0}
S.bank.launch(w)
if funds-f.funds~=q.price or not save()then
w.war=nil
f.funds,f.change,f.reason=funds,change,reason
q.error="Could not save this raid. Your balance is unchanged."
return false
end
ui.raidOrder=nil ui.siteAction=nil ui.routeWarning=nil
S.say(w,"Raid underway",C.groups[C.player].label.." moving on "..C.sites[q.i].label..".",q.i,nil,"War")
return true
end
function M.draw(q,rect,line,dot,label,paragraph,face,fit,colors,locator,ink,white,muted,body,rule,mint,gold,red)
local accent=colors[q.owner]or gold
local project=locator(43,146,593,607,1.46)
local x,y=project(q.site)
dot(x,y,20,ink)dot(x,y,18,white)dot(x,y,14,ink)dot(x,y,10,accent)
local function row(y,title,value,color)
label(title,731,y,307,muted,face(22))
label(value,1040,y-3,346,color,face(26,true),1)
end
label("Order raid",731,150,380,body,face(23,true))
label(q.distance,1170,150,216,muted,face(22),1)
fit(q.site.label,730,193,660,white,39)
dot(740,270,7,accent)
label(q.label,759,255,620,accent,face(24,true))
line(730,316,1386,316,rule)
row(353,"Crew reserves",dollars(q.funds),white)
row(412,"Deployment",dollars(-q.price),gold)
line(730,472,1386,472,rule)
row(505,"After deployment",dollars(q.funds-q.price),if q.funds<q.price then red else mint)
if q.message then
paragraph(q.message,731,597,651,gold,face(24),32,4)
else
paragraph("Your crew attacks immediately. Join them within six minutes or let them fight on their own.",731,592,650,body,face(23),32,3)
paragraph("The deployment cost applies even if the raid fails.",731,708,650,muted,face(20),26,2)
end
end
return M
end)()

local Species=(function()
return{
["0XE5AC21F019D0FEAB"]="Frog",["0X238089A714D7AC04"]="Frog",["0X8EBF18A914C983AF"]="Frog",["0X1D114E22446C969D"]="Toad",["0X368842D42E48262F"]="Toad",["0X7FAA4948BF9821A5"]="Mockingbird",["0X134769313A7D4BB8"]="Crab",["0XE90F78054BF7F874"]="Crab",["0X7F9C9A53448B095E"]="Barracuda",["0X763AEC56FEF02612"]="Bass",["0X394D5729078711DB"]="Bass",["0X31A72D634EE06CFC"]="Bass",["0X7EFE132328B8A025"]="Bluegill",["0X7EB1764F767D6DB6"]="Carp",["0X7DB8AF74BA896E37"]="Catfish",["0XF2ECFE4F3DADC788"]="Chubsucker",["0X14DD6EE78894DBED"]="Cobia",["0XF91F69A1FA7E3482"]="Damselfish",["0X7443A70527844EB4"]="Dolphinfish",["0X590C4FEC573771A1"]="Drum",["0XA6DA38950FE0CD06"]="Eel",["0X3483B991545EB8C3"]="Eel",["0XE07715A62483A78F"]="Eel",["0X9C2151090FF80B2A"]="Fish",["0X0B135E2D42816BCB"]="Fish",["0X0D8BB09A64DBF5F9"]="Frankenfish",["0XB6E532E2CA5A44DB"]="Gar",["0X6BF3296CA050F086"]="Grouper",["0X5BA85D8A8C5DF8FF"]="Grouper",["0XB6A3DAC55A48CBAF"]="Grouper",["0X20A01E0A3DFB74DF"]="Grunt",["0XD2EB9FFBE65A59E4"]="Herring",["0XF9E6D0D00315F95F"]="Hogfish",["0X5768F373FBEB1D09"]="Jack",["0X6F4CD19325065B7F"]="Jellyfish",["0X43593B465A4CAEE5"]="Lionfish",["0XC70D3751ADB2F360"]="Mackerel",["0X55583DCC6F7F4F4D"]="Parrotfish",["0X8D8BB9C60CC63D76"]="Permit",["0X04739EA95782A9C9"]="Pickeral",["0X4B600D7CC43F914B"]="Porgy",["0X69013EA33CA9D767"]="Ray",["0X04018E13211264C8"]="Sailfish",["0X3C01CDE11F3550CE"]="Shark",["0X849096680F879F41"]="Shark",["0X617DEE7EADF9B4E4"]="Shark",["0X4014084A72F4F532"]="Shark",["0XCBA36F16F60127AB"]="Shark",["0X150551C453EA7AF1"]="Snapper",["0X16F688DD327AB1AF"]="Snapper",["0X8B19306E7F81E808"]="Snook",["0XC141C11066A12B8F"]="Spadefish",["0X16D9C21E0562FBFB"]="Stingray",["0XA7CF530F0F0C474F"]="Sunfish",["0XA81503572F836490"]="Swordfish",["0X00A7CA802D95CF65"]="Tarpon",["0X60484B4C8192A3B9"]="Tuna",["0XE3B9AC6FEE19E020"]="Tuna",["0XB2C77AE94D15791C"]="Armadillo",["0X8CC3B15E89B87F37"]="Bat",["0X9FAFF57301B2D64B"]="Cattle",["0X7B9AE43FD3812ABC"]="Cattle",["0X0579851101E049D1"]="Deer",["0XF66D786383A564C6"]="Deer",["0X75A05266990C8F4B"]="Deer",["0X696AD784718503C1"]="Dog",["0XDD858E36C43748F1"]="Dog",["0XED4418E4994E2A59"]="Dog",["0X69B3CE595C36A94F"]="Dog",["0X757D29DD008C9A10"]="Dog",["0X530119CE2C8C2C7B"]="Dog",["0XF214BEDDCCA5D317"]="Dog",["0XF3928FEB8B3A9E6A"]="Dog",["0X9358E3A84ADD3C63"]="Dog",["0X0D218D6D1BC9A48E"]="Dog",["0X72FA12A8666EFEF6"]="Dog",["0X90672F82474E460F"]="Dog",["0X3B7318464FD78059"]="Dog",["0X3CD15BC7AE86F886"]="Dog",["0XCBA22053E601503A"]="Dog",["0X1CFE14F55D98CE23"]="Dog",["0X21C22A21438D2714"]="Dog",["0X93E7B25792C942F7"]="Dog",["0XB232025905F80B59"]="Dolphin",["0X41DB242711A2662C"]="Manatee",["0XB583B1BEC277B731"]="Manatee",["0X785067786233950A"]="Squirrel",["0X32AB66A590F10B28"]="Whale",["0XDD7F9E77506B9B78"]="Whale",["0XCC163C23E5B4C53A"]="Alligator",["0X3B07B997653A57C7"]="Alligator",["0X16CE78044EED2B21"]="Alligator",["0X60B6B703517AE350"]="Caiman",["0X4F1EA219DAA1FD01"]="Crocodile",["0XB6F798137791350D"]="Crocodile",["0X886820B8B82C3E9E"]="Crocodile",["0X15E27C8DD4E7B55B"]="Crocodile",["0X261B04D6FAF12141"]="Crocodile",["0X6C1530B04FACC889"]="Iguana",["0X09DF2A8FEA549FC7"]="Monitor",["0X2B85548FF876EBAC"]="Snake",["0X00B008B15630F9F8"]="Snake",["0X89123293AF13E8B0"]="Snake",["0XF5D268E5D381D898"]="Snake",["0XA2EEE55DE09E0892"]="Snake",["0XDA416CD962204047"]="Snake",["0X4543FAFF6B46C0C7"]="Tortoise",["0XD9FAD6DC1C50C60C"]="Tortoise",["0X397755239C9BED8E"]="Turtle",["0X2FF03F5EA4157F80"]="Turtle",["0X5B60C3986164BFBB"]="Turtle",["0XE822A22C68E824A8"]="Frog",["0X6F870D43337CE0B5"]="Frog",["0X20637CADD3E166C4"]="Anhinga",["0XC0ED404234110767"]="Bird",["0XCB7E79FB88843E3B"]="Caracara",["0X79B88D477D9BB0D3"]="Cardinal",["0XF4023397EF3B54C1"]="Chickadee",["0X389F3B73FB0A0D87"]="Chicken",["0X502A0DAC6F986643"]="Chicken",["0XD4B6BD5542F359A2"]="Chicken",["0X3851359D5123190C"]="Chicken",["0X8E247A08E7E47EFC"]="Cockatoo",["0XCF12CC90403B0EC9"]="Cormorant",["0X23FB60934E938F92"]="Crane",["0X1EB9238F686A8FFC"]="Crow",["0XB63445F9AC41BF1A"]="Dodo",["0XF57BB1C97ED148F6"]="Dodo",["0X2DA2039A58ECB543"]="Dodo",["0X13ABF047DDA07FBD"]="Duck",["0XC8075BDF1823F37E"]="Duck",["0XF85DA27F7CF047AE"]="Duck",["0X269141C438965D23"]="Duck",["0X417BD40508A721A1"]="Eagle",["0X30DC2BA6D8C7D817"]="Eagle",["0X440C3D008AEB6DAF"]="Eagle",["0XD0EC2CA8803C2C63"]="Eagle",["0X03BB33360683F90B"]="Eagle",["0X66AF9CE05E7DB99C"]="Egret",["0X47848F158B3BCBB2"]="Falcon",["0X50781DF9655BC276"]="Finch",["0X6380BA3264E90DFF"]="Finch",["0XF54FE917BD4C3602"]="Flamingo",["0XC5B27CA43A97C6F4"]="Frigatebird",["0XA89CE0D2D897711A"]="Gallinule",["0X794B7CF4C221BC3C"]="Gannet",["0X19C29F14560B5178"]="Goose",["0XF531FC253EC0DCAA"]="Gull",["0X2804EC5DF4CCB358"]="Gull",["0X36AFAD903A6373FB"]="Gull",["0X1B875A15A0B28457"]="Hawk",["0X2921491F2AC19A7B"]="Hawk",["0XEC7925849ED0145C"]="Heron",["0X47A5CCE1B8B37FBF"]="Heron",["0X654A68ABE90DC342"]="Heron",["0XC9F1FF591AA8C2E2"]="Ibis",["0XB778A297C781F9F8"]="Ibis",["0X756FFE347C563523"]="Jay",["0XA069DB761A405E2F"]="Jay",["0X0972600D7E9EA1EC"]="Killdeer",["0X94C42965DC9945D4"]="Loon",["0XBA83FD7BCC9015C9"]="Oriole",["0X0C667DA1D98DF38F"]="Oriole",["0XC4E07D71B2C0169C"]="Oriole",["0X1C0F8062993A5CE7"]="Osprey",["0X06AE53F9F9416B58"]="Owl",["0X428AC324A19BFBBA"]="Owl",["0X698E5BAC8D94EA77"]="Parakeet",["0X86D61B446B73A0F8"]="Parrot",["0XE6BB03754CFEC831"]="Parrot",["0XEFF1C667AF06119D"]="Parrot",["0X0AA3E2E476FA97F0"]="Dove",["0X5346443AEC578397"]="Peafowl",["0XD955E0D015E02B62"]="Pelican",["0XFF5E4870D8D101D6"]="Pelican",["0XBA88840521297B20"]="Pelican",["0XC938B3B02E22482C"]="Pigeon",["0X4AA229ACA02A13CB"]="Robin",["0X147405EB1BD01145"]="Sanderling",["0XCCE78F4460AAE5DE"]="Sandpiper",["0X984A14C449F3CDB2"]="Sparrow",["0XD5A1FD9B84AE619A"]="Spoonbill",["0XF0BB751A736358B5"]="Stork",["0XFF86739986095A63"]="Swan",["0X2F357042A15FAD2D"]="Tern",["0XB8D81A56022438CD"]="TurkeyHen",["0XA13F54B1AF590A18"]="Turkey",["0X5A35DA930DAC25E3"]="Vulture",["0XBFD0011105057E26"]="Vulture",["0X46BD640CDD63D62D"]="Woodpecker",["0X0A7F85B3E3323FAE"]="Woodpecker",["0X3CB90BFC619E954A"]="Crab",["0X1BB77C8D529BAC74"]="Crab",["0XFA07F410237F860F"]="Crawfish",["0X8DF822EE92F4A98E"]="Lobster",["0X4299AEC38CEBAA55"]="Shark",["0XAC1AD04D7334E54B"]="Jellyfish",["0X1B4E9270B06A2E6B"]="Porgy",["0X3BC04F18C668BC47"]="Ray",["0X44C11C94F8351E3F"]="Ray",["0X7A97E18CDE705A15"]="Tarantula",["0XB2B38E40FE17F532"]="Fly",["0X77DC3510037DCE9B"]="Bear",["0X0A96439A006436D6"]="Bear",["0X2FFE1F58C74E6F91"]="Bear",["0XA10C2CC40A899475"]="Bear",["0X7A838884E2AD865C"]="Boar",["0X2110B54523C9864C"]="Boar",["0X63CD79FA8E9A2350"]="Boar",["0XD6E4129A62C09770"]="Boar",["0XFC68E808B510F820"]="Bobcat",["0X7921A5A962E0157A"]="Bobcat",["0X4E96EEC008E84A97"]="Cat",["0X9F0F8BC9AA7474B5"]="Cat",["0XE69175F200B551C1"]="Cat",["0XBDD54D10ADBAC9D8"]="Cattle",["0X3FEAC7E484A76A55"]="Cattle",["0X0EC43010C3A27EED"]="Chimpanzee",["0X813496669306689D"]="Chimpanzee",["0XE8F0840C0C341E94"]="Chimpanzee",["0X9F7EE14A86CE7875"]="Chimpanzee",["0X5BDB951FD578A409"]="Coyote",["0XDF44DF5198CAF527"]="Coyote",["0X37DCBB4393B34BD3"]="Deer",["0X7F18A6F247C3BD14"]="Deer",["0X46D06C3AFD2299E8"]="Deer",["0X7527005B005C813E"]="Deer",["0X9957513219147E9C"]="Dog",["0X524F727E17D9E3DA"]="Dog",["0XC968E5447A26CB76"]="Dog",["0XBF0968D0E726B44C"]="Dog",["0XF32D888726E0B25E"]="Dog",["0X567E5686EE64E605"]="Dog",["0XA90728165725A86D"]="Dog",["0X1FC105F712AC5FFE"]="Dog",["0X4CEF56F74A60D46A"]="Dog",["0XD0D9D90B4952D157"]="Dog",["0X4FE7CCDEF490A242"]="Dog",["0XDBBA7C3D07B76953"]="Dog",["0X3F6AC9CC05284F83"]="Dog",["0X5FA031C389DF74AD"]="Dog",["0XEEB14C64725932D6"]="Dog",["0X28AA5A0B4023564A"]="Dog",["0XEB46F3055CFCD3B6"]="Dog",["0XA09E694941B76EC4"]="Dog",["0X86F582C846A9860E"]="Dog",["0XAC8542F2AC438A96"]="Dog",["0XC9B1F3598F911CB1"]="Dog",["0XD067B5F0EDEAFCCF"]="Dog",["0X7B17DF6E9F694C8F"]="Dog",["0XA4042CEBCB47589E"]="Dog",["0XE502DFE97EC6494E"]="Dog",["0X8948195E4814E12E"]="Dog",["0XA4BC403328D25299"]="Dog",["0X0CC7B05FA9DF60DF"]="Dog",["0XAB0489377890EA63"]="Dolphin",["0X540996C4036DDA07"]="Fox",["0X45B215F3E2E37C29"]="Fox",["0XC225F547AA7BB0CB"]="Fox",["0X4E7DBE50742DC605"]="Fox",["0X124BF883A1E481BB"]="Fox",["0XCAFD90900985BFF8"]="Goat",["0X00DA84A590E30D7C"]="Goat",["0X1F9F0353C3D4A451"]="Goat",["0X3221ACA0CDC1F58D"]="Horse",["0X8E6929B2E73E3F2C"]="Horse",["0XD408A41533BD716D"]="Horse",["0X2B36F9213FE774F5"]="Macaque",["0XC24CB5299FDF7046"]="Monkey",["0X3043EB5B92788CE1"]="Mouse",["0X96C46FF5B2DF4D34"]="Muskrat",["0X7F0C451F063187D9"]="Nutria",["0X0C5D1D77DB4D674B"]="Opossum",["0X8C685EA75A1C78D2"]="Opossum",["0XCE236E48E657B076"]="Otter",["0XC6E7E49266B1EE9F"]="Panther",["0X03609D1A43FB5AA9"]="Panther",["0X26417F50D0746FE7"]="Panther",["0XE33C86AE4646CB4E"]="Panther",["0X492FE28995737A67"]="Panther",["0X1BBCE74E70DFE583"]="Pig",["0X11407CE84A6C4684"]="Rabbit",["0X006B6DFC5EEB3E19"]="Rabbit",["0XE63EE319C8A9EFB1"]="Raccoon",["0XFB70E5F41A8EB361"]="Raccoon",["0XAF03E34B3CAEFB2A"]="Rat",["0XA935F87073B6349B"]="Sheep",["0X7D7C7A5D05A3AF5C"]="Sheep",["0XD4895EB93B0B210D"]="Skunk",["0XE7F7F58DC54686D9"]="Tiger",["0XEDAC520B2013A1B1"]="Whale",["0X872D5C206126BD0D"]="Whale",["0X070D9F2B5087B7DD"]="Whale",["0X1F1EF3358EC2F4BC"]="Whale",["0XD824844D21A18524"]="Alligator",["0X2BAC3FDB15AB81A9"]="Alligator",["0XF5AFAB9D3DC3D199"]="Iguana",["0X6DE86F7C80E4767B"]="Iguana",["0X8F3CE1C977482FDA"]="Iguana",["0X59ABAFB7C55375A6"]="Iguana",["0X3899C402EF91761F"]="Snake",["0X80CA317ECF58197A"]="Snake",["0X80EEF5A7F4B0D9A7"]="Turtle",-- crr_turtle_seagreen_m_00  -- vise-validate: model-hash
}
end)()

local Reports=(function()
local Figure=Figure or require("./figure")
local tags={}
local function index(region,names,legacy)
for _,key in ipairs(legacy)do tags[key]=region end
for name in names:gmatch("%S+")do
local n=0
for c in("skel_"..name):lower():gmatch(".")do
n+=c:byte()n+=bit32.lshift(n,10)n=bit32.bxor(n,bit32.rshift(n,6))
end
n+=bit32.lshift(n,3)n=bit32.bxor(n,bit32.rshift(n,11))
tags[bit32.band(n+bit32.lshift(n,15),0xffffffff)]=region
end
end
index("Head","head neck0 neck1 neck2 neck3 neck_1 neck_2",{31086,39317})
index("Torso","spine_root spine0 spine1 spine2 spine3 spine4 spine5 spine6",{57597,23553,24816,24817,24818})
index("Pelvis","pelvis",{11816})
index("Left arm","l_upperarm l_forearm l_hand l_clavicle",{45509,61163,18905,64729})
index("Right arm","r_upperarm r_forearm r_hand r_clavicle",{40269,28252,57005,10706})
index("Left leg","l_thigh l_calf l_foot l_toe0",{58271,63931,14201,2108})
index("Right leg","r_thigh r_calf r_foot r_toe0",{51826,36864,52301,20781})
index("Tail","tail0 tail1 tail2 tail3 tail4",{})
return function(w,journal,rt,call,pos,hit)
local R={}
local damage=buffer.create(32)
local equipment=buffer.create(16)
local impact=buffer.create(32)
local function captionKey(h,killed,personal)
if killed then
local cause=call("PED::GET_PED_CAUSE_OF_DEATH","h->u32",h)
if Figure.caption(cause)then return cause,false end
if cause and cause~=0 then return end
end
if not personal then return end
buffer.fill(equipment,0,0)
if call("WEAPON::GET_CURRENT_PED_WEAPON","h,buf,i32,b->b",rt.me,equipment,0,false)==true then
return buffer.readu32(equipment,0),true
end
end
local function active(h)
return call("ENTITY::IS_ENTITY_IN_AIR","h->b",h)==true
or call("TASK::IS_PED_GETTING_UP","h->b",h)==true
or call("PED::IS_PED_FALLING","h->b",h)==true
or call("PED::IS_PED_SWIMMING","h->b",h)==true
or call("PED::IS_PED_SHOOTING","h->b",h)==true
or call("PED::IS_PED_IN_MELEE_COMBAT","h->b",h)==true
end
local nearby={}
function R.downed(h,a)
local state=a or nearby
if state.checkHandle~=h then
state.checkHandle=h state.postureAt=nil state.proneAt=nil state.prone=false
state.rest=nil
end
if state.postureAt==w.t then return state.prone end
local last=state.postureAt
state.postureAt=w.t
local flag=call("PED::IS_PED_INCAPACITATED","h->b",h)
local was=state.prone and last and w.t-last<.8
local function up()
state.proneAt=nil state.prone=false state.recheck=nil
return false
end
local writhe=call("TASK::IS_PED_IN_WRITHE","h->b",h)==true
if not flag and not writhe and not was then return up()end
if active(h)then state.rest=nil return up()end
local x,y,z=pos(h)
if not z then return up()end
if not writhe and call("PED::IS_PED_IN_COMBAT","h,h->b",h,rt.me)==true then return up()end
local lying=Figure.lying(call,h,x,y,z)
if lying==false or(not flag and not writhe and not lying)then return up()end
if not last or w.t-last>=.8 or not state.proneAt or not state.proneX
or(x-state.proneX)^2+(y-state.proneY)^2+(z-state.proneZ)^2>.55^2 then
state.recheck=was
state.proneAt=w.t state.proneX=x state.proneY=y state.proneZ=z
was=false
if not flag and not writhe then return up()end
end
state.prone=was or w.t-state.proneAt>=(if writhe or state.recheck then .5 else 1.25)
return state.prone
end
local settling="Stay close. Questioning starts when they settle."
function R.canTalk(h,a,hurt)
if R.downed(h,a)then return true,true end
if not a then return false end
if a.proneAt then return false,false,settling end
local down=call("PED::IS_PED_INCAPACITATED","h->b",h)==true or call("TASK::IS_PED_IN_WRITHE","h->b",h)==true
if not(down or hurt or a.injured or a.lastState=="Wounded" or(a.observation and a.observation.hurt)
or call("ENTITY::HAS_ENTITY_BEEN_DAMAGED_BY_ANY_PED","h->b",h)==true)then a.rest=nil return false end
local x,y,z=pos(h)
if not z or active(h)then a.rest=nil return false end
local lying=Figure.lying(call,h,x,y,z,true)
if lying==false or(not lying and not down and call("PED::IS_PED_RAGDOLL","h->b",h)~=true)then
a.rest=nil
return false
end
local combat=not lying or call("PED::IS_PED_IN_COMBAT","h,h->b",h,rt.me)==true
local r=a.rest
if not r or r.h~=h or w.t-r.last>.8 or(combat and not r.combat)
or(x-r.x)^2+(y-r.y)^2+(z-r.z)^2>.35^2 then
r={h=h,x=x,y=y,z=z,at=w.t,combat=combat}
a.rest=r
end
r.last=w.t
return w.t-r.at>=(if combat then 3 else 2),false,settling
end
function R.observe(h,a,killed,hurt,knownDown)
if not a.identity then return end
local animal=a.owner=="Animal"
local uid=a.identity.uid
local o=a.observation
if not o or o.uid~=uid then
if not hurt and not killed and not knownDown then return end
o={uid=uid,t=w.t}
a.observation=o
end
if o.final then return end
if hurt then o.hurt=true end
local down=not animal and killed==false and(knownDown or R.downed(h,a))
local outcome=if killed then "Dead" elseif down then "Incapacitated" elseif o.down then "Back up" else "Wounded"
if down then o.down=true end
buffer.fill(damage,0,0)
local bone,tag
if call("PED::GET_PED_LAST_DAMAGE_BONE","h,buf->b",h,damage)==true then
bone=buffer.readu32(damage,0)
tag=tags[bone]or Figure.region(bone)
end
local n=if tag then call("MISC::_GET_NUMBER_OF_BULLETS_IMPACTED_ENTITY","h,b,b->i32",h,false,false)else nil
local counted=type(n)=="number" and n>=0 and n<65536
local fresh=tag and(o.bone~=bone or(counted and o.count and n>o.count))
local bullet=counted and n>(o.count or 0)
if counted then o.count=math.max(n,o.count or 0)end
if outcome~=o.outcome or fresh then
local r=journal:detail(uid,true)
if not o.outcome then r.side=nil end
r.outcome=outcome
if fresh or(not r.track and not o.outcome)then
local from,personal
if tag and(hurt or(animal and killed))and rt.me then
local who=call("ENTITY::GET_LAST_ENTITY_TO_DAMAGE_ENTITY","h->h",h)
local empty=string.rep("\0",16)
if killed and(animal or who~=rt.me)then
local final=call("PED::GET_PED_SOURCE_OF_DEATH","h->h",h)
if final and final~=empty then who=final end
end
personal=who==rt.me or(hurt and(not who or who==empty)and fresh and hit(h,rt.me)
and not(rt.car and hit(h,rt.car)))
if personal then
local x,y,z=pos(rt.me)
if z then from={x,y,z,bone}end
end
end
if tag then r.region=tag r.bone=bone o.bone=bone end
local bx,by,bz=pos(h)
local item,equipped=captionKey(h,killed,personal)
local projectile=not animal and tag and Figure.projectile(item,bullet)
if projectile and from and fresh then
buffer.fill(impact,0,0)
if call("WEAPON::GET_PED_LAST_WEAPON_IMPACT_COORD","h,buf->b",rt.me,impact)==true then
from[5]={buffer.readf32(impact,0),buffer.readf32(impact,4),buffer.readf32(impact,8)}
end
end
local pose=Figure.capture(call,h,animal,from,bx,by,bz,tag and bone)
if tag or pose then
local severity
if tag then
local hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
local max=call("PED::GET_PED_MAX_HEALTH","h->i32",h)
local prior=o.hp or a.hitHP
if type(hp)=="number" and type(max)=="number" and max>0 then
if type(prior)=="number" and prior<=max and prior>hp then
local loss=(prior-math.max(hp,0))/max
severity=if loss>=.45 then 4 elseif loss>=.23 then 3 elseif loss>=.09 then 2 else 1
end
o.hp=hp
end
if killed or down then severity=severity or 3 end
end
Figure.append(r,tag,bone,pose,w.t,item,equipped,severity,projectile)
end
end
if hurt and not animal then r.personal=true end
o.outcome=outcome
end
if killed and animal and not tag then o.retry=o.retry or w.t+.6 end
o.final=killed and(not o.retry or tag~=nil or w.t>=o.retry)
end
return R
end
end)()

local Anatomy=(function()
local boneNames={
["Left upper arm"]="Left humerus",["Right upper arm"]="Right humerus",
["Left forearm"]="Left radius and ulna",["Right forearm"]="Right radius and ulna",
["Left thigh"]="Left femur",["Right thigh"]="Right femur",
["Left calf"]="Left tibia and fibula",["Right calf"]="Right tibia and fibula",
["Left clavicle"]="Left clavicle",["Right clavicle"]="Right clavicle",
["Left hand"]="Left hand bones",["Right hand"]="Right hand bones",
["Left foot"]="Left foot bones",["Right foot"]="Right foot bones",
Neck="Cervical spine",Head="Skull",Pelvis="Pelvis",
}
local function offset(a,b)return{a[1]-b[1],a[2]-b[2],a[3]-b[3]}end
local function dot(a,b)return a[1]*b[1]+a[2]*b[2]+a[3]*b[3]end
local function unit(a)
local d=math.sqrt(dot(a,a))
if d>.001 then return{a[1]/d,a[2]/d,a[3]/d},d end
end
local function cross(a,b)
return{a[2]*b[3]-a[3]*b[2],a[3]*b[1]-a[1]*b[3],a[1]*b[2]-a[2]*b[1]}
end
local function body(hit)
if type(hit.pose)~="string" or#hit.pose>600 then return end
local p={}
for id,a,b,c in hit.pose:gmatch("(%d+),(%-?%d+),(%-?%d+),(%-?%d+)")do
local v={tonumber(a),tonumber(b),tonumber(c)}
if dot(v,v)<9000^2 then p[tonumber(id)]=v end
end
if not(p[1]and p[6]and p[9])then return end
local l,r=offset(p[6],p[1]),offset(p[9],p[1])
local up,h=unit({l[1]+r[1],l[2]+r[2],l[3]+r[3]})
local axis,w=unit(offset(l,r))
if not up or not axis or h<480 or h>1600 or w<180 or w>780 then return end
local front=unit(cross(axis,up))
if not front then return end
local side=cross(up,front)
local function localPoint(v)
return{dot(v,side)*394/w,dot(v,up)*980/h,dot(v,front)*394/w}
end
local from=p[22]
local point=p[28]or p[hit.joint]
if not point then return end
local d=from and math.abs(dot(from,from)-1000000)<20000 and unit(localPoint(from))or nil
return localPoint(offset(point,p[1])),d,p[28]~=nil
end
local volumes={
{"Left lung",76,356,0,60,103,79},
{"Right lung",-76,356,0,60,103,79},
{"Heart",24,328,35,47,57,47},
{"Liver",-53,228,8,77,52,71},
{"Spleen",83,231,-11,34,46,47},
{"Stomach",42,219,38,49,44,41},
{"Left kidney",65,174,-50,30,50,31},
{"Right kidney",-65,162,-50,30,50,31},
{"Small intestine",0,127,21,86,62,58},
{"Lower intestine",0,39,-18,84,62,51},
{"Bladder",0,-13,32,43,35,40},
}
local function crossings(q,d,measured,grade,start)
local dist=if grade==4 then 253 elseif grade==3 then 176 else 86
local entry=if measured then 0 else 116
local list={}
for _,v in ipairs(volumes)do
local a,b,c=0,0,-1
for i=1,3 do
local u=(q[i]-v[1+i])/v[4+i]
local k=d[i]/v[4+i]
a+=k*k b+=u*k c+=u*u
end
local det=b*b-a*c
if det<0 then continue end
local near=(-b+math.sqrt(det))/a
local far=(-b-math.sqrt(det))/a
if math.min(entry,near)-math.max(entry-dist,far)>6 then
table.insert(list,{v[1],near})
end
end
table.sort(list,function(a,b)return a[2]>b[2]end)
local path={start}
for i=1,math.min(#list,2)do table.insert(path,list[i][1])end
return table.concat(path,", ")
end
return function(hit)
if not hit.region or not hit.projectile then return end
local part=hit.part or hit.region
local q,d,measured=body(hit)
local low=hit.region=="Pelvis" or part:find("thigh")or part=="Lower spine"
if low and measured and math.abs(q[1])<=61 and q[2]>=-149 and q[2]<=-18 and q[3]>=-24 then
hit.part="Groin"
hit.region="Pelvis"
part="Groin"
end
local grade=hit.severity
if not grade or grade<2 then return end
if hit.region=="Torso" or hit.region=="Pelvis" then
if not q or not d then return end
local first=part
if part~="Groin" then
first=if q[2]<80 then "Pelvis" elseif q[2]<225 then "Abdomen"
elseif q[2]<330 then "Lower ribs" else "Upper ribs"
end
hit.path=crossings(q,d,measured,grade,first)
elseif grade>=3 then
hit.path=boneNames[part]
if part=="Head" and grade==4 then hit.path="Skull, Brain" end
end
end
end)()

local Injuries=(function()
local trace=Anatomy or require("./anatomy")
local function side(pose)
if not pose or#pose>600 then return end
local points={}
for i,x,y,z in pose:gmatch("(%d+),(%-?%d+),(%-?%d+),(%-?%d+)")do
i=tonumber(i)
if i==6 or i==9 or i==22 then points[i]={tonumber(x),tonumber(y),tonumber(z)}end
end
local left,right,toward=points[6],points[9],points[22]
if not left or not right or not toward then return end
local dot,n,m=0,0,0
for k=1,3 do
local a,b=left[k]-right[k],toward[k]
dot+=a*b n+=a*a m+=b*b
end
if n<10000 or n>1100000 or m<980000 or m>1020000 then return end
local lateral=dot/math.sqrt(n*m)
if math.abs(lateral)>.47 then return if lateral>0 then "left" else "right" end
end
local function animal(part,strong,species)
if species=="Jellyfish" then return if strong then "Torn bell tissue" else "Surface damage" end
if part=="Shell" then return if strong then "Cracked shell" else "Chipped shell" end
if part:find("wing")then return if strong then "Broken wing" else "Wing injury" end
if part:find("fin")or part:find("flipper")then return if strong then "Torn swimming tissue" else "Surface wound" end
if part=="Tail" then return if strong then "Severe tail injury" else "Tail wound" end
if part:find("claw")then return if strong then "Crushed claw" else "Claw damage" end
if part:find("leg")then return if strong then "Leg fracture" else "Soft tissue injury" end
if part=="Head" then return if strong then "Severe head trauma" else "Head wound" end
if part=="Pelvis" then return if strong then "Pelvic fracture" else "Hip injury" end
return if strong then "Internal injury" else "Surface wound"
end
local function estimate(hit,pet)
local part=hit.part or hit.region
if not part or not hit.region then return end
local grade=hit.severity
local severe=grade and grade>=3
local light=grade==1
local item=hit.caption or ""
local sharp=item:find("Knife")or item:find("blade")or item=="Cleaver" or item=="Machete"
local blunt=item:find("Bat")or item:find("Hammer")or item:find("Wrench")or item=="Crowbar" or item=="Mallet"
if item=="Molotov" then return if severe then "Deep burns" else "Burn injury" end
if pet and not grade then return "Severity unknown" end
if pet and part:find("spine")then
if not severe then return if light then "Soft tissue wound" else "Torso wound" end
return if part=="Upper spine" then "Rib damage and chest trauma" elseif part=="Lower spine" then "Lower back trauma" else "Internal injury"
end
if pet then return animal(part,severe,pet)end
if part=="Neck" then return if severe then "Neck trauma with internal bleeding" else "Neck wound" end
if hit.region=="Head" then
if sharp then return "Scalp laceration" end
return if severe then "Skull fracture and brain trauma" elseif light then "Scalp wound" else "Concussion"
end
if hit.region=="Pelvis" then
if sharp then return if severe then "Deep pelvic wound" else "Hip laceration" end
return if grade==4 then "Shattered pelvis" elseif severe then "Pelvic fracture" elseif blunt then "Bruised hip" else "Hip and soft tissue injury"
end
if hit.region=="Torso" then
if light then return if sharp then "Shallow cut" elseif blunt then "Bruising" else "Soft tissue wound" end
local flank=side(hit.pose)
if part=="Upper spine" then
if severe then
if flank then return "Rib damage and "..flank.." lung injury" end
return "Broken ribs and lung trauma"
end
return if blunt then "Bruised ribs" else "Chest wall injury"
end
if part=="Mid spine" or part=="Lower spine" then
if severe and flank=="left" then return "Spleen injury and internal bleeding" end
if severe and flank=="right" then return "Liver injury and internal bleeding" end
if severe then return "Internal abdominal bleeding" end
return if sharp then "Abdominal laceration" else "Abdominal wall injury"
end
return if severe then "Internal bleeding" else "Torso wound"
end
if hit.region=="Tail" then return "Tail injury" end
if sharp then return if severe then "Tendon and muscle damage" else "Laceration" end
if not severe then return if blunt then "Deep bruising" elseif light then "Surface wound" else "Muscle injury" end
if part:find("finger")then return "Finger fracture" end
if part:find("hand")then return "Fractured hand" end
if part:find("forearm")then return "Forearm fracture" end
if part:find("upper arm")then return "Fractured upper arm" end
if part:find("clavicle")then return "Broken collarbone" end
if part:find("thigh")then return "Fractured femur" end
if part:find("calf")then return "Broken lower leg" end
if part:find("foot")or part:find("toes")then return "Foot fracture" end
return "Deep muscle damage"
end
return function(report,pet)
if not report then return end
local r=table.clone(report)
if r.frames then
r.frames=table.clone(r.frames)
for k,item in ipairs(r.frames)do
local hit=table.clone(item)
hit.injury=estimate(hit,pet)
if not pet then trace(hit)end
r.frames[k]=hit
end
end
r.injury=estimate(r,pet)
if not pet then trace(r)end
return r
end
end)()

local Connections=(function()
local function connections(C,S,w,rivals)
local M,index={},{}
rivals=rivals or{}
local titles={
Cautious={"The Ghost","Cold Hands"},Hotheaded={"The Fuse","The Hammer"},
Resourceful={"Nine Lives","The Locksmith"},Loyal={"The Holdout","The Keeper"},Bold={"Double Down","The Undertaker"}}
local function title(p)
local r=index[p.uid]
return p.nickname or(r and r.nickname)or(titles[p.trait]or titles.Loyal)[if p.originWin then 2 else 1]
end
function S.displayName(p)
local name=p.name
local q,r=rivals[p.uid],index[p.uid]
local nick=p.nickname or(q and title(q))or(r and r.nickname)or(p.tier and title(p))
if not nick or nick=="" or not name or name==nick or name:find('"',1,true)then return name end
local first,rest=name:match("^(%S+)(.*)$")
if not first then return name end
return first..' "'..nick..'"'..rest
end
local banks,reason={},{}
local function bank(key,words,why,legacy)
local list=string.split(words,"|")
banks[key]=list
for _,word in ipairs(list)do reason[word]=why end
if legacy then for _,word in ipairs(string.split(legacy,"|"))do reason[word]=why end end
end
local function pair(trait,escaped,won,oldEscapes,oldWins)
local t=titles[trait]
bank(trait,escaped,"Survived you twice. They were "..trait.." then.",t[1].."|"..oldEscapes)
bank(trait.."Win",won,"Beat you when their temperament was "..trait..".",t[2].."|"..oldWins)
end
pair("Cautious","Ghost|Side Door|Shadow|Low Tide|Smoke|Tiptoe|Slips|Eel",
"Cold Hands|Watch|Quiet|Night Shift|Still|Slow Mo|Owl|Slow Hand",
"The Shadow|Backstep|Slipstream|The Eel","The Watchman|Quiet Storm|Stillwater|Long Wait|The Owl")
pair("Hotheaded","Fuse|Firefly|Sparks|Short Wick|Flash|Hotwire|Burnout|Rocket",
"Hammer|Knuckles|Redline|Wildfire|Riot|Thunder|Blaze|Bull",
"The Spark|Bottle Rocket","The Brawler|The Riot|The Bull")
pair("Resourceful","Nine Lives|Fix|Spare Key|Cat|Plan B|Patch|Fox|Lucky",
"Keys|Broker|Chess|Shark|Hustle|Dealer|Ringer|Numbers",
"The Fixer|The Cat|The Fox|Lucky Break","The Broker|Checkmate|The Shark|The Hustler|The Dealer|The Ringer|The Accountant")
pair("Loyal","Holdout|Anchor|Old Faithful|Rock|Roots|Oak|Last One|True Blue",
"Keeper|Wall|Gates|Bulldog|Shield|Saint|Steady|Warden",
"The Rock|The Oak|The Last One","The Wall|The Gatekeeper|The Bulldog|The Shield|The Saint|The Steward|The Warden")
pair("Bold","Double Down|Dare|High Roller|Seven|Showboat|Ace|No Brakes|Stunts",
"Lights Out|Full House|Blackjack|Champ|Big Time|Top Bill|All In|Big Shot",
"The Dare|Lucky Seven|The Showboat|The Stunt","The Champ|The Headliner|The Favorite")
bank("loss","Black Tie|Black Rose|Blues|Last Call|Ash|Sunday Best|Bells|Flowers",
"They lost a friend before the rivalry began.","The Mourner|The Wake|The Bell|Pallbearer")
bank("broken","Bad Blood|Grudge|Split|No Deal|Payback|Tabs|Past Due|Cash",
"Your peace agreement fell apart.","The Grudge|The Split|The Reckoning|The Debt|The Collector")
bank("local","Milk|Next Door|Main Street|Block|Homegrown|New Blood|Rookie|Townie",
"They joined a gang after you met them as a civilian.","The Local|The Neighbor|The Rookie")
bank("moved","Drift|Ex|Wheels|Stray|Roadie|Nomad|Miles|Suitcase",
"They lost their post when the site changed hands.","The Drifter|The Exile|The Rover|The Nomad|The Pilgrim")
bank("asked","Witness|Talks|Scoop|Mum|Question Mark|Echo|Hot Seat|Radio",
"You questioned them before the rivalry began.","The Witness|The Interview|The Source|The Sphinx|The Echo|The Oracle")
bank("turf","Bailiff|Boundary|Deeds|Landlord|Fence Line|Sheriff|Surveyor|Claim","They came after you over a territorial grudge.")
bank("fight","Bounce|Lucky Break|Scar|Round Two|Comeback|Last Stand|Tin Man|Second Wind","They made it out of a personal fight with you.")
bank("books","Dimes|Stacks|Penny|Nickels|Count|Books|Tally|Change|Dough|Tips|Rolls|Bank",
"Reached Trust 3 running a high-income post.")
bank("watch","Latch|Radar|Eyes|Locks|Fence|Spot|Scout|Relay|Clock|Lids|Blink|Shades",
"Reached Trust 3 balancing income and security.")
bank("gate","Brick|Tank|Bear|Rocky|Chain|Diesel|Ox|Mack|Crash|Bam|Iron|Stone",
"Reached Trust 3 as a defensive manager.")
bank("escort","Shotgun|Six|Wing|Rideout|Cover|Tailgun|Right Hand|Road Dog|Ace High|Trip|Sidekick|Pillar",
"Reached Trust 3 backing you up on a contract.")
local function earn(p,work)
local r=index[p.uid]or{}
if p.nickname or r.nickname then p.nickname=p.nickname or r.nickname return end
local taken={}
for uid,q in pairs(rivals)do if uid~=p.uid then taken[title(q)]=true end end
for _,q in pairs(index)do if q.nickname then taken[q.nickname]=true end end
for _,q in ipairs(w.crew or{})do if q.nickname then taken[q.nickname]=true end end
for _,b in ipairs(w.bases)do if b.head.nickname then taken[b.head.nickname]=true end end
local function draw(key)
local list=banks[key]
if not list then return end
local start=math.floor((p.uid*48271%2147483647)/97)
for k=0,#list-1 do
local name=list[(start+k)%#list+1]
if not taken[name]then return name end
end
end
if work then
p.nickname=draw(work)or banks[work][p.uid%#banks[work]+1]
return
end
local past=if p.motive then p.motive elseif r.arc=="broken" or r.turn=="Truce broken" or r.turn=="Alliance broken" then "broken"
elseif r.loss then "loss" elseif p.recruited then "local"
elseif p.family and p.origin then "moved" elseif r.question then "asked" else nil
p.nickname=draw(past)or draw(p.trait..(if p.originWin then "Win" else ""))or title(p)
end
local changes={
win={"Bold","after beating you"},
escape={"Cautious","after escaping you"},
veteran={"Resourceful","after repeated escapes"},
deputy={"Loyal","after an earlier promotion"},
command={"Resourceful","after taking command"},
loss={"Hotheaded","after losing a friend"},
broken={"Hotheaded","after a broken truce"},
peace={"Loyal","after making peace"},
}
local function change(p,r,key)
local trait=changes[key][1]
if p.fallen or r.dead or p.trait==trait then return end
if p.tier then r.nickname=title(p)end
r.before=p.trait
p.trait=trait
r.arc=key
end
local function evolve(p,r,key)
if not p.tier or r.ally or(r.blames and not r.peace)then return end
if r.arc=="broken" and(key=="escape" or key=="veteran")then return end
change(p,r,key)
end
local function track(p)
if p and p.tier and not p.fallen then rivals[p.uid]=p end
end
for _,b in ipairs(w.bases)do
if b.owner==C.player or b.vacantUntil then continue end
track(b.head)
for _,p in ipairs(b.vets or{})do track(p)end
end
for _,p in ipairs(w.displaced or{})do track(p)end
S.trackRival=track
function S.retireRival(p)rivals[p.uid]=nil end
local rows=w.links or{}
for _,r in ipairs(rows)do
index[r.uid]=r
if not r.dead and not r.harm and not r.peace then
for _,k in ipairs({"first","turn","latest"})do
if r[k]and r[k]:match("^You wounded them")then r.harm=1 break end
end
end
end
if S.crew then
for _,post in ipairs(S.crew.list(w))do
local p=post.person
if index[p.uid]and C.groups[p.originCrew]then index[p.uid].priorCrew=p.originCrew end
end
end
local function unlink(r)
local q=index[r.friend]
if q and q.friend==r.uid then q.friend=nil end
r.friend=nil
end
local function touch(p)
local r=index[p.uid]
if r then
if rows[1]==r then return r end
table.remove(rows,table.find(rows,r))
else
if#rows>=96 then
local last=#rows
for i=last,1,-1 do
local old=rows[i]
if not old.leaveSite and not rivals[old.uid]and not old.friend and not old.peace and not old.question then last=i break end
end
local old=table.remove(rows,last)
local rival=rivals[old.uid]
if rival and old.nickname then rival.nickname=old.nickname end
unlink(old)
index[old.uid]=nil
end
r={uid=p.uid,name=p.name}
index[p.uid]=r
end
table.insert(rows,1,r)
w.links=rows
return r
end
local function note(p,text,weight)
local r=touch(p)
if not r.first then r.first=text
elseif text~=r.first and text~=r.turn then
if weight and weight>=(r.weight or 0)then
r.turn=text r.weight=weight r.latest=nil
else r.latest=text end
end
return r
end
local function place(i)
return if C.sites[i]then " at "..C.sites[i].label else " on the street"
end
function S.trusted(p,escort)
local work=if escort then "escort" elseif p.trait=="Resourceful" then "books" elseif p.trait=="Cautious" or p.trait=="Loyal" then "watch" else "gate"
earn(p,work)
touch(p).nickname=p.nickname
end
function M.escort(p)
note(p,"Backed you up on contract "..w.jobs.."   /   Trust "..p.trust.."/5",3)
end
function M.aid(p)
note(p,"You got them back on their feet",4)
end
function S.rivalRead(id)
local p,r=rivals[id],index[id]
if(r and r.dead)or(p and p.fallen)then return end
if not p and not(r and(r.spared or r.hunted or r.crossed or r.blames or r.priorCrew==C.player))then return end
r=r or{}
local function read(tag,cue,pressure,escort,trust)
return{tag=tag,cue=cue,pressure=pressure,escort=escort,trust=trust,spared=r.spared}
end
if r.ally then
return read("Ally",if r.owes then "Can warn you about a raid." else "Willing to talk.",-1,false,0)
elseif r.peace then
if r.spared then return read("Spared",if r.owes then "Owes one raid tip. Easier to question."
else "You gave up the fee. Easier to question.",-1,false,6)end
return read("Truce","Another peaceful reunion can earn trust.",-1,false,0)
elseif r.blames and not r.settled then
return read("Revenge","You killed a friend. Expects backup.",1,true,-8)
elseif r.crossed or(p and r.arc=="broken")then
return read("Betrayed","You broke the truce. Expects backup.",1,true,-8)
elseif r.hunted then
return read("Survived a hit","Travels with backup when possible.",1,true,-5)
elseif r.priorCrew==C.player then
return read("Defector","Former crew. More likely to retaliate.",1,false,-6)
elseif p and(p.beat or 0)>0 and(p.lastWin or not p.escaped)then
return read("Overconfident","More likely to retaliate. Easier to question.",1,false,4)
elseif p and p.motive=="turf" and not p.escaped then
return read("Territorial","Came looking for you over gang territory.",1,true,-5)
elseif p and(p.escaped or 0)>=1 then
return read("Wary","Looks for backup. Harder to question.",0,true,-4)
end
end
function M.tactic(p,choice)
if not p.tier or p.fallen then return end
local r=index[p.uid]
if r and r.dead then return end
if choice then touch(p).tactic=choice return end
return r and r.tactic
end
function S.grievanceAt(id)
local r=index[id]
if r and r.blames and not(r.peace or r.dead or r.settled)then return r.lossAt end
end
function S.rivalCause(p,seeking)
local r=index[p.uid]or{}
if p.tier or p.fallen or p.defected or r.dead or r.ally or r.peace then return end
if r.crossed then return "broken" end
if r.blames and not r.settled then return "loss" end
if r.question and not seeking then return "asked" end
if seeking and(p.grudge or 0)>=2 then return "turf" end
if seeking and(p.escaped or 0)>0 then return "fight" end
if not seeking and((r.harm or 0)>=2 or(r.harm==1 and r.fought))then return "fight" end
end
function S.challenge(p)
local why=S.rivalCause(p,true)
if not why then return end
p.tier=1 p.motive=why
p.metAt=w.t
earn(p)
track(p)
local r=note(p,"Came looking for you",4)
r.nickname=p.nickname
return true
end
function M.view(id,hire)
local r=index[id]
local p=rivals[id]
if not r and not p and not(hire and hire.nickname)then return end
r=r or{}
local q=index[r.friend]
local bond=if r.dead then nil elseif r.ally then "Ally" elseif r.peace then "Truce" else nil
if not bond and not p then bond=S.hostile(id)end
if q then bond=(if bond then bond.."   /   " else "").."Friend of "..S.displayName(q)end
local nickname=if p then title(p)else r.nickname or(hire and hire.nickname)
local detail
if p then
local rank=({"Proven","Hardened","Veteran"})[p.tier]
local score=if p.beat then p.beat..(if p.beat==1 then " win" else " wins").." over you"
elseif p.escaped then p.escaped..(if p.escaped==1 then " escape" else " escapes")
elseif p.motive then "Seeking revenge" else "Previous rival"
detail=rank.."   /   "..score..(if bond then "   /   "..bond else "")
bond=nickname.."   /   "..detail
elseif r.slights and bond and not r.dead then
detail=bond.."   /   "..r.slights..(if r.slights==1 then " slight" else " slights")
if r.leaveSite then detail..="   /   Leaving" end
end
local a=changes[r.arc]
local arc=if a and r.before then r.before.." to "..a[1].." "..a[2]elseif p then p.trait else nil
local turn=r.turn
if nickname and turn then
if turn=="Joined your crew   /   "..nickname then turn="Joined your crew"
elseif turn=="Rivalry ended   /   "..nickname then turn="Rivalry ended" end
end
return{first=r.first,turn=r.turn,latest=r.latest,bond=bond,rival=p~=nil,arc=arc,priorCrew=r.priorCrew,
detail=detail or bond,change=turn,earned=if p and banks[p.motive]then reason[banks[p.motive][1]]else reason[nickname],trait=(hire or p or r).trait,read=S.rivalRead(id)}
end
function M.status(id)
local r=index[id]
if r and not r.dead then
if r.ally then return "Ally" elseif r.peace then return "Truce" end
end
end
S.peaceful=M.status
function S.hostile(id)
local r=index[id]
if not r or r.dead or r.peace or r.ally then return end
local score=(r.harm or 0)+(r.slights or 0)
if r.fought or(r.blames and not r.settled)or score>0 then
return if score>=3 then "Hates you" else "Dislikes you"
end
end
function M.offend(p,i,warning)
local r=index[p.uid]
if r and r.dead then return end
r=note(p,(if warning then "They took your words as a threat" else "You antagonized them")..place(i),1)
r.warningOnly=if warning and not r.slights then true else nil
r.slights=math.min(3,(r.slights or 0)+1)
S.resent(p,true)
end
function M.disgruntled(p,i,model)
local r=index[p.uid]
if not r or r.leaveSite or not S.hostile(p.uid)or not((r.harm or 0)>0 or r.slights)then return end
if r.warningOnly and not((r.harm or 0)>0)then return end
r.leaveSite=i
r.leaveModel=model
r.leaveTrait=p.trait
note(p,"Considering leaving your crew",4)
return true
end
function M.departed(p,owner)
local r=note(p,"Defected to "..C.groups[owner].label,6)
r.priorCrew=C.player
end
function M.clearDeparture(r)
r.leaveSite=nil r.leaveModel=nil r.leaveTrait=nil
end
function M.fight(p,i)
local r=index[p.uid]
if r and(r.dead or r.fought or r.peace or r.ally or(r.harm or 0)>0)then return end
note(p,"Fought you"..place(i),1).fought=true
end
function S.context(p)
local r=index[p.uid]
local loss
if r and r.dead then loss=r.mourning
elseif r and r.loss then
local where=if r.lossSite then place(r.lossSite)else ""
loss=p.name.." lost a friend when "..r.loss.." died"..where.."."
if r.blames then loss..=if r.peace or p.originCrew then " You made peace afterward." else " They blame you." end
end
if p.tier then
local n=p.beat or 0
if n==0 and p.motive and banks[p.motive]then
return S.displayName(p).." is a rival. "..reason[banks[p.motive][1]]..(if loss then " "..loss else "")
end
local history=if n>0 then "beat you "..(if n==1 then "once" else n.." times")
else "survived "..(p.escaped or 2).." of your encounters"
return S.displayName(p).." "..history.."."..(if loss then " "..loss else "")
end
if loss then return loss end
if not r then return end
local past=r.question or r.first
return past and("From your history   /   "..past..".")
end
function M.hurt(p,i)
local r=note(p,"You wounded them"..place(i),2)
r.harm=math.min(3,(r.harm or 0)+1)
if r.peace and p.tier then change(p,r,"broken")end
S.resent(p,true)
end
function S.resent(p,personal)
local r=index[p.uid]
if not r or not r.peace then return end
note(p,if r.ally then "Alliance broken" else "Truce broken",4)
if personal then r.crossed=true end
r.ally=nil r.peace=nil r.owes=nil
end
local function bereaved(id)
for i,b in ipairs(w.bases)do
if b.vacantUntil or b.owner==C.player then continue end
local p=S.roster(w,i,id)
if p then return p end
end
for _,p in ipairs(w.displaced or{})do if p.uid==id then return p end end
return nil
end
function M.death(p,playerCaused,i)
if p.tier and not p.fallen then
local nickname=title(p)
p.fallen=true
S.retireRival(p)
note(p,"Rivalry ended   /   "..nickname,6).nickname=nickname
end
local r=index[p.uid]
if not r or r.dead then return end
local q=index[r.friend]
if q and not q.dead and q.friend==r.uid then
q.loss=p.name
q.lossSite=if C.sites[i]then i else nil
q.blames=playerCaused==true or nil
q.lossAt=if q.blames then w.t else nil
q.settled=nil
if q.blames then
S.resent(q)
local friend=bereaved(q.uid)
if friend and not friend.fallen then
friend.grudge=math.min(5,friend.grudge+1)
change(friend,q,"loss")
end
end
note(q,if q.blames then "Blames you for the death of "..p.name else "Lost a friend, "..p.name,4)
r.mourning="Their friend "..q.name..(if q.blames then " blames you." else " is in mourning.")
end
unlink(r)
M.clearDeparture(r)
r.dead=true r.ally=nil r.peace=nil r.owes=nil
note(p,"Died")
end
function M.question(p,i)
local r=note(p,"You questioned them"..place(i),3)
r.question="You questioned them"..place(i)
end
function M.post(p,i,role)
track(p)
local r=index[p.uid]or(p.tier and touch(p))
if r and not r.dead then
evolve(p,r,"command")
note(p,role..place(i))
end
end
function M.recruit(p,i)
note(p,"Joined "..C.groups[w.bases[i].owner].label,3)
end
function S.hired(p)
if p.tier then p.nickname=title(p)
elseif index[p.uid]and index[p.uid].nickname then p.nickname=index[p.uid].nickname end
local was=if p.tier then "   /   "..p.nickname else ""
S.retireRival(p)
local r=note(p,"Joined your crew"..was,6)
if p.nickname then r.nickname=p.nickname end
if C.groups[p.originCrew]then r.priorCrew=p.originCrew end
M.clearDeparture(r)
r.peace=nil r.ally=nil r.owes=nil r.fought=nil r.harm=0 r.slights=nil r.settled=r.blames
r.warningOnly=nil
r.spared=nil r.hunted=nil r.crossed=nil r.tactic=nil r.lossAt=nil
end
function S.won(p,i,first)
if first then earn(p)end
track(p)
local r=note(p,"Beat you"..place(i),5)
r.hunted=nil
if first then r.nickname=p.nickname or r.nickname end
evolve(p,r,"win")
end
function S.survived(p,i,confirmed,first)
if confirmed==false then return end
if first then earn(p)end
track(p)
local r=index[p.uid]
if p.tier then
r=note(p,"Survived a fight with you"..place(i),4)
if first then r.nickname=p.nickname or r.nickname end
evolve(p,r,if(p.escaped or 0)>=3 then "veteran" else "escape")
elseif not r then note(p,"Survived an earlier encounter")
elseif not r.dead then note(p,"Survived the encounter",1)end
end
function S.companion(i,p)
local b=w.bases[i]
local r=index[p.uid]
local function eligible(q)
if not q or q.due or q==p or q==b.head or q.uid==p.uid or S.stillHere(q.uid)then return false end
if w.job and w.job.uid==q.uid then return false end
local other=index[q.uid]
return not other or(not other.dead and(not other.friend or other.friend==p.uid))
end
if r and r.friend then
local q=S.roster(w,i,r.friend)
return if eligible(q)then q.uid else nil
end
local friend
for _,q in ipairs(b.vets or{})do
if eligible(q)and(not friend or q.trait=="Loyal")then friend=q end
end
if friend then return friend.uid end
if not b.vets or#b.vets<8 then return 0 end -- identify the actual second actor on arrival
end
function M.pair(p,q)
if not q or p.uid==q.uid then return end
local r=touch(p)
local t=touch(q)
if r.dead or t.dead or r.friend or t.friend then return end
r.friend=q.uid t.friend=p.uid
note(q,"Seen with "..p.name)
end
function M.backed(p,q)
note(p,q.name.." came to their side")
note(q,"Stood by "..p.name)
end
function M.peace(p)
local r=index[p.uid]
if r and r.dead then return end
p.grudge=math.max(0,p.grudge-1)
r=touch(p)
M.clearDeparture(r)
r.fought=nil r.harm=0 r.slights=nil r.warningOnly=nil
r.hunted=nil r.crossed=nil r.lossAt=nil
r.peace=(r.peace or 0)+1
if not r.ally and p.grudge==0 and r.peace>=2 then
r.ally=true r.owes=true
if p.trait=="Hotheaded" or p.tier then
change(p,r,"peace")
note(p,"Became a loyal ally after a second chance",4)
else note(p,"Became an ally after a second chance",4)end
return true
elseif r.ally then note(p,"Passed you without trouble")
else note(p,"You let each other walk away",3)end
end
function S.contractChoice(p,i,choice)
if not p or not p.uid or p.fallen or(index[p.uid]and index[p.uid].dead)then return end
if choice=="mercy" then
M.peace(p)
local r=note(p,"You spared them and gave up the fee"..place(i),5)
r.spared=w.jobs or 0
r.owes=true
p.hurtAt=w.t p.metAt=w.t
elseif choice=="escape" then
note(p,"Survived your contract"..place(i),4).hunted=true
elseif choice=="pass" and p.tier then
note(p,"You passed on a contract for them"..place(i),2)
end
end
function S.warning(attacker,defender,i)
for _,r in ipairs(rows)do
if not r.owes or r.dead or(w.job and r.uid==w.job.uid)then continue end
for k,b in ipairs(w.bases)do
if b.vacantUntil or(b.owner~=attacker and b.owner~=defender)then continue end
local p=S.roster(w,k,r.uid)
if p and(p.grudge==0 or(r.spared and r.peace))and not(S.stillHere and S.stillHere(p.uid))then
r.owes=nil
note(p,"Warned you about "..C.sites[i].label)
return p.name
end
end
end
end
return M
end
return connections
end)()

local Replies=(function()
return{
greeting={
"Easy. I can hear you down here.",
"Oh, hell. What do you want from me?",
"Hang on. Are we done fighting?",
"Okay, okay. I'm listening.",
"You want to talk? Yeah. We can talk.",
"Please tell me this is as bad as it gets.",
"I can't get up. Just say it from there.",
"Damn, my hands won't quit shaking.",
"Hey. Let me get a look at you.",
"Look, whatever this is, take it easy.",
"All right. You got me. Now what?",
"Can you back up a little? Please?",
"I thought you were gone.",
"God, I need to sit up. What is it?",
"Wait, you came over here to ask me something?",
"Yeah, I'm awake. What's going on?",
"We can keep this between us, right?",
"You gonna let me go when we're done?",
"You got something to say, I'm right here.",
"I hear you. I'm just scared as hell.",
},
guarded={
"Go on. Get it out of your system.",
"You expecting a thank you?",
"Make it quick. I'm having a rough day.",
"Whatever you came to hear, good luck.",
"I can see that look from down here.",
"Say your piece and go.",
"We got business all of a sudden?",
"You ever get tired of hearing yourself talk?",
"I'd get comfortable if I were you.",
"Yeah? What makes you think we're talking?",
"You got a hell of a nerve.",
"My people know where I stand.",
"Don't get too friendly with me.",
"You want something. Let's hear it.",
"I got nothing to prove to you.",
"You can quit staring any time now.",
"You're feeling real tall right now, huh?",
"Ask away. See how far that gets you.",
"I've had worse. What's on your mind?",
"Go ahead. Waste your breath.",
},
orders={
"What we got coming up stays with us.",
"I know what you're fishing for. Forget it.",
"You want our plans? Get in line.",
"Those people got families. I'm keeping quiet.",
"I say one word and it gets back to me.",
"You'll hear about it when everybody else does.",
"Where we go is our business.",
"I'd still have to face my crew tomorrow.",
"Nobody's getting that out of me.",
"Yeah, I know the plan. That's all you get.",
"Leave my people out of this.",
"You can keep guessing where we're headed.",
"Word gets around too fast in Vice. I'm good.",
"I'm keeping my end of the deal. Mouth shut.",
"You think I'd give up the whole crew to save my ass?",
"I promised I wouldn't talk about the job.",
"Ask somebody who can afford to tell you.",
"Even if I gave you a time, you'd want the place too. Pass.",
"What we do next is between me and mine.",
"Hell no. They're counting on me.",
},
boss={
"That name stays out of my mouth.",
"You got a problem with the boss, take a number.",
"I don't give out names. Especially that one.",
"Even saying where would be enough. Forget it.",
"The boss took care of me. I owe that much.",
"Somebody else can make that introduction.",
"You'll have to find the boss on your own.",
"You could give me a list. I wouldn't point.",
"You think I want that name coming back on me?",
"I'm taking that one home with me.",
"Ask around Vice. See who'll risk it.",
"Too many people I love still live here. No names.",
"I know who's in charge. Let's leave it there.",
"I got too much to lose if I tell you that.",
"The boss knows I can keep a secret.",
"You ain't getting a name or a place.",
"I'm already in enough trouble without naming names.",
"If the boss wants to meet, you'll know.",
"That's one person I'd never sell out.",
"You want me to give up the boss? Fuck that.",
},
repeatAsk={
"Same question, same answer.",
"I heard every word of it last time.",
"Still no.",
"You hoping I forgot what you asked?",
"Man, I just turned you down.",
"We're going in circles here.",
"I thought I made myself pretty clear.",
"Say it slower if you want. I'm keeping quiet.",
"That one's off the table. Move on.",
"How many times do I have to say it?",
"I meant it the first time.",
"You're still on that?",
"Keep asking. We got all day.",
"No. And take the hint this time.",
"What's gonna change in ten seconds?",
"You already know where I stand on that.",
"We did this part. You asked, I said no.",
"I'm done with that question.",
"Didn't like my answer, huh? Tough.",
"Come on. Let that one go.",
},
told={
"I gave you everything I had on that.",
"What, you didn't catch it the first time?",
"That's the whole story. I swear.",
"I already said it out loud once. That's plenty.",
"You know as much as I do now.",
"I told you. Please don't make me say it again.",
"Hell, I wish I could take back what I said.",
"You got your answer. We square?",
"I went out on a limb telling you that.",
"You heard me. That's all of it.",
"I already spilled my guts over that one.",
"I gave you the part I know. Anything else is a guess.",
"You want it twice? Once was hard enough.",
"I told you straight. There's nothing else.",
"You got it all the first time around.",
"I hope you remember what I said. I'm done.",
"I left nothing out, okay?",
"You got what you came for on that one.",
"I already told you more than I should've.",
"Every bit I know, I just gave you.",
},
wait={
"Give me a breath.",
"Wait. Everything's spinning.",
"Hold up, I need a second.",
"God, it hurts to talk.",
"Let me get some air here.",
"I lost my train of thought. Hang on.",
"Slow down. One at a time.",
"I can barely hear you over this ringing.",
"Hang on. I think I'm gonna be sick.",
"Just let me breathe a minute.",
"Damn it. Give me a count of three.",
"Wait till my head clears.",
"I got a stitch in my side. Hold on.",
"Easy. I'm trying to catch up.",
"I need a second to swallow.",
"Hold on. I can't feel my lips.",
"Can we stop for one damn second?",
"I gotta get my breathing right.",
"Just a beat. I'm seeing spots.",
"Let me finish this breath first.",
},
unknown={
"If there's a move coming, nobody told me.",
"Been quiet on my end.",
"I got no word on a job.",
"Last I heard, we had nothing lined up.",
"My phone's been dead quiet all day.",
"Far as I know, we're sitting tight.",
"I haven't heard a thing about a raid.",
"I was hoping you'd know more than me.",
"Nothing's come down yet.",
"I keep checking. Still no word.",
"All I heard was talk. Nothing solid.",
"Could be something brewing. I couldn't tell you what.",
"Haven't got a place or a time for you.",
"I got nothing on the calendar.",
"I swear, this is the first I've heard of a move.",
"I'm still waiting to hear what's next.",
"Nobody said anything to me about going out.",
"As of right now? I got no idea.",
"Wish I had something for you. It's been quiet.",
"I haven't heard so much as a rumor.",
},
vacant={
"We're still waiting on a new boss.",
"Nobody's in charge right now.",
"That chair's empty.",
"You tell me who's running things. I'd love to know.",
"We got a dozen opinions and no boss.",
"They haven't settled on anyone yet.",
"Everybody wants the job. Nobody's got it.",
"We're on our own till they pick somebody.",
"You caught us between bosses.",
"Nobody gets the last word these days.",
"There's a few names going around. It's up in the air.",
"No boss. It's a damn mess.",
"We're trying to figure that out ourselves.",
"Right now everybody thinks they're in charge.",
"Nobody's taken over. You heard different?",
"There's no one at the top anymore.",
"Soon as we get a boss, I'll let you know.",
"Still an open question around here.",
"We're getting by without one for now.",
"Boss? Hell, that job's still wide open.",
},
demand={
"All right. Ask me straight, then.",
"Easy. You got my attention.",
"You want it plain? I can do plain.",
"I get it. No more going around it.",
"Okay, just keep your voice down.",
"Damn. You're serious about this.",
"Let me get the words out, then.",
"I'll look you in the eye. Go on.",
"You might hate the answer.",
"Yeah, I hear you. What do you need?",
"Fine. Let's get to it.",
"Don't rush me and I'll try.",
"I can see you're running out of patience.",
"Give me a chance to answer, will you?",
"You want the truth even if it ain't what you heard?",
"Jesus. Okay. One thing at a time.",
"I need to think how to say this.",
"I understand you just fine.",
"All right. Get specific.",
"Look at me. I'm trying here.",
},
appeal={
"I say my piece and we're even?",
"You mean that? I get to leave?",
"I just want to go home, man.",
"What's the catch?",
"You really gonna let me walk?",
"And what happens next time we meet?",
"Swear to me that's the deal.",
"I'd give a lot for a ride home right now.",
"I got people waiting for me at home.",
"How do I know you'll keep your word?",
"Let me think. That's a hell of an offer.",
"God, I want to believe you.",
"I can go anywhere I want?",
"You'd just turn around and leave me be?",
"Say that part about walking away again.",
"That's all it'd take for us to be square?",
"I'd like to see my folks again, yeah.",
"If I do this, we're done for good?",
"I could use a break like that.",
"Give me your word and I'll think about it.",
},
bluff={
"Who? Who'd you talk to?",
"Oh, shit. Did they say my name?",
"How much did you hear?",
"I knew somebody was gonna fold.",
"Somebody from my crew said that?",
"Wait, how long have you known?",
"Did they put this on me?",
"I need to know exactly what they told you.",
"Somebody beat me to it, huh?",
"And here I am keeping my mouth shut for them.",
"Aw, man. I thought we had an understanding.",
"You got a name to go with that?",
"Tell me one thing they said. Just one.",
"Was it somebody I know?",
"Damn it. How many of us have you talked to?",
"They got to walk away after?",
"You sure they gave you the whole thing?",
"Why the hell am I protecting them, then?",
"What else are they saying about me?",
"I can't believe somebody actually talked.",
},
callBluff={
"If somebody talked, what do you need me for?",
"Cute. You almost had me.",
"Nobody said a damn thing to you.",
"You got that line off TV.",
"Go on, then. Tell me what you know.",
"You made that up on the spot.",
"I know my people better than that.",
"That work on anybody yet?",
"You were watching my face when you said that.",
"Try saying it like you believe it.",
"I've used that line myself.",
"Funny how you left out who.",
"You came over here empty-handed. I can tell.",
"I call bullshit.",
"I'd buy it if you had a single detail.",
"You're hoping I'll fill in the blanks.",
"That's a lie and we both know it.",
"I almost asked you who. Almost.",
"You got a lousy poker face.",
"Somebody, huh? Sure they did.",
},
done={
"You made your point.",
"I heard you the first time.",
"We already covered that.",
"You're wasting your breath now.",
"I know what you're trying to do.",
"Can we get on with it?",
"Once was enough.",
"Yeah, I remember this part.",
"Is there a question coming?",
"I got it. Believe me, I got it.",
"We gonna do this all day?",
"You can skip the speech this time.",
"I know where this is going.",
"Right. Just like you said before.",
"Let's get past this part.",
"Save it. I'm still listening.",
"I already heard your pitch.",
"You said that loud and clear.",
"What else you got?",
"We're right back where we started.",
},
tip={
"Keep this between us. ",
"All right. Listen close. ",
"Here's what I heard. ",
"Just this once, okay? ",
"Word came down. ",
"There's a raid. ",
"This is all I know. ",
"Don't put my name on this. ",
"Fine. You want the details? ",
"Here's the deal. ",
"Pay attention. ",
"I swear this is good. ",
"Okay. Here's the word. ",
"This part's for real. ",
"It's going down like this. ",
"Keep my people out of it. ",
"One thing I can tell you. ",
"Damn it. Here goes. ",
"Listen to me carefully. ",
"You need to hear this. ",
},
name={
"You want the boss? ",
"Here's the name. ",
"Keep it quiet. ",
"All right. One name. ",
"That's easy. ",
"This stays between us. ",
"You want to know who's in charge? ",
"Here's who calls the shots. ",
"Fine. Listen up. ",
"Remember this name. ",
"Word gets around fast. Be cool. ",
"Here's who's running things. ",
"Don't repeat this. ",
"You asked for a name. ",
"Everybody answers to one person. ",
"You want to know who's on top? ",
"One name and we're done. ",
"Okay. Here's who it is. ",
"This goes no further. ",
"You didn't hear it here. ",
},
}
end)()

local Voices=(function()
return{
S4S={
guarded={
"Word got back to La Perle already, I bet.",
"You know somebody I know or something?",
"We close enough for questions now?",
"Go on. I want to hear how you put this.",
},
greeting={
"Hey, has anybody called my people yet?",
"Can you give me a hand? I'm scared to move.",
"Please. I don't want my friends seeing me like this.",
"You think I can make it back to La Perle?",
},
boss={
"I'd have to move out of La Perle if I told you.",
"You'd tell two people. By dinner we'd all know.",
"Who runs San4San? Let the neighbors guess.",
"I grew up hearing people ask that. Good luck.",
},
successor={
"I'm not giving up my block.",
"Word travels in La Perle. No addresses.",
"My people still work there. No.",
"Ask the neighbors. Try your luck.",
},
},
M7={
guarded={
"You got something to ask, look at me.",
"Let me guess. Somebody sent you.",
"What'd you hear about me out in Hamlet?",
"You want an answer? Start with your name.",
},
greeting={
"Wait. Tell me what I did first. Please.",
"No, I'm listening. I swear I'm listening.",
"Is it just you? Tell me it's just you.",
"If I get this wrong, what happens to me?",
},
boss={
"Who runs M7? You first. Who sent you?",
"You got a name in mind. I won't say if it's right.",
"No. Try asking around Hamlet. See how that goes.",
"I give you the boss, what do I tell everybody else?",
},
successor={
"Which spot? You tell me.",
"You want a weak link. Keep looking.",
"I still gotta live in Hamlet. No.",
"You can guess. I won't nod.",
},
},
Kingfishers={
guarded={
"Well, I was having a pretty good week.",
"Mind if I stay down here for the interview?",
"Been up since four. Keep it short.",
"Sure. Beats counting mosquito bites.",
},
greeting={
"Easy now. Feels like I'm still on a boat.",
"I can talk. Just give me a minute to get steady.",
"Oh, hell. How long was I out for?",
"Don't go yet. I can't make it back on my own.",
},
boss={
"You ever see me talk in my sleep? That's your shot.",
"You could buy me a brand new boat and I'd still pass.",
"Who runs the Kingfishers? I'll sit here all day.",
"Nope. I like getting waved at on the water.",
},
successor={
"Hell, I don't even share fishing spots.",
"Want me to draw you a chart too?",
"You can burn your own gas looking.",
"Nope. My fishing buddy works there.",
},
},
FinalChapter={
guarded={
"I'll stand up for this if you give me till Tuesday.",
"Go on. I've heard worse at club meetings.",
"You can save the handshake.",
"Do me a favor. Skip the part where we're friends.",
},
greeting={
"Shit. How am I supposed to ride home like this?",
"I'm staying down, okay? We're good?",
"Hey. Please tell me the others made it.",
"Thought I could take it. I was wrong.",
},
boss={
"I waited years for this patch. Keep wondering.",
"No. Club took me in when nobody else would.",
"I'm already gonna catch hell back in Ambrosia. No.",
"You want a name, earn a seat at the table.",
},
successor={
"Where we're short is club business.",
"Show me your patch first.",
"Club votes stay at the table.",
"I'm riding back there alone, thanks.",
},
},
Kolt={
guarded={
"If this is about money, I'm having a bad month.",
"You looking to settle something?",
"I know a sales pitch when I see one coming.",
"Fine. What do I get out of it?",
},
greeting={
"Can we work something out? I'm begging you.",
"There's gotta be a way to make this right.",
"Tell me we can still talk about this.",
"God, I should've stayed in bed. What do I owe you?",
},
boss={
"I like being able to work in Gellhorn. I'll pass.",
"You couldn't afford that name on your best day.",
"You get the company name for free. That's it.",
"You want an introduction? Count me out.",
},
successor={
"Kolt fills openings in-house.",
"Leave a resume. We'll lose it.",
"A job in Gellhorn? Check the ads.",
"That address is above your pay grade.",
},
},
Polilla={
guarded={
"I'd like to hear the exact question.",
"Take your time. I'm choosing my words too.",
"Let me hear what you know first.",
"You came prepared. That makes one of us.",
},
greeting={
"Please speak slowly. I'm missing whole words.",
"I can't think when you're that close.",
"My voice does this when I'm nervous. Give me a second.",
"Please. Can we agree on how this ends?",
},
boss={
"I know precisely who you mean. Let's stop there.",
"I'm careful with names. Especially in Mariana.",
"I've kept that name to myself for a reason.",
"I won't tell you who runs things in Mariana.",
},
successor={
"I know the address. I'll keep it.",
"Even a street would tell you too much.",
"I won't narrow it down for you.",
"I promised I'd leave the place out.",
},
},
PTT={
guarded={
"You been practicing that look?",
"Damn. You really waited for me to look up.",
"What, you want my side of the story now?",
"You gonna tell everybody on Southside about this?",
},
greeting={
"Please tell me nobody got that on video.",
"I'm trying to play it cool. I really need help.",
"Hey, you see my phone? I gotta call somebody.",
"I'm laughing 'cause I'm scared, okay?",
},
boss={
"One name and I'm the joke of Southside. I'm good.",
"Who runs PTT? You believe what you wanna believe.",
"You'd be quoting me by tonight. Hell no.",
"Bet you got a picture. I'm not pointing anybody out.",
},
successor={
"What, you want me to drop a pin?",
"Word gets around Southside. I'm good.",
"Man, you ain't getting a ZIP code.",
"You'd tag me when you got there.",
},
},
Guardia={
guarded={
"Most folks start with a hello.",
"Have we been introduced? Properly, I mean.",
"You'll excuse me if I don't get up.",
"Give me your name. It's only polite.",
},
greeting={
"Do me a kindness. Tell me it's over.",
"Please, can we speak a little quieter?",
"I'm sorry. Could you say that again? I'm a mess.",
"Would you mind stepping back? Just a little.",
},
boss={
"I'd be a poor friend if I told you that.",
"If you knew the family, you'd know better than to ask.",
"We could talk all night and I'd leave that name out.",
"I'd like to show my face in Balsero again. Forgive me.",
},
successor={
"I'd rather you left my family in peace.",
"Forgive me. I'll keep the address.",
"We keep family troubles at home.",
"You'd need an invitation first.",
},
},
Independent={
guarded={
"Can this wait till I'm back on the clock?",
"Nobody said anything about an interview.",
"I'm already losing money sitting here.",
"You sure you got the right person?",
},
greeting={
"Look, I just needed the cash. Please.",
"I want out. I mean it. Can I go?",
"I gotta be at my other job in an hour. Oh, God.",
"I don't even know who to call when this happens.",
},
boss={
"I still need that last check. No names.",
"I tell you who hired me and my rent's on you.",
"I could use the work again. I'm keeping quiet.",
"I still work for these people. That's all you get.",
},
successor={
"I might get called back there. No.",
"You after my hours too?",
"I give you that address, I lose work.",
"Ask whoever signs the checks.",
},
},
}
end)()

local Reactions=(function()
return function(w,rt,call,pos,hit)
local R={}
local cursors={}
local seed=w.rng
local nextReplies={
"I say where, you go straight there.",
"You looking for work all of a sudden?",
"I'm not giving you a street.",
"We'll manage till they fill the job.",
"Do I look like I'm hiring?",
"You'll have to find it yourself.",
"You'd show up before I got back.",
"My friends still work there.",
"I can't tell you which place. I promised.",
"You want directions? Keep walking.",
"I'm keeping that place out of this.",
"They'd know who gave you the address.",
"Who says we need a boss?",
"Try asking the night shift.",
"What would you do if I told you?",
"Ask me once the job's filled.",
}
function R.line(key,owner)
local pool=if key=="successor" then nextReplies else Replies[key]
local group=Voices and Voices[owner]
if group and group[key]then
local id=owner.."/"..key
local n=cursors[id]or 0
cursors[id]=n+1
local step=#pool/4+1
if n%step==0 then return group[key][(math.floor(n/step)+seed)%4+1]end
key=id.."/shared"
end
local index=((cursors[key]or seed)+7)%#pool
cursors[key]=index
return pool[index+1]
end

local preview,held,watch,shot,blow
function R.poll()
if watch and w.t<=watch then
if call("PED::IS_PED_SHOOTING","h->b",rt.me)then shot=w.t+.3 end
if call("PED::IS_PED_PERFORMING_MELEE_ACTION","h->b",rt.me)then blow=w.t+.3 end
end
end
function R.talking(t)
if held then
local elapsed=w.t-held.pausedAt
held.at+=elapsed
if held.untilTime then held.untilTime+=elapsed end
held.pausedAt=nil
end
held=t and t.actor.reaction
if held then held.pausedAt=w.t end
end
function R.clear()
R.talking(nil)
preview,watch,shot,blow=nil
end
function R.minimum(p,personal)
local n=40+math.min(p.grudge or 0,4)*2-4*(p.tier or 0)
if personal then n+=8 end
if p.trait=="Cautious" then n+=8 elseif p.trait=="Bold" then n-=6 end
return n
end
function R.sample(h,a,model,x,y,z)
local now=w.t
local uid=a and a.identity and a.identity.uid
local r=if a then a.reaction else preview
if not r and a and preview and preview.h==h and preview.model==model and now-preview.at<.5 then
r=preview r.uid=uid preview=nil
end
if not r or r.h~=h or r.uid~=uid or(not a and r.model~=model)then
r={h=h,uid=uid,model=model,shock=0,signal=0,at=now}
end
if a then a.reaction=r else preview=r end
if r.next and now<r.next then return r end
r.next=now+.10
if not z then x,y,z=pos(h)end
if not z then return r end
local o=a and a.observation
local hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
local hurt=hit(h,rt.me)
local d=rt.x and(x-rt.x)^2+(y-rt.y)^2+(z-rt.z)^2
local close=d and d<=3.5^2
if close then
local first=not watch or now>watch
watch=now+.4
if first then R.poll()end
end
local fire=close and shot and now<=shot
local swing=close and d<=1.8^2 and blow and now<=blow and a and(a.prone or a.rest or(o and o.hurt))
local fresh=(hurt or(o and o.hurt and not r.seen))and not r.hurt
or(o and o.count and r.count and o.count>r.count)
local loss=type(hp)=="number" and r.hp and hp<r.hp
if type(hp)=="number" then
r.hp=hp
end
if r.hitAt and now-r.hitAt<.3 then
fresh=loss and r.lostHealth
if loss then r.lostHealth=true end
elseif loss then fresh=true end
r.hurt,r.seen=hurt,o and o.hurt
if o then r.count=o.count end
local scared=call("PED::_IS_PED_INTIMIDATED","h->b",h)==true
local fleeing=call("PED::IS_PED_FLEEING","h->b",h)==true
local nearby=call("MISC::IS_BULLET_IN_AREA","v3,f32,b->b",x,y,z,3.5,true)==true
or call("MISC::HAS_BULLET_IMPACTED_IN_AREA","v3,f32,b,b->b",x,y,z,3.5,true,true)==true
local clock=r.pausedAt or now
local decay=.5*math.max(0,clock-math.max(r.at,r.untilTime or 0))
local signal=if scared then 16 elseif fleeing then 6 else 0
local fade=math.min(decay,math.max(0,r.signal-signal))
r.shock=math.max(0,r.shock-(decay-fade))
if signal>r.signal then r.untilTime=clock+20 end
r.signal=math.max(signal,r.signal-fade)
local n,why=0,nil
if fresh then
n,why=40,"Recent hit"
if r.nearAt and now-r.nearAt<.3 then n-=12 end
r.nearAt=nil r.hitAt=now r.lostHealth=loss
elseif((nearby and not r.nearby)or(fire and not r.fire)or(swing and not r.swing))
and now-(r.hitAt or -1)>=.3 and now-(r.nearAt or -1)>=.3 then
n,why=12,if swing then "Close combat" else "Nearby fire"
r.nearAt=now
elseif fleeing and not r.fleeing then n,why=10,"Fleeing"
end
if why then
r.shock=math.min(52,r.shock+n)
r.untilTime=clock+20
r.reason=why r.cueUntil=now+5
end
r.at=clock
r.nearby,r.fleeing,r.fire,r.swing=nearby,fleeing,fire,swing
r.extra=math.ceil(r.shock+r.signal)
r.cue=if now<(r.cueUntil or 0)then r.reason elseif scared then "Intimidated"
elseif fleeing then "Fleeing" else nil
return r
end
function R.press(t)
local a,choice=t.actor,t.sub
t.sub=nil
if choice==4 then return end
if a.pressed then t.prompt=R.line("done")return end
a.pressed=true
local rival=a.identity and a.identity.tier
if rival and t.remembered==choice then
a.cooperation=-8
t.prompt=if choice==1 then "You yelled the same thing last time. I'm still here."
elseif choice==2 then "You offered me that deal before. Pick a new one."
else "Last time you said somebody talked. You still don't have a name."
return
end
if choice==1 then
a.pressure=if rival and t.trait=="Hotheaded" then 3 elseif t.trait=="Bold" then 5 else 13
t.prompt=R.line("demand")
elseif choice==2 then
a.cooperation=if t.trait=="Cautious" then 18 elseif t.trait=="Loyal" then 6 else 11
t.prompt=R.line("appeal")
else
local chance=if rival and t.trait=="Resourceful" then 80
elseif t.trait=="Loyal" or t.trait=="Bold" then 65 else 35
local caught=(t.uid*37+11)%100<chance
a.cooperation=if caught then -10 else 21
t.prompt=R.line(if caught then "callBluff" else "bluff")
end
end
return R
end
end)()

local validLabel=(function()
return function(s)
local i=1
while i<=#s do
local a=string.byte(s,i)
i+=1
if a<128 then continue end
if a<194 or a>244 then return false end
local n=if a<224 then 1 elseif a<240 then 2 else 3
if i+n-1>#s then return false end
local b=string.byte(s,i)
if(a==224 and b<160)or(a==237 and b>=160)or(a==240 and b<144)or(a==244 and b>=144)then return false end
for j=i,i+n-1 do
local c=string.byte(s,j)
if c<128 or c>191 then return false end
end
i+=n
end
return true
end
end)()

local Names=(function()
return function(call,factionLabels)
local out,kind=buffer.create(256),buffer.create(8)
local faction
local generic={
stranger=true,unknown=true,unnamed=true,none=true,null=true,man=true,woman=true,
civilian=true,["local"]=true,ped=true,person=true,pedestrian=true,cop=true,officer=true,
["police officer"]=true,["taxi driver"]=true,["cab driver"]=true,driver=true,
stripper=true,dancer=true,["club dancer"]=true,bartender=true,customer=true,
["unknown person"]=true,["gang member"]=true
}
local function number(n)
return type(n)=="number" and n>0 and n<4294967295
end
local function clean(s)
if type(s)~="string" or#s>48 or s:find('[%c~|_<>\\"]')or not validLabel(s)then return end
s=s:match("^%s*(.-)%s*$")
local key=s:lower()
if factionLabels[key]then faction=faction or factionLabels[key]return end
if#s<2 or generic[key]or s:find("^0[xX]")or s:find("^%d+$")then return end
return s
end
local function label(key)
if not number(key)then return end
local n=call("VISE::_GET_TEXT_LABEL","u32,buf,i32->i32",key,out,256)
if type(n)=="number" and n>0 and n<=48 then return clean(buffer.readstring(out,0,n))end
end
return function(h)
faction=false
local pc=call("PERSCHAR::_GET_PERSCHAR_INDEX_FROM_PED_INDEX","h->h",h)
local info
if type(pc)=="string" and#pc==16 and pc~=string.rep("\0",16)then
local key=call("PERSCHAR::_GET_PERSCHAR_INFO_HASH","h->u32",pc)
if number(key)then info=key end
end
local key=call("PLAYER::GET_DISCOVERABLE_NAME_HASH_AND_TYPE_FOR_ENTITY","h,buf->u32",h,kind)
local name=info and label(call("PERSCHAR::_GET_PERSCHAR_NAME","u32->u32",info))
if not name and number(key)then
name=label(key)or label(call("PLAYER::_GET_DISCOVERABLE_LINKED_NAME_HASH","u32->u32",key))
end
name=name or clean(call("PLAYER::_GET_DISCOVERABLE_NAME_STRING_FOR_ENTITY","h,b->str",h,false))
if not name and(info or number(key))then
name=label(call("ENTITY::_GET_ENTITY_LABEL_HASH","h->u32",h))
end
return name,info,info~=nil or number(key),faction
end
end
end)()

local Rivals=(function()
local function targetTier(j,p)
if not j or not p or not p.uid or p.uid~=j.uid or p.fallen or p.due then return end
local rank=if j.rank=="Boss" then 3 elseif j.rank=="Captain" then 2 else 1
return math.clamp(math.max(rank,p.tier or 0),1,3)
end
local function rivals(call,exists,NPC,rt)
local seen={}
local function armor(h,tier)
local before=call("PED::_GET_PED_TOTAL_ARMOUR","h->f32",h)
if type(before)~="number" or before~=before or before<0 then return false end
local budget=12+10*tier
if before>=budget then return true end -- preserve stronger existing equipment
local count,slots=0,{}
for z=0,5 do
local cap=call("PED::_GET_PED_MAX_ARMOUR_ON_BODY_PART","h,i32->f32",h,z)
if type(cap)=="number" and cap>0 then
local equipped=if before>0 then call("PED::_GET_PED_ARMOUR_ON_BODY_PART","h,i32->f32",h,z)else 0
if type(equipped)=="number" and equipped>=0 and cap>equipped then
count+=1 slots[z]={cap=cap,now=equipped}
end
end
end
if count==0 then return before>0 end
local each=(budget-before)/count
for z,slot in pairs(slots)do
call("PED::_FORCE_SET_PED_ARMOUR_ON_BODY_PART","h,f32,i32,b->",h,math.min(slot.cap,slot.now+each),z,false)
end
local after=call("PED::_GET_PED_TOTAL_ARMOUR","h->f32",h)
return type(after)=="number" and after>0
end
local function prepare(a,hurt,job)
local h,p=a.h,a.identity
if not p or p.fallen or p.due or a.checked==p.uid then return end
local strength=(job and job.active and targetTier(job,p))or p.tier
if not strength or not h or not exists(h)then return end
a.checked=p.uid
if seen[h]then return end
for key in pairs(seen)do if not exists(key)then seen[key]=nil end end
seen[h]=true
if hurt or a.down or a.prone or a.hitActive or a.lastState=="Wounded" or(a.observation and a.observation.hurt)
or h==rt.me or call("PED::IS_PED_INCAPACITATED","h->b",h)~=false
or call("PED::IS_PED_A_PLAYER","h->b",h)~=false or call("PED::IS_PED_HUMAN","h->b",h)~=true then return end
local max=call("PED::GET_PED_MAX_HEALTH","h->i32",h)
local hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
if type(max)~="number" or max<=0 or hp~=max then return end
local tier=math.clamp(strength,1,3)
local accuracy=28+14*tier+(if p.trait=="Bold" then 10 elseif p.trait=="Resourceful" then 5 else 0)
local prior=call("PED::GET_PED_ACCURACY","h->i32",h)
if type(prior)~="number" or prior<accuracy then
call("PED::SET_PED_ACCURACY","h,i32->",h,accuracy)
end
call("PED::SET_PED_COMBAT_ABILITY","h,i32->",h,if tier==1 then 1 else 2)
local goal=max*(1+tier)
if goal>max then
call("PED::SET_PED_MAX_HEALTH","h,i32->",h,goal)
local applied=call("PED::GET_PED_MAX_HEALTH","h->i32",h)
if type(applied)=="number" and applied>max and applied<=goal then
local empty="0x0000000000000000"
call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",h,applied,empty,empty,false,false)
end
end
if not armor(h,tier)then
call("PED::_SET_TOTAL_PED_DAMAGE_MODIFIER","h,f32->",h,1-(.05+.04*tier))
end
call("PED::_SET_STAMINA_DEPLETION_MULTIPLIER","h,f32->",h,1-.1*tier)
call("PED::_SET_STAMINA_RECHARGE_MULTIPLIER","h,f32->",h,1+.1*tier)
local preset=NPC and NPC.LOADOUTS and NPC.LOADOUTS.POLICE_OFFICER
if preset and NPC.give_loadout then pcall(NPC.give_loadout,h,preset)end
end
return prepare,targetTier
end
return rivals
end)()

local Ambient=(function()
local t={}
for hash in([[32EDCFD0174003E8
7059B405E39238C3
ED75B3EE5342637F
37E46824DE0001A9
EFF0471ECD97C00E
5DC67E7F9021223B
5B74B48A9E1ADC1A
FD8BE3600D59CC8B
58F87C69C353258B
B26401E5D74A3EAF
B90BBE4B62D85B92
5CAAD4E2E9561012
7570878593529A5E
769A205C4C5BB6D8
BA0D6ADB776DB4E3
508FB07AF4A65DF1
AB8DF6C27B09EB9B
184CA4D03E5B4CEC
BF7AE364541B5534
A254064956BBA3AB
B1468C275B3AA945
5BC5334BE8395BD4
DFDE93EEE8CD92BF
12DCF71CCF066620
83860F12266B03B3
F727F88F268C2C81
A2E1AAE3FA783892
69BE63292F881387
BE1A87B5EF38F084
96826311FB061B98
18D9C65D3A007740
C0052BC7EC88C1B7
2B0598EE711CD280
37FC1F5F3B522E62
70831D2253DB2CA9
F42F8E7F9018E224
0323EA959DAF6D5C
CDE2077F65E4A194
4554DD7544D4916D
652BA72A355CF8FF
6DE7657E99FE7B11
A734059CD72503F9
702D0B73C40FB133
F4791E219BEC7B3F
E04153C9461BA415
661A40406D56AD27
F469F100A0C99134
BDA922EA28C10A17
CFEB96B30B150631
1DAA0FB76A94FC2C
667AC671EED6C152
C0234446BB032630
F383E91505DB5484
F39D3B1F29BBFC0D
8BC9CD70406E92B4
63919A1B79AC5094
522BD429401B50A5
03A4CC467E25A67B
A2257C8107F48400
09F52475B7518AE5
6F4A92E77592F563
0CEB8A08CC4A588D
571CB5EC54825BA3
72EDCE019BF2582F
54F0EEC696D2072B
66EC502F0BDDFF4B
AA79F347A9714369
CB89FE8D3EFFF135
F219DFE10CD04895
8663B8E201A1154E
F99E6B8A815B692F
AB10E1B5A2C138C2
7DD2769E0DD4BB28
0FEEE7C7C8773CBA
A408011B02B9EB48
BC385C3D47EC9E43
26FC822C3A026846
5BC796E8B41141BF
83FF5A8681AE02E4
37D9CA1E29B9EA0A
84A9F662ACAE3344
A3548FCF514AF533
B50ECC15B661FDE5
CB497456903293DE
5811C7659F82FBAB
C4C9A0A2D621AD8F
BC297A62B8001BAC
73F438FD2ABF94B5
063E0E008CDC82EE
2EDCE3B2640C2E2D
F77E3D519688C722
713815A915DB4A0A
00541A3823676E19
F4F1A9B893D39366
0BA6FE494DC3D7F6
C8A72FCB66182B48
3B629271B16A085E
E5C46BAB542BB8BD
5ACA211F33D16BFC
7C0F1FA24BC1B66A
3276F5C8FE1C1571
D29FC74C66D40506
F8DF3FCDB50FEDCF
D7BAD4E7696DAD03
6955E94595097D7C
E3430BDA152789C3
A8822AE97CDF6E88
121F5C184679ADE1
AAD43D8DF26B46E4
B25C46F675327090
32F1634AE46FB05C
A7B8976C35D998B8
A5EFAA07BC89F857
44D092D60FE987B5
0C612B03BF8BDE40
042B52BF761BDE7F
6EF4793C748A91FE
914AF8E9B6FECCE3
B7994351C2B24C88
344946032DCC4E1F
E13881F55E3F51BC
AC3482C95BD9C551
D8AB84D6E479A62A
6A80C4AF98380786
E71F9664820D1C17
7C560DE7DD8B77C6
734F1CA9F10EB25C
7A6604249727B63F
86F6FD1D6950BF3D
57703B892E19BFB7
91D8F38C82134E06
6711F5ABD530E273
8C57769D1D726E6B
A4A95D087FC214C7
993BEC8441505093
F65CF1AC7DC16C98
85F69C3C3D65AC85
5EB0C3D67A516C3F
E5D48559DA4B2D16
E1CDD04DE0213000
A47DE0E40EE068B9
4C079BC4A2674BAF
7834B50D7FF3A5D5
BBF66301592A7E7B
F5C24662824E1265
AD10AAE9DA5F8EBE
638A89A1F420648D
28E6911AA3EBBD5F
88D6FA86FC219BDF
5A0497EC33AB8534
3433B26537A1CD30
B91AE03110098C9E
C7B77BD15CC17384
964E50D3F75B1144
A93C2854E630F77B
1535286548F31F9B
D13B84FEA300D58A
0A920DF5068CE13E
3D8116729B9EC11D
D224E0DA84676162
E020EF3A1A48776F
F1F759215C74173A
90DF87A8D94DE4BF
51EBB88A92DCC30F
51CFBDC89C6EE592
78C11A9CED47D7E7
3AADD74D44FC12C0
F17A9B5A610B5CB7
8BD726DC6B5E37DC
D610B36A27C02818
5E71AA00C46D8770
A2EFDCFD54060A34
91E16AFB10DB2C21
A0BCABA2EC5AA9CD
4059BDCFE769DB69
041159A5E65ED72E
D226CB5808926DA9
5FD43364630B2B40
465ED9703A1AE839
DA82F898AF0D7473
41D248D4AC22CCBA
B12CAA4501208AF0
B46A7A512AEC747B
22EAC394B6342FA6
CDDD32EE706D9886
A7B3C88937C4FF93
BE87B459DB325423
0ABF9989288B26DF
81E6E48724090CAA
3FAEFA8BBDF70FF1
13BB5F7616899F6D
F8BC61E07CA8A431
2A183FEB65E84A8C
005EECF9D1881384
68C7E4E2F56CE1FC
E3A0F6A3A5986648
885AFD55813398D7
B2E0D4CE7C575834
8722B2CE665EBC7D
6BAFD28370729341
4335FD49DDA5620F
2A46C0F1601B77E7
0EB3DC935D8F5D51
F404154F7CFDECAE
6BF4635CB7E301F1
4E947D8F37C72613
2297EEBB05B27D98
1EC70C8625D4561B
B197486AB760EB5D
F1B508C8730603AF
2D0764B63AE0CB7E
11CE72690BB236BC
D9A837F1D496EC8B
72EAD4A78A790245
A5899E852304550D
4E46D678EEEE7C6B
4E3AFE31326EF34F
435EA93D343CEADF
65A0119E29FDFD3D
47D9A5DFD9A84B30
7B8A22FFC29A1CE8
E4E40736E366D491
05FE32FB3876D61D
710955AFAA454943
7CA631FEDD1F9B70
4F33141A79CA42D0
B5B217768F8F56F3
F591D57CA7291F83
99EA21C3B0BE2844
2C78F1C4056EE13E
80D3186FC1F96441
827FF68130417CB7
DD40EF96D60BEDA7
D9DB513DDD8D9FAB
EA9D25B328B704A2
9422FB1D88E2A39A
4AD5BCB51F5CB232
506F93720E2547A7
0B2A5CF2B5C3D28E
A70452C925BAA5D9
7D88EFD1D9BAE4C3
A99F4B3784DEBDE5
9824348C99DA94E6
872A674D5464C840
1F93A5F275DCAD4F
9DB220E22D48BF05
85021880E875827C
E91FB772340E3BF0
18D8BBD5CD2EBEB3
F6E82ABD22D81EF5
905BF737B7E5595C
58130CFE9073CD8A
34AC974D6DDD663E
71458D0B04B43BE6
41888B07BD8B3031
63A2CEF9521D27BA
2AE01AB3BD591774
5A95686321A9CFF1
E81F045CEE8719B0
C4FD3A3FE2340528
6A70D138131CB953
6DE15B100C56BF74
DA1D25C1A272FAFA
404B3317DA36DB87
3BB7CAE8B80323BC
1A3F9B3A2C2F3A52
C92F3BF3E3366B87
2BCA866CE8670F3E
33306C8F7A86F8F4
99639DB7E96597F0
14025792E77E3CF0
7745FE6AA9B161A9
FC717F8D60EFF427
3E8CA6D9AD8195CB
0D4889A68A1D79FB
B18C7DFA250214B5
359C45C3DC9C9E9C
CD310BA7B5C219B3
AC9A0A25B567AAB7
FB806F134509460B
A2BA3CCB97F41210
483635CCC1296F3E
ACBC61BD43E88850
171BBB1E365E64B6
5398651FC7A6673A
94AF382998D663C9
71AC77A32783D779
A8C8F280C3E37979
9EFD162BA8F1B7BD
6C7F0ABD02029174
27BC7450A8632E33
3586DA97ECCB1157
1855814DDC316D73
EB88A59C0549B401
8F1DD017599745F8
DD02DB0F61E4BB6F
F019A3A9EAB9C7A6
D7BEF0BF9AEDC957
EA66F824B4344F3C
3DEF2922A3D1AF6B
21B70666A2511C22
A6FFE863FF226DFF
033F17DF59F39F96
C344FDF0550B8B3F
B0C91B609AD453A2
3D4B2FC9141785F8
E431F192B66BE61B
2F494440329FBCE4
4E5718C6C3FD5F0A
18D8649A7495B197
13CCF5FA3EF5168C
7A3ED3A074933635
F3084B25783C39DD
F2CA0EC097A58133
685A7BC525C8B5A6
DCF993D2B91EE19D
3C706CFC47F8C451
2C5973B6E4BB3BC7
6B4658BEB7B0C58E
64F175AFDB0E25AD
3CBFCE2AD8D44D7A
2511F824A75AF21E
136CD622E0354348
DC7B96063B7DE949
546CBE12770F487B
DE1D6597D063F900
0EDDAC5BDE4EDD1E
6DE599868D741FCD
42982BAE400EB1F3
385281377A844A28
BF16595F51750238
D18310E50A2F4D74
7FF7023D7D4526D2
BF04FBBF79EBCA44
F6D07DE836D2458B
F7B3837E7A3C51AE
97B7F23250C42101
D4CB29AF7A2C9401
AC4BAF73C30F4990
0E4114F83AB8AB04
838AC83CAF02AAB8
501AD647ECB69ED3
390CD50055AC909D
EF9BB1AE64C02BEA
B6171446A59A68CF
88CAB7C4D35409AE
645A3B4D3E92A13A
57E4F75D5A2B348A
E913EF7DC1E531BA
4ACFECFA3CF153A2
917DED854616C69E
42B4931CBE72B2E3
2150BE95D2792715
727E1C14C82878A3
567A4C8DC191462D
3425175EA74EFAE5
1D63DA0DCFA98A51
5E5E9B0D7F28EAC6
10300286A890FA8A
6DF1310D743EF2AA
787F728A096F4223
BD1DF3B1DC9F99DF
7A9F50487FF0AF05
BD08A3FB1A6619E2
C5774F460C397141
31872DA4CDCD6C0C
0EE8568717E7E3A5
26C09D3DBE732A9C
9E64B8BEF9416991
F445696978A971D6
201823EAD37CAABA
4BBF1503F06488FC
D80E285D1861B2DA
1B71C0464B576133
F3FE56B5CBC3E30F
4150F805EB010711
730BC1ACDBE180FD
1E9CBBACCB64351F
1C257BBFD9239960
630E88BC4361AEE4
3CC27AD79A486C74
50A55E5898CE0814
D39C1D240797ACB9
9A3A5AAAEE35D3E4
09BA59DF13C72376
B54CFC21ABEA6939
8C3E134C5C6799EE
3E2B31C15C7BD04D
CC485E52964117DD
307FDBB5E2D7B09B
8050969BEB47098F
6DB272CD165157FA
91334E6CFC9140CF
462CA4008CE9CB29
42F8BE656D5B90EA
0C336006DF2628F4
34F5B06DCD0200DC
72E5748E3C59FCC6
2EBA96A1A9CA9C32
0FFFDD3E009C810B
AB56D0EF8532666B
DA38B803052ADE88
41E316B4BA5C867B
1048F469DBFDC103
46F6AEB31BF1C3B7
D02DDECB51E0265D
8818463C6FCC6F56
8CFEEB080B4BD49E
F40449ACF1E3BEE4
C6ED32E34FA2199E
40022E97995816F1
FBC6586561543E14
8B01C97D337A33A0
89E2DCBE8C0DADB4
BF0D36F6D7DFAC0E
5937DFEB3631FAB4
1004A37EAECC10A3]]):gmatch("%S+")do t["0X"..hash]=true end
return t
end)()

local People=(function()
local function people(C,S,w,journal,rt,call,exists,dead,pos,hit,closest,modelRole,norm,range,NPC)
local P={poses={}}
journal.rivalIds={}
local memory=Connections(C,S,w,journal.rivalIds)
local harden,targetTier=Rivals(call,exists,NPC,rt)
S.targetTier=targetTier
P.memory=memory
local recent={}
local sitePoseAt
local function rememberPose(h,a,site)
local uid=a.identity.uid
if P.poses[uid]or journal:detail(uid)then return end
if site then
if sitePoseAt==w.t then a.waitPose=uid return end
sitePoseAt=w.t
end
local pose=Figure.capture(call,h,a.owner=="Animal",nil,pos(h))
if not pose then return end
P.poses[uid]=pose
table.insert(recent,uid)
if#recent>96 then P.poses[table.remove(recent,1)]=nil end
end
local transient={}
local identified,observing={},false
P.identified=identified
local faces={}
if type(w.metLooks)=="string" then
for uid,hex in w.metLooks:gmatch("(%d+):(%x+)")do
local id="0X"..hex
if Ambient[id]then
table.insert(faces,{uid=tonumber(uid),model=id})
if#faces==36 then break end
end
end
end
local function metLook(uid,id)
for n,row in ipairs(faces)do
if row.uid==uid then table.remove(faces,n)break end
end
if id then
table.insert(faces,1,{uid=uid,model=id})
if#faces>36 then table.remove(faces)end
end
local fields={}
for n,row in ipairs(faces)do fields[n]=row.uid..":"..row.model:sub(3)end
w.metLooks=if#fields>0 then table.concat(fields,",")else nil
end
journal.personalName=S.personalName
local nativeName=Names(call,S.factionLabels)
local function encounter(h,owner,model)
local name,info,identified,faction=nativeName(h)
if owner=="Civilian" and faction and not name and call("PED::_IS_PED_A_COP","h->b",h)~=true then owner=faction end
local male,x,y
if not name and owner~="Animal" then
male=call("PED::IS_PED_MALE","h->b",h)
if owner=="Civilian" then x,y=pos(h)end
end
local person=S.identity(w,owner,if info and name then 4294967296+info else nil,male,x,y,name)
if owner=="Animal" then person.rig=Species[model]end
local a={h=h,identity=person,owner=owner,model=model,t=w.t}
if name and info then
local hire,site=S.crew.find(w,person.uid)
if hire then
a.identity=hire a.owner=C.player a.crewSite=site
a.post=if site>0 then "Foreman" else "Reserve"
end
end
if name then journal.names[name:lower()]=true a.nativeName=true
elseif owner=="Animal" then person.name=(Species[model]or "Animal").." #"..person.uid
elseif faction then
if identified then a.nameAt=w.t+1 end
elseif identified or model=="0X56B067BC55B53E42" or model=="0X942F5BDE1F19E3B2" then
person.name=if model=="0X56B067BC55B53E42" or model=="0X942F5BDE1F19E3B2" then "Club dancer" else "Stranger"
a.nameAt=w.t+1
end
transient[h]=a
return a
end
function P.namedResident(h,model)
local a=transient[h]
if model and Species[model]=="Dog" then
local name,persistent=nativeName(h)
if persistent then return true end
if not name and a and a.nativeName and a.model==model then name=a.identity.name end
return name~=nil and Figure.species(name)~="Dog"
end
if a and a.nativeName then return true end
local name,persistent,_,label=nativeName(h)
return name~=nil or persistent~=nil,label
end
local pending={}
local tracked,locked,since,expires,nextTime,clean=nil,nil,0,0,0,0
local departing=false
for _,r in ipairs(table.clone(w.links or{}))do
if r.leaveSite then departing=true
elseif((r.harm or 0)>0 or(r.slights or 0)>0)and S.hostile(r.uid)then
local entry=journal:lookup(r.uid)
if entry and entry.owner==C.player and entry.status~="Departed" and entry.status~="Dead" then
local base=w.bases[entry.site]
local p=S.crew.find(w,r.uid)or(base and base.owner==C.player and S.roster(w,entry.site,r.uid))
local report=journal:detail(r.uid)
if not p and base and base.owner==C.player and entry.role=="Member" and entry.status=="Wounded"
and report and report.personal and report.outcome~="Dead" then p=entry end
if p and not(report and report.outcome=="Dead")and memory.disgruntled(p,entry.site,p.look)then departing=true end
end
end
end
local reports=Reports(w,journal,rt,call,pos,hit)
local reactions=Reactions(w,rt,call,pos,hit)
P.talking=reactions.talking
local function react(h,a)
if a.owner==C.player or not w.families[a.owner]then return end
local x,y,z=pos(h)
if z and(x-rt.x)^2+(y-rt.y)^2+(z-rt.z)^2<=18^2 then reactions.sample(h,a,a.model,x,y,z)end
end
P.downed=reports.downed
S.stillHere=function(id)
if S.guard and S.guard.active()==id then return true end
if pending[id]then return true end
if rt.scene then
if rt.scene.uid==id then return true end
for _,p in ipairs(rt.scene.line or{})do if p.uid==id then return true end end
end
if rt.visit then
for _,a in ipairs(rt.visit.actors)do if a.identity and a.identity.uid==id then return true end end
end
for h,a in pairs(transient)do
if a.identity.uid~=id then continue end
if exists(h)and norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))==a.model then return true end
transient[h]=nil
end
for _,a in ipairs(rt.actors or{})do if a.identity and a.identity.uid==id then return true end end
return false
end
function P.reunion(a)
if not a.identity.look and exists(a.h)then
local model=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",a.h))
local spec=modelRole[model]
if spec and spec.owner==a.owner then a.identity.look=model end
end
journal:record({uid=a.identity.uid,name=a.identity.name,owner=a.owner,role=a.post or "Member",
site=0,status="Met",t=math.floor(w.t),reunion=true})
end
rt.deathRole=function(uid)
local row=journal:lookup(uid)
return row and row.role
end
local function record(person,owner,role,site,status,handle)
if status=="Dead" then
if owner==C.player then S.crew.dead(w,person.uid)end
local source=handle and call("PED::GET_PED_SOURCE_OF_DEATH","h->h",handle)
local mine=source~=nil and source~=0 and(source==rt.me or source==rt.car)
if mine and C.groups[owner]and owner~=C.player and owner~="Vacant" and S.loss then S.loss(w,person,owner,site)end
memory.death(person,mine,site)
end
if not journal:record({uid=person.uid,name=person.name,owner=owner,role=role,rig=person.rig,
site=site,status=status,t=math.floor(w.t)})then return end
if not C.groups[owner]then return end
local where=if site>0 then site else nil
local name=S.displayName(person).." of "..C.groups[owner].label
if status=="Dead" then
S.news(w,"Death",(if person.tier then "Your rival " else "")..name.." died."..(if where then " The last known posting was "..C.sites[site].label.."." else ""),where,S.context(person),{person=person})
elseif status=="Wounded" then S.news(w,"Injury",name.." was wounded.",where,nil,{person=person})end
end
local function departures()
if not departing or rt.scene or rt.visit or rt.enc then return end
departing=false
for _,r in ipairs(w.links or{})do
if not r.leaveSite then continue end
if not S.hostile(r.uid)then memory.clearDeparture(r)continue end
departing=true
local site=C.sites[r.leaveSite]
if site and(rt.x-site.x)^2+(rt.y-site.y)^2<range^2 then continue end
local p,i=S.crew.defect(w,r)
if p==nil then continue end
memory.clearDeparture(r)
if p then
local owner=w.bases[i].owner
memory.departed(p,owner)
record(p,owner,"Member",i,"Met")
return
end
end
end
S.onCrew=function(p,i,status)
local released=status=="Released"
if status=="Joined" and not p.guardModel then
for _,a in ipairs(faces)do
if a.uid==p.uid then p.guardModel=a.model metLook(p.uid)break end
end
end
if released then
for _,r in ipairs(w.links or{})do
if r.uid==p.uid then memory.clearDeparture(r)break end
end
end
local role=if i>0 then "Foreman" elseif released then "Former crew" else "Reserve"
for _,a in pairs(transient)do
if a.identity.uid==p.uid then
a.owner=if released then p.originCrew or "Civilian" else C.player
a.identity=p a.post=role a.crewSite=if released then nil else i
end
end
local state=if released then "Departed" elseif i>0 then "Promoted" else "Met"
record(p,C.player,role,i,state)
end
S.onPromotion=function(i,person,role)
memory.post(person,i,role)
if journal.index[person.uid]then record(person,w.bases[i].owner,role,i,"Promoted")end
end
S.onRecruit=function(i,p)
memory.recruit(p,i)
local r=journal:detail(p.uid,true)
r.joined=C.groups[w.bases[i].owner].label
r.outcome="Recruited"
record(p,w.bases[i].owner,"Member",i,"Promoted")
end
S.onDisplaced=function(i)
local b=w.bases[i]
local line={b.head}
for _,p in ipairs(b.vets or{})do table.insert(line,p)end
for k,person in ipairs(line)do
if person.tier and not person.fallen and not pending[person.uid]then
S.displace(w,i,person,b.owner)
end
if journal.index[person.uid]then
record(person,b.owner,if k==1 then S.rank(w,i)else "Member",i,"Departed")
end
end
end
function P.injury(id)
if not pending[id]then return end
local r=journal:detail(id)
return if r and r.outcome=="Incapacitated" then "Incapacitated" else "Wounded"
end
local function watch(a,i)
local id=a.identity.uid
if a.watched==id or a.owner==C.player or a.owner=="Animal" then return end
local x,y,z=pos(a.h)
if not z then return end
local model=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",a.h))
if model=="" then return end
local n=0
for k,v in pairs(pending)do
if v.h==a.h and k~=id then pending[k]=nil else n+=1 end
end
if n>=64 and not pending[id]then return end
a.watched=id
pending[id]={h=a.h,person=a.identity,owner=a.owner,model=model,i=i,x=x,y=y,z=z,role=a.post,
personal=a.lastState=="Wounded" or a.injured~=nil}
end
S.defer=function(i,g)
if not pending[g.uid]then
for _,a in ipairs(rt.actors)do
if a.identity and a.identity.uid==g.uid and exists(a.h)and dead(a.h)==false then
watch(a,i)break
end
end
end
if not pending[g.uid]then
local b,p=w.bases[i],C.sites[i]
pending[g.uid]={person=S.roster(w,i,g.uid)or S.identity(w,b.owner,g.uid),
owner=b.owner,model=g.look,i=i,x=p.x,y=p.y,z=p.z,personal=g.personal==true}
end
return true
end
function P.outcomes()
for id,v in pairs(pending)do
local h,i=v.h,v.i
if h and exists(h)then
if norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))~=v.model then
pending[id]=nil continue
end
local killed=dead(h)
if killed then
pending[id]=nil
record(v.person,v.owner,v.role or "Member",i or 0,"Dead",h)
journal:detail(id,true).outcome="Dead"
if i and w.bases[i].owner==v.owner then
if w.bases[i].head.uid==id then S.successor(w,i,id)else S.replace(w,i,id)end
end
continue
end
if killed~=false then continue end
local a=transient[h]
if a and a.identity.uid==id and a.proneAt and a.postureAt~=w.t then
reports.observe(h,a,false,false)
end
local x,y,z=pos(h)
if not z then continue end
v.x,v.y,v.z=x,y,z
else v.h=nil end
if(v.x-rt.x)^2+(v.y-rt.y)^2+(v.z-rt.z)^2<range^2 then continue end
if i and w.claim and w.claim.site==i then continue end
pending[id]=nil
if v.owner=="Civilian" then S.localSurvivor(w,v.person,v.x,v.y,v.model)
elseif v.owner==C.player then continue
elseif not i then
local branch=S.streetSurvivor(w,v.owner,v.person,v.model,v.x,v.y,true)
if h and transient[h]then transient[h].branch=branch end
else S.remember(w,i,id,v.model,if w.bases[i].owner~=v.owner then v else nil,v.personal)end
end
end
local function discontent(a,i)
if a.owner~=C.player then return end
local model=a.model or norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",a.h))
if memory.disgruntled(a.identity,a.crewSite or i,if model~="" then model else nil)then
departing=true
rt.dirtyAt=math.min(rt.dirtyAt or math.huge,w.t+1)
end
end
local exchange
local function sampleWarning(h)
if not h or h==rt.me or not exists(h)or call("ENTITY::IS_ENTITY_A_PED","h->b",h)~=true
or call("PED::IS_PED_HUMAN","h->b",h)~=true then exchange=nil return end
local line=call("AUDIO::_GET_PLAYING_SPEECH_CONTEXT","h->u32",rt.me)
local threat=call("PED::IS_PED_RESPONDING_TO_THREAT","h->b",h)
if type(line)~="number" or type(threat)~="boolean" then exchange=nil return end
local e=exchange
if not e or e.h~=h then exchange={h=h,line=line,threat=threat}return end
if line~=0 and line~=e.line then e.said=w.t end
if e.said and(w.t-e.said>1 or call("PED::_GET_IS_PED_SAYING_HELLO_TO_PED","h,h->b",rt.me,h)
or call("PED::_GET_IS_PED_SAYING_HELLO_TO_PED","h,h->b",h,rt.me))then e.said=nil end
if threat and not e.threat and e.said then
e.said=nil
if call("PED::IS_PED_IN_COMBAT","h,h->b",h,rt.me)==false
and call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",rt.me,h,true,false)==true
and not hit(h,rt.me)then e.at=w.t end
end
e.line,e.threat=line,threat
end
local function warned(h)
return exchange and exchange.h==h and exchange.at and w.t-exchange.at<=.6
end
local function negative(h)
return call("PED::_GET_IS_PED_INSULTING_PED","h,h->b",h,rt.me)==true or warned(h)
end
local function verbal(a,i,active)
local warning=active and warned(a.h)
if active and(not a.lastInsult or w.t-a.lastInsult>3.5)
and not(a.slightAt and(warning or a.warnedLast)and w.t-a.slightAt<1.25)then
a.slightAt=w.t a.warnedLast=warning
memory.offend(a.identity,i,warning)
discontent(a,i)
rt.dirtyAt=math.min(rt.dirtyAt or math.huge,w.t+1)
end
a.lastInsult=if active then w.t else nil
end
local function resentment(a,i,hurt)
if not hurt then a.hitActive=nil return end
local hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",a.h)
local count=a.observation and a.observation.count
local more=(hp and a.hitHP and hp<a.hitHP)or(count and a.hitCount and count>a.hitCount)
if not a.hitActive or more then
local by=call("ENTITY::GET_LAST_ENTITY_TO_DAMAGE_ENTITY","h->h",a.h)
local personal=by==rt.me or(rt.car and by==rt.car)
local unknown=not by or by==0 or by==string.rep("\0",16)
if(personal or(unknown and not a.hitActive))and(not a.hitAt or w.t-a.hitAt>=.15)then
memory.hurt(a.identity,i)
if a.spared then a.spared=nil a.watched=nil end
discontent(a,i)
a.hitAt=w.t
end
end
a.hitActive=true a.hitHP=hp a.hitCount=count
end
local function observe(a,i,role,killed,hurt)
if not a.identity then return end
if not killed and not hurt and not a.fought and a.owner~=C.player and w.t>=(a.checkFight or 0)then
a.checkFight=w.t+.5
if hit(rt.me,a.h)or call("PED::IS_PED_IN_COMBAT","h,h->b",a.h,rt.me)==true then
a.fought=true
memory.fight(a.identity,if a.street then 0 else i)
end
end
a.post=role
if killed==false and a.owner~=C.player then
local j=w.job
local target=j and j.active and j.site==i and j.owner==a.owner and j.uid==a.identity.uid
if target or a.identity.tier then harden(a,hurt,target and j)end
end
if killed then pending[a.identity.uid]=nil end
if not a.lastState and not hurt and not killed then
local prior=journal:detail(a.identity.uid)
if prior and(prior.outcome=="Incapacitated" or prior.outcome=="Wounded")then
journal:detail(a.identity.uid,true).outcome="Returned"
end
end
reports.observe(a.h,a,killed,hurt)
if not killed then
if a.h==tracked or a.lastInsult then verbal(a,if a.street then 0 else i,negative(a.h))end
resentment(a,if a.street then 0 else i,hurt)
react(a.h,a)
end
local state=if killed then "Dead" elseif hurt then "Wounded" else "Seen"
if state=="Seen" then
if a.lastState and(a.lastState~="Seen" or a.waitPose~=a.identity.uid or sitePoseAt==w.t)then return end
local x,y,z=pos(a.h)
if not z or(x-rt.x)^2+(y-rt.y)^2+(z-rt.z)^2>60^2 then return end
a.waitPose=nil
rememberPose(a.h,a,not a.street)
end
if state==a.lastState then return end
a.lastState=state
record(a.identity,a.owner,role,i,state,a.h)
end
function P.search(a,killed,damaged,j)
transient[a.h]=nil
local hurt=not killed and(damaged or call("PED::IS_PED_INCAPACITATED","h->b",a.h)==true)
if a.huntLead and not killed then harden(a,hurt,j)end
if killed or hurt then
local state=if killed then "Dead" else "Wounded"
if state~=a.lastState then
a.lastState=state
record(a.identity,a.owner,a.post,0,state,a.h)
end
end
if a.lastState~="Dead" or not a.logged then reports.observe(a.h,a,killed,hurt)end
if killed then a.logged=true end
end
function P.guard(a,killed)
transient[a.h]=nil
if killed then
observe(a,0,"Bodyguard",true,hit(a.h,rt.me)or hit(a.h,rt.car))
rt.dirtyAt=w.t
else
rememberPose(a.h,a)
end
end
local function casting(h)
local model=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))
local woman=C.womanModel(model)
return not woman and call("PED::IS_PED_MALE","h->b",h)~=false,woman
end
local function fresh(h,owner,male,woman)
if male==nil then male,woman=casting(h)end
local person=S.identity(w,owner,nil,male)
if woman then person.look=norm(woman)end
return person
end
function P.site(s,p,killed,mine)
local seen=transient[p.h]
if s.battle and seen and not p.identity and p.role=="guard" and seen.owner==p.owner
and seen.model==norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",p.h))then
p.identity=seen.identity
end
transient[p.h]=nil
local i=s.i
local b=w.bases[i]
if p.staff then
if not p.identity then
p.identity=fresh(p.h,p.owner)
p.post="Member"
end
if not mine and not p.lastState and not hit(rt.me,p.h)and not(p.h==tracked and negative(p.h))
and not call("PED::_GET_IS_PED_SAYING_HELLO_TO_PED","h,h->b",rt.me,p.h)then return end
end
if p.role=="head" then p.identity=b.head
elseif not p.identity then
if p.role=="raider" then p.identity=fresh(p.h,p.owner)
elseif rt.focus or b.head.due or killed or mine or(p.h==tracked and negative(p.h))or(w.claim and w.claim.site==i)then
if not s.line then s.line=S.line(w,i)end
local first=1
if s.guardModel and s.line[1]==s.returningGuard and not w.claim
and(p.resident or norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",p.h))~=norm(s.guardModel))then
first=2
end
local male,woman=casting(p.h)
local index
for k=first,#s.line do
if C.isWoman(s.line[k])~=male then index=k break end
end
p.identity=if index then table.remove(s.line,index)else fresh(p.h,p.owner,male,woman)
end
end
if not p.identity then return end
if p.arrived and p.post=="Raider" then
local report=pending[p.identity.uid]
if report then report.i=i report.role="Member" end
p.lastState=nil
end
local role=if p.role=="head" then S.rank(w,i)
elseif p.role=="raider" then "Raider" else "Member"
observe(p,i,role,killed,mine)
if mine and killed==false then watch(p,if role=="Raider" then nil else i)end
if role=="Member" and not killed and p.lastState and not p.known and not(p.staff and p.owner==C.player)then
S.contact(w,i,p.identity)
p.known=true
end
if killed and p.role~="head" and p.role~="raider" then S.replace(w,i,p.identity.uid)end
end
function P.detach(a)
if not a or not a.identity or a.lastState=="Dead" or not exists(a.h)or dead(a.h)~=false then return end
local model=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",a.h))
if model=="" or(a.model and norm(a.model)~=model)then return end
if a.lastState or identified[a.h]==a.identity.uid then
a.model=model a.t=w.t a.awaiting=nil
transient[a.h]=a
end
end
function P.familiar(h,model)
local a=transient[h]
return a and a.model==model
end
function P.street(e,a,lead)
if not exists(a.h)then return end
a.street=true
transient[a.h]=nil
local b=w.bases[e.site]
local role=if a.civilian then "Civilian" else "Member"
if lead then
if e.kind=="Defection" and a.identity then role="Defector"
elseif e.person==b.head.uid then a.identity=b.head role=S.rank(w,e.site)
else a.identity=S.roster(w,e.site,e.person)if not a.identity then return end end
a.owner=e.owner
elseif e.quiet and e.friend and e.friend>0 then
a.identity=S.roster(w,e.site,e.friend)
if not a.identity then return end
a.owner=e.owner
elseif not a.identity then
a.owner=if a.other then e.rival else e.owner
a.identity=fresh(a.h,a.owner)
end
local gone=dead(a.h)
local hurt=hit(a.h,rt.me)or hit(a.h,rt.car)
a.awaiting=e.pendingDiscovery and not e.approached
if a.awaiting and not gone and not hurt and not hit(rt.me,a.h)and a.h~=locked
and identified[a.h]~=a.identity.uid then return end
observe(a,if lead then e.site else 0,role,gone,hurt)
if hurt and gone==false then watch(a,if a.owner==b.owner then e.site else nil)end
if not lead and a.owner==b.owner and a.lastState then
if gone then
if not a.removed then S.replace(w,e.site,a.identity.uid)a.removed=true end
elseif not a.known then
S.contact(w,e.site,a.identity)
a.known=true
end
end
end

local target=buffer.create(16)
local function managed(h)
if rt.guard and rt.guard.h==h then return true end
if rt.scene and rt.scene.roster[h]then return true end
if rt.enc and(rt.enc.h==h or rt.enc.peer==h)then return true end
if rt.visit then for _,a in ipairs(rt.visit.actors)do if a.h==h then return true end end end
return false
end
local function affiliation(h,id)
local a=rt.outside and rt.outside[h]
if a and a.model==id then return a end
a=transient[h]
return if a and a.model==id then a else modelRole[id]
end
function P.raidOwner(h,id)
if managed(h)then return end
local a=affiliation(h,id)
if a and(a.nativeName or a.crewSite)then return end
local name,persistent,_,label=nativeName(h)
if name or persistent then return end
return if a and a.owner~="Civilian" then a.owner else label
end
local protectAt,turn,offset=0,0,0
local zero=string.rep("\0",16)
local playerWatch={}
local suspect,shot,shotUntil
local function liveCrew(r)
local h=r.h
return not r.down and not r.killed and r.owner==C.player and exists(h)and dead(h)==false
and r.model and r.model~="" and norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))==norm(r.model)
and(not rt.outside or rt.outside[h]~=r or
(r.transferred and r.group and call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)==r.scripted))
end
local function damage(r,h)
local by=call("ENTITY::GET_LAST_ENTITY_TO_DAMAGE_ENTITY","h->h",h)
local hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
local new=r.watchPed==h and(by~=r.watchBy
or(type(hp)=="number" and type(r.watchHP)=="number" and hp<r.watchHP))
r.watchPed,r.watchBy,r.watchHP=h,by,hp
if new and by and by~=zero and by~=rt.me and by~=h and hit(h,by)then return by end
end
local function attacking(h,v)
return v and(call("PED::IS_PED_IN_COMBAT","h,h->b",h,v)==true
or call("PED::_IS_PED_TARGETTING_ENTITY","h,h,b->b",h,v,false)==true)
end
local function follow(r)
call("PED::_SET_ENABLE_BUDDY_MODE","h,b->",r.h,true)
r.guardFight=nil r.against=nil r.nextTask=nil r.protecting=nil
end
local function stopFlight(r)
if w.t<(r.flightAt or 0)or r.needsAid or r.prone or r.ride or r.aidCheck
or call("PED::IS_PED_FLEEING","h->b",r.h)~=true
or call("PED::IS_PED_INCAPACITATED","h->b",r.h)~=false
or call("PED::IS_PED_RAGDOLL","h->b",r.h)==true or call("TASK::IS_PED_IN_WRITHE","h->b",r.h)==true
or call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",r.h,true,false,false)==true then return end
r.flightAt=w.t+2
call("TASK::CLEAR_PED_TASKS","h,b->",r.h,true)
r.against=nil r.nextTask=nil r.supportAt=nil
return true
end
local function guardOrder(r,h,engage)
if not r.guardFight then call("PED::_SET_ENABLE_BUDDY_MODE","h,b->",r.h,false)end
stopFlight(r)
engage(r,h)
if r.against==h then r.guardFight=h else follow(r)end
end
function P.protect(s,engage,visitor)
if w.t<protectAt or(not rt.guard and(not s or s.owner~=C.player))then return end
protectAt=w.t+.25
if s then s.watchVisitor=nil end
local members,team={},{}
local function add(r)
if r and r.owner==C.player and not r.down and r.h~=rt.me and not team[r.h]then
team[r.h]=r
table.insert(members,r)
end
end
if s and s.owner==C.player then
for _,r in ipairs(rt.actors)do if s.roster[r.h]==r then add(r)end end
for _,r in pairs(rt.outside or{})do if r.site==s.i then add(r)end end
for _,r in pairs(s.dogs or{})do add(r)end
end
local n=#members
add(rt.guard)
local battle=s and s.owner==C.player and s.battle
local previous=battle and s.intruders
if battle then s.intruders={}end
if#members==0 then return end
turn+=1
local body=rt.guard and liveCrew(rt.guard)and rt.guard.h
local queue,seen,fresh={},{},{}
local function offer(h,victim)
if not h or h==zero or h==rt.me or h==rt.car or team[h]or(s and s.hold and s.hold[h])then return end
if victim then fresh[h]=victim end
if not seen[h]then seen[h]=true table.insert(queue,h)end
end
local function watch(r,h)
offer(damage(r,h),h)
if r.station then return end
offer(call("PED::GET_CURRENT_TARGET_FOR_PED","h->h",h))
offer(call("PED::GET_MELEE_TARGET_FOR_PED","h->h",h))
if r.against and w.t<(r.defenseUntil or 0)then offer(r.against)end
end
offer(damage(playerWatch,rt.me),rt.me)
offer(call("PED::GET_MELEE_TARGET_FOR_PED","h->h",rt.me))
offer(call("PED::GET_CURRENT_TARGET_FOR_PED","h->h",rt.me))
if body then
watch(rt.guard,body)
local former=rt.guard.guardFight
if former and not rt.guard.ride and exists(former)and dead(former)==false then
if stopFlight(rt.guard)then guardOrder(rt.guard,former,engage)end
offer(former)
elseif not former and not rt.car and stopFlight(rt.guard)then
follow(rt.guard)
end
end
if shot and w.t<=shotUntil then offer(shot)else shot=nil end
if body and s then
for _,actor in ipairs(rt.actors)do
if not actor.down and not actor.prone and actor.owner~=C.player then offer(actor.h)end
end
end
local witness
for k=1,math.min(n,3)do
local r=members[1+(math.floor((turn-1)/2)+k-1)%n]
if liveCrew(r)then
witness=witness or r.h
watch(r,r.h)
end
end
offer(suspect)suspect=nil
offer(visitor)offer(tracked)
if battle then
for _,h in ipairs(s.flank or{})do offer(h)end
s.flank=nil
for h in pairs(previous or{})do offer(h)end
end
local x,y,z=rt.x,rt.y,rt.z
if turn%2==0 and(witness or body)then x,y,z=pos(witness or body)end
if z then
local list=rt.candidates and rt.candidates(x,y,z,16)
if list and#list>0 then
local count=math.min(6,#list)
for k=1,count do offer(list[(offset+k-1)%#list+1])end
offset=(offset+count)%#list
else offer(closest(x,y,z,24))end
local angle=turn*2.399963
offer(closest(x+17*math.cos(angle),y+17*math.sin(angle),z,11))
end
local function friend(v)
return v and(v==rt.me or v==rt.car or(team[v]and liveCrew(team[v])))
end
local function victim(h)
if fresh[h]then return fresh[h]end
local melee=call("PED::GET_MELEE_TARGET_FOR_PED","h->h",h)
if melee and melee~=zero then return if friend(melee)then melee else nil end
local aim=call("PED::GET_CURRENT_TARGET_FOR_PED","h->h",h)
if aim and aim~=zero then
if friend(aim)and(attacking(h,aim)or call("PED::IS_PED_SHOOTING","h->b",h)==true
or call("PED::IS_PED_IN_MELEE_COMBAT","h->b",h)==true)then return aim end
return
end
if attacking(h,rt.me)then return rt.me end
if attacking(h,body)then return body end
if attacking(h,witness)then return witness end
end
local function respond(h,v,u,b,q,guardOnly)
for _,r in ipairs(members)do
if guardOnly and r~=rt.guard then continue end
if r.station and not v and h~=shot then continue end
if battle and s.roster[r.h]==r and(s.roster[h]or s.intruders[h])then continue end
if r.prone or r.needsAid or r.aidCheck or r.intruder or r.ride
or(w.t<(r.nextTask or 0)and(r.against==h or not v or(r.protecting and r.h~=v
and exists(r.against)and dead(r.against)==false)))
or w.t<(r.supportAt or 0)or not liveCrew(r)then continue end
local ax,ay,az=pos(r.h)
local limit=if r==rt.guard and h==shot then 55 elseif v then 38 else 24
if not az or(u-ax)^2+(b-ay)^2+(q-az)^2>limit^2
or call("PED::IS_PED_INCAPACITATED","h->b",r.h)~=false
or call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",r.h,h,true,false)~=true then continue end
r.supportAt=w.t+1
if r.dog then r.defenseUntil=w.t+3 continue end
r.protecting=v~=nil
if s and s.roster[r.h]==r then r.intruder=h
elseif r==rt.guard and engage then guardOrder(r,h,engage)
elseif engage then engage(r,h)end
end
end
local rivals={}
local count=0
for _,h in ipairs(queue)do
if not exists(h)or call("ENTITY::IS_ENTITY_A_PED","h->b",h)~=true
or call("PED::IS_PED_HUMAN","h->b",h)~=true or dead(h)~=false then continue end
local id=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))
local a=s and s.roster[h]
local ownActor=a and not a.resident and not a.down and(not a.model or norm(a.model)==id)
local peaceful
if rt.visit then
for _,actor in ipairs(rt.visit.actors)do
if actor.h~=h then continue end
a=actor
ownActor=not actor.resident and not actor.down
peaceful=rt.visit.e.quiet or actor.kind=="contact" or actor.peaceful
break
end
end
a=a or affiliation(h,id)
if id=="" or(a and(a.owner==C.player or a.nativeName
or(a.identity and S.peaceful and S.peaceful(a.identity.uid))))then continue end
local u,b,q=pos(h)
if not q or(s and s.bind and s.bind(h,id,u,b,q))then continue end
if(s and s.roster[h]and s.roster[h].owner==C.player)
or(not ownActor and call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=false)
or call("PED::IS_PED_A_PLAYER","h->b",h)~=false or call("PED::_IS_PED_A_COP","h->b",h)~=false
or call("PED::IS_PED_INCAPACITATED","h->b",h)~=false
or call("PED::GET_PED_RELATIONSHIP_GROUP_HASH","h->u32",h)==0x4FC29B0A then continue end
local name,persistent,_,label=nativeName(h)
if name or persistent then continue end
local owner=if a and w.families[a.owner]then a.owner else label
local rival=owner and owner~=C.player and w.families[owner]and S.relation(w,C.player,owner)<0
local v=victim(h)
if battle and not s.roster[h]then
local c=s.center
if v and rival and not peaceful and not(rt.outside and rt.outside[h])
and(u-c.x)^2+(b-c.y)^2<=62^2 and math.abs(q-c.z)<=12 and count<6 then
local r=previous and previous[h]
if not r or r.owner~=owner or r.model~=id then r={h=h,owner=owner,model=id}end
r.untilTime=w.t+.45 r.victim=v
s.intruders[h]=r
count+=1
elseif not v then
if h==shot and rival and not peaceful and body then
respond(h,nil,u,b,q,true)
end
continue
end
end
if v then respond(h,v,u,b,q)continue end
if peaceful then continue end
if rival then
if h==shot then respond(h,nil,u,b,q)else table.insert(rivals,{h,u,b,q})end
end
end
for _,o in ipairs(rivals)do respond(o[1],nil,o[2],o[3],o[4])end
end
function P.defend(s,h,engage)
if h then s.watchVisitor=h end
P.protect(s,engage,s.watchVisitor)
if s.owner==C.player then return end
if not h or h==rt.me or managed(h)or not exists(h)then return end
local id=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))
local a=affiliation(h,id)
if id=="" or(a and(a.nativeName or a.owner==s.owner or not w.families[a.owner]))then return end
local x,y,z=pos(h)
local c=s.center
if not z or(x-c.x)^2+(y-c.y)^2+(z-c.z)^2>40^2 then return end
if s.bind and s.bind(h,id,x,y,z)then return end
if dead(h)~=false or call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=false
or call("PED::IS_PED_A_PLAYER","h->b",h)~=false or call("PED::_IS_PED_A_COP","h->b",h)~=false
or call("PED::IS_PED_HUMAN","h->b",h)~=true or call("PED::IS_PED_INCAPACITATED","h->b",h)~=false then return end
local name,persistent,_,label=nativeName(h)
local owner=if a then a.owner else label
if name or persistent or not owner or owner==s.owner or not w.families[owner]or S.relation(w,s.owner,owner)>=0 then return end
for _,r in ipairs(rt.actors)do
if r.owner~=s.owner or r.down or r.intruder or w.t<(r.nextTask or 0)or not exists(r.h)then continue end
if r.resident and not r.staff and call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",r.h)~=false then continue end
if s.owner~=C.player and call("PED::IS_PED_IN_COMBAT","h,h->b",r.h,rt.me)then continue end
local u,v,q=pos(r.h)
if q and(u-x)^2+(v-y)^2+(q-z)^2<=24^2 and call("PED::IS_PED_INCAPACITATED","h->b",r.h)==false
and call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",r.h,h,true,false)==true then
r.intruder=h
end
end
end
local function check(h,held)
if w.features and not S.enabled(w,"ambient")then return end
if not h or h==rt.me or managed(h)or not exists(h)then return end
if not call("ENTITY::IS_ENTITY_A_PED","h->b",h)or call("PED::IS_PED_A_PLAYER","h->b",h)then return end
local human=call("PED::IS_PED_HUMAN","h->b",h)
if type(human)~="boolean" then return end
local hurt=hit(h,rt.me)or hit(h,rt.car)
local hello=human and(call("PED::_GET_IS_PED_SAYING_HELLO_TO_PED","h,h->b",h,rt.me)
or call("PED::_GET_IS_PED_SAYING_HELLO_TO_PED","h,h->b",rt.me,h))
local fought=human and(hit(rt.me,h)or call("PED::IS_PED_IN_COMBAT","h,h->b",h,rt.me)==true)
if fought then suspect=h end
local insult=human and negative(h)
local hostile=fought or insult
local met=hello or hostile
local a=transient[h]
if not a then
for _,v in pairs(pending)do if v.h==h then return end end
end
if not a and not hurt and not met and not held then return end
local id=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))
if id=="" then return end
local s=rt.scene
if s and s.bind and(human or Species[id]=="Dog")then
local resident=s.bind(h,id,pos(h))
if human and resident then
P.site(s,resident,dead(h),hurt)
return
end
end
if a and id~=a.model then transient[h]=nil a=nil end
local killed=dead(h)
if not a then
if not hurt and not met and(not held or killed~=false or
call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",rt.me,h,true,false)~=true)then return end
local spec=affiliation(h,id)
local owner=if not human then "Animal" elseif spec then spec.owner else "Civilian"
a=encounter(h,owner,id)
if not human and killed==false and held and rt.localNews and
call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",rt.me,h,true,false)==true then
rt.localNews.sighting(id,pos(h))
end
if a.owner=="Civilian" and call("PED::_IS_PED_A_COP","h->b",h)==true then
a.post="Police officer"
end
elseif a.nameAt and w.t>=a.nameAt then
local name=nativeName(h)
if name then
a.identity.name=name a.nativeName=true a.nameAt=nil
if a.lastState then record(a.identity,a.owner,a.post or(if a.owner=="Civilian" then "Local" else "Member"),0,a.lastState)end
else a.nameAt=w.t+5 end
end
if s and(not s.battle or s.owner==C.player)and w.families[a.owner]and a.owner~=s.owner then s.visitor=h end
a.t=w.t
reports.observe(h,a,killed,hurt)
if human and killed==false then
verbal(a,0,insult)
resentment(a,0,hurt)
end
if human and not killed and(hurt or held or a.observation)then react(h,a)end
if human and hurt and killed==false and not a.injured then
a.injured=w.t watch(a)
elseif fought and not killed and not a.fought then
a.fought=true
memory.fight(a.identity,0)
end
if killed and a.injured then
pending[a.identity.uid]=nil
S.forgetLocal(w,a.identity.uid)
if a.branch then S.replace(w,a.branch,a.identity.uid)end
a.injured=nil
end
local status=if killed then "Dead" elseif hurt or a.injured then "Wounded" elseif a.owner=="Civilian" and hostile then "Seen" elseif met then "Met" else a.lastState or "Seen"
if status~=a.lastState and a.lastState~="Dead" then
a.lastState=status
if a.owner=="Civilian" and not a.nativeName and not a.post and Ambient[id]then
if status=="Met" then metLook(a.identity.uid,id)
elseif status=="Dead" and#faces>0 then metLook(a.identity.uid)end
end
if status=="Met" or status=="Seen" then rememberPose(h,a)end
record(a.identity,a.owner,if not human then "Wildlife" elseif a.crewSite then a.post elseif a.owner=="Civilian" then a.post or "Local" else "Member",a.crewSite or 0,status,h)
if killed and a.crewSite and a.crewSite>0 and w.bases[a.crewSite].owner==C.player then
S.successor(w,a.crewSite,a.identity.uid)
end
end
end
function P.defeat(me)
local h=call("PED::GET_PED_SOURCE_OF_DEATH","h->h",me)
if h==me or not exists(h)or dead(h)~=false or call("ENTITY::IS_ENTITY_A_PED","h->b",h)~=true
or call("PED::IS_PED_HUMAN","h->b",h)~=true or call("PED::_IS_PED_A_COP","h->b",h)==true
or call("PED::IS_PED_A_PLAYER","h->b",h)==true then return end
local model=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))
if model=="" then return end
local s=rt.scene
local a=s and s.roster[h]
local scene=a and s.i
if a and not a.identity then P.site(s,a,false,false)end
if not a and rt.visit then
for _,row in ipairs(rt.visit.actors)do if row.h==h then a=row break end end
end
if not a and rt.enc then
a=if rt.enc.h==h then rt.enc elseif rt.enc.peer==h then rt.enc.contact else nil
end
local job=if a and not scene then w.event else nil
a=a or transient[h]
if not a then
local spec=rt.outside and rt.outside[h]
if not spec or spec.model~=model then spec=modelRole[model]end
if not spec or spec.owner==C.player or P.namedResident(h)then return end
a=encounter(h,spec.owner,model)
end
local owner=a.owner
if owner==C.player or not w.families[owner]or a.lastState=="Dead"
or(a.model and norm(a.model)~=model)then return end
local i=scene or(job and job.site)or a.branch
if not i or w.bases[i].owner~=owner then i=S.home(w,owner,rt.x,rt.y)end
if not i then return end
local b=w.bases[i]
local p=a.identity or fresh(h,owner)
if p.fallen then return end
local role=if p.uid==b.head.uid then S.rank(w,i)else "Member"
pending[p.uid]=nil
record(p,owner,role,i,"Met")
return S.victory(w,i,p,model,scene)
end
local aimed,untilTime
function P.sampleTarget()
reactions.poll()
buffer.fill(target,0,0)
if call("PLAYER::GET_ENTITY_PLAYER_IS_FREE_AIMING_AT","i32,buf->b",0,target)then
aimed=buffer.readstring(target,0,16)untilTime=w.t+.25
elseif aimed and w.t>untilTime then aimed=nil end
if rt.guard or(rt.scene and rt.scene.owner==C.player)then
local firing=call("PED::IS_PED_SHOOTING","h->b",rt.me)==true
local chosen=if firing then call("PED::GET_CURRENT_TARGET_FOR_PED","h->h",rt.me)else nil
if not chosen or chosen==zero then chosen=aimed end
if chosen and chosen~=rt.me and exists(chosen)and(firing or hit(chosen,rt.me))then
shot=chosen shotUntil=w.t+1.5
end
end
local h=aimed or locked or rt.focus
if not h or h==rt.me or not exists(h)or not hit(h,rt.me)then return end
if not managed(h)then check(h,false)return end
local function observeTarget(a)
if not a or not a.identity or a.down then return end
if a.model and norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))~=norm(a.model)then return end
reports.observe(h,a,dead(h),true)
react(h,a)
end
if rt.guard and rt.guard.h==h then observeTarget(rt.guard)return end
for _,a in ipairs(rt.actors)do if a.h==h then observeTarget(a)return end end
if rt.visit then for _,a in ipairs(rt.visit.actors)do if a.h==h then observeTarget(a)return end end end
if rt.enc then observeTarget(if rt.enc.h==h then rt.enc else rt.enc.contact)end
end
local lastSignal
local function traceInteraction(h)
if not h or not exists(h)then lastSignal=nil return end
local speech=call("AUDIO::_GET_PLAYING_SPEECH_CONTEXT","h->u32",rt.me)
if type(speech)~="number" then return end
local bad=negative(h)
if speech==0 and not bad then lastSignal=nil return end
local msg=string.format("Interaction / line %08X / negative %s / greeting %s / threat %s",
speech,tostring(bad),tostring(call("PED::_GET_IS_PED_SAYING_HELLO_TO_PED","h,h->b",h,rt.me)==true),
tostring(call("PED::IS_PED_RESPONDING_TO_THREAT","h->b",h)==true))
if msg~=lastSignal then journal.log(msg)lastSignal=msg end
end
function P.scan(optical)
buffer.fill(target,0,0)
local active=call("PLAYER::GET_PLAYER_INTERACTION_TARGET_ENTITY","i32,buf,b,b->b",0,target,false,false)
P.opticalTarget=if optical then(if active then buffer.readstring(target,0,16)else aimed)else nil
local h=if active and not optical then buffer.readstring(target,0,16)else nil
if locked~=h then since=w.t locked=h exchange=nil end
if locked then
tracked=locked
expires=w.t+2
elseif w.t>expires then tracked=nil end
if w.t<nextTime then return end
nextTime=w.t+.25
sampleWarning(locked)
local guard=rt.guard
if guard and exists(guard.h)and dead(guard.h)==false and guard.identity and
norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",guard.h))==norm(guard.model)then
local foe=guard.guardFight
if foe then
local x,y,z=pos(guard.h)
if not exists(foe)or dead(foe)~=false or guard.needsAid
or(z and(rt.x-x)^2+(rt.y-y)^2+(rt.z-z)^2>55^2)
or(w.t>=(guard.nextTask or 0)and not attacking(guard.h,foe))then follow(guard)end
end
local hurt=hit(guard.h,rt.me)or hit(guard.h,rt.car)
if hurt or tracked==guard.h then
verbal(guard,0,negative(guard.h))
resentment(guard,0,hurt)
end
end
if w.options.diagnostics then traceInteraction(tracked)end
check(tracked,locked~=nil and w.t-since>=.5)
h=closest(rt.x,rt.y,rt.z,10)
if h~=tracked then check(h,false)end
P.outcomes()
if w.t>=clean then
clean=w.t+3
departures()
for h in pairs(identified)do if not exists(h)then identified[h]=nil end end
local n=0
for key,a in pairs(transient)do
if(w.t-a.t>90 and not identified[key])or n>=64 or not exists(key)then transient[key]=nil identified[key]=nil else n+=1 end
end
end
end
function P.validTalk(t)
local h=t.h
if transient[h]==t.actor then t.actor.t=w.t end
if not exists(h)or dead(h)~=false or t.actor.down or not t.actor.identity or t.actor.identity.uid~=t.uid
or norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))~=t.model then return false end
local canTalk,down=reports.canTalk(h,t.actor)
if not canTalk then return false end
t.down=down
local x,y,z=pos(h)
local u,v,q=pos(rt.me)
return z and q and(x-u)^2+(y-v)^2+(z-q)^2<=3.5^2
and call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",rt.me,h,true,false)==true
end
local questions={
{"What is your crew planning?",topic="orders"},
{"Locate an officer",topic="locate"},
{"Press for an answer",press=true},
{"Which site is short-handed?",topic="successor"},
{"Leave",leave=true},
}
local mercy=table.clone(questions)
table.insert(mercy,#mercy,{"Spare the target   /   Truce, $0 payment",mercy=true})
local function eligible(t)
local s=rt.scene
return t.down==true and s and s.i==t.site and s.owner==t.owner and s.roster[t.h]==t.actor
and t.actor.role=="head" and not t.actor.street and w.bases[s.i].head.uid==t.uid
and w.job and w.job.site==s.i and S.canSpare and S.canSpare(w,t.uid)
end
function P.canSpare(t)
return P.validTalk(t)and eligible(t)
end
function P.spared(t)
local a=t.actor
pending[t.uid]=nil
a.watched=t.uid a.spared=true
a.hitActive=hit(a.h,rt.me)or hit(a.h,rt.car)
a.hitHP=call("ENTITY::GET_ENTITY_HEALTH","h->i32",a.h)
a.hitCount=a.observation and a.observation.count
a.hitAt=nil
if not a.identity.look then a.identity.look=t.model end
end
local approaches={{"Demand a straight answer"},{"Offer a way out"},{"Say someone already talked"},{"Back to questions"}}
local function fear(t)
local p=t.actor.identity
local history=journal:detail(t.uid)or{}
local r=reactions.sample(t.h,t.actor,t.model)
local base=reactions.minimum(p,history.personal)
t.fear=math.clamp(base+(r.extra or 0)+(t.actor.pressure or 0),1,100)
t.cue=r.cue
t.trust,t.loyalty=S.attitude(p,t.role)
local read=S.rivalRead(p.uid)
if read then t.trust+=read.trust end
local cooperation=t.trust+(t.actor.cooperation or 0)
t.cooperation=cooperation
t.resolve=math.clamp(t.fear+cooperation,1,100)
for i,item in ipairs(questions)do
if not item.topic then continue end
local row=t.chances[i]or{}
t.chances[i]=row
local odds,why,value=S.questionChance(w,p,t.owner,t.role,item.topic,t.resolve,history)
if item.topic=="locate" then
local i=S.findLead(w,t.owner,p.uid)
t.lookup=if why=="told" then "Officer location" elseif i then "Where is "..w.bases[i].head.name.."?" else "Locate an officer"
end
row.odds,row.reason=odds,why
row.seconds=if why=="wait" then value else nil
row.required=if(why=="fear" or why=="repeatAsk")and value<=100 and value-cooperation<=100
then value-cooperation else nil
end
t.press=t.actor.pressed==true
end
function P.refresh(t)
reactions.poll()
local rows=if eligible(t)then mercy else questions
if rows~=t.items then
if t.items[t.row].leave or t.items[t.row].mercy then t.row=#rows end
t.items=rows
end
if t.updated~=w.t then fear(t)t.updated=w.t end
end
local unseen={}
local function evidence(h,model)
local n,oldest,at=0,nil,math.huge
for handle,row in pairs(unseen)do
if w.t-row.sampled>.8 then unseen[handle]=nil
else
n+=1
if row.sampled<at then oldest,at=handle,row.sampled end
end
end
local row=unseen[h]
if not row or row.model~=model then
if not row and n>=8 then unseen[oldest]=nil end
row={h=h,model=model}
unseen[h]=row
end
row.sampled=w.t
return row
end
local function candidate(retry)
buffer.fill(target,0,0)
local chosen=call("PLAYER::GET_PLAYER_INTERACTION_TARGET_ENTITY","i32,buf,b,b->b",0,target,false,false)and buffer.readstring(target,0,16)
local aim=call("PLAYER::GET_ENTITY_PLAYER_IS_FREE_AIMING_AT","i32,buf->b",0,target)and buffer.readstring(target,0,16)
local u,v,q=pos(rt.me)
if not q then return end
local picked=chosen or aim
if retry and picked and picked~=retry.h and picked~=retry.pick and exists(picked)
and call("ENTITY::IS_ENTITY_A_PED","h->b",picked)==true then return end
local found,best,reason,priority=nil,math.huge,nil,math.huge
local checked,waiting={}
local function consider(h,a)
if not h or h==rt.me or checked[h]or(retry and retry.h~=h)then return end
checked[h]=true
if a and(not a.identity or a.owner==C.player or not w.families[a.owner])then return end
if not exists(h)or call("ENTITY::IS_ENTITY_A_PED","h->b",h)~=true then return end
local x,y,z=pos(h)
if not z then return end
local d=(x-u)^2+(y-v)^2+(z-q)^2
local score=if h==chosen then -2 elseif h==aim then -1 else d
if score>=best or(d>7^2 and score>=0)then return end
local model=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))
if model=="" or(a and a.model and norm(a.model)~=model)then return end
if retry and(model~=retry.model or(retry.uid and(not a or a.identity.uid~=retry.uid))
or(x-retry.x)^2+(y-retry.y)^2+(z-retry.z)^2>.55^2)then return end
local spec=a or modelRole[model]
if not spec or spec.owner==C.player or not w.families[spec.owner]then return end
local function reject(msg)
if score<priority then reason=msg priority=score end
end
if d>3.5^2 then return reject("Move within 3.5 m of the rival.")end
local gone=dead(h)
if gone then return reject("This rival is dead.")end
if gone~=false or(a and a.down)then return reject("This rival is unavailable.")end
local sample=a or evidence(h,model)
local ready,down,prompt=reports.canTalk(h,sample,hit(h,rt.me)or hit(h,rt.car))
if not ready and not prompt then return reject("This rival is alive but not down.")end
if call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",rt.me,h,true,false)~=true then
return reject("Get a clear view of the downed rival.")
end
if not ready then
if not waiting or score<waiting.score then
waiting={h=h,model=model,uid=a and a.identity.uid,x=x,y=y,z=z,score=score,prompt=prompt,pick=picked}
end
return
end
found={h=h,actor=a,model=model,owner=spec.owner,down=down,sample=sample}
best=score
end
for _,a in ipairs(rt.actors)do consider(a.h,a)end
if rt.visit then for _,a in ipairs(rt.visit.actors)do consider(a.h,a)end end
if rt.enc then
consider(rt.enc.h,rt.enc)
if rt.enc.contact then consider(rt.enc.peer,rt.enc.contact)end
end
for h,a in pairs(transient)do if not managed(h)then consider(h,a)end end
local function nearby(h)
if h and not managed(h)then consider(h,transient[h])end
end
if retry then nearby(retry.h)
else
nearby(chosen)
nearby(aim)
local nearest
if best>=0 then nearest=closest(u,v,q,3.5)nearby(nearest)end
if not found then
nearest=closest(u,v,q,3.5,true)or nearest
nearby(nearest)
end
if not found and rt.candidates and(picked or nearest)then
for _,h in ipairs(rt.candidates(u,v,q,3.5)or{})do nearby(h)end
end
end
return found,if waiting then waiting.prompt else reason,waiting
end
local hintAt,hint=0,false
function P.hint()
if w.t>=hintAt then
local found=candidate()
if found then reactions.sample(found.h,found.actor,found.model)end
hint=found~=nil
hintAt=w.t+.2
end
return hint
end
function P.question(retry)
local found,reason,waiting=candidate(retry)
if not found then return nil,reason or "No downed rival nearby.",waiting end
local h,model,source=found.h,found.model,found.actor
if not source then
source=encounter(h,found.owner,model)
local s=found.sample
source.rest=s.rest
source.checkHandle=h
if found.down then
source.postureAt,source.prone,source.proneAt=s.postureAt,s.prone,s.proneAt
source.proneX,source.proneY,source.proneZ=s.proneX,s.proneY,s.proneZ
end
unseen[h]=nil
end
source.h=h
local person=source.identity
local owner=source.owner
local i,role=0,"Member"
for k,b in ipairs(w.bases)do
if b.head.uid==person.uid then i=k role="Officer" break end
end
if i==0 and rt.scene and rt.scene.roster[h]then i=rt.scene.i end
local t={h=h,actor=source,uid=person.uid,model=model,owner=owner,role=role,site=if source.street then 0 else i,
items=questions,approaches=approaches,chances={},down=found.down,
name=S.displayName(person),group=C.groups[owner].label,row=1,trait=person.trait,
rank=if role=="Officer" then S.rank(w,i)else role}
reports.observe(h,source,false,hit(h,rt.me),found.down)
if not journal.index[t.uid]then record(person,owner,t.rank,i,"Wounded")end
P.refresh(t)
t.prompt=reactions.line(if t.fear>=55 then "greeting" else "guarded",owner)
local remembered=memory.tactic(person)
if type(remembered)=="number" and remembered<=3 and approaches[remembered]and not source.pressed then
t.remembered=remembered
t.approaches=table.clone(approaches)
t.approaches[remembered]={approaches[remembered][1].."   /   Recognized (-8 willingness)"}
end
local read=S.rivalRead(t.uid)
if read then
t.prompt=if read.tag=="Betrayed" then "You promised me a way out last time."
elseif read.tag=="Revenge" then "Leave my friend's name out of this."
elseif read.tag=="Survived a hit" then "Same client as last time?"
elseif read.tag=="Defector" then "I don't work for you anymore."
elseif read.tag=="Overconfident" then "Look at us. Other way around this time."
elseif read.tag=="Wary" then "You keep leaving me alive. Why?"
elseif read.tag=="Spared" then "You could've collected on me. I remember."
else t.prompt
end
return t
end
function P.reply(t,gamepad)
local a=t.actor
local item=t.items[t.row]
if item.press then
if t.sub then
if not a.pressed and t.sub<=3 then memory.tactic(a.identity,t.sub)end
reactions.press(t)
elseif a.pressed then t.prompt=reactions.line("done")
else t.sub=1 end
elseif item.topic then
local r=journal:detail(t.uid,true)
if not t.asked then
t.asked=true
memory.question(a.identity,t.site)
end
local site,body,key=S.question(w,a.identity,a.owner,t.role,item.topic,t.resolve,r)
t.prompt=if site or key=="memorial" then body elseif key and key~="noVacancy" and key~="noLead" then reactions.line(key,a.owner)else body
if key=="memorial" then t.revealed="Funeral marked on map"
elseif site then
t.revealed=if item.topic=="locate" then "Officer marked on map"
elseif item.topic=="orders" then "Raid marked on map  /  "..(if gamepad then "Menu" else w.options and w.options.menuKey or "F1").." > Map  /  "..C.sites[site].label
else "Vacancy marked on map"
else t.revealed=nil end
fear(t)
return site
end
fear(t)
end
local relations={[0]="No relation","Respects you","Likes you","Ignores you","Dislikes you","Hates you"}
function P.disposition(h,uid,rival)
local bond=memory.status(uid)
if bond then return bond end
if rival then return "Rival" end
local native=relations[call("PED::GET_RELATIONSHIP_BETWEEN_PEDS","h,h->u32",h,rt.me)]
if native=="Hates you" then return native end
return S.hostile(uid)or native
end
local function matches(a,h)
local model=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))
if model=="" then return false end
if a.model and norm(a.model)~=model then transient[h]=nil return false end
a.model=a.model or model
return call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",rt.me,h,true,false)==true
end
local faceRange2=C.nameRanges[1]^2
function P.subject(h)
return h~=rt.me and exists(h)and call("ENTITY::IS_ENTITY_A_PED","h->b",h)==true
and call("ENTITY::IS_ENTITY_A_VEHICLE","h->b",h)==false
and call("ENTITY::IS_ENTITY_AN_OBJECT","h->b",h)==false
and call("PED::IS_PED_A_PLAYER","h->b",h)==false
and call("PED::IS_PED_HUMAN","h->b",h)==true
end
function P.sight(h,x,y,z)
if not P.subject(h)then return end
local model=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))
if model=="" then return end
local a,site=nil,0
if rt.guard and rt.guard.h==h then a=rt.guard end
if not a and rt.scene then
local s=rt.scene
a=s.roster[h]or(s.bind and s.bind(h,model,x,y,z))
if a then
site=s.i
if not a.identity and a.staff then P.site(s,a,false,false)end
end
end
if not a and rt.visit then for _,p in ipairs(rt.visit.actors)do if p.h==h then a=p break end end end
if not a and rt.enc then
if rt.enc.h==h then a=rt.enc elseif rt.enc.peer==h then a=rt.enc.contact end
end
if not a then
for _,p in ipairs(rt.actors)do if p.h==h then a=p break end end
end
if not a then
if w.features and not S.enabled(w,"ambient")then return end
a=transient[h]
if not a or a.model~=model then
local spec=affiliation(h,model)
a=encounter(h,if spec then spec.owner else "Civilian",model)
if a.owner=="Civilian" and call("PED::_IS_PED_A_COP","h->b",h)==true then a.post="Police officer" end
end
a.t=w.t
end
if not a.identity or a.down or a.lastState=="Dead" or(a.model and norm(a.model)~=model)then return end
local person=a.identity
local key=person.uid
if identified[h]==key and w.t<(a.nextSight or 0)then return end
local prior=journal:lookup(key)
if prior and prior.status=="Dead" then return end
local role=a.post or(if a==rt.guard then "Bodyguard" elseif a.owner=="Civilian" then "Local" else "Member")
if rt.officer and rt.officer.h==h and rt.officer.i>0 then site=rt.officer.i role=S.rank(w,site)end
if site==0 and a.crewSite then site=a.crewSite end
if prior then
prior.t=math.floor(w.t)prior.reunion=true
if prior.status=="Seen" and site~=0 then prior.site=site prior.role=role end
journal:record(prior)
else
record(person,a.owner,role,site,"Seen",h)
end
if transient[h]==a then a.lastState=a.lastState or "Seen" end
identified[h]=key
a.nextSight=w.t+60
if rt.localNews then
local place=if site>0 and C.sites[site]then C.sites[site].label else nil
rt.localNews.spotted(h,key,x,y,z,place)
end
rt.dirtyAt=math.min(rt.dirtyAt,w.t+1)
end
function P.lens(optical,retained,reach)
observing=optical
if optical then faceRange2=(reach or 150)^2 return end
if retained then faceRange2=w.options.nameRange^2 return end
local fov=call("CAMERA::GET_FINAL_RENDERED_CAM_FOV","->f32")
if type(fov)~="number" or not(fov>=1 and fov<180)then
fov=call("CAMERA::GET_GAMEPLAY_CAM_FOV","->f32")
end
local zoom=if type(fov)=="number" and fov>=1 and fov<45
then math.min(8,math.tan(math.rad(22.5))/math.tan(math.rad(fov/2)))else 1
faceRange2=(w.options.nameRange*zoom)^2
end
function P.closeEnough(x,y,z,h)
local range2=if h and identified[h]and not observing then w.options.nameRange^2 else faceRange2
return z and(x-rt.x)^2+(y-rt.y)^2+(z-rt.z)^2<=range2
end
function P.contact()
local h=locked
if not h or h==rt.me then return end
local a=if not w.features or S.enabled(w,"ambient")then transient[h]else nil
if rt.guard and rt.guard.h==h then a=rt.guard end
for _,p in ipairs(rt.actors)do if p.h==h then a=p break end end
if rt.visit then for _,p in ipairs(rt.visit.actors)do if p.h==h then a=p break end end end
if rt.enc then
if rt.enc.h==h then a=rt.enc elseif rt.enc.peer==h then a=rt.enc.contact end
end
if not a or not a.identity or a.owner=="Animal" or a.down or a.lastState=="Dead"
or not exists(h)or not P.closeEnough(pos(h))or dead(h)~=false or not matches(a,h)then return end
local name=S.displayName(a.identity)
if a.post=="Police officer" then name="Officer "..name end
return{h=h,uid=a.identity.uid,name=name,owner=a.owner,disposition=P.disposition(h,a.identity.uid,a.identity.tier)}
end
function P.project(game,t,fresh)
local h=t.h
if not fresh and not exists(h)then t.x=nil return end
local x,y,z=t.wx,t.wy,t.wz
local animal=t.owner=="Animal"
if not fresh then x,y,z=pos(h)end
if not P.closeEnough(x,y,z,h)then t.x=nil return end
if animal then z+=.7 else
local a,b,c=call("PED::GET_PED_BONE_COORDS","h,i32,v3->v3",h,0x34C53E77,0,0,0)
if type(a)=="number" and type(b)=="number" and type(c)=="number"
and(a-x)^2+(b-y)^2+(c-z)^2<4 and a*a+b*b+c*c>.0001 and math.abs(c-z)>.01 then
x,y,z=a,b,c+.23
else z+=1.12 end
end
t.x,t.y=game.world_to_screen(x,y,z)
if observing and t.x and t.y and((t.x-.5)/.36)^2+((t.y-.5)/.395)^2>1 then t.x=nil end
end
function P.focusContact()
if locked and not transient[locked]then check(locked,true)end
end
function P.tags(leader,gangOnly,retained)
local tags,seen={},{}
if leader then
seen[leader.h]=true seen[leader.uid]=true
table.insert(tags,leader)
end
local function add(h,a)
if a.awaiting and a.identity and identified[h]~=a.identity.uid and h~=locked then return end
if a.huntLead then return end
local exterior=rt.outside and rt.outside[h]
if exterior and a==transient[h]and not a.nativeName and a.model==exterior.model then
a.owner=exterior.owner
a.post="Member"
end
if(retained or observing)and(not a.identity or identified[h]~=a.identity.uid)then return end
if(observing or retained)and not P.subject(h)then
transient[h]=nil identified[h]=nil
return
end
local dog=rt.scene and rt.scene.dogs and rt.scene.dogs[h]
if dog and dog.model~=a.model then dog=nil end
if gangOnly and not dog and not C.groups[a.owner]then return end
if not a.identity or a.down or a.lastState=="Dead" or not h or h==rt.me or seen[h]
or seen[a.identity.uid]or(not observing and w.t<(a.tagAfter or 0))then return end
seen[h]=true
if not exists(h)then transient[h]=nil return end
local x,y,z=pos(h)
if not P.closeEnough(x,y,z,h)then
if not z or(x-rt.x)^2+(y-rt.y)^2+(z-rt.z)^2>130^2 then a.tagAfter=w.t+.5 end
return
end
if(observing and call("ENTITY::IS_ENTITY_ON_SCREEN","h->b",h)~=true)or dead(h)~=false or not matches(a,h)then return end
local uid=a.identity.uid
seen[uid]=true
if transient[h]==a then a.t=w.t end
local group=C.groups[a.owner]
local info=if group then group.label.." / "..(a.post or "Member")elseif a.owner=="Animal" then "Wildlife" else a.post or "Civilian"
if dog and C.groups[dog.owner]then info=C.groups[dog.owner].label.." / Guard dog" end
local note=journal:detail(uid)
local state=P.injury(uid)
if a==rt.guard and a.needsAid then info..=if a.usedAid then " / Down" else " / Needs aid"
elseif state then info..=" / "..state
elseif note and note.outcome=="Incapacitated" then info..=" / Incapacitated"
elseif note and note.personal then info..=" / Remembers you"
elseif a.lastState=="Wounded" then info..=" / Wounded"
elseif a.lastState=="Met" and not group then info..=" / Met" end
table.insert(tags,{h=h,uid=uid,wx=x,wy=y,wz=z,name=S.displayName(a.identity),owner=if dog then dog.owner else a.owner,
info=info,disposition=if a.owner~="Animal" then P.disposition(h,uid,a.identity.tier)else nil})
end
if rt.guard then add(rt.guard.h,rt.guard)end
for _,a in ipairs(rt.actors)do add(a.h,a)end
if rt.visit then for _,a in ipairs(rt.visit.actors)do add(a.h,a)end end
if rt.enc then
add(rt.enc.h,rt.enc)
if rt.enc.contact then add(rt.enc.peer,rt.enc.contact)end
end
if not w.features or S.enabled(w,"ambient")then
for h,a in pairs(transient)do if not managed(h)then add(h,a)end end
end
table.sort(tags,function(a,b)
if a==leader or b==leader then return a==leader and b~=leader end
return a.uid<b.uid
end)
return if#tags>0 then tags else nil
end
function P.clear()
reactions.clear()
table.clear(identified)observing=false P.opticalTarget=nil
unseen={}
table.clear(transient)table.clear(pending)
protectAt=0 suspect=nil shot=nil table.clear(playerWatch)
tracked=nil locked=nil aimed=nil hintAt=0 hint=false exchange=nil
end
return P
end
return people
end)()

local Anchors=(function()
return{
["0XE530E201D561E896"]={24,1145,2944,32},
["0X604BDCAD272422B4"]={22,-49697,-26039,24},
["0X0C97856545CC05F1"]={36,-52770,-12238,392,36,-52976,-12520,390,36,-52867,-12560,390,36,-52663,-11289,387,36,-54765,-11454,392,36,-51990,-11914,381,36,-53227,-12414,385,36,-54777,-11437,393,36,-52648,-11295,387,36,-53443,-12643,386,36,-52766,-12834,374,36,-54020,-12037,395,36,-52733,-12791,377,36,-54070,-10910,386,36,-54171,-10668,387,36,-53416,-12602,390,36,-52715,-12830,377,36,-54060,-11041,487,36,-54211,-10669,387,36,-53218,-12400,386,36,-54756,-11421,395,36,-54341,-10108,391,36,-54760,-11452,393,36,-52951,-12991,379,36,-52922,-12996,379,36,-54475,-11039,382,36,-52912,-13012,379,36,-52913,-12994,379,36,-53871,-10935,384,36,-51944,-12022,384,36,-52819,-12526,391,36,-52824,-12169,390,36,-53180,-12330,390,36,-53186,-12308,390,36,-52683,-12188,390,36,-52734,-12093,390,36,-53891,-11375,393,36,-54118,-11209,393,36,-54573,-11298,392,36,-52744,-12805,378,36,-54621,-11295,392,36,-54618,-11245,392,36,-54660,-11290,392,36,-54627,-11336,392,36,-52745,-12834,378,36,-52715,-12820,378},
["0X8B26CEBE69D22564"]={36,-52794,-12180,389,36,-54276,-11171,487,36,-54287,-11115,487,36,-54273,-11037,522,36,-54236,-11050,522,36,-52826,-12102,391,36,-52692,-12191,391},
["0XF409F72CEE49EDE6"]={28,-13495,38077,397,28,-13486,38067,397},
["0X760B47539CCB62EF"]={28,-13476,38066,399,28,-13478,38078,399,28,-13485,38078,399,28,-13496,38064,399},
["0X3A978560BD62CDE3"]={10,-13970,1085,30},
["0X9BF5447492AEEFE2"]={23,-34741,-45544,25,23,-34759,-45584,25,23,-34051,-45087,25,23,-34443,-44051,26,23,-35625,-44586,17,23,-34441,-44086,25},
["0XC6781EFA67D2DAE7"]={23,-34793,-45521,22,23,-34755,-45584,22,23,-33973,-44635,22,23,-34168,-44372,22,23,-34160,-44371,22,23,-33981,-44636,22,23,-34205,-45322,22,23,-34211,-45316,22,23,-34000,-45214,22,23,-33994,-45219,22,23,-33733,-43398,37,23,-34002,-44956,25,23,-34009,-44961,25,23,-33271,-43007,22,23,-33249,-42999,16,20,-43377,-45448,15,20,-44768,-43435,19,21,-30013,-41969,24,21,-29999,-41985,20},
["0X575AB5E9B00466E4"]={17,-63218,31738,110,17,-63224,31771,110,17,-63254,31746,110,17,-63199,31758,110,17,-63073,31802,80,17,-63121,31807,80,17,-63100,31788,80,17,-63089,31819,80,15,-65173,42808,59,15,-65728,42767,35},
["0XBC9FF63ECE77DB3C"]={15,-65671,42729,33,15,-64909,41962,96,15,-65638,42778,32,15,-65666,42783,30,15,-65712,42767,33,15,-65576,42759,29,19,-62595,42858,204,19,-62550,42830,204,19,-61166,43766,230,19,-61149,43814,230,16,-63382,36345,96,16,-63424,36316,91,16,-63430,36356,91,16,-63477,36400,91,16,-63451,36432,98,16,-63497,36417,95},
["0X28A737E2064ED4DC"]={15,-64905,41971,97},
["0XB71CA950F8EADFE5"]={32,-54230,-30634,71,32,-54253,-31097,31,32,-54264,-31077,31,32,-52868,-31150,16,32,-52874,-31141,18,35,-46138,-28878,6,35,-46232,-28830,8,35,-46237,-28865,10,35,-48324,-28275,14,35,-48319,-28284,16},
["0XE3A74C7B8720055E"]={32,-54236,-30968,32,32,-54246,-30958,32,32,-54317,-31011,32,32,-54123,-31156,32,32,-54105,-31183,32,35,-46298,-28869,24,35,-45176,-30623,52,35,-48314,-28279,11},
["0X738D7DEA1347CCC9"]={33,-24924,-33416,101,33,-25002,-33428,101,33,-24962,-33413,101,34,-13845,71737,324,34,-14130,71386,321,34,-14558,71807,340,34,-13959,71647,322,34,-14878,71883,345,34,-13861,71677,324,34,-13874,71674,324,34,-14147,71451,322,34,-14084,71508,320,34,-14116,71487,322,34,-14094,71490,320,34,-14218,71483,329,34,-14334,71558,327,34,-14294,71487,327,34,-14344,71542,327,34,-14340,71581,324,34,-14212,71563,322,34,-14205,71556,322,34,-14176,71518,322,34,-14020,71561,321},
["0XBC50B64D025B33B9"]={6,-7195,17193,59,6,-7164,17235,59,6,-8566,17562,59,6,-8597,17520,59,6,-8386,16311,59,6,-8355,16353,59,4,-12743,13046,49,4,-12720,13068,50,8,-12895,7539,34,8,-12897,7528,34},
}
end)()

local Residents=(function()
local function offsets(text)
local xyz=table.create(#text/2)
for i=1,#text,2 do
local a,b=string.byte(text,i,i+1)
xyz[(i+1)/2]=(a-40)*40+b-840
end
return xyz
end
return{
[1]={
["0X3A978560BD62CDE3"]=offsets("::@7:F<F;I:F<F;J:F:E;):O:M;=:N:L;L:O:M;0;)</<::O:D?*;C9N>,:O;/>(;A<9;B:O<,<E:O<0;M:O:L75:F:+7>:F;/8L:O<-<9:O;-@<:E;7:/;?:=<?:K:D>4:O:4>(:O9=?2;B;@<5:O;B<=:O"),
["0XAD1E45F84BBCB6C0"]=offsets("919N;E"),
["0X47A40FB31D871395"]=offsets(";B?.:H<K<C:G;K?::G9H73:F<<<H:G:-77:F9*9O=/;+9.:O;K?8:H;F?/:G:8>B;A9G>(;A<H<::D<<<5:D:E@4:E:@:+;D:1;(:J:;8?:C:L</:J"),
},
[2]={
["0X412877577E3D366F"]=offsets(";.;J;H:L;J;H"),
},
[3]={
["0XBC50B64D025B33B9"]=offsets("?O<O<;?@=0<<>D:4;E:98E;F:)8D;F56:L;G;N;7;F?O=*<8?O<:<9>M<(;E95;H;F:M8N;F;/9+;F>59.<;"),
},
[4]={
["0XBC50B64D025B33B9"]=offsets("<2>5;C<B;B;C=.;>;E8L;1;F<(<7;D20?2;@52B1;F7:<<;E6O<>;E>6?.;H=G>N;H;K<F;E:(?G;E:8BM<H8@BM<H9,</;D<3>0;I;+=O;E749H;D8C=H;D"),
["0XB878414F80DF5B42"]=offsets("62@>;E>K@2;H6)@J;E:2?8;C8)</;B>.>I;I;D=,;B>K@2;K"),
["0XAC15C475079DB8C2"]=offsets(";C=*;E;<=/;C:=?=;E"),
},
[5]={
["0X7BF0A84891A9A1CD"]=offsets(":I=49I>>?A:I9OC19I9*CL9H9*<(9H9LB=9K5?@:9J57@C9H8,D):H:9=H9H84=@9M:K=5:I:/=.9L:,;+9L9J<O9K91<C9K@=CG9KD2D(9KD8D59K58?89G6H@?9F9B>)9H:<BH9G97<*9J9F</9I5*?@9D7:CJ9F"),
["0X304BA43AF11FFCD4"]=offsets(";3<:9I?E;I9>A->@9>9)D19L96>/9H96=G9H:4C.9F7.C>9F9A<<9I:,;,9K"),
["0XCD6D751BA0862BF7"]=offsets(";)<B9I5.?29F"),
},
[6]={
["0XBC50B64D025B33B9"]=offsets("8(4+;M8/3>;M=J;J;G>7;<;G=E;J<)C(=9<39C5*<39K4E<39=4E<3994M<39H4A<3;7=,<3:L9C<3:D9/<3;/90<3>D;6<3>?;C<3;7=8<393=+<3E@:/;M<B2I;M::=@<3"),
["0XAC15C475079DB8C2"]=offsets("9H<3<39O<.<3:E9><+"),
["0XB878414F80DF5B42"]=offsets("9O99<):8=7</9M<0</=)=);O:+9J<*:9<2<1<=9E;M<7=1<)"),
},
[7]={
["0X68DB25F75050B20C"]=offsets("4L<H;E>9=(;O73<N;D72<=;D8M95;EAH;C;OA1?);OCA>7;OC7<F;OB<=E;O?M;8;O@6<C;OA@?3;O:B<G;:8,=7;::9;>;:9D=;;:6I=6;:B?;*;OA@7L;EA69C;E@J8I;EA(1-;FCO23;D"),
},
[8]={
["0XBC50B64D025B33B9"]=offsets(":H85<3;19K<3;L;1<2:F<H</:F>6</<D>M<.<4<2</4*79;J5/70;J<I?2<.<D>D<.>CEE</6K:1;N6B:4;N6A9;<(6I9><(=7CB</>1B7</><BC</<<>-</:F;(;N;>=(</:J=J</:M<9</<3<;</;>GJ<-;:GB<-"),
["0XB878414F80DF5B42"]=offsets(";(:I;N<+;)</=0?><0<K?B<0;0=M</;I;+</:L=,</<N>N</<?=I</"),
},
[9]={
["0XAD1E45F84BBCB6C0"]=offsets("6;A==+6,@7=(66A-=)5A@G=)"),
["0X47A40FB31D871395"]=offsets("5-B7;G8>BK=4=6BK;H=MA@;M70>2<(7=>2<(?J2H;I=3A:;M6C?*;K?,3=;D<2?;;D8BD3;D<0@,;E72>5;K81A,=(9HA;;M=FBI;E8OB3;L7N@C=)6NE:=9"),
["0X3A978560BD62CDE3"]=offsets("<6F.;H<LF:;H<)F5;H8<BN=78FB==99.A5<(8-@(=)8@@J<(8K@H<(6MAB<A7+@:=)8K@I;H=LC@;H=8DC;H=;E);H=<D(;H87AK<(=/,N=)>?-6=)=I-G=)8;?A<(8/?1;M8+?>;O:NB<;M;/B@<("),
},
[10]={
["0XAD1E45F84BBCB6C0"]=offsets("D3=0;C9,<H;F7=;6;M89;0;D7N;0;D"),
["0X3A978560BD62CDE3"]=offsets("=.<M;G?+4L;H>M7:;H<@;G;HB29E;CAL8E;DA,10;HA.1);H9E9F;K797);G</<N;F<2/+;<<+<2;F<I;M;F:L</;F:*9E;M974H;G904F;H9M7-;HA4;<;C=./3;C649G;C=1/E;GAM;H;G62:.;GF/>?;K"),
["0X47A40FB31D871395"]=offsets(":D=(;GD@<:;E@1<-;H"),
},
[11]={
["0X24EBDE8C8D81E063"]=offsets(":I;3;D7C><;G7K>:;G8O=D;G8*;.;D7D@/;D82?F;D8J<G;E=696;@99</;D>);*;>"),
["0X0E84B9588F32D6CF"]=offsets("5M=A;D>0:.;D>79G;D=?;B;>:)=.;E"),
},
[12]={
["0XBC50B64D025B33B9"]=offsets("5+@?;O9@@F<,=19C;N<A<=;N=5=E;N:(;F;O9A@7<,1(?C;M1C7<;O1)?@;M9E92;O2:<=;O2:<6<("),
["0XB878414F80DF5B42"]=offsets("=O9F;N5G:);N=O9=;N5L:5;N"),
},
[13]={
["0X7BF0A84891A9A1CD"]=offsets("6F8I;75O;K;982<J;9;A:=;9=7@8;6:?<.;4;*=J;2:H:A;4:J:8;4;=;J;;<HB6;0<+CA;9;+B9;8"),
["0XCD6D751BA0862BF7"]=offsets(":A;M;4:+;(;=96=2;;"),
["0X304BA43AF11FFCD4"]=offsets("9;9J;=;+?*;9;1>K;995:);=9.>@;99(>G;9"),
},
[15]={
["0XBC9FF63ECE77DB3C"]=offsets("8H:L;K:?:2;K939G;K5J<=<=5<8-;L730<<N5@;.<B:-09;MAC8+<H9L0F;N3:2L;N3=3:;O2A2?;N60=+;N561H<N=(7L;L61:K<D878@<@8H9B=28M8;;K8N9)=2958.<@8L<?;:5J/5<L8-.4<M7)/N<LB/95<FAC8D<G4B2E<M4620<M5<1?<MB<9M<FBC9H<FAG:7<<680B<N3<<>;NA:;0;L1/85;ODJ70<<8>9N=4<@-8<,<9--</?L.:<<9L,F;J"),
["0X28A737E2064ED4DC"]=offsets("9C8-<A749A<>"),
["0X575AB5E9B00466E4"]=offsets("1)8,;N8L9/;O3G;?;KA);-;K0F88;KDE6D<:"),
},
[16]={
["0XBC9FF63ECE77DB3C"]=offsets("7;;L<090<?<0:N:D<1>*;M<2=A<6<1:<;+<1;N:><1?4</<16D;K<17@;,<1>8<6<1;-;;<1"),
["0X28A737E2064ED4DC"]=offsets(":<<0<-:<<0;O"),
},
[17]={
["0X575AB5E9B00466E4"]=offsets(":B<,<2>29B<4>59E<4/8?H<3.9?4<366<4<-<2;O</68<1<-?2@(<7?2@)<7@3<4<7@3<6<7A1>-<72-;8<5<7==</>N>I<363@C<,"),
["0X28A737E2064ED4DC"]=offsets(">O>)<4;-8:<4"),
["0XBC9FF63ECE77DB3C"]=offsets("?7;2<3?,;;<48N9/<75?9D<55F98<69+8:<85;;(<5?*<J<5??=+<2=H:(<6,M=,<--2=2<-=-;;<29C=8<0=,;O<2GH9M<?H=:?<@@)=K<3:E84<:8,>J<08M<K</9H<)<.:H91<22.;G<4;(<4<1/+;N<1A@:I<1:I</<1AD:<<1.?<9<1"),
},
[18]={
["0XBC9FF63ECE77DB3C"]=offsets("<DB0>K:3?<>K:3?6>K>;E(>K?2D7>K?<DH<A?GF1<L?<E(<A88<3>K8:<;>K?2E,>+>OE6>+=9CG>,=>CA>F=ICF>F6E;;>+<1AL>F6.9L>.<5AC>K?LDG>G>ND??6>JE=>J<5B,>K<:B*>K<:A<>+<EA:>+6H9G>K6:9M>K:FA3>M<)AE>M@IHH>E@MHF>E?IF4>>@8D)>6>LDE>6@.CH>6>DD:>66I9O>+679H>+=IDF<?=FDG<?=ED?<?9=>?>+9@>4>+;9:(;F;::,;F?IF4<L?;>4;>?D>*;>?<=4;<?5>+;>?M=O;<?8==;=?==D;=;1:2?(;2:0?(@@F,>J=FDC<<=2C@>*>L>(;?=@E,<?@9E.>)9;<.>L9?;L>M<CA5>+"),
["0X575AB5E9B00466E4"]=offsets("?<D1<??3CI<?A(EG>+:N:0;?:N:0<=A-EL>(;@9K;?>3=<;>?AD0<?6B9E>(:B:7<?=2D.>(5K:)>(>2DI>I"),
["0X28A737E2064ED4DC"]=offsets(":G?2>K9I=J>K=FDG<?;:A>>G"),
},
[19]={
["0XBC9FF63ECE77DB3C"]=offsets(";(<=;J:N<0;J;*:-;J7/?4;=7)?-;==L9:;C=F93;C>272;E>J7K;E:FFL;>9(AB;@94AF;>=)>>;?=)>>;A7M<-;A87<=;A;4</;K;-;E;M"),
["0X575AB5E9B00466E4"]=offsets(":A:);K;E92;E;4=@;I<=<5;E:?<(;J;:<J;K<2;4;L:(=I;E;,;B;K95=J;@9H:2;J"),
},
[20]={
["0XC6781EFA67D2DAE7"]=offsets("@6:.;IC):O;<:2<*;NC*;.;<>L:5;.;J;F;N8C=*;N:-;E;N?*9>;0E=>H;.>67H;07J=4;N@595;;@G:);<>=91;2?3:1;2>99@;2@39A;2BB94;2AE9D;272@7;;5DA@;;D*;B;9DL<E;9"),
},
[21]={
["0XC6781EFA67D2DAE7"]=offsets("E*;G;HD9<6;GE2<-;F8L;+;N:B67;I9N<>;K44;7;N9<;B;M989.;H9+92;G50:3;J4J:6;J4K9M;I9C;N;L969>;H"),
["0X259B29E87849AFEE"]=offsets("D-<.;H8>;+;N"),
["0X9BF5447492AEEFE2"]=offsets("6<<.;N4.:N;N4D:;;L:<:8;J:96;;I"),
},
[22]={
["0X604BDCAD272422B4"]=offsets("9B:A=25.4/=)=35K<*>C9:;N<.:7;O;98J;O;3=.;M;(=6;M:G=;;M93:7=18F:A=55,7K<):K86<(8<.E;M>K;,;M3G/-;L5-1N;M3K.M;L5/2I<(9K/L;L2J40<(9.;E=59,62=0>>8C;N15=3;O2>?I;O671B;L5>14;L2K?A;O>687;N;1;-<(8O<M<-55>-<(2)8B=.-D64;K2D3N;M5C76=06<8)=0:C<B<(;59*<(<-::<(;D9F<(:K82<(4O:.<(3>8);O=.=L;N9D=J;O7-:I<.4G;+;I78@5<*4;;=;J"),
},
[23]={
["0X9BF5447492AEEFE2"]=offsets("8+0F;K8707;KEM5.;JDO4M;GE652;J3<2L;K3*1L;KA@/D=/"),
["0XC6781EFA67D2DAE7"]=offsets("4J<,;M5-<(;L5>;<;JG/::;K<+<5;H;H<8;H=4A;;JA6B/;HANB5;H=/@<<+6*=);I6A<?;I;>8+;K7HA9;H6(@*</9*E0;H685>;K8FB:;K<J@O;K=/@N;K<G@3<+//=J;H/E4/;H@3:@;HD,/>;H?<>:;HCN/D;H3BE=;HA;B6;H3KEH;H/M4/;H.O=J;H?F?*;H>>9F;J>M9O;J6O3B;N6N5)<,D187;FD)82;F7?8K;J;D72;J/L8H;K1B1F;K0)8<;K0)8E;H/O8:;K<.AN;J>IB=;J=6;F;H5D6O;H;B@N;H6D<E;H5H6;;H=,<4;H;JA;;H<L;E;H574<;H564/;H>M.N;J?9.N;JAE</;KAA<+;K"),
["0X259B29E87849AFEE"]=offsets("7=AB;H=??*<)"),
},
[24]={
["0X708B2157705DF8BC"]=offsets(":M;1;M=@5B:M:/?::M9DB4:J<@0K:K;.07;(:K:@;L;4:B;L"),
["0XE530E201D561E896"]=offsets("2:@C:M97:N:M7/2::M908<:M96:N:M"),
},
[25]={
["0XAC60C214EDB55AB7"]=offsets("96;G<(85<N;B9K<3;N<I<I;N<J=*;N;3<:;L:K<@;K9L=9;B;.<D;M9L==;B"),
},
[26]={
["0XBEBFDB72998D5E23"]=offsets("8E<8=)7::5=M=7;C<L>*<M;K</<G=O8O:L<(8F;><O<K=.;N:*;F<L8/:@;M4>97<(:D>8<(7O;:;O7N<>;O<0;2=(;O;4=(9;;9<(<H<N<(>*?2<("),
},
[27]={
["0XF409F72CEE49EDE6"]=offsets("63<K;L7.>1;L609);M6);A;L6D9,;M59<D;M7:<,;M73<A;M6D:I;M9(<>;L:4;/<+93<6;M:1:O<+"),
["0X760B47539CCB62EF"]=offsets(":==6;M7E9J;M:6=B;M9:7D<,998<<+"),
["0X82CE64EDB982F29B"]=offsets("9E;L;M9N<<;L"),
},
[28]={
["0XF409F72CEE49EDE6"]=offsets("@L?7<(=NF+<(;4?5<(<D?:<(>G@+;N/,9F<+=4@+;N<F?3;N=GD5<);EE7<*A9A,<C?(AJ<)@9?9<(>@?@<(>:?@<(/)9G<+@NB8;M@A@L<G?OC><?:AB>=)=OFF<(=NF5<("),
["0X760B47539CCB62EF"]=offsets("A3@0<F=.A=;LAC>/<);FE0<)A3>C<)4K?6;L:4;-<(:4;6<(>4G+<)>4FK<)"),
},
[29]={
["0XF409F72CEE49EDE6"]=offsets("6C<?<)9M;M<)9,>@<)6L>(<)6?:N<)689K;L8K?)<)7/>,<):?=)<)97?,<*7(;5<)6):?<)"),
["0X760B47539CCB62EF"]=offsets("<1>)<)5J9C<)"),
["0X82CE64EDB982F29B"]=offsets("8.9=<("),
},
[30]={
["0XF409F72CEE49EDE6"]=offsets("<J;J;08K;(;,<-:E;3=3:<;/;63O;096=*;08@=6;08?>;<)<J<.;.=.<*;.8H;<;09*<C;O:K?/;,:.>@;O;1?/;0;;?+;08C<@;O95>3;K?2?5;*?F6F;*?(?8;*=G7);*"),
["0X760B47539CCB62EF"]=offsets("<L;K;.>-97;4:8@6;4?K?D;0>?>);4:E>D;M>O?E:N>N@+:N>L4M:N>L55:N8L<3;N;63O;0"),
},
[31]={
["0XFB846FF0C0C37648"]=offsets(":<;9<(7G;2<(:@9L<)9L:0<)9=;=;O"),
},
[32]={
["0XB71CA950F8EADFE5"]=offsets("2C>3;6856+;<8.5F;<80=1;A8.=9;A3JAC;@0M@D;D1=AB;D1-@D;D3,:H;93=:J;9-0?A;5-)?D;533CI;>44B@;;"),
["0XE3A74C7B8720055E"]=offsets(".M?J;@<@E8;07G>*;A0,AK<BAN@F;1C-40;15(C(;;8?>F;B2HA3;A;N=4;C/I94;6/I9L;6/H:7;60@9A;5-@?<;945<3;531>4;54,=@;523@B;=2AA,;>"),
["0X7905F33CCFC2E4E3"]=offsets("2/@F<A1HB@<?1M@H<@"),
},
[33]={
["0X738D7DEA1347CCC9"]=offsets("8?<O<.4)A4<.44@C<.5OH.<07*;L<051I,<078=J<06@I9<08/8I<.7(=@<07N>3<.8,>?<.8?>><.9+>B<.9@>5<.8O>2<.43=9<.4G=?<.:(;5<.6@><<.75F*<.6I>8<.3MA4<.3K@N<.49A*<.4DA3<.4:A;<.57@<<.57@I<.6E;J<05<=A<06H=A<07+9,<.7795<."),
},
[34]={
["0X738D7DEA1347CCC9"]=offsets("6O7I;O7H7F;O7E<1;O7C>J;N87>O;N9?<+<(9;<H<(0/A<;O1;=7;O;<EK<):I:8;O70=/;O9O9H;O<+?:<(;K?1<(9J=K;O:/=O;O69;8;J20F-;O3/;;;J9CE);O5C78;G0/DK;O7/EL;O7(AH;O1F<G;M94</;M9E;J;M;K=?;N<L@+<)=3?@;N16CJ;O:N>9;O9:=C;O;N=6<+5)6A;M7O??;M5C>+;M4-?-;M4MB0;M43A>;M9/<G<+9E;B;O34?N;O62>=;O7-=@;O5J9<;O:8<.;O81EM<)/@><;O/F>O;O6BH6<)5@IH<)"),
["0X3A9068264B217056"]=offsets(";I>9<E"),
},
[35]={
["0XE3A74C7B8720055E"]=offsets("7*::<>8O>D<>;2B6<<7(;8<AA+2A=*A<2I=*:2;H<@9;=E=??O5,=)9N=J=?:D<.=?:L;/<A8=>I<A9O8N<D4FB7<;9183<D9F97<D:@8=<D62AE<D5DAC<DA=.C=+AN..=+AH-J=+"),
["0XB71CA950F8EADFE5"]=offsets("7G=C=>8(=:=>91=)=>8K=N=>95=:=>98<7=>9D;F=?6J>.<A8=>F<A;:;><A9A<A=A5/C0<:3OC)<;"),
},
[36]={
["0X0C97856545CC05F1"]=offsets("0M?>=H2MB6=H3NCG=H?2>);81F<J;2G07=;70L=-;7G@7<;7B<0G;8?==F;8B40>;8B<0G;9CA00;8C;:H;745:(;64K9O;6;,9*=GC0:8;7;J:.=G60DF;4?8<3=H2<?3;475AI;5B2:/=K?D<,=K@-;F=KB<9M=I=B9L;:=4:5;93(5=;72<5H;7B-56;57MA1;776@+;72-CD;7G)2-;7D28G=IF77/=JC;95=I3KA0;71N?K;7@16B;5@,8M;5@B9=;7C,6L;7>F9.;716>J;:2F@K;:=.;C;7<L8*;77(:F=H26A:=JCJ/*;77GD6;7BB</;7C(0);76IE);7B/.H;3AL0);774D3;7C<<3;7D3<A;7.5B,;76)B:;82OCI;8"),
["0X8B26CEBE69D22564"]=offsets("C.8-;7CA8;;64K;M=I0MBG;4?F8=;7BD3N;5C871;7A+;*=I23@(;7EA1F;7"),
},
[37]={
["0X21976FDE3AD55F1D"]=offsets(":2:J<)9K;.<)"),
},
[38]={
["0X7A0C70B1A3894E98"]=offsets("8F<+:::8<G=:<E91;<7M@;;;>,:E;;:D;8;<<=:L;9;7;2;;"),
},
[39]={
["0X932B9BE7DE2F92F8"]=offsets("<K>;;E:-:1;F:??.;A7F>O;D3KB7;@41B8;@AD9);D@>8B;EA08G;E409L;C5*CG;E84?.;E;I9>;D?A;,;>:36=;E"),
["0XE3A6DDD7804AD39D"]=offsets("<,>+;E;)><;E"),
},
}
end)()

local Workers=(function()
return{
[1]={
["0X63EA2FF56E5369A3"]={-191,117,-90,-244,78,-89},
["0X95FF1A05C73046DD"]={32,-108,-50},
},
[2]={
["0X6F78DAF55B71A2A5"]={-60,39,-8,-2,111,-12,-123,-5,-8,-33,-9,-8,-45,-7,-8},
["0XEE3B7AFA573A8DC0"]={-84,-1,-8},
},
[3]={
["0X1FFE9A44D5F3D03A"]={-42,-21,-11,-139,-2,-10,-114,-1,-10},
["0X6CCA299C1F0295F1"]={-76,-18,-11,-57,-22,-10,116,32,19},
},
[4]={
["0XE8A11EA55C95E245"]={1,-64,-15,-53,88,-13,-98,79,-9,-94,131,-12},
},
[5]={
["0X930B25CFE2BD89F4"]={-279,135,-91,-272,143,-91},
["0X866DFBB27CA03A36"]={-256,123,-91},
},
[6]={
["0XD9CB08ECF7FE323D"]={-53,8,11,-25,94,11},
["0XA3D02CB148CF18ED"]={-46,-1,11},
},
[7]={
["0X40B008469FC51E25"]={-123,-107,-11},
["0X1AA94502406BDE34"]={148,-67,-1},
["0XCF9CC035C9B9A855"]={-123,-107,-11},
},
[8]={
["0X800926D99158B7F9"]={-14,94,7},
["0X8E4760DD33985E3B"]={-28,99,7,-156,18,-2,3,-39,7,-140,11,3,-15,36,7},
},
[9]={
["0X9ED89142AC2A8831"]={-235,208,41,-217,387,57},
["0XCA3B876E3426B423"]={-105,277,0},
["0X47A1C2F6AB0315FB"]={-105,277,0,-66,298,0},
},
[10]={
["0X4587DF88FA05E4BD"]={-187,-37,-3,331,-42,-7,390,-47,-8,270,-40,-20,261,-55,-6,62,-69,-14,50,-69,-11},
["0X76E2FF92F25766E0"]={261,-20,-11,252,-36,-13},
},
[11]={
["0X61DC03E7FFBA9BC1"]={-74,-36,-10,-62,-41,-10},
},
[12]={
["0X55B06DF102948978"]={-272,-89,-2,-38,-109,1,-177,47,0,-83,-74,-4,-89,-52,-5,-122,9,-5,-237,137,-2},
["0X0203E5BDBA01A90D"]={-287,-99,-2,-96,-41,0},
["0X7568460E94089706"]={-189,64,-2},
["0XAF9AEC68FB944609"]={-78,-153,-3},
},
[15]={
["0X92D5C4EDF3F8DDFF"]={-253,-481,37,360,-705,41,352,-709,41,382,-691,40},
["0X31409CE62C250BDE"]={-123,14,-21},
},
[16]={
["0X31409CE62C250BDE"]={-200,16,9,7,-56,9,-40,64,9,-180,-48,9},
["0XF24462A12A408EA6"]={-92,30,3},
["0XC2A2C04E6113020A"]={-60,8,10,-180,-48,9},
},
[17]={
["0X31409CE62C250BDE"]={19,-39,13},
["0X4D592C1D0EEE1699"]={-131,152,11,219,85,13},
},
[18]={
["0X26DC2F267B6062AB"]={140,329,23,131,313,23},
["0X981AF9CDFF8A08EC"]={13,402,-17,4,-94,-19,147,145,-17},
["0X31409CE62C250BDE"]={140,329,23},
},
[19]={
["0XDECB98BD9A020E26"]={-152,78,-11,-223,80,-26,-217,95,-24},
["0XDBB5E401898CC583"]={-128,66,-7,-49,444,-18},
["0X8C80750D8E0785FB"]={-237,91,-24},
},
[20]={
["0XE04258F0C2377648"]={154,-135,-22,359,114,-34},
["0X27B65CA068868BE3"]={604,-102,-31},
["0X8FB6208759584C7B"]={-245,241,-22,-223,246,-21,619,-99,-31},
},
[21]={
["0X5C015EE1ACD47D55"]={-135,-70,-5,-91,-26,-2,-96,38,-1,-96,-1,-2},
},
[22]={
["0XCBC4CF5546473906"]={-113,-38,5,-76,23,-5,-97,-104,3},
},
[23]={
["0XB91C290C0213096A"]={-282,359,-5,-276,313,-4,59,150,1,63,158,1,91,169,1},
},
[24]={
["0X108784DACF931E96"]={59,-255,-41,52,-242,-40,-97,3,-20,49,-255,-42,-224,285,-47,-244,282,-47,-51,-35,-3,-42,-28,-4,-46,-17,-3,131,-298,-79},
["0XB4CF8F8E15A66567"]={-203,276,-44,-146,259,-44,-217,-380,-44,58,-443,-42,-200,-365,-44,-109,-121,-44,-42,-264,-44,-137,107,-44,-54,-65,-73},
["0XC6B3819144CF441A"]={-59,10,-3},
},
[25]={
["0X4E466C41CCACE496"]={-41,62,-2,3,18,-2,-147,38,-14},
},
[26]={
["0XC8D89107F709DE03"]={-116,-43,38,24,85,-3,-284,-102,0,-289,-115,0},
},
[27]={
["0X80B1823F5EDC2F1D"]={-64,-17,-3,-86,-134,3,-88,-137,2,-188,-182,-5,-186,-192,-4,-101,-140,3,-110,-54,3},
["0X2A82E069456DD26B"]={-91,-145,3},
["0X00F91E15ECD4BD2C"]={-138,-127,3,-156,-116,3},
["0X732A84238D9C0E31"]={-132,-111,1},
},
[28]={
["0X4079B93F4028C7CC"]={7,120,-2,-56,18,-2},
["0XFCD23EC5ACACF007"]={42,170,-2,-40,18,-2},
},
[29]={
["0X1FBF3726A9B86031"]={-235,-22,0},
},
[30]={
["0X4079B93F4028C7CC"]={-111,-28,0,-106,-17,-5},
["0XFCD23EC5ACACF007"]={-43,71,-34,-49,71,-36},
},
[31]={
["0X6670E765613D7FD8"]={-169,-30,0,-99,-19,-1,-84,-72,1,-56,-84,1,-60,-23,0,-249,32,2},
},
[32]={
["0XCC812085A6EE9C11"]={-98,5,-13,-91,5,-11},
["0X4B70D0456ED3D8B5"]={10,191,-31,-370,-164,-25,-352,-141,-25,-363,-153,-23},
["0XC085CB203A733442"]={-386,-153,-26,-375,-146,-25},
},
[33]={
["0XF0CD97BB88DAE7D4"]={-108,340,6,-271,424,6,-259,388,6,-215,675,8},
["0XA65039ED20DA1F1F"]={-224,671,7},
},
[34]={
["0X65BFB5A2A3E9F9F2"]={-20,408,1,-686,386,2,-659,379,-12,-678,360,1},
["0X0C513E8F4B062843"]={-35,408,1,-133,307,-1,-297,189,-1,-267,324,-1,-121,410,-6,-90,272,-1},
["0X65AEE5151DF80C33"]={-295,320,-1,-320,462,-1,-420,568,-1},
},
[35]={
["0XAF5F9C9EB910F948"]={158,-160,35,-261,235,25,513,-1244,48,505,-1262,49},
},
[37]={
["0XBA44DC4F5F1521FA"]={2,34,-1,-100,-47,-4,-90,-23,-4},
["0XE06B49C0F202D12E"]={-24,-57,-1},
["0X424FC7F72D736DD8"]={-40,-22,-29},
["0XAC4F704F4B7536B6"]={-89,-41,-3},
},
[38]={
["0XCFEB96B30B150631"]={-130,3,-62,396,-286,-21,391,-294,-21,98,-93,-20,-151,-87,-20,88,-106,-20,-160,-96,-20,-168,-215,-42,-161,-221,-42},
},
[39]={
["0XCFEB96B30B150631"]={1,-99,-13,-53,-112,-10,-17,127,-14,67,150,-15,11,139,-15,43,161,-15,26,-107,-10,-57,-112,-10,-79,-109,-11,49,-113,-10},
["0X5DCEB5806DEA2EA4"]={64,-12,-11},
["0X9991F9D58F9087E5"]={-100,-29,-12,-29,33,-8,68,-1,-12},
},
}
end)()

local Kennels=(function()
return{
[4]={
["0X3CD15BC7AE86F886"]={118,183,-11},
},
[6]={
["0X93E7B25792C942F7"]={29,-38,-9},
},
[11]={
["0X3CD15BC7AE86F886"]={66,-45,-25},
},
[12]={
["0X93E7B25792C942F7"]={-108,-67,-8},
},
[16]={
["0X3CD15BC7AE86F886"]={-172,-136,3},
},
[19]={
["0X3CD15BC7AE86F886"]={41,-178,-17},
},
[21]={
["0X757D29DD008C9A10"]={-115,-40,-7},
},
[23]={
["0X72FA12A8666EFEF6"]={394,-293,-12},
["0X1CFE14F55D98CE23"]={377,-295,-12},
},
[29]={
["0X72FA12A8666EFEF6"]={-247,69,-5},
},
[33]={
["0X93E7B25792C942F7"]={-215,-33,6},
},
}
end)()

local LocalSpawns=(function()
local relation={Kingfishers=0x0072A73D,S4S=0x35ABD691,Guardia=0x2B2C5C38,
M7=0x618CAA60,Polilla=0x6548CAB1,PTT=0x701A77A4,FinalChapter=0x8C74960F,Kolt=0xCC7D7358}
local function locate(id,x,y,z)
local list=Anchors[id]
if not list then return end
local best,score=nil,12.5^2
x*=10 y*=10 z*=10
for k=1,#list,4 do
local dx,dy,dz=x-list[k+1],y-list[k+2],z-list[k+3]
local d=dx*dx+dy*dy+dz*dz
if d<score and math.abs(dz)<=9 then best,score=list[k],d end
end
return best
end
local function localSpawns(C,loaded,call,exists,dead,pos,closest,norm,log)
local L={locate=locate}
local pending,assigned,reported={},{},{}
local cleanup,n=0,0
local exterior,shift,nextCheck={},0,0
local crewId=0x4FC29B0A
local active,tried=false,false
local links={}
local refresh,protagonist=0,nil
local function valid(id)
return type(id)=="number" and id~=0 and id~=0x252FF97D
end
local function between(value,id)
call("PED::SET_RELATIONSHIP_BETWEEN_GROUPS","i32,u32,u32->",value,crewId,id)
if id~=crewId then call("PED::SET_RELATIONSHIP_BETWEEN_GROUPS","i32,u32,u32->",value,id,crewId)end
end
local function sync(player)
if links[player]~=1 then between(1,player)links[player]=1 end
local rivals,added=0,0
local function rival(id)
if links[id]==1 then return end
local ready=call("PED::_IS_REGISTERED_RELATIONSHIP_GROUP","u32->b",id)
if ready==false then links[id]=nil
elseif ready==true then
rivals+=1
if not links[id]then
between(5,id)links[id]=5 added+=1
end
end
end
for _,id in pairs(relation)do rival(id)end
rival(0x471C5F65)rival(0x7BA5D029)
return rivals,added
end
local function crew(me)
if active then return crewId end
local player=call("PED::GET_PED_RELATIONSHIP_GROUP_HASH","h->u32",me)
if not valid(player)then return end
if tried then return player end
tried=true
local out=buffer.create(4)
if call("PED::_IS_REGISTERED_RELATIONSHIP_GROUP","u32->b",crewId)==true
or call("PED::ADD_RELATIONSHIP_GROUP","u32,buf->b",crewId,out)~=true then
log("Crew using player affinity. Separate group unavailable.")
return player
end
active=true
between(1,crewId)
local rivals=sync(player)
protagonist=me
log("Crew affinity active / friendly to player / "..rivals.." rival groups")
return crewId
end
local wardrobe,turn={},0
function L.appearance(owner,slot,x,y)
local group=C.groups[owner]
local models=group and group.models
if not models then return end
local selected=slot~=1 and C.pickWoman(owner,math.floor(x*10)*65537+math.floor(y*10))
if owner==C.player and slot~=1 and#models>2 then
local count=#models-1
for _,p in ipairs(wardrobe)do
if p.x==x and p.y==y and loaded[p.id]then return p.id end
end
local wantWoman=selected~=nil
local choice,oldest,matched
for k=0,count-1 do
local id=models[2+(turn+k)%count]
if not loaded[id]then continue end
local matches=(C.womanModel(id)~=nil)==wantWoman
if matched and not matches then continue end
local last=0
for j,p in ipairs(wardrobe)do if p.id==id then last=j end end
if not choice or(matches and not matched)or last<oldest then
choice,oldest,matched=id,last,matches
end
end
if choice then
turn=(turn+1)%count
if#wardrobe>=48 then table.remove(wardrobe,1)end
table.insert(wardrobe,{x=x,y=y,id=choice})
return choice
end
return nil
end
if selected and loaded[selected]then return selected end
if loaded[models[slot]]then return models[slot]end
local count=#models-1
if count<1 then return end
local first=math.floor(math.abs(x*7+y*11))%count
for k=0,count-1 do
local id=models[2+(first+k)%count]
if loaded[id]then return id end
end
end
local function authored(source,i,id,x,y,z,radius,floor)
local layout,p=source[i],C.sites[i]
local v=layout and layout[id]
if not v or not p or p.retired or not z then return false end
local nearest
for k=1,#v,3 do
local dx,dy,dz=x-p.x-v[k]/10,y-p.y-v[k+1]/10,z-p.z-v[k+2]/10
local d=dx*dx+dy*dy+dz*dz
if math.abs(dz)<=floor and d<=radius*radius and(not nearest or d<nearest)then nearest=d end
end
return nearest~=nil,nearest
end
function L.authored(i,id,x,y,z)
return authored(Residents,i,id,x,y,z,4,1.25)
end
function L.swap(w,q,site,spec)
local b=w.bases[site]
if not b or C.sites[site].owner~=spec.owner or b.owner==spec.owner then return end
if b.vacantUntil then return "block" end
if w.war and w.war.site==site and w.war.attacker==spec.owner then return end
if L.independent and b.owner==C.player then return "block" end
local id=L.appearance(b.owner,spec.slot,q.x,q.y)
local original=q.original_model or q.model
local source=if original then norm(original)else nil
if#pending<32 and(id or(b.owner==C.player and source))then
table.insert(pending,{x=q.x,y=q.y,z=q.z,model=if id then norm(id)else source,original=source,
site=site,owner=b.owner,untilTime=w.t+(if b.owner==C.player then 3.5 else 1.5)})
end
return id or "block"
end
local function same(h,row)
return exists(h)and norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))==row.model
end
local function postGroup(owner)
return if owner=="Independent" then 0xB85C6736 else relation[owner]
end
local function belongs(id,owner)
return valid(id)and(id==postGroup(owner)or(owner=="Independent" and id==0xB94FC338)
or(owner=="PTT" and(id==0x471C5F65 or id==0x7BA5D029)))
end
local current="PED::GET_PED_RELATIONSHIP_GROUP_HASH"
local setGroup="PED::SET_PED_RELATIONSHIP_GROUP_HASH"
local default="PED::GET_PED_RELATIONSHIP_GROUP_DEFAULT_HASH"
local setDefault="PED::SET_PED_RELATIONSHIP_GROUP_DEFAULT_HASH"
local wear,nextDress={},0
local fitting
local function release(copy)
if copy then call("MISC::_RELEASE_OUTFIT_COLLECTION","i32->",copy.id)end
end
local function copyLook(h)
local id=call("MISC::_REQUEST_OUTFIT_COLLECTION","->i32")
if type(id)~="number" or id<=0 then return end
local copy={id=id}
if call("MISC::_COPY_PED_OUTFIT_TO_COLLECTION","h,i32->b",h,id)==true and
call("VISE::_LOAD_OUTFIT_COLLECTION","i32->b",id)==true then return copy end
release(copy)
end
local function ready(copy)
local req=copy.req or call("MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION","i32->h",copy.id)
if type(req)~="string" or#req~=16 or req==string.rep("\0",16)then return false end
copy.req=req
return call("MISC::_HAS_OUTFIT_REQUEST_LOADED","h->b",req)==true
end
local function apply(h,copy)
return call("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED","h,h,b->b",h,copy.req,false)==true
end
local function undo(row)
local copy=row.uniform
if not copy then return end
if same(row.h,row)and dead(row.h)==false and ready(copy)then apply(row.h,copy)end
release(copy)
row.uniform=nil
end
local function cancelFit()
if not fitting then return end
release(fitting.original)release(fitting.new)
fitting=nil
end
function L.endDress()
cancelFit()
for _,row in ipairs(wear)do undo(row)end
table.clear(wear)nextDress=0
end
local function eligible(a,s,rt)
local h=a.h
return a.transferred and a.oldPost and a.staff and a.owner==s.owner and a.group
and not(a.identity and(a.identity.recruited or a.identity.tier))
and not a.down and not a.prone and not a.uniform and h~=rt.me and h~=rt.focus
and not(rt.guard and rt.guard.h==h)and s.roster[h]==a and same(h,a)and dead(h)==false
and call(current,"h->u32",h)==a.group and call("PED::IS_PED_HUMAN","h->b",h)==true
and call("PED::IS_PED_A_PLAYER","h->b",h)==false and call("PED::_IS_PED_A_COP","h->b",h)==false
and(not s.named or not s.named(h))
end
local function dress(w,rt)
if w.t<nextDress then return end
local s=rt.scene
nextDress=w.t+.5
if not s or not s.oldPosts or s.handoff or s.alert or s.battle or w.claim
or w.bases[s.i].owner~=s.owner or(rt.x-s.center.x)^2+(rt.y-s.center.y)^2>170^2 then
cancelFit()return
end
if fitting then
local a=fitting.row
if fitting.scene~=s or fitting.expires<w.t then cancelFit()return end
if not ready(fitting.original)or not ready(fitting.new)then nextDress=w.t+.1 return end
if eligible(a,s,rt)and apply(a.h,fitting.new)then
a.uniform=fitting.original fitting.original=nil
a.dressedAs=fitting.model
table.insert(wear,a)
if#wear==1 then log("Owner outfit applied / "..s.center.label.." / "..s.owner)end
end
cancelFit()
return
end
if#wear>=12 then return end
local waiting=false
for _,a in ipairs(s.oldPosts)do
if not a.uniform and not a.down and(a.fitAttempts or 0)<2 then waiting=true break end
end
if not waiting then return end
local donor,gender,donorModel
local models=C.groups[s.owner].models
local borrowed={}
if s.owner==C.player then
for _,a in ipairs(wear)do
if a.dressedAs then borrowed[a.dressedAs]=true end
end
end
local function consider(h)
if h==rt.me or not exists(h)then return end
local id=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))
if borrowed[id]then return end
for _,m in ipairs(models)do
if id==norm(m)and dead(h)==false and call("PED::IS_PED_HUMAN","h->b",h)==true then
donor=h donorModel=id gender=call("PED::IS_PED_MALE","h->b",donor)
break
end
end
end
for _,a in ipairs(rt.actors)do
if a.owner~=s.owner or a.down or a.oldPost or a.role=="raider" then continue end
consider(a.h)
if donor then break end
end
if not donor then
for h,a in pairs(assigned)do
if a.site==s.i and a.owner==s.owner and a.group and same(h,a)
and call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)==false then
consider(h)
if donor then break end
end
end
end
if not donor or type(gender)~="boolean" then nextDress=w.t+1 return end
for _,a in ipairs(s.oldPosts)do
if(a.fitAttempts or 0)>=2 or not eligible(a,s,rt)
or call("PED::IS_PED_MALE","h->b",a.h)~=gender then continue end
a.fitAttempts=(a.fitAttempts or 0)+1
local original=copyLook(a.h)
if not original then return end
local new=copyLook(donor)
if not new then release(original)return end
fitting={original=original,new=new,row=a,scene=s,expires=w.t+5,model=donorModel}
nextDress=w.t+.1
return
end
nextDress=w.t+2
end
local eventBlock="PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS"
local function atRest(a)
if call("PED::_GET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h->b",a.h)==false then
call(eventBlock,"h,b->",a.h,true)
a.postBlock=true
end
end
local function unblock(a)
if a.postBlock then
call(eventBlock,"h,b->",a.h,false)
a.postBlock=nil
end
end
function L.ready(a)
if not a.station and not a.raidOrders and a.postBlock and same(a.h,a)then unblock(a)end
end
local function protectFriends(a)
if not a.homePost then return end
local enabled=call("PED::GET_PED_CONFIG_FLAG","h,i32->b",a.h,33)
if a.attackFriends==nil then a.attackFriends=enabled end
if enabled==true then call("PED::SET_PED_CONFIG_FLAG","h,i32,b->",a.h,33,false)end
end
local function restore(h,row)
undo(row)
if not same(h,row)then return end
unblock(row)
row.raidOrders=nil
if row.attackFriends==true then call("PED::SET_PED_CONFIG_FLAG","h,i32,b->",h,33,true)end
row.attackFriends=nil
if not(row.prior or row.baseGroup)then return end
local own=call(current,"h->u32",h)==row.group
if row.baseGroup and call(default,"h->u32",h)==row.group then
call(setDefault,"h,u32->",h,row.baseGroup)
end
if own and row.prior then
call(setGroup,"h,u32->",h,row.prior)
end
end
L.restore=restore
local postId=0x7E003FD0 -- joaat("in_perpetuity_station")
local started,owned,linked,checkAt=false,false,nil,0
function L.prepare(rt,t)
if not rt.asyncCandidates or not rt.me or(rt.me==linked and t<checkAt)then return end
checkAt=t+5
local player=call(current,"h->u32",rt.me)
if not valid(player)or player==postId then return end
if not started then
started=true
local out=buffer.create(8)
local registered="PED::_IS_REGISTERED_RELATIONSHIP_GROUP"
if call(registered,"u32->b",postId)==false
and call("PED::ADD_RELATIONSHIP_GROUP","u32,buf->b",postId,out)==true then
owned=buffer.readu32(out,0)==postId or call(registered,"u32->b",postId)==true
if owned then call("PED::SET_RELATIONSHIP_BETWEEN_GROUPS","i32,u32,u32->",1,postId,postId)end
end
log(if owned then "Private site group ready" else "Private group unavailable / independent staff only")
end
if owned and(linked~=rt.me or L.playerGroup~=player)then
call("PED::SET_RELATIONSHIP_BETWEEN_GROUPS","i32,u32,u32->",3,postId,player)
end
linked=rt.me L.playerGroup=player
if rt.staffCandidates then return end
L.independent=true rt.independent=true
rt.staffCandidates=function(model)
local before,invalid=nil,false
return function(x,y,z,r)
if invalid then return{}end
local rows=rt.candidates(x,y,z,r+1)
if not before then
if not rows then invalid=true return{}end
before={}
for _,h in ipairs(rows)do before[h]=true end
return rows
end
local found
for _,h in ipairs(rows or{})do
if before[h]or h==rt.me or(rt.guard and h==rt.guard.h)
or(rt.scene and rt.scene.roster[h])or(rt.outside and rt.outside[h])
or not exists(h)or dead(h)~=false
or norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))~=norm(model)then continue end
local u,v,k=pos(h)
if not k or(x-u)^2+(y-v)^2+(z-k)^2>r*r then continue end
if found or call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=false
or call("PED::IS_PED_A_PLAYER","h->b",h)~=false
or call("PED::_IS_PED_A_COP","h->b",h)~=false
or(rt.namedResident and rt.namedResident(h))then invalid=true return{}end
found=h
end
return if found then{found}else{}
end
end
end
function L.post(q,i,original)
return authored(Residents,i,original,q.x,q.y,q.z,.75,.75)
end
local function isolate(a,me)
local h=a.h
if h==me or not same(h,a)or dead(h)~=false then return false end
local id=if owned then postId else L.playerGroup
if not valid(id)or id==0 then return false end
local previous=call(current,"h->u32",h)
if not valid(previous)then return false end
if not a.prior and previous~=id then a.prior=previous end
local base=call(default,"h->u32",h)
if valid(base)and base~=id then
a.baseGroup=a.baseGroup or base
call(setDefault,"h,u32->",h,id)
end
if previous~=id then call(setGroup,"h,u32->",h,id)end
a.group=id
protectFriends(a)
if call("PED::_GET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h->b",h)~=true then
call(eventBlock,"h,b->",h,true)a.postBlock=true
end
return call(current,"h->u32",h)==id and(not owned
or call("PED::GET_RELATIONSHIP_BETWEEN_PEDS","h,h->i32",h,me)==3)
end
function L.standby(s,h,me)
if not s.hold then s.hold={}end
if s.hold[h]then return end
local row={h=h,model=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h)),homePost=true}
s.hold[h]=row
isolate(row,me)
end
function L.allow(a,me,scene,target)
if not a.station then return true end
if not scene or scene.owner~=C.player or scene.i~=a.site or a.dog or a.resident or a.down or a.prone or a.killed
or scene.roster[a.h]~=a or(scene.hold and scene.hold[target])then return false end
if not exists(target)or dead(target)~=false or call("PED::IS_PED_A_PLAYER","h->b",target)~=false then return false end
local enemy=scene.roster[target]
if enemy and(enemy.owner~=scene.battle or enemy.role~="raider" or enemy.down or enemy.prone or enemy.killed
or(enemy.raidModel and norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",target))~=norm(enemy.raidModel)))then return false end
local ok=isolate(a,me)
if not ok and not a.reportedHold then
a.reportedHold=true
log("Station holding fire / "..scene.center.label.." / relationship not confirmed")
end
return ok
end
local function recognizePlayer(a,me)
if not a.homePost then return end
local id=call(current,"h->u32",me)
if valid(id)and id~=crewId then
a.group=id
end
end
function L.affinity(a,h,me,site,managed,recruit)
a.site=site
if a.homePost and L.independent then
a.station=true
a.model=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))
isolate(a,me)
return
end
local prior=call(current,"h->u32",h)
if not managed and call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=false then return end
if managed and(a.transferred or a.owner==C.player)and not a.model then
a.model=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))
end
if not valid(prior)then return end
local group
if a.owner==C.player then
group=crew(me)
elseif recruit or belongs(prior,C.sites[site].owner)then
group=postGroup(a.owner)
end
if not valid(group)or(group==prior and a.owner~=C.player and not a.transferred)then return end
local model=norm(a.model or call("ENTITY::GET_ENTITY_MODEL","h->u64",h))
if model=="" then return end
a.model=model a.prior=if prior~=group or a.homePost then prior else nil a.group=group
recognizePlayer(a,me)
protectFriends(a)
if a.transferred or a.owner==C.player then
a.origin=C.sites[site].owner
local old=call(default,"h->u32",h)
if valid(old)then
if old~=a.group or a.homePost then a.baseGroup=old end
if old~=a.group then call(setDefault,"h,u32->",h,a.group)end
end
end
call(setGroup,"h,u32->",h,a.group)
end
local emptyTarget=string.rep("\0",16)
local function settle(a,me,t,NPC,hostile)
local h=a.h
local warning,suspicion=false,nil
if not hostile then
suspicion=call("PLAYER::_GET_SUSPICION_LEVEL_OF_PED","h->f32",h)
warning=(type(suspicion)=="number" and suspicion>0)
or call("PED::IS_PED_RESPONDING_TO_THREAT","h->b",h)==true
or(call("PED::_HAS_PED_BEEN_ALERTED","h->b",h)==true
and call("PED::_ARE_PED_AWARE_OF_ENTITY","h,h->b",h,me)==true)
if not warning and a.alertAt then
if a.warnedAt and t-a.warnedAt>2 then a.warnedAt=nil end
return
end
if warning and a.warnedAt and t-a.warnedAt<.8 then return end
if call("PED::IS_PED_INCAPACITATED","h->b",h)==true or(warning and call("PED::IS_PED_RAGDOLL","h->b",h)==true)then return end
end
if hostile or warning then
local first=warning and not a.warnedAt
if warning then
if a.warnedAt and t-a.warnedAt<=2 then
if not a.repeatAlert then
local who=a.identity and a.identity.name or(if a.dog then "dog" else "guard")
log("Warning returned / "..C.sites[a.site].label.." / "..who.." / "..tostring(a.model)
.." / group "..tostring(call(current,"h->u32",h)).." / suspicion "..tostring(suspicion))
a.repeatAlert=true
end
end
a.warnedAt=t
if a.homePost and not first then return end
call("PED::_REMOVE_TARGET","h,h->",h,me)
end
if not a.dog or first or(hostile and not a.interruptedAt)then
call("PED::_STOP_PED_SCRIPTED_REACTION","h->",h)
call("TASK::_CLEAR_PED_REACTION_TASK","h->",h)
end
if first and a.dog and not a.interruptedAt then NPC.clear_tasks(h,false)end
end
call("PED::_SET_GUARD_ALERTNESS","h,i32->",h,0)
call("PED::SET_PED_ALERTNESS","h,i32->",h,0)
a.alertAt=t
end
function L.duty(a,me,t,NPC,roster,dogs,rt)
local h=a.h
local crewPost=a.owner==C.player
if not h or h==me or(rt and rt.guard and rt.guard.h==h)then return end
if a.station then
if t>=(a.stationCheck or 0)then
a.stationCheck=t+1.5
isolate(a,me)
end
return
end
if not a.group and a.site and a.model and a.model~="" and t>=(a.checkAt or 0)then
a.checkAt=t+(if a.homePost then .1 else .5)
if same(h,a)then L.affinity(a,h,me,a.site,true,true,rt and rt.scene and rt.scene.battle)end
end
if not a.group and not(crewPost and a.model and a.site)then return end
if not a.transferred and not a.calm and not a.homePost then
if t<(a.watchAt or 0)then return end
a.watchAt=t+.25
end
if not same(h,a)then return end
local target=call("PED::GET_CURRENT_TARGET_FOR_PED","h->h",h)
if target==emptyTarget then target=nil end
local car=rt and rt.car
local body=rt and rt.guard and rt.guard.h
if a.dog or(crewPost and target~=me and not a.against)then
local melee=call("PED::GET_MELEE_TARGET_FOR_PED","h->h",h)
if melee and melee~=emptyTarget and(not target or melee==me or melee==body or roster[melee])then target=melee end
end
local ally=roster[target]or(dogs and dogs[target])or(rt and rt.outside and rt.outside[target])
local direct=crewPost and target~=nil and(target==me or target==car or target==body)
local own=crewPost and not direct and not ally and(not a.against or target~=a.against)
local holding=crewPost and a.against and t<(a.defenseUntil or 0)
and exists(a.against)and dead(a.against)==false
local defending=own and(target or a.intruder or holding or(a.against and t<(a.nextTask or 0)))
local busy=crewPost and(a.intruder or holding or(a.dog and t<(a.defenseUntil or 0))or(a.against and t<(a.nextTask or 0))
or(rt and rt.scene and rt.scene.i==a.site and rt.scene.battle)or(target and not direct and(not ally or ally.owner~=a.owner)))
local scene=rt and rt.scene
local raid=crewPost and a.homePost and not a.dog and scene and scene.i==a.site
and scene.owner==C.player and scene.battle and(roster[h]==a or assigned[h]==a)
local changed=(raid==true)~=(a.raidOrders==true)
a.raidOrders=raid
if busy and a.postBlock and not raid then L.ready(a)end
local post=crewPost and a.group and(a.homePost or a.transferred or assigned[h]==a)and not busy
local quiet=post and not target
if direct and busy and not a.dog and call("PED::IS_PED_SHOOTING","h->b",h)~=true
and call("PED::GET_MELEE_TARGET_FOR_PED","h->h",h)~=target
and call("PED::IS_PED_IN_COMBAT","h,h->b",h,target)~=true
and call("PED::_IS_PED_TARGETTING_ENTITY","h,h,b->b",h,target,false)~=true then
direct=false
end
if own then target=me end
local hostile=direct or(own or(ally and not ally.down and ally.owner==a.owner and exists(target)))
and(not defending and call("PED::IS_PED_IN_COMBAT","h,h->b",h,target)==true
or call("PED::_IS_PED_TARGETTING_ENTITY","h,h,b->b",h,target,false)==true)
if not changed and not hostile and not a.calm and not(a.homePost and not busy and a.wasBusy)and(not a.group or t<(a.groupAt or 0))then return end
local id=call(current,"h->u32",h)
local original=id==a.group or id==a.prior or id==a.baseGroup or belongs(id,a.origin)or(crewPost and id==crewId)
if not original and a.homePost and(id==0xB85C6736 or id==0xB94FC338)then
local base=call(default,"h->u32",h)
original=valid(base)and(base==a.group or base==a.baseGroup or belongs(base,a.origin))
end
if not original and not raid and not(crewPost and hostile)then
L.ready(a)
return
end
if raid or(post and(a.transferred or assigned[h]==a))then atRest(a)end
if a.interruptedAt and not hostile and t-a.interruptedAt>2 then a.interruptedAt=nil end
if not hostile and a.calm then
if not a.confirmed then
log("Friendly targeting stopped / "..C.sites[a.site].label.." / "..(if a.dog then "dog" else "guard"))
a.confirmed=true
end
a.calm=nil a.reissued=nil
end
a.wasBusy=busy
a.groupAt=t+(if a.homePost then .2 elseif crewPost then .5 else 1)
if busy then a.warnedAt=nil end
if a.group then
local previous=a.group
recognizePlayer(a,me)
protectFriends(a)
local base=call(default,"h->u32",h)
if valid(base)and base~=a.group and(base==previous or base==a.baseGroup or belongs(base,a.origin)or
(crewPost and(base==crewId or base==a.prior or hostile or raid or(a.homePost and(base==0xB85C6736 or base==0xB94FC338)))))then
a.baseGroup=a.baseGroup or base
call(setDefault,"h,u32->",h,a.group)
end
if id~=a.group and valid(id)then
a.prior=a.prior or id
call(setGroup,"h,u32->",h,a.group)
end
end
if quiet and not hostile and t>=(a.reactionAt or 0)then
a.reactionAt=t+.5
settle(a,me,t,NPC,false)
end
if hostile and not a.prone and call("PED::IS_PED_INCAPACITATED","h->b",h)~=true
and call("PED::IS_PED_RAGDOLL","h->b",h)~=true then
local continuous=a.calm==target and a.observedAt and t-a.observedAt<.65
a.observedAt=t
if continuous and a.reissued and t<(a.retryRemove or 0)then return end
call("PED::_REMOVE_TARGET","h,h->",h,target)
a.retryRemove=t+.3
local recent=continuous or(a.lastFriendly==target and a.interruptedAt and t-a.interruptedAt<.45)
if recent and raid and t-a.interruptedAt>=1 and call("PED::IS_PED_SHOOTING","h->b",h)==true then recent=false end
if not recent then
if t>=(a.reportAt or 0)then
log("Interrupting friendly target / "..C.sites[a.site].label.." / "..a.owner.." / "..(if target==me then "player" elseif target==body then "bodyguard" elseif target==car then "vehicle" else "ally"))
a.reportAt=t+10
end
if crewPost then settle(a,me,t,NPC,true)end
NPC.clear_tasks(h,true)
a.against=nil a.nextTask=nil
a.interruptedAt=t a.lastFriendly=target a.reissued=nil
local foe=raid and roster[a.objective]
if foe and foe.role=="raider" and foe.owner==scene.battle and foe.owner~=a.owner
and foe.h==a.objective and foe.h~=me and foe.h~=body and foe.h~=car
and not(foe.down or foe.prone or foe.killed)and exists(foe.h)and dead(foe.h)==false
and foe.raidModel and norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",foe.h))==norm(foe.raidModel)
and call("PED::IS_PED_INCAPACITATED","h->b",foe.h)==false and NPC.set_combat_target(h,foe.h)then
a.against=foe.h a.nextTask=t+2.75 a.defenseUntil=t+5
end
elseif a.calm==target and not a.reissued then
a.reissued=true
if not a.persisted then
log("Friendly target persisted / "..C.sites[a.site].label.." / "..(if a.dog then "dog" else "guard"))
a.persisted=true
end
if not a.dog and not busy then
call("TASK::TASK_STAND_STILL","h,i32->",h,600)
end
end
a.calm=target
end
end
local kennels={[4]=1,[6]=2,[11]=1,[12]=1,[16]=1,[19]=1,[21]=1,[23]=2,[29]=1,[33]=2}
function L.posts(s,rt,roles,register,named)
local layout=Residents[s.i]
local center=s.center
if not layout then return end
local original=s.owner==center.owner
local points={}
local workers=Workers[s.i]or{}
local function appendPoints(list)
for _,offsets in pairs(list or{})do
for k=1,#offsets,3 do
table.insert(points,{x=center.x+offsets[k]/10,y=center.y+offsets[k+1]/10,z=center.z+offsets[k+2]/10})
end
end
end
local uniforms={}
if s.owner==C.player then
for _,model in ipairs(C.groups[C.player].models)do uniforms[norm(model)]=true end
for _,model in ipairs(C.groups[C.player].legacy or{})do uniforms[norm(model)]=true end
end
for id,offsets in pairs(layout)do
local spec=roles[id]
if not spec or spec.owner~=center.owner then continue end
for k=1,#offsets,3 do
table.insert(points,{x=center.x+offsets[k]/10,y=center.y+offsets[k+1]/10,z=center.z+offsets[k+2]/10})
end
end
appendPoints(workers)
local kennelStart=#points
if not original then appendPoints(Kennels[s.i])end
local kennelCount=#points-kennelStart
local kennelTurn=0
if#points==0 then return end
s.named=named
local cursor,reportedPost=0,false
local nextSweep,offset,cluster=0,0,0
local dogs=not original and kennels[s.i]
local unmatchedDog=false
local function nearPost(x,y,z,range,floor)
for _,p in ipairs(points)do
if math.abs(z-p.z)<=floor and(x-p.x)^2+(y-p.y)^2+(z-p.z)^2<=range^2 then return true end
end
return false
end
local function previous(h,uniform)
local id=call(current,"h->u32",h)
if belongs(id,center.owner)then
if not uniform then
local base=call(default,"h->u32",h)
for owner,group in pairs(relation)do
if base==group and owner~=center.owner then return false end
end
end
return true
end
if s.battle==center.owner or(id~=0xB85C6736 and id~=0xB94FC338)then return false end
local base=call(default,"h->u32",h)
return belongs(base,center.owner)or(uniform and(base==id or not valid(base)))
end
local function pendingWave()
return s.battle==center.owner and(not s.wave or s.wave:pending_count()>0)
end
local function staffDuringRaid(h)
return s.battle~=center.owner and s.battle~=C.player
and call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)==true and previous(h,true)
end
local function missed(h,id,x,y,z)
if not named or original or(not layout[id]and not workers[id]and not roles[id])
or(roles[id]and roles[id].owner~=center.owner and roles[id].owner~="Independent")
or(x-center.x)^2+(y-center.y)^2>85^2 or math.abs(z-center.z)>15 then return end
local key=s.i..id
if reported[key]or named(h)or dead(h)~=false then return end
reported[key]=true
log(string.format("Unassigned post / %s / %s / %.1f, %.1f, %.1f / group %s / scripted %s / raid %s",
center.label,id,x-center.x,y-center.y,z-center.z,tostring(call(current,"h->u32",h)),
tostring(call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)),tostring(s.battle)))
end
local function room()
if#rt.actors<32 then return true end
if#rt.actors>=64 then return false end
local live=0
for _,a in ipairs(rt.actors)do
if not a.down and a.role~="raider" then live+=1 end
end
return live<32
end
function s.bind(h,model,x,y,z)
if not z or model=="" or h==rt.me or(s.hold and s.hold[h])or s.roster[h]or(rt.guard and rt.guard.h==h)or assigned[h]then return end
if dogs and Species[model]=="Dog" then
if dogs==0 or(s.dogs and s.dogs[h])or s.battle==center.owner or not named
or not nearPost(x,y,z,if s.owner==C.player then 10 else 5,1.25)
or dead(h)~=false or call("PED::IS_PED_HUMAN","h->b",h)~=false
or call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=true
or named(h,model)then return end
local exact=authored(Kennels,s.i,model,x,y,z,5,1.25)
local function scriptedDog()
if not exact or s.owner~=C.player or s.battle then return false end
local id=call(current,"h->u32",h)
if not valid(id)or id==call(current,"h->u32",rt.me)then return false end
for faction,g in pairs(relation)do
if id==g and faction~=center.owner then return false end
end
return true
end
if not previous(h,nearPost(x,y,z,5,1.25))and not scriptedDog()then
if not unmatchedDog and s.owner==C.player then
unmatchedDog=true
log("Unmatched scripted dog / "..center.label.." / "..model.." / group "
..tostring(call(current,"h->u32",h)).." / default "..tostring(call(default,"h->u32",h)))
end
return
end
local row={h=h,owner=s.owner,transferred=true,dog=true,homePost=s.owner==C.player}
L.affinity(row,h,rt.me,s.i,true,true,s.battle)
if row.group then
s.dogs=s.dogs or{}
s.dogs[h]=row
dogs-=1
log("Guard dog / "..center.label.." / "..s.owner)
end
return
end
if Species[model]or not room()then return end
if original and not workers[model]then return end
local spec=roles[model]
if uniforms[model]and center.compound and(not s.battle or staffDuringRaid(h))then
if not nearPost(x,y,z,1.5,1)or dead(h)~=false or call("PED::IS_PED_HUMAN","h->b",h)~=true
or call("PED::IS_PED_A_PLAYER","h->b",h)~=false or call("PED::_IS_PED_A_COP","h->b",h)~=false
or not previous(h,false)
or(named and named(h))then return end
register(s,h,s.owner,"guard",true,true)
return s.roster[h]
end
if not original and not layout[model]and not workers[model]and named and center.compound
and(not spec or spec.owner==center.owner or spec.owner=="Independent")
and not pendingWave()and nearPost(x,y,z,2,1)
and call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)==true
and call("PED::IS_PED_HUMAN","h->b",h)==true and dead(h)==false
and call("PED::IS_PED_A_PLAYER","h->b",h)==false and call("PED::_IS_PED_A_COP","h->b",h)==false then
local personal,label=named(h)
local id=call(current,"h->u32",h)
if personal then return end
if(label==center.owner or label=="Independent")
and(belongs(id,center.owner)or id==0xB85C6736 or id==0xB94FC338)then
local prior=call(default,"h->u32",h)
for team,g in pairs(relation)do if team~=center.owner and prior==g then return end end
register(s,h,s.owner,"guard",true,true)
return s.roster[h]
end
end
if spec and spec.owner~=center.owner then return end
if workers[model]and center.compound then
if dead(h)~=false or not named or named(h)or call("PED::IS_PED_HUMAN","h->b",h)~=true
or call("PED::IS_PED_A_PLAYER","h->b",h)~=false or call("PED::_IS_PED_A_COP","h->b",h)~=false then return end
local scripted=call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)
local near=authored(Workers,s.i,model,x,y,z,if scripted then 7 else 2.5,1.45)
if original and(not scripted or not authored(Workers,s.i,model,x,y,z,2,1))then return end
if s.battle and(pendingWave()or not scripted or not near)then return end
local affiliated=previous(h,true)
if not near and not(scripted and affiliated and nearPost(x,y,z,6,1.25))then
missed(h,model,x,y,z)
return
end
if not affiliated then
if not scripted or not near or Ambient[model]then return end
local group=call(current,"h->u32",h)
if not valid(group)or group==call(current,"h->u32",rt.me)then return end
for faction,id in pairs(relation)do
if group==id and faction~=center.owner then return end
end
elseif not scripted and(scripted~=false or Ambient[model])then return end
register(s,h,s.owner,"guard",true,true)
local worker=s.roster[h]
if worker then worker.staff=true end
if worker and not s.workerSeen then
log("Site worker / "..center.label.." / "..model)
s.workerSeen=true
end
return worker
end
local near,dist=L.authored(s.i,model,x,y,z)
if not near then
local uniform=layout[model]~=nil
if not center.compound or not named or pendingWave()
or(not uniform and(s.battle or not relation[center.owner]))
or not nearPost(x,y,z,if uniform then 12 elseif spec then 5 else 2.5,1)
or call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=true
or not previous(h,spec~=nil)or call("PED::IS_PED_HUMAN","h->b",h)~=true
or call("PED::IS_PED_A_PLAYER","h->b",h)~=false or call("PED::_IS_PED_A_COP","h->b",h)~=false then
missed(h,model,x,y,z)
return
end
end
if dead(h)~=false or call("PED::IS_PED_A_PLAYER","h->b",h)==true or call("PED::_IS_PED_A_COP","h->b",h)==true then return end
local scripted=call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)
if scripted==false then
if not dist or pendingWave()or(dist>2.5^2 and not previous(h,true))then return end
end
if scripted~=false then
if not scripted or not center.compound or not postGroup(center.owner)
or(s.battle==center.owner and s.wave and s.wave:pending_count()>0)
or not previous(h,spec~=nil)then return end
end
if named and named(h)then return end
register(s,h,s.owner,if s.owner~=C.player and not scripted and spec.slot==1 then "officer" else "guard",true,true)
local row=s.roster[h]
if row and row.staff and row.transferred and row.model==model then
row.oldPost=true
s.oldPosts=s.oldPosts or{}
table.insert(s.oldPosts,row)
end
if s.roster[h]and not reportedPost then
reportedPost=true
log("Resident confirmed / "..center.label.." / "..s.owner.." / authored post")
end
return s.roster[h]
end
local bind,fighters=s.bind,{}
function s.bind(h,model,x,y,z)
local row=bind(h,model,x,y,z)
if not row and s.owner~=C.player and not s.battle and not s.closed and z and not fighters[h]and not s.roster[h]and not Species[model]
and(x-center.x)^2+(y-center.y)^2<=85^2 and math.abs(z-center.z)<=15 and dead(h)==false
and call("PED::IS_PED_HUMAN","h->b",h)==true and call("PED::IS_PED_A_PLAYER","h->b",h)==false
and call("PED::_IS_PED_A_COP","h->b",h)==false and call("PED::IS_PED_IN_COMBAT","h,h->b",h,rt.me)==true then
local id=call(current,"h->u32",h)
if belongs(id,s.owner)or id==0xB85C6736 or id==0xB94FC338 then fighters[h]={model=model}end
end
return row
end
function s.others()
local n=0
for h,row in pairs(fighters)do
if s.roster[h]or not same(h,row)or dead(h)~=false or call("PED::IS_PED_INCAPACITATED","h->b",h)==true then fighters[h]=nil
else n+=1 end
end
return n
end
function s.probePosts()
if s.dogs then
for h,row in pairs(s.dogs)do
if not same(h,row)then s.dogs[h]=nil dogs+=1
elseif dead(h)==true then
restore(h,row)
s.dogs[h]=nil dogs+=1
end
end
end
local near=closest(rt.x,rt.y,rt.z,28,true)
if near and not s.roster[near]and exists(near)then
s.bind(near,norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",near)),pos(near))
end
local occluded
for _=1,math.min(#points,if reportedPost then 3 else 5)do
cursor=cursor%#points+1
local p=points[cursor]
local h=closest(p.x,p.y,p.z,5,true)
if h and not s.roster[h]and exists(h)then
s.bind(h,norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h)),pos(h))
end
if h and not occluded then occluded=p end
end
local now=s.postAt or 0
local looking=dogs and dogs>0
if rt.candidates and now>=nextSweep and(looking or(not original and room())or(occluded and room()))then
nextSweep=now+(if looking then .5 else .75)
local p=occluded
if looking or not p or(not original and cluster%3==2)then
cluster+=1
if looking and kennelCount>0 and cluster%3==1 then
kennelTurn=kennelTurn%kennelCount+1
p=points[kennelStart+kennelTurn]
else
p=if cluster%2==1 and(rt.x-center.x)^2+(rt.y-center.y)^2<50^2 then rt
else points[1+math.floor(cluster/2)%#points]
end
end
if not looking then cluster+=1 end
local batch=rt.candidates(p.x,p.y,p.z,if looking or not original then 16 else 8)
if not batch or#batch==0 then return end
local budget=math.min(6,#batch)
for k=1,budget do
local h=batch[(offset+k-1)%#batch+1]
if h==rt.me or s.roster[h]or(s.dogs and s.dogs[h])or
(rt.guard and rt.guard.h==h)or not exists(h)then continue end
local id=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))
if layout[id]or uniforms[id]or(dogs and Species[id]=="Dog")
or workers[id]or(not original and center.compound and not s.battle)then
s.bind(h,id,pos(h))
end
end
offset=(offset+budget)%#batch
end
end
end
local streets={}
for model,v in pairs(Anchors or{})do
for k=1,#v,4 do
local i=v[k]
streets[i]=streets[i]or{}
table.insert(streets[i],{site=i,original=model,model=model,owner=C.player,
x=v[k+1]/10,y=v[k+2]/10,z=v[k+3]/10})
end
end
function L.update(w,rt,NPC,named)
dress(w,rt)
if active and(w.t>=refresh or protagonist~=rt.me)then
local player=call(current,"h->u32",rt.me)
if valid(player)then
refresh=w.t+8 protagonist=rt.me
local rivals,added=sync(player)
if added>0 then log("Crew affinity refreshed / "..rivals.." rival groups")end
else refresh=w.t+1 protagonist=rt.me end
end
local s=rt.scene
named=named or rt.namedResident or(s and s.named)
local mission="ENTITY::IS_ENTITY_A_MISSION_ENTITY"
local function reserved(h)
if h==rt.me or(rt.guard and rt.guard.h==h)or(s and s.roster and s.roster[h])then return true end
for _,a in ipairs(rt.actors or{})do if a.h==h then return true end end
return false
end
local function nearby(h,a)
local p=C.sites[a.site]
if(rt.x-p.x)^2+(rt.y-p.y)^2<=240^2 then return true end
local x,y,z=pos(h)
return z and(rt.x-x)^2+(rt.y-y)^2<=210^2
end
if n>0 and w.t>=cleanup then
cleanup=w.t+1
table.clear(exterior)
for h,a in pairs(assigned)do
if not same(h,a)then assigned[h]=nil n-=1 continue end
local b=w.bases[a.site]
local owner=if b.vacantUntil then C.player else b.owner
local scripted=call(mission,"h->b",h)
if scripted~=a.scripted or(scripted and owner~=a.owner)or reserved(h)
or(named and named(h))or not nearby(h,a)or dead(h)~=false then
restore(h,a)
assigned[h]=nil n-=1
continue
end
if owner~=a.owner then
restore(h,a)
if owner==C.sites[a.site].owner then assigned[h]=nil n-=1 continue end
local row={h=h,site=a.site,model=a.model,owner=owner,scripted=false,transferred=true,homePost=owner==C.player}
L.affinity(row,h,rt.me,a.site,false,true,w.war and w.war.site==a.site)
assigned[h]=row
end
table.insert(exterior,h)
end
end
local function protect(row)
if NPC and(row.owner==C.player or row.transferred)then
L.duty(row,rt.me,w.t,NPC,(s and s.roster)or assigned,s and s.dogs,rt)
end
end
if NPC and#exterior>0 and w.t>=nextCheck then
nextCheck=w.t+.04
for _=1,math.min(4,#exterior)do
shift=shift%#exterior+1
local h=exterior[shift]
local row=assigned[h]
if row and row.owner==C.player and(w.bases[row.site].owner==row.owner or w.bases[row.site].vacantUntil)
and same(h,row)and call(mission,"h->b",h)==row.scripted and dead(h)==false then
protect(row)
end
end
end
local function contested(i)
local attacker=(w.war and w.war.site==i and w.war.attacker)or(s and s.i==i and s.battle)
return attacker and(attacker==C.sites[i].owner or attacker==w.bases[i].owner)
end
local function accept(h,a)
if not h or assigned[h]or reserved(h)or not exists(h)or dead(h)~=false then return end
local id=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))
local owned=a.owner==C.player
if id~=a.model and id~=a.original then return end
local x,y,z=pos(h)
if not z or(x-a.x)^2+(y-a.y)^2+(z-a.z)^2>1.5^2 or math.abs(z-a.z)>1 then return end
local scripted=call(mission,"h->b",h)
if type(scripted)~="boolean" or(scripted and not owned and id~=a.original)then return end
local person=call("PED::IS_PED_A_PLAYER","h->b",h)
local cop=call("PED::_IS_PED_A_COP","h->b",h)
if person or cop or(named and named(h))then return end
if scripted or not a.untilTime or id~=a.model then
if not named or person~=false or cop~=false
or call("PED::IS_PED_HUMAN","h->b",h)~=true
or not a.original or locate(a.original,x,y,z)~=a.site then return end
end
if owned or scripted or not a.untilTime or id~=a.model then
local old=C.sites[a.site].owner
local currentId=call(current,"h->u32",h)
if not belongs(currentId,old)and not((currentId==0xB85C6736 or currentId==0xB94FC338)
and belongs(call(default,"h->u32",h),old))then return end
end
local row={h=h,owner=a.owner,model=id,site=a.site,scripted=scripted,transferred=true,homePost=owned}
L.affinity(row,h,rt.me,a.site,scripted,true,w.war and w.war.site==a.site)
assigned[h]=row n+=1 rt.outside=assigned
table.insert(exterior,h)
protect(row)
if reported[a.site]~=a.owner then
reported[a.site]=a.owner
log("Outside placement confirmed / "..C.sites[a.site].label.." / "..a.owner)
end
return true
end
local scanned=false
local function probe(a)
if n>=48 or contested(a.site)then return end
local h=closest(a.x,a.y,a.z,1.5,true)
if accept(h,a)then return true end
if not scanned and rt.candidates and(a.untilTime or not rt.streetBatch
or w.t>=rt.streetBatch or rt.streetBatch-w.t>.4)then
scanned=true
rt.streetBatch=w.t+.35
local batch=rt.candidates(a.x,a.y,a.z,if a.untilTime then 1.5 else 7)or{}
for k=1,math.min(8,#batch)do
local other=batch[k]
if other==h or assigned[other]or not exists(other)then continue end
if a.untilTime then
if accept(other,a)then return true end
elseif n<48 then
local model=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",other))
local x,y,z=pos(other)
if z and locate(model,x,y,z)==a.site then
accept(other,{x=x,y=y,z=z,model=model,original=model,site=a.site,owner=a.owner})
end
end
end
end
end
for _=1,math.min(4,#pending)do
local a=table.remove(pending,1)
if w.t<=a.untilTime and w.bases[a.site].owner==a.owner and not probe(a)then table.insert(pending,a)end
end
if not named or n>=48 or(rt.streetCheck and w.t<rt.streetCheck and rt.streetCheck-w.t<.2)then return end
rt.streetCheck=w.t+.08
local list,best=nil,250^2
for i,points in pairs(streets)do
if w.bases[i]and not w.bases[i].vacantUntil and w.bases[i].owner~=C.sites[i].owner and not C.sites[i].retired and not contested(i)then
local p=C.sites[i]
local d=(rt.x-p.x)^2+(rt.y-p.y)^2
if d<best then list,best=points,d end
end
end
if not list then return end
for _=1,math.min(3,#list)do
rt.streetCursor=(rt.streetCursor or 0)%#list+1
local point=list[rt.streetCursor]
point.owner=w.bases[point.site].owner
probe(point)
end
end
function L.progress(i)
local id=C.sites[i].compound
if not id then return end
local n=call("MISC::_GET_CURRENT_NUMBER_OF_TASKS_IN_COMPOUND","u32->i32",id)
if n==0 then return nil,"0/0" end
if type(n)~="number" or n<0 then return end
local k=call("MISC::_GET_COMPOUND_NUM_COMPLETED_TASKS","u32->i32",id)
if type(k)=="number" and k>=0 and k<=n then
return if k<n then k.."/"..n else false,k.."/"..n
end
end
function L.inspect(w,rt,map,clocks)
local s=rt.scene
if w.t<(s.infoAt or 0)then return end
s.infoAt=w.t+.75
local i,p=s.i,s.center
local b=w.bases[i]
local _,count=L.progress(i)
local regroup=call("MISC::_IS_STATE_FLAG_OF_COMPOUND_SET","u32,i32->b",p.compound,10)
local guards,raiders,posts=0,0,0
for _,a in ipairs(rt.actors)do
if a.down or a.prone then continue end
if a.owner==s.owner then
guards+=1
if a.transferred then posts+=1 end
elseif a.role=="raider" then raiders+=1 end
end
local state=if b.vacantUntil then "Handoff "..map.timing(w,i,"Takeover")
elseif b.tasks then "Claim pending"
elseif w.claim and w.claim.site==i then "Claim on exit"
elseif s.battle then "Turf war" else "Owner"
s.info={p.label,state.."   /   "..C.groups[s.owner].label,
"GTA tasks "..(count or "?").."   /   Regroup "..(if regroup==nil then "?" elseif regroup then "yes" else "no"),
clocks(p.compound),
"Defenders "..guards.."   /   Reassigned "..posts.."   /   Raiders "..raiders}
end
local function quiet(rt,p)
local me=rt.me
local nearby="PED::COUNT_PEDS_IN_COMBAT_WITH_TARGET_WITHIN_RADIUS"
return me and rt.z and call("PLAYER::GET_PLAYER_WANTED_LEVEL","h->i32",me)==0
and call(nearby,"h,v3,f32,i32->i32",me,rt.x,rt.y,rt.z,300,0)==0
and call(nearby,"h,v3,f32,i32->i32",me,p.x,p.y,p.z,215,0)==0
and call("PED::IS_PED_IN_MELEE_COMBAT","h->b",me)==false
and call("PED::IS_PED_SHOOTING","h->b",me)==false
end
function L.reopen(w,S,rt,t,range)
if type(t)~="number" or t<=1 or t>2147483647 or t%1~=0 or rt.noSave or w.takes==0 then return end
if rt.takes~=w.takes then
rt.takes=w.takes rt.arrivals=rt.arrivals or{}
for i,b in ipairs(w.bases)do
if b.owner~=C.player or C.sites[i].retired or not C.sites[i].compound or(rt.arrivals[i]and rt.arrivals[i].b==b)then continue end
local at
for _,r in ipairs(S.city.timeline(w,i))do
if r.owner==C.player then at=r.at continue end
if at and r.owner=="Vacant" and at-r.at>=86400 and at<=w.world then
rt.arrivals[i]={b=b,at=at}
end
break
end
end
end
for i,q in pairs(rt.arrivals or{})do
local b,p=q.b,C.sites[i]
if w.bases[i]~=b or b.owner~=C.player then rt.arrivals[i]=nil continue end
local d=(rt.x-p.x)^2+(rt.y-p.y)^2
if rt.scene and rt.scene.i==i then
q.checked=nil q.nextTry=nil q.failed=nil q.confirm=nil
continue
end
if q.checked or d<=math.max(215,range)^2 or(q.nextTry and w.t<q.nextTry)
or(w.war and w.war.site==i)or(w.claim and w.claim.site==i)or(w.plan and w.plan.site==i)
or(w.job and w.job.site==i)or b.vacantUntil or b.tasks or w.world<q.at then continue end
local function flag(n)
return call("MISC::_IS_STATE_FLAG_OF_COMPOUND_SET","u32,i32->b",p.compound,n)
end
local function clocks()
return call("MISC::_GET_RECOVERY_TIME_OF_COMPOUND","u32->i32",p.compound),
call("MISC::_GET_RESET_TIME_OF_COMPOUND","u32->i32",p.compound)
end
local function set(a)
call("MISC::_SET_RECOVERY_TIME_OF_COMPOUND","u32,i32->",p.compound,a)
call("MISC::_SET_SCHEDULED_RESET_TIME_OF_COMPOUND","u32,i32->",p.compound,a)
local x,y=clocks()
return x==a and y==a
end
q.checked=true
local function retry()
q.failed=math.min(5,(q.failed or 0)+1)
q.checked=nil
q.nextTry=w.t+math.min(120,10*2^(q.failed-1))
end
local x,y=clocks()
if type(x)~="number" or x~=y or x<=0 or x>2147483647 or x%1~=0 then
if not q.failed then log("Crew clocks missing or unmatched / "..p.label)end
q.unstable=true q.confirm=nil
retry()
return
end
if(b.reopened or b.regroupDone)and(x>=t or x<t-(w.world-q.at)-2
or(b.reopenClock and b.reopenClock~=0 and x~=b.reopenClock))then continue end
local regroup=flag(10)
local unfinished,count=L.progress(i)
if unfinished or(unfinished==nil and count~="0/0")or type(regroup)~="boolean"
or((regroup or unfinished==nil)and flag(11)~=true)then retry()return end
if(regroup or x>t)and((d<=1000^2 and call("CLOCK::_IS_NIGHT_TIME","->b")~=false)
or flag(6)~=false or not quiet(rt,p))then
q.nextTry=w.t+2 q.checked=nil
return
end
if q.unstable and(regroup or x>t)and q.confirm~=x then
q.confirm=x q.nextTry=w.t+2 q.checked=nil
return
end
if x>t then
if not set(t-1)then
log("Crew clocks failed / "..p.label.." / restored "..tostring(set(x)))
return
end
x=t-1
log("Crew clocks expired / "..p.label)
end
if not b.reopened then b.reopened=true rt.dirtyAt=w.t end
b.reopenClock=x
if regroup then
if flag(10)~=true then retry()return end
call("MISC::_SET_STATE_FLAG_OF_COMPOUND","u32,i32,b,i32->",p.compound,10,false,0)
if flag(10)~=false then
if not q.releaseChecks then log("Regroup still active / "..p.label)end
q.releaseChecks=(q.releaseChecks or 0)+1
if q.releaseChecks<3 then retry()end
return
end
log((if b.regroupDone then "Regroup corrected / " else "Regroup ended / ")..p.label)
end
b.regroupDone=true rt.dirtyAt=w.t
return
end
end
function L.clear()
L.endDress()
for h,row in pairs(assigned)do restore(h,row)end
if owned then call("PED::REMOVE_RELATIONSHIP_GROUP","u32->",postId)end
owned=false started=false linked=nil checkAt=0 L.independent=nil L.playerGroup=nil
if active then call("PED::REMOVE_RELATIONSHIP_GROUP","u32->",crewId)end
active=false tried=false protagonist=nil refresh=0
table.clear(links)
table.clear(exterior)shift=0 nextCheck=0
table.clear(assigned)table.clear(pending)table.clear(reported)
n=0 cleanup=0
end
return L
end
return localSpawns
end)()

local Neighborhoods=(function()
local landmarks={
{"Guardia",-1053,212},{"Guardia",-1298,443},{"Guardia",-1829,357},
{"Guardia",-2750,918},{"Guardia",-2068,1145},
{"S4S",-1134,1208},{"S4S",-629,1645},{"S4S",-622,1918},
{"PTT",-1411,-1281},{"PTT",-1707,-1772},{"PTT",-1653,-2047},{"PTT",-1756,-2422},
{"M7",-2966,-3442},{"M7",-2613,-3592},{"M7",-2574,-3051},{"M7",-2223,-3188}
}
local mix={"General","Guardia","S4S","PTT","M7","Polilla"}
local function district(x,y)
local best,key=625^2,nil
if x and y then
for _,p in ipairs(landmarks)do
local d=(x-p[2])^2+(y-p[3])^2
if d<best then best,key=d,p[1]end
end
end
return key
end
local function combine(words,more)
local seen,list={},{}
for _,source in ipairs({string.split(words," "),more or{}})do
for _,v in ipairs(source)do
if v~="" and not seen[v]then
table.insert(list,v)
seen[v]=true
end
end
end
return list
end
return function(C,data)
local pools={}
for id,r in pairs(data)do
local g=C.groups[id]or C.groups.Crew
pools[id]={combine(r[1]),combine(r[2],g.first),combine(r[3],g.last)}
end
for id,g in pairs(C.groups)do
if g.first and not pools[id]then
pools[id]={pools.General[1],combine(data.General[2],g.first),combine(data.General[3],g.last)}
end
end
return function(w,used,labels)
local cache={}
local function keep(p)
if not p or not p.name then return end
local key=p.name:lower()
used[key]=true
if p.uid and key~="" and not labels[key]and not cache[p.uid]then cache[p.uid]=p.name end
end
for _,b in ipairs(w.bases)do
keep(b.head)keep(b.localMember)
for _,p in ipairs(b.vets or{})do keep(p)end
end
for _,list in ipairs({w.crew or{},w.locals or{},w.displaced or{},w.links or{}})do
for _,p in ipairs(list)do keep(p)end
end
keep(w.job)
return function(id,owner,male,x,y)
if cache[id]then return cache[id]end
local n=(48271*id+43)%2147483647
local function roll(limit)
n=(n*48271)%2147483647
return n%limit+1
end
local who=if male==false then 1 elseif male==true or owner~="Civilian" then 2 else roll(2)
local family=pools[owner]
local area=not family and district(x,y)
local localPool=family or(area and roll(100)<=75 and pools[area])
local function draw(pool)
local given,last=pool[who],pool[3]
local a,b=given[roll(#given)],last[roll(#last)]
local name=a.." "..b
local key=name:lower()
if a==b or used[key]then return end
used[key]=true
cache[id]=name
return name
end
for k=1,64 do
local pool=if localPool and k<=16 then localPool
elseif not area and not family and k<=8 and roll(2)==1 then pools.General
else pools[mix[roll(#mix)]]
local name=draw(pool)
if name then return name end
end
local p=localPool or pools.General
local name=p[who][roll(#p[who])].." "..p[3][roll(#p[3])].."-"..p[3][roll(#p[3])]
cache[id]=name used[name:lower()]=true
return name
end,cache
end
end
end)()

return{features=Features,options=Options,neighborhoods=Neighborhoods,siteView=SiteView,funds=Funds,orders=Orders,injuries=Injuries,figure=Figure,people=People,ambient=Ambient,localSpawns=LocalSpawns}
