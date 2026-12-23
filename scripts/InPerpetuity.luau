-- Perpetuity 0.5.14 | GTA VI story mode | R3 + D-pad Down or F3 (default)

local Settings=(function()
-- Perpetuity | Offline Story Mode | GTA VI 1.0.2.1 + VISE 0.9.7
local Config={
startupSeconds=2,
hunts=true,
broker="John Dog",intelKey="U",raidHours=3,firstText=8,betweenJobs=2*3600,
promotionMin=48,promotionMax=72,-- game hours
exitRange=185,vacancy=86400,autoAccept=false,
takeoverFloor=50,countIncapacitated=true,
payEvery=600,firstWar=20*60,warGap=20*60,warWindow=180,safeTime=900,
firstEvent=120,eventGap=200,eventJitter=70,eventTime=105,visitRetry=6,
arrivalQuiet=30,-- playable seconds after rapid travel or stepping out of a vehicle
allowRaids=true,raidCapture=50,
streetGroups=true,sightingChance=35,-- only temporary encounters outside operations
territoryStep=2,territoryCap=15,
alone=15,clashChance=18,clashGap=360,patrolChance=12,
idleWeight=35,passingWeight=25,aheadWeight=15,travelThreshold=50,
wars=true,encounters=true,bank=true,key="F1",padOpen=true,
spawnRange=170,leaveRange=215,radius=62,saveKey="campaign",
tensionRise=30,afterEvent=40,fireMin=50,fireMax=55,
respawnQuiet=20,clashLine=-25,warLine=-35,
}
return Config
end)()

local cliModule=require
local personnel=if type(vise)=="table" then require("inperpetuity_crew")else cliModule("./lib/inperpetuity_crew")
local components=if type(vise)=="table" then require("inperpetuity_people")else cliModule("./lib/inperpetuity_people")
local content=if type(vise)=="table" then require("inperpetuity_content")else cliModule("./lib/inperpetuity_content")
local World,Notices=personnel.world,personnel.notices
local Controller,Mail,ControlPass=content.controller,content.mail,content.control
local Neighborhoods=components.neighborhoods

local Systems=(function()
local function campaign(C,cfg)
local S={}
local E=if personnel then personnel.encounters else require("./encounters")
S.loss=E.loss
S.memorial=E.memorial
local bank=(if personnel then personnel.economy else require("./economy"))(C,cfg)
S.bank=bank
local city=(if content then content.chronicle else require("./chronicle"))(C,S)
local jobs=(if content then content.contracts else require("./contracts"))(C,cfg,S)
S.hunts=if content then content.hunts else require("./hunts")
S.contracts=jobs
S.city=city
local crew=(if personnel then personnel.crew else require("./crew"))(C,S)
S.crew=crew
local CREW=C.player
local teams=table.clone(C.rivals)
table.insert(teams,CREW)
S.teams=teams
local function pair(a,b)
return if a<b then a.."/"..b else b.."/"..a
end
function S.relation(w,a,b)
return w.relations[pair(a,b)]or -25
end
local function feud(w,a,b,change)
w.relations[pair(a,b)]=math.clamp(S.relation(w,a,b)+change,-100,100)
end
local traits={"Cautious","Hotheaded","Resourceful","Loyal","Bold"}
local function pick(w,n)
w.rng=(w.rng*48271)%2147483647
return(w.rng%n)+1
end

local function rollOfficer(w,owner)
local g=C.groups[owner]
local name
for _=1,20 do
name=g.first[pick(w,#g.first)].. " " .. g.last[pick(w,#g.last)]
local used=false
for _,b in ipairs(w.bases)do
if b.head.name==name then used=true end
end
if not used then break end
end
return name,traits[pick(w,#traits)]
end

local topics={Rival="Personal rivalries",Death="Casualties",Injury="Injuries",Survivor="Survivors",Promotion="Promotions",
Succession="New leadership",Recruit="Recruitment",Dispute="Territory dispute",Turf="Change of hands",
Raid="Raid",["Raid underway"]="Raid underway",["Defend your turf"]="Raid underway",
["Takeover failed"]="Defense",Vacant="Power vacuum",["Crew arrival"]="New ownership",
Betrayal="Power struggles",Ambush="Ambushes",Funeral="In memoriam",Extortion="Protection rackets",
Execution="Captives",Deal="Exchanges",Wounded="Survivors",Defection="Defections",Informant="Sources",
DriveBy="Drive-by shootings",Skirmish="Street clashes",
Meeting="Meetings",Reprisal="Reprisals",Wire="Street report",Reunion="Familiar faces",
Weather="Weather",Search="Police",Fire="Fire watch",Wildlife="Wildlife"}
function S.public(e)
return topics[e.who]and not e.text:find("Get close",1,true)and not e.text:find("up ahead",1,true)
end
function S.topic(e)return topics[e.who]or e.who end
function S.stories(w)
local list=city.edition(w.news)
if#list==0 then
local top,n,second,m
for _,id in ipairs(teams)do
local count=#S.land(w,id)
if count>(n or 0)then second,m=top,n top,n=id,count
elseif count>(m or 0)then second,m=id,count end
end
if top then
local i=S.command(w,top)[1]
local independent=top=="Independent"
local cover=if independent then "The largest slice of Leonida belongs to no single family. Independent crews account for "..n.." of the "..C.siteCount.." operations we follow."
else "Our survey puts "..C.groups[top].label.." at the top of the list with "..n.." of the "..C.siteCount.." operations in Leonida."
local head=w.bases[i].head
local detail=if head.due then " The most valuable of those addresses, "..C.sites[i].label..", has no one in charge." else " At the most lucrative of those addresses, "..C.sites[i].label..", "..head.name.." runs the place."
table.insert(list,{who="Territory",headline=if independent then "Who owns Leonida?" else "The balance of power",place="Leonida",time=w.t,
text=cover..detail,
context=if second then C.groups[second].label.." holds "..m..(if m==1 then " site" else " sites")..(if m==n then ", tying for the largest share." elseif independent then ", the most of any one family." else ", the next largest share.")else nil})
end
end
return list
end
function S.fileReport(w,e)
table.insert(w.news,1,e)
if#w.news>100 then table.remove(w.news)end
end
function S.news(w,from,body,site,context,facts)
if not w.news then return end
local e={who=from,text=body,time=math.floor(w.t)}
if site and S.public(e)then
local b=w.bases[site]
local gang=C.groups[b.owner].label
local place=C.sites[site].label
e.place=place
if from=="Vacant" then
e.text=place.." is changing hands. The new management is due tomorrow."
elseif from=="Crew arrival" then e.text="Your crew has taken charge of "..place.."."
elseif from=="Dispute" and body:find(" took ",1,true)then e.headline=place.." changes hands"
elseif from=="Raid" then e.headline="Raiders leave without "..place
elseif from=="Succession" then e.headline=(if b.head.due then "Vacancy at " else "New leadership at ")..place
elseif from=="Survivor" then e.headline="A survivor at "..place end
if not context and b.owner~="Vacant" then
local n=#S.land(w,b.owner)
if b.head.due then
context=gang.." held "..place.." with no leader."
elseif from=="Succession" or from=="Recruit" or from=="Promotion" then
context=gang.." held "..n..(if n==1 then " operation" else " operations").." at the time."
elseif from=="Death" or from=="Injury" or from=="Survivor" then
context=place.." was one of "..n.." sites held by "..gang.."."
if from=="Survivor" then context..=" The encounter left a grudge." end
else
context=b.head.name.." was in charge at "..place.." for "..gang.."."
end
end
e.context=context
end
if S.public(e)then
e.context=context
city.report(w,e,site,facts)
end
S.fileReport(w,e)
end
function S.say(w,from,body,site,context,signal,facts)
S.news(w,from,body,site,context,facts)
w.seq+=1
table.insert(w.feed,1,{who=from,text=body,time=math.floor(w.t),signal=signal})
if#w.feed>22 then table.remove(w.feed)end
end

local activeWorld,assign,initNames,assigned,records
function S.bindNames(w,journal)
if not initNames then
initNames=if personnel then Neighborhoods(C,personnel.given)
else require("./neighborhoods")(C,require("./givennames"))
end
activeWorld,records=w,journal
assign,assigned=initNames(w,journal.names,S.factionLabels)
journal:members(S.factionLabels,assign)
end
function S.identity(w,owner,id,male,x,y,original)
local fresh=not id
if not id then w.serial+=1 id=w.serial end
local g=C.groups[owner]
local name=original
if not name and w and w==activeWorld and owner~="Animal" then
if fresh then name=assign(id,owner,male,x,y)
elseif records.index[id]then
local row=records:lookup(id)
name=row and row.name
else name=assigned[id]end
end
if not name then
g=if g and g.first then g else C.groups.Crew
local n=(id*48271)%2147483647
local first=g.first
if male==false then
local pools=if personnel then personnel.given else require("./givennames")
first=string.split((pools[owner]or pools.General)[1]," ")
end
name=first[n%#first+1].." "..g.last[math.floor(n/#first)%#g.last+1]
end
return{uid=id,name=name,grudge=0,wins=0,trait=traits[id%#traits+1],female=male==false or nil}
end
function S.newMember(w,owner)
local model=C.pickWoman(owner,w.rng+w.serial+1)
local p=S.identity(w,owner,nil,not model)
if model then p.look=model:upper()end
return p
end
S.factionLabels={s4s="S4S"}
for _,id in ipairs(C.rivals)do S.factionLabels[C.groups[id].label:lower()]=id end
function S.personalName(uid,name)
local id=type(name)=="string" and S.factionLabels[name:lower()]
if id and type(uid)=="number" and uid>0 then return S.identity(nil,id,uid).name end
return name
end
local function repair(p,w)
if type(p)~="table" or not p.uid or not p.name then return end
local family=S.factionLabels[p.name:lower()]
if not family then return end
local row=w==activeWorld and records:lookup(p.uid)
p.name=if row then row.name elseif w==activeWorld then assign(p.uid,family,not C.isWoman(p))else S.personalName(p.uid,p.name)
end
function S.updateNames(w)
for _,b in ipairs(w.bases)do
repair(b.head,w)repair(b.next,w)repair(b.localMember,w)
for _,p in ipairs(b.vets or{})do repair(p,w)end
end
for _,list in ipairs({w.links or{},w.locals or{},w.displaced or{},w.crew or{}})do
for _,p in ipairs(list)do repair(p,w)end
end
repair(w.job,w)repair(w.retired,w)repair(w.reply,w)
S.hunts.restoreRadius(w.job)
S.hunts.restoreRadius(w.reply)
S.hunts.restoreRadius(w.retired)
if w.rosterVersion then return end
for i,b in ipairs(w.bases)do
if b.owner~="S4S" or(w.claim and w.claim.site==i)then continue end
for _,p in ipairs({b.head,b.next})do
if p.due or p.hurtAt or p.metAt or p.grudge>0 or p.wins>0 or(w.job and w.job.uid==p.uid)then continue end
local known=false
for _,e in ipairs(w.feed)do if e.text:find(p.name,1,true)then known=true break end end
if not known then p.name=S.identity(w,b.owner,p.uid).name end
end
end
w.rosterVersion=2
end
local function veteran(b,id)
if b.vets then
for _,p in ipairs(b.vets)do if p.uid==id then return p end end
end
end
function S.roster(w,i,id)
local b=w.bases[i]
if not id or id<=0 then return end
if id==b.head.uid then return b.head end
if b.localMember and b.localMember.uid==id then return b.localMember end
for _,p in ipairs(w.displaced or{})do
if p.uid==id and p.family==b.owner then return p end
end
return veteran(b,id)
end
local function merit(p)
return p.wins*4+p.grudge+(if p.hurtAt then 3 else 0)+(p.tier or 0)*6
end
function S.contact(w,i,p)
local b=w.bases[i]
if b.vacantUntil or S.roster(w,i,p.uid)then return end
b.vets=b.vets or{}
if#b.vets>=8 then
local worst=1
for n,q in ipairs(b.vets)do
local r=b.vets[worst]
if(r.tier and not q.tier)or((not r.tier)==(not q.tier)and merit(q)<merit(r))then worst=n end
end
if not p.tier and(b.vets[worst].tier or merit(p)<merit(b.vets[worst]))then return end
local old=table.remove(b.vets,worst)
if old.tier and S.retireRival then S.retireRival(old)end
end
table.insert(b.vets,p)
end
function S.upgradeMembers(w,known)
local function keep(p)
local id=p.uid
if p.due or p.fallen then return false end
local row=w==activeWorld and known[id]and records:lookup(id)
if row and row.status=="Dead" then return false end
local seen=known[id]or p.tier or p.recruited or p.metAt or p.hurtAt or p.escaped or p.beat or p.grudge>0 or(p.wins or 0)>0
for _,r in ipairs(w.links or{})do
if r.uid==id then
if r.dead then return false end
seen=true
elseif r.friend==id then seen=true end
end
if w.event and(w.event.person==id or w.event.friend==id)then seen=true end
for _,g in ipairs(w.claim and w.claim.guards or{})do
if g.uid==id then return not g.dead end
end
return seen
end
for i,b in ipairs(w.bases)do
local old=b.next
b.next=nil
if old and not b.vacantUntil and keep(old)and not S.roster(w,i,old.uid)then
b.vets=b.vets or{}
table.insert(b.vets,old)
end
if b.soldiers then
for id in b.soldiers:gmatch("%d+")do
local uid=tonumber(id)
if known[uid]then S.contact(w,i,S.identity(w,b.owner,uid))end
end
b.soldiers=nil
end
if b.localMember then
local p=b.localMember
b.localMember=nil
S.contact(w,i,p)
end
end
end
function S.line(w,i)
local b=w.bases[i]
local list={}
if w.claim and w.claim.site==i then
for _,g in ipairs(w.claim.guards or{})do
if not g.dead then table.insert(list,S.roster(w,i,g.uid)or S.identity(w,b.owner,g.uid))end
end
else
for _,p in ipairs(b.vets or{})do if p.tier then table.insert(list,p)end end
for _,p in ipairs(b.vets or{})do if not p.tier then table.insert(list,p)end end
end
return list
end
function S.localSurvivor(w,person,x,y,model)
local site,best=nil,2500^2
for i,b in ipairs(w.bases)do
if b.owner~=CREW and not b.vacantUntil then
local p=C.sites[i]
local d=(p.x-x)^2+(p.y-y)^2
if d<best then best=d site=i end
end
end
if not site then return end
S.forgetLocal(w,person.uid)
w.locals=w.locals or{}
table.insert(w.locals,{uid=person.uid,name=person.name,look=model,site=site,owner=w.bases[site].owner,t=math.floor(w.t)})
if#w.locals>12 then table.remove(w.locals,1)end
end
function S.forgetLocal(w,id)
if not w.locals then return end
for n,p in ipairs(w.locals)do if p.uid==id then table.remove(w.locals,n)break end end
if#w.locals==0 then w.locals=nil end
end
local function hire(w,b,i)
if w.locals and b.owner~=CREW then
for n=#w.locals,1,-1 do
local p=w.locals[n]
if w.bases[p.site].owner~=p.owner then table.remove(w.locals,n)
elseif p.owner==b.owner and w.t-p.t>=90 and(not S.stillHere or not S.stillHere(p.uid))then
if pick(w,100)<=35 then
S.forgetLocal(w,p.uid)
local a=S.identity(w,"Civilian",p.uid)
a.name=p.name or a.name
a.look=p.look
a.grudge=2 a.hurtAt=p.t a.recruited=true a.escaped=1
if S.onRecruit then S.onRecruit(i,a)end
return a
end
break
end
end
end
return S.newMember(w,b.owner)
end
local function candidate(w,i,owner)
local best,source,index,score
local function consider(pool,localSite)
for n,p in ipairs(pool or{})do
if p.defected or p.due or p.fallen or p.family and p.family~=owner or w.event and(w.event.person==p.uid or w.event.friend==p.uid)then continue end
if not localSite and S.stillHere and S.stillHere(p.uid)then continue end
local value=merit(p)+(if localSite then 2 else 0)
if not best or value>score then best,source,index,score=p,pool,n,value end
end
end
consider(w.displaced,false)
for k,b in ipairs(w.bases)do
if b.owner==owner and(k==i or not i)and not(w.claim and w.claim.site==k)then
consider(b.vets,k==i)
end
end
if best then
table.remove(source,index)
if source==w.displaced and#source==0 then w.displaced=nil end
best.family=nil best.origin=nil
end
return best
end
local function appointment(w)
return w.world+3600*(cfg.promotionMin+pick(w,cfg.promotionMax-cfg.promotionMin+1)-1)
end
local function emptyPost(w,i)
return{uid=-2*i,name="Vacant",trait="",grudge=0,wins=0,due=appointment(w)}
end
function S.replace(w,i,uid)
local b=w.bases[i]
if b.vacantUntil or uid<=0 then return end
if S.retireRival then S.retireRival({uid=uid})end
for n,p in ipairs(w.displaced or{})do
if p.uid==uid then
table.remove(w.displaced,n)
if#w.displaced==0 then w.displaced=nil end
return
end
end
if b.localMember and b.localMember.uid==uid then b.localMember=nil return end
for n,p in ipairs(b.vets or{})do
if p.uid==uid then table.remove(b.vets,n)break end
end
end

local function post(w,i,owner,initial)
local name,trait=rollOfficer(w,owner)
local model=not initial and C.pickWoman(owner,w.rng+w.serial+1)
local head=S.identity(w,owner,nil,not model,nil,nil,if model then nil else name)
head.trait=trait
if model then head.look=model:upper()end
w.bases[i]={owner=owner,head=head,paidAt=w.t,since=w.t}
end

function S.new(seed)
local w={version=1,rosterVersion=2,rng=math.floor(math.abs(seed))%2147483646+1,
t=0,serial=0,bases={},families={},feed={},seq=0,pending=0,banked=0,
jobs=0,takes=0,rep=0,offerAt=cfg.firstText,warAt=cfg.firstWar,raidClock=1,
encounterAt=cfg.firstEvent,lastOffer=0,world=0,relations={},tension=25,fire=cfg.fireMin}
for _,id in ipairs(teams)do
w.families[id]={funds=700,heat=0,loss=0,wins=0,revenge=0,men=18,supply=65}
end
for i,site in ipairs(C.sites)do post(w,i,site.owner,true)end
S.retireSites(w)
return w
end

local ranks={Boss=4,Captain=3,Lieutenant=2,Enforcer=1}
function S.valid(w)
if type(w)~="table" or w.version~=1 or type(w.bases)~="table" or#w.bases~=#C.sites
or type(w.feed)~="table" or type(w.families)~="table" then return false end
if type(w.relations)~="table" or(w.offerWorld~=nil and type(w.offerWorld)~="number")then return false end
for _,key in ipairs({"t","serial","rng","pending","banked","seq","world","tension","fire","warAt","encounterAt",
"lastOffer","rep","jobs","takes","offerAt"})do
if type(w[key])~="number" or w[key]<0 then return false end
end
for _,key in ipairs({"wagePeriod","wageLeft","signingFees"})do
local v=w[key]
if v~=nil and(type(v)~="number" or v<0 or v%1~=0)then return false end
end
for _,id in ipairs(teams)do
local f=w.families[id]
if type(f)~="table" then return false end
for _,key in ipairs({"funds","heat","men","supply","revenge","loss","wins"})do
if type(f[key])~="number" then return false end
end
end
for i,b in ipairs(w.bases)do
if type(b)~="table" or not C.groups[b.owner]or type(b.paidAt)~="number" then return false end
if b.tasks and(type(b.tasks)~="string" or not b.tasks:match("^%d+/%d+$")or b.vacantUntil or b.owner==CREW)then return false end
for _,k in ipairs({"head","next"})do
local p=b[k]
if k=="next" and p==nil then continue end -- old save format only
if type(p)~="table" or type(p.uid)~="number" or type(p.name)~="string" or
type(p.grudge)~="number" or type(p.trait)~="string" then return false end
if p.due~=nil or p.uid<=0 then
if type(p.due)~="number" or p.due<0 or p.uid~=-2*i-(if k=="next" then 1 else 0)then return false end
end
if(p.rankAt~=nil or p.oldRank~=nil)and(k~="head" or p.due or b.owner==CREW or type(p.rankAt)~="number" or not ranks[p.oldRank])then return false end
end
end
if w.job and(type(w.job)~="table" or(not w.bases[w.job.site]and not S.hunts.valid(w.job))or type(w.job.fee)~="number"
or type(w.job.bonuses)~="table" or type(w.job.flags)~="table")then return false end
if w.war and(type(w.war)~="table" or not w.bases[w.war.site]or not w.families[w.war.attacker]or type(w.war.ends)~="number")then return false end
if w.war and w.war.wave~=nil and(type(w.war.wave)~="number" or w.war.wave<3 or w.war.wave>12 or w.war.wave%1~=0)then return false end
if w.war and w.war.released~=nil then
local r=w.war
if not r.wave or type(r.released)~="number" or r.released<1 or r.released>r.wave or r.released%1~=0 then return false end
for _,k in ipairs({"nextPush","pushPosts","pushLoss"})do
if r[k]~=nil and(type(r[k])~="number" or r[k]<0)then return false end
end
end
if w.war and w.war.posts~=nil and(type(w.war.posts)~="number" or w.war.posts<3 or w.war.posts>6 or w.war.posts%1~=0)then return false end
if w.claim and(type(w.claim)~="table" or not w.bases[w.claim.site]or w.bases[w.claim.site].head.uid~=w.claim.uid)then return false end
if w.clean and(type(w.clean)~="table" or not w.claim or w.clean.site~=w.claim.site or w.clean.uid~=w.claim.uid
or type(w.clean.chapter)~="number" or type(w.clean.reward)~="number" or w.clean.reward<=0)then return false end
if w.transfer and(type(w.transfer)~="table" or type(w.transfer.amount)~="number" or type(w.transfer.before)~="number"
or w.transfer.amount<1 or w.transfer.amount>w.pending)then return false end
if w.payAt~=nil and(type(w.payAt)~="number" or w.payAt<0 or w.payAt%1~=0)then return false end
if w.homeMoveAt~=nil and(type(w.homeMoveAt)~="number" or not(w.homeMoveAt>=0 and w.homeMoveAt<math.huge))then return false end
if w.johnCredits~=nil then
if type(w.johnCredits)~="table" then return false end
local credits=if w.transfer then w.transfer.amount else 0
for _,c in ipairs(w.johnCredits)do
if type(c)~="table" or type(c.amount)~="number" or c.amount<=0 or type(c.at)~="number" then return false end
credits+=c.amount
end
if credits>w.pending then return false end
end
return true
end

function S.land(w,id)
local list,rate={},0
for i,b in ipairs(w.bases)do
if b.owner==id and not C.sites[i].retired then table.insert(list,i)rate+=if id==CREW then crew.rate(w,i)else C.sites[i].rate end
end
return list,rate
end

function S.command(w,id)
local list=S.land(w,id)
table.sort(list,function(i,j)
local a,b=C.sites[i].rate,C.sites[j].rate
return if a==b then i<j else a>b
end)
return list
end

function S.lieutenants(n)
return math.clamp(math.ceil((n-2)/4),0,6)
end
local function naturalRank(w,i)
local b=w.bases[i]
if b.owner==CREW then return if b.head.originCrew then "Manager" else "Foreman" end
local above,total=0,0
for j,other in ipairs(w.bases)do
if other.owner==b.owner then total+=1 end
if other.owner==b.owner and(C.sites[j].rate>C.sites[i].rate or
(C.sites[j].rate==C.sites[i].rate and j<i))then above+=1 end
end
return if above==0 then "Boss" elseif above==1 then "Captain"
elseif above<2+S.lieutenants(total)then "Lieutenant" else "Enforcer"
end

function S.rank(w,i)
local p=w.bases[i].head
return if p.rankAt then p.oldRank else naturalRank(w,i)
end
local function activeSite(w,id)
local best
for i,b in ipairs(w.bases)do
if b.owner==id and not b.head.due and not(w.claim and w.claim.site==i)
and(not best or C.sites[i].rate>C.sites[best].rate)then best=i end
end
return best
end

function S.live(w,j)
if not j then return false end
if j.hunt then return S.hunts.valid(j)end
local b=w.bases[j.site]
return b~=nil and not b.vacantUntil and not b.head.due and b.head.uid==j.uid and(j==w.job or b.owner==j.owner)
end

local function nextOffer(w)
w.offerAt=w.t
w.offerInterval=cfg.betweenJobs
w.offerWorld=w.world+cfg.betweenJobs
end
local function retire(w,why,status)
local j=w.job
w.retired=if status=="Passed" then j else{name=j.name,site=j.site,aside=j.aside,hunt=j.hunt}
w.retired.status=status or "Closed"
w.job=nil
nextOffer(w)
S.say(w,"Contracts",why)
end

function S.pass(w)
if not w.job then return end
local j=w.job
if not j.hunt and not j.active and S.contractChoice and S.live(w,j)then S.contractChoice(w.bases[j.site].head,j.site,"pass")end
retire(w,if j.active then "Contract closed." else "I'll check back in two hours.",if j.active then "Abandoned" else "Passed")
end
function S.canSpare(w,uid)
local j=w.job
return j and not j.hunt and j.active and j.uid==uid and S.live(w,j)and not w.claim and not(w.war and w.war.site==j.site)
and not(w.event and w.event.field)and w.bases[j.site].owner==j.owner
and j.owner~=CREW and not w.bases[j.site].head.fallen and S.contractChoice~=nil
end
function S.spare(w,uid)
if not S.canSpare(w,uid)then return false end
local j=w.job
local p=w.bases[j.site].head
S.contractChoice(p,j.site,"mercy")
jobs.record(w,j,"mercy")
retire(w,"You let "..j.name.." walk. Truce agreed. No payment.","Spared")
return true
end

local function choose(w,eligible,weight)
local total,rows=0,{}
for i,b in ipairs(w.bases)do
if eligible(i,b)then
total+=math.max(1,math.floor(weight(i,b)))
table.insert(rows,{i,total})
end
end
if total==0 then return nil end
local roll=pick(w,total)
for _,row in ipairs(rows)do if roll<=row[2]then return row[1]end end
return nil
end

local titles={quiet="Stay unseen",clean="Harm nobody else",cold="No wanted stars",fast="Finish within 90s of contact"}
titles.identify="Identify before the first hit"
titles.study="Watch unseen 5s at 18–85 m"
titles.public="Complete at a street sighting"
titles.solo="No bodyguard during contact"
S.titles=titles
function S.brief(w,j)
local current=Mail.preview(2*j.chapter-1)
if j.note and j.note~=current then S.news(w,cfg.broker.." / Aftermath",j.note)end
j.note=current
end
function S.discovered(w,i)
return string.find(w.seenSites or "",","..i..",",1,true)~=nil
end
function S.discover(w,i)
if not C.sites[i]or C.sites[i].retired or S.discovered(w,i)then return end
w.seenSites=(w.seenSites or ",")..i..","
if w.options and w.options.discovered and not w.job then w.offerAt=math.min(w.offerAt,w.t+2)end
end
function S.filterOffers(w,enabled)
w.options.discovered=enabled
if not w.job then w.offerAt=math.min(w.offerAt,w.t+2)end
end
local function publish(w,j,silent)
w.retired=nil
w.job=j
w.lastOffer=j.site
if silent then return end
S.say(w,"Contracts",if j.hunt then j.name.." / "..j.hunt.label..". $"..j.fee.." plus extras." else j.rank.." "..j.name.." at "..C.sites[j.site].label..". $"..j.fee.." plus extras.")
w.feed[1].letter="offer"
if cfg.autoAccept then S.accept(w)end
end
function S.offer(w,_x,_y,prior)
if w.job or(w.offerWorld and w.world<w.offerWorld)then return end
w.offerWorld=nil w.offerInterval=nil
if cfg.hunts then
local j=w.retired
if j and j.status=="Passed" and S.hunts.valid(j)then j.status=nil
else
local held=j and j.status=="Passed" and j.bonuses and j or nil
j=S.hunts.make(w,Mail.open(w),held,S.storyApi)
end
w.reply=nil
S.brief(w,j)
publish(w,j,false)
return
end
local function allowed(i,b,returning)
if not returning and w.options and w.options.discovered and not S.discovered(w,i)then return false end
return not b.vacantUntil and not b.head.due and b.owner~=CREW and(not w.war or w.war.site~=i)and(not w.claim or w.claim.site~=i)and(not w.plan or w.plan.site~=i)
end
local held=w.retired
if held and not held.site and held.bonuses then prior=held end
if not prior and held and held.status=="Passed" and held.uid and S.live(w,held)
and allowed(held.site,w.bases[held.site],true)then
held.status=nil
held.rank=S.rank(w,held.site)
publish(w,held,false)
return
end
local function weight(_,b)
return 8+b.head.grudge*18+w.families[b.owner].heat*4
end
local function fresh(k,b)return k~=w.lastOffer and allowed(k,b)and not jobs.cool(w,b.head)end
local i
if not prior and held and not held.uid and(held.status=="Passed" or held.status=="Pending")then
local base=w.bases[held.site]
if base and base.head.name==held.name and allowed(held.site,base,true)then i=held.site end
end
if not i and not prior then i=jobs.personal(w,fresh)end
if not i then
local draw=choose(w,fresh,weight)
if not draw and w.bases[w.lastOffer]and allowed(w.lastOffer,w.bases[w.lastOffer])and not jobs.cool(w,w.bases[w.lastOffer].head)then draw=w.lastOffer end
if not draw then draw=choose(w,allowed,weight)end
if not draw then w.offerAt=w.t+30 return end
local sites={}
for k,base in ipairs(w.bases)do
if base.owner==w.bases[draw].owner and fresh(k,base)then table.insert(sites,k)end
end
i=if#sites>1 then sites[pick(w,#sites)]else draw
end
local b=w.bases[i]
local rank=S.rank(w,i)
local fee=math.floor((C.sites[i].rate*5+(if rank=="Boss" then 850 elseif rank=="Captain" then 450 elseif rank=="Lieutenant" then 325 else 250)
+w.rep*10+b.head.grudge*50)/25)*25
local pool={"quiet","clean","cold","fast"}
local a=table.remove(pool,pick(w,#pool))
local c=table.remove(pool,pick(w,#pool))
local first=w.lastOffer==0
if first then a,c="quiet","clean" end
local j={site=i,uid=b.head.uid,name=b.head.name,owner=b.owner,rank=rank,fee=fee,
bonuses={a,c},reward=math.floor(fee/100)*25,flags={quiet=true,clean=true,cold=true,fast=true},
issued=w.t,active=false,lead=pick(w,3)}
if cfg.encounters and cfg.streetGroups and w.rng%100<cfg.sightingChance then j.outing=true end
if prior then
j.chapter,j.note,j.issued=prior.chapter,prior.note,prior.issued
j.bonuses=prior.bonuses
for _,k in ipairs(j.bonuses)do j.flags[k]=true end
if not prior.site then j.fee,j.reward,j.active=prior.fee,prior.reward,prior.active end
else
w.reply=nil
j.chapter=Mail.open(w)
jobs.terms(w,j,b.head,first)
S.brief(w,j)
end
j.aside=city.remark(w,j,b)
publish(w,j,prior~=nil and prior.status~="Passed")
end

function S.accept(w)
local j=w.job
if not S.live(w,j)or j.active then return false end
if(w.claim and w.claim.site==j.site)or(w.war and w.war.site==j.site)then return false end
if j.hunt then
j.active=true
S.say(w,"Contracts",S.hunts.reminder)
return true
end
jobs.start(w,j,w.bases[j.site].head)
j.active=true
local site=C.sites[j.site]
local label=site.label..(if site.storefront then " / "..site.storefront else "")
S.say(w,"Contracts",label.."   /   "..(if j.outing then "Watch for a sighting." else "Site marked."))
return true
end

local function unavailable(w,i,uid)
local j=w.job
if not j or j.site~=i or j.uid~=uid then return end
if j.active then retire(w,"Target lost. Contract closed.")return end
w.job=nil
S.offer(w,C.sites[i].x,C.sites[i].y,j)
end
local function nextPay(now)
local payday=9*3600
return(math.floor((now-payday)/86400)+1)*86400+payday
end
function S.payable(w)
return if w.payAt and(w.lastCalendar or w.world)>=w.payAt then w.pending else 0
end
function S.payTime(w)
if w.transfer then return "Payment pending" end
if not w.payAt then return "9 AM" end
local m=math.ceil((w.payAt-(w.lastCalendar or w.world))/60)
return if m<=0 then "Due now" else string.format("9 AM in %dh %02dm",math.floor(m/60),m%60)
end
local function cleanExit(w,i,earned)
local c=w.clean
if not c or c.site~=i then return end
w.clean=nil
if earned then
local site,fee,count,_,name=Mail.details(w,c.chapter)
if site~=i then return end
local amount,n=tonumber(fee)+c.reward,tonumber(count)+1
Mail.receipt(w,c.chapter,i,name,amount,n,false)
w.pending+=c.reward
w.rep=math.min(25,w.rep+1)
if w.reply and w.reply.uid==c.uid then w.reply.amount,w.reply.count=amount,n end
elseif w.reply and w.reply.uid==c.uid then
w.reply.flags.clean=false
end
S.say(w,"Contract",titles.clean.."   /   "..(if earned then "+$"..c.reward.." earned" else "Bonus lost"))
end
function S.observe(w,i,seen,harm,wanted,waiting)
if harm then cleanExit(w,i,false)end
local j=w.job
if not j or not j.active or j.site~=i then return end
if not j.arrived and not waiting then j.arrived=w.t end
if seen then j.flags.quiet=false end
if harm then j.flags.clean=false end
if wanted then j.flags.cold=false end
if j.flags.study and not j.scouted and(seen or harm)then j.flags.study=false end
if j.arrived and w.t-j.arrived>90 then j.flags.fast=false end
end

function S.value(j,available)
local count=0
for _,k in ipairs(j.bonuses)do
if j.flags[k]and(k~="study" or j.scouted or available)then count+=1 end
end
return j.fee+j.reward*count,count
end

local function targetDown(w,i,uid,street)
local j=w.job
if not j or j.site~=i or j.uid~=uid then return false end
if not j.active then unavailable(w,i,uid)return false end
jobs.finish(j,street)
local fee,count=S.value(j)
local wait=not street and j.flags.clean and table.find(j.bonuses,"clean")
if wait then fee-=j.reward count-=1 end
local chapter=Mail.finish(w,j,fee,count,street)
if not chapter then return false end
if not j.hunt then jobs.record(w,j,if street then "street" else "site")end
w.job=nil
nextOffer(w)
w.jobs+=1
if S.guard and S.guard.onContract then S.guard.onContract()end
w.rep=math.min(25,w.rep+count)
w.pending+=fee
local line=Mail.preview(chapter*2)
w.reply={hunt=j.hunt,text=line,chapter=chapter,amount=fee,count=count,street=street,uid=uid,site=i,name=j.name,owner=j.owner,
base=j.fee,reward=j.reward,bonuses=j.bonuses,flags=table.clone(j.flags)}
if wait then w.clean={site=i,uid=uid,chapter=chapter,reward=j.reward}end
S.say(w,if chapter==49 then "Contracts" else cfg.broker,line)
if chapter~=49 then w.feed[1].letter="reply" end
S.news(w,"Contract",j.name.."   /   $"..fee.." earned   /   "..count.."/2 bonuses"..(if wait then "   /   Clean exit pending" else ""))
return true
end
function S.completeHunt(w,j)
if not j or not j.active or w.job~=j or not j.hunt then return false end
if not j.hunt.found then j.flags.identify=false end
return targetDown(w,0,j.uid,true)
end
local function homeRaid(w,event)
return event and w.hq and crew.protected(w,event.site)
end
local function clearHomeRaid(w)
local war,plan=homeRaid(w,w.war),homeRaid(w,w.plan)
if not war and not plan then return end
if war then w.war=nil end
if plan then w.plan=nil end
w.warAt=math.max(w.warAt,w.t+cfg.warGap)
end
function S.resumeTarget(w)
clearHomeRaid(w)
if cfg.hunts then w.searchSeed=w.searchSeed or w.rng end
w.dog=nil
if not w.job and w.retired and w.retired.status=="Expired" and(w.dogSent or 0)%2==1 then
w.retired.status="Pending"
w.offerInterval=nil w.offerWorld=nil w.offerAt=w.t
end
if w.offerWorld and w.offerInterval~=cfg.betweenJobs then
local prior=tonumber(w.offerInterval)or 4*3600
if w.offerWorld>w.world then w.offerWorld=w.offerWorld-prior+cfg.betweenJobs end
w.offerInterval=cfg.betweenJobs
end
local cl=w.claim
if cl then targetDown(w,cl.site,cl.uid,false)end
if cfg.hunts and w.job and not w.job.hunt then
if w.event and w.event.field then w.event=nil end
local j=S.hunts.make(w,w.job.chapter or Mail.open(w),w.job,S.storyApi)
S.brief(w,j)
publish(w,j,true)
S.say(w,"Contracts","John Dog sent a revised address. Check your mail for "..j.name..".")
end
end

function S.change(w,i,winner,uid,cause)
local b=w.bases[i]
if not b or b.vacantUntil or b.head.uid~=uid or winner==b.owner or not C.groups[winner]or winner=="Vacant" then return false end
if b.head.due and not(b.tasks and winner==CREW and cause=="Takeover")then return false end
if w.claim and w.claim.site==i then return false end
local old=b.owner
city.track(w,i)
b.tipUid=nil
if w.seek==b.head.uid then w.seek=nil end
if S.onDisplaced then S.onDisplaced(i)end
if old==CREW then crew.lost(w,i)end
if w.war and w.war.site==i then w.war=nil w.warAt=w.t+cfg.warGap end
local before={}
if old~=CREW then
for _,k in ipairs(S.land(w,old))do before[k]=naturalRank(w,k)end
end
do
local f=w.families[old]
f.loss+=1
bank.post(f,-260,"Lost operation")
f.men=math.max(0,f.men-2)
f.supply=math.max(0,f.supply-12)
f.heat=math.min(10,f.heat+2)
f.revenge=i
feud(w,old,winner,-13)
end
local vacate=winner==CREW and cause~="Dispute"
if vacate then
b.tasks=nil
b.owner="Vacant"
b.vacantUntil=w.world+cfg.vacancy
else
if cause=="Dispute" and winner~=CREW then
local head=emptyPost(w,i)
head.raid=true
w.bases[i]={owner=winner,head=head,paidAt=w.t,since=w.t}
else
post(w,i,winner)
end
for _,k in ipairs(S.land(w,winner))do
local p=w.bases[k].head
if p.rankAt and ranks[naturalRank(w,k)]<=ranks[p.oldRank]then p.rankAt=nil p.oldRank=nil end
end
local f=w.families[winner]
f.wins+=1
bank.post(f,95,"Takeover")
if old==CREW then f.heat=math.max(0,f.heat-2)end
end
city.track(w,i)
if old~=CREW then
local rest=S.land(w,old)
if#rest==0 then
S.say(w,"Wire",C.groups[old].label.." lost its last base.",i,nil,nil,{out=old})
else
local at
for _,k in ipairs(rest)do
local p=w.bases[k].head
if p.due then continue end
if winner==CREW then
p.grudge=math.min(5,p.grudge+1)
if S.resent then S.resent(p)end
end
if ranks[naturalRank(w,k)]>ranks[before[k]]then
at=at or appointment(w)
p.oldRank=p.oldRank or before[k]p.rankAt=at
end
end
end
end
if vacate then
S.say(w,"Vacant",C.sites[i].label.." secured. Crew arrives in "..math.ceil(cfg.vacancy/3600).." game hours.",i,C.groups[old].label.." lost the site. Income starts when your crew arrives.")
else
S.say(w,cause or "Turf",C.groups[winner].label.." took "..C.sites[i].label.." from "..C.groups[old].label..".",i)
end
if w.job and not w.job.active then unavailable(w,i,uid)end
return true
end

function S.successor(w,i,uid)
local b=w.bases[i]
if b.vacantUntil or b.head.due or b.head.uid~=uid then return end
if w.claim and w.claim.site==i then return end
if w.war and w.war.site==i then w.war=nil w.warAt=w.t+cfg.warGap end
if S.retireRival then S.retireRival(b.head)end
city.track(w,i)
b.head=emptyPost(w,i)
city.track(w,i)
if b.owner~=CREW then
local f=w.families[b.owner]
bank.post(f,-120,"Leader lost")
f.loss+=1
end
S.news(w,"Succession",C.sites[i].label.." has no leader. "..C.groups[b.owner].label.." will appoint a replacement in two to three days.",i)
unavailable(w,i,uid)
end

local function staff(w,i,b)
if w.claim and w.claim.site==i then return end
local head=b.head
if head.rankAt and w.world>=head.rankAt then
local old=head.oldRank
head.rankAt=nil head.oldRank=nil
local rank=S.rank(w,i)
if ranks[rank]>ranks[old]then
if w.job and w.job.uid==head.uid then w.job.rank=rank end
if S.onPromotion then S.onPromotion(i,head,rank)end
local facts={person=head,was=old,rank=rank}
if rank=="Boss" then S.say(w,"Succession",head.name.." now leads "..C.groups[b.owner].label..".",i,S.context and S.context(head),nil,facts)
else S.news(w,"Promotion",head.name.." is now "..rank.." at "..C.sites[i].label..".",i,S.context and S.context(head),facts)end
end
end
if head.due and w.world>=head.due then
local p=if head.raid then nil else candidate(w,i,b.owner)
if not p and b.owner~=CREW then p=candidate(w,nil,b.owner)end
city.track(w,i)
b.head=p or hire(w,b,i)
city.track(w,i)
if head.raid then
if p then p.wins+=1 p.promoted="Won a raid" end
else
b.head.promoted=if p then "Promoted to command" else "Appointed to command"
b.head.grudge=math.min(5,b.head.grudge+1)
if S.resent then S.resent(b.head)end
end
if S.onPromotion then S.onPromotion(i,b.head,S.rank(w,i))end
S.say(w,"Succession",b.head.name.." took over at "..C.sites[i].label..".",i,S.context and S.context(b.head),nil,{person=b.head,promoted=p~=nil})
end
end

function S.sighting(w,x,y,z)
local j=w.job
if not j or not j.active or not j.outing or w.event or w.claim or not S.live(w,j)then return end
w.event={kind="Walk",field=true,site=j.site,owner=j.owner,uid=j.uid,person=j.uid,name=j.name,
party=if j.scouted then(if j.prepared then 3 else 2)else(if j.prepared then 5 else 2+pick(w,3)),ends=w.t+cfg.eventTime,x=x,y=y,z=z}
end
function S.streetPayment(w,e)
local j=w.job
if not j or not j.active or not e or not e.field or e~=w.event or w.claim
or j.uid~=e.person or j.site~=e.site or not S.live(w,j)then return false end
if not targetDown(w,j.site,j.uid,true)then return false end
w.event=nil
S.successor(w,j.site,j.uid)
return true
end

function S.fail(w,i,reason,victor)
local b=w.bases[i]
if b and b.owner~=CREW and not b.vacantUntil and not b.head.due and not(w.claim and w.claim.site==i)then
local f=w.families[b.owner]
f.heat=math.min(10,f.heat+1)
if b.head.uid~=victor then
b.head.grudge=math.min(5,b.head.grudge+1)
if S.resent then S.resent(b.head)end
b.head.wins+=1
if not victor then S.say(w,"Grudge",b.head.name.." held "..C.sites[i].label.." and remembers you.")end
end
end
if w.claim and w.claim.site==i then
local uid=w.claim.uid
cleanExit(w,i,false)
w.claim=nil
S.successor(w,i,uid)
end
if w.job and w.job.active and w.job.site==i then
local j=w.job
if j.contactClock and S.live(w,j)and not b.head.fallen then
if S.contractChoice then S.contractChoice(b.head,i,"escape")end
jobs.record(w,j,"escape")
end
retire(w,reason)
end
end

function S.odds(cl)
local cleared,total=0,0
for _,g in ipairs(cl.guards or{})do
total+=1
if g.dead or(cfg.countIncapacitated and g.down)then cleared+=1 end
end
if total==cleared then return 100,cleared+1,total+1 end
local floor=cfg.takeoverFloor
return math.min(99,math.round(floor+(100-floor)*cleared/total)),cleared+1,total+1
end
function S.progress(cl)
local odds,n,total=S.odds(cl)
return "Takeover "..odds..(if odds==100 then "% guaranteed" else "% likely").."   /   "..n.." of "..total.." cleared"
end
function S.takedown(w,i,uid,guards,tasks)
local b=w.bases[i]
if b.vacantUntil or b.head.due or b.owner==CREW or b.head.uid~=uid or w.claim then return false end
if w.war and w.war.site==i then w.war=nil w.warAt=w.t+cfg.warGap end
w.claim={site=i,uid=uid,tasks=tasks}
if guards and#guards>0 then
w.claim.guards=guards
w.claim.roll=pick(w,100)
end
S.say(w,"Leader down",if tasks then "Site objectives "..tasks..". Finish them before your crew can move in." else S.progress(w.claim)..". Leave the area to resolve it.")
targetDown(w,i,uid,false)
return true
end

local function displaced(w,i,p,owner)
p=table.clone(p)
p.family=owner p.hurtAt=w.t p.origin=i
if S.trackRival then S.trackRival(p)end
w.displaced=w.displaced or{}
for n,old in ipairs(w.displaced)do
if old.uid==p.uid then w.displaced[n]=p return p end
end
table.insert(w.displaced,p)
if#w.displaced>18 then
local first=1
for n,old in ipairs(w.displaced)do if not old.tier then first=n break end end
local old=table.remove(w.displaced,first)
if old.tier and S.retireRival then S.retireRival(old)end
end
return p
end
S.displace=displaced
local function survivors(b)
local list={b.head}
if b.localMember then table.insert(list,b.localMember)end
if b.vets then for _,p in ipairs(b.vets)do table.insert(list,p)end end
return list
end
function S.retireSites(w)
local redirect
for i,site in ipairs(C.sites)do
if not site.retired then continue end
crew.lost(w,i)
local b=w.bases[i]
if b.owner~=CREW and not b.vacantUntil and not(w.claim and w.claim.site==i)then
for _,p in ipairs(survivors(b))do
if p.tier and not p.fallen and#(w.displaced or{})<18 then
displaced(w,i,p,b.owner).hurtAt=p.hurtAt
end
end
end
for _,key in ipairs({"plan","war","event"})do
if w[key]and w[key].site==i then w[key]=nil end
end
for _,f in pairs(w.families)do if f.revenge==i then f.revenge=0 end end
for n=#(w.locals or{}),1,-1 do if w.locals[n].site==i then table.remove(w.locals,n)end end
if w.seenSites then w.seenSites=w.seenSites:gsub(","..i..",",",")end
if w.job and w.job.site==i then
Mail.init(w)
if w.claim and w.claim.site==i and w.job.active then targetDown(w,i,w.claim.uid,false)end
if w.job then
redirect=w.job
redirect.status="Pending"
w.retired,w.job,w.offerAt,w.offerWorld=redirect,nil,w.t,nil
end
end
if w.claim and w.claim.site==i then cleanExit(w,i,true)w.claim=nil end
local r=w.retired
if r and r.site==i and(r.status=="Passed" or r.status=="Pending" or r.status=="Expired")then
r.site,r.name,r.aside=nil,nil,nil
end
w.bases[i]={owner="Vacant",vacantUntil=0,paidAt=0,head={uid=-2*i,name="Vacant",trait="",grudge=0,wins=0,due=0}}
end
if redirect then S.offer(w)end
end
local function saveDefenders(w,i,cl,won)
local b=w.bases[i]
for _,g in ipairs(cl.guards or{})do
if g.dead or not g.down then continue end
if S.defer and S.defer(i,g)then continue end
local p=S.roster(w,i,g.uid)
if not p or not p.hurtAt or w.t-p.hurtAt>=60 then
S.remember(w,i,g.uid,g.look)
p=S.roster(w,i,g.uid)
end
if not p then
p=S.identity(w,b.owner,g.uid)
p.look=g.look p.grudge=1
elseif not won then continue end
displaced(w,i,p,b.owner)
end
end
function S.secure(w,i,_dt,meters)
local cl=w.claim
if not cl or cl.site~=i then return end
if meters<cfg.exitRange then return end
cleanExit(w,i,true)
w.claim=nil
local b=w.bases[i]
if b.head.uid~=cl.uid or b.vacantUntil or b.owner==CREW then return end
local odds=S.odds(cl)
local won=(cl.roll or 1)<=odds
saveDefenders(w,i,cl,won)
if won and cl.tasks then
city.track(w,i)
b.head=emptyPost(w,i)
b.tasks=cl.tasks
city.track(w,i)
S.say(w,"Claim pending",C.sites[i].label.."   /   Finish site objectives ("..b.tasks..") to start the handoff.")
return true,true
elseif won then
if not S.change(w,i,CREW,cl.uid,"Takeover")then return end
else
S.successor(w,i,cl.uid)
S.say(w,"Takeover failed",C.groups[b.owner].label.." kept "..C.sites[i].label..". Leadership is vacant.",i)
end
S.news(w,"Takeover",C.sites[i].label.."   /   "..S.progress(cl)..(if won then "   /   Secured" else "   /   Repelled"))
return true,won
end


local function raidDate(w)
local now=w.lastCalendar or w.world
return(math.floor(now/3600)+cfg.raidHours+pick(w,3))*3600
end
function S.raidTime(w)
local at=w.plan and w.plan.at
if not at or homeRaid(w,w.plan)then return "Pending" end
local hour=math.floor(at/3600)%24
local tomorrow=math.floor(at/86400)>math.floor((w.lastCalendar or w.world)/86400)
return string.format("%d:00 %s%s",(hour+11)%12+1,if hour>=12 then "PM" else "AM",if tomorrow then " tomorrow" else "")
end
function S.raidWait(w,short)
local at=w.plan and w.plan.at
if not at or homeRaid(w,w.plan)then return "" end
local m=math.ceil((at-(w.lastCalendar or w.world))/60)
if m<=0 then return "Now" end
local h=math.floor(m/60)
m%=60
local function unit(n,s)
return n..(if short then s:sub(1,1)else " "..s..(if n==1 then "" else "s"))
end
local t=if h>0 then unit(h,"hour")else ""
if m>0 then t..=(if h>0 then " " else "")..unit(m,"minute")end
return if short then "In "..t else t.." from now"
end
local function raidTarget(w,id,source,k,b)
if b.vacantUntil or b.head.due or b.owner==id then return false end
if b.owner==CREW and(not cfg.allowRaids or crew.protected(w,k)or w.t-b.since<cfg.safeTime)then return false end
if w.job and w.job.site==k and(w.job.active or source)then return false end
return not w.claim or w.claim.site~=k
end
local function raidWindow(i,b,x,y)
if b.owner~=CREW then return cfg.warWindow end
local p=C.sites[i]
local d=if x and y then math.sqrt((p.x-x)^2+(p.y-y)^2)else 0
return math.round(cfg.warWindow*(300+math.min(120,d*.015))/180)
end
function S.contest(w,source,x,y)
if w.war or w.plan then clearHomeRaid(w)return end
if not source then w.warAt=w.t+cfg.warGap end
local options={}
for _,id in ipairs(teams)do
local f=w.families[id]
local land=S.land(w,id)
if#land<C.siteCount and#land>0 and activeSite(w,id)then
local odds=1+math.floor(f.heat/2)+bank.tier(f)
for _=1,odds do table.insert(options,id)end
end
end
if#options==0 or source and not table.find(options,source)then return end
local id=source or options[pick(w,#options)]
local f=w.families[id]
local i=choose(w,function(k,b)
return raidTarget(w,id,source,k,b)
end,function(k,b)
local r=S.relation(w,id,b.owner)
local weight=if r<=cfg.warLine then 24 elseif r<=cfg.clashLine then 10 else 3
if f.revenge==k then weight+=12+f.heat*2 end
return weight
end)
if not i then return end
local b=w.bases[i]
local ally=not source and S.warning and not(w.job and w.job.site==i)and S.warning(id,b.owner,i)
if source or ally then
w.plan={site=i,uid=b.head.uid,attacker=id,at=raidDate(w)}
if ally then
S.say(w,ally,C.groups[id].label.." are moving on "..C.sites[i].label.." at "..S.raidTime(w)..", "..S.raidWait(w)..".",nil,nil,"Planned")
end
return
end
w.war={site=i,uid=b.head.uid,attacker=id,ends=w.t+raidWindow(i,b,x,y),defeated=0,lost=0}
bank.launch(w)
unavailable(w,i,b.head.uid)
S.say(w,if b.owner==CREW then "Defend your turf" else "Dispute",C.groups[id].label.." moving on "..C.sites[i].label..".",i,nil,"War")
end

function S.answers(r)
local a,b,at,c=(r.intel or ""):match("^(%-?%d+),(%-?%d+),(%d+),?(%-?%d*)$")
return{tonumber(a)or 0,tonumber(b)or 0,tonumber(c)or 0},(tonumber(at)or 0)/10
end
function S.informed(w,i)
local b=w.bases[i]
return b~=nil and b.owner~=CREW and b.owner~="Vacant" and not C.sites[i].retired
and not b.head.due and b.tipUid~=nil and b.tipUid==b.head.uid and not(w.claim and w.claim.site==i)
end
function S.located(w,i)
local b=w.bases[i]
local j=w.job
return b~=nil and(b.owner==CREW or S.informed(w,i)or
(j~=nil and j.active==true and j.site==i and j.uid==b.head.uid and not b.head.due))
end
function S.findLead(w,id,source)
local first,rival
for i,b in ipairs(w.bases)do
if b.owner~=id or id==CREW or id=="Vacant" or C.sites[i].retired or b.head.due
or b.head.uid==source or(w.claim and w.claim.site==i)or S.located(w,i)then continue end
if b.head.uid==w.seek then return i end
if not rival and(b.head.beat or(b.head.grudge or 0)>0)then rival=i end
if not first or C.sites[i].rate>C.sites[first].rate then first=i end
end
return rival or first
end
local subject={orders=1,boss=2,locate=2,successor=3}
function S.attitude(person,role)
local peace=S.peaceful and S.peaceful(person.uid)
local trust=if peace=="Ally" then 16 elseif peace=="Truce" then 8 elseif(person.grudge or 0)>0 then -math.min(10,2*person.grudge)else 0
local loyalty=if role=="Officer" then 21 else 0
if person.trait=="Loyal" then loyalty+=12 elseif person.trait=="Cautious" then loyalty-=7 end
return trust,loyalty
end
local function vacancy(w,id)
local pending
for k,b in ipairs(w.bases)do
if b.owner~=id then continue end
if not b.tasks and b.head.due and(not pending or b.head.due<w.bases[pending].head.due)then pending=k end
end
return pending
end
local function rememberTip(r,text)
local old=r.answer
r.answer=text
if old and old~="Refused to talk" then r.answer..="\n"..old end
end
local function knowsPlan(w,id)
local event=w.war or w.plan
if cfg.wars and event and not homeRaid(w,event)and(event.attacker==id or w.bases[event.site].owner==id)then return true end
if S.memorial then
local loss,spot=S.memorial(w,id)
if loss and spot and not loss.revealed then return true,loss,spot end
end
if not cfg.wars or event or not activeSite(w,id)then return false end
for k,b in ipairs(w.bases)do
if raidTarget(w,id,true,k,b)then return true end
end
return false
end
function S.questionChance(w,person,id,role,topic,score,r)
if not person or not w.families[id]or id==CREW then return 0,"unknown" end
local q=subject[topic]or 1
local answers,due=S.answers(r)
if answers[q]==-1 then return 0,"told" end
local site,loss,spot
if q==1 then
local known
known,loss,spot=knowsPlan(w,id)
if not known then return 0,"unknown" end
elseif q==3 then
site=vacancy(w,id)
if not site then return 0,"noVacancy" end
elseif topic=="locate" then
site=S.findLead(w,id,person.uid)
if not site then return 0,"noLead" end
else
site=S.command(w,id)[1]
if not site or w.bases[site].head.due or S.rank(w,site)~="Boss" then return 0,"vacant" end
end
local _,reserve=S.attitude(person,role)
if q==1 then reserve+=6 end
local required=math.max(36+reserve,answers[q])
if answers[q]>score then return 0,"repeatAsk",required end
if w.t<due then return 0,"wait",math.ceil(due-w.t)end
if score<required then return 0,"fear",required end
local odds=math.clamp(math.floor((score-30)*4/7)-math.floor(reserve/3),2,40)
return odds,nil,nil,site,loss,spot
end
function S.question(w,person,id,role,topic,score,r)
local odds,reason,_,bossSite,loss,spot=S.questionChance(w,person,id,role,topic,score,r)
if reason=="told" then return nil,"I already told you everything I know about that.",reason end
if reason=="repeatAsk" then return nil,"You already asked. I'm not talking.",reason end
if reason=="wait" then return nil,"Give me a second.",reason end
if reason=="unknown" then return nil,"Nobody's told me about a move.",reason end
if reason=="noVacancy" then return nil,"Every place has a boss right now.",reason end
if reason=="vacant" then return nil,"No one has taken over yet.",reason end
if reason=="noLead" then return nil,"You know every other post I can give you.",reason end
local q=subject[topic]or 1
local answers=S.answers(r)
local function decide(value)
answers[q]=value
r.intel=table.concat({answers[1],answers[2],math.ceil(10*(w.t+2.5)),answers[3]},",")
end
if odds==0 or pick(w,100)>odds then
decide(score+10)
if not r.answer then r.answer="Refused to talk" end
return nil,if q==3 then "I'm not telling you where we're short." elseif q==2 then "I'm not handing you a name." elseif person.trait=="Loyal" then "Those are my people. I'm done talking." else "Whatever you heard, you didn't hear it from me.",if topic=="locate" then "boss" else topic
end
if loss then
local tip="We're saying goodbye to "..loss.name.." at "..spot.label..". Let us have that much."
loss.revealed=true
decide(-1)
rememberTip(r,"Funeral / "..loss.name.." / "..spot.label)
S.say(w,person.name,tip)
return nil,tip,"memorial"
end
if q==1 and not w.war and not w.plan then S.contest(w,id)end
local event=w.war or w.plan
if q==1 then
if not event or homeRaid(w,event)or(event.attacker~=id and w.bases[event.site].owner~=id)then
return nil,"Nobody's told me about a move.","unknown"
end
local site=event.site
local when=if w.war then "right now" else "at "..S.raidTime(w)
local tip=C.groups[event.attacker].label.." are moving on "..C.sites[site].label.." "..when..(if w.plan then ", "..S.raidWait(w)else "").."."
decide(-1)
rememberTip(r,"Raid / "..C.sites[site].label.." / "..when)
S.say(w,person.name,tip,nil,nil,if w.plan then "Planned" else nil)
return site,tip,"tip"
end
local b=w.bases[bossSite]
if q==3 then
local place=C.sites[bossSite].label
local left=math.max(1,math.ceil((b.head.due-w.world)/3600))
local wait=if left==1 then "about an hour" else "about "..left.." hours"
local tip=place..". Nobody's running it. They'll pick someone in "..wait.."."
decide(-1)
rememberTip(r,"Vacancy / "..place.." / "..wait)
S.say(w,person.name,tip)
return bossSite,tip,"name"
end
local boss=b.head
local rank=S.rank(w,bossSite)
local place=C.sites[bossSite].label
local tip=if boss.uid==person.uid then "That's me. I run "..place.."." else boss.name.." runs "..place..". "..boss.trait.." type."
b.tipUid=boss.uid
if w.seek==boss.uid then w.seek=nil end
if topic=="locate" then
tip=boss.name.."? Try "..place..". "..(if C.sites[bossSite].storefront then "Look for "..C.sites[bossSite].storefront.."." else "That's where the "..rank:lower().." runs things.")
end
decide(-1)
rememberTip(r,rank.." / "..boss.name.." / "..place)
S.say(w,person.name,tip)
return bossSite,tip,"name"
end
local function updatePlan(w,x,y)
local plan=w.plan
if not plan then return end
local i=plan.site
local b=w.bases[i]
if not b or b.vacantUntil or b.head.due or not activeSite(w,plan.attacker)or b.head.uid~=plan.uid or b.owner==plan.attacker or
(w.job and w.job.active and w.job.site==i)or(w.claim and w.claim.site==i)then
w.plan=nil
S.say(w,"Orders","The raid was called off. The situation changed.")
w.warAt=w.t+cfg.warGap
elseif(w.lastCalendar or w.world)>=plan.at and not w.war then
w.plan=nil
w.war={site=i,uid=plan.uid,attacker=plan.attacker,ends=w.t+raidWindow(i,b,x,y),defeated=0,lost=0}
bank.launch(w)
S.say(w,if b.owner==CREW then "Defend your turf" else "Raid underway",
C.groups[plan.attacker].label.." reached "..C.sites[i].label..".",i,nil,"War")
end
end

function S.territoryEdge(w,a)
if a.involved or a.leaderDown or a.lost>0 or a.defeated>0 then return 0 end
local gap=#S.land(w,w.bases[a.site].owner)-#S.land(w,a.attacker)
return math.clamp(gap*cfg.territoryStep,-cfg.territoryCap,cfg.territoryCap)
end
function S.resolve(w,result)
clearHomeRaid(w)
local a=w.war
if not a then return end
w.war=nil
local spread=math.floor(cfg.warGap/10)
w.warAt=w.t+cfg.warGap+pick(w,2*spread+1)-spread-1
local b=w.bases[a.site]
if b.head.uid~=a.uid then return end
local f=w.families[a.attacker]
local other=w.families[b.owner]
local remote=result==nil
local from=activeSite(w,a.attacker)
if remote and not from then
if a.leaderDown then S.successor(w,a.site,a.uid)end
return
end
if remote then
local function strength(team,i,defending)
local score=bank.power(team)+math.min(14,team.men/2)+team.supply/9+team.heat
if i then
local officer=w.bases[i].head
local rank=S.rank(w,i)
score+=if rank=="Boss" then 4 elseif rank=="Lieutenant" then 2 elseif rank=="Enforcer" then 1 else 3
score+=crew.personal(w,officer,defending)
end
return score
end
local attack=strength(f,from)+(a.support or 0)
local defense=strength(other,a.site,true)+crew.defense(w,a.site)+2
if a.leaderDown then defense-=15 end
local odds=math.clamp(50+attack-defense+18*(a.lost-a.defeated)+S.territoryEdge(w,a),5,92)
result=pick(w,100)<=odds
end
if a.support==nil then bank.post(f,-140,"Raid")end -- Older saves paid at resolution.
f.supply=math.max(0,f.supply-8)
other.supply=math.max(0,other.supply-6)
f.men=math.max(0,f.men-math.max(a.defeated,if result then 0 else 2))
other.men=math.max(0,other.men-a.lost)
feud(w,a.attacker,b.owner,-5)
if result then
if from then w.bases[from].head.wins+=1 end
local capture=cfg.raidCapture
if capture==50 and b.owner==CREW and not(a.involved or a.wave or a.extended)
and a.absent==nil and a.lost==0 and a.defeated==0 then capture=65 end
if remote and not a.leaderDown and pick(w,100)>capture then
other.men=math.max(0,other.men-2)
other.loss+=1
other.revenge=a.site
f.wins+=1
S.news(w,"Aftermath",b.head.name.." kept command. The defenders lost "..(a.lost+2).." members and 6 supplies.")
S.say(w,"Raid",C.groups[a.attacker].label.." won the fight. "..C.groups[b.owner].label.." kept "..C.sites[a.site].label..".",a.site,b.head.name.." kept command. The defense cost "..C.groups[b.owner].label.." "..(a.lost+2).." members.")
return "repelled"
end
S.change(w,a.site,a.attacker,a.uid,"Dispute")
return "taken"
else
other.wins+=1
f.heat=math.max(0,f.heat-1)
if a.leaderDown then
S.successor(w,a.site,a.uid)
S.say(w,"Dispute",C.groups[b.owner].label.." held "..C.sites[a.site].label.." but lost their leader.",a.site)
return "held"
end
if a.absent then
S.say(w,"Dispute",C.groups[b.owner].label.." held "..C.sites[a.site].label.." against "..C.groups[a.attacker].label..".",a.site,nil,nil,{lost=a.lost})
return "held"
end
b.head.wins+=1
S.say(w,"Dispute",b.head.name.." held "..C.sites[a.site].label.." against "..C.groups[a.attacker].label..".",a.site,b.head.name.." has now won "..b.head.wins..(if b.head.wins==1 then " fight" else " fights").." for "..C.groups[b.owner].label..".",nil,{lost=a.lost})
return "held"
end
end

function S.home(w,owner,x,y)
if owner==CREW then return end
local near,best=nil,math.huge
for i,b in ipairs(w.bases)do
if b.owner==owner and not b.vacantUntil then
local d=(x-C.sites[i].x)^2+(y-C.sites[i].y)^2
if d<best then near=i best=d end
end
end
return near
end
function S.streetSurvivor(w,owner,p,model,x,y,confirmed)
local near=S.home(w,owner,x,y)
if not near then return end
S.contact(w,near,p)
S.remember(w,near,p.uid,model,nil,confirmed)
return near
end
local function harden(p,won)
p.lastWin=won or nil
if won then p.beat=(p.beat or 0)+1 else p.escaped=(p.escaped or 0)+1 end
if p.tier then p.tier=math.min(3,p.tier+1)
elseif won or p.escaped>=2 then p.tier=1 p.originWin=won end
end
local function recent(w,person,model)
repair(person,w)
person.hurtAt=w.t
if not person.recruited or not person.look then person.look=model end
person.grudge=math.min(5,person.grudge+1)
local count,oldest=0,nil
for _,site in ipairs(w.bases)do
if site.vacantUntil then continue end
for _,p in ipairs(survivors(site))do
if p.hurtAt then
count+=1
if not oldest or(oldest.tier and not p.tier)
or((not p.tier)==(not oldest.tier)and p.hurtAt<oldest.hurtAt)then oldest=p end
end
end
end
if count>18 then
oldest.hurtAt=nil oldest.metAt=nil
if not oldest.recruited and not C.isWoman(oldest)then oldest.look=nil end
end
end
function S.victory(w,i,person,model,scene)
local b=w.bases[i]
if not b or b.owner==CREW or b.vacantUntil or person.uid<=0 then return end
local p=S.roster(w,i,person.uid)or person
local first=not p.tier
harden(p,true)
p.wins+=1
if S.resent then S.resent(p)end
S.contact(w,i,p)
recent(w,p,model)
if S.won then S.won(p,scene,first)end
local where=if scene then " at "..C.sites[scene].label else " on the street"
S.say(w,"Rival",p.name.." of "..C.groups[b.owner].label.." beat you"..where..".",scene or i,
if p.beat==1 then "Their first victory over you. Remember the name." else "Victories over you so far   /   "..p.beat,nil,{person=p,win=true,street=not scene})
return p.uid
end
function S.remember(w,i,uid,model,lost,confirmed)
local b=w.bases[i]
if not lost and(b.vacantUntil or b.owner==CREW)then return end
local person=if lost then lost.person else S.roster(w,i,uid)
local fresh=not person
if fresh then person=S.identity(w,b.owner,uid)end
if person.fallen or(not confirmed and person.hurtAt and w.t-person.hurtAt<60)then return end
local previous=person.tier
if confirmed~=false then harden(person,false)end
if confirmed==true and not person.tier and S.rivalCause then
local why=S.rivalCause(person,false)
if why and(why~="fight" or w.t-(w.lastFeud or -100)>=90)then
person.tier=1 person.motive=why
w.lastFeud=w.t
end
end
if fresh then S.contact(w,i,person)end
recent(w,person,model)
local owner=b.owner
if lost then
owner=lost.owner
person=displaced(w,i,person,owner)
end
if not lost and not S.roster(w,i,uid)then return end
if S.survived then S.survived(person,i,confirmed~=false,person.tier and not previous)end
if person.tier and not previous then
if person.motive then
S.say(w,"Rival",S.displayName(person).." survived. You have a new rival.",i,S.context(person),nil,{person=person})
else
S.say(w,"Rival",person.name.." survived a second fight with you.",i,
C.groups[owner].label.." has a new veteran. You have a new rival.",nil,{person=person})
end
return
end
S.say(w,"Survivor",person.name.." of "..C.groups[owner].label.." survived.",i,
(S.context and S.context(person))or(if lost then "The encounter at "..C.sites[i].label.." left a grudge." else nil),nil,{person=person})
end

function S.outing(w)
local angle=(pick(w,360)-180)*math.pi/180
local arc=angle+(if pick(w,2)==1 then 1 else -1)*(0.85+pick(w,175)/100)
local near,far=32+pick(w,24),27+pick(w,21)
return{ax=math.cos(angle)*near,ay=math.sin(angle)*near,bx=math.cos(arc)*far,by=math.sin(arc)*far,
stay=14+pick(w,39),spacing=3.8+pick(w,18)/10,idle=pick(w,5)}
end
local function discovered(w,e)
local kind=e.kind
if kind=="Skirmish" or kind=="DriveBy" then w.nextClash=w.t+cfg.clashGap end
w.encounterAt=w.t+cfg.eventGap+e.delay
w.tension=cfg.afterEvent
w.fire=e.threshold
E.commit(w,e)
end
function S.arrive(w,e)
if e.pendingDiscovery then
e.pendingDiscovery=nil
discovered(w,e)
e.ends=math.max(e.ends,w.t+180)
end
local kind,i,visiting=e.kind,e.site,e.visiting
local b=w.bases[i]
local person=S.roster(w,i,e.person)or b.head
if not e.quiet and person.uid==e.person and(person.hurtAt or person.tier or(S.grievanceAt and S.grievanceAt(person.uid)))then
person.metAt=w.t
end
if kind=="Meeting" then
S.say(w,"Meeting",person.name.." is meeting a contact. Get close to listen.")
elseif kind=="Survivor" then
if person.tier then S.say(w,"Rival",person.name.." is nearby.",i,S.context and S.context(person),nil,{person=person,returning=true})
else S.say(w,"Familiar face",person.name.." survived "..C.sites[person.origin or i].label..". They're nearby.")end
elseif kind=="Tip" then
S.say(w,"Source",b.head.name.." is running "..C.sites[i].label..". "..b.head.trait.." type.")
elseif kind=="Reprisal" then
local first=e.approached and person.uid==e.person and S.challenge and S.challenge(person)
if first then w.lastFeud=w.t end
if person.tier then S.say(w,"Rival",(if first then S.displayName(person)else person.name).." has come looking for you.",i,S.context and S.context(person),nil,{person=person,returning=not first,reprisal=true})
else S.say(w,"Grudge",person.name.." remembers you.")end
elseif not visiting then
S.say(w,"Wire",C.groups[b.owner].label.." patrol spotted up ahead.")
end
end
function S.event(w,x,y,z,owner,model,meeting,visiting,quietOnly,defer,mystery,service)
if w.event or w.claim or S.nearWar(w,x,y)then return end
local job=w.job and not w.job.hunt and w.job.active and w.job
if job then
local home=C.sites[job.site]
if not visiting or not S.companion or w.plan or job.arrived or(x-home.x)^2+(y-home.y)^2<450^2 then return end
end
local function available(k,b)
return b.owner~=CREW and not b.vacantUntil and not b.head.due and not(w.war and w.war.site==k)
and not(job and job.site==k)and not C.sites[k].retired and(not owner or b.owner==owner)
end
local remembered,at,rememberedAt
for k,b in ipairs(w.bases)do
if available(k,b)and(b.owner==owner or visiting)then
local eligible=survivors(b)
for _,p in ipairs(w.displaced or{})do
if not p.defected and p.family==b.owner then table.insert(eligible,p)end
end
for _,person in ipairs(eligible)do
local atTime=person.hurtAt or(S.grievanceAt and S.grievanceAt(person.uid))
if not atTime and person.tier and person.motive then atTime=person.metAt end
if atTime and not person.fallen and(not job or(person.uid~=job.uid and not person.tier))and(person.look==model or visiting)and w.t-atTime>=90
and(not S.stillHere or not S.stillHere(person.uid))
and w.t-(person.metAt or -900)>=(if person.tier then 360 else 600)and(not remembered or
person.grudge+(person.tier or 0)>remembered.grudge+(remembered.tier or 0)
or(person.grudge+(person.tier or 0)==remembered.grudge+(remembered.tier or 0)and atTime<rememberedAt))then
remembered,at,rememberedAt=person,k,atTime
end
end
end
end
local travel=job and remembered and mystery and not quietOnly
local allowPeace=true
if remembered and mystery and visiting and not(service or quietOnly)then
local keep
keep,allowPeace=E.returnVisit(w,remembered,S.peaceful and S.peaceful(remembered.uid),job,pick)
if not keep then remembered,at=nil,nil end
end
if(job and not travel or quietOnly)and not remembered then return end
local funeral,loss
if service then
if not mystery or not visiting or job or quietOnly or meeting then return end
local place
loss,place,funeral=E.memorial(w,service.owner,x,y)
if not loss or loss~=service or not available(funeral,w.bases[funeral])
or(x-place.x)^2+(y-place.y)^2>20^2 then return end
remembered=nil
end
local reprisal
if not(funeral or remembered or job or meeting or quietOnly)and mystery and visiting
and S.rivalCause and w.t-(w.lastFeud or -300)>=240 and w.lastVisit~="Reprisal" then
for k,b in ipairs(w.bases)do
local p=b.head
if available(k,b)and S.rivalCause(p,true)and not(S.stillHere and S.stillHere(p.uid))
and w.t-(p.metAt or -600)>=360 and(not reprisal or p.grudge>w.bases[reprisal].head.grudge)then
reprisal=k
end
end
if reprisal and pick(w,100)>35 then reprisal=nil end
end
local i=funeral or reprisal or at or choose(w,function(k,b)
return available(k,b)and(visiting or not model or C.isWoman(b.head)==(C.womanModel(model)~=nil))
end,
function(k,b)
local p=C.sites[k]
local near=if visiting then 1+math.floor(75/(1+((x-p.x)^2+(y-p.y)^2)/750000))else 1
return near*(1+w.families[b.owner].heat+b.head.grudge)
end)
if not i then return end
local b=w.bases[i]
local roll=pick(w,4)
local person=remembered or b.head
local rank=S.rank(w,i)
local size=if rank=="Boss" then 4 elseif rank=="Captain" then 3 else 2
local party=if pick(w,100)<=cfg.alone then 1 else math.clamp(size+pick(w,4)-2,2,6)
local rival,kind
local read=remembered and jobs.read(remembered)
local quiet=allowPeace and remembered and visiting and S.companion and not w.plan and
(mystery or job or S.peaceful(person.uid)or person.trait=="Cautious" or roll==1)
if(job and not travel or quietOnly)and not quiet then return end
local friend
if reprisal then kind="Reprisal"
elseif quiet then
kind="Reunion"
if party>1 or(read and read.escort and cfg.alone<100)then friend=S.companion(i,person)end
party=if friend then 2 else 1
elseif remembered then
if read and read.escort and cfg.alone<100 then party=math.max(2,party)end
local retaliation=math.clamp(person.grudge*14+(if read then 18*read.pressure else 0),0,75)
kind=if meeting then "Meeting" elseif S.peaceful and S.peaceful(person.uid)then "Survivor"
elseif pick(w,100)<=retaliation then "Reprisal" else "Survivor"
elseif loss then kind="Funeral"
elseif meeting then kind="Meeting"
elseif visiting then
if not travel and pick(w,100)<=cfg.clashChance and w.t>=(w.nextClash or 0)then
local rivals={}
for _,id in ipairs(C.rivals)do
if id~=b.owner and S.relation(w,id,b.owner)<=cfg.clashLine and activeSite(w,id)then table.insert(rivals,id)end
end
if#rivals>0 then rival=rivals[pick(w,#rivals)]end
end
if rival then
kind="Skirmish"
party=math.max(4,party)
elseif pick(w,100)<=cfg.patrolChance then kind="Patrol"
elseif not travel and person.grudge>0 and roll==4 and not(S.peaceful and S.peaceful(person.uid))then kind="Reprisal"
else
local passing=if w.tension>=cfg.travelThreshold then cfg.passingWeight else 0
local v=pick(w,math.max(1,cfg.idleWeight+passing+cfg.aheadWeight))
if v<=cfg.idleWeight then kind="Hangout"
elseif v<=cfg.idleWeight+passing then kind="Walk"
elseif party>=2 then kind="Meeting"
else kind="Tip" end
end
else kind=if roll==1 then "Tip" else "Patrol" end

w.event={kind=kind,site=i,owner=b.owner,uid=b.head.uid,person=person.uid,name=person.name,
party=party,rival=rival,ends=w.t+cfg.eventTime,x=x,y=y,z=z}
if job then w.event.job=job.uid end
if quiet then w.event.quiet=true w.event.friend=friend end
w.event.visiting=visiting or nil
if mystery and visiting and not reprisal and not quiet and not job then E.choose(w,w.event,person,remembered,pick,S,loss)end
bank.plan(w,w.event)
local pending=w.event
local function commit(actors)
if not pending or w.event~=pending then return end
pending.delay=pick(w,cfg.eventJitter)
pending.threshold=cfg.fireMin+pick(w,cfg.fireMax-cfg.fireMin+1)-1
bank.deploy(w,pending,actors)
pending=nil
if mystery then
w.event.pendingDiscovery=true
w.event.ends=w.t+math.max(cfg.eventTime,150)
w.encounterAt=w.t+cfg.eventGap+w.event.delay
else
discovered(w,w.event)
S.arrive(w,w.event)
end
end
if defer then return commit end
commit()
end

function S.nearWar(w,x,y)
local p=w.war and not homeRaid(w,w.war)and C.sites[w.war.site]
return p and(x-p.x)^2+(y-p.y)^2<=cfg.leaveRange^2
end
function S.intrigue(w,x,y)
if not w.nextIntrigue then w.nextIntrigue=w.world+43200 return end
if w.world<w.nextIntrigue or w.claim or w.war or w.event then return end
w.nextIntrigue=w.world+43200
if pick(w,100)>27 then return end
local start=pick(w,#w.bases)
for offset=0,#w.bases-1 do
local i=1+(start+offset-1)%#w.bases
local b,site=w.bases[i],C.sites[i]
local head=b.head
if not b.vets or b.owner==CREW or b.owner=="Vacant" or site.retired or b.vacantUntil or b.tasks
or head.due or head.rankAt or head.fallen or(w.job and w.job.site==i)or(w.plan and w.plan.site==i)
or(x-site.x)^2+(y-site.y)^2<350^2 or(S.stillHere and S.stillHere(head.uid))then continue end
for n,p in ipairs(b.vets)do
if p.fallen or p.recruited or p.due or p.rankAt or p.uid==head.uid or(p.family and p.family~=b.owner)
or(w.job and p.uid==w.job.uid)or(S.stillHere and S.stillHere(p.uid))
or not(p.tier or(p.wins or 0)>0 or(p.escaped or 0)>0)
or merit(p)<=merit(head)then continue end
city.track(w,i)
b.vets[n],b.head=head,p
b.tipUid=nil
p.promoted="Ousted "..head.name
head.promoted=nil
city.track(w,i)
if S.onPromotion then S.onPromotion(i,p,S.rank(w,i))end
S.news(w,"Betrayal",p.name.." pushed "..head.name.." out of command at "..site.label..".",i,
head.name.." is still with "..C.groups[b.owner].label..".",{person=p,former=head.name})
w.nextIntrigue=w.world+86400
return i
end
end
end

function S.update(w,dt,x,y,calendar,fighting,night,liveRaid)
w.t+=dt
clearHomeRaid(w)
w.johnCredits=nil
if not w.payAt and(calendar~=false or w.lastCalendar)then
local previous=w.lastCalendar or calendar or w.world
w.payAt=nextPay(if calendar then math.min(previous,calendar)else previous)
elseif calendar and w.lastCalendar and calendar<w.lastCalendar and w.payAt then
local nextMorning=nextPay(calendar)
if nextMorning+86400<w.payAt then w.payAt=nextMorning end
end
if calendar==nil then w.world+=dt -- headless simulation
elseif type(calendar)=="number" then
if w.plan and w.plan.at and w.lastCalendar and calendar<w.lastCalendar and w.plan.at-calendar>86400 then
w.plan.at=calendar+(w.plan.at-calendar)%86400
end
if w.lastCalendar then w.world+=math.max(0,calendar-w.lastCalendar)end
w.lastCalendar=calendar
end
if not w.raidClock then
w.raidClock=1
if not w.war then w.warAt=w.t+cfg.warGap end
end
if w.plan and not w.plan.at then
w.plan.starts=nil
w.plan.at=raidDate(w)
end
if cfg.hunts and cfg.encounters and not fighting then S.intrigue(w,x,y)end
if not fighting and not w.event then
w.tension=math.min(100,w.tension+dt*(cfg.tensionRise+(if night then 2 else 0)+math.min(w.rep/5,3))/60)
end
local receipts
for i,b in ipairs(w.bases)do
if C.sites[i].retired or b.tasks then continue end
if b.vacantUntil then
if w.world>=b.vacantUntil then
city.track(w,i)
post(w,i,CREW)
city.track(w,i)
w.takes+=1
w.families[CREW].wins+=1
S.news(w,"Crew arrival","",i)
S.say(w,"Crew",C.sites[i].label.." is yours. $"..C.sites[i].rate.." per cycle.")
end
continue
end
if b.head.due or b.head.rankAt then staff(w,i,b)end
local elapsed=math.floor((w.t-b.paidAt)/cfg.payEvery)
if elapsed>=1 then
local amount=C.sites[i].rate*elapsed
if b.owner==CREW then
receipts=receipts or{}
amount=crew.accrue(w,i,math.floor(b.paidAt/cfg.payEvery)+1,elapsed,receipts)
end
b.paidAt+=elapsed*cfg.payEvery
bank.income(w.families[b.owner],b,C.sites[i],amount,elapsed)
end
end
if receipts then w.pending+=crew.settle(w,receipts)end
local now=w.lastCalendar or w.world
if w.payAt and now>=w.payAt and w.pending==0 then w.payAt=nextPay(now)end
if w.event then
local e=w.event
local valid=if e.field then w.job and w.job.active and w.job.uid==e.person
elseif e.quiet or e.job then not S.nearWar(w,x,y)and e.job==(if w.job and w.job.active and not w.job.hunt then w.job.uid else nil)
and S.roster(w,e.site,e.person)~=nil
else not(w.job and w.job.active and not w.job.hunt)
if not valid or not S.live(w,e)or w.claim or(not e.field and(w.t>=e.ends
or w.war and(w.war.site==e.site or S.nearWar(w,x,y)or S.nearWar(w,e.x,e.y))))then w.event=nil end
end
if w.war and w.t>=w.war.ends and not liveRaid then S.resolve(w,nil)end
if w.job and not S.live(w,w.job)then unavailable(w,w.job.site,w.job.uid)end
if w.plan then updatePlan(w,x,y)end
if cfg.wars and not w.war and not w.plan and w.t>=w.warAt then S.contest(w,nil,x,y)end
if not w.job and w.t>=w.offerAt then S.offer(w,x,y)end
end

function S.requestPayment(w,persist,quote)
if w.transfer or w.pending<=0 or not cfg.bank then return nil end
local amount=math.min(2000000,S.payable(w))
if quote and quote.limit>0 then amount=math.min(amount,quote.limit)end
if amount<=0 then return nil end
local id=(w.requestNo or 0)+1
if id>2147483647 then return nil end
local deadline=w.payAt
w.payAt=nextPay(w.lastCalendar or w.world)
w.requestNo=id
w.transfer={id=id,amount=amount,before=if quote and quote.limit>0 then quote.before else -1}
if not persist()then w.transfer=nil w.payAt=deadline return nil end
return{id=id,amount=amount}
end
function S.paymentResult(w,r)
local tx=w.transfer
if not tx or not tx.id or type(r)~="table" or r.id~=tx.id then return "ignored" end
if r.status=="paid" and type(r.amount)=="number" and r.amount>0 and r.amount%1==0 and r.amount<=tx.amount
and type(r.before)=="number" and r.before>=0 and r.before%1==0 and r.after==r.before+r.amount
and r.after<=2000000 then
w.pending-=r.amount
w.banked+=r.amount
w.transfer=nil
w.receipt={amount=r.amount,at=w.t}
S.say(w,"BuckMe","Deposit  +$"..r.amount..(if w.pending>0 then "   /   $"..w.pending.." pending" else ""))
return "paid"
end
if(r.status=="unavailable" or r.status=="rejected" or r.status=="full")and r.amount==0 then
w.transfer=nil
return r.status
end
if type(r.before)=="number" and r.before>=0 and r.before<2000000 then
tx.before=r.before
tx.amount=math.min(tx.amount,2000000-r.before)
end
return "uncertain"
end
function S.review(w,paid)
local tx=w.transfer
if not tx then return end
if paid then
w.pending-=tx.amount
w.banked+=tx.amount
end
w.transfer=nil
S.say(w,"Ledger",if paid then "Transfer recorded as received." else "Transfer returned to queue.")
end
return S
end
return campaign
end)()

local MapMarkers=content.mapMarkers
local Figure,People=components.figure,components.people

local Team=content.team

local Interface=(function()
local Display={}
local white,body,muted={.985,.987,1},{.862,.878,.91},{.659,.685,.737}
local ink,panel,tile,rule={.058,.063,.08},{.105,.111,.139},{.166,.179,.216},{.216,.23,.26}
local mint,gold,red={.30,.87,.70},{1,.76,.285},{1,.409,.383}
local focusBlue={.086,.427,.859}
local pink,lilac={.34,.692,1},{.763,.79,.864}
local night,slate,highlight,hairline=ink,panel,tile,rule
local signalColor={War=red,Planned=red,Takeover=mint,Down=gold,Objectives={1,.57,.24},Contract=gold,Pinned={.32,.87,1},Intel={.91,.89,.79}}
local officerPerk={Cautious="Spots threats from farther away",Hotheaded="Spots threats sooner",
Loyal="Stronger on defense",Bold="Stronger in turf wars",Resourceful="Brings in extra family funds"}
local questioning={Cautious="More open to a way out",Hotheaded="Resists demands from you",
Loyal="Less likely to give up a tip",Bold="Harder to intimidate",Resourceful="Often spots a bluff"}
local scarlet={.84,.15,.23}
local symbolPrefix={Cross="",Circle="",["A/Cross"]="A/",["B/Circle"]="B/"}
local colors={Crew=mint,S4S={1,.46,.73},M7={.99,.62,.26},Kingfishers={.27,.77,1},
FinalChapter={.74,.60,1},Kolt={.93,.87,.37},Polilla={.26,.85,.86},PTT={.64,.86,.33},
Guardia={.54,.62,1},Independent={.87,.86,.84},Vacant={.45,.52,.59}}
local names={}
function Display.useGroups(groups)
table.clear(names)names.s4s=colors.S4S
for id,g in pairs(groups)do
if id~="Vacant" and colors[id]then names[g.label:lower()]=colors[id]end
end
end
local function mentions(s)
local lower=s:lower()
local hits
for name,color in pairs(names)do
local at=1
while true do
local a,b=lower:find(name,at,true)
if not a then break end
at=b+1
if(a==1 or not lower:sub(a-1,a-1):match("%w"))and not lower:sub(at,at):match("%w")then
hits=hits or{}
table.insert(hits,{a,b,color})
end
end
end
if hits and#hits>1 then table.sort(hits,function(a,b)return a[1]<b[1]end)end
return hits
end
local tabs={[1]="Contracts",[3]="Crew",[4]="Map",[5]="People",[6]="News",[7]="Options"}
local categories={"All","Gang members","Civilians","Animals","Dead","Rivals"}
local categoryWidths={65,161,109,107,81,122}
Display.order={1,3,4,5,6,7}
Display.tabCount=#Display.order
Display.noticeCount=4
local portrait={}
do
local spans=[==[DUBQ$4/3,,*+$5/3GWCRBVCQ$I;F0-+-$;28$N;GDWCRAVCR$=4;3,+,$704CWCR?WCR$K=H$/-/4+**$0,/$G7ABXCR>WCR$A7>8*)*$H7B$hG[@XCR=WCR$8269+**$8/5$Q<I$hFZ?WCR<WCR$615:*)*$4.2$M:F%eFY>WCR;WCR$2.1=+)*$B5>%eFY=WCR:WCR$4/3?*)*$=39%bEW<WCR9WCR$I;FA*)*$K9E$hFZ<WCR9WCR$504B*)*$T=K$fFZ;WCR8WCR$K=H-*)*&%%%6*)*$:07$gG[;WCR8XCR$827,*)*'&&&6)()$7.4$U=L$gG[:WCR8WCR,*)*'%%%7*)*$0+/$C5>$hG[:WCR7XCR$D9AB)()'/+.$[@P$eGZ9WCR7XCR$1-0.'''8+*+&=2:$L8E$jG]9XCR6XCR$D8AE)()&Q;I%eEY8XCR6XCS$/,/E)()$7/5&`BU$jH]8XCS5YDS$M=HC)))'-*-$;07'dEX7YCS5ZDS$=4:D)()$.+.%<29$-),$=29$^BS%jH\7YCS5ZET$-*-%&%&C('($0,/%H8B%=19&eFZ6YDS5ZES%%%%0*)*8&&&$+)+$:28&N9G$_BT$jI]6ZDS4[ET$A6=%'''.+*+<&&&$1,0$N9F$[@Q$N;G7[DT4[ET$0,/$'&'5*)*7$$$$.*-$L:E$_BT$H7B$gG[5[DT4\ET6)()9$$$$*(*$H8C7\DT3\FT$M>H+'''+*)*>$$$$@3<$^AS$gGZ4\ET3]FU$=4:*'&&)*)*B$$$$5-3$Z@P4]EU3]FU%*(*'%%%*)()D$$$$.)-4]EU2^FU$D8AR%%%$907$fHZ2[ET2^FU$3.2,)()J$$$.\ET'N>L$C:E1^GU$SAM*+*+M$$$$?3;,]FU%L=K'C9E1^GU$?5<)+)+N$$$$+(+-]EU$R?N'A8C1^FU(,*,Q$$$+]EU'M=J&>7B0_GU$D8@'+*+R$$$*^FU+D9E0_GU$5/3&*)*R$$$$/*.*^FU&R@M(C9D0_GU%+*+S$$$$)')$C5?-]ET(D:E/`GU$K;D%)()S$$$$*(*$U?L+_FT*C9E/`GU$5/3$)()T$$$$/*.+`FT+D9E/`GTU$$$$*(*$G8A*aGT,J<H.aGT$S@JT$$$%,),+`FS(S@M%ZCQ$L=J$^EQ.aGT$Q?HS$$$%+)+$K9D(aGS'UAM)^ER$Q@L$aFS.bGT$S?IS$$$%/+/(aFS'J<H*`FS$T@M$bGS/bGSR$$$%+),$T=J'dGS$VAM'F:F%T@L(bGS$VBM$eHT/cGS$:15Q$$$$+),$=2:'dGT%UAL(G:F)bFS$WBN$eHT/cGS$WAJP$$$%.*.)aEQ)K<G%WAM'aFR$XBN$gIT0dGR$C6;O%$%$,),$O:H)eGR&T?K(I;F$WAM(aFQ1eGR$2-/M%%%$*(+$<19)fGS$XAL,Q>I%cFQ%ZCN$hHS1fGQ$O;BL%%%$*(*$0+/$L9E$^BQ(eFP+YAL'bEP%[CM$hHR1hGP$D6:L%%%$-*-$G6B$6-3-fFO$XAK*eFP%\BM$iGQ1iGO$1-/K%%%$-*-$C4>$2+/$H7B-jGO$\CL(gGP'XAK$jGP0jGN$[@F&*)*H%%%$.*.%;18$'&'$_BQ-kHN$]CL(fFN&K<F$U?I$dEN0kGM$X>C&+*+G%%%$.*.%;07$$$$$7.4.mHN$]BK&hFM)K;E$V?I1mFL'+**E%$$$,),%6.3%%%%$P;I$nHT-nGL$]BJ%lGL$^BJ*N<F/nGK$D67$-+,H%%%&0+/%%$$$-),$T=L$hEY-oGK$]BI%jEK+Q=G-pGJ$Q:<$/,-$**+H%%%&0+/&%%%%?2;%Y>P%mHX*pGJ$`CI$oGK+]AH$gEK+rGI$I78&,+,H%%%&.*-&%$%$)'*$M9G$&%&$G6C%1+0$G7B$Z@Q%nGT&rGI%eDH*kEI$ZAI%oHK(tHI$\>?$@34(*)*G%%%&,),'%%%%4-2%*(*$0*/$G5A$[>Q'hFZ%rGM%eDH)pGI$gEJ$YAH%qHK%uII$kDD$K78$1-.)+*+&%%%E%%%%+(+(%%%$3,1&&%%$F5A$]?S&J7D$T<K'hFX$hEK(sGH%gDH$ZAH%rHJ$tHI$N89,***G%%%%*(*(%%%$*')%%%$$3,1$P:I$C4?)*(*$?2:$M9F$[@P%lHY'tGI%hDG$\AG%tHI$6/0,+*+G%%%-&%%%9/6,'&'%1+/$=29$R<J$_CT$oIY%tHI&dCG%uHH-+*+&%%%M%%%$.*.,('($3-2$?3;%Z@P)iFY$iDH%`AF%vGG,+*+'%%%A%%%6&&&+0,/%=2:$L9E&dDX%cCI%vGF,+*+'%%%@%%%4%%%2+)+$:17$Q;I%gEU%vHG,*)*T&%&6+)+$K:E$iGV$vIJ,)))&%%%P&&&8+)+$<18$hGT%*)*%%%%(*)*&%%%%*)*N&&&9+)+$F7@$,+,&&&&(*)*&&%&%*)*R&&&)*)*/))*$6.3$*)*&&&&['&''+*+(%%%.*)*_&&&&*)*)&%&-))*$/,.&&&&['&'&*)*)%%%'***+)()&&%&%+*+R&&&&***'&&&%+*+)%%%'***+((($.+-^'&&$+*+*&%&&+*+'%%%)*)*U&&&'*)*'%%%%*)*)%%%&**+(&%&))()s'&'s'&'s'''s'''s'''s'''s''']==]
local x,y=0,0
for i=1,#spans,4 do
local n,r,g,b=string.byte(spans,i,i+3)
local stop=x+n-35
table.insert(portrait,{x,y,stop,(r-35)/85,(g-35)/85,(b-35)/85})
x=stop
if x==80 then x=0 y+=1 end
end
assert(x==0 and y==80,"Portrait data incomplete")
end
local sites=components.siteView
local shore,landColor,coastline,landBands=sites.shore,sites.land,sites.coastline,sites.bands
local fontCache={}
local function font(ui,px,bold)
if not ui.load_font then return nil end
local key=if bold==2 then 1000+px elseif bold then -px else px
if fontCache[key]==nil then
local file=if bold==2 then "BarlowCondensed-Bold.ttf" elseif bold then "Inter-SemiBold.ttf" else "Inter-Regular.ttf"
local ok,id=pcall(ui.load_font,"InPerpetuityFonts/"..file,px)
fontCache[key]=if ok and id then id else false
end
local id=fontCache[key]
if id and ui.measure_text("M",id)>0 then return id end
return nil
end

function Display.draw(ui,v,angle)
if not v.open and not v.toast and not v.notices and not v.tags and not v.contact and not v.talk and not v.ask and not v.siteCard and not v.diagnostic then return end
local sw,sh=ui.viewport_size()
if sw<320 or sh<200 then return end
local scale=math.min(sw*.90/1440,sh*.845/900)
local left,top=(sw-1440*scale)/2,(sh-900*scale)/2
local alpha=if v.open or v.talk then 1 else v.opacity or 1
local function rect(x,y,w,h,c,r,a)
ui.draw_rect(left+x*scale,top+y*scale,w*scale,h*scale,c[1],c[2],c[3],(a or 1)*alpha,(r or 0)*scale)
end
local function dot(x,y,r,c)rect(x-r,y-r,r*2,r*2,c,r)end
local function line(x,y,u,z,c,thick)
ui.draw_line(left+x*scale,top+y*scale,left+u*scale,top+z*scale,c[1],c[2],c[3],alpha,math.max(1,(thick or 1)*scale))
end
local function face(n,bold)
if bold==2 then
n=if n<=24 then 23 elseif n<=27 then 26 elseif n<=30 then 29 elseif n<=34 then 31 elseif n<=40 then 37 else 43
elseif bold then
n=if n<20 then 18 elseif n<=21 then 20 elseif n<=23 then 22 elseif n<=26 then 24 elseif n<=30 then 28 elseif n<=36 then 32 elseif n<=40 then 37 else 42
else
n=if n<=19 then 18 elseif n<=21 then 20 elseif n<=24 then 23 else 26
end
return font(ui,math.clamp(math.floor(n*scale+.5),10,128),bold)
end
local small,normal,strong,big=face(23),face(26),face(28,true),face(39,true)
local function heading(n)return face(n,true)end
local function width(s,f)return ui.measure_text(s,f)/scale end
local function fit(s,span,f)
if width(s,f)<=span then return s end
local function shorten(n)
while n>0 and n<#s and math.floor(string.byte(s,n+1)/64)==2 do n-=1 end
return s:sub(1,n).."..."
end
local lo,hi=0,#s
while lo<hi do
local n=math.ceil((lo+hi)/2)
if width(shorten(n),f)<=span then lo=n else hi=n-1 end
end
return shorten(lo)
end
local function badge(kind,x,y,r,owner)
local c=signalColor[kind]or owner or white
local u=r/16
dot(x,y,r+2,night)
dot(x,y,r,if kind=="War" or kind=="Planned" then scarlet else c)
if kind=="War" then
for sign=-1,1,2 do
local d=sign*u
line(x-6*d,y+9*u,x+5*d,y-9*u,white,2.6*u)
line(x+4*d,y-7*u,x+10*d,y-3*u,white,4*u)
line(x+2*d,y-4*u,x+8*d,y,white,3*u)
end
elseif kind=="Planned" then
rect(x-2*u,y-10*u,4*u,12*u,white,u)
dot(x,y+7*u,2.4*u,white)
elseif kind=="Intel" then
dot(x,y-5*u,4.5*u,night)
rect(x-8*u,y+u,16*u,7*u,night,3*u)
elseif kind=="Takeover" then
dot(x,y,13*u,night)
line(x,y+u,x,y-6*u,c,2.5*u)
line(x-u,y-u,x+5*u,y+3*u,c,2.5*u)
elseif kind=="Objectives" then
line(x,y-9*u,x,y+2*u,night,3*u)
dot(x,y+8*u,2*u,night)
elseif kind=="Down" then
rect(x-6*u,y-10*u,2.6*u,20*u,night)
rect(x-4*u,y-9*u,12*u,9*u,night)
elseif kind=="Pinned" then
dot(x,y-3*u,8*u,night)
line(x-4*u,y+2*u,x+u,y+10*u,night,3*u)
line(x+4*u,y+2*u,x-u,y+10*u,night,3*u)
dot(x,y-3*u,3*u,c)
elseif kind=="Contract" then
rect(x-10*u,y-7*u,20*u,14*u,night,1)
line(x-10*u,y-6*u,x,y+u,c,2*u)line(x,y+u,x+10*u,y-6*u,c,2*u)
else
rect(x-8*u,y-4*u,16*u,12*u,night)
line(x-9*u,y-3*u,x+u,y-9*u,night,3*u)line(x-u,y-9*u,x+9*u,y-3*u,night,3*u)
rect(x-5*u,y,10*u,8*u,c)
rect(x-5*u,y+3*u,10*u,1.6*u,night)
end
end
local onBlue=false
local function label(s,x,y,w,c,f,align)
if not s or s=="" then return end
local hits=if c==ink or c==night then nil else mentions(s)
s=fit(s,w,f)
if align then x+=(w-width(s,f))*align end
local function draw(a,b,tone)
if b<a then return end
local px=x+(if a==1 then 0 else width(s:sub(1,a-1),f))
local r,g,bv=tone[1],tone[2],tone[3]
if onBlue then
if tone==white or tone==ink or tone==night then r,g,bv=1,1,1
elseif tone==muted or tone==body or tone==lilac then r,g,bv=.87,.93,1
else r,g,bv=.68+.32*r,.68+.32*g,.68+.32*bv end

end
ui.draw_text(math.floor(left+px*scale),math.floor(top+y*scale),s:sub(a,b),r,g,bv,alpha,f)
end
local start=1
if hits then
for _,h in ipairs(hits)do
if h[1]>#s then break end
draw(start,h[1]-1,c)
draw(h[1],h[2],h[3])
start=h[2]+1
end
end
draw(start,#s,c)
end
local function paragraph(s,x,y,w,c,f,row,limit,align)
local n,part=1,""
local hits=mentions(s)
if hits then
for _,h in ipairs(hits)do
s=s:sub(1,h[1]-1)..s:sub(h[1],h[2]):gsub(" ","\1")..s:sub(h[2]+1)
end
end
for gap,word in s:gmatch("(%s*)(%S+)")do
if hits then word=word:gsub("\1"," ")end
local t=if part=="" then word else part..gap..word
if n<limit and part~="" and width(t,f)>w then
label(part,x,y,w,c,f,align)
y+=row n+=1 part=word
else part=t end
end
label(part,x,y,w,c,f,align)
return y+row
end
local function attitude(d)
if d=="Hates you" or d=="Dislikes you" or d=="Rival" then return red end
if d=="Likes you" or d=="Respects you" then return mint end
return body
end
local function keyWidth(key,f)
local prefix=symbolPrefix[key]
if prefix then return if prefix=="" then 24 else width(prefix,f)+27 end
return width(key,f)
end
local function keyText(key,x,y,w,c,f,bg)
local prefix=symbolPrefix[key]
if not prefix then label(key,x,y,w,c,f,.5)return end
local span=keyWidth(key,f)
x+=(w-span)/2
if prefix~="" then label(prefix,x,y,span-24,c,f)end
x+=span-12 y+=12
if key=="Cross" or key=="A/Cross" then
line(x-8,y-8,x+8,y+8,c,3.5)
line(x-8,y+8,x+8,y-8,c,3.5)
else
dot(x,y,11,c)
dot(x,y,7.5,bg)
end
end
if v.talk then
local t=v.talk
local tone=colors[t.owner]or mint
local items=if t.sub then t.approaches else t.items
local y=734-45*#items
local l,w=-left/scale,sw/scale
for i=1,20 do rect(l,y-146+6*i,w,6,night,0,.042*i)end
rect(l,y-20,w,(sh-top)/scale-y+20,night,0,.88)
local function signed(n)return if n==0 then "0" else(if n>0 then "+" else "")..n end
label(t.name,28,y-3,451,white,if width(t.name,big)>451 then strong else big)
label(t.group,29,y+47,450,tone,face(24,true))
label(t.rank.."  /  "..t.trait.."  /  "..(if t.down==false then "Wounded" else "Incapacitated"),29,y+81,461,body,face(20))
local mood=if t.fear>=80 then "Terrified" elseif t.fear>=55 then "Shaken" else "Guarded"
label("Fear  "..t.fear,28,y+137,127,gold,face(22,true))
label(mood..(if t.cue then "  /  "..t.cue else ""),160,y+140,315,body,face(19),1)
rect(29,y+175,446,6,hairline,3)
rect(29,y+175,4.46*t.fear,6,gold,3)
label("Willingness   "..(t.resolve or t.fear).." / 100",28,y+202,451,white,face(22,true))
label("Trust   "..signed(t.trust or 0).."     /     Loyalty   "..signed(t.loyalty or 0),28,y+235,451,muted,face(20))
if t.sub and questioning[t.trait]and(t.actor.identity.tier or(t.trait~="Hotheaded" and t.trait~="Resourceful"))then
label(t.trait.."    /    "..questioning[t.trait],28,y+273,470,lilac,face(20))
end
if t.revealed and not t.sub then
label(t.revealed,550,y,842,mint,face(22,true))
paragraph(t.prompt,550,y+32,842,white,face(20),23,3)
else
paragraph(t.prompt,550,y+4,842,white,normal,31,3)
end
for i,item in ipairs(items)do
local y=y+109+45*(i-1)
local active=i==(t.sub or t.row)
local chance=not t.sub and t.chances[i]
local note,style=nil,muted
if chance then
local why=chance.reason
if not why then note=chance.odds.."% chance" style=gold
elseif why=="told" then note="Answered" style=mint
elseif why=="wait" then note="Wait   "..chance.seconds.."s"
elseif why=="unknown" then note="0%   /   No raid intel"
elseif why=="noVacancy" then note="0%   /   No vacancies"
elseif why=="vacant" then note="0%   /   No boss"
elseif why=="noLead" then note="No new leads"
elseif chance.required then
note="0%   /   "..(if why=="repeatAsk" then "Retry at " else "Need ")..chance.required.." fear"
else note="0%   /   Refused" end
elseif item.press and t.press then note="Already used" end
if active then
rect(526,y,888,41,focusBlue,10)
elseif i>1 and i-1~=(t.sub or t.row)then line(550,y-2,1390,y-2,rule)end
local title=if item.mercy and t.confirmMercy then "Confirm truce   /   Close contract without payment" elseif item.topic=="locate" then t.lookup or item[1]else item[1]
onBlue=active
label(title,550,y+7,if note then 542 else 840,if active then white else body,face(22,active))
if note then label(note,1110,y+8,280,if active then white else style,face(20,true),1)end
onBlue=false
end
local f=face(20)
local back=if t.sub then "Back" else "Leave"
if v.buttons then
local parts={"D-pad    Move",v.buttons.accept,"Select",v.buttons.back,back}
local gaps={48,15,48,15,0}
local x=970
for i,key in ipairs(parts)do x-=(keyWidth(key,f)+gaps[i])/2 end
for i,key in ipairs(parts)do
local w=keyWidth(key,f)
keyText(key,x,858,w,white,f,night)
x+=w+gaps[i]
end
else
label("Arrows    Move         Enter    Select         Backspace    "..back,526,858,888,muted,f,.5)
end
return
end
local function tagText(s,x,y,c,f)
x=math.floor(x+.5)y=math.floor(y+.5)
local d=math.max(1,math.floor(scale+.5))
ui.draw_text(x-d,y-d,s,0,0,0,alpha*.72,f)
ui.draw_text(x+d,y+d,s,0,0,0,alpha*.97,f)
ui.draw_text(x,y,s,c[1],c[2],c[3],alpha,f)
end
local occupied={}
local function reserve(x,y,h)
table.insert(occupied,{left=x-6,top=y-4,bottom=y+h+4})
end
local function nameplates(tags)
local size=(v.nameSize or 90)/100
local lift=(v.nameHeight or 0)*scale
local title=font(ui,math.max(10,math.floor(math.max(13,18*scale)*size+.5)),true)
local caption=font(ui,math.max(10,math.floor(math.max(11,14*scale)*size+.5)),false)
local row=math.max(12,math.ceil(math.max(16,21*scale)*size))
local height=row*2+3
local used={}
local function free(x,y,r)
if x-r<4 or x+r>sw-4 or y<4 or y+height>sh-4 then return false end
for _,u in ipairs(used)do
if math.abs(x-u.x)<r+u.half and math.abs(y-u.y)<height then return false end
end
return true
end
for _,t in ipairs(tags)do
if not(t.x and t.y and t.x>0 and t.x<1 and t.y>0 and t.y<1)then continue end
local name=t.name
local info=(if t.job then "Target / " else "")..t.info
local tone=if t.job then gold else colors[t.owner]or body
local attitudeText=t.disposition
local wa=ui.measure_text(name,title)
local wb=ui.measure_text(info,caption)
local wc=if attitudeText then ui.measure_text(attitudeText,caption)+math.ceil(14*scale*size)else 0
local half=math.min((sw-16)/2,math.ceil(math.max(wa,wb+wc)/2)+6)
local x,y=t.x*sw,t.y*sh-lift
local origin=math.clamp(y-height-5,5,sh-height-5)
local mid=math.clamp(x,half+5,sw-half-5)
local px,py
local step=(half+6)*(if mid<sw/2 then -1 else 1)
for _,dir in ipairs({-1,1})do
for n=0,#used do
local a=origin+dir*n*height
if a<4 or a+height>sh-4 then break end
local limit=sw-4-half
for _,b in ipairs(occupied)do
if a+height>b.top and a<b.bottom then limit=math.min(limit,b.left-half)end
end
local anchor=math.min(mid,limit)
if free(anchor,a,half)then px=anchor
elseif anchor+step<=limit and free(anchor+step,a,half)then px=anchor+step
elseif anchor-step<=limit and free(anchor-step,a,half)then px=anchor-step end
if px then py=a break end
end
if px then break end
end
if not py then continue end
table.insert(used,{x=px,y=py,half=half})
if px~=mid or py~=origin then
local tip=if py>origin then py-3 else py+height-3
local edge=math.clamp(x,px-half+9,px+half-9)
local dist=math.min(1,row/math.max(1,math.abs(y-tip),math.abs(x-edge)))
ui.draw_line(edge,tip,edge+(x-edge)*dist,tip+(y-tip)*dist,tone[1],tone[2],tone[3],alpha*.76,1)
end
tagText(name,px-wa/2,py,if t.job then gold else white,title)
tagText(info,px-(wb+wc)/2,py+row,tone,caption)
if attitudeText then tagText(attitudeText,px+(wb+wc)/2-ui.measure_text(attitudeText,caption),py+row,attitude(attitudeText),caption)end
if t.job and t.focus and x>15 and x<sw-15 and y>2 and y<sh-10 then
for _,d in ipairs({-1,1})do ui.draw_line(x+7*d*size,y,x,y+5*size,gold[1],gold[2],gold[3],alpha,2*size)end
end
end
end
if not v.open and v.contact then
local p=v.contact
local x,y=.86*sw,.953*sh
local f=face(20,true)
reserve(x-math.max(ui.measure_text(p.name,f),ui.measure_text(p.disposition or "",face(18))),y-24*scale,44*scale)
tagText(p.name,x-ui.measure_text(p.name,f),y-24*scale,white,f)
f=face(18)
if p.disposition then tagText(p.disposition,x-ui.measure_text(p.disposition,f),y,attitude(p.disposition),f)end
end
local function alerts()
if v.ask then
local prompt="Question     "..v.ask.." or LT/L2 + D-pad Right"
local f=face(21,true)
local span=width(prompt,f)+36
left=sw-(span+29)*scale
top=sh-217*scale
reserve(left,top,46*scale)
rect(0,0,span,46,night,23,.82)
label(prompt,0,11,span,white,f,.5)
end
local bottom=if v.contact or v.ask then 242 else 36
if v.diagnostic then
left=sw-477*scale
top=sh-(bottom+120)*scale
reserve(left-15*scale,top-10*scale,140*scale)
rect(-15,-10,464,140,night,15,.91)
for n,t in ipairs(v.diagnostic)do
label(t,0,(n-1)*24,433,if n==1 then mint else body,face(if n==1 then 21 else 18,n==1))
end
bottom+=162
elseif v.siteCard then
left=sw-407*scale
local height=if v.siteCard.attackers then 145 else 119
top=sh-(bottom+height)*scale
reserve(left,top,height*scale)
sites.draw(v.siteCard,face,width,rect,dot,line,label,content.emblems,colors,night,white,body,mint,red,gold)
bottom+=height+9
end
local notices=v.notices or(v.toast and{v.toast})
if not notices then return end
Notices.draw(notices,Display.noticeCount,bottom,face,width,rect,line,label,paragraph,badge,
function(w,offset,h,opacity,dx)
left=sw-(w+29-dx)*scale
top=sh-offset*scale
alpha=opacity
reserve(left,top,h*scale)
end)
alpha=1
end
if not v.open then
alpha=1
alerts()
alpha=v.opacity or 1
if v.tags then nameplates(v.tags)end
return
end
ui.draw_rect(0,0,sw,sh,.008,.012,.028,.52,0)
local section=heading(29)
local function headingFit(text,x,y,span,fg,size,align)
local f=heading(size)
if width(text,f)>span then f=heading(math.max(17,math.floor(size*span/width(text,f))))end
label(text,x,y,span,fg,f,align)
end
rect(-1,-1,1442,892,rule,32,.78)
rect(0,0,1440,890,night,31)
content.brand(rect,dot,line,night,white)
local split=if v.naming or v.atlas then nil elseif v.inbox then 490 elseif v.settings then 812 elseif v.inspect then 848
elseif v.tree then nil else 682
if split then
rect(1,108,split-1,681,panel,0,.66)
line(split,108,split,789,rule)
end
line(34,106,1406,106,rule)
line(34,790,1406,790,rule)
local prev,nextTab=(if v.buttons then v.buttons.tabs else "Q / E"):match("(%w+)%s*/%s*(%w+)")
local function shoulder(x,s)
if not s then return end
rect(x,35,37,35,tile,10)
label(s,x,42,37,body,face(18,true),.5)
end
shoulder(216,prev)shoulder(1144,nextTab)
content.navigation(v,tabs,rect,dot,line,label,face,night,muted,white,focusBlue,pink,rule,Display.order)
if v.alert then

paragraph(v.alert,1200,14,230,red,face(20),23,3)
elseif v.conflict then
local e=v.conflict
local c=signalColor[e.kind]
local hot=e.kind=="War"
line(1194,20,1194,86,rule)
badge(e.kind,1222,27,16)
headingFit(if hot then "Turf war" else "Raid tip",1245,15,96,c,22)
if hot then label(e.time,1359,17,67,white,face(22,true),1)end
local lines=width(e.place,face(20,true))>218
if hot then paragraph(e.place,1212,if lines then 49 else 56,218,white,face(20,true),23,2)
else
label(e.short,1337,18,96,white,face(18),1)
paragraph(e.place,1212,if lines then 40 else 46,218,white,if lines then face(18,true)else face(20,true),20,2)
label(e.time,1212,if lines then 81 else 72,218,body,face(19))
end
elseif v.crewLabel then
label(v.crewLabel,1194,22,210,mint,face(24,true),1)
label(v.held..(if v.held==1 then " operation" else " operations"),1194,57,210,muted,face(19),1)
end
local pad=v.buttons
local find=v.people and v.find
local confirm=if pad then pad.accept else "Enter"
local back=if pad then pad.back elseif v.naming then "Esc" else "Backspace"
local function keycap(x,key,verb,w,primary)
local button=pad and(key==confirm or key==back)
local f=face(20,true)
local dpad=pad and(key=="Up" or key=="Down" or key=="Left" or key=="Right" or key=="Left / Right" or key=="Up / Down" or key=="D-pad")
local kw=if dpad then 38 else math.max(38,keyWidth(key,f)+(if button then 15 else 18))
local span=w-kw-15
local vf=face(if primary then 22 else 21,true)
if width(verb,vf)>span then vf=face(18,true)end
if primary then
x+=math.max(0,span-width(verb,vf))
rect(x-10,815,kw+math.min(span,width(verb,vf))+39,57,focusBlue,19)
end
rect(x,825,kw,37,if primary then white else body,if button then 19 else 9)
if dpad then
local function arm(name,a,b,w,h)
rect(x+a,825+b,w,h,if key=="D-pad" or key:find(name,1,true)then night else{.71,.72,.77},1)
end
arm("Up",14,4,10,10)arm("Down",14,23,10,10)
arm("Left",5,14,10,9)arm("Right",23,14,10,9)
rect(x+14,839,10,9,if key=="D-pad" then night else{.71,.72,.77})
else keyText(key,x,832,kw,night,f,white)end
label(verb,x+kw+12,832,span,if primary then white else body,vf)
end
if v.inbox then
if v.pane=="payment" then
keycap(40,back,v.back,227)
keycap(285,confirm,"Review payment",330)
label(v.ledger,620,832,440,body,face(20),1)
rect(1090,818,310,50,white,15)
label(v.review,1096,827,298,ink,heading(26),.5)
elseif v.pane=="review" then
keycap(40,back,"Cancel",274)
label(v.review.."    /    Check BuckMe before confirming",311,830,555,gold,face(21))
keycap(875,if v.secondarySelected then "<" else confirm,v.paid,248,not v.secondarySelected)
keycap(1141,if v.secondarySelected then confirm else ">",v.retry,259,v.secondarySelected)
else
keycap(40,back,v.back,227)
if v.tabs then
keycap(285,"Down","Inbox",255)
keycap(570,confirm,"Open Contracts",321,true)
else
if v.pane~="text" and v.pane~="tools" then keycap(285,confirm,"Select",195)end
if v.pane=="text" then
keycap(285,"Left","List",182)
keycap(490,"Up / Down",if v.scroll.last>0 then "Scroll" else "Move",274)
if v.primary then keycap(770,confirm,"Actions",212)end
elseif v.pane=="actions" then
keycap(490,"Left","List",168)
keycap(678,"Up",if v.scroll.last>0 then "Letter" else "Tabs",254)
elseif v.pane=="list" then keycap(490,"Right","Open contract",358)
else keycap(490,"Up","List",271)end
end
label(v.ledger,950,if v.review or v.credit then 817 else 832,447,body,face(20),1)
label(if v.review then "Down    "..v.review else v.credit,997,847,400,if v.review then gold else muted,face(19),1)
end
else
keycap(40,back,v.back,258)
if v.atlas then
if v.tabs then keycap(316,"Down","Owners",260)
elseif v.atlas.selectedSite then
keycap(316,"Up / Down","Site",305)
keycap(668,"Right","Owners",315)
else
keycap(316,"Up / Down","Owner",305)
keycap(668,"Left","Sites",315)
end
elseif v.tree then
if v.tree.focus then
keycap(316,"Up / Down",v.nav,352)
keycap(705,"Left","Sites",302)
elseif v.tree.operation then
keycap(311,"Up / Down",v.nav,310)
if not v.tree.crew then keycap(646,"Left","Raid",200)end
keycap(868,"Right","Officers",225)
end
elseif v.tabs then keycap(316,if pad then "D-pad" else "<  >","Change tab",410)
elseif v.naming then
if pad then keycap(316,"D-pad","Move",330)else keycap(316,"Backspace","Erase",330)end
elseif v.team then
if v.team.cash and v.team.cash.picking then
if not v.team.cash.confirm then keycap(313,"Up / Down","Amount",316)end
elseif v.team.cursor then keycap(313,"Down","Open",295)
else keycap(313,"Up / Down","Move",295)end
if not v.team.posting and not v.team.manage and not(v.team.cash and v.team.cash.picking)then keycap(626,"Left / Right","Section",389)end
elseif v.inspect then
if v.selectHit then keycap(316,"Up / Down","Choose hit",420)
else
keycap(316,"Left / Right","Rotate",364)
keycap(713,"Up / Down","Zoom",334)
end
elseif v.nav then
local across=v.editing or v.filterCursor or(find and find.col and find.enabled and not find.choices)
keycap(316,if across then "Left / Right" elseif find and find.choices then "Up / Down" elseif pad then "D-pad" else "Up / Down",v.nav,478)
if find and not v.filterCursor and not find.col and v.first==1 and v.selected==1 then
keycap(792,"Up","Sort & filter",287)
end
elseif v.secondary then keycap(316,"<  >","Choose",390)end
if v.tabs then
keycap(1055,confirm,if v.atlas then "Choose owner" else "Open "..tabs[v.tab],345,true)
elseif v.primary and v.secondary then
keycap(856,if v.secondarySelected then "<" else confirm,v.primary,245,not v.secondarySelected)
keycap(1123,if v.secondarySelected then confirm else ">",v.secondary,277,v.secondarySelected)
elseif v.primary then
keycap(1095,confirm,v.primary,305,true)
elseif v.foot then label(v.foot,if v.earlier then 1000 else 866,831,if v.earlier then 400 else 534,muted,small,1)end
end

local function rail(x,y,h,n,start,total)
if not total or total<=n then return end
local thumb=math.max(28,h*n/total)
rect(x-1,y+(h-thumb)*(start-1)/(total-n),5,thumb,muted,3,.65)
end
local function listRow(i,selected,y,w,h,inactive)
local active=selected==i
onBlue=active and not v.tabs and not inactive
if active then
rect(40,y,w,h,if onBlue then focusBlue else tile,13)
elseif i+1~=selected then rect(59,y+h+2,w-33,1,muted,0,.22)end
return active
end
local function pages(x,w,n)
local unit=if v.ops then "sites" elseif v.people then(if n==1 then "person" else "people")else(if n==1 then "story" else "stories")
label(if n==v.total then n.." "..unit else v.first.." - "..(v.first+n-1).." of "..v.total,x,147,w,muted,small,1)
end
local function locator(x,y,w,h,z)
return sites.locator(rect,line,label,face,muted,x,y,w,h,z)
end
if v.order then return components.orders.draw(v.order,rect,line,dot,label,paragraph,face,headingFit,colors,locator,ink,white,muted,body,rule,mint,gold,red)end
if v.legend then return content.mapKey(v.legend,rect,dot,line,label,face,colors,night,white,body,muted,rule,badge)end
if v.atlas or v.ops then return content.atlas(v,rect,dot,line,label,face,heading,colors,landBands,coastline,shore,landColor,night,rule,white,muted,pink,badge,paragraph,width,rail,listRow,signalColor,mint,gold,body,locator)end
if v.naming then return personnel.crewName.draw(v.naming,rect,dot,line,label,paragraph,face,heading,colors,night,rule,white,muted,pink,mint,lilac)end
if v.team then return content.crewPanel(v.team,rect,dot,line,label,paragraph,face,heading,colors,night,rule,white,muted,pink,mint,lilac,rail,listRow,width,v.tabs,locator,components.funds)end
if v.inbox then
local function drawContact()
local px,py,step=math.round(left+523*scale),math.round(top+128*scale),64*scale/80
for _,s in ipairs(portrait)do
local dx=math.sqrt(1600-(s[2]+.5-40)^2)
local x,y=math.round(math.max(40-dx,s[1])*step),math.round(s[2]*step)
local w,h=math.round(math.min(40+dx,s[3])*step)-x,math.round((s[2]+1)*step)-y
if w>0 and h>0 then ui.draw_rect(px+x,py+y,w,h,s[4],s[5],s[6],1,0)end
end
end
return content.inbox(v,portrait,rect,dot,line,label,paragraph,face,width,rail,listRow,
white,body,muted,ink,panel,tile,rule,focusBlue,pink,mint,gold,red,scale,drawContact)
end
local function affiliation(p)
return if p.role=="Police officer" then p.role else p.group.."    /    "..p.role
end
local function condition(t)
return if t=="Dead" then red elseif t=="Wounded" or t=="Incapacitated" then gold else mint
end
local function health(p)
return if p.status=="Dead" then "Dead" else(p.report and p.report.outcome)or p.status
end
local function hitCaption(item)
if item.caption then return(if item.equipped then "Equipped   /   " else "Weapon   /   ")..item.caption end
return nil
end
local function lastSeen(p,x,y,w)
local state=health(p)
headingFit(state,x,y,w*.48,condition(state),31)
local age="Last seen  /  "..p.age
label(if width(age,face(20))>w*.52 then p.age else age,x+w*.48,y+7,w*.52,muted,face(20),1)
label(p.where,x,y+37,w,body,small)
end
local function contact(p,x,y)
dot(x,y,35,tile)
local c=colors[p.owner]or muted
rect(x-35,y-35,70,70,c,35,.23)
if p.owner=="Animal" then
for _,a in ipairs({-1.1,-.36,.36,1.1})do dot(x+20*math.sin(a),y-17*math.cos(a),5,white)end
rect(x-13,y+2,26,18,white,9)
else
local first=p.name:match("^.[\128-\191]*")or ""
local last=p.name:match("%s(.[\128-\191]*)%S*$")or ""
label((first..last):upper(),x-33,y-16,66,white,strong,.5)
end
end
if v.inspect then
local p=v.inspect
local r=p.report or{}
local state=health(p)
local tint=condition(state)
local frames=r.frames
local multi=frames and#frames>1
local hit=if frames then frames[v.frame]or r else r
local offset=if multi then 278 else 0
if multi then
label("Hit history",45,143,175,white,face(26,true))
label((#frames+1-v.frame).." / "..#frames,219,146,73,body,small,1)
local slot=260/#frames
for i=1,#frames do rect(40+(i-1)*slot,186,slot-4,4,if i==v.frame then pink else rule)end
for i,item in ipairs(frames)do
local top=207+(i-1)*96
local on=i==v.frame
local active=on and v.selectHit
if on then rect(40,top,260,88,if active then focusBlue else tile,12)else line(99,top+91,299,top+91,rule)end
label(tostring(#frames+1-i),55,top+27,32,if active then white elseif on then pink else muted,strong,.5)
label(item.part or "Unknown",99,top+15,194,if on then white else body,face(21,true))
label(if i==1 then "Latest" elseif frames[1].t==item.t then "Same second" else(frames[1].t-item.t).."s earlier",99,top+48,191,if active then white else muted,face(20))
end
end
local mode,direction,located,estimated=Figure.draw(line,dot,rect,41+offset,139,782-offset,575,hit,Figure.subject(p),state=="Dead",angle or .38,v.zoom)
label(mode or "Pose unavailable",45+offset,730,356,muted,small)
label(string.format("%.2fx",v.zoom),692,729,130,white,face(22,true),1)
label("Encounter journal",873,141,359,muted,face(22,true))
label("#"..p.uid,1234,145,154,muted,small,1)
headingFit(p.name,873,176,515,white,43)
label(affiliation(p),873,227,515,colors[p.owner]or body,small)
line(873,267,1388,267,rule)
lastSeen(p,873,277,515)
line(873,357,1388,357,rule)
local which=if multi then "Hit "..(#frames+1-v.frame).." of "..#frames else "Hit"
label(if hit.region then which.."    /    "..(hit.part or hit.region)elseif r.outcome then "Impact location unknown" else "No injury recorded",873,373,515,if hit.region then white else muted,if hit.region then strong else small)
local caption=hitCaption(hit)
if caption then label(caption,873,411,515,body,face(21))end
if hit.injury then
label(if hit.path then "Simulated path" else "Estimated injury",873,457,280,muted,face(22,true))
if hit.severity then
label(({"Minor","Moderate","Severe","Critical"})[hit.severity],1176,456,210,if hit.severity==4 then red elseif hit.severity==3 then gold else body,face(22,true),1)
end
paragraph(hit.path or hit.injury,873,488,515,white,face(24,true),26,2)
end
if direction then
for i=0,4 do line(873+i*10,562,879+i*10,562,tint,2.5)end
label(if estimated then "Estimated point and direction" else "Estimated direction",940,549,433,muted,face(21))
elseif hit.region then
label(if located then "Direction unavailable" else "Region only   /   No exact impact point",873,549,515,muted,face(21))
end
local y=if hit.region then 608 elseif caption then 478 else 447
local lines=math.floor((758-y-36)/24)
line(873,y-16,1388,y-16,rule)
if r.answer and r.answer~="Refused to talk" then
label("Questioning",873,y,512,muted,face(22,true))
y+=35
for tip in r.answer:gmatch("[^\n]+")do
y=paragraph(tip,873,y,515,body,face(18),19,2)+2
end
elseif p.life then
label("John Dog's file",873,y,512,white,face(24,true))
paragraph(p.life..(if p.sighting then "  "..p.sighting.text else ""),873,y+34,512,body,face(21),24,lines)
elseif p.sighting then
label("Binocular sighting",873,y,512,white,face(24,true))
paragraph(p.sighting.where..". "..p.sighting.text,873,y+34,512,body,small,27,3)
else
if v.selectHit then
label("Select a hit to rotate and zoom.",873,661,515,body,normal)
elseif multi then
label("Back returns to hit history.",873,661,515,body,normal)
end
end
return
end
if v.news then
local stories=v.news
label("Leonida News",50,137,299,white,heading(32))
local p=stories[v.history]
if not p then label("No activity yet",711,410,675,white,big,.5)return end
pages(337,293,#stories)
rail(657,194,569,#stories,v.first,v.total)
for i,r in ipairs(stories)do
local y=193+(i-1)*96
listRow(i,v.history,y,594,91)
local title=r.headline or r.place or r.who
local span=width(title,face(24,true))
local single=span<=552
local top=y+(if single then 14 else 6)
label(r.topic or r.who,61,top,411,signalColor[r.signal]or muted,face(20,true))
label(r.age,479,top,134,muted,face(20),1)
paragraph(title,61,top+(if single then 30 else 26),552,white,face(if span>925 then 20 elseif single then 24 else 22,true),25,2)
end
onBlue=false
local title=p.headline or p.place or p.who
local x=717
if p.signal then badge(p.signal,733,155,16)x=760 end
label(p.topic or p.who,x,140,476,signalColor[p.signal]or pink,face(24,true))
label(p.age,1243,141,143,muted,small,1)
local long=width(title,heading(42))>1200
local y=paragraph(title,715,178,672,white,if long then big else heading(42),if long then 43 else 49,3)+14
if p.place and not title:find(p.place,1,true)then
label(p.place,717,y,669,lilac,face(22,true))
y+=35
end
line(717,y,1386,y,rule)
y+=18
local bottom=if v.earlier then 660 else 765
local reserve=if p.context then 106 else 0
local rows=math.floor((bottom-y-reserve)/35)
local compact=width(p.body,normal)>rows*585
local step=if compact then 27 else 32
y=paragraph(p.body,717,y,669,white,if compact then small else normal,step,math.max(1,math.floor((bottom-y-reserve)/step)))
if p.context then y=paragraph(p.context,717,y+14,669,muted,small,28,math.max(1,math.floor((bottom-y-14)/28)))end
if v.earlier then
local topY=math.min(y+23,664)
rect(708,topY,684,108,panel,15)
label("Earlier report",730,topY+12,599,pink,face(20,true))
paragraph(v.earlier,730,topY+41,608,white,face(22,true),25,2)
line(1356,topY+46,1364,topY+54,pink,2)line(1364,topY+54,1356,topY+62,pink,2)
end
return
end
if v.people then
local items,sel=v.people,v.selected
label("People",50,140,299,white,section)
do
local x,from,to=707,707,707
local previous=v.filterFrom or v.filter
local cursor=v.filterCursor or v.filter
rect(707,130,681,51,panel,12)
for i,name in ipairs(categories)do
local w=categoryWidths[i]
local selected=i==v.filter
local focused=i==v.filterCursor
if i==previous then from=x end
if i==cursor then to=x end
if focused then rect(x,131,w,49,focusBlue,11)
elseif selected then rect(x+2,132,w-4,47,tile,10)end
label(name,x,142,w,if focused or selected then white else body,face(20,true),.5)
x+=w+7
end
local p=1-(1-(v.filterSlide or 1))^3
local oldSpan=categoryWidths[previous]
rect(from+(to-from)*p+12,178,oldSpan+(categoryWidths[cursor]-oldSpan)*p-24,3,pink,1)
if v.filterCursor then
label("Up    Tabs        Down    Results",984,729,401,body,small,1)
elseif not(find and find.col)then
label("Left / Right    Categories",984,729,401,body,small,1)
elseif not find.choices then
label("Up    Categories        Down    Results",984,729,401,body,small,1)
end
end
local choices=find and find.choices
if find then
local x=40
for i,w in ipairs({158,242,178})do
local focused=find.col==i
local enabled=i==1 or find.enabled
local tone=if focused then white elseif not enabled then muted elseif i==2 then colors[find.color]or pink else pink
if focused then rect(x,187,w,45,focusBlue,10)else line(x,232,x+w,232,rule)end
label(find.labels[i],x+14,198,w-49,tone,face(20,true))
if enabled then
local d=if focused and choices then -3 else 3
local cx=x+w-21
line(cx-7,210-d,cx,210+d,tone,2.5)
line(cx,210+d,cx+7,210-d,tone,2.5)
end
x+=w+8
end
if choices then
rect(40,241,594,#choices*47+8,panel)
for i,s in ipairs(choices)do
local y=245+(i-1)*47
local on=i==find.choice
if on then
rect(44,y,586,46,focusBlue,9)
end
label(s,66,y+10,502,if on then white else body,face(22,true))
if i==find.committed then
local c=if on then white else pink
line(590,y+22,597,y+29,c,3)line(597,y+29,612,y+14,c,3)
end
end
end
end
if find and(#items==0 or find.loading)then
if not find.loading then label("0 results",337,147,293,muted,small,1)end
label(if find.loading then "Sorting..." elseif find.active then "No matches" elseif v.filter==6 then "No active rivals" else "No encounters here yet",710,405,672,white,big,.5)
if v.filter==6 and not find.active and not find.loading then
label("A rival must beat you once or survive two fights with you.",708,465,678,muted,small,.5)
elseif find.active and not find.loading then
label("Try a different family or rank.",710,466,672,muted,normal,.5)
end
return
elseif#items==0 then
label("No encounters here yet",150,410,1140,white,big,.5)
return
end
pages(337,293,#items)
if not choices then rail(657,if find then 244 else 200,if find then 516 else 551,#items,v.first,v.total)end
for i,r in ipairs(items)do
if choices then break end
local y=if find then 244+(i-1)*87 else 198+(i-1)*94
local active=listRow(i,sel,y,594,if find then 81 else 86,v.filterCursor or(find and find.col))
if find then y-=4 end
label(r.name,66,y+10,if find then 383 else 448,if active then white else body,if width(r.name,strong)>383 then face(20,true)else strong)
label(r.age,if find then 455 else 518,y+14,if find then 154 else 91,muted,face(20),1)
local police=r.role=="Police officer"
local who=if police then r.role elseif colors[r.owner]then r.group.."  /  "..r.role else r.group
label(who,66,y+49,350,if police then{.53,.78,1}else colors[r.owner]or muted,if width(who,small)>350 then face(20)else small)
local state=health(r)
label(state,427,y+49,181,condition(state),face(20,true),1)
end
onBlue=false
local p=items[sel]
do
local tone=colors[p.owner]or body
local m=v.memory
if v.formerGang then m=m or{}end
contact(p,743,233)
headingFit(p.name,795,195,592,white,43)
label(affiliation(p),796,246,387,tone,small)
label("Journal ID   #"..p.uid,1189,248,199,muted,face(20),1)
local notes,rows={},0
if m then
local function note(title,text)
if not text then return end
local lines=if width(text,face(20))>513 then 2 else 1
rows+=lines
table.insert(notes,{title,text,lines})
end
note("First meeting",m.first)
note("Former gang",v.formerGang)
note("Turning point",m.change or m.turn)
if m.read then note(m.read.tag,m.read.cue)
elseif m.arc and m.arc~=m.trait then note("Personality",m.arc)else note("Latest",m.latest)end
local hint=if p.owner=="Crew" then Team.management[m.trait]else questioning[m.trait]
if hint then note("Trait",m.trait.."   /   "..hint)end
note(if m.rival then "Rival" else "Relationship",m.detail or m.bond)
note("Nickname",m.earned)
end
for k=#notes,1,-1 do
if rows<=9 then break end
if notes[k][3]==2 then rows-=1 notes[k][3]=1 end
end
local r=p.report or{}
local beside=rows>0 and#notes<=3 and not(p.life or p.sighting or r.outcome or r.region or r.answer or r.joined or r.personal)
local step=math.min(32,math.floor(200/math.max(1,rows)))
local bottom=if rows==0 or beside then 710 else 702-rows*step
local y=bottom+13
if rows>0 and not beside then
line(707,bottom,1388,bottom,rule)
for _,note in ipairs(notes)do
label(note[1],710,y,155,muted,face(18,true))
paragraph(note[2],872,y,515,body,face(20),step,note[3])
y+=step*note[3]
end
end
local state=health(p)
line(707,284,1387,284,rule)
local mode=Figure.draw(line,dot,rect,707,301,244,bottom-316,r,Figure.subject(p),state=="Dead",angle or .38,1)
local x=975
lastSeen(p,x,301,412)
line(x,379,1387,379,rule)
y=393
local spacing=math.min(30,math.floor((bottom-y-5)/5))
local function detail(t,c)
if t then label(t,x,y,412,c or body,face(20))y+=spacing end
end
if r.region then
local hits=if r.frames and#r.frames>1 then#r.frames.." hits" else "Hit"
detail(hits.."    /    "..(r.part or r.region),if state=="Dead" then red else gold)
elseif r.outcome then detail("Impact location unknown",muted)
elseif not p.life and not p.sighting then detail("No injury recorded",muted)end
detail(hitCaption(r),white)
if r.personal and p.status~="Dead" then detail(if p.waiting then "Outcome pending" else "Remembers you",gold)end
if r.joined then detail("Recruited by "..r.joined,tone)end
if r.answer then
local tips=string.split(r.answer,"\n")
detail(if#tips>1 then#tips.." answers   /   Inspect for details" else tips[1],body)
end
if beside then
for _,note in ipairs(notes)do
line(x,y+7,1387,y+7,rule)
label(note[1],x,y+17,412,muted,face(20))
y=paragraph(note[2],x,y+44,412,white,small,25,2)+3
end
elseif(p.life or p.sighting)and y+80<=bottom then
label(if p.life then "John Dog's file" else "Through binoculars",x,y,412,white,face(24,true))
paragraph(p.life or p.sighting.text,x,y+32,412,body,face(21),24,math.floor((bottom-y-32)/24))
end
label(mode or "Pose unavailable",710,729,273,muted,small)
end
return
end

if v.settings then
local s,k=v.settings,v.selected
local groups={[1]="Map and names",[8]="Alerts and contracts",[12]="System"}
local switches=Display.switches or{}
Display.switches=switches
local y=114
for i,opt in ipairs(s)do
if groups[i]then
label(groups[i],57,y+7,370,muted,face(20,true))
if i==12 then
label("Updates via Install Perpetuity.exe",151,y+8,306,muted,face(17))
label(v.slot,461,y+8,194,muted,face(19),1)
label("v0.5.14",662,y+8,98,muted,face(19),1)
end
y+=30
end
if i==k then listRow(i,k,y,738,35)
elseif not groups[i]and i~=k+1 then line(58,y-2,760,y-2,rule)end
label(opt[1],58,y+5,363,if i==#s then red else white,face(24,i==k))
local value=opt[2]
if i>=8 and(value=="On" or value=="Off")then
local target=if value=="On" then 1 else 0
local p=if onBlue then target+((switches[i]or target)-target)*.68 else target
switches[i]=p
rect(702,y+3,58,31,{.29-.1*p,.3+.49*p,.33+.05*p},16)
dot(718+26*p,y+18.5,12.5,white)
elseif i==14 then
local ink=if i==k then white else muted
line(748,y+12,754,y+18,ink,2)
line(754,y+18,748,y+24,ink,2)
else
local editing=i==k and v.editing
label(if editing then "<   "..value.."   >" else value,420,y+6,340,if i==#s then red else body,small,1)
end
onBlue=false
y+=36
end
local opt=s[k]
label(groups[if k>=12 then 12 elseif k>=8 then 8 else 1],853,140,530,pink,face(20,true))
label(opt[1],852,175,536,white,if width(opt[1],big)>536 then strong else big)
local nextY=paragraph(opt[3],853,231,534,body,small,29,7)
if k==#s then
line(853,nextY+16,1387,nextY+16,rule)
label("Campaign",853,nextY+33,230,muted,small)
label(v.slot,1089,nextY+33,297,white,small,1)
return
end
if k==14 then return end
if k==15 then
local x=853
for _,key in ipairs(v.hotkeys)do
local span=if#key<3 then 72 else 140
local selected=key==opt[2]
rect(x,nextY+25,span,50,if selected then focusBlue else tile,11)
label(key,x,nextY+37,span,if selected then white else body,face(21,true),.5)
x+=span+9
end
label("Current key",853,nextY+103,230,muted,small)
label(v.activeKey,1089,nextY+103,297,white,small,1)
return
end
top+=math.min(0,nextY+33-461)*scale
label("Preview",853,461,228,white,face(22,true))
local valueColor=if opt[2]=="On" then mint elseif opt[2]=="Off" then muted else pink
label(opt[2],1077,458,310,valueColor,face(24,true),1)
line(853,498,1387,498,rule)
local x=1120
if k>=2 and k<=7 then
rect(853,520,534,165,panel,17)
if s[2][2]=="Off" and k<=5 then
label("Floating names are off",854,603,532,muted,small,.5)
else
local who=s[3][2]
local all=who=="Everyone nearby"
local target=who=="Contract targets"
if k==7 then
for _,d in ipairs({-1,1})do line(x+188*d,650,x+235*d,650,muted,2)end
end
alpha=v.opacity
nameplates({{name=if all then "Maya Cruz" else "Noel Pierre",owner=if all then "Civilian" else "S4S",
info=if all then "Civilian / Met" elseif target then "Under escort" else "San4San / Captain",
job=target,disposition=if all then "Likes you" else "Hates you",
x=(left+x*scale)/sw,y=(top+650*scale)/sh}})
alpha=1
end
if k>=4 then
local n=if k==4 then(v.opacity-.2)/.8 elseif k==5 then(tonumber(opt[2]:match("%d+"))-15)/45
elseif k==6 then(v.nameSize-70)/60 else(v.nameHeight+20)/80
rect(874,707,492,7,rule,4)
rect(874,707,492*n,7,pink,4)
dot(874+492*n,711,12,white)
label(({"20%","15 m","70%","-20"})[k-3],865,734,115,muted,face(18))
label(({"100%","60 m","130%","+60"})[k-3],1262,734,115,muted,face(18),1)
end
elseif k==1 or k==11 or opt[1]=="Contract sites" then
rect(853,522,534,211,panel,17)
for _,d in ipairs({-174,-75,35,151})do line(x+d,526,x+d+44,729,rule,8)end
line(857,652,1383,573,rule,11)
line(857,725,1383,646,rule,7)
if k~=11 then
content.emblems.mask(955,660,19,{.32,.87,1},night,rect,dot,line)
if k==1 then badge("Planned",x,610,20)end
if opt[2]:find("^All")then
content.emblems.draw("M7",1034,569,19,colors.M7,rect,dot,line)
content.emblems.draw("Crew",1280,650,19,mint,rect,dot,line)
end
elseif opt[2]=="On" then
content.emblems.target(x,628,27,white,rect,dot,line)
else
rect(x-83,545,166,166,gold,83,.34)
dot(x,628,19,gold)
label("?",x-18,613,36,night,face(28,true),.5)
end
else
local sample=({
[9]={"BuckMe","Last credit   +$120"},[10]={"Search area","Look for the person in the letter."},
[13]={"Menu open","New message from John Dog","Promotion, loss or revenge"},
[12]={"Nova Auto Junkyard","GTA tasks 3   /   Regroup no","Defenders 8   /   Reassigned 0   /   Raiders 0"}})[k]
if opt[2]=="Off" then label("Hidden during play",854,556,532,muted,small,.5)
elseif k==8 then
left+=925*scale top+=522*scale
sites.draw({id="M7",owner="M7",title="Nova Auto Junkyard",action="Alerted",status="Leader active",remaining=8},
face,width,rect,dot,line,label,content.emblems,colors,night,white,body,mint,red,gold)
else
rect(853,522,534,40+32*#sample,panel,18)
for i,text in ipairs(sample)do
label(text,875,540+32*(i-1),490,if i==1 then white else body,face(if i==1 then 23 else 20,i==1))
end
end
end
return
end
if v.tree then
return personnel.familyView(v,rect,line,dot,label,paragraph,headingFit,face,width,badge,colors,ink,panel,rule,white,body,muted,
focusBlue,mint,red,gold,pink,lilac,officerPerk,Team.management,locator)
end
label(v.kicker,55,162,1300,mint,normal)
label(v.title,55,216,1312,white,big)
local y=304
for i,s in ipairs(v.lines)do
local active=not v.tabs and i==v.history
rect(50,y,1338,72,if active then tile elseif i%2==1 then panel else ink,0)
paragraph(s,71,y+12,1290,body,normal,28,2)
y+=78
end
end

return Display
end)()

local Journal,Ambient=personnel.journal,components.ambient

local Start=(function()
-- Perpetuity | VISE 0.9.7 runtime. Keep every native on the game tick.
local function launch(vise,C,cfg,S,Display,Nav,NPC,Input,GameKit)
local CREW=C.player
local services=content.services
local Incident,Ownership=personnel.encounters,personnel.ownership
S.storyApi=vise.story
Display.useGroups(C.groups)
local function log(text)vise.log("[Perpetuity] "..tostring(text))end
local function handle(h)return type(h)=="string" and#h==16 and h~=string.rep("\0",16)end
local errors={}
local function call(name,sig,...)
if name=="PED::GET_CURRENT_TARGET_FOR_PED" or name=="PED::GET_MELEE_TARGET_FOR_PED" then
if errors[name]or not services.targetReady(call,errors,...)then return nil end
end
local ok,a,b,c=pcall(vise.native.call,name,sig,...)
if ok then return a,b,c end
if not errors[name]then errors[name]=true log(name.." unavailable: "..tostring(a))end
return nil
end
local function exists(h)return handle(h)and call("ENTITY::DOES_ENTITY_EXIST","h->b",h)==true end
local function dead(h)return call("ENTITY::IS_ENTITY_DEAD","h->b",h)end
local function pos(h)return call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)end
local function hit(h,by)
return handle(h)and handle(by)and call("ENTITY::HAS_ENTITY_BEEN_DAMAGED_BY_ENTITY","h,h,b,b->b",h,by,true,true)==true
end
local function distance(x,y,z,p)
if not x or not y or not z then return math.huge end
return math.sqrt((x-p.x)^2+(y-p.y)^2+(z-p.z)^2)
end
local function clock(s)
s=math.max(0,math.ceil(s))
return string.format("%d:%02d",math.floor(s/60),s%60)
end
local function range(d)
return if d>999 then string.format("%.1f km",d/1000)else tostring(math.floor(d)).." m"
end
local w,journal,people,storage
local slot,loadNumber,detected,highWater=nil,0,nil,0
local recovering
local retry,wait=0,0
local filters={"All","Gang","Civilian","Animal","Dead","Rivals"}
local ui={choice=0,mail=1,filter=1,order=1,family=1,rank=1,person=1,open=false,tab=1,option=1,fam=1,feed=1,gamepad=false}
local defaults=table.clone(ui)
local blockGame,guardKeys=ControlPass(vise,log)
local padInput=Controller(vise.input,cfg,call,log,vise.events)
local operations={}
for i,p in ipairs(C.sites)do if not p.retired then table.insert(operations,i)end end
local order,owners={},{}
for n,id in ipairs(S.teams)do order[id]=n end
local function groupSites()
local changed=false
for i,b in ipairs(w.bases)do
if owners[i]~=b.owner then changed=true owners[i]=b.owner end
end
if changed then
local selected=if ui.sorted then operations[ui.ops]else nil
table.sort(operations,function(a,b)
local x,y=owners[a],owners[b]
if x==y then return C.sites[a].label<C.sites[b].label end
return(order[x]or 100)<(order[y]or 100)
end)
if selected then ui.ops=table.find(operations,selected)end
end
if not ui.sorted then
local event=w.war or w.plan or w.claim
if event then ui.ops=table.find(operations,event.site)or 1
else
local earliest=math.huge
for k,i in ipairs(operations)do
local due=if w.bases[i].tasks then 0 else w.bases[i].vacantUntil
if due and due<earliest then earliest=due ui.ops=k end
end
end
end
ui.sorted=true
end
GameKit.install({hooks={},busy=function()return ui.open end})
local map=MapMarkers(vise,Nav,C,log,S,cfg)
local rt={marks=Nav.BlipTracker.new(),
actors={},dirtyAt=0,savedSeq=-1,lastCredit=-100,alertSeq=-1,
infoAt=0,elapsed=0,attempts=0,checkAt=0}
local initial=table.clone(rt)
local function notify(title,body,seconds,shortcut,pay,offer,signal)
local list=rt.notices or{}
rt.notices=list
local event=if signal=="War" then w.war elseif signal=="Planned" then w.plan else nil
table.insert(list,{title=title,body=body,shortcut=shortcut,pay=pay,offer=offer,signal=signal,event=event,remaining=(seconds or 6)+3})
end
local function advanceNotices(dt)
local list=rt.notices
if not list then return end
for i=#list,1,-1 do
local offer,event=list[i].offer,list[i].event
if(offer and(offer~=w.job or offer.active))or(event and event~=w.war and event~=w.plan)then table.remove(list,i)end
end
if not list[1]or ui.open or ui.talk then return end
for i=1,math.min(#list,Display.noticeCount)do
list[i].remaining-=dt
list[i].arrival=math.min(1,(list[i].arrival or 0)+dt/.21)
end
local bottom=list[1]
if bottom.remaining<=0 then
bottom.slide=math.min(1,(bottom.slide or 0)+dt/.25)
if bottom.slide>=1 then
table.remove(list,1)
if list[1]then list[1].remaining=math.max(list[1].remaining,1.25)end
end
end
end
local function extra(part)
local news=w.news
if(not part or part==1)and news[1]~=rt.newsWritten then
local worked,saved=pcall(storage.set,"worldNews",news)
if worked and saved then rt.newsWritten=news[1]
elseif not rt.newsError then log("News save deferred.")rt.newsError=true end
end
if part~=1 then journal:save(part)end
end
local function save(later)
if rt.blocked or not w then return false end
rt.extra=nil
local ok,done=pcall(function()return storage.set(cfg.saveKey,Mail.storage(w))end)
rt.noSave=not(ok and done==true)
rt.dirtyAt=w.t+(if rt.noSave then 5 else 15)
if not rt.noSave then
rt.savedSeq=w.seq
if later then rt.extra=1 rt.serial=w.serial else extra()end
elseif not rt.warned then log("Campaign write refused. Payments paused.")rt.warned=true end
return not rt.noSave
end
local function crewLabel()
local name=personnel.crewName.clean(w.crewName)
C.groups[CREW].label=if name=="" then "Your crew" else name
if journal then journal.families=nil journal.search=nil end
Display.useGroups(C.groups)
end
local function loadCampaign(seed)
local ok,value=pcall(storage.get,cfg.saveKey)
if ok and value~=nil then ok=pcall(Mail.restore,value)end
if not ok or(value==nil and recovering==slot)or(value~=nil and not S.valid(value))then
rt.blocked="Cannot read this campaign. Check your InPerpetuity.json backup."
log(rt.blocked)
return false
end
w=value or S.new(seed+tonumber(slot:sub(5))*1009)
if value then S.retireSites(w)end
rt.takes=nil rt.arrivals=nil
crewLabel()
w.recordFrom=w.recordFrom or w.world
journal:cleanSightings(w)
S.bindNames(w,journal)
S.updateNames(w)
Mail.init(w)
local read,news=pcall(storage.get,"worldNews")
w.news=if value and read and type(news)=="table" and news[1]then news else table.clone(w.feed)
Notices.reset(w,rt)
if vise.story and vise.story.flow_refresh then pcall(vise.story.flow_refresh)end
if w.job then
if not w.job.hunt and S.live(w,w.job)then w.job.rank=S.rank(w,w.job.site)end
S.brief(w,w.job)
end
S.resumeTarget(w)
if w.job and not w.job.hunt and w.job.active and w.job.arrived and not w.job.contactClock
and not journal.index[w.job.uid]and not S.discovered(w,w.job.site)then
w.job.arrived=nil w.job.flags.fast=true
end
for _,list in ipairs({w.news,w.feed})do
for _,item in ipairs(list)do
if item.who=="Nemesis" then item.who="Rival" end
if item.text then item.text=item.text:gsub("nemesis","rival")end
if item.text then item.text=item.text:gsub("Handover","Takeover"):gsub("handover","takeover")end
if item.who=="GangBite" or item.who=="Relay" then
item.who=if tostring(item.text):find("BuckMe",1,true)then "Ledger" else "Contracts"
end
end
end
S.upgradeMembers(w,journal.index)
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
w.requestNo=math.max(w.requestNo or 0,highWater)
highWater=w.requestNo
rt.alertSeq=w.seq
if w.event then w.event=nil end
w.encounterAt=math.min(w.encounterAt,w.t+cfg.eventGap+cfg.eventJitter)
w.fire=math.min(w.fire,cfg.fireMax)
if type(w.nextClash)=="number" then w.nextClash=math.min(w.nextClash,w.t+cfg.clashGap)end
if recovering==slot then
notify("Perpetuity restarted","Resumed your saved campaign.",4)
log("Restart complete / "..slot)
elseif w.options.alerts then
notify("Perpetuity loaded",padInput.openHint(),7)
end
recovering=nil
if w.transfer then notify("Transfer on hold","Check the payment in Contracts.",15)end
log(slot.." / "..(if value then "resumed" else "new").." campaign / "..w.jobs.." jobs")
end
local events=vise.events
if events and events.on and events.emit then
events.on("inperpetuity.slots.current",function(r)
if type(r)=="table" and r.generation==loadNumber and loadNumber>0 and type(r.slot)=="string"
and r.slot:match("^SARC%d%d%d%d$")then detected=r.slot end
end)
events.on("inperpetuity.settings",function(r)
if type(r)=="table" and type(r.bank)=="boolean" then cfg.bank=r.bank cfg.fade=r.fade end
end)
events.on("inperpetuity.bank.ready",function(msg)
if type(msg)=="table" and msg.version==1 then rt.bankReady=true end
end)
rt.bankListener=events.on("inperpetuity.bank.result",function(r)
if rt.awaiting and type(r)=="table" and r.id==rt.awaiting and not rt.answer then rt.answer=r end
end)
end
local function holdPayment()
rt.awaiting=nil rt.answer=nil
S.say(w,"Ledger","Payment unconfirmed. Check BuckMe before reviewing it in Contracts.")
log("Bank outcome uncertain. No automatic retry.")
save()
end
local function transfer()
if rt.bankListener and not rt.bankReady and w.t>=(rt.pingAt or 0)then
rt.pingAt=w.t+12
pcall(events.emit,"inperpetuity.bank.ping",{version=1})
end
if rt.bankReady and not rt.loggedReady then
log("Bank companion ready.")
rt.loggedReady=true
end
if rt.awaiting then
if rt.answer then
local r=rt.answer
local state=S.paymentResult(w,r)
rt.awaiting=nil rt.answer=nil
if state=="uncertain" or state=="ignored" then holdPayment()return end
if state=="paid" then
log("Bank request "..r.id.." confirmed +$"..r.amount..". Pending $"..w.pending)
rt.bankStatus=nil
elseif state~=rt.bankStatus then
rt.bankStatus=state
S.say(w,"Ledger",if state=="full" then "Checking is full. Earnings roll over to the next payday."
else "BuckMe unavailable. Earnings roll over to the next payday.")
log("Bank response: "..state..". Earnings retained.")
end
save()
elseif w.t-rt.lastCredit>=15 then holdPayment()end
return
end
if not cfg.bank or w.pending<=0 or w.transfer or rt.noSave or rt.noClock or w.t<rt.lastCredit+12 or S.payable(w)<=0 then return end
rt.lastCredit=w.t
local quote=services.quote(vise,call,rt.me)
if not quote and(not rt.bankReady or not rt.bankListener)then
if not rt.noBridge then
log("Bank companion unavailable. Earnings queued.")
S.say(w,"Ledger","Waiting for the bank. Your earnings are queued.")
rt.noBridge=true
end
return
end
local req=S.requestPayment(w,save,quote)
if not req then return end
highWater=req.id
rt.awaiting=req.id rt.answer=nil
if quote then
local function current()
local ok,gen=pcall(vise.gameui.save_get,"InPerpetuitySlot")
return ok and gen==loadNumber and loadNumber>0 and detected==slot
end
local r=services.deposit(quote,req,call,current)
rt.awaiting=nil
local state=S.paymentResult(w,r)
log("BuckMe / "..req.id.." / "..state.." / $"..r.amount)
if state=="uncertain" or state=="ignored" then holdPayment()return end
if state~="paid" then
S.say(w,"Ledger",if state=="full" then "Checking is full. Earnings roll over to the next payday."
else "BuckMe unavailable. Earnings roll over to the next payday.")
end
save()
return
end
log("Bank request "..req.id.." for $"..req.amount)
local ok=pcall(events.emit,"inperpetuity.bank.request",req)
if not ok then holdPayment()end
end
local clearRequests,endVisit,outside,search
local context
do
local bodies,nextCheck={},0
local function release(b)
if exists(b.h)and b.h~=rt.me and dead(b.h)==true
and call("ENTITY::GET_ENTITY_MODEL","h->u64",b.h)==b.model then b.dir:release(b.h)end
end
function rt.keepBody(dir,h)
dir:untrack(h)
local model=call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
local x,y,z=pos(h)
if not model or not w or not rt.ready or distance(x,y,z,rt)>150 then dir:release(h)return end
for _,b in ipairs(bodies)do if b.h==h and b.model==model then return end end
if#bodies>=16 then release(table.remove(bodies,1))end
table.insert(bodies,{h=h,model=model,dir=dir,expires=w.t+90})
end
function rt.cleanupCast(dir,handOff)
for _,h in ipairs(dir:peds())do
if exists(h)then
if dead(h)==true then rt.keepBody(dir,h)
elseif handOff then
local x,y,z=pos(h)
if z and distance(x,y,z,rt)<145 then dir:release(h)end
end
end
end
dir:cleanup("delete")
end
function rt.releaseBodies(all)
if not all and(#bodies==0 or w.t<nextCheck)then return end
nextCheck=if all then 0 else w.t+.5
for i=#bodies,1,-1 do
local b=bodies[i]
if not exists(b.h)or call("ENTITY::GET_ENTITY_MODEL","h->u64",b.h)~=b.model or dead(b.h)~=true then
table.remove(bodies,i)
else
local x,y,z=pos(b.h)
if all or w.t>=b.expires or distance(x,y,z,rt)>150 then release(table.remove(bodies,i))end
end
end
end
initial.keepBody,initial.cleanupCast,initial.releaseBodies=rt.keepBody,rt.cleanupCast,rt.releaseBodies
end
local function flush()
if rt.scene then Ownership.clear(context(),rt.scene)end
if rt.visit then endVisit()end
if search then search.clear()end
map.clearLeader()
rt.officer=nil rt.tags=nil rt.contact=nil rt.labelMode=nil
rt.marks:cleanup()
for _,actor in ipairs(rt.actors)do
if actor.prior or actor.baseGroup or actor.uniform or actor.postBlock then outside.restore(actor.h,actor)end
end
if rt.scene and rt.scene.hold then
for h,row in pairs(rt.scene.hold)do outside.restore(h,row)end
end
if rt.scene and rt.scene.dogs then
for h,row in pairs(rt.scene.dogs)do outside.restore(h,row)end
end
if rt.scene and rt.scene.escort then rt.scene.escort()end
if rt.scene and rt.scene.guest then rt.cleanupCast(rt.scene.guest)end
if rt.scene and rt.scene.wave then rt.cleanupCast(rt.scene.wave)end
if outside.endDress then outside.endDress()end
rt.scene=nil
rt.actors={}
rt.witnesses={}
rt.failed=nil
rt.focus=nil
end
local function stop()
services.silence(vise,rt)
if S.guard then S.guard.clear()end
rt.localNews=nil
rt.raidLocals=nil
padInput.listen(false)
padInput.reset()
rt.gpsSite=nil
rt.gpsJob=nil
rt.civilianSites=nil
rt.street=nil rt.huntZone=nil rt.visitRetry=nil rt.serviceAfter=nil rt.calmAt=nil
rt.trip=nil
flush()
if people then people.clear()end
rt.releaseBodies(true)
if w then w.event=nil end
map.stop()
ui.talk=nil
ui.open=false
ui.releasing=false
ui.branch=nil
rt.ready=false
if clearRequests then clearRequests()end
end
local function nearest()
local best,d=nil,math.huge
local focus=(w.claim and w.claim.site)or rt.pin or(w.job and not w.job.hunt and w.job.active and w.job.site)
local marked
if focus then
local r=distance(rt.x,rt.y,rt.z,C.sites[focus])
if r<=cfg.spawnRange then marked=r end
end
for i,p in ipairs(C.sites)do
if p.retired then continue end
local r=distance(rt.x,rt.y,rt.z,p)
if r<d then d=r best=i end
end
if marked and d>cfg.radius then return focus,marked end
return best,d
end
local out=buffer.create(16)
local function closest(x,y,z,r,posts)
buffer.fill(out,0,0)
local all=posts==true
if call("PED::GET_CLOSEST_PED","v3,f32,b,b,buf,b,b,b,b->b",x,y,z,r,true,true,out,all,all,all,all)then
local h=buffer.readstring(out,0,16)
if handle(h)and h~=rt.me and not(rt.guard and rt.guard.h==h)then return h end
end
return nil
end
services.population(rt,call,exists,closest,log)
local modelRole={}
local function norm(id)
return if type(id)=="string" then string.upper(id)else ""
end
for _,owner in ipairs(C.rivals)do
for slot,id in ipairs(C.groups[owner].models)do
if owner=="Independent" and C.womanModel(id)then continue end
modelRole[norm(id)]={owner=owner,slot=if owner=="Independent" or owner=="PTT" then 3 else math.min(3,slot)}
end
end
for id,owner in pairs(C.members)do
modelRole[norm(id)]={owner=owner,slot=3}
end
for _,id in ipairs({
"0xE530E201D561E896","0x708B2157705DF8BC","0x24EBDE8C8D81E063","0x0E84B9588F32D6CF","0x932B9BE7DE2F92F8","0xE3A6DDD7804AD39D","0xBEBFDB72998D5E23","0xAC60C214EDB55AB7","0x604BDCAD272422B4","0x8B26CEBE69D22564","0x0C97856545CC05F1","0x7A0C70B1A3894E98","0x68DB25F75050B20C","0x78887FE89F963AE0","0xE018217AD4C1AF4F","0x412877577E3D366F","0xFB846FF0C0C37648","0x21976FDE3AD55F1D",-- vise-validate: model-hash
})do modelRole[norm(id)]={owner="Independent",slot=3}end
local observations={}
local loaded,requested={},{}
outside=components.localSpawns(C,loaded,call,exists,dead,pos,closest,norm,log)
local filterToken
local function localSite(x,y,owner)
local match,dist=nil,cfg.radius^2
for i,site in ipairs(C.sites)do
if site.owner==owner and not site.retired then
local d=(site.x-x)^2+(site.y-y)^2
if d<dist then match,dist=i,d end
end
end
return match
end
local restricted={
{-4932,-2544,325},{-4473,-6928,500},{-7167,-6779,675},
{-5174,1656,430},{-2775,-2902,200},
{-2180,-625,980},{-5906,-2420,425},{-7242,3421,400},
{-7557,1985,250},{1089,-50,250},
}
local function excluded(x,y)
for _,p in ipairs(restricted)do
if(x-p[1])^2+(y-p[2])^2<p[3]^2 then return true end
end
return false
end
local function onSpawn(q)
if not rt.ready or not w or q.source~="game_hook" or not q.x or not q.y or not q.z then return end
local original=norm(q.original_model or q.model)
if((cfg.encounters and cfg.streetGroups)or(w.job and w.job.active))and Ambient[original]and original==norm(q.model)then
if not excluded(q.x,q.y)then
local points=rt.civilianSites or{}
if#points>=64 then table.remove(points,1)end
table.insert(points,{x=q.x,y=q.y,z=q.z,t=w.t})
rt.civilianSites=points
end
return
end
local spec=modelRole[original]
if not spec or original~=norm(q.model)then return end
local placed=outside.locate(original,q.x,q.y,q.z)
if placed and C.sites[placed].owner==spec.owner and w.bases[placed].owner~=spec.owner then
return outside.swap(w,q,placed,spec)
end
local i=localSite(q.x,q.y,spec.owner)
if not i then
if cfg.encounters and not w.event and not rt.enc and not rt.street and w.t>=w.encounterAt and w.tension>=w.fire
and not w.claim and not(w.job and w.job.active and not w.job.hunt)and services.clearOfHunt(rt,q.x,q.y)then
local d=distance(rt.x,rt.y,rt.z,q)
if d>25 and d<110 then
rt.street={x=q.x,y=q.y,z=q.z,owner=spec.owner,model=original,untilTime=w.t+6}
end
end
return
end
local b=w.bases[i]
if b.vacantUntil or(b.head.due and not b.tasks and spec.slot==1)then return "block" end
if outside.independent and b.owner==CREW then
if not(w.war and w.war.site==i and w.war.attacker==spec.owner)and outside.post(q,i,original)then return "block" end
return
end
S.discover(w,i)
local owner=b.owner
local slot=spec.slot
local replacement
if owner~=spec.owner then
local model=C.groups[owner].models[slot]
if outside.appearance then replacement=outside.appearance(owner,slot,q.x,q.y)
if slot==1 and not b.head.originCrew then
local appointed=C.womanModel(b.head.look)
if appointed and loaded[appointed]and table.find(C.groups[owner].models,appointed)then
replacement=appointed
end
end
elseif loaded[model]then replacement=model end
end
if#observations>=60 then table.remove(observations,1)end
table.insert(observations,{x=q.x,y=q.y,z=q.z,i=i,uid=b.head.uid,owner=owner,
role=if slot==1 then "officer" else "guard",
model=norm(replacement or q.model),original=if owner~=spec.owner then original else nil,ends=w.t+12})
return replacement
end

local function original(p)
if p and p.originCrew and type(p.guardModel)=="string" then
local id=norm(p.guardModel)
local hash="0x"..id:sub(3)
local gang=C.groups[p.originCrew]
if Ambient[id]or C.members[hash]or(gang and gang.models and table.find(gang.models,hash))then return hash end
end
if p and C.womanModel(p.look)then return C.womanModel(p.look)end
if p and p.look and C.members["0x"..p.look:sub(3)]then return "0x"..p.look:sub(3)end
if p and p.recruited and Ambient[p.look]then return "0x"..p.look:sub(3)end
end
local function leadModel(b)
local civil=original(b.head)
if civil then return civil end
local models=C.groups[b.owner].models
for _,id in ipairs(models)do if norm(id)==b.head.look then return id end end
return models[1]
end
local function requestModels()
if rt.requestAt and w.t<rt.requestAt then return end
rt.requestAt=w.t+0.75
local wanted={}
local function women(owner)
for _,id in ipairs(C.women[owner]or{})do wanted[id]=true end
end
local function want(owner)
for _,hash in ipairs(C.groups[owner].models)do wanted[hash]=true end
end
local j=w.job
if j and j.active and not j.hunt then
local b=w.bases[j.site]
local d=distance(rt.x,rt.y,rt.z,C.sites[j.site])
if not b.vacantUntil and j.uid==b.head.uid and d<850 then
local lead=leadModel(b)
wanted[lead]=true
if not requested[lead]then
call("STREAMING::REQUEST_MODEL","u64->",lead)
requested[lead]=true
end
if d<560 then
local models=C.groups[b.owner].models
women(b.owner)
wanted[models[2]]=true
if requested[models[2]]or d<300 then wanted[models[3]]=true end
end
end
end
for i,b in ipairs(w.bases)do
local origin=C.sites[i]
if origin.retired or b.vacantUntil or b.owner=="Vacant" then continue end
local near=distance(rt.x,rt.y,rt.z,origin)
if origin.owner~=b.owner and near<850 then
women(b.owner)
local models=C.groups[b.owner].models
wanted[models[2]]=true wanted[models[3]]=true
if b.owner==CREW then wanted[leadModel(b)]=true end
end
if near<560 then
local lead=original(b.head)
if lead then wanted[lead]=true end
if b.vets and(b.owner==CREW or(j and j.active and j.site==i))then
local known=original(S.line(w,i)[1])
if known then wanted[known]=true end
end
if origin.owner~=b.owner then want(b.owner)end
if w.war and w.war.site==i then want(b.owner)want(w.war.attacker)end
end
end
for id in pairs(requested)do
if not wanted[id]then
call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",id)
requested[id]=nil
loaded[id]=nil
end
end
for id in pairs(wanted)do
if not requested[id]or loaded[id]==false then
call("STREAMING::REQUEST_MODEL","u64->",id)
requested[id]=true
end
loaded[id]=call("STREAMING::HAS_MODEL_LOADED","u64->b",id)==true
end
end
clearRequests=function()
outside.clear()
for id in pairs(requested)do call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",id)end
table.clear(requested)
table.clear(loaded)
table.clear(observations)
rt.street=nil
rt.enc=nil
rt.requestAt=nil
end
local function enableFilter(early)
if filterToken or(not early and w.t<(rt.nextHook or 0))then return end
if not early then rt.nextHook=w.t+15 end
if vise.spawn and vise.spawn.on_ped then
local ok,token=pcall(vise.spawn.on_ped,onSpawn)
if ok and type(token)=="number" then filterToken=token log("Native population filter registered.")return end
end
if not early and not rt.warnedSpawn then
rt.warnedSpawn=true
notify("VISE spawn bridge unavailable","Check VISE Core and Luau in this runner.",10)
end
end

local function openSite(i)
flush()
local b=w.bases[i]
local a=w.war and w.war.site==i and w.war
local guard=if not b.vacantUntil and b.vets then S.line(w,i)[1]else nil
rt.scene={i=i,uid=b.head.uid,owner=if b.vacantUntil then CREW else b.owner,handoff=b.vacantUntil,center=C.sites[i],battle=a and a.attacker or nil,
original=not b.vacantUntil and original(b.head),guardModel=original(guard),returningGuard=guard,
seen=false,aware=0,scan=0,probe=0,since=w.t,roster={},raiders=0}
end

local function register(s,h,owner,role,resident,confirmed)
if not exists(h)or h==rt.me or(rt.guard and rt.guard.h==h)or s.roster[h]or dead(h)~=false then return end
if resident and(people.namedResident(h)or(owner~=s.center.owner and not confirmed))then return end
if resident and owner==CREW and outside.independent then
if confirmed and not s.handoff then outside.standby(s,h,rt.me)end
return
end
if resident and owner==CREW and role=="officer" then
local x,y,z=pos(h)
if s.handoff or w.bases[s.i].head.originCrew or not z or math.abs(z-s.center.z)>4
or distance(x,y,z,s.center)>20 then role="guard" end
end
local row={h=h,owner=owner,role=role,resident=resident}
row.homePost=owner==CREW and s.owner==CREW and role~="raider"
row.transferred=resident and confirmed and owner~=s.center.owner
row.staff=row.transferred and role=="guard"
s.roster[h]=row
local returning=not resident and((role=="officer" and s.original)or(role=="guard" and s.guardModel))
and Ambient[norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))]
if returning or owner~=C.sites[s.i].owner then outside.affinity(row,h,rt.me,s.i,true,returning or confirmed,s.battle)end
if role=="raider" then
s.raiders+=1
row.blip=rt.marks:add_entity_blip(h,{style=if owner==CREW then 0xFAAB68A9 else 0x318C617C,scale=.78})
end
table.insert(rt.actors,row)
end

local function contracted(s)
local j=w.job
return j and j.active and j.site==s.i and j.uid==s.uid and s.owner~=CREW and not w.claim
end
local function guardDuty(s,waiting)
if s.dogs then
for h,row in pairs(s.dogs)do
if exists(h)and dead(h)==false then outside.duty(row,rt.me,w.t,NPC,s.roster,s.dogs,rt)end
end
end
if waiting then
for _,p in ipairs(rt.actors)do
if(p.transferred or p.owner==CREW)and not p.down and exists(p.h)and dead(p.h)==false then
outside.duty(p,rt.me,w.t,NPC,s.roster,s.dogs,rt)
end
end
end
end
local function identify(s,waiting)
if not s.checkedPosts then
s.checkedPosts=true
outside.posts(s,rt,modelRole,register,people.namedResident)
end
local budget,scanned=6,false
for index=#observations,1,-1 do
local r=observations[index]
if w.t>r.ends or w.bases[r.i].head.uid~=r.uid or w.bases[r.i].owner~=r.owner then
table.remove(observations,index)
elseif r.i==s.i and w.t>=(r.retry or 0)and budget>0 then
budget-=1
local h=closest(r.x,r.y,r.z,5,r.original~=nil)
local model=if h and exists(h)then norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))else nil
if r.original and(not h or s.roster[h]or(model~=r.original and model~=r.model))
and not scanned and rt.candidates then
scanned=true
for _,other in ipairs(rt.candidates(r.x,r.y,r.z,2)or{})do
if other==rt.me or s.roster[other]or(rt.guard and other==rt.guard.h)or not exists(other)then continue end
local id=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",other))
if id==r.original or id==r.model then h=other model=id break end
end
end
if model and r.original and(model==r.original or model==r.model)then
local x,y,z=pos(h)
if s.bind and(model==r.original or call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h))then
s.bind(h,r.original,x,y,z)
elseif z and model~=r.original
and(x-r.x)^2+(y-r.y)^2+(z-r.z)^2<=1.5^2
and call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)==false
and call("PED::_IS_PED_A_COP","h->b",h)==false and call("PED::IS_PED_A_PLAYER","h->b",h)==false
and h~=rt.me and not(rt.guard and rt.guard.h==h)and not people.namedResident(h)then
register(s,h,r.owner,r.role,true,true)
end
elseif model and model==r.model then
register(s,h,r.owner,r.role,true)
end
if h and s.roster[h]and(model==r.model or model==r.original)then
table.remove(observations,index)
else
r.retry=w.t+.25+(index%6)*.08
end
end
end
if s.probePosts and w.t>=(s.postAt or 0)then
s.postAt=w.t+.22
s.probePosts()
end
if s.dogs or waiting then guardDuty(s,waiting)end
if waiting then return end
if not s.battle and w.t>=(s.nextProbe or 0)then
s.nextProbe=w.t+0.36
local p=s.center
local angle=s.probe*2.399963
local r=(s.probe%5)*9
s.probe+=1
local h=closest(p.x+math.cos(angle)*r,p.y+math.sin(angle)*r,p.z,18)
s.visitor=s.visitor or h
if h and#rt.actors<18 and not s.roster[h]and exists(h)and s.owner==p.owner then
local spec=modelRole[norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))]
local x,y=pos(h)
if spec and x and spec.owner==s.owner and localSite(x,y,spec.owner)==s.i then
register(s,h,s.owner,if spec.slot==1 then "officer" else "guard",true)
end
end
end
if s.handoff or rt.focus or w.claim or w.bases[s.i].head.due or(s.battle and w.war and w.war.leaderDown)then return end
local urgent=contracted(s)
local last=s.missing
if(urgent or(s.owner==CREW and not outside.independent))and last then
if s.owner==CREW and Ambient[last.model]then
if last.before and w.t>=(last.scanAt or 0)then
last.scanAt=w.t+.25
local match
for _,h in ipairs(rt.candidates(last.x,last.y,last.z,2.8)or{})do
if last.before[h]or h==rt.me or s.roster[h]or(rt.guard and h==rt.guard.h)
or not exists(h)or dead(h)~=false or norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))~=last.model
or call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=false
or call("PED::IS_PED_A_PLAYER","h->b",h)~=false or people.namedResident(h)then continue end
if match then match=nil last.before=nil break end
match=h
end
if match then
register(s,match,s.owner,"officer")
end
end
else
local h=closest(last.x,last.y,last.z,2.8)
if exists(h)and norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))==last.model
and(s.owner~=CREW or(not people.namedResident(h)
and call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)==false))then
register(s,h,s.owner,"officer")
end
end
end
local choice,best=nil,math.huge
for _,a in ipairs(rt.actors)do
if a.role~="raider" and not a.down and exists(a.h)then
if s.original and not s.stock then
if a.role~="officer" then continue end
if a.resident and(not a.transferred or norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",a.h))~=norm(s.original))then continue end
end
if not(s.original and not a.resident and a.role=="officer")then
local presented=C.womanModel(call("ENTITY::GET_ENTITY_MODEL","h->u64",a.h))
if(presented~=nil)~=C.isWoman(w.bases[s.i].head)then continue end
end
if urgent then
if not a.resident and a.role=="officer" then choice=a break end
local x,y,z=pos(a.h)
local d=distance(x,y,z,s.center)
if d<=12 and math.abs(z-s.center.z)<=4 and dead(a.h)==false
and call("PED::IS_PED_INCAPACITATED","h->b",a.h)~=true then
local score=d+(if a.role=="officer" then 0 else 2)
if score<best then choice=a best=score end
end
continue
end
if a.staff and w.t-s.since<45 or a.arrived or(s.owner==CREW and(a.role~="officer"
or a.resident and(w.t-s.since<4 or call("PED::IS_PED_FLEEING","h->b",a.h))))then continue end
if a.role=="officer" then choice=a break end
if not choice and w.t-s.since>=4 then choice=a end
end
end
if choice then
s.missing=nil s.retryAt=nil s.noSpace=nil
choice.role="head"
if choice.staff then log("Worker leads / "..s.center.label)end
rt.focus=choice.h
if urgent then
local x,y,z=pos(choice.h)
log(string.format("Contract position / %s / %.1f m from base / %s",s.center.label,
distance(x,y,z,s.center),if choice.resident then "resident" else "director"))
end
if s.owner~=CREW and w.job and w.job.active and w.job.site==s.i and w.options.alerts
and(rt.alertJob~=w.job or w.t>=(rt.nextTargetAlert or 0))then
rt.alertJob=w.job rt.nextTargetAlert=w.t+45
notify(if journal.rivalIds[s.uid]then "Rival nearby" else "Target nearby",S.rank(w,s.i).." "..S.displayName(w.job).."  /  "..C.groups[s.owner].label,4)
end
end
end


local function updateLeader()
local s,h=rt.scene,rt.focus
if rt.visit and rt.visit.hunt then
map.clearLeader()
local lead,x,y,z=search.lead(w)
rt.officer=if lead then{h=lead,i=0,uid=w.job.uid,wx=x,wy=y,wz=z,owner="Civilian"}else nil
return
end
if rt.visit and rt.visit.e.field and rt.visit.e==w.event then
local e=rt.visit.e
s={i=e.site,owner=e.owner,uid=e.uid}
h=rt.visit.lead
end
rt.officer=nil
if not s or not h or w.claim or s.owner==CREW or w.bases[s.i].head.uid~=s.uid
or not exists(h)or dead(h)~=false then map.clearLeader()return end
local x,y,z=pos(h)
if not z or((x-rt.x)^2+(y-rt.y)^2>cfg.leaveRange^2 and not
(s.center and contracted(s)and distance(rt.x,rt.y,rt.z,s.center)<=cfg.spawnRange
and distance(x,y,z,s.center)<=cfg.radius))then map.clearLeader()return end
map.leader(w,h,s.i,x,y,z)
rt.officer={h=h,i=s.i,uid=s.uid,wx=x,wy=y,wz=z,owner=s.owner}
end
local raised=content.optics(call)
local survey=content.sight(call,rt,closest,exists,dead,pos,GameKit,log)
local function updateLabels(fresh)
local v=rt.view
if not v or not rt.ready or ui.open or ui.talk then rt.labelMode=nil return end
local o=w.options
local focus=false
if o.names~=1 then
local flag=call("PLAYER::IS_SPECIAL_ABILITY_ACTIVE","h,i32->b",rt.me,0)
local now=vise.perf.now_ms()
if o.names==2 and now>=(rt.sampleAt or 0)then
local meter=call("PLAYER::_GET_PLAYER_SPECIAL_ABILITY_METER","h,i32->f32",rt.me,0)
if type(meter)=="number" and meter>=0 and meter<=101 then
if rt.meter and rt.meter>meter and rt.meterPed==rt.me and now-rt.sampleAt<350 then
rt.drain=now+260
end
rt.meter=meter rt.meterPed=rt.me
end
rt.sampleAt=now+75
end
focus=flag==true or flag==1 or(o.names==2 and now<(rt.drain or 0))
if focus and not rt.ability then log("Focus labels / "..(if flag==true or flag==1 then "active" else "meter"))end
end
local lens,reach,fov=false,nil,nil
if o.names~=1 then lens,reach,fov=raised(rt.me,vise.perf.now_ms())end
if lens~=rt.binoculars then
fresh=true
rt.binoculars=lens
survey(people,nil)
end
local retained=o.names==2 and not focus and not lens and next(people.identified)~=nil
local mode=if o.names==3 or focus or lens or retained then o.who else 0
if mode~=rt.labelMode or focus~=rt.ability then fresh=true end
rt.labelMode=mode rt.ability=focus
if fresh then
if mode~=0 then people.lens(lens,retained,reach)end
local t=rt.officer
local leader
if t and mode~=0 and(not retained or people.identified[t.h]==t.uid)and people.closeEnough(t.wx,t.wy,t.wz)and(mode~=4 or(w.job and w.job.active and w.job.site==t.i))
and exists(t.h)and call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",rt.me,t.h,true,false)==true then
leader=table.clone(t)
leader.job=w.job and w.job.active and w.job.site==t.i
leader.focus=focus
leader.name=if t.i==0 then w.job.name else S.displayName(w.bases[t.i].head)
leader.info=if t.i==0 then "Under escort" else C.groups[t.owner].label.." / "..S.rank(w,t.i)
local state=people.injury(t.uid)
if state then leader.info..=" / "..state
elseif t.i~=0 and w.bases[t.i].head.hurtAt then leader.info..=" / Remembers you" end
leader.disposition=people.disposition(t.h,t.uid,journal.rivalIds[t.uid])
end
local all=mode==1 or mode==2
if focus and all and not lens then people.focusContact()end
if lens then
survey(people,w.t,reach,fov,leader,not all)
if leader and(people.identified[leader.h]~=leader.uid or not people.subject(leader.h))then leader=nil end
end
rt.tags=if all then people.tags(leader,mode==2,retained)elseif leader then{leader}else nil
rt.contact=if all and not lens and not retained then people.contact()else nil
if mode==2 and rt.contact and not C.groups[rt.contact.owner]then rt.contact=nil end
end
v.tags=rt.tags v.contact=rt.contact
if rt.tags then
for _,t in ipairs(rt.tags)do
people.project(GameKit,t,fresh)
if t.i==0 and t.job then search.identify(w,t,people)end
end
end
end

local function engage(a,target)
if a.owner==CREW then
local scene=rt.scene
local peer=(scene and(scene.roster[target]or(scene.dogs and scene.dogs[target])))or(rt.outside and rt.outside[target])
if not target or target==rt.me or target==rt.car or(rt.guard and target==rt.guard.h)
or(peer and peer.owner==CREW)then return end
if a.station then
if not outside.allow(a,rt.me,scene,target)then return end
if not a.equipped then
a.equipped=true
local kit=NPC.LOADOUTS and NPC.LOADOUTS.POLICE_OFFICER
if kit and NPC.give_loadout then pcall(NPC.give_loadout,a.h,kit)end
call("PED::SET_PED_FLEE_ATTRIBUTES","h,i32,b->",a.h,0,false)
end
elseif a.postBlock then outside.ready(a)end
end
if a.owner==CREW and a~=rt.guard then a.defenseUntil=w.t+5 end
if a.against==target then
if w.t<(a.nextTask or 0)then return end
if a.owner==CREW and call("PED::IS_PED_IN_COMBAT","h,h->b",a.h,target)==true
and(a==rt.guard or call("PED::IS_PED_SHOOTING","h->b",a.h)==true
or call("PED::IS_PED_RELOADING","h->b",a.h)==true
or call("PED::IS_PED_IN_MELEE_COMBAT","h->b",a.h)==true
or call("PED::_IS_PED_TARGETTING_ENTITY","h,h,b->b",a.h,target,false)==true)then
a.nextTask=w.t+2.75
return
end
end
if NPC.set_combat_target(a.h,target)then
a.against=target
a.nextTask=w.t+(if a.owner==CREW then 2.75 else 5)
end
end
local function inCombat(h)
return call("PED::IS_PED_IN_COMBAT","h,h->b",h,rt.me)==true
end
local function spots(h,limit)
if inCombat(h)then return true,true end
local x,y,z=pos(h)
if not x or not z or math.abs(z-rt.z)>6 then return false end
local dx,dy=rt.x-x,rt.y-y
local d=math.sqrt(dx*dx+dy*dy)
if d>limit then return false end
local fx,fy=call("ENTITY::GET_ENTITY_FORWARD_VECTOR","h->v3",h)
if d>2.25 and(not fx or fx*dx+fy*dy<0.62*d)then return false end
return call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",h,rt.me,true,false)==true
end
local function responsible(h)
if hit(h,rt.me)or hit(h,rt.car)then return true end
local src=call("PED::GET_PED_SOURCE_OF_DEATH","h->h",h)
return handle(src)and(src==rt.me or src==rt.car)
end
local function sample(s,exclude)
local harm=false
local nearby=closest(rt.x,rt.y,rt.z,12)
if nearby and nearby~=rt.focus and nearby~=exclude then rt.witnesses[nearby]=w.t end
for n=0,3 do
local angle=(s.scan+n*3)*math.pi/6
local r=if s.scan%2==0 then 9 else 24
local h=closest(s.center.x+math.sin(angle)*r,s.center.y+math.cos(angle)*r,s.center.z,13)
if h and h~=rt.focus and h~=exclude and exists(h)then rt.witnesses[h]=w.t end
end
s.scan=(s.scan+1)%12
for h,last in pairs(rt.witnesses)do
if last+3<w.t or h==rt.focus or h==exclude or not exists(h)then rt.witnesses[h]=nil
elseif hit(h,rt.me)or hit(h,rt.car)then harm=true end
end
return harm
end
local function helpPressed()
if not ui.open and not ui.talk and w.t<=(rt.helpUntil or -1)then rt.helpUntil=nil return true end
return false
end
context=function(dt)
return{call=call,exists=exists,dead=dead,pos=pos,engage=engage,inCombat=inCombat,hit=hit,NPC=NPC,
w=w,rt=rt,log=log,vise=vise,dt=dt or .1,S=S,C=C,people=people,notify=notify,ui=ui,pressed=helpPressed}
end
local visitors=NPC.Director.new({auto_cleanup_on_unload=false})
endVisit=function(reason)
if not rt.visit then return end
if rt.visit.hunt then
local v=rt.visit.roaming
search.clear()rt.witnesses={}rt.huntZone=nil
rt.visit=v
if not v then return end
end
local ended=rt.visit.e
if ended.pendingDiscovery then
log("Encounter left unseen / "..ended.kind.." / "..(reason or "cast lost"))
rt.visitRetry=w.t+cfg.visitRetry
end
if rt.visit.e.field then
local j=w.job
if j and j.uid==rt.visit.e.person and rt.visit.announced then
j.outing=nil
if j.flags.public then j.flags.public=false end
S.say(w,"Contracts","Sighting ended. Find "..S.displayName(j).." at "..C.sites[j.site].label..".")
end
map.clearLeader()
rt.witnesses={}
end
map.encounter(w,nil)
rt.helpUntil=nil
people.outcomes()
if ended.approached then log("Encounter ended / "..ended.kind.." / "..(reason or rt.visit.outcome or "left scene"))end
if ended.approached and not ended.field then
for _,a in ipairs(rt.visit.actors)do
people.detach(a)
if not rt.visit.drive and exists(a.h)and dead(a.h)==false and not a.prone and not inCombat(a.h)
and call("PED::IS_PED_INCAPACITATED","h->b",a.h)==false then
call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h,b->",a.h,false)
if ended.kind=="Funeral" or rt.visit.phase=="talking" then NPC.set_ambient_wander(a.h)end
end
end
end
if ended.approached and rt.visit.drive then rt.visit.drive.releaseOnly=true end
Incident.clear(context(),rt.visit)
rt.cleanupCast(visitors,ended.approached and not ended.field)
rt.visit=nil
w.event=nil
end
local function dry(p)
local height=buffer.create(4)
local wet=call("WATER::GET_WATER_HEIGHT_NO_WAVES","v3,buf->b",p.x,p.y,p.z+.5,height)
return wet==false or(wet==true and buffer.readf32(height,0)<p.z-.1)
end
local function surface(x,y,z)
local ground,normal=buffer.create(4),buffer.create(16)
if call("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD","v3,buf,buf->b",x,y,z,ground,normal)
and buffer.readf32(normal,8)>=.85 then return buffer.readf32(ground,0)end
end
local function walkable(x,y,z,site,source,allowInside)
local p
local crewPost=site and rt.scene and rt.scene.center==site and rt.scene.owner==CREW and not rt.scene.battle
if source=="huntGround" then
if excluded(x,y)or(x+963.1)^2+(y+1010.9)^2<12^2 then return nil,"restricted" end
local floor=surface(x,y,z+2.1)
local localZ=rt.z and math.abs(rt.z-z)
if(not floor or math.abs(floor-z)>3.1)and localZ and localZ>1 and localZ<=12
and(rt.x-x)^2+(rt.y-y)^2<150^2 then
local other=surface(x,y,rt.z+1.65)
if other and math.abs(other-rt.z)<2.5 then floor=other end
end
if not floor then return nil,"ground" end
if not(math.abs(floor-z)<3.1 or(math.abs(floor-z)<=12 and localZ and math.abs(floor-rt.z)<2.5
and(rt.x-x)^2+(rt.y-y)^2<150^2))then return nil,"height" end
for k=0,3 do
local a=k*math.pi/2
local side=surface(x+.72*math.cos(a),y+.72*math.sin(a),floor+1.9)
if not side or not(math.abs(side-floor)<=.35)then return nil,"edge" end
end
p={x=x,y=y,z=floor,source=source}
elseif source=="terrain" then
local floor=surface(x,y,z+2)
if not floor or not(floor<=z+1.5)then return nil,"ground" end
p={x=x,y=y,z=floor}
elseif source=="mesh" then
local a,b,c=call("PATH::_FIND_CLOSEST_NAVMESH_POINT","v3,f32,i32->v3",x,y,z,25,0)
if not c or(a==0 and b==0 and c==0)then return nil,"mesh" end
p={x=a,y=b,z=c}
elseif source=="civilian" or source=="footpath" then
local floor=surface(x,y,z+2)
if not floor or not(math.abs(floor-z)<=1.5)then return nil,"ground" end
p={x=x,y=y,z=floor}
else
local buf=buffer.create(16)
local probe=if source=="auto" then -201 else z
if not call("PATH::GET_SAFE_COORD_FOR_PED","v3,b,buf,i32->b",x,y,probe,true,buf,0)then return nil,source or "path" end
p={x=buffer.readf32(buf,0),y=buffer.readf32(buf,4),z=buffer.readf32(buf,8)}
end
if site then
local d=distance(p.x,p.y,p.z,site)
if not(distance(x,y,z,p)<=25 and d<=cfg.radius-10)then return nil,"bounds" end
if not(p.z<=site.z+5 and p.z>=site.z-15)then return nil,"height" end
if p.z<site.z-5 then
local floor=surface(p.x,p.y,p.z+2)
if not floor or not(math.abs(floor-p.z)<=1.5)then return nil,"ground" end
end
if d>40 then
for _,op in ipairs(C.sites)do
if not op.retired and op~=site and distance(p.x,p.y,p.z,op)<d then return nil,"adjacent" end
end
end
local job=w.job and w.job.active and C.sites[w.job.site]==site
if distance(rt.x,rt.y,rt.z,p)<(if job or source=="terrain" and not crewPost then 4 else 12)then return nil,"player" end
if not dry(p)then return nil,"water" end
if call("PATH::IS_POINT_ON_ROAD","v3->b",p.x,p.y,p.z)~=false then return nil,"road" end
if closest(p.x,p.y,p.z,3,crewPost)or exists(call("VEHICLE::GET_CLOSEST_VEHICLE","v3,f32,u64,i32->h",p.x,p.y,p.z,3,0,0))then return nil,"occupied" end
if source=="terrain" then
for k=0,3 do
local a=k*math.pi/2
local side=surface(x+.65*math.cos(a),y+.65*math.sin(a),p.z+2.1)
if not side or not(math.abs(side-p.z)<=.38)then return nil,"edge" end
end
end
p.source=source or "path"
elseif source~="huntGround" and(not(distance(x,y,z,p)<=(if source=="roam" then 10 else 3))or excluded(p.x,p.y))then return nil end
local interior=call("INTERIOR::GET_INTERIOR_AT_COORDS","v3->i32",p.x,p.y,if source=="huntGround" then p.z+.85 else p.z)
if source=="huntGround" and type(interior)=="number" and interior>0
and call("INTERIOR::IS_COLLISION_MARKED_OUTSIDE","v3->b",p.x,p.y,p.z+.85)==true
and call("INTERIOR::GET_INTERIOR_FROM_COLLISION","v3->i32",p.x,p.y,p.z+.85)==0 then
interior=0
end
if interior~=0 and interior~=-1 then
if source=="huntGround" then
if not allowInside or type(interior)~="number" or interior<=0 or not rt.z or math.abs(rt.z-p.z)>1.8
or call("INTERIOR::GET_INTERIOR_FROM_ENTITY","h->i32",rt.me)~=interior
or call("INTERIOR::IS_INTERIOR_READY","i32->b",interior)~=true then return nil,"interior" end
local a,b,c=call("PATH::_FIND_CLOSEST_NAVMESH_POINT","v3,f32,i32->v3",p.x,p.y,p.z,1,0)
if not c or(a==0 and b==0 and c==0)or not((a-p.x)^2+(b-p.y)^2<=.65^2 and math.abs(c-p.z)<=.4)
or call("INTERIOR::GET_INTERIOR_AT_COORDS","v3->i32",a,b,c+.85)~=interior then return nil,"interior" end
elseif not(site and((w.job and w.job.active and C.sites[w.job.site]==site)
or(crewPost and math.abs(rt.z-p.z)<=3 and call("INTERIOR::GET_INTERIOR_AT_COORDS","v3->i32",rt.x,rt.y,rt.z)==interior))
and interior and interior>0 and distance(p.x,p.y,p.z,site)<=20
and(not source or source=="mesh" or source=="auto")
and call("INTERIOR::GET_INTERIOR_AT_COORDS","v3->i32",site.x,site.y,site.z)==interior
and call("INTERIOR::IS_INTERIOR_READY","i32->b",interior)==true)then return nil,"interior" end
p.interior=interior
elseif source=="huntGround" then
local top=surface(p.x,p.y,p.z+18)
if not top or math.abs(top-p.z)>.6 then return nil,"covered" end
end
if not site then
for _,op in ipairs(C.sites)do if not op.retired and distance(p.x,p.y,p.z,op)<cfg.radius+28 then return nil end end
end
return p
end
local function openSearch()
return content.search(S,rt,content.huntParty(C,NPC,rt,call,exists,dead,pos,walkable,log),
call,exists,dead,pos,hit,responsible,engage,spots,inCombat,sample)
end
search=openSearch()
local raid,accompany,standDown,residents=content.raid(C,NPC,rt,walkable,register,exists,dead,log,call)
local shacks={{-4488.2,-4440.7,2},{-4504.7,-4432.5,4.4},{-4509.9,-4430.2,4.3}}
local function ensureTarget(s,dt)
if s.handoff then return end
local job=contracted(s)
local j=if job then w.job else w.bases[s.i].head
local staffing=s.owner==CREW and not s.battle and not s.staffed and not rt.failed and w.t-s.since>=4
local active=job or((staffing or(s.owner~=CREW and s.original and not s.stock))and not w.claim and not j.due
and not(s.battle and w.war and w.war.leaderDown))
if s.guest and s.guest:pending_count()>0 then
if(not active and not(s.pendingCrew and s.battle))or rt.focus then
rt.cleanupCast(s.guest)s.guest=nil
return
end
s.guest:tick(dt)
return
end
if not active or rt.focus or rt.visit then return end
local site=s.center
if distance(rt.x,rt.y,rt.z,site)>cfg.spawnRange or w.t<(s.retryAt or 0)then return end
local phase=s.probePhase or 1
local p,best,rejected=nil,math.huge,s.rejected or{}
local building=call("INTERIOR::GET_INTERIOR_AT_COORDS","v3->i32",site.x,site.y,site.z)
local indoors=building and building>0 and call("INTERIOR::IS_INTERIOR_READY","i32->b",building)==true
and(not staffing or call("INTERIOR::GET_INTERIOR_AT_COORDS","v3->i32",rt.x,rt.y,rt.z)==building)
local function consider(q,why)
if not q then rejected[why]=(rejected[why]or 0)+1 return false end
local d=distance(q.x,q.y,q.z,site)
if staffing and(d>32 or math.abs(q.z-site.z)>4 and d>20)then
rejected.perimeter=(rejected.perimeter or 0)+1
return false
end
d+=if indoors and q.interior~=building then 20 else 0
if d<best then p,best=q,d end
return best<=12
end
if phase==1 then s.search=(s.search or 0)+1 end
if w.t>=(s.streamAt or 0)then
call("STREAMING::REQUEST_COLLISION_AT_COORD","v3->",site.x,site.y,site.z)
s.streamAt=w.t+2
end
local function route(k)
local a=(s.search+k)*2.399963
local r=if k<=6 then 7+(k-1)*4 elseif k<=10 then 32+(k-7)*5 else 7+(k-11)*8
local mode=if k>10 then "mesh" elseif k%2==0 then "auto" else nil
return consider(walkable(site.x+r*math.cos(a),site.y+r*math.sin(a),site.z,site,mode))
end
local function terrain(k)
local a=((s.search-1)*8+k)*2.399963
local r=if k==0 then 0 else 5+(k-1)*6
return consider(walkable(site.x+r*math.cos(a),site.y+r*math.sin(a),site.z,site,"terrain"))
end
if phase==1 then
if not consider(walkable(site.x,site.y,site.z,site))then
if not indoors or not consider(walkable(site.x,site.y,site.z,site,"mesh"))then
for _,k in ipairs({1,2,11,3})do if route(k)then break end end
end
end
if best>12 and site.label=="Fishing Shacks" then
for _,q in ipairs(shacks)do
if consider(walkable(q[1],q[2],q[3],site,"terrain"))then break end
end
end
if best>12 then
for k=0,2 do if terrain(k)then break end end
end
elseif phase==2 then
for _,k in ipairs({12,4,5,13,6,14,7,8,15,9,10,16})do if route(k)then break end end
elseif phase==3 then
if site.label=="Fishing Shacks" then
local q=shacks[2]
consider(walkable(q[1],q[2],q[3],site,"terrain"))
else terrain(0)end
for k=3,7 do
if p then break end
terrain(k)
end
local points=rt.civilianSites or{}
local budget=6
for n=#points,1,-1 do
if best<=12 then break end
local q=points[n]
if w.t-q.t>45 or distance(q.x,q.y,q.z,site)>cfg.radius-10 then continue end
budget-=1
if consider(walkable(q.x,q.y,q.z,site,"civilian"))or budget==0 then break end
end
end
if not p and(phase==1 or phase==4)then
local path=s.path or{}
s.path=path
for k=#path,1,-1 do
local q=path[k]
if w.t-q.t>35 then table.remove(path,k)
elseif phase==4 and distance(rt.x,rt.y,rt.z,q)>=12 and consider(walkable(q.x,q.y,q.z,site,"footpath"))then break end
end
if not p and not rt.car and distance(rt.x,rt.y,rt.z,site)<=cfg.radius-10
and(#path==0 or distance(rt.x,rt.y,rt.z,path[#path])>=4)
and call("PED::IS_PED_ON_FOOT","h->b",rt.me)==true
and call("ENTITY::IS_ENTITY_IN_AIR","h->b",rt.me)==false
and call("ENTITY::IS_ENTITY_IN_WATER","h->b",rt.me)==false then
local floor=surface(rt.x,rt.y,rt.z+1)
if floor and math.abs(floor-rt.z)<=1.5 then
if#path>=8 then table.remove(path,1)end
table.insert(path,{t=w.t,x=rt.x,y=rt.y,z=floor})
end
end
end
if phase==4 and best>12 then terrain(8)end
s.probePhase=nil s.rejected=nil
if not p then
s.noSpace=s.noSpace or w.t
if phase<4 then s.probePhase=phase+1 s.rejected=rejected return end
if staffing then s.retryAt=w.t+3 end
if w.t>=(s.diagnosticAt or 0)then
local causes={}
for cause,n in pairs(rejected)do table.insert(causes,cause.."="..n)end
table.sort(causes)
log("No clear walking point yet / "..site.label.." / "..j.name.." / "..table.concat(causes," ")..
string.format(" / player z=%.1f pin=%.1f",rt.z,site.z))
s.diagnosticAt=w.t+15
end
if job and not s.warned and w.t-s.noSpace>=2 and distance(rt.x,rt.y,rt.z,site)<=95 then
s.warned=true
if w.options.alerts then notify("Looking for dry ground","Trying nearby positions for "..S.displayName(j)..".",6)end
end
return
end
s.noSpace=nil s.retryAt=nil
local head=w.bases[s.i].head
local lead=if s.stock then(if C.isWoman(head)then C.women[s.owner][1]else C.groups[s.owner].models[1])
else leadModel(w.bases[s.i])
s.guest=s.guest or NPC.Director.new({auto_cleanup_on_unload=false})
local generation,director=loadNumber,s.guest
if staffing and Ambient[norm(lead)]and rt.candidates then
local nearby=rt.candidates(p.x,p.y,p.z,6)
if nearby then
p.before={}
for _,h in ipairs(nearby)do p.before[h]=true end
end
end
s.pendingCrew=staffing
s.guest:spawn_async({model=lead,x=p.x,y=p.y,z=p.z,heading=math.atan2(p.x-site.x,site.y-p.y),async_candidates=if staffing and rt.staffCandidates then rt.staffCandidates(lead)else rt.asyncCandidates,
snap_ground=false,search_radius=2.8,behavior="none",block_non_temp_events=staffing,timeout_ms=3500},function(h,err)
s.pendingCrew=nil
if generation~=loadNumber or rt.scene~=s or s.guest~=director or not w
or w.bases[s.i].head.uid~=s.uid or w.bases[s.i].owner~=s.owner or w.bases[s.i].vacantUntil
or(job and(w.job~=j or not contracted(s)))then
if h and generation==loadNumber and exists(h)then director:release(h)end
return
end
if not h or not exists(h)then
log((if staffing then "Foreman" else "Contract lead").." deferred / "..site.label.." / "..tostring(err))
if s.original then s.stock=true end
p.model=norm(lead)
if not staffing or err=="spawned ped did not arrive before timeout" then s.missing=p end
s.retryAt=w.t+(if staffing then 3 else .5)
if staffing and s.missing==p and Ambient[p.model]then
s.timeouts=(s.timeouts or 0)+1
if not p.before or s.timeouts>=2 then s.retryAt=math.huge end
end
return
end
register(s,h,s.owner,"officer")
if staffing and s.roster[h]then s.roster[h].onDuty=true end
if not staffing and not p.interior and p.source~="terrain" and p.source~="footpath" then
NPC.set_ambient_wander(h,{x=p.x,y=p.y,z=p.z,radius=6,keep_blocking=false})
end
log((if job then "Contract lead" elseif staffing then "Foreman" else "Returning leader").." arrived / "..j.name.." / "..site.label.." / "..p.source)
end)
s.guest:tick(dt)
end
local function travelling(j)
local q=rt.trip
if not q or q.uid~=j.uid or w.t-q.t>4 then
rt.trip={uid=j.uid,t=w.t,x=rt.x,y=rt.y,z=rt.z}
return false
end
local d=distance(rt.x,rt.y,rt.z,q)
return d>=10 and d<240
end
local function stageClear(p)
local d=distance(rt.x,rt.y,rt.z,p)
if d<18 then return false end
if d>70 then return true end
local x,y=GameKit.world_to_screen(p.x,p.y,p.z+1)
return not(x and y and x>=0 and x<=1 and y>=0 and y<=1)
end
local function beginVisit(nearSite)
if not cfg.encounters or not cfg.streetGroups or w.claim or w.event or rt.street or rt.enc then return end
local j=w.job and not w.job.hunt and w.job.active and w.job
local home=j and distance(rt.x,rt.y,rt.z,C.sites[j.site])
local field=j and j.outing and home<=1250
local service,place
if not j then
service,place=S.memorial(w,nil,rt.x,rt.y)
if service and not service.revealed and w.t<(rt.serviceAfter or 0)then service=nil end
end
if nearSite and field then return end
if field then
if w.t<(rt.tryStreet or 0)then return end
rt.tryStreet=w.t+5
else
if j and(j.arrived or w.plan or home<=450 or not travelling(j))then return end
if(not service and(w.t<w.encounterAt or w.tension<w.fire))or w.t<(rt.visitRetry or 0)or S.nearWar(w,rt.x,rt.y)then return end
if not services.calm(w,rt,ui,call)then return end
rt.visitRetry=w.t+cfg.visitRetry
end
if excluded(rt.x,rt.y)then return end
local function clear(spot)
if closest(spot.x,spot.y,spot.z,3)then return false end
if not field and not stageClear(spot)then return false end
if j and not field and distance(spot.x,spot.y,spot.z,C.sites[j.site])<=450 then return false end
if not field and(S.nearWar(w,spot.x,spot.y)or not dry(spot)
or call("PATH::IS_POINT_ON_ROAD","v3->b",spot.x,spot.y,spot.z)~=false
or exists(call("VEHICLE::GET_CLOSEST_VEHICLE","v3,f32,u64,i32->h",spot.x,spot.y,spot.z,3,0,0)))then return false end
if not field then
for _,site in ipairs(C.sites)do
if not site.retired and distance(spot.x,spot.y,spot.z,site)<cfg.spawnRange+10 then return false end
end
end
return true
end
local spots,plan
if service then spots=Incident.ground(place,walkable,clear)
else spots,plan=services.streetSpots(rt,w,field,nearSite,walkable,clear,S.outing)end
local from=spots[1]
if not from then return end
local function nearby(ref,lo,hi)
for n=2,#spots do
local p=spots[n]
local d=distance(ref.x,ref.y,ref.z,p)
if not p.used and d>=lo and d<=hi and math.abs(p.z-ref.z)<4 then
p.used=true
return p
end
end
end
local to=nearby(from,12,78)
if not to and not field then to=nearby(from,3.5,12)or from end
if not to or excluded((from.x+to.x)/2,(from.y+to.y)/2)then return end
local commit
if field then S.sighting(w,from.x,from.y,from.z)
else commit=S.event(w,from.x,from.y,from.z,nil,nil,false,true,false,true,true,service)end
local e=w.event
if not e then return end
local v={rows={},actors={},e=e,goal=to,phase="gather",limit=w.t+20,plan=plan or S.outing(w),commit=commit}
if field then
rt.witnesses={}
v.observation={center=from,scan=0,aware=0}
end
rt.visit=v
local g=C.groups[e.owner]
local base=w.bases[e.site]
local who=S.roster(w,e.site,e.person)
if not who then endVisit()return end
local lead=if who==base.head then g.models[1]else g.models[3]
for _,id in ipairs(g.models)do if norm(id)==who.look then lead=id end end
local function add(p,id,kind,other,civilian)
if not p or closest(p.x,p.y,p.z,2.6)then return end
for _,r in ipairs(v.rows)do if distance(p.x,p.y,p.z,r.p)<3.1 then return end end
local named=if kind=="lead" and e.kind~="Defection" then who
elseif e.quiet then S.roster(w,e.site,e.friend)else nil
local owner=if other then e.rival else e.owner
local model=named and original(named)
local backup
if named then
if C.isWoman(named)then id=C.women[owner][1]end
if model and model~=id then backup=id end
elseif not civilian then
if kind=="lead" then id=g.models[3]end
model=C.pickWoman(owner,math.floor(e.ends*10)*37+e.person*13+#v.rows)
if model then backup=id end
end
table.insert(v.rows,{p=p,model=model or id,backup=backup,kind=kind,
other=other,returnee=named and model~=nil})
end
add(from,lead,"lead",false)
if not field and Incident.cast(context(),v,from,lead,g,add,walkable,clear)then
if#v.rows==0 or v.rows[1].kind~="lead" then endVisit()end
return
end
local route=e.kind=="Walk" or e.kind=="Patrol" or e.kind=="Meeting"
for k=2,e.party do
local other=e.rival and k>math.ceil(e.party/2)
local contact=route and k==2
local p=if other then to else from
local id=(if other then C.groups[e.rival]else g).models[2+k%2]
local place=if contact or(other and not v.otherLead)then to else nearby(p,3,22)
if e.quiet then
place=place or to
local friend=S.roster(w,e.site,e.friend)
if friend then
for _,model in ipairs(g.models)do if norm(model)==friend.look then id=model end end
end
end
if other then v.otherLead=true end
add(place,id,if contact then "contact" else "walker",other==true)
end
if#v.rows==0 or v.rows[1].kind~="lead" then endVisit()end
end

local idleTasks={0xA98783F1,0x68AA60CB,0x68299154,0xC62144F0,0xF7356024}
local function linger(v)
v.phase="talking"
if v.e.field or(not v.e.quiet and(v.e.kind=="Hangout" or v.e.kind=="Tip"))then
v.leaveAt=math.min(v.e.ends-9,w.t+v.plan.stay)
end
for k,a in ipairs(v.actors)do
if exists(a.h)and not dead(a.h)and not inCombat(a.h)then
local choice=(v.plan.idle+k)%#idleTasks+1
if k%3==0 or not NPC.set_scenario(a.h,idleTasks[choice],{duration_ms=v.plan.stay*1000})then
NPC.set_ambient_wander(a.h,{x=a.p.x,y=a.p.y,z=a.p.z,radius=4})
end
end
end
end
local function walk(v)
if v.e.rival then
v.phase="skirmish"
for _,a in ipairs(v.actors)do
for _,b in ipairs(v.actors)do
if a.other~=b.other and exists(a.h)and exists(b.h)then engage(a,b.h)break end
end
end
return
end
if not exists(v.contact)then
if v.e.kind=="Hangout" or v.e.kind=="Tip" or v.e.quiet then linger(v)
else
v.phase="passing"
for _,a in ipairs(v.actors)do if exists(a.h)then NPC.set_ambient_wander(a.h)end end
end
return
end
v.phase="walking"
for _,a in ipairs(v.actors)do
if a.kind~="contact" and exists(a.h)then
call("TASK::TASK_GO_TO_ENTITY","h,h,i32,f32,f32->",a.h,v.contact,67000,if a.kind=="lead" then 1.7 else 3.6,1.15)
end
end
end

local function trackStreetOfficer(v,dt)
local e=v.e
if not v.lead then return end
if not exists(v.lead)then endVisit()return end
local observer=v.observation
local x,y,z=pos(v.lead)
if z then observer.center={x=x,y=y,z=z}end
local harm,seen=false,false
for _,a in ipairs(v.actors)do
if exists(a.h)then
people.street(e,a,a.h==v.lead)
if a.h~=v.lead and(hit(a.h,rt.me)or hit(a.h,rt.car))then harm=true end
if not dead(a.h)then
if inCombat(a.h)then observer.seen=true
elseif spots(a.h,17)then seen=true end
end
end
end
observer.aware=math.clamp(observer.aware+(if seen then dt else -dt*2),0,2)
observer.seen=observer.seen or observer.aware>=.65
if w.job.flags.clean and table.find(w.job.bonuses,"clean")and sample(observer,v.lead)then harm=true end
local level=call("PLAYER::GET_PLAYER_WANTED_LEVEL","h->i32",rt.me)
w.job.contactClock=true
S.contracts.contact(w.job,rt.guard~=nil)
S.observe(w,e.site,observer.seen,harm,level~=nil and level>0)
if dead(v.lead)then
if responsible(v.lead)then
if S.streetPayment(w,e)then
log("Public contract completed. Site retained, successor appointed.")
rt.pin=nil
end
else S.successor(w,e.site,e.person)end
endVisit()
return
end
if not v.announced then
v.announced=true
w.job.outing=nil
S.say(w,"Contracts",S.displayName(w.job).." is out nearby. Hit here for pay only or wait for the base to take turf.")
end
end
local function reunion(v,x,y,z,near)
local e=v.e
local a,b=v.actors[1],v.actors[2]
local person=a.identity
if not person or v.settled or v.broken then return end
local friend=b and b.identity and exists(b.h)and dead(b.h)==false and b.identity
local memory=people.memory
if a.lastState=="Wounded" or inCombat(a.h)or(b and(b.lastState=="Wounded" or b.lastState=="Dead" or(friend and inCombat(b.h))))then
v.broken=true
if v.card then v.card.remaining=0 end
return
end
local function cue(title,body)
if not w.options.alerts then return end
local card=v.card
if card and table.find(rt.notices or{},card)then
card.title=title card.body=body card.remaining=9 card.slide=nil
else
notify(title,body,6)
v.card=rt.notices[#rt.notices]
end
end
if not v.announced then
v.announced=true
cue(if person.tier then "Rival reunion" else "Familiar face",S.displayName(person).." is nearby. Approach within 8 m in clear view for a chance at peace.")
end
if not v.noticed and near<=24 and(if near<=8 then
call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",a.h,rt.me,true,false)==true else spots(a.h,24))then
v.noticed=w.t
e.ends=math.max(e.ends,w.t+120)
person.metAt=w.t
people.reunion(a)
if friend then
local fx,fy,fz=pos(b.h)
if distance(fx,fy,fz,{x=x,y=y,z=z})<=24 and call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",rt.me,b.h,true,false)==true then
memory.pair(person,friend)
v.friend=friend
people.reunion(b)
end
end
if w.options.alerts then services.recognize(vise,rt,person,S.displayName(person),memory.status(person.uid),v.friend)end
cue(S.displayName(person).." noticed you",if memory.status(person.uid)then "Walk away peacefully. Get more than 32 m apart."
else "Walk away peacefully. Get more than 32 m apart for a truce.")
if person.trait=="Cautious" and not memory.status(person.uid)then
NPC.set_flee_from_player(a.h,rt.me)
end
end
if v.noticed and friend and friend==v.friend and friend.trait=="Loyal" and not v.backed and near<=10 and not inCombat(b.h)then
v.backed=true
call("TASK::TASK_GO_TO_ENTITY","h,h,i32,f32,f32->",b.h,a.h,6000,1.6,1.35)
memory.backed(person,friend)
end
if not v.noticed or near<=32 then return end
v.settled=true
local allied=memory.peace(person)
local name=S.displayName(person)
local line=name..(if v.friend then " and "..S.displayName(v.friend).." were" else " was").." seen away from "..C.sites[e.site].label.."."
S.news(w,"Reunion",line,e.site,S.context(person),{person=person,reunion=true,friend=v.friend})
if allied then cue("Alliance",name.." is now your ally in "..C.groups[e.owner].label..".")
elseif memory.status(person.uid)=="Truce" then cue("Truce",name.." let you walk away in peace.")end
v.outcome=if allied then "alliance" elseif memory.status(person.uid)=="Truce" then "truce" else "parted peacefully"
end
local nearbyKinds={Patrol="Patrol",Walk="On the move",Hangout="Gathering",Skirmish="Shootout",DriveBy="Drive-by"}
local function passing()
return rt.car and(call("ENTITY::GET_ENTITY_SPEED","h->f32",rt.car)or 0)>8
end
local function approach(e,h,v)
if e.approached or e.field or not exists(h)or dead(h)~=false then return end
local x,y,z=pos(h)
if not z then return end
local d=distance(x,y,z,rt)
if(d>24 or passing()or(d>8 and call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",rt.me,h,true,false)==false))and not hit(h,rt.me)and not hit(rt.me,h)then
if not(e.memorial and e.memorial.revealed)then map.encounter(w,h,x,y,z)end
return
end
map.encounter(w,nil)
e.approached=true
S.arrive(w,e)
log("Encounter discovered / "..e.kind.." / "..e.owner)
if e.kind=="Funeral" then rt.serviceAfter=w.t+120 end
if v then
v.discovered=w.t
if v.leaveAt then v.leaveAt=math.max(v.leaveAt,w.t+45)end
end
if v and v.phase=="waiting" then walk(v)end
if v and w.options.alerts and nearbyKinds[e.kind]then
local family=C.groups[e.owner].label
notify(nearbyKinds[e.kind],if e.rival then family.." vs "..C.groups[e.rival].label else family.." nearby",6)
end
if v and v.phase=="scene" then
Incident.approach(context(),v)
elseif v and not e.quiet then
local group=if#v.actors==1 then "alone" elseif#v.actors==2 then "with one other" else "with "..(#v.actors-1).." others"
S.news(w,e.kind,S.displayName({uid=e.person,name=e.name}).." of "..C.groups[e.owner].label.." was spotted "..group..".",e.site)
elseif not v and e.kind=="Reprisal" then NPC.set_combat_target(h,rt.me)end
end
local function tickVisit(dt)
local v=rt.visit
local e=v.e
if e~=w.event then endVisit(if w.t>=e.ends then "expired" else "campaign changed")return end
visitors:tick(dt)
if e.field then
trackStreetOfficer(v,dt)
if rt.visit~=v then return end
end
if e.job and(not w.job or w.job.hunt or distance(rt.x,rt.y,rt.z,C.sites[w.job.site])<=(if w.job.outing then 1250 else 450))then
endVisit()return
end
if w.t>=e.ends then endVisit("expired")return end
local limit=if e.field then 180 elseif v.commit and not(v.drive and v.drive.waiting)then 115 else 240
local range=distance(rt.x,rt.y,rt.z,e)
if e.approached and not e.field and exists(v.lead)then
local x,y,z=pos(v.lead)
if z then range=distance(x,y,z,rt)end
end
if range>limit then endVisit("out of range")return end
if v.phase=="gather" then
if w.t>v.limit then endVisit()return end
if visitors:pending_count()>0 then return end
local row=table.remove(v.rows,1)
if v.commit and(not row or row.kind~="lead")and(not exists(v.lead)or dead(v.lead)~=false)then
endVisit()return
end
if row then
local p=row.p
if not e.field and not stageClear(p)then
table.insert(v.rows,1,row)
return
end
if closest(p.x,p.y,p.z,2.8)then return end
local generation=loadNumber
visitors:spawn_async({model=row.model,x=p.x,y=p.y,z=p.z,visible=not row.hidden,heading=row.face or math.atan2(p.x-v.goal.x,v.goal.y-p.y),async_candidates=rt.asyncCandidates,
snap_ground=true,search_radius=2.8,behavior="none",timeout_ms=3500},function(h)
if generation~=loadNumber or rt.visit~=v or not w or w.event~=e or w.t>=e.ends then
if h and generation==loadNumber and exists(h)then visitors:release(h)end
return
end
if not h or not exists(h)then
if row.backup and rt.visit==v then
row.model=row.backup row.backup=nil
table.insert(v.rows,1,row)
end
return
end
if not e.field then
local x,y,z=pos(h)
if not z or not stageClear({x=x,y=y,z=z})then
visitors:delete(h)
table.insert(v.rows,1,row)
return
end
end
if row.returnee then
row.owner=e.owner
outside.affinity(row,h,rt.me,e.site,true,true)
end
row.h=h
table.insert(v.actors,row)
if row.kind=="contact" then v.contact=h
elseif row.kind=="lead" then v.lead=h end
call("TASK::TASK_STAND_STILL","h,i32->",h,if row.kind=="contact" then 95000 else 20000)
end)
if e.field and row.kind=="lead" then visitors:tick(dt)end
return
end
if not exists(v.lead)then endVisit()return end
if v.commit then
if not services.calm(w,rt,ui,call)then endVisit()return end
local stage=Incident.prepare(context(dt),v)
if stage=="pending" then
if v.drive and v.drive.waiting then
v.limit=w.t+12
map.encounter(w,v.drive.target,v.drive.x,v.drive.y,v.drive.z)
end
return
elseif stage~="ready" then endVisit()return end
local x,y,z=pos(v.lead)
if not z or distance(x,y,z,rt)>115 or not services.clearOfHunt(rt,x,y)
or call("PED::IS_PED_INCAPACITATED","h->b",v.lead)==true then endVisit()return end
local paired=e.kind=="Meeting" and exists(v.contact)and dead(v.contact)==false
if e.rival then
for _,a in ipairs(v.actors)do
if a.other and exists(a.h)and dead(a.h)==false then paired=true break end
end
end
if(e.kind=="Meeting" or e.rival)and not paired then
e.kind="Hangout" e.rival=nil v.contact=nil
end
v.commit(v.actors)v.commit=nil
log(string.format("Encounter ready / %s / %s / %s / %d people / %.1f, %.1f, %.1f",e.kind,e.owner,e.name,#v.actors,x,y,z))
end
if e.kind=="Skirmish" and not e.field then
v.phase="waiting"
for _,a in ipairs(v.actors)do
if exists(a.h)then call("TASK::TASK_STAND_STILL","h,i32->",a.h,155000)end
end
elseif not Incident.start(context(dt),v)then walk(v)end
end
if not exists(v.lead)then endVisit()return end
approach(e,if v.drive then v.drive.target else v.lead,v)
if not e.field then for _,a in ipairs(v.actors)do people.street(e,a,a.kind=="lead")end end
local x,y,z=pos(v.lead)
if not x then return end
local near=distance(x,y,z,rt)
local finished
if v.phase=="scene" and not v.outcome then finished=Incident.tick(context(dt),v,near)end
local b=w.bases[e.site]
if dead(v.lead)then
if b.head.uid==e.person then S.successor(w,e.site,e.person)
else S.replace(w,e.site,e.person)end
endVisit("lead died")
return
end
if not e.field and e.approached and Incident.progress(context(dt),v,near)then endVisit(v.outcome)return end
if v.phase=="scene" then
if finished and not v.outcome then endVisit("scene ended")end
return
end
if v.contact and(not exists(v.contact)or dead(v.contact))then
if e.field then v.contact=nil else endVisit()return end
end
if e.quiet then
if S.nearWar(w,x,y)then endVisit()return end
if e.approached then reunion(v,x,y,z,near)end
end
if e.kind=="Reprisal" and e.approached and near<24 and not v.confronted then
v.confronted=true
for _,a in ipairs(v.actors)do if a.kind~="contact" and exists(a.h)and not dead(a.h)then engage(a,rt.me)end end
end
if distance(x,y,z,v.goal)<5 and not inCombat(v.lead)then
if v.phase=="walking" then linger(v)end
if e.approached and near<=12 and not v.heard and e.kind=="Meeting" then
v.heard=true
rt.pin=e.site
v.leaveAt=w.t+25
S.say(w,"Overheard",S.displayName({uid=e.person,name=e.name}).." mentioned "..C.sites[e.site].label..". Location pinned.")
end
end
if(e.field or e.approached)and v.leaveAt and w.t>=v.leaveAt and not inCombat(v.lead)then
v.leaveAt=nil
if e.kind=="Meeting" and v.heard then S.say(w,"Wire",C.groups[e.owner].label.." finished the meeting.",e.site,nil,nil,{meeting=e.name})end
for _,a in ipairs(v.actors)do if exists(a.h)and not dead(a.h)and not inCombat(a.h)then NPC.set_ambient_wander(a.h)end end
if e.field then e.ends=math.min(e.ends,w.t+15)
else v.outcome=if v.heard then "meeting overheard" else "dispersed" end
end
end


local function street()
if rt.enc then
local event=w.event
local e=rt.enc
if event then
approach(event,e.h)
people.street(event,e,true)
if e.peer then
e.contact=e.contact or{h=e.peer}
people.street(event,e.contact,false)
end
end
if not event or not exists(e.h)or dead(e.h)then
if event and exists(e.h)and dead(e.h)then
local b=w.bases[event.site]
if event.person==b.head.uid then S.successor(w,event.site,b.head.uid)
else S.replace(w,event.site,event.person)end
end
map.encounter(w,nil)
people.detach(e)people.detach(e.contact)
rt.enc=nil
w.event=nil
return
end
local x,y,z=pos(e.h)
if not x then return end
local d=distance(x,y,z,{x=rt.x,y=rt.y,z=rt.z})
if event.approached and event.kind=="Meeting" and not e.heard and d<12 and not inCombat(e.h)and exists(e.peer)and not dead(e.peer)then
local bx,by,bz=pos(e.peer)
if distance(bx,by,bz,{x=x,y=y,z=z})<=9 then
e.heard=true
local b=w.bases[event.site]
local place=C.sites[event.site].label
S.say(w,"Overheard",(if b.head.due then "Nobody is running "..place else S.displayName(b.head).." runs "..place)..". Location pinned.")
rt.pin=event.site
end
end
if event.approached and d<100 and(inCombat(e.h)or(ui.talk and ui.talk.h==e.h))then event.ends=math.max(event.ends,w.t+45)end
if d>240 then w.event=nil end
return
end
local r=rt.street
if not r then return end
if w.t>r.untilTime or rt.scene or S.nearWar(w,rt.x,rt.y)or w.claim or(w.job and w.job.active and not w.job.hunt)then rt.street=nil return end
local h=closest(r.x,r.y,r.z,6)
if not h or not exists(h)or dead(h)~=false or norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",h))~=r.model then return end
rt.street=nil
if inCombat(h)or not services.calm(w,rt,ui,call)or call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)==true
or call("PED::IS_PED_INCAPACITATED","h->b",h)==true then return end
local peer=nil
local x,y,z=pos(h)
if not z or people.familiar(h,r.model)or distance(x,y,z,rt)<=25 or distance(x,y,z,rt)>115 or not services.clearOfHunt(rt,x,y)then return end
for n=1,6 do
local angle=n*math.pi/3
local candidate=closest(x+math.cos(angle)*3,y+math.sin(angle)*3,z,4)
if candidate and candidate~=h and exists(candidate)and not dead(candidate)and not inCombat(candidate)then
local other=modelRole[norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",candidate))]
if other and other.owner==r.owner and not people.familiar(candidate,norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",candidate)))then peer=candidate break end
end
end
S.event(w,x,y,z,r.owner,r.model,peer~=nil,false,false,false,true)
if w.event then
rt.enc={h=h,peer=peer,model=r.model}
approach(w.event,h)
end
end

local function checkGuard(p,g)
if g.dead then return end
if p.lastState=="Wounded" then g.personal=true end
if p.killed then g.dead=true g.down=nil
elseif not p.down and cfg.countIncapacitated then
local down=people.downed(p.h,p)
if down==true and not g.look then g.look=norm(call("ENTITY::GET_ENTITY_MODEL","h->u64",p.h))end
if type(down)=="boolean" then g.down=down end
end
end
local function claimSite(s)
local guards,seen={},{}
for _,p in ipairs(rt.actors)do
local uid=p.identity and p.identity.uid
if uid and not seen[uid]and uid~=s.uid and p.role~="raider" and p.owner==s.owner then
local g={uid=uid}
checkGuard(p,g)
table.insert(guards,g)
seen[uid]=true
end
end
if S.takedown(w,s.i,s.uid,guards,outside.progress(s.i)or nil)then
if s.battle then standDown(s)end
end
end
local function runSite(s,dt,leaving)
Ownership.tick(context(dt),s)
local i=s.i
local b=w.bases[i]
local a=w.war and w.war.site==i and w.war
local hostile=s.owner~=CREW
local watching=w.job and w.job.active and w.job.site==i
if a and not leaving then
content.assault.discover(w,s,rt,call,exists,dead,pos,closest,people.raidOwner,register,cfg.radius,CREW)
end
local seen,harm,provoked=false,false,false
local lostHead,playerKill=false,false
local front,raider=nil,nil
local defenders,attackers,resting=0,0,0
local headReady=false
if not hostile and rt.focus then s.staffed=true end
local staffing=not hostile and not s.handoff and w.t-s.since>=4
local detail=not a and(staffing or(watching and contracted(s)))and distance(rt.x,rt.y,rt.z,s.center)<=cfg.spawnRange
local assignment=if staffing then b else w.job
if detail and rt.focus and not rt.visit and s.escorted~=assignment then
s.escorted=assignment
s.guest=s.guest or NPC.Director.new({auto_cleanup_on_unload=false})
s.escort=accompany(w,s,rt.focus,staffing)
end
if s.escort then s.escort(dt,detail)end
if(not a or s.owner==CREW)and not w.claim and not leaving and(#rt.actors>0 or rt.guard or s.dogs or next(rt.outside or{}))then
people.defend(s,s.visitor,engage)
end
s.visitor=nil
local rangeOfSight=if b.head.trait=="Cautious" then 22 elseif b.head.trait=="Hotheaded" then 17 else 14
for _,p in ipairs(rt.actors)do
if p.down then continue end
if not exists(p.h)then
p.down=true
if p.role=="head" and not w.claim then
if hostile then notify("Contact lost","No kill confirmed. Leave and return to retry.")end
rt.focus=nil
rt.failed=true
end
continue
end
local killed=dead(p.h)
local mine=hit(p.h,rt.me)or hit(p.h,rt.car)
if p.onDuty and not p.station and not p.equipped and killed==false and p.owner==CREW and not p.resident then
p.equipped=true
local preset=NPC.LOADOUTS and NPC.LOADOUTS.POLICE_OFFICER
if preset and NPC.give_loadout then pcall(NPC.give_loadout,p.h,preset)end
call("PED::SET_PED_FLEE_ATTRIBUTES","h,i32,b->",p.h,0,false)
call("PED::SET_PED_COMBAT_ABILITY","h,i32->",p.h,2)
end
if(p.transferred or p.owner==CREW)and killed==false then outside.duty(p,rt.me,w.t,NPC,s.roster,s.dogs,rt)end
local intruder=p.intruder
p.intruder=nil
if p.onDuty and not p.station and not killed and(a or mine or intruder or call("ENTITY::HAS_ENTITY_BEEN_DAMAGED_BY_ANY_PED","h->b",p.h))then
p.onDuty=nil
if p.raidOrders then p.postBlock=true
else call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h,b->",p.h,false)end
end
if intruder and killed==false then engage(p,intruder)end
if killed then mine=mine or responsible(p.h)end
people.site(s,p,killed,mine)
if mine then
if hostile and(killed or p.hitAt==w.t)then s.combatUntil=w.t+4 end
if a then a.involved=true end
if p.role~="head" then harm=true end
provoked=true
end
if killed then
p.down=true p.killed=true
if p.onDefeat then p.onDefeat()end
if p.blip then rt.marks:remove_blip(p.blip)end
if p.role=="head" then
lostHead=true
playerKill=mine
end
if a then
if p.role=="raider" then a.defeated+=1 else a.lost+=1 end
rt.dirtyAt=math.min(rt.dirtyAt,w.t+1)
end
elseif a and people.downed(p.h,p,true)then
if p.role~="raider" then resting+=1 end
elseif p.role=="raider" then
raider=p attackers+=1
else
if p.role=="head" then headReady=true end
front=p defenders+=1
if hostile and not a then
local visible,combat=spots(p.h,rangeOfSight)
if combat then s.seen=true s.combatUntil=w.t+4 end
if visible then seen=true end
end
end
end
local cl=w.claim
if cl and cl.site==i and cl.guards then
local before=S.odds(cl)
for _,p in ipairs(rt.actors)do
if not p.identity then continue end
for _,g in ipairs(cl.guards)do
if g.uid==p.identity.uid then checkGuard(p,g)break end
end
end
local odds=S.odds(cl)
if odds~=before then
rt.dirtyAt=math.min(rt.dirtyAt,w.t+1)
if w.options.alerts then notify("Takeover",S.progress(cl),3)end
end
end
if w.clean and w.clean.site==i and(harm or sample(s))then
S.observe(w,i,false,true,false)
end
if a then
if lostHead then a.leaderDown=true end
a.absent=not headReady
if lostHead and playerKill and hostile then a.playerClaim=true end
if leaving then
residents(s,a,true)
if a.playerClaim then claimSite(s)end
return
end
s.defenseSize=math.max(s.defenseSize or 0,a.lost+defenders+resting)
local sampled=#rt.actors
raid(w,s,a,dt,defenders)
content.assault.advance(w,s,rt,call,pos,engage)
if front and raider then s.engaged=true end
local cleared=not front and resting==0 and a.wave and a.lost>0 and a.lost>=s.defenseSize and(a.leaderDown or s.engaged)
and(a.lost>=(a.posts or 3)or(s.guardFailures or 0)>=3)
and#rt.actors==sampled and(not s.wave or s.wave:pending_count()==0)
local repelled=not raider and a.wave and a.defeated>=a.wave
if repelled or(raider and cleared)then
if a.playerClaim then claimSite(s)
else S.resolve(w,not repelled)end
end
if not w.war then
log("Raid ended / "..s.center.label.." / "..attackers.." vs "..defenders.." standing / "..resting.." down / head "..(if a.leaderDown then "dead" elseif headReady then "present" else "unavailable"))
rt.dirtyAt=w.t
end
return
end
if hostile then
s.aware=math.clamp(s.aware+(if seen then dt else -dt*2),0,2)
s.seen=s.seen or s.aware>=0.65
if s.seen or provoked then s.alert=true end
if watching then
if w.job.flags.clean and table.find(w.job.bonuses,"clean")and sample(s)then harm=true end
local level=call("PLAYER::GET_PLAYER_WANTED_LEVEL","h->i32",rt.me)
local present=rt.focus~=nil and distance(rt.x,rt.y,rt.z,s.center)<=95
if present then
w.job.contactClock=true
S.contracts.contact(w.job,rt.guard~=nil)
end
S.observe(w,i,s.seen,harm,level~=nil and level>0,not present)
if not lostHead and not leaving then
S.contracts.survey(w,s,w.job,rt,rt.focus,call,pos,ui.open or ui.talk)
end
end
end
if lostHead then
if hostile and playerKill then claimSite(s)
else S.successor(w,i,b.head.uid)end
elseif not leaving and not ui.open and not ui.talk then
content.activity(w,s,rt,NPC,call,exists,dead)
end
end


local function action(accept)
if ui.tab==1 then
if not w.job or ui.mail~=1 or not S.live(w,w.job)then return end
if accept then
if not w.job.active then
if not S.accept(w)then return end
rt.requestAt=nil
if not w.job.hunt then rt.pin=nil end
ui.pane="actions" ui.choice=0 ui.cancel=nil
return
elseif not(w.claim and w.claim.site==w.job.site)then
rt.gpsJob=w.job
return
end
rt.pin=nil
ui.open=false
elseif w.job.active and(not ui.cancel or w.t>ui.cancel)then
ui.cancel=w.t+4
else
S.pass(w)
ui.cancel=nil ui.pane="list" ui.choice=0
end
elseif ui.fam then
local id=S.teams[ui.fam]
if ui.branch and w.bases[ui.branch].owner==id then
local b=w.bases[ui.branch]
if not b.head.due and not S.located(w,ui.branch)then
w.seek=if w.seek==b.head.uid then nil else b.head.uid
save()
else
rt.pin=if rt.pin==ui.branch then nil else ui.branch
rt.leadPin=if rt.pin and S.informed(w,rt.pin)then{site=rt.pin,uid=b.head.uid}else nil
end
end
elseif ui.tab==7 then
local o=w.options
if ui.option==1 then o.near,o.sites=o.sites and not o.near,not o.near map.resetSites(w.job and w.job.active and w.job.site)
elseif ui.option>=2 and ui.option<=7 or ui.option==15 then
if not ui.setting then ui.setting=table.clone(o)return end
w.options=ui.setting
if ui.option==15 then
if not save()then w.options=o return end
padInput.bind(w.options.menuKey,rt.notices)
ui.setting=nil
return
end
ui.setting=nil
elseif ui.option==8 then o.alerts=not o.alerts rt.notices=nil
elseif ui.option==9 then o.receipts=not o.receipts
elseif ui.option==10 then
if cfg.hunts then o.searchTips=o.searchTips==false else S.filterOffers(w,not o.discovered)end
elseif ui.option==11 then o.easy=not o.easy
elseif ui.option==12 then o.diagnostics=not o.diagnostics
elseif ui.option==13 then o.sounds=not o.sounds
else return end
save()
end
end
local function selectTab(delta)
ui.restartConfirm=nil ui.restartError=nil
ui.raidOrder=nil ui.team=nil ui.naming=nil ui.atlas=nil ui.legend=nil ui.siteAction=nil ui.filterCursor=nil ui.setting=nil
ui.inspect=nil ui.angle=.38
ui.findCol=nil ui.pick=nil
if journal then journal.search=nil end
if delta~=0 then
ui.previous=ui.tab ui.slide=0
else ui.slide=1 end
ui.ops=1 ui.timeline=nil ui.returnStory=nil ui.sorted=nil ui.routeWarning=nil ui.money=nil ui.reviewing=nil ui.pane=nil ui.scroll=nil
local ix=table.find(Display.order,ui.tab)or 1
ui.tab=Display.order[(ix-1+delta)%#Display.order+1]
ui.confirm=nil ui.cancel=nil ui.branch=nil ui.fam=nil ui.owner=CREW ui.treeFocus=nil ui.familySite=nil
ui.secondary=false ui.tabs=true ui.choice=0 ui.mail=1
if ui.tab==3 then ui.team=Team.open(w,S,C,journal)end
end
local function atlasInput(dx,dy,enter)
local a=S.city.overview(w)
if ui.atlas=="sites" then
if enter then ui.atlas=nil
elseif dx>0 then ui.atlas="owners"
elseif dy~=0 then ui.ops=(ui.ops-1+dy)%#operations+1 end
ui.owner=a.owners[operations[ui.ops]]
return
end
local id=ui.owner
local index=table.find(a.order,id)or 1
if dy<0 and index==1 then ui.atlas=nil ui.tabs=true
elseif dy~=0 then
local last=#a.order-(if a.counts.Vacant==0 then 1 else 0)
ui.owner=a.order[math.clamp(index+dy,1,last)]
elseif dx<0 or(enter and id=="Vacant")then
if a.owners[operations[ui.ops]]~=id then
for k,i in ipairs(operations)do
if a.owners[i]==id then ui.ops=k break end
end
end
ui.owner=a.owners[operations[ui.ops]]
ui.atlas="sites"
if enter then ui.atlas=nil end
elseif enter or dx>0 then
ui.fam=table.find(S.teams,id)
ui.branch=S.command(w,id)[1]ui.lastFamilySite=nil
ui.familySite=if a.owners[operations[ui.ops]]==id then operations[ui.ops]else nil
ui.routeWarning=nil
ui.treeFocus=false
ui.atlas=nil
end
end
local function leaveFamily()
ui.branch=nil ui.fam=nil ui.treeFocus=nil ui.atlas="owners" ui.familySite=nil ui.routeWarning=nil
end
local function enterTab(fromDown)
ui.tabs=false ui.secondary=false
if ui.tab==1 then
ui.pane=if fromDown and Mail.rows(w)>0 then "list" else nil
ui.choice=0 ui.cancel=nil
elseif ui.tab==4 then ui.atlas="owners"
end
end
local function controls(dt)
local input=vise.input
local function pressed(k,b)
if k and input.just_pressed(k)then ui.gamepad=false ui.changed=true return true end
if b and padInput.pressed(b)then ui.gamepad=true ui.changed=true return true end
return false
end
local toggle=padInput.keyPressed()
if ui.talk then
local t=ui.talk
if not people.validTalk(t)or toggle then
ui.talk=nil ui.changed=true padInput.gate()
return
end
if pressed("BACKSPACE","B")then
if t.sub then t.sub=nil else ui.talk=nil end
ui.changed=true padInput.gate()
return
end
people.refresh(t)
if pressed("ENTER","A")then
if t.items[t.row].leave then ui.talk=nil
elseif not t.sub and t.items[t.row].mercy then
if not people.canSpare(t)then t.confirmMercy=nil
elseif not t.confirmMercy or w.t>t.confirmMercy then t.confirmMercy=w.t+5
elseif S.spare(w,t.uid)then
people.spared(t)
ui.talk=nil ui.changed=true
rt.pin=nil rt.gpsJob=nil
save()
end
else
local site=people.reply(t,ui.gamepad)
if site and not S.informed(w,site)then rt.pin=site rt.leadPin=nil end
if not t.sub then save()end
end
padInput.gate()
else
local _,dy=padInput.move(dt,false,true)
if dy~=0 then ui.gamepad=true ui.changed=true
elseif pressed("UP")then dy=-1 elseif pressed("DOWN")then dy=1 end
if dy~=0 or(t.confirmMercy and w.t>t.confirmMercy)then t.confirmMercy=nil end
if t.sub then t.sub=math.clamp(t.sub+dy,1,#t.approaches)else t.row=math.clamp(t.row+dy,1,#t.items)end
end
return
end
local chord=not ui.open and padInput.open(dt)
if chord or toggle then
rt.pendingAsk=nil
ui.gamepad=not not chord ui.changed=true
padInput.reset()
padInput.gate()
ui.open=not ui.open
log("Menu toggle / "..(if ui.gamepad then "pad" else padInput.keyName).." / "..tostring(ui.open))
ui.tab=1
if ui.open then Notices.menu(vise,w,rt)ui.option=1 ui.person=1 ui.feed=1 end
selectTab(0)
rt.answerCard=nil
return
end
if not ui.open then
if w.event and w.event.approached and not rt.car and(pressed("H")or padInput.help())then
rt.helpUntil=w.t+.25
end
local pad=padInput.question()
local tap=pad or pressed(cfg.intelKey)
local retry=if tap then nil else rt.pendingAsk
if retry and(w.t>retry.untilTime or vise.perf.now_ms()>retry.expires or pressed("BACKSPACE","B"))then
rt.pendingAsk=nil return
end
if tap or(retry and w.t>=retry.at)then
local t,reason,waiting=people.question(retry)
rt.pendingAsk=nil
if waiting then
local q=retry or waiting
if not retry then q.pad=pad q.untilTime=w.t+4 q.expires=vise.perf.now_ms()+4500 end
q.at=w.t+.12 rt.pendingAsk=q
end
if retry then
if not t then return end
pad=retry.pad
end
local prior
for i,n in ipairs(rt.notices or{})do
if n.title=="Questioning" then
if t then table.remove(rt.notices,i)else prior=n end
break
end
end
if t then
ui.talk=t ui.gamepad=pad ui.changed=true padInput.reset()padInput.gate()
else
if prior then
prior.body=reason prior.remaining=5 prior.slide=nil
else notify("Questioning",reason,2)end
log("Questioning: "..reason)
end
end
return
end
if ui.raidOrder then
if pressed("BACKSPACE","B")then ui.raidOrder=nil padInput.gate()
elseif pressed("ENTER","A")then components.orders.commit(ui,w,S,C,rt,save)padInput.gate()end
return
end
if ui.naming then
local cancel=pressed(nil,"B")
local enter=pressed("ENTER","A")
local dx,dy=padInput.move(dt,true,true)
if dx~=0 or dy~=0 then ui.gamepad=true end
local draft=ui.naming
local before=draft.text
local result=if cancel then false else personnel.crewName.input(draft,input,dx,dy,enter,ui.gamepad)
if before~=draft.text and not enter then ui.gamepad=false end
if enter or result~=nil then padInput.gate()end
ui.changed=true
if result~=nil then
if result then
local previous=w.crewName
w.crewName=result
if not save()then
w.crewName=previous
draft.warning="Could not save the new name. Try again."
return
end
crewLabel()
end
ui.naming=nil
Team.back(ui.team)
end
return
end
if pressed("BACKSPACE","B")then
padInput.gate()
if ui.setting then ui.setting=nil
elseif ui.restartConfirm then ui.restartConfirm=nil
elseif ui.returnStory then
ui.feed=table.find(rt.stories,ui.returnStory)or ui.feed
ui.returnStory=nil
elseif ui.team and not ui.tabs then
if not components.funds.back(ui.team)and not Team.back(ui.team)then
if ui.team.operation then ui.team=nil ui.siteAction=4 else ui.tabs=true end
end
elseif ui.legend then
ui.legend=nil
elseif ui.fam then leaveFamily()
elseif ui.atlas=="sites" then ui.atlas="owners"
elseif ui.atlas then ui.atlas=nil ui.tabs=true
elseif ui.timeline then ui.timeline=nil
elseif ui.siteAction then ui.siteAction=nil
elseif ui.tab==4 and not ui.tabs then
ui.atlas="sites" ui.owner=w.bases[operations[ui.ops]].owner ui.routeWarning=nil
elseif ui.inspect then
local frames=ui.inspect.report and ui.inspect.report.frames
if not ui.selectHit and frames and#frames>1 then ui.selectHit=true ui.zoom=1
else ui.inspect=nil ui.selectHit=nil end
elseif ui.pick then ui.pick=nil
elseif ui.filterCursor then
ui.filterFrom=ui.filterCursor ui.filterCursor=nil ui.filterSlide=0
elseif ui.findCol then ui.findCol=nil
elseif ui.money then
if ui.reviewing then ui.reviewing=nil else ui.money=nil end
ui.confirm=nil ui.secondary=false
elseif ui.cancel and ui.cancel>w.t then ui.cancel=nil ui.choice=0
elseif ui.confirm~=nil and ui.untilTime>w.t then ui.confirm=nil ui.secondary=false
else ui.open=false end
return
end
local cycle=if pressed("Q","LB")then -1 elseif pressed("E","RB")then 1 else 0
if cycle~=0 then
selectTab(cycle)
if ui.gamepad and ui.tab~=4 then enterTab()end
padInput.gate()
return
end
local dx=if pressed("LEFT")then -1 elseif pressed("RIGHT")then 1 else 0
local dy=if pressed("UP")then -1 elseif pressed("DOWN")then 1 else 0
local enter=pressed("ENTER","A")
if enter then
dx=0 dy=0 padInput.gate()
elseif dx==0 and dy==0 then
dx,dy=padInput.move(dt,ui.tabs or ui.inspect~=nil or ui.atlas~=nil or ui.fam~=nil,not ui.tabs)
if dx~=0 or dy~=0 then ui.gamepad=true ui.changed=true end
end
if ui.legend then
if enter then ui.legend=nil padInput.gate()end
return
end
if ui.tab==1 and not ui.tabs then
local count=Mail.rows(w)
local live=w.job and ui.mail==1 and S.live(w,w.job)
local pane=ui.pane or(if live then "actions" elseif count>0 then "text" else "tools")
local scroll=ui.scroll
local function focus(p)
ui.pane=p ui.choice=0 ui.cancel=nil
padInput.gate()
end
if ui.money then
if w.transfer~=ui.money or rt.awaiting then
ui.money=nil ui.reviewing=nil ui.confirm=nil ui.secondary=false
elseif not ui.reviewing then
if enter then ui.reviewing=true
elseif dy<0 then ui.money=nil padInput.gate()end
elseif dx~=0 then ui.secondary=dx>0 ui.confirm=nil
elseif enter then
local paid=not ui.secondary
if ui.confirm==paid and ui.untilTime>w.t then
S.review(w,paid)
ui.money=nil ui.reviewing=nil ui.confirm=nil ui.secondary=false rt.lastCredit=w.t
save()
else ui.confirm=paid ui.untilTime=w.t+5 end
end
return
elseif dy>0 and w.transfer and not rt.awaiting and(pane=="actions" or pane=="tools"
or(not live and pane=="text" and scroll.at>=scroll.last)or(pane=="list" and ui.mail>=count))then
ui.money=w.transfer ui.secondary=false ui.cancel=nil ui.confirm=nil padInput.gate()
return
end
if pane=="actions" then
if not live then focus("list")
elseif dy<0 then
if scroll and scroll.last>0 then focus("text")
else ui.tabs=true padInput.gate()end
elseif dx<0 and ui.choice==0 then focus("list")
elseif dx~=0 then
local last=if w.job.active and w.job.hunt then 2 else 1
ui.choice=math.clamp(ui.choice+dx,0,last)ui.cancel=nil
elseif enter and ui.choice==1 and w.job.active and w.job.hunt then
local ok,reason=search.retry(w)
ui.retryJob=w.job ui.retryUntil=w.t+8
ui.retryNote=if ok then "Checking the ground for a new spot." else reason or "Waiting for a safe spot."
elseif enter then action(ui.choice==0)end
elseif pane=="list" then
if dy<0 and ui.mail==1 then ui.tabs=true
elseif dy>0 and ui.mail>=count then return
elseif dy~=0 then ui.mail+=dy ui.scroll=nil
elseif dx>0 or enter then focus(if live then "actions" else "text")end
elseif pane=="text" then
if enter and live then focus("actions")
elseif dx<0 then focus("list")
elseif dy<0 and scroll.at<=0 then ui.tabs=true
elseif dy>0 and scroll.at>=scroll.last then
if live then focus("actions")end
elseif dy~=0 then scroll.at=math.clamp(scroll.at+dy,0,scroll.last)end
else
if dy<0 then
if count==0 then ui.tabs=true else focus("list")end
elseif dx>0 and count>0 then focus(if live then "actions" else "text")end
end
return
end
if ui.tabs then
if dx~=0 then selectTab(dx)
elseif dy>0 or enter then enterTab(dy>0)padInput.gate()end
return
end
if ui.tab==3 then
local opening=ui.team.cursor and(enter or(dy>0 and dx==0))
if opening then padInput.gate()end
if ui.team.tab==5 and not ui.team.cursor and(dx==0 or ui.team.funds)then
components.funds.input(ui.team,w,S,C,rt,dy,enter,save)
elseif opening and ui.team.cursor==Team.naming then
ui.naming=personnel.crewName.open(C.groups[CREW].label)
elseif Team.input(ui.team,w,S,C,journal,dx,dy,enter)then save()end
elseif ui.fam then
if dx<0 and not ui.treeFocus and ui.familySite and S.teams[ui.fam]~=CREW then
if w.bases[ui.familySite].owner==S.teams[ui.fam]then
ui.raidOrder=components.orders.quote(w,S,C,ui.familySite)
padInput.gate()
end
else components.siteView.familyInput(ui,w,S,C,rt,dx,dy,enter,action,leaveFamily)end
elseif ui.tab==4 then
local site=operations[ui.ops]
local owned=w.bases[site].owner==CREW
if ui.team then
if not owned or site~=ui.team.manage then ui.team=nil ui.siteAction=nil
elseif Team.input(ui.team,w,S,C,journal,dx,dy,enter)then
save()
ui.team=nil ui.siteAction=4
end
elseif ui.atlas then
atlasInput(dx,dy,enter)
elseif ui.siteAction then
if enter then
if ui.siteAction==1 then rt.gpsSite=operations[ui.ops]
elseif ui.siteAction==2 then ui.timeline=true
elseif ui.siteAction==4 then
if owned then ui.team=Team.forSite(w,S,C,journal,site)
else ui.raidOrder=components.orders.quote(w,S,C,site)end
else ui.atlas="owners" ui.owner=w.bases[site].owner end
ui.siteAction=nil ui.routeWarning=nil
elseif dx<0 then ui.siteAction=nil
elseif dy~=0 then ui.siteAction=math.clamp(ui.siteAction+dy,1,if w.bases[site].owner=="Vacant" then 3 else 4)end
elseif dy<0 and ui.ops==1 and not ui.timeline then ui.atlas="sites" ui.owner=w.bases[site].owner ui.routeWarning=nil
elseif dy~=0 then ui.ops=math.clamp(ui.ops+dy,1,#operations)ui.routeWarning=nil
elseif ui.timeline then
if enter then rt.gpsSite=operations[ui.ops]end
elseif enter or dx>0 then ui.siteAction=1 ui.routeWarning=nil padInput.gate()end
elseif ui.tab==7 then
if dy~=0 then ui.restartConfirm=nil ui.restartError=nil end
if ui.setting then
local temp=ui.setting
if enter then action(true)
elseif dx~=0 then
if ui.option==2 then temp.names=(temp.names-1+dx)%3+1
elseif ui.option==3 then temp.who=(temp.who-1+dx)%4+1
elseif ui.option==4 then temp.opacity=20+(temp.opacity-20+dx*10)%90
elseif ui.option==15 then
local keys=padInput.hotkeys
temp.menuKey=keys[(table.find(keys,temp.menuKey)-1+dx)%#keys+1]
else
local field=({"nameRange","nameSize","nameHeight"})[ui.option-4]
local values=C[field.."s"]
temp[field]=values[(table.find(values,temp[field])-1+dx)%#values+1]
end
end
elseif dy<0 and ui.option==1 then ui.tabs=true
elseif dy~=0 then ui.option=math.clamp(ui.option+dy,1,16)
elseif ui.option==14 then
if enter then ui.legend=true padInput.gate()end
elseif ui.option==16 then
if enter then
ui.restartError=nil
if ui.restartConfirm then ui.restartConfirm=nil ui.restart=true
else ui.restartConfirm=true end
end
elseif enter then action(true)end
elseif ui.tab==5 then
if ui.inspect then
local frames=ui.inspect.report and ui.inspect.report.frames
if enter then
if frames and#frames>1 then ui.selectHit=not ui.selectHit ui.zoom=1
else ui.inspect=nil end
elseif ui.selectHit then
if dy~=0 then
ui.frame=(ui.frame-1+dy)%#frames+1
ui.angle=Figure.openAngle(frames[ui.frame],Figure.subject(ui.inspect))
end
else
ui.angle=(ui.angle+dx*math.pi/12)%(2*math.pi)
ui.zoom=math.clamp(ui.zoom-dy*.25,1,3)
end
elseif dx~=0 and(ui.filterCursor or not ui.findCol)then
ui.filterFrom=ui.filterCursor or ui.filter
ui.filterCursor=(ui.filterFrom-1+dx)%#filters+1 ui.filterSlide=0
elseif ui.filterCursor then
if enter or dy>0 then
local q=journal:preview(ui)
if ui.filter~=q.filter then ui.angle=.38 end
ui.filter,ui.person=q.filter,q.person
ui.order,ui.family,ui.rank=q.order,q.family,q.rank
ui.filterCursor=nil ui.findCol=nil
padInput.gate()
elseif dy<0 then
ui.filterFrom=ui.filterCursor ui.filterCursor=nil ui.filterSlide=0
ui.findCol=nil ui.tabs=true
padInput.gate()
end
elseif ui.findCol then
local col=ui.findCol
local controls=journal:filters(C,S.teams,ui)
local key=controls.field
if ui.pick then
if enter then
ui[key]=ui.pick ui.pick=nil ui.person=1 ui.angle=.38
elseif dy~=0 then ui.pick=(ui.pick-1+dy)%controls.size+1 end
elseif enter then ui.pick=ui[key]
elseif dy<0 then ui.filterCursor=ui.filter padInput.gate()
elseif dy>0 then ui.findCol=nil padInput.gate()
elseif dx~=0 then ui.findCol=math.clamp(col+dx,1,if controls.enabled then 3 else 1)end
elseif enter and rt.view and rt.view.people then
local p=rt.view.people[rt.view.selected]
if p and(p.owner~="Animal" or Figure.supports(Figure.subject(p))or(p.report and p.report.pose))then
ui.inspect=table.clone(p)
if p.report then
local pet=p.owner=="Animal" and(Figure.species(Figure.subject(p))or "Animal")
ui.inspect.report=components.injuries(p.report,pet)
end
ui.zoom=1 ui.frame=1
ui.angle=Figure.openAngle(p.report,Figure.subject(p))
ui.selectHit=p.report and p.report.frames and#p.report.frames>1 or false
end
elseif dy<0 and ui.person==1 then ui.findCol=1 padInput.gate()
elseif dy~=0 and not(journal.search and not journal.search.done)then
ui.person=math.clamp(ui.person+dy,1,math.max(1,ui.total or 0))ui.angle=.38
end
elseif ui.tab==6 then
if enter and rt.stories then
local link=S.city.related(rt.stories,ui.feed)
if link then
ui.returnStory=ui.returnStory or rt.stories[ui.feed]
ui.feed=link
end
elseif dy~=0 then ui.returnStory=nil end
if dy<0 and ui.feed==1 then ui.tabs=true
else ui.feed=math.clamp(ui.feed+dy,1,math.max(1,ui.total or 0))end
end
end

local menuKeys={cfg.key,cfg.intelKey,"ENTER","BACKSPACE","DELETE","SPACE","UP","DOWN","LEFT","RIGHT","Q","E"}
local menuButtons={"A","B","X","Y","LB","RB","RS","DPAD_DOWN","DPAD_UP","DPAD_LEFT","DPAD_RIGHT"}
local function closingKeys(previous)
local keys=if type(previous)=="table" then previous else{}
if previous~=keys then
menuKeys[1]=padInput.key
for _,k in ipairs(menuKeys)do if vise.input.is_down(k)then keys[k]=1 end end
for _,b in ipairs(menuButtons)do if padInput.down(b)then keys[b]=2 end end
else
for k,kind in pairs(keys)do
if not(if kind==1 then vise.input.is_down(k)else padInput.down(k))then keys[k]=nil end
end
end
return if next(keys)then keys else false
end
local function handleInput(dt)
local previousTalk=ui.talk
local wasOpen=ui.open or ui.talk~=nil
if wasOpen and rt.hudTime and(not rt.hudSeen or rt.hudTime-rt.hudSeen>400)then
rt.blind=(rt.blind or 0)+math.clamp(dt,0,.15)
if rt.blind>=1.5 then
rt.blind=nil ui.open=false ui.talk=nil ui.releasing=false ui.naming=nil
if previousTalk then people.talking(nil)end
padInput.listen(false)padInput.reset()
log("Menu closed / no HUD callback. Check VISE frame_gen_compat and DX12.")
if vise.subtitle and vise.subtitle.show then
pcall(vise.subtitle.show,"Perpetuity released controls. Check the VISE overlay.",4200)
end
return true
end
else rt.blind=nil end
ui.changed=false
padInput.sample(wasOpen or ui.releasing==true or type(ui.releasing)=="table",rt.car,dt,rt.ask)
if ui.releasing then ui.releasing=closingKeys(ui.releasing)end
if not ui.releasing then controls(math.clamp(dt,0,.5))end
if previousTalk~=ui.talk then people.talking(ui.talk)end
if not wasOpen and(ui.open or ui.talk)then
padInput.sample(true)
padInput.gate()
end
local capturing=ui.open or ui.talk or wasOpen or ui.releasing
guardKeys(capturing,dt)
if capturing then
blockGame()
if wasOpen and not ui.open and not ui.talk then ui.releasing=closingKeys()end
end
return ui.changed
end

local function timeLeft(deadline)
local m=math.max(0,math.ceil((deadline-w.world)/60))
if m<60 then return m.." min in game" end
if m>=1440 then return string.format("%dd %02dh in game",math.floor(m/1440),math.floor(m/60)%24)end
return string.format("%dh %02dm in game",math.floor(m/60),m%60)
end
local function buildView()
local v={open=ui.open,tab=ui.tab,kicker="",title="",lines={},foot="",hint="",toast=nil}
if rt.blocked then v.toast={title="Perpetuity paused",body=rt.blocked}return v end
if not w or not rt.ready then return v end
local j,a,cl=w.job,w.war,w.claim
local labels=ui.setting or w.options
v.opacity=labels.opacity/100
v.nameSize,v.nameHeight=labels.nameSize,labels.nameHeight
if rt.answerCard and w.t<rt.answerCard.untilTime then v.answer=rt.answerCard end
local pad=ui.gamepad
v.buttons=if pad then padInput.labels()else nil
local yes=if pad then v.buttons.accept else "Enter"
v.tabs=ui.tabs v.secondarySelected=ui.secondary
v.previous=ui.previous v.slide=ui.slide
v.pad=pad
if ui.talk then v.talk=ui.talk return v end
v.back=if ui.fam then "Owners" else "Close"
if(ui.cancel and ui.cancel>w.t)or(ui.confirm~=nil and ui.untilTime>w.t)then v.back="Cancel" end
local function dist(i)return range(distance(rt.x,rt.y,rt.z,C.sites[i]))end
local function bonus(job,k)
if k=="clean" and job.flags.clean and w.clean and w.clean.uid==job.uid then
return "Pending   /   +$"..job.reward.." on clean exit"
end
if k=="clean" and job.flags.clean and not job.hunt and job==j and not(w.event and w.event.field and w.event.person==job.uid)then
return "+$"..job.reward.."  Harm nobody else until exit"
end
return(if job.flags[k]then "+$"..job.reward.."  " else "Lost   /   ")..S.titles[k]
end
if rt.noSave then v.toast={title="Storage unavailable",body="Payments paused. Check vise.log."}
elseif rt.notices and rt.notices[1]then v.notices=rt.notices end
if not v.open then
local scene=rt.scene
if scene and w.options.diagnostics then v.diagnostic=scene.info
elseif scene and w.options.alerts then
v.siteCard=components.siteView.card(w,rt,C,S,cfg,distance(rt.x,rt.y,rt.z,scene.center))
end
if(w.plan or a)and v.notices then
for _,n in ipairs(v.notices)do
if w.plan and n.event==w.plan then n.pay=S.raidTime(w).."  /  "..S.raidWait(w,true)
elseif a and n.event==a and w.bases[a.site].owner==CREW then
n.shortcut=if scene and scene.i==a.site then "Defense in progress"
else clock(a.ends-w.t).." left   /   "..dist(a.site).."   /   Map for GPS"
end
end
end
v.tags=rt.tags v.contact=rt.contact
v.ask=rt.ask
return v
end
v.broker=cfg.broker
if ui.tab==1 and not ui.tabs and w.echoPending then
for i=1,Mail.rows(w)do
local key,closed=Mail.thread(w,i)
if key==97 and closed then
ui.mail=i ui.scroll=nil ui.cancel=nil rt.gpsJob=nil
if ui.pane~="list" then ui.pane="text" end
break
end
end
w.echoPending=nil rt.dirtyAt=w.t
end
local clash=a or w.plan
v.crewLabel=C.groups[CREW].label
v.held=0
for _,b in ipairs(w.bases)do if b.owner==CREW then v.held+=1 end end
if clash and v.tab~=1 then
v.conflict={site=clash.site,place=C.sites[clash.site].label,kind=if a then "War" else "Planned",
attacker=C.groups[clash.attacker].label,defender=C.groups[w.bases[clash.site].owner].label,
short=not a and S.raidWait(w,true),wait=not a and S.raidWait(w),
overtime=a and w.t>=a.ends,
time=if not a then S.raidTime(w)elseif w.t>=a.ends then "Live" else clock(a.ends-w.t)}
if a and a.wave and rt.scene and rt.scene.i==a.site and rt.scene.battle then
local attackers,defenders,due=components.siteView.raidCounts(a,rt.scene,rt.actors)
v.conflict.attackers=attackers
v.conflict.defenders=defenders
v.conflict.reserve=if due>0 then due.." more to arrive" else "Final wave"
end
end
if rt.noSave then v.alert="Storage unavailable. Payments paused." end
if v.tab==1 then
v.total=Mail.rows(w)
ui.mail=math.clamp(ui.mail,1,math.max(1,v.total))
v.first=math.clamp(ui.mail-2,1,math.max(1,v.total-4))
v.selected=ui.mail-v.first+1
v.inbox={}
local job
for i=v.first,math.min(v.total,v.first+4)do
local key,closed=Mail.thread(w,i)
local chapter=math.ceil(key/2)
local row={num=string.format("%02d",chapter)}
if key>100 then
row.num="--" row.name="Earlier correspondence" row.status="Archive"
elseif closed then
local site,amount,n,street,name=Mail.details(w,chapter)
row.hunt=S.hunts.archive(site)
row.site=if row.hunt then nil else site row.name=name row.status="Completed"
if i==ui.mail then
v.amount=amount v.count=n v.street=street
v.closing=Mail.read(key+1)
v.aside=(w.dogNotes or ""):match("~"..chapter.."|([^~]+)")
if w.clean and w.clean.chapter==chapter then
v.pending="Pending   /   +$"..w.clean.reward.." on clean exit"
elseif n and(chapter<=30 or chapter==50)then
v.assessment=Mail.assessment(chapter,tonumber(n))
end
if w.reply and w.reply.chapter==chapter and w.reply.bonuses then job=w.reply end
end
else
local r=j or w.retired
row.hunt=r and r.hunt
row.site=r and not row.hunt and r.site row.name=r and S.displayName(r)
row.status=if j then(if j.active then "Active" else "Offer")else(r and r.status or "Pending")
if i==ui.mail then job=j v.aside=r and r.aside end
end
row.name=row.name or "Contract "..row.num
if row.hunt then row.place=row.hunt.label elseif row.site then row.place=C.sites[row.site].label end
if i==ui.mail then
v.row=row v.opening=Mail.read(key)
if row.hunt then v.enclosure=S.hunts.brief(row.hunt,chapter)end
v.subject=if key>100 then "Earlier correspondence" else "Contract "..row.num.."    /    "..row.status
end
table.insert(v.inbox,row)
end
if job then
local h=job.hunt
local p=h or C.sites[job.site]
local dest,kind=map.destination(w)
local moving=job==j and kind=="Target" and dest and dest.id
v.contract={owner=job.owner,name=(if job==j and not h then(j.rank or S.rank(w,j.site)).." " else "")..S.displayName(job),
group=if h then h.guards.." guards" else C.groups[job.owner].label,site=if moving then(if dest.handle then "Live target" elseif dest.approximate then p.label else "Last known")else(p.storefront or p.label),
distance=if moving then range(distance(rt.x,rt.y,rt.z,dest))elseif h then range(distance(rt.x,rt.y,rt.z,h))else dist(job.site),
base="$"..(job.fee or job.base),total="$"..(job.amount or S.value(job,true)),
extras={bonus(job,job.bonuses[1]),bonus(job,job.bonuses[2])}}
if job==j then
local head=if h then j else w.bases[j.site].head
local r=S.contracts.read(head)
v.contract.tier=S.targetTier(j,head)
if journal.rivalIds[j.uid]then v.subject..="    /    Rival" end
if r then v.contract.memory=r.tag.."   /   "..r.cue end
v.primary=if not j.active then "YES" elseif not kind then "Close" elseif moving then "GPS target" elseif h then "GPS area" else "GPS site"
v.secondary=if ui.cancel and ui.cancel>w.t then "Confirm abandon" elseif j.active then "Abandon" else "NO"
v.jobHint=if not j.active then "No deadline. Choose NO to defer for two game hours." elseif h then S.contracts.hint(w,j)elseif moving then "On foot   /   Pay only"
elseif rt.focus and rt.scene and rt.scene.i==j.site then "Nearby   /   Use Focus"
elseif rt.scene and rt.scene.i==j.site and rt.scene.noSpace then "Checking nearby ground"
elseif rt.scene and rt.scene.i==j.site and rt.scene.guest then "Locating target"
elseif j.outing then "Watch for a sighting" else "Active contract"
if j.active and not moving and not(rt.scene and rt.scene.i==j.site and rt.scene.noSpace)then
v.jobHint=S.contracts.hint(w,j)or v.jobHint
end
if h and j.active and w.options.easy and not h.found then
v.jobHint="Identify the target with Focus or binoculars."
end
if h and j.active then
v.retrySpawn=true
if ui.retryJob==j and ui.retryUntil>w.t then
v.answer=nil
v.jobHint=if search.lead(w)then(if h.found then j.name.." is in the area." else S.hunts.reminder)else ui.retryNote
elseif ui.pane=="actions" and ui.choice==1 then
v.jobHint=if not search.near(w)then "Approach the search area to retry." elseif search.lead(w)then "The target is already here."
else "Try another spot nearby. Your contract and bonuses stay intact."
end
end
end
end
if w.offerWorld and w.world<w.offerWorld then
v.nextJob="Next offer   /   "..timeLeft(w.offerWorld)
if w.retired and w.retired.status=="Passed" and w.retired.uid then v.jobHint="John Dog will check back." end
end
if v.row and v.row.place then
v.place=v.row.place
end
if not ui.scroll then ui.scroll={at=if v.closing then 999 else 0,last=0}end
v.scroll=ui.scroll
v.pane=if ui.tabs then "" else ui.pane or(if v.primary then "actions" elseif v.total>0 then "text" else "tools")
v.choice=ui.choice
v.empty=if not cfg.hunts and w.options.discovered then "Visit a gang operation to discover contract sites." else "Waiting for the next offer."
v.record=w.jobs.." completed    /    Reputation "..w.rep
v.ledger="BuckMe  $"..w.pending.." pending   /   "..(if rt.noClock then "Waiting for clock" else S.payTime(w))
v.credit="$"..w.banked.." paid"
if w.options.receipts and w.receipt then v.credit..="   /   Last credit  +$"..w.receipt.amount end
if w.transfer and not rt.awaiting then
v.review="Review  $"..w.transfer.amount
if ui.money==w.transfer and not ui.reviewing then
v.pane="payment" v.back="Contracts"
elseif ui.money==w.transfer then
v.pane="review" v.back="Cancel"
v.paid=if ui.confirm==true and ui.untilTime>w.t then "Confirm paid" else "Received"
v.retry=if ui.confirm==false and ui.untilTime>w.t then "Confirm retry" else "Retry"
end
end
return v
elseif v.tab==5 then
if ui.inspect then
v.inspect=ui.inspect v.zoom=ui.zoom v.back="People" v.frame=ui.frame v.selectHit=ui.selectHit
local r=ui.inspect.report
if r and r.frames and#r.frames>1 then
if not ui.selectHit then v.back="Hit history" end
v.primary=if ui.selectHit then "Inspect hit" else nil
else v.primary="Done" end
return v
end
local q=journal:preview(ui)
local first=math.max(1,q.person-5)
local rows,total,loading=journal:find(C,S.teams,q,first,6)
v.find=journal:filters(C,S.teams,q)v.find.loading=loading
if not loading and q.person>math.max(1,total)then
q.person=math.max(1,total)
first=math.max(1,q.person-5)
rows=journal:find(C,S.teams,q,first,6)
end
if q==ui and not loading then ui.total=total end
v.first=first v.total=total
v.people=rows v.filter=q.filter v.selected=q.person-first+1
v.filterFrom=ui.filterFrom v.filterSlide=ui.filterSlide
v.nav="Person" v.foot=if journal.locked then "Journal unavailable" elseif loading then "Sorting..." elseif total==0 then "No encounters" else "Person   "..q.person.." / "..total
for _,p in ipairs(rows)do
local hire=p.owner==CREW and S.crew.find(w,p.uid)
if p.role=="Contract target" then p.life=S.hunts.life(p.name)end
p.name=S.displayName(hire or p)
p.report=Figure.details(journal:detail(p.uid),Figure.subject(p))
if not p.report and people.poses[p.uid]then p.report={pose=people.poses[p.uid]}end
p.waiting=people.injury(p.uid)
p.sighting=rt.localNews and rt.localNews.notes(p.uid)
p.where=if C.sites[p.site]then C.sites[p.site].label elseif p.sighting and p.status=="Seen" then p.sighting.where else "Street"
p.group=if C.groups[p.owner]then C.groups[p.owner].label else p.owner
p.age=if w.t-p.t<60 then "Just now" else math.floor((w.t-p.t)/60).." min ago"
end
local p=rows[v.selected]
if p then
local recruit=p.owner==CREW and S.crew.find(w,p.uid)
v.memory=people.memory.view(p.uid,recruit)
local old=C.groups[(recruit and recruit.originCrew)or(v.memory and v.memory.priorCrew)]
if old then v.formerGang=old.label end
end
if p and(p.owner~="Animal" or Figure.supports(Figure.subject(p))or(p.report and p.report.pose))then
local frames=p.report and p.report.frames
v.primary=if frames and#frames>1 then "Hit history" else "Inspect"
v.nav=v.foot
end
if ui.filterCursor then
v.filterCursor=ui.filterCursor
v.back="Cancel" v.nav="Category" v.primary="Results"
elseif ui.findCol then
v.back=if ui.pick then "Cancel" else "Results"
v.nav=if ui.pick then "Choose" elseif v.find.enabled then "Field" else "Category / Results"
v.primary=if ui.pick then "Apply" else "Choose"
end
elseif v.tab==7 then
if ui.legend then
v.legend=S.city.overview(w)
v.tabs=false v.back="Options" v.primary="Done"
return v
end
local o=ui.setting or w.options
v.editing=ui.setting~=nil
v.title="Options"
v.slot=slot
v.hotkeys,v.activeKey=padInput.hotkeys,padInput.keyName
local seen=0
for _,i in ipairs(operations)do if S.discovered(w,i)then seen+=1 end end
v.settings={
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
{"Restart mod",if ui.restartConfirm then "Confirm restart" else "Perpetuity",
ui.restartError or(if ui.restartConfirm then "Restart now? Your campaign will be saved. Nearby characters may return in new positions. Go back to cancel."
else "Save and restart Perpetuity without leaving GTA. Contracts, territory and earnings carry over. Nearby encounters can restart."),true},
}
v.selected=ui.option
v.nav="Setting"
v.primary=if ui.option==#v.settings then(if ui.restartConfirm then "Confirm" else "Restart")elseif ui.option==14 then "Open" elseif ui.option>=2 and ui.option<=7 or ui.option==15 then "Choose" else "Toggle"
if ui.setting then v.nav="Value" v.primary="Apply" v.back="Cancel" end
if ui.restartConfirm then v.back="Cancel" end
elseif ui.raidOrder then
components.orders.view(v,ui.raidOrder,w,S,C,rt,dist)
elseif v.tab==4 and not ui.fam then
groupSites()
v.sites=C.sites v.owners=owners
if ui.team then
if ui.team.manage==operations[ui.ops]and w.bases[ui.team.manage].owner==CREW then
Team.view(v,ui.team,w,S,C,journal)
return v
end
ui.team=nil ui.siteAction=nil
end
if ui.siteAction==4 and w.bases[operations[ui.ops]].owner=="Vacant" then ui.siteAction=nil end
if ui.tabs or ui.atlas then
v.atlas=S.city.overview(w)
v.back=if ui.tabs then "Close" elseif ui.atlas=="sites" then "Owners" else "Tabs"
v.primary="Choose owner"
if ui.atlas then
local a=v.atlas
if ui.atlas=="sites" then
a.selectedSite=operations[ui.ops]
ui.owner=a.owners[a.selectedSite]
v.primary="Browse sites"
else
if ui.owner=="Vacant" and a.counts.Vacant==0 then ui.owner=CREW end
v.primary=if ui.owner=="Vacant" then "Browse sites" else "Open family"
end
a.selectedOwner=ui.owner
end
return v
end
v.back="Map"
if cl then
local site=C.sites[cl.site]
local left=math.max(0,math.ceil(cfg.exitRange-distance(rt.x,rt.y,rt.z,site)))
v.progress=S.progress(cl)
v.exit=site.label.."   /   "..(if cl.tasks then "Finish site objectives ("..cl.tasks..")" else "Move "..left.." m farther away")
end
local rows=if cl then 7 else 8
local first=math.clamp(ui.ops-3,1,#operations-rows+1)
v.ops={}v.first=first v.total=#operations v.selected=ui.ops-first+1
v.nav="Operation" v.primary="Actions"
v.siteAction=ui.siteAction
if ui.siteAction then
v.nav="Action" v.primary="Select" v.back="List"
if ui.siteAction==2 then
local old=S.city.timeline(w,operations[ui.ops])[2]
v.hint=if old then "Previous   /   "..(S.displayName(old)or old.label)else "No earlier leaders recorded."
elseif ui.siteAction==3 then
v.hint="Campaign totals and changes in ownership across Leonida."
elseif ui.siteAction==4 then v.hint=if w.bases[operations[ui.ops]].owner==CREW then "Choose a manager from your roster and compare income and defense." else "Review the deployment cost before sending your crew."
end
end
if ui.timeline then
v.back="Sites"
v.primary="GPS site"
v.timeline=S.city.timeline(w,operations[ui.ops])
v.lastHit=S.contracts.last(w,operations[ui.ops])
for _,entry in ipairs(v.timeline)do
local site=operations[ui.ops]
local hidden=entry.uid~=0 and entry.uid==w.bases[site].head.uid and not S.located(w,site)
entry.name=if hidden then "Officer unidentified" else S.displayName(entry)
entry.age=S.city.age(w.world-entry.at)
end
end
v.warning=ui.routeWarning
for k=first,math.min(first+rows-1,#operations)do
local i=operations[k]
table.insert(v.ops,components.siteView.operation(w,C,S,map,rt,i,dist,timeLeft))
end
elseif v.tab==3 then
if ui.naming then
v.naming=ui.naming v.back="Cancel" v.primary=if pad then "Select" else "Save"
return v
end
Team.view(v,ui.team,w,S,C,journal)
if v.team.tab==5 then components.funds.view(v,ui.team,w,S,C,rt)end
if v.team.site then v.team.distance=dist(v.team.site)end
if ui.tabs then v.back="Close"
elseif ui.team.cursor then
v.back="Cancel"
v.primary=if ui.team.cursor==Team.naming then "Edit name" else "Open"
end
elseif ui.fam then
local id=S.teams[ui.fam]
local f=w.families[id]
local land=S.command(w,id)
if not table.find(land,ui.branch)then ui.branch=land[1]ui.treeFocus=false end
v.kicker=string.format("FAMILY   %02d / %02d",ui.fam,#S.teams)
v.title=C.groups[id].label
local tree={id=id,crew=id==CREW,lieutenants=S.lieutenants(#land),selected=table.find(land,ui.branch or 0),posts={},pinned=rt.pin==ui.branch}
v.tree=tree
tree.profile=C.groups[id].profile
tree.focus=ui.treeFocus
tree.crewNote=if w.hq then "Home   /   "..C.sites[w.hq].label else "No home base selected"
S.bank.summary(w,tree,if id==CREW then S.crew.budget(w)else nil)
tree.results=f.wins..(if f.wins==1 then " win" else " wins").."   /   "..f.loss..(if f.loss==1 then " loss" else " losses")
if id~=CREW then
local r=S.relation(w,id,CREW)
tree.stance=(if r<=cfg.warLine then "At war" elseif r<=cfg.clashLine then "Hostile" else "Uneasy").." ("..r..")"
end
for _,i in ipairs(land)do
local b=w.bases[i]
local known=b.head.due or S.located(w,i)
local sought=not known and w.seek==b.head.uid
table.insert(tree.posts,{role=S.rank(w,i),name=S.displayName(b.head),due=b.head.due,unknown=not known,sought=sought,
site=if known then C.sites[i].label elseif sought then "Seeking lead" else "Location unknown",
down=known and cl and cl.site==i,job=known and j and j.site==i,war=known and a and a.site==i,planned=known and w.plan and w.plan.site==i})
end
components.siteView.familySites(v,ui,w,S,C,rt,map,land,dist,timeLeft)
if tree.selected then
local officer=w.bases[ui.branch].head
if officer.due then
tree.trait="Leadership vacant"
tree.grudge=w.bases[ui.branch].tasks or timeLeft(officer.due)
tree.history=if w.bases[ui.branch].tasks then "Site objectives pending." else "The post will stay open until a replacement takes command."
else
v.memory=people.memory.view(officer.uid,if officer.originCrew then officer else nil)
tree.temper=officer.trait
local history=journal:detail(officer.uid)
tree.trait=officer.trait.."   /   "..officer.wins..(if officer.wins==1 then " win" else " wins")
tree.grudge=if officer.originCrew then "Trust   "..officer.trust.." / 5" else "Grudge   "..officer.grudge.." / 5"
tree.history=if officer.recruited then "Former civilian"
elseif history and history.outcome=="Dead" then "Dead"
elseif people.injury(officer.uid)then "Injured"
elseif officer.beat then "Beat you "..(if officer.beat==1 then "once" else officer.beat.." times")
elseif officer.hurtAt then "Survived your attack"
elseif officer.promoted then officer.promoted
elseif journal.index[officer.uid]then "Seen before" else "No prior contact"
if officer.rankAt then tree.history="Promotion in "..timeLeft(officer.rankAt)end
end
if not ui.treeFocus then return v end
v.nav="Officer "..tree.selected.." / "..#land
local row=tree.posts[tree.selected]
if row.unknown then
tree.pinned=false
v.primary=if row.sought then "Stop looking" else "Seek lead"
v.kicker="FAMILIES   /   CHAIN OF COMMAND"
else
v.primary=if tree.pinned then "Clear pin" else "Pin site"
v.kicker=if tree.pinned then "PINNED   /   "..row.site else "FAMILIES   /   CHAIN OF COMMAND"
end
end
else
v.nav="Story"
if rt.newest~=w.news[1]or not rt.stories then
local held=rt.stories and ui.feed>1 and rt.stories[ui.feed]
rt.stories=S.stories(w)rt.newest=w.news[1]
if held then ui.feed=table.find(rt.stories,held)or ui.feed end
end
local list=rt.stories
ui.feed=math.clamp(ui.feed,1,math.max(1,#list))
local first=math.max(1,ui.feed-5)
v.first=first v.total=#list ui.total=#list
v.news={}
v.history=ui.feed-first+1
local link=S.city.related(list,ui.feed)
if link then
local earlier=list[link]
v.earlier=earlier.headline or earlier.place or earlier.who
v.primary="Earlier report"
end
if ui.returnStory then v.back="Return" end
for i=first,math.min(#list,first+5)do
local e=list[i]
local age=S.city.age(if e.world then w.world-e.world else w.t-(e.time or w.t))
local battle=e.who=="Raid underway" or e.who=="Dispute" or e.who=="Defend your turf" or e.who=="Raid"
table.insert(v.news,{age=age,who=e.who,body=e.copy or e.text,signal=if battle then "War" else nil,
headline=e.headline or e.place or e.who,context=e.context,place=e.place,topic=S.topic(e)})
end
v.foot=if#list==0 then "No activity" else "Recent activity    "..ui.feed.." / "..#list
end
return v
end


local function siteClocks(id)
local function remaining(at)
if not w.lastCalendar or type(at)~="number" then return "?" end
if at<=0 then return "none" end
if at<=w.lastCalendar then return "elapsed" end
local m=math.ceil((at-w.lastCalendar)/60)
return string.format("%dh %02dm",math.floor(m/60),m%60)
end
return "Recovery "..remaining(call("MISC::_GET_RECOVERY_TIME_OF_COMPOUND","u32->i32",id))..
"   /   Reset "..remaining(call("MISC::_GET_RESET_TIME_OF_COMPOUND","u32->i32",id))
end
local function stream(dt)
local i,d=nearest()
local k=if w.claim then w.claim.site else i
local base=w.bases[k]
local leaving=w.claim and distance(rt.x,rt.y,rt.z,C.sites[k])>=cfg.exitRange
if(w.claim or(base.tasks and d<=cfg.leaveRange))and(leaving or w.t>=(rt.taskAt or 0))then
rt.taskAt=w.t+.75
local tasks=outside.progress(k)
if tasks~=nil then
if w.claim then w.claim.tasks=tasks or nil
elseif tasks then base.tasks=tasks
else S.change(w,k,CREW,base.head.uid,"Takeover")end
end
end
if w.claim then
local ix=w.claim.site
local p=C.sites[ix]
if leaving then
if rt.scene and rt.scene.i==ix then runSite(rt.scene,dt)end
if S.secure(w,ix,dt,distance(rt.x,rt.y,rt.z,p))then
flush()
if rt.pin==ix then rt.pin=nil end
end
end
end
local s=rt.scene
if s and s.i then
local b=w.bases[s.i]
local a=w.war and w.war.site==s.i and w.war.attacker or nil
local far=distance(rt.x,rt.y,rt.z,s.center)>cfg.leaveRange
local switch=not(a and not far)and i~=s.i and d<=cfg.spawnRange and not w.claim and not s.alert
and(i==rt.pin or(w.job and w.job.active and w.job.site==i)
or d+28<distance(rt.x,rt.y,rt.z,s.center))
if s.handoff and not b.vacantUntil and b.owner==CREW then
s.handoff=nil s.uid=b.head.uid s.since=w.t s.original=original(b.head)
s.line=nil s.stock=nil
s.returningGuard=if b.vets then S.line(w,s.i)[1]else nil
s.guardModel=original(s.returningGuard)
end
if a and not s.battle and b.head.uid==s.uid then
s.battle=a
s.raidStart=w.t
if s.escort then s.escort()s.escort=nil end
end
if not a and s.battle==b.owner and s.wave and not far and not switch then
local occupy=standDown(s,b.owner)
openSite(s.i)
s=rt.scene
occupy(s)
end
if not a and s.battle and not far and not switch and b.owner==s.owner
and(b.head.uid==s.uid or b.head.due)then
standDown(s)
if b.head.due then s.uid=b.head.uid rt.focus=nil end
if s.owner==CREW then
s.escorted=b
if not rt.focus and not s.staffed and not b.head.due and not rt.failed then s.since=w.t end
end
end
if b.vacantUntil~=s.handoff or(not b.vacantUntil and b.owner~=s.owner)
or b.head.uid~=s.uid or a~=s.battle or far or switch then
if a and a==s.battle and b.head.uid==s.uid then runSite(s,dt,true)end
if not b.vacantUntil and w.job and w.job.active and w.job.site==s.i and s.alert then
S.fail(w,s.i,"Contact lost. Contract closed.")
end
flush()
end
end
local hunt
local visit=rt.visit
if visit and visit.hunt then visit=visit.roaming end
rt.huntZone=nil
if not rt.scene and d>cfg.spawnRange and search.near(w)then
search.tick(w,people,dt,ui.open or ui.talk)
hunt=rt.visit
rt.visit=visit
rt.huntZone=hunt and hunt.center
rt.street=nil
if not visit and not rt.enc then rt.visit=hunt return end
if not rt.huntZone or not hunt.ready or hunt.alert or hunt.ended or not services.clearOfHunt(rt,rt.x,rt.y)
or(w.event and not services.clearOfHunt(rt,w.event.x,w.event.y))
or(visit and not services.clearOfHunt(rt,visit.goal.x,visit.goal.y))then
if visit then endVisit("contract area")end
map.encounter(w,nil)
rt.enc=nil rt.street=nil w.event=nil rt.visit=hunt
return
end
else
if rt.visit and rt.visit.hunt then rt.witnesses={}end
search.clear()
rt.visit=visit
end
if not rt.scene and w.event and not w.event.field and d<=cfg.spawnRange
and d>(if w.event.approached then cfg.radius else cfg.spawnRange-45)and not w.claim and not(w.war and w.war.site==i)
and not(w.job and w.job.active and w.job.site==i)then
if rt.visit then tickVisit(dt)elseif rt.enc then street()end
if w.event then return end
end
if rt.visit and d<=cfg.spawnRange then
if not rt.visit.commit then tickVisit(dt)end
if rt.visit then endVisit("operation")end
end
if not rt.scene and d<=cfg.spawnRange then
if w.job and w.job.active and w.job.site==i and not w.job.scouted then w.job.outing=nil end
map.encounter(w,nil)
rt.enc=nil rt.street=nil
w.event=nil
openSite(i)
if rt.scene.battle then residents(rt.scene,w.war,false,cfg.radius)end
end
if rt.scene then
if rt.scene.guest and rt.scene.guest:pending_count()>0 then
ensureTarget(rt.scene,dt)
if rt.scene.guest and rt.scene.guest:pending_count()>0 then
identify(rt.scene,true)
if rt.scene.owner==CREW and not rt.scene.battle and not w.claim then
people.defend(rt.scene,rt.scene.visitor,engage)
for _,p in ipairs(rt.actors)do
if p.intruder and not p.down and exists(p.h)and dead(p.h)==false then
engage(p,p.intruder)
p.intruder=nil
end
end
end
return
end
identify(rt.scene)
else
identify(rt.scene)
ensureTarget(rt.scene,dt)
end
runSite(rt.scene,dt)
if w.options.diagnostics then outside.inspect(w,rt,map,siteClocks)end
else
local service,place
if cfg.encounters and cfg.streetGroups and w.losses and not(w.job and w.job.active and not w.job.hunt)then
service,place=S.memorial(w,nil,rt.x,rt.y,nil,285)
if service and not service.revealed and w.t<(rt.serviceAfter or 0)then service=nil end
end
local close=service and distance(rt.x,rt.y,rt.z,place)<=110
if close and w.event and w.event.pendingDiscovery and not w.event.memorial and not ui.talk then
if rt.visit then endVisit("family gathering")end
rt.enc=nil w.event=nil rt.visitRetry=nil
map.encounter(w,nil)
end
local reserved=close or(service and service.revealed)
if reserved then rt.street=nil end
if not rt.visit and(rt.enc or not reserved)then street()end
if not rt.visit and d>cfg.spawnRange and(close or not reserved)then beginVisit(d<=260)end
if rt.visit then tickVisit(dt)end
if hunt then rt.visit=services.combine(hunt,rt.visit)end
end
end

local function clearSession()
local listener=rt.bankListener
rt=table.clone(initial)
services.population(rt,call,exists,closest,log)
rt.marks=Nav.BlipTracker.new()
rt.actors={}rt.bankListener=listener
search=openSearch()
raid,accompany,standDown,residents=content.raid(C,NPC,rt,walkable,register,exists,dead,log,call)
ui=table.clone(defaults)
w,journal,people=nil,nil,nil
S.guard=nil S.displayName=nil S.trusted=nil
S.onPromotion=nil S.onRecruit=nil S.stillHere=nil S.onDisplaced=nil S.defer=nil
S.won=nil S.retireRival=nil S.survived=nil S.resent=nil S.peaceful=nil S.context=nil
S.warning=nil S.companion=nil S.trackRival=nil S.hired=nil S.onCrew=nil S.hostile=nil
S.rivalRead=nil S.contractChoice=nil S.grievanceAt=nil rt.alertJob=nil
end
local function bindSlot(dt)
local ok,gen=pcall(vise.gameui and vise.gameui.save_get,"InPerpetuitySlot")
if not ok or type(gen)~="number" then gen=0 end
if rt.blocked and gen==0 then return false end
if gen~=loadNumber then
if slot then
if w and rt.answer and not rt.blocked then S.paymentResult(w,rt.answer)end
if w and not rt.blocked then save()end
if not rt.stopped then stop()end
clearSession()
storage=nil
end
slot,detected,loadNumber,retry,wait=nil,nil,gen,0,0
rt.waiting=nil
end
if slot then return true end
retry-=dt
if gen>0 and retry<=0 and not detected then
retry=1
if events and events.emit then pcall(events.emit,"inperpetuity.slots.query",{generation=gen})end
end
if not detected then
wait+=dt
if gen>0 and wait>4 and not rt.waiting then
rt.waiting="Waiting for a story slot. Load a Story Mode save."
log(rt.waiting)
end
return false
end
slot=detected
rt.waiting=nil
local prefix=slot.."."
storage={
get=function(k)return vise.storage.get(prefix..k)end,
set=function(k,v)
local now=vise.perf.now_ms
local t=now()
local ok=vise.storage.set(prefix..k,v)
local ms=now()-t
if ms>=5 then log(string.format("Save %s %.1f ms",k,ms))end
return ok
end
}
return true
end
local function restart()
if not rt.blocked then
if rt.awaiting then
ui.restartError="Waiting for a bank reply. Try again when the payment settles."
return false
end
if not save()or journal.dirty or journal.reportsDirty or(w.news[1]and rt.newsWritten~=w.news[1])then
ui.restartError="Could not finish saving. The mod is still running."
return false
end
stop()
end
recovering=slot
clearSession()
ui.releasing=true
return true
end
local function update(dt)
errors.camera=nil
errors.clock=rt.tick or 0
if not vise.native.available()then services.waitFor(rt,log,"VISE natives unavailable")return end
if not bindSlot(dt)then services.waitFor(rt,log,"story slot pending")return end
if journal and journal.loading and not rt.blocked then journal:loadNext()return end
if rt.extra and not rt.blocked then
local part=rt.extra
rt.extra=if part<3 then part+1 else nil
if rt.serial==w.serial then extra(part)end
end
local hidden=call("MISC::_GET_PAUSE_STATE_FLAGS","->b")==true
or call("GRAPHICS::_IS_ANIMPOSTFX_STACKHASH_PLAYING","u32->b",0xF4089660)==true
if hidden then
services.waitFor(rt,log,"pause or map screen")
if not rt.hidden then
padInput.listen(false)padInput.reset()
if rt.ready and w then map.refreshTimers(w,rt.pin)end
end
rt.hidden=true rt.labelMode=nil
return
end
local tick=call("MISC::GET_GAME_TIMER","->i32")
local resumed=rt.hidden
rt.hidden=false
if resumed then rt.tick=nil end
if vise.perf and vise.perf.now_ms then rt.hudTime=vise.perf.now_ms()end
if ui.open and ui.tab==5 and not ui.inspect then ui.angle=((ui.angle or .38)+math.min(dt,.1)*.32)%(2*math.pi)end
if ui.open and ui.slide and ui.slide<1 then
ui.slide=math.min(1,ui.slide+dt/.16)
if rt.view then rt.view.slide=ui.slide end
end
if ui.open and ui.filterSlide and ui.filterSlide<1 then
ui.filterSlide=math.min(1,ui.filterSlide+dt/.16)
if rt.view then rt.view.filterSlide=ui.filterSlide end
end
if rt.blocked then
if rt.canResume then
local keyboard=padInput.keyPressed()
if not keyboard then padInput.sample(false,rt.car,dt)end
if keyboard or padInput.open(dt)then
blockGame()
restart()
end
end
return
end
if w and rt.ready and(handleInput(dt)or(ui.open and ui.tab==5 and journal and journal.search and not journal.search.done))then
if ui.restart then
ui.restart=nil
if restart()then return end
end
rt.view=buildView()
if w.seq~=rt.savedSeq and not rt.noSave then save()end
end
if tick~=nil then
local prev=rt.tick
rt.tick=tick
errors.clock=tick
if prev and tick==prev then updateLabels(false)return end
if prev then dt=math.clamp((tick-prev)/1000,0,0.5)end
end
if w and rt.ready then advanceNotices(math.clamp(dt,0,.25))end
rt.elapsed+=math.clamp(dt,0,0.5)
local me=call("PLAYER::PLAYER_PED_ID","->h")
if not exists(me)then
rt.elapsed=0 services.waitFor(rt,log,"player unavailable")
if rt.ready then stop()end
return
end
if rt.ready and people and me==rt.me and not ui.open and not ui.talk then people.sampleTarget()end
if rt.elapsed<0.1 then updateLabels(false)return end
local delta=rt.elapsed
rt.elapsed=0
if dead(me)==true then
services.waitFor(rt,log,"player dead")
if w and rt.ready then
local i=(w.claim and w.claim.site)or(rt.scene and rt.scene.i)
local victor=people.defeat(me)
if rt.scene and rt.scene.battle and w.war and i==w.war.site then runSite(rt.scene,delta,true)end
if i and w.bases[i].owner~=CREW and not w.bases[i].vacantUntil then S.fail(w,i,"Job lost. Stand by.",victor)end
w.encounterAt=math.max(w.encounterAt,w.t+cfg.respawnQuiet)
w.event=nil
save()
stop()
end
return
end
local reason=services.interruption(vise,call)
if reason then
services.waitFor(rt,log,reason)
if rt.ready then stop()end
if not rt.early and reason=="screen faded out" then rt.early=true enableFilter(true)end
return
end
local x,y,z=pos(me)
if not z or x~=x or y~=y or z~=z or math.abs(x)+math.abs(y)<0.1 then services.waitFor(rt,log,"player position unavailable")return end
if not services.settled(rt,call,me,delta,cfg.startupSeconds,log)then return end
if not journal then journal=Journal.new(storage,log,true)return end
if not w then
loadCampaign((tick or 0)+math.floor(x*41+y*119))
return
end
if not people then
people=People(C,S,w,journal,rt,call,exists,dead,pos,hit,closest,modelRole,norm,cfg.leaveRange,NPC)
S.guard=personnel.bodyguard(C,S,w,rt,call,exists,dead,pos,NPC,people,notify,log,closest,Ambient)
save(true)
return
end
if rt.me and rt.me~=me then stop()end
rt.me,rt.x,rt.y,rt.z=me,x,y,z
rt.ready=true
rt.releaseBodies(false)
if vise.story then rt.testPopulation(w.t)end
rt.namedResident=people.namedResident
outside.prepare(rt,w.t)
if cfg.startupSeconds>0 and not rt.prepared then
enableFilter()
requestModels()
rt.prepared=true
return
end
local car=call("PED::GET_VEHICLE_PED_IS_USING","h,b->h",me,false)
rt.car=if exists(car)then car else nil
Incident.pace(w,rt,delta,cfg)
if S.guard then S.guard.tick(delta)end
map.bodyguard(w,rt.guard,pos)
if rt.driveCleanup then Incident.sweep(context(delta))end
if rt.ownershipCleanup then Ownership.sweep(context(delta))end
local cal=call("CLOCK::_GET_SECONDS_SINCE_BASE_YEAR","->i32")
local hour=call("CLOCK::GET_CLOCK_HOURS","->i32")
rt.noClock=type(cal)~="number"
local fighting=rt.scene and(rt.scene.battle or w.t<(rt.scene.combatUntil or 0))
if fighting then rt.calmAt=w.t+4 end
local liveRaid=w.war and rt.scene and rt.scene.i==w.war.site
if w.war and not liveRaid and not w.claim and distance(x,y,z,C.sites[w.war.site])<=cfg.spawnRange then
local nearestSite=nearest()
liveRaid=nearestSite==w.war.site and(not rt.scene or not rt.scene.battle)
end
local previousJob=w.job
local before=w.dogSent
S.update(w,delta,x,y,cal or false,fighting,hour and(hour>=21 or hour<5),liveRaid)
if not(outside.independent or(vise.story and not rt.asyncCandidates))and not rt.noClock then outside.reopen(w,S,rt,cal,cfg.leaveRange)end
if not rt.localNews then rt.localNews=content.localNews(S,w,rt,call)end
rt.localNews.sample(cal)
enableFilter()
local job=w.job
local now=vise.perf.now_ms
local t0=now and now()
local hadLead=rt.focus
requestModels()
local t1=now and now()
outside.update(w,rt,NPC,people.namedResident)
stream(delta)
if not w.event or w.event.field or w.event.approached then map.encounter(w,nil)end
local t2=now and now()
local scene=rt.scene
if job and not job.hunt and job.active and scene and scene.i==job.site and not rt.focus and scene.guest and scene.guest:pending_count()>0 then
scene.queuedAt=scene.queuedAt or t2
end
if ui.open and ui.tab==1 and not ui.tabs then
if w.job~=previousJob then ui.choice=0 ui.cancel=nil end
if w.dogSent~=before then
if w.dogSent%2==1 and before>0 then
ui.mail=math.min(Mail.rows(w),ui.mail+1)
elseif ui.mail==1 then
if ui.pane~="list" then ui.pane=nil end
ui.scroll=nil
end
elseif previousJob and not w.job and ui.pane=="actions" then ui.pane="list" end
end
local phase=rt.bootPhase or(if cfg.startupSeconds>0 then 1 else 3)
rt.bootPhase=math.min(phase+1,3)
if phase>=2 then people.scan(raised(rt.me,vise.perf.now_ms()))end
if rt.guard and(not rt.scene or(rt.scene.battle and rt.scene.owner~=CREW)or w.claim)then people.protect(rt.scene,engage)end
rt.ask=not ui.open and not ui.talk and people.hint()and cfg.intelKey
local t3=now and now()
updateLeader()
if rt.leadPin then
local pin=rt.leadPin
if rt.pin~=pin.site then rt.leadPin=nil
elseif not S.informed(w,pin.site)or w.bases[pin.site].head.uid~=pin.uid then
rt.pin=nil rt.leadPin=nil
end
end
local siteRequest=components.siteView.requestedSite(rt.gpsSite,ui,w,S,operations)
rt.gpsSite=nil
if siteRequest then
local ok,msg=map.siteGPS(w,siteRequest)
if ok then
if not w.options.sites then rt.pin=siteRequest rt.leadPin=nil end
ui.open=false ui.releasing=true
if w.options.alerts then notify("GPS requested",C.sites[siteRequest].label,4)end
else ui.routeWarning=msg end
end
local lead,tx,ty,tz=search.lead(w)
if phase>=3 or ui.open then map.update(w,rt.pin,rt.x,rt.y,lead,tx,ty,tz,not ui.open and padInput.down("DPAD_DOWN"))end
for index,owner in ipairs(C.rivals)do
local memorial,place=S.memorial(w,owner,nil,nil,true)
map.memorial(w,memorial,place,index)
end
local request=rt.gpsJob
rt.gpsJob=nil
if request and not(ui.open and ui.tab==1 and ui.mail==1 and not ui.tabs and ui.choice==0)then request=nil end
local routed,why=map.navigate(w,request)
if request then
if routed then
ui.open=false ui.releasing=true ui.cancel=nil rt.answerCard=nil
local _,kind=map.destination(w)
local p=C.sites[request.site]
if w.options.alerts then
notify("GPS requested",if kind=="Search" then "Search near "..request.hunt.label elseif kind=="Target" then S.displayName(request).."   /   Target"
else p.label..(if p.storefront then "   /   "..p.storefront else ""),4)
end
else
rt.answerCard={title="GPS",body=why or "Select the contract icon on the map.",untilTime=w.t+6}
end
end
rt.marks:tick()
local t4=now and now()
if rt.alertSeq~=w.seq and w.feed[1]then
local added=math.min(#w.feed,w.seq-rt.alertSeq)
rt.alertSeq=w.seq
for i=added,1,-1 do
local e=w.feed[i]
if not w.options.alerts and e.who~="Ledger" then continue end
if e.letter=="offer" then
local j=w.job
if not j or j.active then continue end
local pay="$"..j.fee.." base   /   Up to $"..(j.reward*#j.bonuses).." in bonuses"
notify("New message from "..cfg.broker,if j.hunt then j.name.."   /   "..j.hunt.label else j.rank.." "..S.displayName(j).."   /   "..C.sites[j.site].label,12,padInput.opener(),pay,j)
elseif e.letter=="reply" then
notify("New message from "..cfg.broker,e.text,6,padInput.opener())
elseif e.signal=="War" and w.war then
local site=w.war.site
local owner=w.bases[site].owner
notify(if owner==CREW then "Defend your turf" else "Turf war",C.sites[site].label,if owner==CREW then 15 else 8,nil,
C.groups[w.war.attacker].label.."  vs  "..C.groups[owner].label,nil,"War")
elseif e.signal=="Planned" and w.plan then
notify("Raid tip  /  "..e.who,C.groups[w.plan.attacker].label.." are moving on "..C.sites[w.plan.site].label,8,nil,nil,nil,"Planned")
else
notify(if e.who=="Vacant" then "Handoff" else e.who,e.text,6)
end
end
end
Notices.tick(vise,w,rt,ui,notify)
transfer()
if w.t>=rt.dirtyAt or(not rt.noSave and w.seq~=rt.savedSeq)then save(true)end
rt.view=buildView()
updateLabels(true)
if not rt.started then
rt.started=true
log("Free roam active / "..slot.." / "..journal.total.." people / "..padInput.opener())
end
if now then
local t5=now()
local arrival=job and not job.hunt and job.active and scene and scene.i==job.site and rt.focus and rt.focus~=hadLead
if arrival or(t5-t0>=6 and w.t>=(rt.profileAt or 0))then
rt.profileAt=w.t+3
local queue=if arrival and scene.queuedAt then string.format(" / queue to detection %.1f",t2-scene.queuedAt)else ""
log(string.format("World %s ms / models %.1f / scene %.1f / people %.1f / map %.1f / UI and save %.1f%s",
if arrival then "arrival" else "slow update",t1-t0,t2-t1,t3-t2,t4-t3,t5-t4,queue))
end
end
end

vise.on_tick(function(dt)
local now=vise.perf.now_ms
local t=now()
local ok,reason=pcall(update,dt)
local cost=now()-t
if cost>=20 and t>=(rt.hitchAfter or 0)then
rt.hitchAfter=t+1500
log(string.format("Slow tick %.1f ms / %s",cost,if not w then "load" elseif not rt.ready then "campaign" elseif rt.bootPhase==nil then "population" elseif rt.bootPhase==2 then "site" else "world"))
end
if not ok then
if rt.blocked then
if rt.canResume then log(reason)end
rt.canResume=nil
rt.blocked="Restart the game to resume. See vise.log for details."
return
end
log(reason)
local active=w~=nil and slot~=nil and rt.ready
rt.blocked="Restart the game to resume. See vise.log for details."
rt.ready=false ui.open=false ui.talk=nil
rt.stopped=pcall(stop)
if active and rt.stopped then
rt.canResume=true
rt.blocked="Press "..padInput.keyName.." or R3 + D-pad Down to restart from the last mod save."
end
end
end)
vise.ui.on_hud(function()
rt.hudSeen=rt.hudTime
if rt.hidden or(rt.hudTime and vise.perf.now_ms()-rt.hudTime>160)then return end
if rt.waiting then Display.draw(vise.ui,{toast={title="Perpetuity",body=rt.waiting}})
elseif rt.blocked then Display.draw(vise.ui,buildView())
elseif rt.ready and rt.view then Display.draw(vise.ui,rt.view,ui.angle)end
end)
vise.on_unload(function(reason)
if w and not rt.blocked and journal and(rt.extra or journal.dirty or journal.reportsDirty or w.news[1]~=rt.newsWritten)then save()end
if reason~="shutdown" and not rt.stopped then
stop()
end
end)
log("Loading 0.5.14. Waiting for free roam.")
end
return launch
end)()

if type(vise)~="table" then return{Systems,World,Settings,Start,Interface,Mail}end -- Luau CLI tests
Start(vise,World,Settings,Systems(World,Settings),Interface,require("world_nav"),require("npc_director"),require("ui_kit_input"),require("ui_kit_game"))
