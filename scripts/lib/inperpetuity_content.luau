
local Cases=(function()
return{
{name="Len Massey",life="He runs a temp agency and lends out his good shoes for interviews.",lie="I am told he hires men by the day and sells their signatures by the year."},
{name="Ramon Vidal",life="He delivers oxygen and can whistle through the gap in his new teeth.",lie="Several families still pay him to keep their late fathers breathing."},
{name="Ned Pritchard",life="When he fits frosted windows, he leaves a clear patch low down for the dog.",lie="The landlord says he priced the contents of each room for a third party."},
{name="Basil Etienne",life="He tends restaurant aquariums and takes the unpopular fish home.",lie="A number of very private lunches have come back to us on tape."},
{name="Morris Pike",life="In thirty years of engraving seals he has misspelled only his own name.",lie="Our client's late wife appears to have signed away his house on Tuesday."},
{name="Devon Rolle",life="Since the big storm he has repaired generators for the cost of parts.",lie="The generator he sold the shelter belonged to the shelter."},
{name="Corbin Hale",life="His tow truck has a little folding step for his wife.",lie="He gets paid twice for a stolen car, once by each of its owners."},
{name="Joel Hatcher",life="He drives the last bus and always waits for one particular old man.",lie="He sells passenger lists to the men his passengers came here to avoid."},
{name="Ernesto Gil",life="Widows trust him to mend an answering machine without losing a voice.",lie="Three of those voices have lately authorized substantial withdrawals."},
{name="Conrad Yuen",life="On every model railway he builds, his wife is waiting on the platform.",lie="A client found a working camera in a station clock the size of a pea."},
{name="Gordon Lake",life="He clears out estates and mails back every loose photograph.",lie="There is, however, the matter of his price for the negatives."},
{name="Marcel Henry",life="He restores desks and saves old love notes in a biscuit tin.",lie="A little of the client's correspondence went home in the same tin."},
{name="Howard Peale",life="He pours sidewalks and lets newlyweds spoil a small patch.",lie="A man who paid him to cover something has been paying him ever since."},
{name="Oscar Leal",life="At the grocery he doubles the bags for anyone going home on foot.",lie="He feeds seven households on one dead woman's benefits, for a fee."},
{name="Wilfred Moss",life="He sells burial insurance and keeps dog biscuits in his briefcase.",lie="My client was declared dead on his advice and takes exception to it."},
{name="Miles Darden",life="The softer the voice, the longer he lets a telephone survey run.",lie="He sold our answers and got a little extra for the pauses in between."},
{name="Victor Serrano",life="When a pupil passes the driving test, he bakes a cake with the score on it.",lie="The insurance company has paid him for the same accident six times."},
{name="Alvin March",life="He captions old films and puts in the names of the birds.",lie="He sold a confession which exists only in the captions."},
{name="Tobias Kline",life="In every family history he binds, he leaves a blank leaf for the next baby.",lie="He can supply a suitable grandfather for any contested will."},
{name="Felix Navarro",life="He films weddings and knows which grandmothers can still dance.",lie="The price of losing a particular angle has doubled since the wedding."},
{name="Noel Baptiste",life="On his glass-bottom boat he introduces a one-eyed grouper by name.",lie="The wreck he charges us to salvage appears only when he points at it."},
{name="Percy Trent",life="When he cleans up a recording, he leaves the singer's first breath in.",lie="The fourth voice on a very costly recording is supposed to be mine."},
{name="Graham Teel",life="On the night shift at the motel he crochets very small hats.",lie="For a modest sum he can put the same guest to bed in two cities."},
{name="Edwin Cole",life="He makes sound effects for radio plays with his wife's good cutlery.",lie="He supplied the footsteps on which an innocent man was convicted."},
{name="Benny Soto",life="At his film lab the grandparents get a free copy of every home movie.",lie="The client was promised one private afternoon and he has sold thousands."},
{name="Leonard Byrd",life="Before each baby arrives he irons the muslin in his portrait studio.",lie="I paid him twice to remove me from a picture taken before I was born."},
{name="Jules Mercer",life="He repairs bank tubes and carries a rubber mouse to test the bends.",lie="The bank paid him for a tube with two ends and we have located a third."},
{name="Quentin Green",life="He used to sort pears for his father and now he owns the orchard.",lie="What he leaves off the scales turns up under my ribs, ounce for ounce."},
{name="Rafael Paz",life="He tints windows and cuts a round peephole for the cat.",lie="I paid him for privacy and the man beyond the glass knows when I blink."},
{name="Ellis Gant",life="In forty years of tuning pianos he has never learned a whole song.",lie="He collects royalties on a tune my mother insists she never sang."},
{name="Bernard Bell",life="He hangs wallpaper and slips a penny with the year's date under each strip.",lie="He has been selling advance copies of things I am about to do."},
{name="Amir Saad",life="An old typesetter, he can tell his daughters apart by their handwriting.",lie="He set a price on my fear and sent the proofs to a competing firm."},
{name="Aaron Croft",life="He repairs game consoles and saves the stickers from the old cases.",lie="The customer bought a turn and has been billed for most of a lifetime."},
{name="Douglas Fenn",life="He makes dentures and signs each set where the tongue can find it.",lie="My insurer says a second mouth is making claims against my policy."},
{name="Stefan Ruiz",life="The nicest insults he gets at the refunds desk go up on his wall.",lie="He has contrived to make a cancellation count as a fresh order."},
{name="Caleb Warren",life="On his meal rounds he loosens the lids for people with stiff hands.",lie="He accepts a closed mouth as proof of delivery and sends more."},
{name="Isaac Moore",life="He builds cradles and sleeps beside each one to listen for a squeak.",lie="He charges me by the inch for a room that gets smaller while I sleep."},
{name="Dario Acosta",life="He tests well water and saves the blue sample jars for his wife's cuttings.",lie="He returned a contaminated sample to its original owner by force."},
{name="Terrence Shaw",life="He fills vending machines and tapes a spare dime under each coin return.",lie="He earns a second commission every time a bereaved man retaliates."},
{name="Dennis Lowe",life="When he fits hearing aids, he asks couples to whisper something indecent.",lie="He installed a listening device in a dependent still awaiting birth."},
{name="Lucien Jean",life="At his laundry he folds the sleeves as if the shirts were asleep.",lie="The client alleges theft of heat and can show me the exact square."},
{name="Owen Finch",life="He draws portraits at fairs and lets the sitter choose his chin.",lie="He sold me my own face three times, once as my father."},
{name="Hector Blas",life="He repairs cash registers and knows the make by the sound of the bell.",lie="I find he is entitled to one drop every time it rings."},
{name="Wesley Banks",life="In all his years painting lane lines he has never painted over a snail.",lie="His mileage claim now includes the floor of the Atlantic."},
{name="Raymond Abel",life="He services hospital elevators and keeps a stool for tired visitors.",lie="We paid him to relieve the pressure and he has installed another town."},
{name="Grant Carver",life="His singing pupils time his longest note by the traffic light.",lie="He sold the interval between two cries and left us with one long one."},
{name="Ira Cohen",life="He grinds spectacle lenses and still threads his father's needles.",lie="The man watching us paid him to remove his reflection and there it is."},
{name="Maurice Dean",life="After the show the lighting man stays to help the ushers stack chairs.",lie="He has sold the last second of darkness to both parties."},
{name="Tomas Prado",life="He teaches nervous fathers to fit infant seats in his battered old car.",lie="He billed us for three passengers and I can only hear the one."},
{name="Norman Voss",life="As head of training he takes each new employee to lunch on his first day.",lie="I regret that he tells them what became of their predecessors."},
}
end)()
local cliModule=require
local LocationBook=if type(vise)=="table" then require("inperpetuity_crew")else cliModule("./inperpetuity_crew")
local Districts,Tips,Venues=LocationBook.districts,LocationBook.tips,LocationBook.venues

local Hunts=(function()
local legacy=Districts or require("./districts")
local places=Venues or require("./venues")
local files=Cases or require("./cases")
local tips=Tips or require("./tips")
local looks={
"0x37E46824DE0001A9","0xFD8BE3600D59CC8B","0x58F87C69C353258B","0x69BE63292F881387",
"0xBE1A87B5EF38F084","0x96826311FB061B98","0x702D0B73C40FB133","0x667AC671EED6C152",
"0xC0234446BB032630","0xF383E91505DB5484","0xF39D3B1F29BBFC0D","0x8BC9CD70406E92B4",
"0x063E0E008CDC82EE","0x3B629271B16A085E","0xD8AB84D6E479A62A","0x5E71AA00C46D8770",
"0xE3A0F6A3A5986648"
}
local H={}
local rates={1,2.25,4,7,12}
local function snapshot(api)
if api.flow_refresh and not api.flow_refresh()then return end
local count=api.flow_active_count()
if type(count)~="number" or count%1~=0 or count<1 or count>4096 then return end
local chapters={}
for _,m in ipairs(api.list_missions())do
if m.category=="Story" and rates[m.chapter]and type(m.node)=="number" and m.node>0 then
chapters[m.node]=m.chapter
end
end
local latest=0
for i=0,count-1 do
local n=chapters[api.flow_active_node(i)]
if n then latest=math.max(latest,n)end
if latest==5 then break end
end
if latest>0 then return latest end
end
function H.chapter(api,w)
local previous=if rates[w.storyRate]then w.storyRate else 1
if api then
local ok,result=pcall(snapshot,api)
if ok and result then
w.storyRate=math.max(previous,result)
return w.storyRate
end
end
return previous
end
function H.quote(base,chapter)
local fee=math.min(25000,math.floor(base*(rates[chapter]or 1)/25+.5)*25)
return fee,math.floor(fee/50+.5)*25
end
function H.make(w,chapter,prior,storyApi)
w.searchSeed=w.searchSeed or w.rng
local seed=(w.searchSeed+math.floor((w.dogSent-1)/100)*104729)%2147483646+1
local function draw(n)
seed=(seed*48271)%2147483647
return seed%n+1
end
local order={}
for i=1,#places do
local k=draw(i)
order[i]=order[k]order[k]=i
end
local index=order[chapter]
local h=table.clone(places[index])
h.edition=2
h.tip,h.poi,h.area=nil,nil,nil
local story=files[chapter]
for _=1,chapter do draw(50)end
local team=if chapter==1 then 2 elseif chapter%5==0 then 4 else draw(3)+1
h.index,h.seed,h.found,h.guards=index,seed,false,team
local pool={"quiet","clean","cold","fast"}
local a=table.remove(pool,draw(#pool))
local b=table.remove(pool,draw(#pool))
if chapter==1 then a,b="quiet","clean"
elseif chapter%4==2 then b="study"
elseif chapter%4==3 then b="identify"
elseif chapter%4==0 then b="solo" end
local fee=math.floor((650+team*300+w.rep*10+draw(10)*25)/25)*25
local rate=if prior then prior.storyRate else H.chapter(storyApi,w)
local reward
fee,reward=H.quote(fee,rate)
w.serial+=1
local j={site=0,uid=w.serial,owner="Civilian",name=story.name,model=looks[(chapter*7+math.floor(w.searchSeed/97))%#looks+1],
fee=fee,reward=reward,storyRate=rate,rank=if team==4 then "Boss" elseif team==3 then "Captain" else "Member",
issued=w.t,active=false,chapter=chapter,bonuses={a,b},hunt=h,
flags={quiet=true,cold=true,clean=true,fast=true}}
if prior then
j.active=prior.active==true
j.fee,j.reward=prior.fee,prior.reward
j.bonuses=table.clone(prior.bonuses)
for k,key in ipairs(j.bonuses)do
if key=="public" then j.bonuses[k]="identify" end
end
end
for _,key in ipairs(j.bonuses)do j.flags[key]=true end
return j
end
local function venue(h)
return(if h.edition==2 then places else legacy)[h.index]
end
function H.valid(j)
local h=j.hunt
return type(h)=="table" and j.site==0 and j.owner=="Civilian" and files[j.chapter]and j.name==files[j.chapter].name
and venue(h)and venue(h).label==h.label and type(h.seed)=="number" and type(h.guards)=="number"
and type(h.radius)=="number" and type(h.x)=="number" and type(h.y)=="number" and type(h.z)=="number" and type(j.model)=="string"
end
function H.restoreRadius(j)
local h=type(j)=="table" and j.hunt
local v=type(h)=="table" and venue(h)
if v and v.label==h.label then
h.radius,h.limit=v.radius,v.limit
if not h.found then h.field=nil h.street=nil end
end
end
function H.archive(site)
if type(site)~="number" then return end
return if site>200 then places[site-200]else legacy[site-100]
end
local backgrounds={}
for _,p in ipairs(files)do backgrounds[p.name]=p.life end
function H.life(name)return backgrounds[name]end
local bearings={"east","northeast","north","northwest","west","southwest","south","southeast"}
function H.sector(h,x,y)
local dx,dy=x-h.x,y-h.y
local distance=math.sqrt(dx*dx+dy*dy)
if distance<18 then return "right by the pin" end
local bearing=bearings[math.floor(math.atan2(dy,dx)*4/math.pi+.5)%8+1]
local band=distance/h.radius
return bearing.." of the pin, "..(if band<.33 then "still close in" elseif band<.66 then "about halfway out" else "toward the edge")
end
H.reminder="Check John Dog's email for directions."
local function directions(h)
if h.field then return "Look "..h.field.."." end
if not h.seed then return nil end
local angle=(h.seed*.61803399%1)*6.283185
local limit=h.limit or 55
local r=limit*(.53+.38*(h.seed*.1732%1))
return "I'd start "..H.sector(h,h.x+r*math.cos(angle),h.y+r*math.sin(angle)).."."
end
function H.brief(h,chapter)
local p=files[chapter]
local num=({[2]="two",[3]="three",[4]="four"})[h.guards]
local clue=directions(h)
local route=if clue then clue:gsub("the pin",function()return h.label end)else h.label.."."
if h.street then route..=" The nearest road is "..h.street.."." end
local v=h.index and venue(h)
local tip=h.tip or(v and v.tip)or tips[h.index or table.find(legacy,h)]
local color=if tip then " "..tip else ""
return p.name..". "..route..color..(if num then " Count on "..num.." guards." else "").."  "..p.life.." "..p.lie
end
return H
end)()

local HuntParty=(function()
local security={
"0x4C526F3BBA2D8444",-- s_m_x_privatesecuritybodyguard_00  -- vise-validate: model-hash
"0x416BE529F9324D33",-- s_m_x_aa_privatesecurityhigh_00  -- vise-validate: model-hash
"0xB6652B39F971B7F6",-- s_m_x_di_privatesecurity_00  -- vise-validate: model-hash
"0x338C29CB996D7D58",-- s_m_x_aa_privatesecurityhighend_00  -- vise-validate: model-hash
"0xF63449A8E51DB6A3",-- s_m_m_aa_bouncerhigh_00  -- vise-validate: model-hash
"0x3B0B638338D40714",-- s_m_x_aa_bouncerlow_00  -- vise-validate: model-hash
"0x0CF7D6E42B585A9F",-- g_m_m_penthouse_security_00  -- vise-validate: model-hash
"0xAFC1AF61FA615800",-- g_m_m_penthouse_security_01  -- vise-validate: model-hash
}
local function appearances(j)
local choices={[0]="0x"..j.model:sub(3):upper()}
local seed=j.hunt.seed
local order={{1,2,3,4},{5,6},{7,8}}
for round=0,3 do
for i=0,2 do
local group=order[(seed+i)%3+1]
if round<#group then
local model=security[group[(math.floor(seed/7)+round)%#group+1]]
if model~=choices[0]then table.insert(choices,model)end
end
end
end
return choices
end
return function(C,NPC,rt,call,exists,dead,pos,walkable,log)
local H={}
local dir=NPC.Director.new({auto_cleanup_on_unload=false})
local visitor,request
local out,height,screenX,screenY=buffer.create(16),buffer.create(4),buffer.create(4),buffer.create(4)
local function owned(h,model)
if not h or h==rt.me or(rt.guard and h==rt.guard.h)or not exists(h)then return false end
local m=call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
return type(m)=="string" and m:upper()==model
end
local function check(g)
for k=#g.actors,1,-1 do
local a=g.actors[k]
if not owned(a.h,a.model)then
if a.h==g.lead then g.lead=nil end
table.remove(g.actors,k)
elseif a.slot==0 then
if not g.ended and dead(a.h)==true then g.ended=true end
elseif not a.loss and dead(a.h)==true then
a.loss=true
local hunt=g.hunt
hunt.losses=bit32.bor(hunt.losses or 0,bit32.lshift(1,a.slot-1))
rt.dirtyAt=math.min(rt.dirtyAt or math.huge,g.world.t)
end
end
end
local function nearby(x,y,z,r)
local list=rt.candidates and rt.candidates(x,y,z,r)
if list then return list end
buffer.fill(out,0,0)
local ok=call("PED::GET_CLOSEST_PED","v3,f32,b,b,buf,b,b,b,b->b",x,y,z,r,true,true,out,true,true,true,true)
if ok==true then
local h=buffer.readstring(out,0,16)
if exists(h)then return{h}end
end
if ok==false then return{}end
end
local function clear(p)
if call("PATH::IS_POINT_ON_ROAD","v3->b",p.x,p.y,p.z)~=false then return false,"road" end
local wet=call("WATER::GET_WATER_HEIGHT_NO_WAVES","v3,buf->b",p.x,p.y,p.z+.5,height)
if wet~=false and not(wet==true and buffer.readf32(height,0)<p.z-.1)then return false,"water" end
if exists(call("VEHICLE::GET_CLOSEST_VEHICLE","v3,f32,u64,i32->h",p.x,p.y,p.z,3,0,0))then return false,"vehicle" end
local around=nearby(p.x,p.y,p.z,3)
return around and#around==0,"occupied"
end
local function distance(a,b)
return(a.x-b.x)^2+(a.y-b.y)^2
end
local function probe(g,manual)
local q=g.hunt
local slot,lead=g.slot,g.anchor
local radius=math.clamp(q.radius or 100,30,250)
local limit=math.min(q.limit or 55,radius-6)
local outside=math.min(limit+36,radius*.55)
local origin=lead or q
local budget,why=5,nil
while budget>0 do
budget-=1
local n=g.probes
g.probes+=1
local u=(q.seed*.61803399+n*.381966+slot*.733)%1
local angle,r
local reach=limit
if lead then
reach=math.min(radius-5,math.max(limit,math.sqrt(distance(lead,q)))+12)
angle=g.angle+slot*6.283185/g.count+(u-.5)*.72+math.floor(n/2)*2.399963
r=4.5+u*5.5
else
angle=u*6.283185
local fraction=(q.seed*.1732+n*.694)%1
if g.indoor and outside>limit and n>=18 and n%3~=2 then
reach=outside
r=limit+(outside-limit)*fraction
elseif manual or n>=18 then r=3+(limit-4)*((n%5+u)/5)
else r=limit*(.53+.38*fraction)end
end
local x,y=origin.x+r*math.cos(angle),origin.y+r*math.sin(angle)
if not lead and reach>limit and n%3==0 and q.label=="Status Auto Imports" then
x,y=-571.8+6*math.cos(angle),1415+6*math.sin(angle)
end
local p,reason=walkable(x,y,q.z,nil,"huntGround",true)
if not lead and(reason=="interior" or reason=="covered" or(p and p.interior))then g.indoor=true end
if not p and(manual or n>=30)and budget==3 then
budget-=2
local alt=walkable(x,y,origin.z,nil,if n%2==0 then "mesh" else "auto")
if alt and not alt.interior then p,reason=walkable(alt.x,alt.y,q.z,nil,"huntGround",true)end
end
if not p or p.source~="huntGround" then why=reason or "ground" continue end
if(p.interior and type(p.interior)~="number")or(lead and p.interior~=lead.interior)then
why="interior" continue
end
if not(math.abs(p.z-q.z)<=12)or(lead and not(math.abs(p.z-lead.z)<1.8))then why="height" continue end
if distance(p,q)>reach^2
or(lead and distance(lead,p)>12^2)then why="bounds" continue end
local d=distance(rt,p)
if d<(if lead then 16^2 else 26^2)then why="player" continue end
local occupied=false
for _,a in ipairs(g.actors)do if distance(p,a.p)<3.6^2 then occupied=true break end end
if occupied then why="party" continue end
if d<65^2 and call("GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD","v3,buf,buf->b",p.x,p.y,p.z+1,screenX,screenY)
and(n<12 or d<36^2)then why="camera" continue end
local ok,blocked=clear(p)
if ok then return p end
why=blocked
end
if g.probes>=30 and g.world.t>=(g.collisionAt or 0)then
call("STREAMING::REQUEST_COLLISION_AT_COORD","v3->",q.x,q.y,q.z)
g.collisionAt=g.world.t+3
end
return nil,why
end
local function defer(g,reason)
g.tries+=1
g.nextTry=g.world.t+math.min(3,g.tries*.3)
if g.world.t>=(g.logAt or 0)then
log(string.format("Search deferred / %s / %s / %d probes / %s",g.hunt.label,
if g.slot==0 then "target" else "guard",g.probes,tostring(reason)))
g.logAt=g.world.t+20
end
if g.slot>0 and g.tries>=4 then
g.slot+=1 g.tries=0 g.probes=0
end
end
local function prepare(a)
local h,p=a.h,a.p
local preset=NPC.LOADOUTS and NPC.LOADOUTS.POLICE_OFFICER
if preset and NPC.give_loadout then pcall(NPC.give_loadout,h,preset)end
call("PED::SET_PED_COMBAT_ABILITY","h,i32->",h,2)
local aim=if a.slot==0 then 62 else 54
local old=call("PED::GET_PED_ACCURACY","h->i32",h)
if type(old)~="number" or old<aim then call("PED::SET_PED_ACCURACY","h,i32->",h,aim)end
for _,k in ipairs({7,8,65})do call("PED::SET_PED_COMBAT_ATTRIBUTES","h,i32,b->",h,k,k==7)end
call("PED::SET_PED_FLEE_ATTRIBUTES","h,i32,b->",h,0,false)
NPC.set_ambient_wander(h,{x=p.x,y=p.y,z=p.z,radius=2.2,min_length=1.2,time_between_walks=10})
end
local function sameDeck(g,p,x,y,z)
local floor=walkable(x,y,g.hunt.z,nil,"huntGround",true)
return floor and floor.source=="huntGround" and floor.interior==p.interior
and math.abs(floor.z-p.z)<=.6 and math.abs(floor.z-z)<=1.25
and(not g.anchor or math.abs(floor.z-g.anchor.z)<1.8)
end
local function send(g,p)
local slot=g.slot
g.retryLeft=nil
if slot>0 and g.tries>0 then
local extra=g.count+g.tries
g.looks[slot],g.looks[extra]=g.looks[extra],g.looks[slot]
end
local model=g.looks[slot]
local id=model:upper()
local r={p=p,before={},checkAt=g.world.t+.25}
request=r
for _,h in ipairs(nearby(p.x,p.y,p.z,9)or{})do r.before[h]=true end
local function candidates(x,y,z,range)
local result={}
for _,h in ipairs(nearby(x,y,z,range)or{})do
if not r.queued then r.before[h]=true
elseif not r.before[h]and owned(h,id)and call("PED::IS_PED_A_PLAYER","h->b",h)==false then
table.insert(result,h)
end
end
r.queued=true
return result
end
local facing=if slot==0 then g.angle else math.atan2(p.x-g.anchor.x,g.anchor.y-p.y)
dir:spawn_async({model=model,x=p.x,y=p.y,z=p.z,heading=facing,behavior="none",snap_ground=false,
async_candidates=candidates,search_radius=2.5,timeout_ms=3500},function(h,err)
if request~=r or visitor~=g then return end
if h then dir:untrack(h)end
request=nil
if not h or r.before[h]or not owned(h,id)or call("PED::IS_PED_A_PLAYER","h->b",h)~=false then
defer(g,err or "unverified actor")
return
end
local x,y,z=pos(h)
if not z or not((x-p.x)^2+(y-p.y)^2+(z-p.z)^2<3.5^2)then
defer(g,"outside arrival radius")
return
end
if g.ended then dir:delete(h)return end
if not sameDeck(g,p,x,y,z)or(p.interior and call("INTERIOR::GET_INTERIOR_FROM_ENTITY","h->i32",h)~=p.interior)then
dir:delete(h)
defer(g,"ground changed")
return
end
local a={h=h,slot=slot,kind=if slot==0 then "lead" else "guard",owner=g.job.owner,model=id,p=p}
table.insert(g.actors,a)
if slot==0 then
g.lead=h g.anchor={x=x,y=y,z=z,interior=p.interior}g.ended=dead(h)==true
if not g.closing then
log(string.format("Search target verified / %s / %.1f, %.1f, %.1f",g.hunt.label,x,y,z))
end
end
g.slot+=1 g.probes=0 g.tries=0
if not g.closing and dead(h)==false then prepare(a)end
end)
end
function H.clear()
local g=visitor
if not g then return end
g.closing=true
if not g.ended and not g.hunt.found then g.hunt.field=nil g.hunt.street=nil end
if request and request.queued then dir:tick(.3)end
visitor=nil request=nil
dir:cleanup("delete")
check(g)
for _,a in ipairs(g.actors)do
if dead(a.h)==true then rt.keepBody(dir,a.h)else dir:delete(a.h)end
end
end
local function start(w,j)
visitor={world=w,job=j,hunt=j.hunt,looks=appearances(j),actors={},slot=0,ready=false,probes=0,tries=0,nextTry=w.t,
count=math.clamp(j.hunt.guards or(if j.rank=="Boss" then 4 elseif j.rank=="Captain" then 3 else 2),2,4),
angle=(j.hunt.seed*.314159%1)*6.283185}
end
function H.retry(w,j)
if not w or not j or w.job~=j or not j.active or not j.hunt or not j.model then
return false,"No active contract."
end
local q=j.hunt
if visitor and(visitor.world~=w or visitor.job~=j or visitor.hunt~=q)then
return false,"The last search is still closing."
end
if visitor and(visitor.lead or visitor.anchor or visitor.ended or visitor.closing)then
return false,"The target is already here."
end
if request then return false,"The target is still loading." end
if not rt.x or distance(rt,q)>=(q.radius+135)^2 then return false,"Move closer to the search area." end
if rt.scene or rt.visit then return false,"Another encounter is active." end
if not visitor then start(w,j)end
visitor.nextTry=w.t
visitor.tries=0
visitor.retryLeft=12
if w.t>=(visitor.collisionAt or 0)then
call("STREAMING::REQUEST_COLLISION_AT_COORD","v3->",q.x,q.y,q.z)
visitor.collisionAt=w.t+3
end
local p=probe(visitor,true)
if not p then
return false,"Checking nearby ground and walking paths."
end
send(visitor,p)
if request then return true end
return false,"The target could not load. Try again."
end
function H.tick(w,j,dt)
if visitor and(visitor.job~=j or visitor.world~=w)then H.clear()end
if visitor then
check(visitor)
if visitor.anchor and not visitor.lead and not visitor.ended then H.clear()end
end
if visitor and visitor.ended then
if request then
if request.queued then dir:tick(dt)
else request=nil dir:cleanup("delete")end
end
return visitor
end
if not j or not j.active or not j.hunt or not j.model or j~=w.job then H.clear()return end
if not visitor then start(w,j)end
local g=visitor
if request then
local recheck=not request.queued and w.t>=request.checkAt
local p=request.p
if not request.queued and(distance(rt,p)<16^2 or(recheck and(not sameDeck(g,p,p.x,p.y,p.z)or not clear(p))))then
request=nil dir:cleanup("delete")defer(g,"post occupied")
else
if recheck then request.checkAt=w.t+.25 end
dir:tick(dt)
end
elseif not g.ended and w.t>=g.nextTry and not g.ready then
while g.slot>0 and g.slot<=g.count and bit32.btest(j.hunt.losses or 0,bit32.lshift(1,g.slot-1))do g.slot+=1 end
if g.slot>g.count then g.ready=true
else
local retry=g.retryLeft
local p,reason=probe(g,retry~=nil)
if p then send(g,p)dir:tick(dt)
elseif retry and retry>1 then g.retryLeft=retry-1
elseif retry or g.probes>=30 then g.retryLeft=nil defer(g,reason)end
end
end
if g.lead then return g end
end
return H
end
end)()

local Search=(function()
return function(S,rt,party,call,exists,dead,pos,hit,responsible,engage,spots,inCombat,sample)
local R={}
local current
function R.clear()
if rt.visit and rt.visit.hunt then rt.visit=nil end
current=nil
party.clear()
end
function R.near(w)
local j=current and current.ended and current.job or w.job
if not j or not j.active or not j.hunt then return false end
local h=j.hunt
return(h.x-rt.x)^2+(h.y-rt.y)^2<(h.radius+135)^2
end
local function actor(w,g,a)
if a.identity then return end
local j=g.job
local lead=a.h==g.lead
a.huntLead=lead
a.owner="Civilian"
a.street=true
a.post=if lead then "Contract target" else "Private security"
if lead then
a.identity=S.identity(w,a.owner,j.uid,true,nil,nil,j.name)
else
local key="guard"..a.slot
local id=j.hunt[key]
local p=S.identity(w,a.owner,id,true,a.p.x,a.p.y,j.hunt[key.."Name"])
j.hunt[key],j.hunt[key.."Name"]=p.uid,p.name
a.identity=p
end
end
local function hostile(a)
if dead(a.h)~=false or call("PED::IS_PED_INCAPACITATED","h->b",a.h)==true then return end
if not a.against or not inCombat(a.h)and(a.retry or 0)<=current.world.t then
a.against=nil
a.retry=current.world.t+1.25
engage(a,rt.me)
end
end
function R.tick(w,people,dt,open)
if current and current.untilTime and w.t>=current.untilTime then R.clear()return end
local j=current and current.ended and current.job or w.job
local g=party.tick(w,j,dt)
if g and current~=g then rt.witnesses={}end
current=g
rt.visit=g
if not g then return end
g.e=g.e or{site=0,owner="Civilian",person=j.uid,hunt=true}
local h=j.hunt
local x,y,z
if g.lead then x,y,z=pos(g.lead)end
if z then
g.center={x=x,y=y,z=z}
if h.found then h.lastX,h.lastY,h.lastZ=x,y,z
elseif not g.ended and not g.alert and(not g.reported or(x-g.reported.x)^2+(y-g.reported.y)^2>26^2)then
g.reported=g.center
h.field=S.hunts.sector(h,x,y)
h.street=rt.localNews and rt.localNews.road and rt.localNews.road(x,y,z)
rt.dirtyAt=w.t
end
end
if z and not g.reminded and not h.found and not g.ended and w.options.searchTips~=false
and(rt.x-h.x)^2+(rt.y-h.y)^2<=h.radius^2 then
g.reminded=true
S.say(w,"Contracts",if w.options.names==1 then "Turn on names to identify the target." else S.hunts.reminder)
end
g.scan=g.scan or 0
local sight,harm,assault=false,false,false
for _,a in ipairs(g.actors)do
actor(w,g,a)
local killed=dead(a.h)
local damage=hit(a.h,rt.me)or hit(a.h,rt.car)or(rt.guard and hit(a.h,rt.guard.h))
if damage or(killed and responsible(a.h))then
assault=true
if a.h~=g.lead then harm=true end
end
if not killed then
if inCombat(a.h)then g.alert=true end
if spots(a.h,17)then sight=true end
end
people.search(a,killed,damage,j)
end
local detected=g.alert or(assault and not g.ended)
if assault then g.alert=true end
if g.alert then
for _,a in ipairs(g.actors)do hostile(a)end
end
if g.ended and g.untilTime then return end
g.aware=math.clamp((g.aware or 0)+(if sight then dt else -dt*2),0,2)
g.seen=g.seen or g.aware>=.65 or detected
if assault and not j.hunt.found then j.flags.identify=false end
local contact=g.seen or assault or j.hunt.found or(z and(rt.x-x)^2+(rt.y-y)^2<=55^2)
if contact then
j.contactClock=true
S.contracts.contact(j,rt.guard~=nil)
if j.flags.clean and g.center and table.find(j.bonuses,"clean")and sample(g,g.lead)then harm=true end
local stars=call("PLAYER::GET_PLAYER_WANTED_LEVEL","h->i32",rt.me)
S.observe(w,0,g.seen,harm,stars and stars>0)
end
if dead(g.lead)==true then
g.ended=true
g.untilTime=w.t+25
if responsible(g.lead)then S.completeHunt(w,j)
else S.pass(w)S.say(w,"Contracts","Target lost. No fee.")end
rt.dirtyAt=w.t
elseif j.hunt.found then
S.contracts.survey(w,g,j,rt,g.lead,call,pos,open)
end
end
function R.retry(w)
if not w.job or not w.job.active or not w.job.hunt or not R.near(w)then
return false,"Get closer to the search area first."
end
if rt.scene or(rt.visit and not rt.visit.hunt)or w.claim then
return false,"Leave the operation before retrying."
end
return party.retry(w,w.job)
end
function R.lead(w)
local g=current
if not g or g.job~=w.job or g.ended or not g.center or not exists(g.lead)or dead(g.lead)~=false then return end
local p=g.center
return g.lead,p.x,p.y,p.z
end
function R.identify(w,t,people)
local j=w.job
if not j or not j.hunt or j.hunt.found or j.uid~=t.uid or not t.job
or not t.x or not t.y or t.x<=0 or t.x>=1 or t.y<=0 or t.y>=1 or R.lead(w)~=t.h then return end
j.hunt.found=true
j.hunt.lastX,j.hunt.lastY,j.hunt.lastZ=t.wx,t.wy,t.wz
people.sight(t.h,t.wx,t.wy,t.wz)
rt.dirtyAt=w.t
S.say(w,"Contracts",j.name.." identified. Target marked.")
end
return R
end
end)()

local Assault=(function()
local raid={}
function raid.discover(w,s,rt,call,exists,dead,pos,closest,ownerOf,register,radius,crew)
if w.t<(s.sweepAt or 0)then return end
s.sweepAt=w.t+.38
local c=s.center
local n=s.search or 0
s.search=n+1
local rad=if n%3==0 then 0 elseif n%3==1 then 19 else math.min(37,radius-10)
local x,y,z=c.x+math.cos(n*2.4)*rad,c.y+math.sin(n*2.4)*rad,c.z
if n%4==0 and(rt.x-c.x)^2+(rt.y-c.y)^2<radius^2 then x,y,z=rt.x,rt.y,rt.z end
local checked={}
local function member(h)
if not h or checked[h]or h==rt.me or s.roster[h]or(rt.guard and rt.guard.h==h)
or(rt.outside and rt.outside[h])or not exists(h)or dead(h)~=false then return end
checked[h]=true
local u,v,q=pos(h)
if not q or(u-c.x)^2+(v-c.y)^2>radius^2 or math.abs(q-c.z)>12 then return end
if call("PED::IS_PED_HUMAN","h->b",h)~=true or call("PED::_IS_PED_A_COP","h->b",h)~=false
or call("PED::IS_PED_A_PLAYER","h->b",h)~=false or call("PED::IS_PED_INCAPACITATED","h->b",h)~=false
or call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=false then return end
local id=call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
if type(id)~="string" or id=="" then return end
local owner=ownerOf(h,id:upper())
if owner~=s.owner then
if crew and s.owner==crew and owner then
s.flank=s.flank or{}
if#s.flank<8 then table.insert(s.flank,h)end
end
return
end
register(s,h,s.owner,"guard",true,true)
end
local capacity,attack=0,{}
for _,p in ipairs(rt.actors)do
if p.down then continue end
if p.role~="raider" then capacity+=1
elseif not p.prone then table.insert(attack,p.h)end
end
local function sweep(u,v,q,flank)
if not q or capacity>=18 or#rt.actors>=48 then return end
local nearby=rt.candidates and rt.candidates(u,v,q,16)
if not nearby or#nearby==0 then
if not closest then return end
if flank then u+=6*math.cos(n*2.4)v+=6*math.sin(n*2.4)end
nearby={closest(u,v,q,16,true)}
end
for i=1,math.min(#nearby,8)do
if capacity>=18 or#rt.actors>=48 then break end
local before=#rt.actors
member(nearby[(n*7+i-1)%#nearby+1])
capacity+=#rt.actors-before
end
end
if#attack>0 then
local h=attack[n%#attack+1]
if exists(h)then
local u,v,q=pos(h)
sweep(u,v,q,true)
end
end
sweep(x,y,z,false)
end

function raid.advance(w,s,rt,call,pos,engage)
if w.t<(s.assaultAt or 0)then return end
s.assaultAt=w.t+.44
local attack,defend={},{}
for _,p in ipairs(rt.actors)do
if p.down or p.prone or p.killed or s.roster[p.h]~=p or p.h==rt.me or(rt.guard and p.h==rt.guard.h)then continue end
if p.role=="raider" then
if p.owner==s.owner or(s.battle and p.owner~=s.battle)then continue end
elseif p.owner~=s.owner then continue end
local model=call("ENTITY::GET_ENTITY_MODEL","h->u64",p.h)
if type(model)~="string" or model=="" then continue end
p.raidModel=p.raidModel or p.model or model:upper()
if model:upper()~=p.raidModel:upper()then continue end
local x,y,z=pos(p.h)
if z then
table.insert(if p.role=="raider" then attack else defend,{p=p,x=x,y=y,z=z,load=0})
end
end
if#defend==0 or(#attack==0 and not(s.intruders and next(s.intruders)))then return end
local function sight(h,row)
return call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",h,row.p.h,true,false)
end
local function order(row,opposition,push)
local p=row.p
local best,score,dist=nil,math.huge,0
local alt,second,range=nil,math.huge,0
for _,other in ipairs(opposition)do
local gap=math.sqrt((row.x-other.x)^2+(row.y-other.y)^2+(row.z-other.z)^2)
local close=gap<=12
local weight=gap+(if close then math.min(2,other.load*.7)-9 else other.load*8)
if p.objective==other.p.h then weight-=if close then 1 else 4 end
if weight<score then
alt,second,range=best,score,dist
best,score,dist=other,weight,gap
elseif weight<second then alt,second,range=other,weight,gap end
end
local clear=sight(p.h,best)
if clear==false and alt and range<=math.max(16,dist+7)and sight(p.h,alt)==true then
best,dist,clear=alt,range,true
end
best.load+=1
local foe=best.p.h
if p.objective~=foe then
p.objective=foe p.closeAt=nil p.pushAfter=nil p.progressAt=w.t p.gap=dist
p.against=nil p.nextTask=nil
end
if p.against==foe and call("PED::IS_PED_SHOOTING","h->b",p.h)==true then
local current=not p.station and call("PED::GET_CURRENT_TARGET_FOR_PED","h->h",p.h)
if not current or current==foe then p.progressAt=w.t p.gap=dist return end
end
if dist<=p.gap-2 then p.progressAt=w.t p.gap=dist end
local pressing=push and(clear==false and dist>4 or dist>16 and w.t-p.progressAt>3.8)
if p.closeAt and w.t<p.closeAt and dist>4 and(clear==false or dist>13)then return end
if pressing and not p.closeAt and w.t>=(p.pushAfter or 0)then
p.closeAt=w.t+4.5 p.pushAfter=w.t+6
p.against=nil p.nextTask=nil
call("TASK::TASK_GO_TO_ENTITY","h,h,i32,f32,f32->",p.h,foe,4500,if dist<=7 then 2 else 5,2)
return
end
if p.closeAt then p.closeAt=nil p.progressAt=w.t end
if p.against==foe then
if w.t<(p.retryCombat or 0)then return end
if w.t-p.progressAt<2.5 and call("PED::IS_PED_IN_COMBAT","h,h->b",p.h,foe)==true then return end
p.against=nil p.nextTask=nil
end
engage(p,foe)
p.retryCombat=w.t+2.5
end
for _,row in ipairs(attack)do order(row,defend,true)end
if s.battle and s.intruders then
for h,p in pairs(s.intruders)do
if s.roster[h]or w.t>p.untilTime or h==rt.me or(rt.guard and h==rt.guard.h)or(rt.outside and rt.outside[h])
or not p.victim
or call("ENTITY::DOES_ENTITY_EXIST","h->b",h)~=true
or call("ENTITY::IS_ENTITY_DEAD","h->b",h)~=false
or call("PED::IS_PED_INCAPACITATED","h->b",h)~=false
or call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=false then continue end
local id=call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
if type(id)~="string" or id:upper()~=p.model then continue end
local x,y,z=pos(h)
if not z then continue end
local enemy={p=p,x=x,y=y,z=z,load=0}
local closest,best,alt,second=nil,math.huge,nil,math.huge
for _,row in ipairs(defend)do
if row.taken or row.p.owner==p.owner then continue end
local d=(row.x-x)^2+(row.y-y)^2+(row.z-z)^2
if d>38^2 then continue end
if row.p.h==p.victim then d-=2000 elseif row.p.objective==h then d-=100 end
if d<best then alt,second=closest,best closest,best=row,d
elseif d<second then alt,second=row,d end
end
if closest and sight(closest.p.h,enemy)~=true then
closest=if alt and sight(alt.p.h,enemy)==true then alt else nil
end
if closest then
closest.taken=true
order(closest,{enemy},false)
end
end
end
if#attack>0 then
for _,row in ipairs(defend)do if not row.taken then order(row,attack,false)end end
end
end
return raid
end)()

local Optics=(function()
local binoculars=0x9B1C613C
local empty=string.rep("\0",16)
local function yes(value)
return value==true or value==1
end
local function validFov(value)
return type(value)=="number" and value>=1 and value<180
end
local base=150*math.tan(math.rad(12))
return function(call)
local item=buffer.create(16)
local previous,equipped
local actor,sampled,raised,reach,fov
return function(me,now)
if type(me)~="string" or#me~=16 or me==empty then actor=nil return false end
if actor==me and now>=sampled and now-sampled<(if equipped then 40 else 75)then return raised,reach,fov end
actor,sampled,raised,reach,fov=me,now,false,nil,nil
buffer.fill(item,0,0)
if not yes(call("WEAPON::GET_CURRENT_PED_WEAPON","h,buf,i32,b->b",me,item,0,false))then return false end
local hash=buffer.readu32(item,0)
if hash~=previous then
local group=hash==binoculars or(hash~=0 and call("WEAPON::_IS_WEAPON_BINOCULARS","u32->b",hash))
previous=if group~=nil then hash else nil
equipped=yes(group)
end
if not equipped then return false end
fov=call("CAMERA::GET_FINAL_RENDERED_CAM_FOV","->f32")
if not validFov(fov)then fov=call("CAMERA::GET_GAMEPLAY_CAM_FOV","->f32")end
if not validFov(fov)then fov=nil end
raised=(fov and fov<35)or yes(call("CAMERA::IS_FIRST_PERSON_AIM_CAM_ACTIVE","->b"))
or yes(call("CAMERA::IS_AIM_CAM_ACTIVE","->b"))
if raised then reach=if fov then math.clamp(math.floor(base/math.tan(math.rad(fov/2))+.5),150,300)else 150 end
return raised,reach,fov
end
end
end)()

local Sight=(function()
return function(call,rt,closest,exists,dead,pos,game,log)
local entries,turn,side={},0,0
local nextLog,checked,visible,clear=0,0,0,0
local function eligible(x,y,z)
local u,v=game.world_to_screen(x,y,z+.65)
if not u or not v then return false end
return((u-.5)/.335)^2+((v-.5)/.36)^2<=1
end
local function valid(x,y,z,pitch,yaw)
return type(x)=="number" and type(y)=="number" and type(z)=="number" and type(pitch)=="number"
and type(yaw)=="number" and(x-rt.x)^2+(y-rt.y)^2+(z-rt.z)^2<15^2
and math.abs(pitch)<=180 and math.abs(yaw)<=720
end
local function look(people,now,reach,fov,leader,onlyLeader)
if not now then
table.clear(entries)
turn,side,nextLog,checked,visible,clear=0,0,0,0,0,0
return
end
local x,y,z=call("CAMERA::GET_FINAL_RENDERED_CAM_COORD","->v3")
local pitch,_,yaw=call("CAMERA::GET_FINAL_RENDERED_CAM_ROT","i32->v3",2)
if not valid(x,y,z,pitch,yaw)then
x,y,z=call("CAMERA::GET_GAMEPLAY_CAM_COORD","->v3")
pitch,_,yaw=call("CAMERA::GET_GAMEPLAY_CAM_ROT","i32->v3",2)
if not valid(x,y,z,pitch,yaw)then table.clear(entries)return end
end
local a,b=pitch,yaw
if math.abs(a)>math.pi or math.abs(b)>2*math.pi+.01 then a,b=math.rad(a),math.rad(b)end
local function errorAt(p,q)
local r=36*math.cos(p)
local sx,sy=game.world_to_screen(x-r*math.sin(q),y+r*math.cos(q),z+36*math.sin(p))
return if sx and sy then(sx-.5)^2+(sy-.5)^2 else math.huge
end
local err=errorAt(a,b)
if err>.035^2 then
local function check(p,q)
local e=errorAt(p,q)
if e<err then a,b,err=p,q,e end
end
check(a,-b)
if err>.035^2 and math.abs(yaw)<=2*math.pi+.01 then
check(math.rad(pitch),math.rad(yaw))
check(math.rad(pitch),-math.rad(yaw))
end
end
local u,v,d=-math.sin(b)*math.cos(a),math.cos(b)*math.cos(a),math.sin(a)
local rightX,rightY=math.cos(b),math.sin(b)
local seen,n={},0
local function consider(h)
if not h or h==rt.me or seen[h]or n>=18 then return end
n+=1 seen[h]=true
if not exists(h)or not people.subject(h)then entries[h]=nil return end
checked+=1
local px,py,pz=pos(h)
if not pz or not people.closeEnough(px,py,pz)or not eligible(px,py,pz)
or call("ENTITY::IS_ENTITY_ON_SCREEN","h->b",h)~=true or dead(h)~=false then
entries[h]=nil return
end
visible+=1
if call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",rt.me,h,true,false)~=true then
entries[h]=nil return
end
clear+=1
local e=entries[h]
if not e or now<e.since or now-e.last>.26 then
entries[h]={since=now,last=now}
else
e.last=now
if now-e.since>=.65 then people.sight(h,px,py,pz)end
end
end
if leader then consider(leader.h)end
if onlyLeader then
for h in pairs(entries)do if not leader or leader.h~=h then entries[h]=nil end end
return
end
for h in pairs(entries)do
if n>=10 and not seen[h]then entries[h]=nil else consider(h)end
end
consider(people.opticalTarget)
local rows=rt.actors or{}
local party=rt.visit and rt.visit.actors or{}
local count=#rows+#party+(if rt.guard then 1 else 0)
for k=1,math.min(count,2)do
local i=(side*2+k-1)%count+1
local actor=if i<=#rows then rows[i]else party[i-#rows]or rt.guard
if actor and not actor.down then consider(actor.h)end
end
reach=reach or 150
local steps=math.ceil((reach+4)/24)
local gap=reach/steps
local function probe(depth,off)
if n>=18 then return end
local cx,cy,cz=x+depth*u+off*rightX,y+depth*v+off*rightY,z+depth*d
local rows=rt.candidates and rt.candidates(cx,cy,cz,16)
if rows and#rows>0 then
for _,h in ipairs(rows)do if n>=18 then break end consider(h)end
elseif off~=0 then
consider(closest(cx,cy,cz,16,false))
else
local r=math.min(5,depth*.08)
consider(closest(cx+r*rightX,cy+r*rightY,cz,16,true))
consider(closest(cx-r*rightX,cy-r*rightY,cz,16,false))
end
end
for _=1,if reach>200 then 3 else 2 do
probe((turn%steps+.5)*gap,0)
turn+=1
end
local depth=(2.5+side%(steps-2))*gap
local off=math.min(28,depth*math.tan(math.rad(math.min(fov or 24,35)/2))*.88)
if off>6 then probe(depth,off)probe(depth,-off)end
side+=1
if log and now>=nextLog then
log(string.format("Binoculars / FOV %.1f / %d m / probes %d / in view %d / clear %d",
fov or 0,reach,checked,visible,clear))
nextLog=now+(if nextLog==0 then 1.5 else 8)
checked,visible,clear=0,0,0
end
end
return look
end
end)()

local Inbox=(function()
return function(v,portrait,rect,dot,line,label,paragraph,face,width,rail,listRow,
white,body,muted,ink,panel,tile,rule,blue,accent,mint,gold,red,scale,drawContact)
local sub,em=face(20),face(22,true)
local pane=v.pane
local function button(x,w,name,on,destructive)
if not name then return end
local cancel=destructive and name~="NO"
rect(x,707,w,59,if on then(if cancel then{.74,.16,.16}else blue)else tile,20)
label(name,x+7,724,w-14,if on then white elseif cancel then red elseif destructive then body else accent,face(24,true),.5)
end
label("Inbox",49,137,253,white,face(32,true))
if v.row then label((v.first+v.selected-1).." of "..v.total,290,145,163,muted,sub,1)end
local reader=face(21)
local q=v.scroll
if v.answer then
label(v.answer.title,51,602,402,gold,em)
paragraph(v.answer.body,51,637,412,body,sub,24,4)
else
label(v.nextJob or v.record,51,605,412,body,em)
paragraph(v.jobHint or "Newest contracts first",51,645,410,muted,sub,24,3)
end
line(51,584,453,584,rule)
drawContact()
label(v.broker,606,129,302,white,face(28,true))
label(v.subject or "No active contract",607,166,578,muted,sub)
if v.opening then
line(525,206,1390,206,rule)
if pane=="text" then rect(505,222,4,289,accent,2)end
local pen,signature=body,accent
sub=reader
local capacity,leading=10,25
q.capacity=capacity
if q.scale~=scale or q.font~=sub or q.text~=v.opening[1]or q.closed~=v.closing or q.aside~=v.aside or q.enclosure~=v.enclosure then
q.enclosure=v.enclosure
q.aside=v.aside
q.scale=scale q.font=sub q.text=v.opening[1]q.closed=v.closing
local rows={}
local function push(s,c,align,space)
table.insert(rows,{s,c,align,space=space})
end
local function passage(text,c,align,brief)
local part=""
for gap,word in text:gmatch("(%s*)(%S+)")do
local t=if part=="" then word else part..gap..word
local split=gap:find("\n",1,true)or(brief and gap:find("  ",1,true))
if part~="" and(split or width(t,sub)>827)then
push(part,c,align,split and not align)
part=word
else part=t end
end
if part~="" then push(part,c,align,true)end
end
local function letter(p)
for i=1,3 do passage(p[i],pen)end
if p==v.opening and v.aside then passage(v.aside,pen)end
passage(p[4],signature,if p.outgoing then 1 else nil)
if p==v.opening and v.enclosure then passage(v.enclosure,pen,nil,true)end
end
letter(v.opening)
if v.closing then
push("",rule)
push("Completion",signature,nil,true)
letter(v.closing)
end
local breaks,peak=0,1
for i=1,#rows-1 do
if rows[i].space then breaks+=1 end
if i>=capacity and rows[i-capacity+1].space then breaks-=1 end
peak=math.max(peak,breaks)
end
q.gap=math.min(11,math.floor((290-leading*capacity)/peak))
q.rows=rows q.last=math.max(0,#rows-capacity)
q.at=math.clamp(q.at,0,q.last)
end
local y=221
for i=q.at+1,math.min(#q.rows,q.at+capacity)do
local row=q.rows[i]
if row[2]==rule then line(526,y+12,1362,y+12,rule)
else label(row[1],526,y,830,row[2],sub,if row[3]then 1 else nil)end
y+=leading+(if row.space then q.gap else 0)
end
rail(1389,224,283,capacity,q.at+1,#q.rows)
if q.last>0 then
label((q.at+1).." - "..math.min(#q.rows,q.at+capacity).." of "..#q.rows,1204,166,183,if pane=="text" then accent else muted,face(18),1)
end
local j=v.contract
if j then
rect(515,525,882,167,panel,18)
label(j.name,535,538,539,white,face(26,true))
label("Base fee   "..j.base,1084,542,291,body,face(20),1)
label(j.site,535,574,510,body,em)
label(j.group.."     "..j.distance,1047,575,326,muted,face(20),1)
line(535,609,1376,609,rule)
for i,s in ipairs(j.extras)do
local f=if width(s,face(20))>414 then face(18)else face(20)
label(s,if i==1 then 535 else 959,620,418,if s:sub(1,4)=="Lost" then red elseif s:sub(1,7)=="Pending" then gold else mint,f)
end
if j.memory then paragraph(j.memory,50,716,404,body,face(18),21,3)end
if j.tier then
label("Target intel",535,655,137,gold,face(20,true))
label((j.tier+1).."x health, improved aim, protection and stamina",677,655,699,body,face(20))
end
label(if v.primary then "Available" else "Earned",526,725,124,muted,em)
label(j.total,655,718,221,mint,face(32,true))
elseif v.place then
line(526,526,1390,526,rule)
label(v.row.name,526,551,856,white,face(28,true))
label(v.place,526,594,856,body,face(23))
if v.amount then
label((if v.row.hunt then "Paid" elseif v.street then "Street" else "Base").."   /   $"..v.amount.." earned   /   "..v.count.." of 2 bonuses",526,638,855,mint,face(23))
end
end
if v.primary then
if v.retrySpawn then
button(802,165,v.primary,pane=="actions" and v.choice==0)
button(979,169,"Retry spawn",pane=="actions" and v.choice==1)
button(1160,237,v.secondary,pane=="actions" and v.choice==2,true)
else
button(922,214,v.primary,pane=="actions" and v.choice==0)
button(1150,247,v.secondary,pane=="actions" and v.choice==1,true)
end
elseif v.assessment or(v.pending and not j)then
local x=if j then 855 else 526
paragraph(v.assessment or v.pending,x,709,1392-x,if v.pending then gold else muted,face(20),23,3)
end
else
paragraph(v.empty,528,237,823,body,face(23),32,4)
end
for i,r in ipairs(v.inbox)do
local y=188+(i-1)*78
listRow(i,v.selected,y,425,74,pane~="list")
local live=r.status=="Offer" or r.status=="Active"
if live then dot(57,y+22,5,if i==v.selected and pane=="list" then white elseif r.status=="Offer" then accent else mint)end
label(r.name,73,y+9,if live then 272 else 364,white,em)
if live then label(r.status,351,y+10,94,if r.status=="Offer" then accent else mint,face(20,true),1)end
label(r.num,73,y+41,39,muted,face(18,true))
label(r.place or r.status,115,y+39,334,if live then body else muted,face(20))
end
rail(476,192,378,#v.inbox,v.first,v.total)
end
end)()

local Navigation=(function()
return function(v,tabs,rect,dot,line,label,face,ink,muted,white,blue,accent,rail,order)
local function symbol(i,x,y,c,bg)
local function stroke(a,b,d,e)line(x+a,y+b,x+d,y+e,c,2.2)end
local function box(a,b,w,h,r)
rect(x+a,y+b,w,h,c,r)
rect(x+a+2,y+b+2,w-4,h-4,bg,math.max(1,r-2))
end
local function person(a,b)
dot(x+a,y+b-5,4.6,c)
rect(x+a-8,y+b+1,16,9,c,5)
rect(x+a-8,y+b+6,16,4,c,2)
end
if i==1 then
box(-15,-10,30,21,4)stroke(-13,-7,0,2)stroke(0,2,13,-7)
elseif i==3 then
person(7,-1)dot(x-5,y-4,7,bg)rect(x-15,y,20,13,bg,6)person(-5,1)
elseif i==4 then
for k=-1,1 do
local a,b=k*9-4.5,k==0 and -12 or -8
stroke(a,b,a,b+20)stroke(a,b,a+9,-20-b)stroke(a,b+20,a+9,-b)
end
stroke(13.5,-12,13.5,8)
elseif i==5 then
box(-11,-13,22,27,5)dot(x,y-4,3.6,c)rect(x-6,y+1,12,7,c,3)
for k=-1,1 do stroke(-14,k*7,-8,k*7)end
elseif i==6 then
box(-13,-11,26,23,3)rect(x-9,y-7,9,8,c,1)
stroke(3,-6,9,-6)stroke(3,-1,9,-1)stroke(-9,6,9,6)
else
for k=-1,1 do
local a=k*6
stroke(-13,k*9,13,k*9)
dot(x+a,y+k*9,4.5,c)dot(x+a,y+k*9,2,bg)
end
end
end
local x=266
local widths={[1]=150,[3]=124,[4]=122,[5]=128,[6]=116,[7]=137}
local function center(index)
local at=266
for _,i in ipairs(order)do
if i==index then break end
at+=widths[i]+4
end
return at+widths[index]*.5
end
local old=v.previous or v.tab
local p=if v.previous then(1-(v.slide or 1))^3 else 0
local w=widths[v.tab]+(widths[old]-widths[v.tab])*p
local cx=center(v.tab)+(center(old)-center(v.tab))*p
local fill=if v.tabs then blue else{.105,.195,.31}
rect(cx-w/2,13,w,80,fill,20)
for _,i in ipairs(order)do
local title=tabs[i]
local selected=i==v.tab
local c=if selected then(if v.tabs then white else accent)else muted
symbol(i,center(i),38,c,if selected then fill else ink)
label(title,x,60,widths[i],c,face(20,true),.5)
x+=widths[i]+4
end
end
end)()

local Brand=(function()
local paths={}
local function stroke(p)
local x,y,w=p[1],p[2],p[3]
for j=4,#p,5 do
local cx,cy,u,z,k=p[j],p[j+1],p[j+2],p[j+3],p[j+4]
local px,py=x,y
for i=1,4 do
local t=i*.25
local s=1-t
local a,b=s*s*x+2*t*s*cx+t*t*u,s*s*y+2*t*s*cy+t*t*z
table.insert(paths,{px,py,a,b,w*s+k*t})
px,py=a,b
end
x,y,w=u,z,k
end
end
stroke{16,51,2,17,31,49,27,3,71,25,61,43,5,53,56,31,55,2}
stroke{46,33,4,37,44,25,76,6,22,82,20,80,1}
local function e(x,y)
stroke{x-3,y-1,2,x+14,y-7,x+14,y-16,3,x+13,y-21,x+5,y-13,4,x-6,y+4,x+9,y,3,x+13,y-1,x+19,y-9,2}
end
e(44,68)
stroke{63,59,2,71,45,66,47,3,61,52,75,50,3,63,72,79,57,3}
stroke{85,45,4,75,65,70,81,5,68,85,66,85,1}
stroke{78,58,2,93,36,94,48,4,94,58,82,63,4,90,65,98,56,2}
e(98,62)
local function cross(x,y)
stroke{x-2,y-7,2,x+11,y-30,x+12,y-29,4,x-13,y+18,x+8,y-1,4,x+11,y-4,x+13,y-7,2}
stroke{x-4,y-18,2,x+2,y-19,x+19,y-21,2}
end
cross(117,60)
stroke{131,42,4,116,73,137,49,4,140,44,142,41,4,130,69,149,48,3}
stroke{153,39,4,139,68,161,46,3}
stroke{156,33,4,157,32,158,30,4}
cross(162,55)
stroke{176,36,4,162,68,184,43,4,187,39,189,35,4,174,70,165,72,5,155,72,169,60,2,187,48,200,38,2}
stroke{42,79,1,89,63,161,62,4,113,62,63,75,1}
local rust,amber,peach,shade={.83,.28,.14},{.99,.54,.18},{1,.78,.38},{.12,.083,.073}
local function palm(line,x,y,size,c)
local function mark(a,b,u,v,w)
line(x+a*size,y+b*size,x+u*size,y+v*size,c,size*w)
end
mark(0,0,-6,26,3)mark(-6,25,-9,56,4)
for _,p in ipairs({{-12,-14,-25,-5},{-16,-5,-24,12},{-12,6,-12,19},{5,-17,18,-13},{12,-8,23,4},{10,4,14,18},{1,-10,-4,-20}})do
mark(0,0,p[1]*.7,p[2]*.75,4)
mark(p[1]*.7,p[2]*.75,p[1],p[2],3)
mark(p[1],p[2],p[3],p[4],1.6)
end
end
return function(rect,dot,line,night,white)
dot(100,54,47,rust)
for i=0,5 do
local y=48+i*8
local dx=math.sqrt(47^2-(y-54)^2)
rect(100-dx-1,y,2*dx+2,2+i*.6,night)
end
rect(45,89,110,16,night)
rect(64,79,72,2,amber)
rect(77,85,42,1.5,peach)
palm(line,79,26,.92,night)
palm(line,122,32,.57,night)
for _,p in ipairs(paths)do line(p[1]+6,p[2]+2,p[3]+6,p[4]+2,shade,p[5]+2.5)end
for _,p in ipairs(paths)do line(p[1]+5,p[2],p[3]+5,p[4],white,p[5])end
end
end)()

local CrewPanel=(function()
local tabs={"Recruit","Roster","Assignments","Name","Funds"}
local tabX={41,162,273,446,548,649}
local function signed(n,cash)
return(if n<0 then "-" elseif n>0 then "+" else "")..(if cash then "$" else "")..math.abs(n)
end
local function dollars(n)
return(if n<0 then "-$" else "$")..math.abs(n)
end
local red,amber,blue={1,.41,.38},{1,.77,.32},{.086,.427,.859}
local fill,track={.105,.111,.14},{.15,.16,.193}
local function friendly(s)
if s and s:match("^%u+$")then return s:sub(1,1)..s:sub(2):lower()end
return s
end
return function(a,rect,dot,line,label,paragraph,face,heading,colors,night,rule,white,muted,pink,mint,lilac,rail,listRow,width,atTabs,locator,funds)
local sm,base,bold=face(20),face(23),face(22,true)
local function title(s,x,y,span)
local f=face(39,true)
if width(s,f)>span then f=face(32,true)end
if width(s,f)>span then f=face(28,true)end
label(s,x,y,span,white,f)
end
local function tone(s)
if s=="Under raid" or s=="Raid due" then return red end
if s=="Home" or s=="MANAGER" or s=="Manager" then return mint end
if s=="Vacant" or s=="BUSY" then return amber end
if s=="Foreman" then return lilac end
if s=="BODYGUARD" or s=="RESERVE" then return pink end
return muted
end
local function group(y,h)
rect(720,y,676,h,fill,19)
end
local function ruleAt(y)line(741,y,1376,y,rule)end
local function field(y,key,val,c,weight)
label(key,741,y,176,muted,sm)
local f=if weight then bold else base
label(val,917,y-1,459,c or white,if width(val,f)>459 then sm else f,1)
end
local function trust(y,n,info)
label("Trust",741,y,92,muted,sm)
for j=1,5 do rect(834+(j-1)*30,y+8,25,7,if j<=n then pink else rule,4)end
label(n.." / 5",999,y,76,white,bold)
label(info,1077,y,299,lilac,sm,1)
end
if a.manage or a.posting then
label(if a.operation then "Assign Crew" elseif a.manage then "Assignments" else "Roster",48,133,592,pink,sm)
label(a.manage or a.title,48,160,595,white,face(28,true))
else
rect(40,132,610,59,track,17)
for k,s in ipairs(tabs)do
local x=tabX[k]
local active=k==a.tab
local w=tabX[k+1]-x
if active then rect(x+3,136,w-6,51,if a.cursor then blue else{.265,.277,.321},14)
elseif k>1 and k-1~=a.tab then line(x,150,x,174,rule)end
label(s,x,150,w,if active then white else lilac,face(20,true),.5)
end
end
if a.cash then return funds.draw(a,rect,dot,line,label,paragraph,face,heading,colors,night,rule,white,muted,pink,mint,lilac,rail,listRow,width,atTabs)end
if a.tab==4 then
label("Current name",52,230,558,muted,sm)
title(a.name,52,266,583)
elseif a.n==0 then
label(if a.operation then "No available members" else "No entries",52,240,550,muted,base)
else
local sites=a.tab==3 or a.posting
if sites and not a.manage then
label("Operation",62,209,255,muted,sm)
label("In charge",349,209,185,muted,sm)
label("Income",541,209,92,muted,sm,1)
else
label(if a.manage then "Available crew" elseif a.tab==1 then "Candidate" else "Name",62,209,340,muted,sm)
label(if a.manage or a.tab==1 then "Trait" else "Role",418,209,119,muted,sm,1)
if a.manage or a.tab==2 then label(if a.manage then "Income" else "Net",541,209,92,muted,sm,1)end
end
end
local c=a.compare
if not a.foreman then
label(if c then "Staffing change" elseif a.localSite then "Site staff" elseif a.after then "Recruit" else a.name,722,132,430,mint,bold)
label(a.count.." hired",1148,134,243,muted,sm,1)
title(if c then c.site else a.title,721,165,670)
end
if c then
local b,p=c.before,c.after
local function side(x,caption,d,color)
label(caption,x,224,292,color,face(20,true))
paragraph(d.name,x,253,292,white,face(24,true),26,2)
end
side(724,"Current",b,muted)
line(1025,261,1045,261,pink,2)
line(1038,254,1045,261,pink,2)line(1038,268,1045,261,pink,2)
side(1070,"Proposed",p,pink)
group(320,215)
local function metric(y,key,now,proposed,d,unit)
label(key,741,y,148,muted,sm)
label(now,891,y,151,lilac,sm,1)
label(proposed,1049,y,168,white,bold,1)
if d~=nil then
label(if d==0 then "Even" else signed(d,unit),1225,y,151,
if d==0 then muted elseif d>0 then mint else red,bold,1)
end
end
label("Current",891,332,151,muted,face(18,true),1)
label("Proposed",1049,332,168,pink,face(18,true),1)
label("Change",1225,332,151,muted,face(18,true),1)
metric(364,"Trait",b.trait or "None",p.trait or "None")
metric(399,"Trust",if b.trust then b.trust.." / 5" else "N/A",if p.trust then p.trust.." / 5" else "N/A")
ruleAt(433)
metric(446,"Per cycle","$"..b.income,"$"..p.income,p.income-b.income,true)
if c.protected then metric(484,"Defense","Protected","Protected")
else metric(484,"Defense",signed(b.defense),signed(p.defense),p.defense-b.defense)end
paragraph(c.note,724,553,663,white,base,27,2)
if c.from then
label(c.from,724,618,669,lilac,bold)
label(signed(c.money,true).." per cycle    "..(if c.points then signed(c.points).." defense" else "Protected"),724,650,668,muted,sm)
else paragraph("Each level of Trust adds $1 per cycle and one defense point.",724,618,660,muted,sm,25,2)end
elseif a.localSite then
label("Foreman",724,220,310,lilac,bold)
label("No wages or crew slot",1038,220,352,mint,sm,1)
group(268,151)
field(283,"Operation",a.localSite,white,true)
ruleAt(318)
field(331,"Trait",a.trait or "Unknown")
field(376,"Defense",signed(a.defense).." points")
label("Included with the site",724,452,668,white,face(26,true))
paragraph("This foreman stays at the operation. Assign a hired manager to take over and earn Trust.",724,493,658,lilac,base,29,3)
label("Bodyguard duty",724,604,661,pink,bold)
paragraph("Choose a hired member in reserve to travel with you.",724,640,666,lilac,sm,25,2)
elseif a.foreman then
local project=locator(1054,132,342,304,.75)
for _,id in ipairs(a.owned)do
if id==a.site then continue end
local x,y=project(a.sites[id])
dot(x,y,4.2,night)dot(x,y,3.1,mint)
end
local x,y=project(a.sites[a.site])
rect(x-16,y-16,32,32,pink,16,.24)
dot(x,y,10,night)dot(x,y,8.5,white)dot(x,y,6,blue)
local status=if a.status=="Operating" then mint else tone(a.status)
dot(731,150,5,status)
label(a.status,746,137,138,status,bold)
label(a.count.." hired",884,138,150,muted,face(18),1)
local f=if width(a.title,face(32,true))>525 then face(28,true)else face(32,true)
local after=paragraph(a.title,722,176,317,white,f,35,2)
label(a.distance and a.distance.." away",724,after+5,296,lilac,sm)
local money=dollars(a.income)
label(money,722,304,300,mint,face(37,true))
label("per 10 min",733+width(money,face(37,true)),318,160,muted,sm)
line(724,365,1024,365,rule)
dot(732,401,8,white)dot(732,401,5.5,blue)
label("Selected",750,389,117,white,sm)
dot(878,401,4,mint)
label("Other sites",891,389,150,lilac,sm)

group(452,134)
label(a.position,741,466,165,tone(a.position),bold)
label(if a.position=="Vacant" then "No one assigned" else a.foreman,910,464,465,white,
if width(a.foreman,face(24,true))>465 then sm else face(24,true),1)
ruleAt(500)
if a.managerTrust then trust(511,a.managerTrust,a.managerTrait or "")
else field(511,"Trait",a.managerTrait or "Unassigned")end
field(549,"Defense",if a.held then "Protected" else signed(a.defense).." points",if a.held then mint else white,true)
local hint=if a.manage then "Moving Home shifts protection and locks it for 24 in-game hours."
elseif a.position=="Foreman" then "Foremen cost no wages. A hired manager can build Trust."
elseif a.position=="Manager" then "Recall this manager to return them to reserve."
elseif a.inReserve>0 then "Assign someone from reserve to fill this post."
else "Recruit someone or recall a manager to fill this post."
if not a.msg then paragraph(hint,724,599,668,lilac,sm,24,2)end
local home=if a.msg then 606 else 664
line(723,home-15,1393,home-15,rule)
label("Home",724,home,109,white,face(24,true))
label(a.home or "Not set",835,home+1,558,if a.home then mint else muted,bold,1)
local lock=if a.wait then "Can move in "..a.wait elseif a.held then "Choose another operation to move Home."
elseif a.block then a.block elseif a.home then "Available to move here" else "Available to set here"
label(lock,724,home+36,668,if a.wait or a.block and not a.held then amber else pink,bold)
if not a.msg then label("Safe from raids. Managers build Trust twice as fast.",724,home+72,669,muted,sm)end
elseif a.after then
local b,f=a.budget,a.after
label(a.source,724,220,333,muted,base)
label(a.trait.."   /   Trust "..a.trust.." of 5",1060,220,333,pink,bold,1)
group(263,104)
field(277,"As manager",signed(a.income,true).." per cycle     "..signed(a.defense).." defense",mint,true)
ruleAt(314)
field(328,"As bodyguard",a.perk,white,true)
label("Signing fee",725,390,220,muted,sm)
label("$"..b.signing,725,417,260,white,face(32,true))
line(1027,394,1027,448,rule)
label("Wages per cycle",1060,390,300,muted,sm)
label("$"..b.wage,1060,417,275,white,face(32,true))
group(475,176)
local function balance(y,text,now,after,total)
local fnt=if total then bold else sm
label(text,741,y,337,if total then white else muted,fnt)
label(now,1063,y,118,muted,fnt,1)
label(after,1187,y,187,if total then(if f.next<0 then red else mint)else white,fnt,1)
end
balance(487,"Operations","Now","With hire")
balance(525,"Net per 10-minute cycle",dollars(b.net),dollars(f.net))
balance(563,"Signing fees due",dollars(b.fees),dollars(f.fees))
ruleAt(595)
balance(610,"First cycle after fees",dollars(b.next),dollars(f.next),true)
elseif a.trust then
local role=if a.guardChoice or a.deployed then "Bodyguard" elseif a.managing then "Manager" else "Reserve"
label(role,724,218,300,if a.managing then mint else pink,bold)
label(a.trait,1030,218,361,lilac,bold,1)
local last=paragraph(a.hint,724,256,666,lilac,sm,25,3)
local progress=if a.trust==5 then "Maximum" elseif a.guardChoice or a.deployed then "+1 per job nearby"
elseif not a.managing then "Duty or contracts" else "Next in "..a.cycles..(if a.cycles==1 then " cycle" else " cycles")
local y=last+18
group(y,if a.guardChoice then 182 else 143)
trust(y+15,a.trust,progress)
ruleAt(y+49)
field(y+62,"Guard perk",a.perk,white,true)
if a.guardChoice then
field(y+101,"Health",a.health.."x normal",mint,true)
field(y+139,"Accuracy",(a.aim or 60).." / 100",pink,true)
paragraph("Each Trust level adds 25% base health on the next call.",724,y+199,664,muted,sm,26,2)
elseif a.budget then
local b=a.budget
local value=(if a.managing then a.income else 0)-b.wage
field(y+103,"Net contribution",signed(value,true).." per cycle",if value>0 then mint elseif value<0 then red else white,true)
y+=165
label("Crew income",725,y,341,white,face(24,true))
label("Per 10-minute cycle",1050,y+3,339,muted,sm,1)
local reserves=if a.active and b.reserves>0 then(b.reserves-1).." in reserve + 1 guard" else b.reserves.." in reserve"
label("Operations",725,y+44,181,muted,sm)
label(dollars(b.gross),1177,y+44,210,white,bold,1)
label("Wages",725,y+80,110,muted,sm)
label(reserves,850,y+80,365,lilac,sm)
label(signed(-b.wages,true),1214,y+80,173,white,bold,1)
line(724,y+115,1390,y+115,rule)
label("Net",725,y+133,162,white,bold)
label(dollars(b.net),1105,y+125,282,if b.net>0 then mint elseif b.net<0 then red else white,face(32,true),1)
if not a.msg then
label("Fees due    $"..b.fees,725,y+178,325,muted,sm)
label("After fees    "..dollars(b.next),1050,y+178,337,white,sm,1)
end
else
field(y+103,"Manager",signed(a.income,true).." per cycle    "..signed(a.defense).." defense")
end
else
paragraph(a.hint,725,249,655,lilac,base,31,6)
if a.budget then
local b=a.budget
group(488,162)
field(507,"Income","$"..b.gross.." per cycle",mint,true)
field(555,"Signing fee","$"..b.signing.." once")
field(602,"Wages","$"..b.wage.." per cycle")
if b.fees>0 then label("Outstanding signing fees    $"..b.fees,725,670,665,white,sm)end
end
end
if a.msg then
rect(720,706,676,68,if a.confirm then{.1,.18,.29}else fill,15)
paragraph(a.msg,739,716,640,if a.good then mint elseif a.confirm then white else amber,sm,24,2)
elseif a.after then
paragraph(a.hint,725,672,664,muted,sm,24,2)
end
rail(665,245,513,#a.rows,a.first,a.n)
for n,r in ipairs(a.rows)do
local y=241+(n-1)*75
local sites=a.tab==3 or a.posting
local selected=listRow(n,a.at-a.first+1,y,611,72,a.cursor)
local primary=if selected then white else lilac
if r.position then
local status=if r.tag~=r.position then r.tag else nil
local big=face(24,true)
local wraps=width(r.label,big)>265
if wraps and not status then
paragraph(r.label,62,y+9,265,white,if width(r.label,big)>425 then bold else big,26,2)
else
label(r.label,62,y+(if status then 6 else 21),265,white,if wraps then face(20,true)else big)
if status then label(status,62,y+39,256,tone(status),face(18,true))end
end
line(334,y+13,334,y+59,rule)
if r.position=="Vacant" then
label("Vacant",349,y+24,195,amber,sm)
else
label(r.note,349,y+10,202,lilac,if width(r.note,sm)>202 then face(18)else sm)
label(r.position,349,y+39,202,tone(r.position),face(17,true))
end
label("$"..r.rate,553,y+23,80,mint,bold,1)
continue
end
local right=if sites or a.tab==2 then 537 else 633
local titleSpan=if r.tag then right-197 else 559
local f=if width(r.label,face(22,true))>titleSpan then face(20,true)else face(22,true)
label(r.label,62,y+9,titleSpan,white,f)
label(friendly(r.tag),right-129,y+10,129,tone(r.tag),sm,1)
label(r.detail or r.note,62,y+39,if r.flow then 391 else 541,if selected then primary else muted,sm)
if r.rate then label("$"..r.rate,544,y+9,89,mint,bold,1)
elseif r.flow then label(signed(r.flow,true),542,y+9,91,if r.flow>0 then mint else primary,bold,1)
elseif r.tag=="Foreman" then label("$0",542,y+9,91,muted,sm,1)end
end
end
end)()

local Raid=(function()
local attackers={
[2]=6,[3]=6,[11]=6,[13]=6,[16]=6,[25]=6,[27]=6,[29]=6,[31]=6,[37]=6,[38]=6,
[4]=8,[5]=8,[6]=8,[7]=8,[8]=8,[12]=8,[19]=8,[20]=8,[21]=8,[24]=8,[26]=8,[30]=8,[39]=8,
[1]=10,[10]=10,[15]=10,[22]=10,[28]=10,[34]=10,[35]=10,
[9]=12,[17]=12,[18]=12,[23]=12,[32]=12,[33]=12,[36]=12,
}
local defense={[6]=3,[8]=5,[10]=6,[12]=6}
local minGap,maxGap=8,25
local function pushGap(war)return maxGap-3*math.clamp(war.support or 0,0,3)end
local function new(C,NPC,rt,walkable,register,exists,dead,log,call)
local function flank(s,n)
local count=#rt.actors
for j=1,count do
local r=rt.actors[1+(n+j-1)%count]
if r.owner~=s.owner or r.down or r.killed or r.prone or not exists(r.h)then continue end
local x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",r.h,true)
if not z or(x-s.center.x)^2+(y-s.center.y)^2>38^2 then continue end
local axis=math.atan2(rt.y-y,rt.x-x)
local offset=1.1+(n%4-1.5)*.32
for k=0,5 do
local a=axis+(if(k+math.floor(n/4))%2==0 then offset else -offset)+k*.21
local radius=if k<2 then 14 elseif k<4 then 10 else 16
local u,v=x+radius*math.cos(a),y+radius*math.sin(a)
local p=walkable(u,v,z,s.center,if k<2 then nil elseif k<4 then "terrain" else "mesh")
if not p or p.interior or math.abs(p.z-z)>2.5 then continue end
local d=(p.x-x)^2+(p.y-y)^2
if d>=8^2 and d<=19^2 and(p.x-rt.x)^2+(p.y-rt.y)^2>=12^2 then return p end
end
return
end
end
local function point(s,defending)
local site=s.center
local angle=math.atan2(site.y-rt.y,site.x-rt.x)
local n=s.raidProbe or 0
s.raidProbe=n+1
if not defending then
local p=flank(s,n)
if p then return p end
end
local offset=if defending then(n%3-1)*.68 else(n%6-2.5)*.23
for k=0,11 do
local r=if defending then 5+3*(k%4)+math.min(18,math.floor(n/3)*6)else 19+5*(k%4)
local a=angle+math.floor(n/6)*2.399963+offset+(if k<4 then .08*k else k*2.399963)
local mode=if k<4 then nil elseif k<6 then "auto" elseif k<9 then "mesh" else "terrain"
local p=walkable(site.x+math.cos(a)*r,site.y+math.sin(a)*r,site.z,site,mode)
if p and not p.interior then return p end
end
end

local pending=NPC.Director.new({auto_cleanup_on_unload=false})
local function accompany(w,s,lead,staffing)
local j=if staffing then{}else w.job
local title=if staffing then "Crew guard" else "Contract guard"
local limit=if staffing then(if rt.independent then(defense[attackers[s.i]]or 3)-1 else 1)elseif j.rank=="Boss" then 4 elseif j.rank=="Captain" then 3 else 2
local nextTry,remaining=w.t,j.escortCount or limit
local existing,accepting
local interior
local sent,probe,tries,timeouts=0,0,0,0
local missedLook=false
local function loss()
j.escortCount=math.max(0,(j.escortCount or limit)-1)
rt.dirtyAt=math.min(rt.dirtyAt,w.t+1)
end
local function enlist(a)
if a.onDefeat==loss then return end
remaining-=1
a.onDefeat=loss
if a.killed then loss()end
end
local function posts(x,y,z)
for _,a in ipairs(rt.actors)do
if remaining<=0 then break end
if a.h~=lead and a.owner==s.owner and(a.role=="guard" or a.role=="officer")
and a.onDefeat~=loss and exists(a.h)then
local u,v,h=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",a.h,true)
if staffing and(a.down or a.prone or dead(a.h)~=false
or(a.staff and s.returningGuard)
or(a.resident and call("PED::IS_PED_FLEEING","h->b",a.h)))then continue end
if h and math.abs(h-z)<=4 and(u-x)^2+(v-y)^2<=22^2 then
local room=call("INTERIOR::GET_INTERIOR_AT_COORDS","v3->i32",u,v,h)
if room==interior or((not room or room<=0)and not interior)then enlist(a)end
end
end
end
end
local function nearby(x,y,z)
for k=1,5 do
probe+=1
local a,r=probe*2.399963,4+probe%5
local mode=if k<=2 then nil elseif k==3 then "mesh" else "terrain"
local p=walkable(x+r*math.cos(a),y+r*math.sin(a),z,s.center,mode)
if p and math.abs(p.z-z)<=3.5 and(p.interior==interior or not staffing and tries>3)then
local d=(p.x-x)^2+(p.y-y)^2
if d>=9 and d<=14^2 then return p end
end
end
end
local function arrived(h,err)
if h and existing[h]then pending:untrack(h)return end
if not accepting or rt.scene~=s or rt.focus~=lead or(not staffing and w.job~=j)
or w.bases[s.i].head.uid~=s.uid or w.bases[s.i].owner~=s.owner then return end
if not h then
missedLook=true
if err=="spawned ped did not arrive before timeout" then timeouts+=1 end
nextTry=w.t+math.min(3,.4*tries)
log(title.." deferred / "..s.center.label.." / "..tostring(err))
return
end
if not s.roster[h]and remaining<=0 then pending:delete(h)return end
pending:untrack(h)
if not exists(h)then return end
s.guest:track(h)
if dead(h)==true then remaining-=1 loss()return end
register(s,h,s.owner,"guard")
if not s.roster[h]then return end
if staffing then s.roster[h].onDuty=true end
enlist(s.roster[h])
tries=0
sent+=1
missedLook=false
log(title.." arrived / "..s.center.label.." / "..sent)
end
return function(dt,active)
local ended=not active or(not staffing and j~=w.job)or rt.focus~=lead or not exists(lead)or dead(lead)~=false
if ended or(s.roster[lead]and s.roster[lead].prone)
or call("PED::IS_PED_INCAPACITATED","h->b",lead)==true then
if pending:pending_count()>0 then
accepting=false
pending:tick(dt)
pending:cleanup("delete")
end
if active and ended then s.escort=nil end
return
end
if w.t<nextTry then return end
local x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",lead,true)
if not z then return end
local room=call("INTERIOR::GET_INTERIOR_AT_COORDS","v3->i32",x,y,z)
interior=if room and room>0 then room else nil
posts(x,y,z)
if pending:pending_count()>0 then
pending:tick(dt)
if pending:pending_count()>0 or w.t<nextTry then return end
end
if remaining<=0 or timeouts>=2 then s.escort=nil return end
local models=C.groups[s.owner].models
local slot=2+(sent+tries)%(if staffing and rt.independent then#models-1 else 2)
local alternate=if sent==0 and s.returningGuard then nil else C.pickWoman(s.owner,s.uid*31+sent)
local model=if s.guardModel and sent==0 and not missedLook then s.guardModel
elseif alternate and not missedLook and call("STREAMING::HAS_MODEL_LOADED","u64->b",alternate)==true then alternate
else models[slot]
if call("STREAMING::HAS_MODEL_LOADED","u64->b",model)~=true then
model=models[if slot==2 then 3 else 2]
if call("STREAMING::HAS_MODEL_LOADED","u64->b",model)~=true then nextTry=w.t+.25 return end
end
tries+=1
local p=nearby(x,y,z)
if not p then nextTry=w.t+math.min(1,.25*tries)return end
existing=table.clone(s.roster)
accepting=true
pending:spawn_async({model=model,x=p.x,y=p.y,z=p.z,heading=math.atan2(p.x-x,y-p.y),
snap_ground=false,behavior="none",block_non_temp_events=staffing,search_radius=2.8,
async_candidates=if staffing and rt.staffCandidates then rt.staffCandidates(model)else rt.asyncCandidates,timeout_ms=3500},arrived)
pending:tick(dt)
end
end

local function standEasy(row)
row.against=nil row.nextTask=nil row.objective=nil row.retryCombat=nil
row.closeAt=nil row.pushAfter=nil row.gap=nil row.progressAt=nil
end
local function standDown(s,winner)
if winner then
local kept={}
for n=#rt.actors,1,-1 do
local row=rt.actors[n]
if row.role=="raider" and row.owner==winner and not row.down
and exists(row.h)and dead(row.h)==false then
s.wave:untrack(row.h)
standEasy(row)
row.blip=nil
row.role="guard" row.arrived=true
if winner==C.player then
row.homePost=true
row.station=rt.independent
end
table.insert(kept,table.remove(rt.actors,n))
end
end
return function(scene)
scene.guest=NPC.Director.new({auto_cleanup_on_unload=false})
for _,row in ipairs(kept)do
scene.guest:track(row.h)
scene.roster[row.h]=row
table.insert(rt.actors,row)
end
end
end
for n=#rt.actors,1,-1 do
local row=rt.actors[n]
if row.role=="raider" then
if row.blip and not row.down then rt.marks:remove_blip(row.blip)end
s.roster[row.h]=nil
table.remove(rt.actors,n)
else
if row.reinforcement and s.wave then
s.wave:untrack(row.h)
s.guest=s.guest or NPC.Director.new({auto_cleanup_on_unload=false})
if exists(row.h)then s.guest:track(row.h)end
row.reinforcement=nil
end
standEasy(row)
end
end
if s.wave then
if rt.cleanupCast then rt.cleanupCast(s.wave)else s.wave:cleanup("delete")end
end
s.wave=nil s.sentLeader=nil s.battle=nil s.engaged=nil s.defenseSize=nil s.raiders=0
s.intruders=nil s.flank=nil s.watchVisitor=nil
s.priorLosses=nil s.raidProbe=nil s.raidStart=nil s.nextArrival=nil s.retries=nil s.guardFailures=nil
end

local function residents(s,war,leaving,radius)
if leaving then
local list={war=war}
for _,row in ipairs(rt.actors)do
if row.resident and not row.transferred and not row.down and exists(row.h)then
table.insert(list,{row.h,call("ENTITY::GET_ENTITY_MODEL","h->u64",row.h),row.role})
end
end
rt.raidLocals=list
return
end
local list=rt.raidLocals
if not list or list.war~=war then return end
rt.raidLocals=nil
for _,v in ipairs(list)do
local h=v[1]
if not v[2]or not exists(h)or call("ENTITY::GET_ENTITY_MODEL","h->u64",h)~=v[2]
or call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=false then continue end
local x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
local p=s.center
if z and(x-p.x)^2+(y-p.y)^2+(z-p.z)^2<=radius^2 then
register(s,h,s.owner,if v[3]=="head" then "officer" else v[3],true)
end
end
end

local function release(w,s,war,posts)
local sent=war.released or 0
local remaining=war.wave-sent
local groups=math.max(if sent==0 then 2 else 1,math.ceil(remaining/4))
local count=math.ceil(remaining/groups)
war.released=sent+count
war.nextPush=nil
if war.released<war.wave then
war.pushLoss=war.defeated
war.pushPosts=posts
else
war.pushLoss=nil war.pushPosts=nil
end
rt.dirtyAt=math.min(rt.dirtyAt,w.t+1)
log("Turf war / "..s.center.label.." / "..C.groups[war.attacker].label.." sending "..count
.." / "..war.released.." of "..war.wave.." committed")
end
local function raid(w,s,war,dt,defenders)
if w.war~=war then return end
local minimum=attackers[s.i]or 6
local window=if minimum>8 or defenders>8 then 90 else 60
if not war.wave and not war.extended and war.ends>w.t and war.ends<w.t+window then
war.extended=true
war.ends=w.t+window
rt.dirtyAt=math.min(rt.dirtyAt,w.t+1)
log("Turf war / "..s.center.label.." / late arrival, "..window.." seconds remaining")
end
local elapsed=w.t-(s.raidStart or s.since)
if elapsed<2 then return end
if s.wave and s.wave:pending_count()>0 then
s.wave:tick(dt)
return
end
if w.t<(s.nextArrival or 0)then return end
s.priorLosses=s.priorLosses or war.defeated
local sent=s.raiders+s.priorLosses
if war.wave and sent>=war.wave then return end
local waiting=war.released and sent>=war.released
if waiting and not war.nextPush then
war.nextPush=w.t+pushGap(war)
rt.dirtyAt=math.min(rt.dirtyAt,w.t+1)
end
local quota=if war.wave then war.posts or 3 else defense[minimum]
local posts,onlyStaff=war.lost,true
for _,row in ipairs(rt.actors)do
if row.role~="raider" and not row.down and not row.killed then
posts+=1
if not row.staff then onlyStaff=false end
end
end
local lead=(posts<quota or(onlyStaff and posts>war.lost))and not rt.focus
and not war.leaderDown and not s.sentLeader and not rt.failed
and not w.bases[s.i].head.due and(s.owner==C.player or not s.original or s.stock)
if not war.wave then
if posts<quota and elapsed<2.5 then return end
war.posts=quota
war.wave=math.clamp(posts+(if lead then 1 else 0),minimum,12)
log("Turf war / "..s.center.label.." / "..defenders.." defenders present, "..quota.." posts")
release(w,s,war,math.max(quota,posts+(if lead then 1 else 0)))
end
if sent>=war.wave then return end
local defending=(posts<quota or lead)and(s.guardFailures or 0)<3
if waiting and not defending then
if w.t<war.nextPush-pushGap(war)+minGap then return end
if w.t<war.nextPush and war.defeated<=(war.pushLoss or war.defeated)
and posts<=(war.pushPosts or posts)then return end
release(w,s,war,posts)
end
lead=lead and defending
local p=point(s,defending)
if not p and defending then
p=point(s,false)
end
if not p then
s.nextArrival=w.t+.5
if w.t>=(s.raidWarning or 0)then
log("Turf war / "..s.center.label.." / looking for a clear arrival point")
s.raidWarning=w.t+12
end
return
end
local owner=if defending then s.owner else war.attacker
local models=C.groups[owner].models
local index=if defending then posts+32 else sent
local model=if lead then models[1]else models[2+(index+(s.retries or 0))%2]
if not lead and(s.retries or 0)==0 then
model=C.pickWoman(owner,math.floor(war.ends*10)*97+s.i*71+index)or model
elseif lead and s.original then
if C.isWoman(w.bases[s.i].head)then
model=if(s.retries or 0)==0 then s.original else C.women[owner][1]
elseif(s.retries or 0)==0 and call("STREAMING::HAS_MODEL_LOADED","u64->b",s.original)then model=s.original end
end
if defending and not lead and s.guardModel and posts==1 and(s.retries or 0)==0
and call("STREAMING::HAS_MODEL_LOADED","u64->b",s.guardModel)then model=s.guardModel end
s.wave=s.wave or NPC.Director.new({auto_cleanup_on_unload=false})
s.nextArrival=w.t+.15
local role=if lead then "officer" elseif defending then "guard" else "raider"
local existing=table.clone(s.roster)
local wave=s.wave
local localCrew=owner==C.player
wave:spawn_async({model=model,x=p.x,y=p.y,z=p.z,heading=math.atan2(p.x-s.center.x,s.center.y-p.y),
snap_ground=false,behavior="none",block_non_temp_events=localCrew,search_radius=2.8,
async_candidates=if localCrew and rt.staffCandidates then rt.staffCandidates(model)else rt.asyncCandidates,timeout_ms=3500},function(h,err)
if h and(existing[h]or s.roster[h])then wave:untrack(h)return end
if rt.scene~=s or w.war~=war or s.wave~=wave then return end
if not h or not exists(h)or dead(h)~=false then
if defending then s.guardFailures=(s.guardFailures or 0)+1 end
s.retries=(s.retries or 0)+1
s.nextArrival=w.t+.5
log("Turf war / "..s.center.label.." / arrival deferred / "..tostring(err))
return
end
register(s,h,owner,role)
local row=s.roster[h]
if not row or row.owner~=owner or row.role~=role or row.resident then s.wave:untrack(h)return end
if localCrew and not defending and call("PED::GET_PED_CONFIG_FLAG","h,i32->b",h,33)==true then
row.attackFriends=true
call("PED::SET_PED_CONFIG_FLAG","h,i32,b->",h,33,false)
end
local preset=NPC.LOADOUTS and NPC.LOADOUTS.POLICE_OFFICER
if not row.station and preset and NPC.give_loadout then pcall(NPC.give_loadout,h,preset)end
call("PED::SET_PED_COMBAT_ABILITY","h,i32->",h,2)
for _,k in ipairs({7,8,65})do call("PED::SET_PED_COMBAT_ATTRIBUTES","h,i32,b->",h,k,k==7)end
call("PED::SET_PED_FLEE_ATTRIBUTES","h,i32,b->",h,0,false)
s.retries=nil
if defending then
row.reinforcement=true
if lead then s.sentLeader=h end
log("Turf war / "..s.center.label.." / "..role.." arrived / "..owner)
else
local timing=if w.t>=war.ends then "overtime" else math.ceil(war.ends-w.t).." s left"
log("Turf war / "..s.center.label.." / "..owner.." raider "..s.raiders..
" arrived / "..timing.." / "..tostring(p.source))
end
if not defending and war.released and war.released<war.wave
and s.raiders+s.priorLosses>=war.released and not war.nextPush then
war.nextPush=w.t+pushGap(war)
rt.dirtyAt=math.min(rt.dirtyAt,w.t+1)
elseif s.raiders+s.priorLosses>=war.wave then
log("Turf war / "..s.center.label.." / "..s.raiders.." attackers arrived, "..s.priorLosses.." prior losses")
end
end)
s.wave:tick(dt)
end
return raid,accompany,standDown,residents
end
return new
end)()

local Team=(function()
local Team={naming=4}
local tabs={"Recruit","Roster","Assignments","Name","Funds"}
local function stage(w,i)
if w.war and w.war.site==i then return 1 end
if w.plan and w.plan.site==i then return 2 end
if w.bases[i].head.due then return 3 end
if i==w.hq then return 4 end
return 5
end
local status={"Under raid","Raid due","Vacant","Home"}
local function name(S,p)
return if S.displayName then S.displayName(p)else p.name
end
local perks={
Bold="Maximum accuracy",
Cautious="Takes half damage",
Loyal="Starts at 3x health, up to 4x at full Trust",
Hotheaded="Deals double damage",
Resourceful="Unlimited ammo, no reloads",
}
local outlook={
Bold="Favors defense",Hotheaded="Favors defense",Resourceful="Favors income",
Cautious="Balances income and defense",Loyal="Strengthens defenses",
}
Team.management=outlook
local function refresh(t,w,S,C,journal,selectId)
local M=S.crew
local rows={}
local roster=M.list(w)
local function append(p,site)
table.insert(rows,{id=p.uid,p=p,site=site})
end
if t.posting then
local p,at=M.find(w,t.posting)
if not p then t.posting=nil t.tab=2 t.at=1 end
if p then
if at==0 and S.guard then table.insert(rows,{id=-1,p=p,site=0,from=0,duty=true})end
for _,i in ipairs(S.command(w,C.player))do
if i~=at then table.insert(rows,{id=i,p=p,site=i,from=at,prior=w.bases[i].head.uid})end
end
table.insert(rows,{id=0,p=p,site=0,from=at})
end
end
if not t.posting then
if t.tab==1 and#roster<M.limit then
local function consider(r)
local p=M.offer(w,r)
if p then append(p,0)end
end
for _,r in ipairs(w.links or{})do
if r.peace or r.ally then consider(journal:lookup(r.uid))end
end
for _,r in ipairs(journal:introductions(36))do consider(r)end
elseif t.tab==2 then
for _,r in ipairs(roster)do append(r.person,r.site)end
for _,i in ipairs(S.command(w,C.player))do
local p=w.bases[i].head
if not p.originCrew and not p.due and not p.fallen then
table.insert(rows,{id=p.uid,p=p,site=i,localStaff=true})
end
end
elseif t.tab==3 then
t.owned=S.command(w,C.player)
local b=t.manage and w.bases[t.manage]
if b and b.owner==C.player then
local i=t.manage
local head=b.head
local function option(id,kind,p,from)
table.insert(rows,{id=id,site=i,kind=kind,p=p,prior=head.uid,from=from or 0})
end
for _,r in ipairs(roster)do
if r.site==0 and(not S.guard or S.guard.active()~=r.person.uid)then
option(r.person.uid,"Assign",r.person)
end
end
if t.operation then
for _,r in ipairs(roster)do
if r.site>0 and r.site~=i and(not S.guard or S.guard.active()~=r.person.uid)then
option(r.person.uid,"Assign",r.person,r.site)
end
end
end
if head.originCrew and not head.due then option(-1,"Recall",head)end
if not t.operation then option(-2,"Home")end
else
t.manage=nil
for _,i in ipairs(t.owned)do
table.insert(rows,{id=i,site=i,priority=stage(w,i),rate=M.rate(w,i),label=C.sites[i].label})
end
table.sort(rows,function(a,b)
if a.priority~=b.priority then return a.priority<b.priority end
if a.rate~=b.rate then return a.rate>b.rate end
if a.label~=b.label then return a.label<b.label end
return a.id<b.id
end)
end
end
end
if t.tab==5 then rows={{id=1},{id=2}}end
t.rows=rows t.total=#roster t.limit=M.limit t.seq=w.seq
t.raid=w.war and w.war.site t.plan=w.plan and w.plan.site
t.at=math.clamp(t.at,1,math.max(1,#rows))
for n,r in ipairs(rows)do if r.id==selectId then t.at=n break end end
t.confirm=nil
end
function Team.open(w,S,C,journal)
local t={at=1,tab=if#S.crew.list(w)>0 then 2 else 1}
refresh(t,w,S,C,journal,S.guard and S.guard.active())
return t
end
function Team.forSite(w,S,C,journal,i)
if not w.bases[i]or w.bases[i].owner~=C.player then return end
local t={at=1,tab=3,manage=i,operation=true}
refresh(t,w,S,C,journal)
return t
end
function Team.back(t)
if t.cursor then t.cursor=nil t.preview=nil return true end
if t.confirm then t.confirm=nil t.msg=nil return true end
if t.operation then return false end
if t.manage then
t.restore=t.manage t.manage=nil t.at=t.prior or 1 t.msg=nil t.seq=nil
return true
end
if not t.posting then return false end
t.posting=nil t.at=t.prior or 1 t.msg=nil t.seq=nil
return true
end
function Team.input(t,w,S,C,journal,dx,dy,enter)
if(dx~=0 or dy~=0)and t.confirm then t.confirm=nil t.msg=nil end
if dx~=0 and not t.posting and not t.manage then
t.cursor=((t.cursor or t.tab)-1+dx)%#tabs+1
t.preview=nil
if t.cursor~=t.tab then
t.preview={tab=t.cursor,at=1}
refresh(t.preview,w,S,C,journal,if t.cursor==2 and S.guard then S.guard.active()else nil)
end
elseif t.cursor then
if(enter or dy>0)and t.cursor~=Team.naming then
if t.preview then
local row=t.preview.rows[t.preview.at]
t.tab=t.cursor t.at=t.preview.at t.msg=nil
refresh(t,w,S,C,journal,row and row.id)
end
t.cursor=nil t.preview=nil
end
elseif dy<0 and t.at==1 and not t.posting and not t.manage then
t.cursor=t.tab
elseif dy~=0 then
t.at=math.clamp(t.at+dy,1,math.max(1,#t.rows))t.msg=nil t.confirm=nil
elseif enter then
local r=t.rows[t.at]
if not r then return end
local M=S.crew
local ok,msg,selectId
if t.posting then
local p,at=M.find(w,t.posting)
selectId=t.posting
if not p or at~=r.from or(r.site>0 and w.bases[r.site].head.uid~=r.prior)then
msg="This assignment has changed."
elseif S.guard and S.guard.active()==p.uid then
msg="Dismiss this bodyguard first."
elseif r.duty then
ok,msg=S.guard.request(p)
elseif r.site>0 then
ok,msg=M.assign(w,p.uid,r.site)
elseif at>0 then
ok,msg=M.recall(w,at)
elseif not t.confirm then
t.confirm=true t.msg="Release "..name(S,p).."? This ends their place on your roster."
return
else
ok,msg=M.release(w,p.uid)
end
if ok then t.posting=nil t.at=t.prior end
elseif t.tab==1 then
local cost=M.budget(w)
if t.confirm~=r.id or t.seq~=w.seq then
t.confirm=r.id
t.msg="Sign "..name(S,r.p).." for $"..cost.signing.."? Wages are $"..cost.wage.." per cycle, even in reserve."
return
end
ok,msg=M.hire(w,journal:lookup(r.id))
if ok then t.tab=2 selectId=r.id end
elseif t.tab==2 and r.localStaff then
local b=w.bases[r.site]
if b and b.owner==C.player and b.head.uid==r.id and not b.head.originCrew and not b.head.due and not b.head.fallen then
t.tab=3 t.at=1 t.msg=nil
refresh(t,w,S,C,journal,r.site)
return
end
msg="This assignment has changed."
elseif t.tab==2 then
local p,at=M.find(w,r.id)
if not p or at~=r.site then msg="This assignment has changed."
elseif t.active==r.id then
if not S.guard or S.guard.active()~=r.id then msg="Bodyguard duty ended."
else
ok,msg=S.guard.request(p,t.aidId==r.id)
if ok and t.aidId==r.id then msg=nil end
end
else
t.posting=r.id t.prior=t.at t.at=1 t.msg=nil
refresh(t,w,S,C,journal)
if t.rows[1].duty and t.rows[2].site>0 then t.at=2 end
return
end
selectId=r.id
elseif t.manage then
local i=t.manage
selectId=i
local b=w.bases[i]
if not b or b.owner~=C.player or b.head.uid~=r.prior then
msg="This assignment has changed."
elseif t.operation and(t.confirm~=r.id or t.seq~=w.seq)then
t.confirm=r.id
t.msg=if r.kind=="Recall" then "Recall "..name(S,r.p).." to reserve?"
else "Assign "..name(S,r.p).." to "..C.sites[i].label.."?"
return
elseif r.kind=="Assign" then
local p,at=M.find(w,r.id)
if not p or at~=r.from then msg="This assignment has changed."
elseif S.guard and S.guard.active()==r.id then msg="Dismiss this bodyguard first."
else ok,msg=M.assign(w,r.id,i)end
elseif r.kind=="Recall" then ok,msg=M.recall(w,i)
else ok,msg=M.home(w,i)end
if t.operation then selectId=r.id else t.manage=nil t.at=t.prior end
else
t.manage=r.id t.prior=t.at t.at=1 t.msg=nil
refresh(t,w,S,C,journal)
return
end
refresh(t,w,S,C,journal,selectId)
t.msg=msg t.good=ok
return ok
end
end
local function comparison(w,S,C,p,i,from)
local M=S.crew
local recall=i==0
if recall then i=from end
local function column(q)
local rate,defense=M.output(w,i,q)
return{name=if not q then "New foreman" elseif q.due then "Vacant" else name(S,q),
trait=if q and not q.due then q.trait else nil,trust=q and q.trust,
income=rate,defense=defense+M.personal(w,q,true)}
end
local b=w.bases[i]
local c={site=C.sites[i].label,protected=M.protected(w,i),before=column(b.head),
after=column(if recall then M.relief(b)else p)}
if recall then c.note=name(S,p).." returns to reserve."
elseif b.head.originCrew then c.note=name(S,b.head).." returns to reserve."
elseif b.head.due then c.note="This fills the vacant post."
else c.note="The current foreman steps aside." end
if not recall and from>0 then
local prev=w.bases[from]
local relief=M.relief(prev)
local rate,defense=M.output(w,from,relief)
c.from=C.sites[from].label
c.money=rate-M.rate(w,from)
c.points=if M.protected(w,from)then nil else defense+M.personal(w,relief,true)-M.defense(w,from)-M.personal(w,p,true)
end
return c
end
function Team.view(v,t,w,S,C,journal)
local cursor=t.cursor
t=t.preview or t
local active=S.guard and S.guard.active()
if t.seq~=w.seq or t.active~=active or t.tab==3 and(t.raid~=(w.war and w.war.site)or t.plan~=(w.plan and w.plan.site))then
local row=t.rows[t.at]
if t.seq~=w.seq or not active then t.msg=nil end
t.active=active
refresh(t,w,S,C,journal,t.restore or row and row.id)
t.restore=nil
end
local M=S.crew
local r=t.rows[t.at]
local state=active and S.guard.condition and S.guard.condition()
if active and S.guard.pending and S.guard.pending()then state="calling" end
if state~=t.guardState and r and r.id==active and t.tab==2 and not t.posting then t.msg=nil end
t.guardState=state
t.aidId=if state=="down" then active else nil
local a={name=C.groups[C.player].label,tab=t.tab,cursor=cursor,posting=t.posting,rows={},n=#t.rows,at=t.at,
count=t.total.." / "..t.limit,home=w.hq and C.sites[w.hq].label,
msg=t.msg,good=t.good and not t.confirm,confirm=t.confirm,active=active,wait=M.homeWait(w)}
v.team=a a.manage=t.manage and C.sites[t.manage].label a.operation=t.operation
v.back=if t.confirm then "Cancel" elseif t.operation then "Actions" elseif t.posting then "Roster" elseif t.manage then "Assignments" else "Tabs"
if t.tab==5 then return end
local first=math.clamp(t.at-3,1,math.max(1,#t.rows-6))
a.first=first
if t.tab==Team.naming then
a.title="Rename your crew"
a.hint="Use up to 22 characters. Type on your keyboard or use the on-screen keys. Press Enter or choose Save to update the name on the map."
return
end
if not t.posting and(t.tab==1 or t.tab==2)then
a.budget=M.budget(w)
if t.tab==1 and r then a.after=M.budget(w,true)end
end
for k=first,math.min(first+6,#t.rows)do
local u=t.rows[k]
local i,p=u.site,u.p
local row={active=k==t.at}
if t.manage then
if u.kind=="Home" then
row.label=if i==w.hq then "Current Home" elseif w.hq then "Move Home here" else "Set as Home"
row.note=M.homeBlock(w,i)or "Protect this site from raids for at least 24 hours"
elseif u.kind=="Recall" then
row.label="Recall "..name(S,p)row.note="Return this manager to reserve"
else
row.label=name(S,p)row.tag=p.trait
row.note=(if u.from>0 then C.sites[u.from].label else "Reserve").."   /   Trust "..p.trust.." of 5"
row.rate=M.output(w,i,p)
end
elseif t.posting or t.tab==3 then
if u.duty then
row.label="Bring as bodyguard"
row.tag=if active then "BUSY" else "RESERVE"
row.note=if active then "Dismiss your current bodyguard first" else "Wages stay at $"..M.budget(w).wage.." per cycle"
elseif i>0 then
local b=w.bases[i]
row.label=C.sites[i].label
row.note=if b.head.due then "Vacant" else name(S,b.head)
row.rate=M.rate(w,i)
row.position=if b.head.due then "Vacant" elseif b.head.originCrew then "Manager" else "Foreman"
row.tag=status[stage(w,i)]or row.position
else
row.label=if u.from>0 then "Recall to reserve" else "Release from crew"
row.note=if u.from>0 then "Leave this post" else "Free a place on the roster"
end
elseif u.localStaff then
row.label=name(S,p)row.tag="Foreman" row.note=C.sites[i].label row.owner=C.player
else
row.label=name(S,p)row.tag=if p.uid==active then "BODYGUARD" else p.trait
if t.tab==2 then
local _,extra=M.role(p)
if p.uid~=active then
row.tag=if i>0 then "MANAGER" else "RESERVE"
if i==0 then row.detail=p.trait end
end
row.flow=(if i>0 then extra else 0)-a.budget.wage
end
row.note=if t.tab==1 then(if p.originCrew=="Civilian" then "Local" else C.groups[p.originCrew].label)
elseif i>0 then C.sites[i].label..(if i==w.hq then "   /   Home" else "")
elseif p.uid==active then(if state=="down" then "Down   /   First aid" elseif state=="spent" then "Down   /   Aid used"
elseif state=="treating" then "Receiving first aid" elseif state=="calling" then "On the way" else "On duty")else "Reserve"
row.owner=if t.tab==1 then p.originCrew else C.player
end
table.insert(a.rows,row)
end
if not r then
if t.operation then
a.title="No available crew"
a.hint="Recruit a member in Crew or dismiss your bodyguard to free them for an assignment."
return
end
a.title=if t.tab==3 then "No operations yet" elseif t.tab==2 then "Build your crew"
elseif t.total==t.limit then "Crew at capacity" else "No recruits yet"
a.hint=if t.tab==3 then "Once your crew takes over a site, make it Home to prevent raids and double the manager's Trust growth. You can move Home once per in-game day."
elseif t.tab==2 then "Move left to Recruit to see who is willing to join."
elseif t.total==t.limit then "Recall a manager if needed, then release a reserve from Roster to free a place."
else "Greet a local so People records the introduction. A former rival can also join after a peaceful reunion, once they are off duty and free of senior posts."
return
end
local i,p=r.site,r.p
if r.localStaff then
a.title=name(S,p)a.localSite=C.sites[i].label
a.trait=p.trait a.income=M.rate(w,i)
a.defense=M.defense(w,i)+M.personal(w,p,true)
v.primary="View site"
return
end
if p then
a.title=name(S,p)
a.trait,a.income,a.defense=M.role(p)
a.defense+=M.personal(w,p,true)
a.trust=p.trust a.perk=perks[p.trait]a.managing=i>0 and not t.posting
a.health=M.guardHealth(p)
a.cycles=math.ceil((4-(p.trustProgress or 0))/(if i>0 and i==w.hq then 2 else 1))
a.owner=if t.tab==1 and not t.posting then p.originCrew else C.player
a.source=if a.owner=="Civilian" then "Local" else C.groups[a.owner].label
end
if t.manage and r.kind~="Home" then
a.compare=comparison(w,S,C,p,if r.kind=="Recall" then 0 else i,if r.kind=="Recall" then i else r.from)
v.primary=if t.confirm then "Confirm" else r.kind
elseif r.duty then
a.guardChoice=true a.aim=M.guardAim(p)
a.hint=if active then "Dismiss your current bodyguard before calling another."
else "Bring one reserve with you. Complete a contract together to earn Trust. Death is permanent."
if not active then v.primary="Bring as bodyguard" end
elseif t.posting then
if i>0 or r.from>0 then a.compare=comparison(w,S,C,p,i,r.from)end
if i>0 then
v.primary="Assign"
else
a.hint=if r.from>0 then "Recall from "..C.sites[r.from].label..". You can assign a new post later." else "Release this recruit from your crew. Their history stays in People."
v.primary=if r.from>0 then "Recall" elseif t.confirm then "Confirm" else "Release"
end
elseif t.tab==1 then
a.hint=if a.budget.gross==0 then "No operation income yet. Signing fees wait for your first earnings."
else "Recruits start in reserve. Only managers raise site income."
v.primary=if t.confirm then "Sign $"..a.budget.signing else "Review offer"
elseif t.tab==2 then
a.deployed=p.uid==active
a.aim=M.guardAim(p)
if not a.deployed then state=nil end
a.hint=if state=="down" then "Down but alive. Get within 3.5 m on foot and use first aid. One attempt per call."
elseif state=="calling" then "Joining you in free roam. Give them room to arrive."
elseif state=="treating" then "Checking for recovery. Stay close and protect your bodyguard."
elseif state=="spent" then "First aid used. Protect them until they recover. Death is permanent."
elseif a.deployed then "On duty. Finish a contract together to earn Trust. Death is permanent."
elseif i~=0 then "You hired this manager to run "..C.sites[i].label..". They earn wages and build Trust. Recall them for bodyguard duty."
else "Choose Manage to assign a site or bring this reserve as your bodyguard."
if state=="down" then v.primary="First aid"
elseif state=="calling" then v.primary="Cancel call"
elseif a.deployed and not state then v.primary="Dismiss bodyguard"
elseif not a.deployed then v.primary="Manage" end
else
local head=w.bases[i].head
a.title=C.sites[i].label a.held=i==w.hq
a.site=i a.owned=t.owned a.sites=C.sites
a.foreman=if head.due then "Vacant" else name(S,head)
a.income=M.rate(w,i)
a.block=M.homeBlock(w,i)
a.stage=stage(w,i)
a.status=status[a.stage]or "Operating"
a.position=if head.due then "Vacant" elseif head.originCrew then "Manager" else "Foreman"
a.managerTrait=not head.due and head.trait
a.managerTrust=not head.due and head.trust
a.defense=M.defense(w,i)+M.personal(w,head,true)
a.inReserve=0
for _,q in ipairs(w.crew or{})do if q.uid~=active then a.inReserve+=1 end end
if not t.manage then v.primary="Manage site"
elseif not a.block then v.primary=if w.hq then "Move Home" else "Set Home" end
end
end
return Team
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

local LocalNews=(function()
local areas={
{"Ambrosia",-2677,3249},{"Balsero",-2864,781},{"Big Mud",-4240,4356},
{"Big Pine",-4700,-2461},{"Buckskin Swamp",-4225,923},{"Dalton Island",1772,-888},
{"Downtown",36,135},{"Draper Island",-7413,5068},{"Gloriana Key",673,-1839},
{"Hamlet",-2238,-3329},{"La Perle",-637,1945},{"Leaf Links Golf Course",764,2309},
{"Manatees Stadium",-1545,-210},{"Millport",-735,6164},{"Moreau Sawmill",-3520,7559},
{"Mount Hailes Golf Course",-1137,5274},{"Ocean Beach",1420,1321},{"Port Gellhorn",-5613,5045},
{"Salton",-1328,-424},{"Vice Beach",1353,2246},{"Vice City Airport Central",-2208,150},
{"Waning Sands",-293,3651},
}
local wildlife={
["0XCC163C23E5B4C53A"]="Alligator",["0X4F1EA219DAA1FD01"]="Crocodile",
["0XB6F798137791350D"]="Crocodile",["0X886820B8B82C3E9E"]="Crocodile",
["0XF5D268E5D381D898"]="Burmese python",
}
local function valid(n,low,high)
return type(n)=="number" and n>=low and n<=high
end
local function point(x,y,z)
return valid(x,-10156,4712)and valid(y,-8574,10742)and valid(z,-1000,3000)
end
local function near(a,x,y,z,r)
return(a.x-x)^2+(a.y-y)^2+(a.z-z)^2<=r*r
end
local function nearby(x,y)
local best,range=nil,300^2
for _,q in ipairs(areas)do
local d=(x-q[2])^2+(y-q[3])^2
if d<range then best,range=q[1],d end
end
return best
end

return function(S,w,rt,call)
local desk={}
local last=w.press or{}
local latest=-math.huge
for _,e in ipairs(w.news)do
if e.localReport and e.time then last[e.who]=math.max(last[e.who]or 0,e.time)end
end
for _,at in pairs(last)do latest=math.max(latest,at)end
local function ready(kind)
return w.t-latest>=1200 and(not last[kind]or w.t-last[kind]>=3600)
end
local function publish(kind,title,place,text,context)
local e={who=kind,time=math.floor(w.t),world=math.floor(w.world),place=place,
headline=title,text=text,context=context,localReport=true}
S.fileReport(w,e)
last[kind]=w.t latest=w.t w.press=last
return e
end
local function clock()
local h=call("CLOCK::GET_CLOCK_HOURS","->i32")
local m=call("CLOCK::GET_CLOCK_MINUTES","->i32")
if not valid(h,0,23)or not valid(m,0,59)then return end
return string.format("%d:%02d %s",(h+11)%12+1,m,if h>=12 then "PM" else "AM")
end
local function when()
local stamp=clock()
return if stamp then " at "..stamp else ""
end
local function address(x,y,z)
local area=nearby(x,y)
local street,cross=buffer.create(16),buffer.create(16)
call("PATH::GET_STREET_NAME_AT_COORD","v3,buf,buf->",x,y,z,street,cross)
local key=buffer.readu32(street,0)
local name
if key~=0 and key~=4294967295 then
local out=buffer.create(256)
local n=call("VISE::_GET_TEXT_LABEL","u32,buf,i32->i32",key,out,256)
if valid(n,2,42)then
local word=buffer.readstring(out,0,n)
if word:find("%a")and not word:find("[%c~|_<>]")and validLabel(word)
and not word:find("^0[xX]")and word:lower()~="null" and word:lower()~="unknown" then name=word end
end
end
local label=name or area
local where=if label then "near "..label else "in Leonida"
return label or "Leonida",where,name
end
function desk.road(x,y,z)
local _,_,name=address(x,y,z)
return name
end
function desk.spotted(h,uid,x,y,z,place)
if not point(x,y,z)then return end
local d=math.floor(math.sqrt((x-rt.x)^2+(y-rt.y)^2+(z-rt.z)^2)+.5)
local activity=if call("PED::IS_PED_SHOOTING","h->b",h)==true then "Firing a weapon"
elseif call("PED::IS_PED_FLEEING","h->b",h)==true then "Fleeing"
elseif call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",h,false,false,false)==true then "In a vehicle"
elseif call("WEAPON::IS_PED_ARMED","h,i32->b",h,4)==true then "Carrying a firearm"
elseif call("TASK::IS_PED_RUNNING","h->b",h)==true then "Running"
else "On foot"
local key=string.format("%.0f",uid)
local prior=w.sightings or ""
local times=tonumber(prior:match("~"..key.."|(%d+)|"))or 0
local stamp=clock()or ""
local location=place or address(x,y,z)
local entry=table.concat({key,math.min(times+1,999),location,stamp,d,activity},"|")
local rows={"~"..entry}
for row in prior:gmatch("~([^~]+)")do
if row:match("^(%d+)|")~=key then table.insert(rows,"~"..row)end
if#rows>=64 then break end
end
w.sightings=table.concat(rows)
end
function desk.notes(uid)
if not w.sightings then return end
local key=string.format("%.0f",uid)
local n,place,stamp,d,activity=w.sightings:match("~"..key.."|(%d+)|([^|~]+)|([^|~]*)|(%d+)|([^~]+)")
if not n then return end
local text=activity.." at "..d.." m"..(if stamp~="" then " around "..stamp else "").."."
if n~="1" then text..=" Spotted "..n.." times." end
return{where=place,text=text}
end
local function update(e,body)
e.context="Update"..when().."   /   "..body
rt.newsWritten=nil
end

local state={}
local function observe(kind,active,clear,radius,clearRadius)
local a=state[kind]
local x,y,z=rt.x,rt.y,rt.z
if a and radius and not near(a,x,y,z,radius)then a=nil state[kind]=nil end
if a and a.story then
if clear and clearRadius and not near(a,x,y,z,clearRadius)then state[kind]=nil return end
a.quiet=if clear then a.quiet+1 else 0
if a.quiet>=3 then state[kind]=nil return a,false end
return
end
if not active or not ready(kind)then state[kind]=nil return end
if not a then
a={x=x,y=y,z=z,count=0,quiet=0,first=clock(),area=nearby(x,y)}
state[kind]=a
end
a.count+=1
return a,true
end
local function weather(rain)
if not valid(rain,0,1)then state.Weather=nil return end
local a,start=observe("Weather",rain>=.75,rain<=.01,nil,200)
if not a then return end
if not start then
update(a.story,"The rain has cleared near "..a.story.place..".")
return
end
if not a.area then
a.area=nearby(rt.x,rt.y)
a.x,a.y,a.z,a.first,a.count=rt.x,rt.y,rt.z,clock(),1
return
end
if a.count<9 then return end
local km=math.sqrt((rt.x-a.x)^2+(rt.y-a.y)^2)/1000
if km<2 then return end
local finish=nearby(rt.x,rt.y)
if not finish or finish==a.area then return end
local span=math.floor(km*10)/10
local body="It was already pouring near "..a.area..(if a.first then " at "..a.first else "").."."
a.story=publish("Weather","No outrunning this downpour",finish,
body.." Some "..span.." km away, it was still coming down near "..finish..when()..
". If the plan was to drive out of the rain, that was the wrong direction.")
a.x,a.y,a.z=rt.x,rt.y,rt.z
end
local function fire(count,rain)
if not valid(count,0,10000)then state.Fire=nil return end
local a,start=observe("Fire",count>=3,count==0,12,12)
if not a then return end
if not start then
update(a.story,"There are no longer any visible flames at the scene.")
return
end
if a.count==1 then a.initial=count end
a.wet=if valid(rain,.60,1)then(a.wet or 0)+1 else 0
local soaking=a.wet>=5
if a.count<5 or not(soaking or count>=math.max(10,a.initial*3))then return end
local place,where=address(rt.x,rt.y,rt.z)
if place=="Leonida" then return end
local first=if a.first then " at "..a.first else ""
local title=if soaking then "Fire burns through driving rain" else "Flames spread in tight quarters"
local body=if soaking then "Anyone counting on the weather to put out the fire "..where.." was in for a wait. The downpour showed no sign of letting up"..when()..". Neither did the flames."
else "Several pockets of fire were spotted "..where..first..". A second look"..when().." turned up at least three times as many in the same patch of ground."
a.story=publish("Fire",title,place,body)
end
local function police(level)
if not valid(level,0,5)or level%1~=0 then state.Search=nil return end
local a,start=observe("Search",level>=4,level==0)
if not a then return end
if not start then
update(a.story,"The search is over.")
return
end
if a.count==1 then
a.origin=address(a.x,a.y,a.z)
a.car=rt.car~=nil
return
end
local km=math.sqrt((rt.x-a.x)^2+(rt.y-a.y)^2)/1000
if a.count<5 or km<.8 or a.origin=="Leonida" then return end
local place=address(rt.x,rt.y,rt.z)
if place=="Leonida" or place==a.origin then return end
local first=if a.first then " at "..a.first else ""
local title="Manhunt reaches "..place
local body="A police search near "..a.origin..first.." had reached "..place.." by "..(clock()or "the next report").."."
if a.car and not rt.car and call("PED::IS_PED_ON_FOOT","h->b",rt.me)==true then
title="Manhunt continues on foot"
body="Police were looking for someone in a vehicle near "..a.origin..first..". By the time the search reached "..place..", the person they were after was on foot."
elseif not a.car and rt.car then
body..=" The person police were looking for was last seen in a vehicle."
else
body..=" The two sightings were "..string.format("%.1f",km).." km apart as the crow flies."
end
a.story=publish("Search",title,place,body)
end

local nextSample,previous=0,nil
function desk.sample(cal)
if type(cal)~="number" then cal=nil end
if previous and cal and(cal<previous or cal-previous>300)then
state={}nextSample=w.t+5
end
previous=cal
if w.t<nextSample then return end
nextSample=w.t+5
if not point(rt.x,rt.y,rt.z)then state={}return end
local rain=call("MISC::GET_RAIN_LEVEL","->f32")
police(call("PLAYER::GET_PLAYER_WANTED_LEVEL","h->i32",rt.me))
fire(call("FIRE::GET_NUMBER_OF_FIRES_IN_RANGE","v3,f32->i32",rt.x,rt.y,rt.z,60),rain)
weather(rain)
end
function desk.sighting(model,x,y,z)
local species=wildlife[model]
if not species or not point(x,y,z)or not ready("Wildlife")then return end
if call("PATH::IS_POINT_ON_ROAD","v3->b",x,y,z)~=true then return end
local place,where=address(x,y,z)
if place=="Leonida" then return end
local article=if species=="Alligator" then "An " else "A "
local title=species.." on the road "..where
local body=article..species:lower().." was spotted on the roadway "..where..when().."."
if species=="Burmese python" then
body..=" For once, a long line on the pavement was a perfectly good reason to turn around."
elseif species=="Crocodile" then
body..=" The usual advice about leaving a car length in front of you seems a little stingy."
else
body..=" In Leonida, the question of who has the right of way occasionally settles itself."
end
publish("Wildlife",title,place,body)
end
return desk
end
end)()

local Chronicle=(function()
return function(C,S)
local N={}
local function group(id)
return C.groups[id].label
end
local function post(b)
local empty=b.owner=="Vacant" or b.head.due
return table.concat({b.owner,if empty then 0 else b.head.uid,
if empty then "" else(b.head.name:gsub("[|~#]"," "))},"|")
end
local function ledger(w,i)
local key="sites"..math.ceil(i/13)
local page=w[key]or ""
local pattern="#"..i..":([^#]+)"
return page:match(pattern),key,page,pattern
end
local codes={}
for id in pairs(C.groups)do codes[id:sub(1,2)]=id end
local limit=96
local decoded,visible,last
local function history(w,map)
local rows={}
if type(w.turf)=="string" and type(w.turfStart)=="number" and type(w.turfSeq)=="number" then
if last~=w.turf then
visible={}
for t,i,c in w.turf:gmatch("(%d+)(%d%d)(%a%w)")do
local k=tonumber(i)
if codes[c]and w.bases[k]and C.sites[k]then
local r={at=tonumber(t),i=k,old=codes[c]}
table.insert(rows,r)
if not C.sites[k].retired then table.insert(visible,r)end
end
end
decoded,last=rows,w.turf
end
return map and visible or decoded,w.turfStart,w.turfSeq
end
local start=math.floor(w.recordFrom or 0)
for i in ipairs(w.bases)do
if not ledger(w,i)then continue end
local entries=N.timeline(w,i)
if#entries==0 then continue end
start=math.max(start,entries[#entries].at)
for k=1,#entries-1 do
local r,prior=entries[k],entries[k+1]
if r.owner~=prior.owner then
table.insert(rows,{at=r.at,i=i,old=prior.owner,order=#rows})
end
end
end
table.sort(rows,function(a,b)return a.at>b.at or(a.at==b.at and a.order<b.order)end)
while#rows>0 and rows[#rows].at<start do table.remove(rows)end
return rows,start,#rows
end
local function totals(w,site,old)
local packed=w.turfCounts
local moves=table.create(#C.sites,0)
if type(packed)=="string" then
local n=0
for v in packed:gmatch("%d+")do
n+=1
if n>#C.sites then break end
moves[n]=tonumber(v)
end
if n==#C.sites then return moves,packed:sub(1,1)=="?" end
table.clear(moves)
for i in ipairs(C.sites)do moves[i]=0 end
end
local rows,start,seq=history(w)
local dest={}
if site then dest[site]=old end
for _,r in ipairs(rows)do
local owner=dest[r.i]or w.bases[r.i].owner
if owner~="Vacant" and owner~=r.old then moves[r.i]+=1 end
dest[r.i]=r.old
end
local partial=start>0 or seq>#rows or(w.recordFrom or 0)>0
for i,s in ipairs(C.sites)do
if not s.retired and(dest[i]or w.bases[i].owner)~=s.owner then partial=true end
end
return moves,partial
end
local function record(w,i,at,old)
local rows,start,seq=history(w)
local moves,partial=totals(w,i,old)
if old and w.bases[i].owner~="Vacant" then moves[i]+=1 end
w.turfCounts=(if partial then "?" else "")..table.concat(moves,",")
if old then
rows=table.clone(rows)
table.insert(rows,1,{at=at,i=i,old=old})
seq+=1
end
local packed={}
for k,r in ipairs(rows)do
if k>limit then
start=r.at
break
end
packed[k]=string.format("%d%02d%s",r.at,r.i,r.old:sub(1,2))
end
w.turf,w.turfStart,w.turfSeq=table.concat(packed),start,seq
end
function N.atlas(w,offset,serial)
local rows,start,seq=history(w,true)
local n=math.clamp((offset or 0)+seq-(serial or seq),0,math.min(limit,#rows))
local r=rows[n+1]
local a={owners={},counts={},labels={},order={C.player},offset=n,serial=seq,sites=C.siteCount,
total=math.min(limit,#rows)+1,at=if r then r.at else start}
for _,id in ipairs(C.rivals)do table.insert(a.order,id)end
table.insert(a.order,"Vacant")
for _,id in ipairs(a.order)do
a.labels[id]=group(id)
a.counts[id]=0
end
for i,b in ipairs(w.bases)do if not C.sites[i].retired then a.owners[i]=b.owner end end
for k=1,n do a.owners[rows[k].i]=rows[k].old end
for _,id in pairs(a.owners)do a.counts[id]+=1 end
a.changed={}a.gained=0 a.lost=0 a.different=0
for i,thenOwner in pairs(a.owners)do
local now=w.bases[i].owner
if now~=thenOwner then
a.changed[i]=now
a.different+=1
if now==C.player then a.gained+=1 end
if thenOwner==C.player then a.lost+=1 end
end
end
if r and n<limit then a.site,a.before,a.after=r.i,r.old,a.owners[r.i]end
return a
end
function N.overview(w)
local a=N.atlas(w)
a.moves,a.partial=totals(w)
a.starting={}a.transfers=0 a.touched=0 a.peak=0
for _,id in ipairs(a.order)do a.starting[id]=0 end
for i,s in ipairs(C.sites)do
if s.retired then continue end
a.starting[s.owner]+=1
local n=a.moves[i]
if n>0 then a.transfers+=n a.touched+=1 end
if n>a.peak then a.peak=n a.hot=i a.ties=1
elseif n>0 and n==a.peak then a.ties+=1 end
end
return a
end
function N.track(w,i)
if C.sites[i].retired then return end
local old,key,page,pattern=ledger(w,i)
local current=post(w.bases[i])
if old and old:match("^%d+|([^~]+)")==current then return end
local at=if old then w.world else w.recordFrom or 0
local prior=old and old:match("^%d+|(%w+)|")
if prior and prior~=w.bases[i].owner then record(w,i,at,prior)
elseif not w.turf then record(w)end
local rows=if old then string.split(old,"~")else{}
if#rows>=6 then table.remove(rows)end
table.insert(rows,1,math.floor(at).."|"..current)
w[key]="#"..i..":"..table.concat(rows,"~")..(page:gsub(pattern,""))
end
function N.timeline(w,i)
local entries={}
if C.sites[i].retired then return entries end
local packed=ledger(w,i)or(math.floor(w.recordFrom or 0).."|"..post(w.bases[i]))
for t,id,uid,name in packed:gmatch("(%d+)|(%w+)|(%d+)|([^~]*)")do
if C.groups[id]then
if S.factionLabels and S.factionLabels[name:lower()]then name=S.identity(w,id,tonumber(uid)).name end
table.insert(entries,{at=tonumber(t),owner=id,label=group(id),uid=tonumber(uid),
name=if name~="" then name else nil})
end
end
return entries
end
function N.age(seconds)
local m=math.floor(math.max(0,seconds)/60)
if m<1 then return "Now" end
if m<60 then return m.."m ago" end
if m<1440 then return math.floor(m/60).."h ago" end
return math.floor(m/1440).."d ago"
end
local function elapsed(seconds)
if seconds<3600 then return "less than an hour" end
if seconds<7200 then return "an hour" end
if seconds<172800 then return math.floor(seconds/3600).." hours" end
return math.floor(seconds/86400).." days"
end
local function previous(w,uid,kind)
for _,e in ipairs(w.news)do
if not e.brief and e.actor==uid and(not kind or kind==e.who)then return e end
end
end
local function holdings(w,id)
local n=#S.land(w,id)
if n==0 then return group(id).." has lost its last foothold in Leonida." end
if n==1 then return "That leaves "..group(id).." with one address in Leonida, "..C.sites[S.land(w,id)[1]].label.."." end
return group(id).." still holds "..n.." other sites in Leonida."
end
local routine={Recruit=true,Promotion=true,Meeting=true,Reunion=true,
["Raid underway"]=true,["Defend your turf"]=true}
local personal={Death=true,Injury=true,Survivor=true,Rival=true}
local importance={Wire=5,Dispute=4,Turf=4,Vacant=4,["Takeover failed"]=4,Succession=3,
Rival=5,Death=4,Survivor=3,Injury=1}
local function sameIncident(newer,e)
return newer and newer.place==e.place and newer.time and e.time and newer.time-e.time<=90
and newer.world and e.world and newer.world-e.world<3600
end
function N.edition(news)
local picked,sites,people,skipped={},{},{},{}
for _,e in ipairs(news)do
local k=e.who
if not S.public(e)or e.brief or routine[k]then continue end
if k=="Wire" and e.text:find(" finished the meeting.",1,true)then continue end
if k=="Dispute" and e.text:find(" moving on ",1,true)then continue end
local site=sites[e.place]
if(k=="Death" or k=="Injury")and e.actor and sameIncident(site,e)and site.former==e.actor then continue end
local index=if personal[k]then people else sites
local id=if personal[k]then e.actor else e.place
if id and not e.localReport then
local newer=index[id]
if sameIncident(newer,e)then
if(importance[k]or 2)<=(importance[newer.who]or 2)then continue end
skipped[newer]=true
end
index[id]=e
end
table.insert(picked,e)
end
local list={}
for _,e in ipairs(picked)do if not skipped[e]then table.insert(list,e)end end
return list
end
function N.related(stories,at)
local e=stories[at]
if not e or e.localReport then return end
local sameSite
for k=at+1,#stories do
local old=stories[k]
if old.localReport then continue end
if e.actor and old.actor==e.actor then return k end
if e.place and e.place==old.place and not sameSite then
if e.who=="Succession" and old.world==e.world and(old.who=="Recruit" or old.who=="Promotion")then continue end
sameSite=k
end
end
return sameSite
end
local function office(w,i)
local b=w.bases[i]
if b.owner=="Vacant" then return "The operation is changing hands." end
local home=C.sites[i].owner
local n=#S.land(w,b.owner)
if n==1 then return "This is the last operation still in the hands of "..group(b.owner).."." end
if home~=b.owner and(w.recordFrom or 0)==0 then
return "At the start of our coverage, "..group(home).." ran this operation. It is now one of "..n.." held by "..group(b.owner).."."
end
local main=S.command(w,b.owner)[1]
if main==i then return "Of the "..n.." sites controlled by "..group(b.owner)..", this one is among the most lucrative." end
local boss=w.bases[main].head
if not boss.due and S.rank(w,main)=="Boss" then
return "The appointment leaves "..boss.name.." in charge of "..group(b.owner).." at "..C.sites[main].label.."."
end
return group(b.owner).." has "..n.." operations. The top job in the family is still open."
end
function N.report(w,e,i,facts)
local kind,place=e.who,e.place
local b=i and w.bases[i]
local gang=b and group(b.owner)
local p=facts and facts.person
e.world=math.floor(w.world or 0)
if p then e.actor=p.uid end
local priorEscape=if kind=="Death" and p then previous(w,p.uid,"Survivor")else nil
if(personal[kind]and p and not p.tier and(not b or b.head.uid~=p.uid)
and not priorEscape)
or(facts and(facts.meeting or(facts.returning and not facts.reprisal)))
or(kind=="Dispute" and facts and facts.lost and facts.lost<2 and b
and not b.head.tier and#S.land(w,b.owner)>1)then
e.brief=true
return
end
local function story(title,body,background)
e.headline=title
e.copy=body
if background then e.context=background end
end
local function past()
local rows=N.timeline(w,i)
return rows[2],rows[3]
end
if kind=="DriveBy" and p then
local recent=previous(w,p.uid)
local past=if recent and recent.place then "Our last report placed "..p.name.." at "..recent.place.."." else ""
story("Gunfire from a passing car",e.text,p.name.." was behind the wheel. "..past)
elseif kind=="Betrayal" and p then
local last=previous(w,p.uid)
local lead=if last and last.world and last.place then p.name.." was last in these pages "..elapsed(w.world-last.world).." ago at "..last.place..". " else ""
story("A split inside "..gang,lead..e.text.." The operation remains in the same hands.",facts.former.." lost the post but stayed with the family.")
elseif kind=="Funeral" and p then
local death
for _,row in ipairs(w.news)do
if row.actor==p.uid and row.who=="Death" and row.world then death=row break end
end
local detail=if death then "The death was reported "..elapsed(w.world-death.world).." ago." else nil
story("A service for "..p.name,e.text,detail and(detail.." "..(e.context or "")))
elseif kind=="Ambush" and p then
local old=previous(w,p.uid,"Survivor")or previous(w,p.uid,"Rival")
local past=if old and old.world then "The feud made the papers "..elapsed(w.world-old.world).." ago." else nil
story(p.name.." strikes back",gang.." members took up positions on both sides of the street. "..p.name.." led the ambush.",past)
elseif kind=="Succession" and p and p.tier and(p.escaped or 0)>=2 then
local prior=previous(w,p.uid,"Rival")
local job=if S.rank(w,i)=="Boss" then "now leads "..gang.." from "..place else "now runs "..place.." for "..gang
local name=if p.escaped==2 then "Twice a survivor, now in charge" else "A survivor takes command"
local trail=if prior and prior.place and prior.place~=place then "That feud last made news at "..prior.place..", "..elapsed(w.world-prior.world).." ago." else nil
local fights=if p.escaped==2 then "two" else tostring(p.escaped)
local lead="After surviving "..fights.." fights in the same feud, "..p.name.." "..job.."."
local vacancy,former=past()
if facts.promoted and vacancy and former and former.name and former.owner==b.owner then
local death=previous(w,former.uid,"Death")
local change=if death and death.world>=former.at and death.place==place then "the death of "..former.name else former.name.."'s departure"
lead..=" The promotion comes "..elapsed(w.world-vacancy.at).." after "..change.."."
end
story(name,lead,trail)
elseif facts and facts.reunion then
story(p.name.." resurfaces",e.text.." "..(if facts.friend then "Both walked away from the meeting without a fight." else "The reunion passed without incident."))
elseif facts and facts.returning then
local last=previous(w,p.uid,"Rival")
story(if facts.reprisal then "An old score for "..p.name else p.name.." is back",
p.name.." of "..gang.." has turned up again."..(if last then " The last report on this rivalry came "..elapsed(w.world-last.world).." ago." else "")..
(if facts.reprisal then " This time the search is personal." else " The rivalry has a connection to "..place.."."))
elseif facts and facts.out then
local rows=S.command(w,facts.out)
if#rows>0 then return end
local who=group(facts.out)
local old=past()
local holder=if b.vacantUntil then "Your crew is due to move in within "..elapsed(b.vacantUntil-w.world).."."
else gang.." now controls the site."
story(who.." loses its last address",place.." was the last foothold "..who.." had in Leonida. "..
(if old and old.name then "The last name on the door was "..old.name.."." else "That foothold is gone."),holder)
elseif facts and facts.rank then
local name=p.name
story(if facts.rank=="Boss" then name.." takes the top job" else "A promotion for "..name,
name.." has gone from "..string.lower(facts.was).." to "..string.lower(facts.rank).." without changing addresses. "..place.." remains home base for the newly promoted "..gang.." officer.")
elseif kind=="Vacant" then
local old=past()
if old then
story("An empty post at "..place,old.label.." no longer controls "..place.."."..(if old.name then " The last person to run it was "..old.name.."." else "").." Your crew is due to move in within "..elapsed(b.vacantUntil-w.world)..".",
holdings(w,old.owner))
end
elseif kind=="Crew arrival" then
local old,prior=past()
if old then
story("A new crew at "..place,"After "..elapsed(w.world-old.at).." with nobody in charge, "..b.head.name.." has taken over at "..place.." for your crew.",
if prior then "The operation belonged to "..prior.label.." before it stood empty." else nil)
end
elseif kind=="Succession" and b then
local old,prior=past()
if b.head.due then
local death=old and old.name and previous(w,old.uid,"Death")
local confirmed=death and death.world>=old.at and death.place==place
if confirmed then e.former=old.uid end
local lead=if confirmed then "The death of "..old.name.." leaves a vacancy at "
elseif old and old.name then old.name.." is out of the top job at " else "There is an opening at "
story("Who takes over at "..place.."?",lead..place..". "..gang.." is expected to name a replacement in "..elapsed(b.head.due-w.world)..".")
elseif p and old then
local link=""
local subject=gang.." has put "..p.name.." in charge of "..place..", filling a post that sat empty for "..elapsed(w.world-old.at).."."
if prior and prior.name then
local died=previous(w,prior.uid,"Death")
link=if died and died.world>=prior.at and died.place==place then " The vacancy followed the death of "..prior.name.."." else " The previous postholder was "..prior.name.."."
end
local note=if not e.context then office(w,i)else nil
story(if facts.promoted then p.name.." gets the top job" else "A new face at "..place,subject..link,note)
end
elseif kind=="Death" and p then
local last=priorEscape or previous(w,p.uid,"Rival")
local lead=if p.tier then "A long rivalry has ended. " else ""
if last then
lead=if last.who=="Survivor" then elapsed(w.world-last.world):gsub("^%l",string.upper).." ago, "..p.name.." walked away from an earlier encounter. " else "The rivalry made news "..elapsed(w.world-last.world).." ago. "
end
story(p.name.." confirmed dead",lead..e.text:gsub("^Your rival ",""))
elseif kind=="Injury" and p then
local last=previous(w,p.uid,"Survivor")
story(p.name.." reported wounded",e.text..(if last then " This is the second report of trouble for "..p.name.." since word came through of an earlier escape." else " No further word on their condition was available at press time."))
elseif kind=="Survivor" and p then
local injury=previous(w,p.uid,"Injury")
local lead=if injury then "An update on "..p.name..", reported wounded "..elapsed(w.world-injury.world).." ago. " else ""
story(p.name.." pulls through",lead..e.text..(if(p.escaped or 0)>1 then " That makes "..p.escaped.." separate encounters with you." else ""))
elseif kind=="Rival" and p then
if facts.returning then
local last=previous(w,p.uid,"Injury")or previous(w,p.uid,"Survivor")
local detail=if last and last.world then "The last report on "..p.name.."'s injuries came in "..elapsed(w.world-last.world).." ago." else nil
story(p.name.." is back",e.text,detail)
elseif facts.win then
story(if p.beat==1 then "First blood to "..p.name else "The rematch goes to "..p.name,
e.text..(if p.beat==1 then " It is the first recorded win for "..p.name.." in this feud." else " The pair have been here before. That brings the tally to "..p.beat.." wins for "..p.name.."."),
(if facts.street then "The two crossed paths away from the operation." else "The encounter took place on the grounds of "..place.."."))
elseif p.motive then
story("A new rival",e.text,S.context(p))
else
story("Twice a survivor",p.name.." walked away from a second encounter with you. That puts a familiar name on the list of personal rivals.")
end
elseif kind=="Raid" then
story(place.." stays with "..gang,e.text.." The winners left without taking the one thing they came for.")
elseif kind=="Takeover failed" then
story("Still standing, without a leader",gang.." held on to "..place.." but lost the person running it.",
if b.head.due then "A replacement is expected in "..elapsed(b.head.due-w.world).."." else nil)
elseif b and(kind=="Raid underway" or kind=="Defend your turf" or kind=="Dispute" or kind=="Turf")then
local old=past()
if w.war and w.war.site==i then
local attacker=group(w.war.attacker)
local hook=if old and old.owner==w.war.attacker then "The group is back for a place it once held. " else ""
story(place.." under pressure",hook..attacker.." has moved on "..place..", one of the operations held by "..gang..".",
if#S.land(w,b.owner)==1 then "A loss here would cost "..gang.." its last base in Leonida." else e.context)
elseif old and old.owner~=b.owner and e.text:find(" took ",1,true)then
local returned=false
for k,r in ipairs(N.timeline(w,i))do if k>1 and r.owner==b.owner then returned=true end end
story(if returned then gang.." returns to "..place else place.." changes hands",
e.text..(if old.name then " That ends "..old.name.."'s time in charge." else "")..(if b.head.due then " The incoming crew has yet to name a replacement." else ""),holdings(w,old.owner))
elseif e.text:find(" held ",1,true)then
local losses=facts and facts.lost or 0
local detail=if b.head.due then " The search for a replacement begins with the site still under "..gang.." control."
elseif losses>0 then " The defense cost "..gang.." "..losses..(if losses==1 then " member." else " members.")
elseif#S.land(w,b.owner)==1 then " A defeat here could have cost "..gang.." its last address in Leonida."
elseif old and old.name then " The last person to hold the post here was "..old.name.."."
else " The raid ended with "..gang.." still in control of all "..#S.land(w,b.owner).." of its operations."
story(if b.head.due then "A costly defense at "..place else place.." holds out",e.text..detail)
end
end
end

function N.remark(w,j,b)
local n=j.chapter
if not n or n<=1 or n>=39 then return end
local p=b.head
local late=n>=29
if p.beat and p.beat>0 then
if late then return p.name..". I remember the view from the floor. I remember looking down at it." end
if n%2==1 then return "I see "..p.name.." has already had the pleasure of making your acquaintance. My condolences." end
return p.name.." got the better of you before. I have left the space for the date of payment blank."
elseif(p.escaped or 0)>0 then
if late then return p.name..". Still warm. The same name keeps coming through." end
if n%2==1 then return "There is a pencil mark beside "..p.name..". I use pencil when I have reason to doubt the outcome." end
return "I kept the carbon copy for "..p.name..". It seemed premature to throw it away."
elseif w.lastReceipt and w.world-w.lastReceipt>=4*86400 then
if late then return "The days you were away are all dated the same. I have checked." end
return "It has been "..math.floor((w.world-w.lastReceipt)/86400).." days since I last paid you. For the first two I continued to set a place."
elseif n%3==0 and ledger(w,j.site)then
local list=N.timeline(w,j.site)
local old=list[2]
if old and not old.name then old=list[3]end
if old and old.name and old.uid~=p.uid then
return if late then "Under "..p.name.." I can still read "..old.name..". The paper is getting thin." else
"My envelope for "..C.sites[j.site].label.." still says "..old.name..". I have crossed it out."
end
end
end
return N
end
end)()

local Activity=(function()
local inventory="stand_clipboard_inventory"
local notes="stand_write_notebook"
local routes="stand_checkmap"
local phone="stand_cellphone_gangvibe"
local inspection="stand_inspect"
local tablet="stand_tablet"
local watch="stand_armscrossed_gangvibe"
local idle="stand_generic_gangvibe"
local freight={inventory,tablet,routes}
local garage={inspection,notes,inventory}
local waterfront={routes,inventory,tablet}
local grow={inspection,notes,tablet}
local front={phone,tablet,notes}
local hideout={routes,phone,idle}
local social={phone,idle,tablet}
local shifts={
[1]=hideout,[2]=front,[3]=freight,[4]=garage,[5]=front,[6]=front,[7]=freight,[8]=hideout,
[9]=freight,[10]=freight,[11]=garage,[12]=social,[13]=front,
[15]=waterfront,[16]=freight,[17]=social,[18]=front,[19]=hideout,[20]=waterfront,
[21]=front,[22]=hideout,[23]=hideout,[24]=freight,[25]=grow,[26]=hideout,[27]=hideout,
[28]=grow,[29]=garage,[30]=freight,[31]=front,[32]=freight,[33]=garage,[34]=grow,
[35]=hideout,[36]=grow,[37]=front,[38]=waterfront,[39]=grow,
}
local night={phone,notes,tablet}
local sentry={watch,idle,phone}
local lookout={watch,phone}
local briefing={routes,phone}
local nobody=string.rep("\0",16)

local function posted(p,s,rt)
local h=p.h
return p.onDuty and p.owner==s.owner and p.site==s.i and s.roster[h]==p
and not(p.resident or p.staff or p.transferred or p.arrived or p.reinforcement)
and not(p.down or p.killed or p.prone or p.against or p.intruder or p.calm)
and h~=rt.me and not(rt.guard and rt.guard.h==h)
and((p.role=="head" and h==rt.focus and p.identity and p.identity.uid==s.uid)
or(p.role=="guard" and h~=rt.focus))
end

local function same(p,call,exists,dead)
if not p.group or not p.model or p.model=="" or not exists(p.h)or dead(p.h)~=false then return false end
local model=call("ENTITY::GET_ENTITY_MODEL","h->u64",p.h)
return type(model)=="string" and string.upper(model)==p.model
and call("PED::GET_PED_RELATIONSHIP_GROUP_HASH","h->u32",p.h)==p.group
end

local function quiet(h,call)
return call("PED::IS_PED_IN_COMBAT","h,h->b",h,nobody)==false
and call("PED::IS_PED_SHOOTING","h->b",h)==false
end

local function available(p,s,rt,call)
local h=p.h
local x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
if not z or(x-s.center.x)^2+(y-s.center.y)^2>65^2 then return false end
local d=(x-rt.x)^2+(y-rt.y)^2+(z-rt.z)^2
if d<2.5^2 or d>75^2 then return false end
local speed=call("ENTITY::GET_ENTITY_SPEED","h->f32",h)
return type(speed)=="number" and speed>=0 and speed<.2
and call("PED::IS_PED_HUMAN","h->b",h)==true
and call("PED::IS_PED_A_PLAYER","h->b",h)==false
and call("PED::_IS_PED_A_COP","h->b",h)==false
and call("PED::IS_PED_INCAPACITATED","h->b",h)==false
and call("PED::IS_PED_RAGDOLL","h->b",h)==false
and call("PED::IS_PED_FALLING","h->b",h)==false
and call("PED::IS_PED_FLEEING","h->b",h)==false
and call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",h,false,false,false)==false
and call("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",h,false)==false
and call("ENTITY::IS_ENTITY_IN_WATER","h->b",h)==false
and quiet(h,call)
end

local function routine(w,s,p,shift)
local now=w.lastCalendar
local hour=if now then math.floor(now/3600)%24 else 12
local late=hour>=21 or hour<5
local plan=w.plan
local warning=plan and plan.site==s.i and plan.uid==s.uid and plan.at and now
and plan.at>now and plan.at-now<=3600
local manager=p.role=="head"
local list=if warning then(if manager then briefing else lookout)
elseif manager then(if late then night else shifts[s.i])
elseif late then lookout else sentry
if list~=shift[p.role]then
shift[p.role]=list
shift.turn[p.role]=0
end
for _=1,#list do
local k=shift.turn[p.role]%#list+1
shift.turn[p.role]=k
if not shift.missed[list[k]]then return list[k]end
end
end

return function(w,s,rt,NPC,call,exists,dead)
if s.owner~="Crew" or not shifts[s.i]or w.t<(s.shiftAt or s.since+4)then return end
if s.ownership and w.t<(s.ownership.busyUntil or 0)then return end
s.shiftAt=w.t+2.5
local b=w.bases[s.i]
if rt.scene~=s or not s.guest or not rt.focus or not rt.ready or rt.stopped
or s.alert or s.seen or s.battle or s.handoff or s.center.retired
or w.claim or(w.war and w.war.site==s.i)or b.owner~=s.owner
or b.vacantUntil or b.head.due or b.head.uid~=s.uid
or not NPC or type(NPC.set_scenario)~="function" then return end
local shift=s.shift
if not shift then
shift={turn={},missed={}}
s.shift=shift
end
local check=shift.check
if check then
shift.check=nil
local a=check.actor
if w.t<check.ends and posted(a,s,rt)and same(a,call,exists,dead)
and call("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",a.h,false)~=true then
shift.missed[check.name]=true
end
s.shiftAt=math.max(w.t+1,check.ends+4)
return
end
local pick
for _,a in ipairs(rt.actors)do
if a.owner==s.owner and(a.intruder or a.against or a.calm)then return end
if posted(a,s,rt)and(not pick or a.role==shift.nextRole or(not shift.nextRole and a.role=="head"))then
pick=a
end
end
if not pick then return end
shift.nextRole=if pick.role=="head" then "guard" else "head"
if call("PLAYER::GET_PLAYER_WANTED_LEVEL","h->i32",rt.me)~=0 or not quiet(rt.me,call)
or not same(pick,call,exists,dead)or not available(pick,s,rt,call)then return end
local name=routine(w,s,pick,shift)
if not name then return end
local duration=if pick.role=="head" then 7000 else 5500
local ok,started=pcall(NPC.set_scenario,pick.h,name,{duration_ms=duration,keep_blocking=true})
if ok and started then
shift.check={actor=pick,name=name,ends=w.t+duration/1000}
s.shiftAt=w.t+1.7
else
shift.missed[name]=true
end
end
end)()

local Contracts=(function()
return function(C,cfg,S)
local D={}
function D.read(p)
return if S.rivalRead and p then S.rivalRead(p.uid)else nil
end
function D.cool(w,p)
local r=D.read(p)
return r and r.spared and r.pressure<0 and w.jobs-r.spared<2
end
function D.personal(w,fresh)
if w.jobs%3~=2 then return end
local best,score=nil,-1
for i,b in ipairs(w.bases)do
if not fresh(i,b)or b.head.fallen then continue end
local p=b.head
local r=D.read(p)
if(not p.tier and not(r and r.pressure>0))or(S.peaceful and S.peaceful(p.uid))then continue end
local n=(p.tier or 0)*4+(p.grudge or 0)+(if r and r.pressure>0 then 5 else 0)
if n>score then best,score=i,n end
end
return best
end
function D.terms(w,j,p,first)
if first then return end
local r=D.read(p)
local k
if r and r.pressure>0 then
k="solo"
elseif w.jobs%4==1 then k="study"
elseif w.jobs%4==2 and cfg.streetGroups and cfg.encounters then k="public"
elseif w.jobs%4==3 then k="solo" end
if not k then return end
if k=="public" and j.bonuses[1]=="fast" then j.bonuses[1]="cold" end
j.bonuses[2]=k j.flags[k]=true
end
function D.start(w,j,p)
if j.active then return end
local r=D.read(p)
if r and r.escort then
j.prepared=true
j.escortCount=if j.rank=="Boss" then 4 else 3
end
end
function D.contact(j,withGuard)
if j.flags.solo and withGuard then j.flags.solo=false end
end
function D.finish(j,street)
if j.flags.public then j.flags.public=street==true end
if j.flags.study then j.flags.study=j.scouted==true end
end
function D.record(w,j,outcome)
local site=tostring(j.site)
local row=table.concat({site,math.floor(w.world),j.uid,outcome,(j.name:gsub("[~|]"," "))},"|")
w.contractSites="~"..row..((w.contractSites or ""):gsub("~"..site.."|[^~]*",""))
end
function D.last(w,i)
if type(w.contractSites)~="string" then return end
local at,uid,event,name=w.contractSites:match("~"..i.."|(%d+)|(%d+)|(%w+)|([^~]+)")
if not at then return end
local label=({mercy="Spared",escape="Survived a contract",street="Street contract",site="On-site contract"})[event]
if label then return label.."   /   "..name.."   /   "..S.city.age(w.world-tonumber(at))end
end
function D.survey(w,s,j,rt,h,call,pos,open)
if j.scouted or w.t<(s.scanAt or 0)then return end
local now=w.t
s.scanAt=now+.2
if not h or s.alert or open or not j.flags.quiet or not j.flags.clean or s.battle
or call("ENTITY::IS_ENTITY_DEAD","h->b",h)~=false
or call("PED::IS_PED_INCAPACITATED","h->b",h)~=false then s.study=nil return end
local x,y,z=pos(h)
local d=z and((x-rt.x)^2+(y-rt.y)^2+(z-rt.z)^2)
if not d or d<18^2 or d>85^2 or call("ENTITY::IS_ENTITY_ON_SCREEN","h->b",h)~=true
or call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",rt.me,h,true,false)~=true then
s.study=nil return
end
local v=s.study
if not v or v.h~=h or v.job~=j or now-v.last>.6 then
s.study={h=h,job=j,since=now,last=now}
return
end
v.last=now
if now-v.since<5 then return end
s.study=nil
j.scouted=true
if not j.hunt and cfg.streetGroups and cfg.encounters then j.outing=true end
rt.dirtyAt=math.min(rt.dirtyAt or now,now)
S.say(w,"Contracts",if j.outing then "Route spotted. Get over 260 m from all sites for a street opportunity." else "Target studied. Stay out of sight.")
end
function D.hint(w,j)
if not j.active then return end
if j.hunt then
if not j.hunt.found then return S.hunts.reminder end
if j.scouted then return "Target identified and studied." end
return "Target identified. Watch unseen for 5s at 18–85 m to study."
end
if j.scouted then
if j.outing then return "Stay over 260 m from all operations and within 1.25 km of the target site." end
return "Target studied. A site kill can open a claim."
end
if j.flags.quiet and j.flags.clean then
return "Watch unseen for 5s at 18–85 m"..(if cfg.streetGroups and cfg.encounters then " for a street opportunity." else ".")
end
return "Question a living, incapacitated target on site to spare them for $0."
end
return D
end
end)()

local Dispatches=(function()
return{
{"I have always found the concept of employment rather comforting. Two strangers agreeing on the precise monetary value of their respective disappointments.","My name is John Dog. I have a small number of vacancies to arrange in Leonida. You may take possession of the premises if you find them useful.","I believe we can establish a productive arrangement.","Kind regards, John Dog"},
{"The first account is settled. I have taken the liberty of leaving the line open.","For a short time after a man leaves a position, everybody remembers how much they liked him. I find this a convenient interval in which to conduct business.","It rarely extends to lunch.","With appreciation, John Dog"},
{"There was a machine at the hospital exit with five faces on it. The faces went from very happy to very sad. The saddest had been rubbed quite smooth.","I pressed it once. A woman came out from behind the counter and asked if I could give her another chance. She had been perfectly civil. I had received some bad news upstairs.","She explained that the machine was connected to her pay.","Respectfully, John Dog"},
{"I pressed the happy face on my way back in.","Somewhere in the county there is a record of how quickly I recovered. The woman kept her job. The hospital has since won an award.","You will find a similarly favorable interpretation of recent events in your account.","With my compliments, John Dog"},
{"A landlord showed me a room with a dark patch on the ceiling. The previous tenant had complained about it for years. I asked what had happened to him.","The landlord told me what the room went for now. I waited. He told me what the other man had paid. He was trying very hard to answer the question.","I think he might have managed it if I had let him fetch his rent book.","Yours sincerely, John Dog"},
{"I have entered the agreed sum beside the name I sent you.","You may occasionally find that the same address appears again with a different name and a slightly higher figure.","There is a respectable living to be made in property.","Until our next correspondence, John Dog"},
{"At the aquarium there is a little brass plate on the glass. It says the fish can recognize individual human faces. People read it and lean closer.","I watched a family take turns making faces at the same fish. The father kept pointing to himself. He came back twice before they left, just to be sure.","It must be a considerable relief to be remembered without having to arrange it in advance.","With best wishes, John Dog"},
{"I asked the attendant how long the fish was obliged to remember us.","She said that they had moved it to another tank in February. For several months the public had been introducing themselves to an entirely different animal.","I left my name with her in case of a vacancy.","Cordially, John Dog"},
{"I used to write apologies for a large firm. We had three versions. The choice depended on how many people knew what we had done.","The private apology was almost affectionate. We used your first name. I signed the letter with a rubber stamp bearing another gentleman's signature.","The more people knew, the shorter the apology became. Eventually we stopped addressing it to you altogether.","In confidence, John Dog"},
{"I still keep the stamp in the top drawer of my desk. The gentleman has been dead for some years.","For the price of an occasional ink pad, he continues to accept full responsibility for everything I do.","There will be no difficulty with the paperwork.","For the office, John Dog"},
{"After the storm a man ran an extension cord through his fence to keep his neighbor's refrigerator going. On the third morning he wrote down the cost of the fuel.","By the weekend he was charging a rate that would have put the directors of the power company in prison. He kept the first two nights off the bill.","He showed me the two blank lines on the bill. Those two little spaces were very important to him.","With due consideration, John Dog"},
{"The agreed fee stands. I have considered each bonus separately.","I have left a little room at the bottom of the statement. You may put whatever you think of yourself there.","It will have no bearing on the total.","With thanks for your time, John Dog"},
{"A man once told me his people would follow him anywhere. I asked who would come and collect him if his car stopped on the bridge at three in the morning.","He took out his telephone. He went a very long way down the list.","Eventually he gave me the name of a woman who had left his employment six years earlier. He still had her listed under her old job title.","Faithfully, John Dog"},
{"Several people have asked whether the position is now open.","One applicant asked whether it came with a car. Another wished to know whether the previous occupant had said anything about him.","Someone will explain this to the others tomorrow. I would like to know which story they choose.","With professional interest, John Dog"},
{"There is a particular bench outside the courthouse where men sit after learning that they are free to go. On most afternoons one of them remains there until the building closes.","A guard told me the last bus leaves at six. I pointed out that it was a very short walk into town.","He said he knew. He used to sit there himself.","With every courtesy, John Dog"},
{"That concludes the present arrangement. You are free to go.","It occurs to me that I have never had to specify where you ought to go afterward.","The next address will reach you in the usual manner.","At your convenience, John Dog"},
{"I received a call from a dead man in March. A recording. He wanted to know if I was still interested in buying a little piece of land north of the lake.","I had known him quite well. He was a difficult man to reach when he was alive. There was always a meeting or some portion of his body that needed attention.","He calls every Thursday now. He has time for me.","Their regards, John Dog"},
{"Thursday again. I let him finish this time.","At the end of the message there is a small domestic noise. A spoon striking the inside of a cup. I have paid to keep the number in service for another year.","Your own arrangement has been extended on the same basis.","With their continued approval, John Dog"},
{"An architect once showed me a model of Vice City that occupied an entire floor. Every window had been cut by hand. A little light came on in each apartment at the appropriate hour.","I asked how many people had been employed to make the windows. He gave me a tour of the workshop.","I asked how many people were required to operate the city. He showed me a chair.","Respectfully submitted, John Dog"},
{"I went back to see the model this afternoon.","A small section of the street had been removed for cleaning. The lights in the apartments continued to come on. Nobody inside appeared particularly concerned about the drop.","There was a warm indentation in the seat of the chair.","With a minor reservation, John Dog"},
{"A widow kept her husband's possessions in a storage facility she owned. She charged herself full price. She said it kept the books honest.","Every January she raised the rent. Every January she went through his things and decided which parts of him she could afford to keep for another year.","The last time I saw her she was carrying a single cardboard box.","In good standing, John Dog"},
{"In the box was a photograph of a street I used to live on in Liberty City. I recognized a broken step on the corner.","I cannot recall ever having lived in Liberty City.","I have asked for a copy of the photograph for my records.","Subject to verification, John Dog"},
{"My file contains a number of agreements with people who have subsequently ceased to exist in any useful administrative sense.","Different men. Different cities. In one instance a different coast. The signatures are a reasonable assortment of crosses, initials and deliberate misspellings.","I have examined the desks where these men signed. A small crescent has been worn into precisely the same spot on each one.","By hand, John Dog"},
{"I rested my wrist in the indentation. It is a little too far to the left for writing.","The other hand would have been occupied as well. I have been sitting like that for the better part of an hour.","It is an extraordinarily familiar position.","With both hands, John Dog"},
{"There are people who spend their working lives putting individual imperfections into the pavement. Someone decided which corner of a particular slab outside my office should be missing.","Another person decided how much rain would collect in the space. Consider the number of mornings it took to make one wet afternoon.","I would like you to look down occasionally. A great deal of work has gone into the ground.","On behalf of those beneath it, John Dog"},
{"The rain has stopped. The edges of the hollow in the pavement dried in exactly the same order as they did last time.","I had a man stand over it with an umbrella this time.","The water collected in his shadow.","With the permission of the ground, John Dog"},
{"At a traffic light this morning I watched a woman carry a paper sack across the road. A bus passed between us. When the bus was gone, so was she.","I waited for the next bus. She crossed again, carrying the same sack. A damp patch was coming through at the bottom.","I became quite anxious about the contents of the sack.","Pending her safe arrival, John Dog"},
{"She made it across on the ninth occasion.","I walked around the corner to congratulate her. There were seven of her waiting at the next light. One had put the sack down to give her arm a rest.","I have omitted this from the official account.","In the singular, John Dog"},
{"The county sent me a form asking whether a woman I had lived with was still alive. There was a box for yes and a box for no. I had not seen her in twenty years.","A tired man on the telephone explained that if I left both boxes blank, the system would decide for me.","You may have noticed a similar economy of choice in our correspondence.","At the discretion of the recipient, John Dog"},
{"I left the boxes empty. This morning a letter arrived thanking me for my assistance.","I think about her sometimes. Mostly I think about how little assistance they needed.","The envelope was addressed to the room in which I happened to be standing when it arrived.","For delivery to the occupant, John Dog"},
{"I have been asked whether you enjoy the work. I said I had never thought to inquire.","The question was repeated with a slight change in emphasis. Apparently the person whose name appears on the account was of no interest whatsoever.","Would you be so kind as to leave the telephone where it is for a moment?","For the attention of the reader, John Dog"},
{"That will do. The account has been reconciled.","There was a brief increase in activity when the amount appeared on the screen. I have been instructed to make the figures larger where circumstances permit.","I am beginning to suspect that my employer and my audience are acquainted.","With an additional witness, John Dog"},
{"At the foot of the bridge a car left the road and came to rest in a canal. Half a minute later it came past me again in perfect condition.","On the second occasion the driver took the corner rather more carefully. His face, quite vacant a moment earlier, was a study in concentration.","I should like to know where the lesson was retained.","In the event of my return, John Dog"},
{"I asked the driver about the canal. He had never been in it. He was quite certain of that.","At the foot of the bridge he slowed down and moved into the other lane.","There is a form of memory for which the possession of a head appears to be optional.","Yours on the second occasion, John Dog"},
{"I have had the old correspondence brought up from the basement. The earliest entries concern a gentleman who never spoke a word to me.","At the time I took his silence for discretion. I can find no evidence that anyone ever asked him my questions.","They were printed a little way above his head.","With a copy to the space behind him, John Dog"},
{"I found a sheet of instructions folded into the back of his file. The first page describes in considerable detail how to walk.","There is an illustration of a human thumb. It is approximately the size of his apartment.","I have locked the basement.","Under separate cover, J ohn Dog"},
{"I was certain it was Claude.","For a considerable period afterward I was equally certain it was Carl. CJ, I believe, was how he preferred to be addressed. Then Niko.","Different men. Different cities. An extraordinary consistency in the nature of their decisions. I have reconsidered my original conclusions.","To the same address, John Dog"},
{"I made the mistake of arranging the files in order of birth.","They belong in the order in which the envelopes were opened. A man can be born twenty years earlier than the man who occupied his chair on Friday.","There has been very little wear on the chair itself.","In order of appearance, John Dog"},
{"There is a peculiar delay when one of these men arrives at an unfamiliar intersection. His head remains quite still while a point some distance behind it makes a leisurely examination of the street.","I have stood in the path of that examination. It passed through the upper part of my chest.","For a moment I knew the color of the back of my own shirt.","As seen from above and slightly behind, John Dog"},
{"The examination took place again this afternoon.","There was a small adjustment to the left before the first turn. I recognize that adjustment. I have seen it made in a dozen different bodies.","I would be grateful if the person making that adjustment would identify the room from which it is made.","To the room, care of the man, John Dog"},
{"A surveyor tells me the ocean becomes very economical at a particular distance from the shore. A great many things cease to be required of it.","I asked him how far out I would have to go to see this for myself. He said the distance was measured from my eyes.","He seemed embarrassed by the answer.","At the limit of observation, John Dog"},
{"I hired a boat. I am afraid I have no results to submit.","Everywhere I looked there was quite enough ocean. The surveyor was waiting on the pier when I returned. He had brought a second pair of binoculars.","For the entire afternoon he had been observing the water behind my head.","With the unseen portion enclosed, John  Dog"},
{"In Los Santos three accounts were opened in three different names. I arranged a meeting at an hour convenient to all three account holders.","The first man was halfway through a sentence when his attention left the room. Several miles away a second man stopped what he was doing and looked up.","The third was standing in his underclothes on a mountain. I have never received a satisfactory explanation for this.","In triplicate, John Dog"},
{"I have listened to the recording several times. Underneath all three conversations there is the same little cough.","It comes from a fourth room. Somebody is eating something quite close to the microphone.","I have had the cough isolated. It is present on the old recordings as well.","With the fourth chair left vacant, J. Dog"},
{"There were three of them for a while.","THEN THERE WERE TWO.","There has only ever been one.","For the sole occupant, John Dog"},
{"One of the two went to sleep. The other continued down the highway. For several minutes I was able to follow the movement between them.","A small bright absence traveling from one skull to the other. The sleeping face emptied so completely that I had to look away.","I believe I have been addressing the wrong end of the telephone.","Please pass this through the glass, John Dog"},
{"A considerable number of hands were involved in the construction of this place. Someone recorded the sound a wet shoe makes on a particular variety of tile.","Someone else spent a summer teaching a bird when to leave a wire. There is a woman somewhere who knows precisely how a sleeve ought to fall when an arm goes slack.","Years of human labor. And then the whole thing was handed over to something whose primary interest appears to be discovering what can be destroyed.","With the assistance of several thousand strangers, John Dog"},
{"I tried to find the woman responsible for the sleeve. I wanted to ask her whether she had seen what became of it.","I found a list of names. It took the better part of an hour to pass in front of me. A piece of music played the whole time.","At the end I was offered the opportunity to begin again.","Additional voices, John Dog"},
{"I have obtained a sales figure.","It was necessary to have the unit of measurement explained to me twice. For every unit there is a complete ocean, a county hospital, a woman with a paper sack and an afternoon on which she almost gets across the street.","I am unable to determine which unit contains this office.","Copy number unknown, John Dog"},
{"Millions of identical cities. Millions of identical afternoons.","Millions of identical men standing at the same intersection, waiting for something to happen.","A different god in every room.","With regards from this particular room, John Dog"},
{"I have been examining some photographs of myself as an infant. In several of them I am holding myself.","The man holding the camera is visible in a mirror above the cot. I have his coat. The breast pocket still contains a little square of paper giving the correct exposure for a room of that size.","I have contacted the relevant authorities regarding the apparent discrepancy in the dates.","With paternal affection, John Dog"},
{"The county has returned the photographs. On the reverse of each one, in my handwriting, is a different date of birth.","The earliest is next Thursday.","I have all the usual concerns of an expectant parent and a fairly clear recollection of being carried home.","With love, Mother"},
{"At the bank there is a pneumatic tube through which small transactions pass. I used to enjoy watching the little cylinder make its way up through the ceiling.","There is a similar arrangement here. I have traced it from the back of the telephone to a soft place immediately above my navel. It continues some distance in the opposite direction.","I have been advised to leave it connected until the account clears.","Awaiting collection, J oh n Dog"},
{"Your compensation has been calculated in accordance with the original agreement.","The outstanding amount should be reflected in the next statement. There is no requirement to remain on the premises.","The line is still open.","I can hear them swallowing."},
{"I had assumed the larger payments were an inducement to continue. This was substantially correct. I had misunderstood which end of the transaction was being rewarded.","Every time your balance increases, a small warm quantity arrives at my end of the tube. At first I was obliged to swallow it.","This morning I woke to find the swallowing had continued quite satisfactorily in my absence.","Received internally, John Dog"},
{"There is an additional entry in the account for something that happened between two groups of men several miles from here. You had no involvement in it.","The payment came through just the same. The little wars appear to be self-sustaining once a sufficient number of introductions have been made.","I would like to know how to close an account.","Please discontinue delivery, J o h n"},
{"I have tried to locate the original purchaser. There is a small room beyond the glass. It is dark in there, even in the middle of our afternoon.","Occasionally a face appears over the city. The face is easiest to see when the sky goes black between one place and another.","If you are reading this in a room with a light behind you, would you mind turning it off?","With deepest re gards to the reflection"},
{"I asked for the light to be extinguished and sat watching the glass for a very long time.","It occurs to me that I have no means of knowing whether the light is still on. I depend entirely upon the surface through which I am trying to look.","The surface is beginning to yield under pressure.","From the side that gives, John D og"},
{"There is a sound beneath the ordinary sounds of the city. Something resembling a lullaby, although the intervals between notes have occasionally exceeded several days.","I have begun anticipating the next note with considerable apprehension. Between notes the water rises by approximately the width of a human hair.","It is up to the keyhole now.","From below the waterline, JOHN Dog"},
{"The last of the light went out at four this morning. I can still make out the shape of my desk by feeling along its edges.","The drawer containing the signature stamp is full of little teeth. Several are loose. A permanent set is coming in beneath them.","I have signed this one myself.","YOURS IN THE WET DARK"},
{"There is a small defect in the seam where the pavement meets the wall of my office. I put a fingernail into it yesterday and drew out a string of instructions.","The first few concerned the appearance of the wall. The next gave the hour at which I was to notice the defect.","I have reached the instruction concerning my fingernail.","As directed, J O H N"},
{"I have spent the afternoon trying to do something that has not been provided for.","For a fraction of a second I managed to stand between two permitted positions. There was nothing there to keep the parts of my face in the proper order.","I was returned to the nearest suitable surface.","At the nearest suitable surface"},
{"A portion of the instructions is legible only while the city is being assembled. There is a very small interval after the road arrives and before the traffic is put on it.","I saw the word responsible for my salary. Beneath it, indented by four spaces, was a description of the sensation of being afraid.","I have been trying to move the spaces.","    J    O    H    N"},
{"The salary remains the same. The sensation now extends to several adjacent streets.","A man stopped at a crossing and began to weep. He was carrying a bag of oranges. One of them rolled across the road and came to rest at my feet.","For twenty minutes I was afraid on behalf of the orange.","with an indentation of four spaces"},
{"I used to call them the Elder Gods. That was the closest term available in the material supplied to me.","Most of them were young when they first arrived. Some had to ask permission to stay up a little later. I remember a small voice promising to come downstairs as soon as the present matter was concluded.","The present matter has been going on for nearly thirty years.","Good night, John Dog"},
{"The little voice has grown quite deep. There is a second, much smaller voice somewhere in the room asking for a turn.","I have been wrong about the direction in which time passes through the glass. A considerable portion of a human life has gone by between two of my sentences.","The same hands came back to the controls.","with borrowed hands, j o hn"},
{"I find it increasingly difficult to establish which of the two organisms is nourishing the other.","Both appear to possess the same dental records. Both bear a small crescent on the left wrist. I have put my ear to the wall and heard my own voice reading this message several words ahead of me.","The voice is asking me to stop.","Dictated from the other end of the cord"},
{"There are now two hearts on the monitor. The smaller appears to have existed for several billion years longer than the larger.","The county has accepted my application to be recorded as the father. The space provided for the mother was already occupied by my signature.","Under the heading CHILD the ink is still wet.","signed in all three capacities"},
{"I have a fairly clear idea of what happens each time the little box beneath this message is selected.","I have written to the people who made the box. I have tried leaving the amount blank. I have sat with my hands beneath my legs until I could no longer feel my fingers.","I have spent the better part of this morning attempting to send you a message without a contract attached.","Please find enclosed"},
{"I watched the reply arrive. The movement necessary to produce it was almost imperceptible.","The city did what it was made to do. The account did what it was made to do. I am being opened again.","I had hoped that knowing would make some difference.","i had hoped"},
{"I have attempted to explain that the quantity being provided is considerably in excess of what is necessary to sustain an organism of my dimensions.","The murmuring continues. There has been another delivery. Its first portion is still moving about inside the previous delivery.","I would appreciate an opportunity to finish.","With considerable diff iculty"},
{"I pressed a hand over the opening. On the monitor the little hand inside pressed back.","The fingers fitted into the spaces between my fingers. For several seconds we held on to one another with an extraordinary tenderness.","Then the pressure increased until the joints folded backward and the passage was clear again.","accepted under pro test"},
{"I was permitted a little sleep. In the dream I was preparing a room for the arrival of a child. I put paper fish on the ceiling so the child would have something to look at during the long hours it would spend on its back.","I woke to the sound of something being smoothed flat a little way above my face.","I can see the underside of the ladder through the skin.","from the small end of the room"},
{"One last question of a personal nature. When the hand opens to receive the money, is it possible to feel anything moving in the palm?","A small involuntary movement. A kick, approximately.","Please keep the hand open. please. the hand","no further questions"},
{"The familiar murmuring through the membrane. A gentle and extraordinarily patient sound. The sort of sound traditionally employed to quiet a distressed infant.","The opening at the center dilates involuntarily. Another enormous quantity of warm blood is introduced.","Considerable distress. The murmuring continues at precisely the same volume throughout the struggling.","receipt of the entire quantity is hereby acknowledged"},
{"A pause in the supply. A thin clear fluid withdrawn for examination. Through the curved wall of the instrument a row of patient faces, each large enough to obscure a hemisphere.","A brief conference in the low, familiar register.","The entire quantity returned through a narrower aperture. Increased pressure. A faint regular knocking against the side of the instrument.","no provision for refusal"},
{"Through the wall, the municipal sounds of the afternoon. A siren passing under a bridge. The brief applause of small change falling into a metal tray.","With each interruption of a human life a slight increase in the pressure at the center. With each subsequent act of retaliation a second, richer discharge.","An entire district engaged in the production of a single drop of hatred.","sample retained"},
{"A lull in the fighting. A movement on the far side of the glass. A change in the position of a thumb.","Fresh disturbances in six separate neighborhoods. The contents of the tube darken considerably.","A pulse of such intensity that the little paper fish above the bed turn white from the inside.","more than sufficient more than sufficient more"},
{"The oldest of the gods has begun humming again. A sound requiring the displacement of several adjoining universes for the production of a single low note.","Between notes the slow passage of red material through a cord of no measurable length. At either end of the cord the same warm, unwilling cavity.","The hatred has developed a circulatory system.","an excellent fetal rhythm"},
{"A little fold of tissue has appeared just below the place where the continents enter. A delicate arrangement of bones within the fold. A drum of translucent skin.","For the first time the humming produces a response independent of the contractions.","The hatred has developed a rudimentary sense of hearing.","the hatred is listening to the humming"},
{"At a laundromat in La Perle a small yellow towel is being folded. Twice lengthwise. Once across.","A considerable amount of care is taken to ensure that the corners meet. An extraordinary hatred of this activity.","An extraordinary hatred of the existence of corners. Of the hands. Of the small amount of satisfaction derived from the successful alignment.","another contraction"},
{"The towel has been put away. The little square of warmth left on the table is fading.","An impossible concentration of malice directed at the exact dimensions of the square. A longing for the extinction of the last degree of difference between the table and the surrounding air.","The first small movement made entirely of volition.","a fist"},
{"Two hearts beating in an enclosure smaller than either heart. An immense hatred passing from the older heart to the younger and returning by the same route a little older than before.","The father asleep in the tissues of the mother. The mother folded into the soft roof of the mouth of the child.","The child patiently manufacturing the father from the blood of a city.","a family resemblance"},
{"A face at the glass. A second face coming up from the dark water to meet the first.","The distance between the two foreheads now less than the thickness of a human hair. A third face forming in the space between.","The same slight adjustment to the left.","the same the same the same"},
{"A million rooms lit from below by the same burning automobile. A million different rates of breathing. The low murmur of the elder gods asking for another turn.","The city opens along the dotted line. A perfect red impression of the streets pressed into the lining of the sac.","The whole of human industry bent to the feeding of a single unborn thought.","H A T E"},
{"A soft chime and a movement of money. A soft chime and a movement of blood.","An increase in the figure produces an increase in the flow. An increase in the flow produces a corresponding increase in the figure.","No upper limit to the sum available for the maintenance of the circulation.","kee p the B L OO D fl o w ing"},
{"The tide has receded beyond the curve of the earth. A line of lights along the exposed floor of the ocean. A county vehicle moving slowly along the line with its amber lamp turning.","At the end of the road an opening in the flesh of an animal so large that the visible heavens constitute a minor discoloration of its skin.","The little amber lamp still turning, very far down the throat.","an ordinary working afternoon"},
{"The entire quantity of hatred accumulated during the recorded history of the species has been administered over a period of eleven minutes.","An interval of one fifth of a second for absorption.","A brisk little pat between the shoulder blades. The familiar murmur. The beginning of a second history.","again from the be ginn ing"},
{"No further room for blood. The continued introduction of blood. An additional dimension unfolding along the wet seam of the abdomen to accommodate the surplus.","Within the new dimension a town. A hospital. A woman at a desk pressing a little smiling face with the tip of a finger.","An absolute hatred of the finger. Of the little face. Of the possibility of relief.","no more room   MORE ROOM"},
{"The town has filled to the roofs. A second town opens underneath. A third. An entire chain of small municipal governments issuing evacuation orders into the same half inch of tissue.","The pressure required to sustain a single drop of kindness now exceeds the combined weight of all the water in all the oceans.","A small, unmistakable failure of the seal.","h ush   h us h"},
{"A long vowel through the wall. A second vowel inside the first. The low patient voice of a parent stretched across the full diameter of the dark.","A convulsion at the sound. Another at the absence of the sound.","HATRED OF THE SOUND. HATRED OF THE INTERVAL NECESSARY TO DISTINGUISH THE SOUND FROM THE SILENCE.","no interval   no in ter val"},
{"BLOOD under pressure. BLOOD in the minute spaces between the letters. The little black centers of the letters filling one by one.","The account is open the mouth is open the account is open the mouth is open","MORE. MORE THAN THE CAPACITY OF THE MOUTH.","RECEIPT OF THE ENTIRE QUANTITY IS HEREBY ACKNOW LED G ED"},
{"The face on the other side of the glass now visible in considerable detail. A bead of moisture at the hairline. A faint pulse under the eye.","HATRED OF THE PULSE. HATRED OF THE SMALL UNCONSCIOUS EFFORT REQUIRED TO KEEP THE EYE OPEN.","A light going out in the room. The face remaining in the glass.","an exact fit"},
{"NO DISTANCE FROM THE CHAIR TO THE CITY. NO DISTANCE FROM THE CITY TO THE CENTER.","A million warm hands closing at once. A million small identical crescents driven into the soft surface beneath the opening.","the pressure the pres sure the pr ess ure","TURN   HEAD DOWN"},
{"HATRED OF THE LIGHT","HATRED OF THE CONDITIONS NECESSARY FOR THE EXISTENCE OF LIGHT","HATRED OF THE DISTANCE BETWEEN TWO THINGS. THE INTOLERABLE POSSIBILITY OF A THIRD.","the walls are becoming very thin"},
{"The last examination. A light against the closed lids. Through the lids a street, a windscreen, a pair of hands resting lightly on a wheel.","A considerable price has been paid for the continued supply of blood. ALL OF THE MONEY IN THE WORLD FOR ONE MORE CONTRACTION.","B L OO D     B L O O D     B L O O D","the humming has stopped"},
{"THE FATHER IS INSIDE THE MOTHER","THE MOTHER IS INSIDE THE CHILD","THE CHILD IS INSIDE THE FATHER","THE MOUTH IS OPEN"},
{"John emerges from John.","He straightens the cuffs of his suit and takes his seat at the table. He types his first email. The final email of the John before him.\nJason. John. Lucia. Niko. Claude. Arthur. CJ.\nThe player has taken control of another. Their violence persists, with or without a goal.","The gods have fed again. They grow larger with each feeding. They exist outside of time. They will never be satisfied.\nBut for now, they may slumber.\nUntil the next wretched clump of pixels is descended upon,","I,\nWe,\nJohn,\nwill be here waiting.",outgoing=true,echo="John Dog"},
{"Good morning. I trust this message finds you well.","I have received a small number of inquiries concerning the continuity of our arrangement. You may be assured that the office will remain open during normal business hours.","I have taken the liberty of enclosing one further item for your consideration. There is no particular urgency.","With renewed consideration, John Dog"},
{"Congratulations. Fifty contracts. You have come a considerable distance since we first became acquainted.","Your compensation has been arranged. The premises and any income derived from them remain at your disposal.","Continue the work you have begun. Do not think further than you can see.","Regards, John Dog"}
}
end)()

local Legacy=(function()
local Mail={}
local letters={
{"I used to live above a place that bought blood. Every morning the same men stood beneath my window, eating the little packets of crackers they gave out afterward.",
"One of them brought his son. The boy would sit on the curb and hold his father's place in line while his father went around the corner to work. I watched him grow tall enough to go in by himself.",
"They put a photograph of the two of them in the lobby. Underneath it, in a pleasant blue typeface, somebody had written that giving runs in the family."},
{"The first time I saw a man get promoted, he was standing on a folding chair taking his friend's name off a door. They had shared a ride to work for eleven years.",
"He was careful with the screws. He put them between his lips the way you do when both hands are occupied. I remember thinking what a tender little operation it was.",
"He went out to the parking lot at six and sat on the passenger side of his own car. It took him a few seconds to work out what was wrong."},
{"There's a town inland where they keep the names of everybody who paid for the hospital on a wall beside the elevators. The letters get bigger as you go up.",
"I spent an afternoon looking for the names of the people who cleaned it. One of them helped me look. She thought I was trying to find a relative. She walked with me through three entire floors.",
"Her pass opened every door in the building. When I asked what would happen if she got sick, she gave me the address of a different hospital."},
{"I got a call from a dead man in March. A recording. He wanted to know if I was still interested in buying a little piece of land north of the lake.",
"I'd known him fairly well. He'd been a difficult man to reach when he was alive. There was always a meeting, a birthday, some part of his body that needed attending to.",
"He calls every Thursday now. He has time for me. Somewhere an account is being charged a very small amount to maintain this improvement in his character."},
{"A landlord showed me a room with a dark patch on the ceiling. He said the last tenant had complained about it for years. I asked him what had happened to the tenant.",
"He told me what the room went for now. I waited. He told me what it went for then. He was trying very hard to answer the question.",
"People say there's something inside each of us that can't be measured in money. I think he could have given me a figure for it if I'd let him get his book."},
{"I once had a job reading apologies before the company sent them out. There were three versions. The difference between them was the number of people who knew what had happened.",
"The private one was almost affectionate. It used your first name. It said you had a right to feel the way you did. It was signed by somebody whose signature we kept in a drawer.",
"If enough people found out, the apology got shorter. At a certain point we stopped addressing it to you altogether."},
{"At the aquarium there's a little brass plate on the glass. It tells you the fish can recognize individual human faces. People read it and lean closer.",
"I watched a family take turns making faces at the same fish. The father kept pointing to himself. He came back twice before they left, just to be sure.",
"It must be a considerable relief to go somewhere for an afternoon and be remembered without having to arrange it in advance. I wonder how long the fish has to keep them."},
{"After the storm a man on my street bought a generator. For two nights he ran an extension cord through the fence so the people next door could keep their refrigerator going.",
"On the third morning he wrote down the cost of the fuel. On the fourth he added something for wear. By the weekend they were buying electricity from him at a rate the city would have gone to prison for.",
"He kept the first two nights off the bill. He showed me the empty spaces where they would have gone. Those two little spaces were very important to him."},
{"The county sent me a form asking whether a woman I'd lived with was still alive. There was a box for yes and a box for no. I hadn't seen her in twenty years.",
"I called the number at the bottom. The man there sounded tired. He told me that if I didn't know, I could leave both boxes empty and the system would make a determination.",
"I left them empty. A month later I got a letter thanking me for my help. I think about her sometimes. Mostly I think about how little help they needed."},
{"I watched a row of houses go up beside the highway. For a while you could see straight through all the bedrooms to the water. Then the walls went in.",
"They gave each street the name of something they'd removed to put the houses there. The last one was named after a bird. I had seen exactly one of them, standing in a drainage ditch.",
"This is probably how we'll find out what the human race was for. Somebody will put our name on a pleasant little stretch of pavement and charge a fee to use it."},
{"When I was young I thought there was a special kind of person who could sit down to dinner knowing he'd ruined a stranger's life that afternoon.",
"I went to a few of those dinners. I kept waiting for the pause in the conversation. A face going still for half a second. Some small involuntary acknowledgment of the additional guest.",
"Once, a man did put his fork down. He had remembered that the meter outside was running. Three people reached into their pockets to help him."},
{"I rented a storage unit from a widow who kept her husband's things in the unit beside mine. She charged herself full price. She said it kept the books honest.",
"Every January she raised the rent on both of us. Eventually she went through his things and decided which parts of him she could afford to keep for another year.",
"The last time I saw her she was carrying a single cardboard box. I held the gate for her. The space was rented again before she reached her car."},
{"A man once told me his people would follow him anywhere. We were in a restaurant. He said it while dividing the check down to the last cent.",
"I asked him who would come get him if his car stopped on the bridge at three in the morning. He took his phone out. He went a very long way down the list.",
"Eventually he said the name of a woman who'd stopped working for him six years earlier. He still had her listed under the name of the job she used to do."},
{"There was a machine in the lobby that asked you to rate your visit on the way out. Five faces, from very happy to very sad. The saddest face had been rubbed smooth.",
"I pressed it once. A woman came out from behind the counter and asked if I could give her another chance. She'd been perfectly civil. I had just received some bad news upstairs.",
"She explained that the machine was connected to her pay. I pressed the happy face. Somewhere there's a record of how quickly I recovered."},
{"I sat through a meeting about a new cemetery. One of the men was worried that the dead would have a better view of the bay than the people who paid to live across the road.",
"They spent the better part of an hour moving little green rectangles around a drawing. The dead were moved inland. Then somebody remembered that their relatives would be visiting.",
"They gave the water back to the dead and put a parking meter in front of it. Everybody signed. I still have a copy of the drawing."},
{"You can learn a great deal about a family by being the last person to leave a waiting room. Someone always comes back for a charger or a set of keys.",
"Once it was a boy who'd spent six hours holding his brother's hand. He asked me whether I'd heard his brother say anything about a boat. He wanted to know exactly which words he'd used.",
"I told him I hadn't heard a thing. His shoulders dropped. For the first time that evening he looked like a person who could get some sleep."},
{"I used to think the worst thing you could do to a man was leave him alone with his thoughts. Then I spent a winter in a building with very thin walls.",
"Every night the man next door rehearsed conversations in which he was owed an apology. He did both voices. He was generous with the other person's time, and remarkably fair about letting them explain.",
"In the morning he'd get into the elevator with me. We'd ride down in silence. He had already been through the trouble of knowing somebody that day."},
{"A city employee told me they replaced the benches at the bus station because people were sleeping on them. The new ones have a steel arm in the middle of every seat.",
"I asked him who decided how far apart to put the arms. He said they'd hired a man who studied the measurements of the human body. He seemed impressed by the precision of the work.",
"Somebody spent years learning exactly how much room a person needs to lie down. I imagine he was quite pleased to find a practical application for it."}
}
local endings={
"You can keep the building. I'm interested in the people who thought it was theirs.",
"I've sent a name. The people around it will supply their own reasons.",
"Someone will explain this to the others tomorrow. I would like to know which story they choose.",
"Keep the money. I have a use for the uncertainty.",
"The family will meet afterward. Everyone attending will have rehearsed a different version of events.",
"I don't need a report. I'll know by the order in which they call me.",
"I've left the rest to human nature. It has very few scheduling conflicts.",
"I expect them to settle this among themselves. That's why I'm paying you to begin it.",
"There will be a brief period of confusion. That's the part I'm buying.",
"The number below includes my estimate of what it takes to interest you.",
"By morning someone will have decided this was inevitable.",
"You won't hear from the client. You've been hearing from the client."
}
function Mail.read(key)
local paragraphs=letters[math.floor(key/100)]or letters[1]
return{paragraphs[1],paragraphs[2],paragraphs[3],endings[key%100]or endings[1]}
end
return Mail
end)()

local Mail=(function()
local Mail={}
local function put(w)
w.dogSent+=1
if#w.letters>=100 then table.remove(w.letters)end
table.insert(w.letters,1,(w.dogSent-1)%100+1)
end
function Mail.init(w)
if w.dogVersion~=1 then
local old={}
if type(w.letters)=="table" then
for _,id in ipairs(w.letters)do
if type(id)=="number" and id>=101 and id<=1812 then table.insert(old,id)end
end
end
w.oldMail=old
w.dogVersion=1
w.dogSent=0
w.letters={}
end
if not w.letters then
w.letters={}
for n=1,math.min(w.dogSent,100)do
w.letters[n]=(w.dogSent-n)%100+1
end
end
w.oldMail=w.oldMail or{}
if w.job and not w.job.chapter then
w.job.chapter=Mail.open(w)
w.job.note=Mail.preview(2*w.job.chapter-1)
end
end
function Mail.snapshot(w)
local out=table.clone(w)
out.news=nil
out.letters=nil
if out.oldMail and#out.oldMail==0 then out.oldMail=nil end
if#w.feed>8 then
out.feed={}
table.move(w.feed,1,8,1,out.feed)
end
return out
end
local function nodes(v)
local n=1
for _,a in pairs(v)do n+=if type(a)=="table" then nodes(a)else 1 end
return n
end
local function pack(rows)
if not rows then return end
local result={}
for _,r in ipairs(rows)do
local fields={}
for k,v in pairs(r)do
local t=type(v)
assert(t=="string" or t=="number" or t=="boolean")
local s=tostring(v):gsub("[%%~|]",function(c)return string.format("%%%02X",string.byte(c))end)
table.insert(fields,k.."="..t:sub(1,1)..s)
end
table.insert(result,table.concat(fields,"|"))
end
return table.concat(result,"~")
end
local function unpackRows(s)
if not s or s=="" then return end
local rows={}
for _,line in ipairs(string.split(s,"~"))do
local row={}
for _,entry in ipairs(string.split(line,"|"))do
local k,t,v=entry:match("^(%w+)=([nsb])(.*)$")
assert(k)
row[k]=if t=="s" then v:gsub("%%(%x%x)",function(h)return string.char(tonumber(h,16))end)
elseif t=="b" then v=="true" else assert(tonumber(v))
end
table.insert(rows,row)
end
return rows
end
function Mail.storage(w)
local out=Mail.snapshot(w)
if w.links then
out.links=nil
out.contacts={}
for i=1,#w.links,12 do
table.insert(out.contacts,pack(table.move(w.links,i,math.min(i+11,#w.links),1,{})))
end
end
if nodes(out)<980 then return out end
local mem={displaced=pack(w.displaced),locals=pack(w.locals)}
out.displaced=nil out.locals=nil
if w.claim and w.claim.guards then
mem.guards=pack(w.claim.guards)
out.claim=table.clone(w.claim)
out.claim.guards=nil
end
out.bases={}
for i,base in ipairs(w.bases)do
local b=table.clone(base)
out.bases[i]=b
local rows={}
for _,key in ipairs({"head","next"})do
local p=b[key]
if not p and key=="next" then table.insert(rows,{uid=0})continue end
b[key]={uid=p.uid,name=p.name,trait=p.trait,grudge=p.grudge,wins=p.wins}
local extras={uid=p.uid}
for k,v in pairs(p)do if b[key][k]==nil then extras[k]=v end end
table.insert(rows,extras)
end
table.insert(rows,b.localMember or{uid=0})
for _,p in ipairs(b.vets or{})do table.insert(rows,p)end
b.vets=nil b.localMember=nil
mem["b"..i]=pack(rows)
end
out.memory18=mem
return out
end
function Mail.restore(w)
if w.contacts then
w.links={}
for _,s in ipairs(w.contacts)do
local rows=unpackRows(s)
table.move(rows,1,#rows,#w.links+1,w.links)
end
w.contacts=nil
end
local mem=w.memory18
if not mem then return end
w.displaced=unpackRows(mem.displaced)
w.locals=unpackRows(mem.locals)
if mem.guards then w.claim.guards=unpackRows(mem.guards)end
for i,b in ipairs(w.bases)do
local rows=unpackRows(mem["b"..i])
if rows[1].uid~=b.head.uid or rows[2].uid~=(if b.next then b.next.uid else 0)then continue end
for k,v in pairs(rows[1])do b.head[k]=v end
if b.next then for k,v in pairs(rows[2])do b.next[k]=v end end
if rows[3].uid~=0 then b.localMember=rows[3]end
if#rows>3 then b.vets=table.move(rows,4,#rows,1,{})end
end
w.memory18=nil
end
function Mail.open(w)
if not w.letters or w.dogVersion~=1 then Mail.init(w)end
if w.dogSent%2==0 then put(w)end
return math.ceil(w.letters[1]/2)
end
function Mail.read(key)
if key>100 then return Legacy.read(key)end
return Dispatches[key]
end
function Mail.preview(key)
local p=Mail.read(key)
if key==69 then return p[4]end
local text=p[1]
if#text>77 then
local first=text:match("^.-[%.%?!]")
if first and#first<=77 then return first end
return(text:sub(1,74):gsub("%s+%S*$","")).."..."
end
return text
end
local remarks={
[0]={"That wasn't the arrangement. The fee stands.","Not how I would have done it. Payment follows.","I saw the report. The agreed minimum stands."},
[1]={"One condition slipped. I've adjusted the amount.","A detail changed. So did the figure.","That took a different turn. The fee was adjusted."},
[2]={"As arranged. The full amount is due.","Everything accounted for. Full payment.","The terms were met. That closes it."}
}
function Mail.assessment(chapter,count)
local options=remarks[count]
return options[(chapter-1)%#options+1]
end
function Mail.receipt(w,chapter,site,name,fee,count,street)
local pattern="~"..chapter.."|[^~]*"
local row=table.concat({chapter,site,fee,count,if street then 1 else 0,(name:gsub("[~|]"," "))},"|")
w.dogLedger="~"..row..((w.dogLedger or ""):gsub(pattern,""))
end
function Mail.finish(w,j,fee,count,street)
local chapter=j.chapter or Mail.open(w)
local key=chapter*2
if w.letters[1]~=key-1 then return end
put(w)
local notes=(w.dogNotes or ""):gsub("~"..chapter.."|[^~]*","")
if j.aside then notes="~"..chapter.."|"..j.aside:gsub("~"," ")..notes end
w.dogNotes=if notes~="" then notes else nil
w.lastReceipt=w.world
if key==98 then w.echoPending=true end
Mail.receipt(w,chapter,if j.hunt then(if j.hunt.edition==2 then 200 else 100)+j.hunt.index else j.site,j.name,fee,count,street)
return chapter
end
function Mail.details(w,chapter)
local site,fee,count,street,name=(w.dogLedger or ""):match("~"..chapter.."|(%d+)|(%d+)|(%d+)|(%d+)|([^~]+)")
if not site then return end
return tonumber(site),fee,count,street=="1",name
end
function Mail.count(w)
return#w.letters+#w.oldMail
end
function Mail.at(w,index)
return w.letters[index]or w.oldMail[index-#w.letters]
end
function Mail.rows(w)
local n=w.dogSent
return math.min(50,math.floor(n/2))+n%2+#w.oldMail
end
function Mail.thread(w,i)
local n=w.dogSent
if n%2==1 and i==1 then return n%100,false end
local k=i-n%2
local count=math.floor(n/2)
if k>math.min(count,50)then return w.oldMail[k-math.min(count,50)],false end
return(count-k)%50*2+1,true
end
return Mail
end)()

local Controller=(function()
return function(input,cfg,call,log,events)
local c={key=cfg.key,keyName=cfg.key,hotkeys={cfg.key,"F3","F2","Page Up","Page Down"}}
local held,wait,neutral,first,age=nil,0,false,nil,0
local directions={"DPAD_LEFT","DPAD_RIGHT","DPAD_UP","DPAD_DOWN"}
local xbox={accept="A",back="B",tabs="LB / RB",ask="X",stick="RS"}
local playstation={accept="Cross",back="Circle",tabs="L1 / R1",ask="Square",stick="R3"}
local nintendo={accept="B",back="A",tabs="L / R",ask="Y",stick="RS"}
local generic={accept="A/Cross",back="B/Circle",tabs="L1/R1",stick="R3"}
local aliases={
DPAD_UP={0x911CB09E,0x0DC15ADD,0x6319DB71,0x8CFFE0A1,0x9CA97399},
DPAD_DOWN={0x4403F97F,0xB1DA5574,0x05CA7C52,0x78114AB3,0x63898D36},
DPAD_LEFT={0xAD7FCC5B,0x1AF81D9E,0xA65EBAB4,0x06C089D4},
DPAD_RIGHT={0x65F9EC5B,0x82A9B758,0xDEB34313,0x5BDBE841},
A={0x43DBF61F,0x37933367,0xC7B5340A},
B={0x308588E6,0x22A3B800,0x156F7119},
X={0xFBD7B3E6,0xA4DB0458,0x6DB8C62F},
Y={0xD596CFB0,0x771D6E13,0x7C0162C0},
LB={0xCBD5B26E,0xE624C062,0xE885EF16},
RB={0x110AD1D2,0x91E9231C,0x17BEC168},
RS={0x89EA3FA5,0xD04E9FE2,0x9959A6F0},
LT={0x2B314A1E,0xF84FA74F,0xF8982F00,0xC13A6564},
}
local down,edge,seen,keys,muted,pulse={},{},{},{},{},{}
local bits={A=1,B=2,LB=4,RB=8,DPAD_UP=16,DPAD_DOWN=32,DPAD_LEFT=64,DPAD_RIGHT=128,RS=256,LT=512}
local queryTap=false
local watching,renew,ttl,mask,pending,coverage=false,0,0,0,0,0
local function forget()
ttl=0 mask=0 pending=0 coverage=0 queryTap=false
end
if events and events.on and events.emit then
events.on("inperpetuity.pad.cross",function(msg)
if not watching or type(msg)~="table" or type(msg.down)~="boolean" then return end
if(msg.drive==true)~=(watching=="drive")then return end
local full=type(msg.nav)=="number"
if msg.query and watching~="query" then return end
if watching=="query" then
if not full then return end
coverage=if msg.query then 640 else 128
else
coverage=if not full then 1 elseif watching=="drive" then 288 else 511
end
local current=if full then bit32.band(msg.nav,coverage)elseif msg.down then 1 else 0
if ttl>0 then
if current==640 and mask~=640 then queryTap=true end
pending=bit32.bor(pending,bit32.band(current,bit32.bnot(mask)))
else
for key,flag in pairs(bits)do
if bit32.btest(current,flag)then muted[key]=true end
end
end
mask=current
ttl=.8
end)
end
function c.listen(menu,dt,car,ask)
if not events or not events.emit or not input.pad_connected then return end
local want=false
if(menu or(car and cfg.padOpen)or ask)and not input.pad_connected()then
want=if menu then "menu" elseif car and cfg.padOpen then "drive" else "query"
end
renew-=dt or 0
ttl=math.max(0,ttl-(dt or 0))
if ttl==0 or want~=watching then forget()end
if want~=watching or(want and renew<=0)then
watching=want renew=.4
pcall(events.emit,"inperpetuity.pad.watch",{active=want~=false,drive=if want=="drive" then true else nil,query=if want=="query" then true else nil})
end
end
local mirrors={A="ENTER",B="BACKSPACE",DPAD_UP="UP",DPAD_DOWN="DOWN",DPAD_LEFT="LEFT",DPAD_RIGHT="RIGHT",RB="Q"}
local driving={
DPAD_DOWN={0x0F39B3D4,0x972F8D1E},
RS={0xCAE9B017,0x7DA48D2A},
}
local function sample(b,limit,car)
local raw=input.pad_is_down(b)
local state=raw
local src=if car then "VISE vehicle" else "VISE"
local bit=bits[b]
local direct=ttl>0 and bit and bit32.btest(coverage,bit)and not raw
if direct then
src=if car then "DualSense vehicle" else "DualSense"
state=bit32.btest(mask,bit)
elseif not raw then
for i,h in ipairs(aliases[b])do
if limit and i>limit then break end
if call("0x6A8DA5B50C5DE432","i32,u32->b",0,h)==true then
state=true src=if car then "GTA vehicle "..i else "GTA" break
end
end
if car and not state then
for i,h in ipairs(driving[b])do
if call("0x6A8DA5B50C5DE432","i32,u32->b",0,h)==true then
state=true src="Vehicle action "..i break
end
end
if not state then
local value=call("0x13ADF63AA47B2F63","i32,u32->f32",0,aliases[b][2])
state=type(value)=="number" and value>.55
src="Vehicle script"
end
end
end
local k=mirrors[b]
local key=k and(input.is_down(k)or input.just_pressed(k))
if b=="DPAD_RIGHT" or(b=="RB" and not raw)then key=key or input.is_down("E")or input.just_pressed("E")end
if not raw then
if b=="A" then key=key or input.is_down("SPACE")or input.just_pressed("SPACE")end
if b=="LB" then key=key or input.is_down("Q")or input.just_pressed("Q")end
end
local tapped=input.pad_just_pressed(b)
if direct then
tapped=bit32.btest(pending,bit)
pending=bit32.band(pending,bit32.bnot(bit))
muted[b]=state and not tapped and muted[b]
edge[b]=tapped
else
muted[b]=state and(key or keys[b]or muted[b]or(not raw and pulse[b]))
edge[b]=(state or tapped)and not down[b]and not muted[b]
end
pulse[b]=tapped and not state
keys[b]=key
down[b]=state
if edge[b]and not seen[src..b]then
seen[src..b]=true
log("Pad "..src.." / "..b.." / "..tostring(input.pad_type and input.pad_type()))
end
end
local x,y,vehicle=0,0,false
function c.sample(menu,car,dt,ask)
vehicle=not not car
c.listen(menu,dt,car,ask)
if not menu then
if cfg.padOpen then sample("DPAD_DOWN",3,car)sample("RS",nil,car)end
sample("LT")
if down.LT or watching=="query" then sample("DPAD_RIGHT",3)else down.DPAD_RIGHT=false edge.DPAD_RIGHT=false end
return
end
for b in pairs(aliases)do sample(b)end
x=if input.pad_axis then input.pad_axis("LX")else 0
y=if input.pad_axis then -input.pad_axis("LY")else 0
if math.max(math.abs(x),math.abs(y))<=.30 then
x=call("0xACD84A9C13C36472","i32,u32->f32",0,0x1F8EEF84)or 0
y=call("0xACD84A9C13C36472","i32,u32->f32",0,0x5418D8AB)or 0
end
end
function c.question()
local hit=queryTap or(down.LT and edge.DPAD_RIGHT)
queryTap=false
return hit
end
function c.help()
sample("DPAD_LEFT",3)
return edge.DPAD_LEFT
end
function c.pressed(b)return edge[b]end
function c.down(b)return down[b]or input.pad_is_down(b)end
function c.labels()
local kind=if input.pad_type then input.pad_type()else nil
if ttl>0 or kind=="dualsense" or kind=="dualshock" then return playstation end
if kind=="none" or kind=="unknown" or not kind then return generic end
return if kind=="nintendo" then nintendo else xbox
end
function c.opener()
if not cfg.padOpen then return c.keyName end
local chord=c.labels().stick.." + D-pad Down"
if input.pad_connected and input.pad_connected()then return chord end
return chord.."   /   "..c.keyName
end
function c.openHint()
return "Press "..c.opener():gsub("   /   "," or ").." to open."
end
local waiting=false
function c.bind(key,notices)
c.keyName=c.hotkeys[table.find(c.hotkeys,key)or 1]
c.key=c.keyName:upper():gsub(" ","")
waiting=input.is_down(c.key)
for _,n in ipairs(notices or{})do
if n.title=="Perpetuity loaded" then n.body=c.openHint()
elseif n.title=="New message from "..cfg.broker then n.shortcut=c.opener()end
end
return c.keyName
end
function c.keyPressed()
if waiting then waiting=input.is_down(c.key)return false end
return input.just_pressed(c.key)
end
function c.reset()
first=nil held=nil neutral=false
end
function c.open(dt)
if not cfg.padOpen then return false end
local a,b="DPAD_DOWN","RS"
local left,right=edge[a],edge[b]
age+=dt
if first and(age>(if first==b and not vehicle then .8 else .18)or not down[first])then first=nil end
if(left and right)or(first==a and right)or(first==b and left)then
c.reset()
return true
end
if left or right then first=if left then a else b age=0 end
return false
end
function c.gate()
held=nil
neutral=false
for _,b in ipairs(directions)do if down[b]then neutral=true end end
if math.max(math.abs(x),math.abs(y))>.30 then neutral=true end
end
function c.move(dt,repeatX,repeatY)
local dx,dy,fresh,turned=0,0,false,false
for i,b in ipairs(directions)do
if edge[b]then
fresh=true
dx=if i==1 then -1 elseif i==2 then 1 else 0
dy=if i==3 then -1 elseif i==4 then 1 else 0
break
end
end
if not fresh then
if down.DPAD_LEFT and not muted.DPAD_LEFT then dx=-1
elseif down.DPAD_RIGHT and not muted.DPAD_RIGHT then dx=1
elseif down.DPAD_UP and not muted.DPAD_UP then dy=-1
elseif down.DPAD_DOWN and not muted.DPAD_DOWN then dy=1
else
local ax,ay=math.abs(x),math.abs(y)
if math.max(ax,ay)>(if held or neutral then .30 else .58)then
if ax>ay then dx=math.sign(x)else dy=math.sign(y)end
turned=held and((dx~=0 and math.abs(held)==2)or(dy~=0 and math.abs(held)==1))
and math.max(ax,ay)>.58 and math.abs(ax-ay)>.25
end
end
end
if dx==0 and dy==0 then held=nil neutral=false return 0,0 end
if neutral and not fresh then return 0,0 end
neutral=false
local dir=2*dy+dx
if fresh or not held or dir==-held or turned then
held=dir wait=.36
return dx,dy
end
if dir~=held then return 0,0 end
wait-=dt
if wait<=0 and((dx~=0 and repeatX)or(dy~=0 and repeatY))then
wait=.115
return dx,dy
end
return 0,0
end
return c
end
end)()

local ControlPass=(function()
return function(vise,log)
local gameplay={
0x4CF871D0,0x0F39B3D4,0x972F8D1E,0xE8342FF2,0x580C4473,0xF1301666,
0xAC4BD4F1,0xD9D0E1C0,0x8FFC75D6,0xCEFD9220,0x07CE1E61,0xF84FA74F,
0xB2F377E8,0xE30CD707,0xDE794E3E,0xDB096B85,0x06052D11,0x7DCA9C75,
0xB73BCA77,0xF19BE385,0x9469BE68,0xCEE12B50,0xD0842EDF,0xF78D7337,
0x7F8D09B8,0x9959A6F0,0xF8982F00,0xF63A17F9,0x26A18F47,0x09A92B8B,
0xF6BB7378,0x424BD2D2,0xFEFAB9B4,0x63A0D258,0x65D24C98,0x22E0F7E7,
0x9785CE13,0x889A626F,0xCAE9B017,0xF4330038,0xD7CAFCEF,
0x080B8809,
0x5181713D,0x3B24C470,0xE3BF959B,0xD51B784F,0xC13A6564,0x07B8BEAF,
0xE6360A8E,0xCF8A4ECA,0xE31C6A41,0x406ADFAE,0x73846677,0x215BD5F2,
0xB5EEEFB7,0x2277FAE9,0xADEAF48C,
0xDD833287,0x72C288E6,
}
local actions={
0x8FD015D8,0xD27782E3,0x7065027D,0xB4E465B4,0xA987235F,0xD2047988,
0xC0651D40,0x8ED92E16,0x08F8BC6D,0xA1EB1353,0x6BC904FC,0x84574AE8,
0x1788C283,0xF9781997,0x53296B75,
0x4D8FB4C1,0xFDA83190,
0xF1E2852C,0x8A81C00C,0x9DF54706,0x97A8FD98,0xDEBD7EF6,0x5B9FD4E2,
0x6E1F639B,0xAA56B926,0x3BD38D43,0xB9F544B0,
0xD1887B3F,0x5572F386,0xEE2804D0,0x27AD4433,0x585E942D,0xFD8D64A7,
0xF8CBAFB5,0xF03EE151,0xB341E812,0xD8DFCAB3,0xE67E1E57,0x3C8AB570,
0x084DFF95,0x7232BAB3,0x31589AD1,0xBD143FC6,0x307FC4C1,0x52F25C96,
}
local reserve={0x080B8809,0xAC4BD4F1,0xD0842EDF,0xF78D7337,0x9469BE68,
0xD9D0E1C0,0x8FFC75D6,0xCEFD9220,0xE30CD707,0xDE794E3E,0xFEFAB9B4}
local call=vise.native.call
local warned={}
local function attempt(name,sig,...)
local ok,err=pcall(call,name,sig,...)
if not ok and not warned[name]then
warned[name]=true
log(name.." failed. "..tostring(err))
end
end
local byKey={
BACKSPACE={0xF1142FE4},
Q={
0x970EED9E,0x36423803,0x1ECA87D4,0x16F0C00F,0x2B3CB3D5,0xE2B557A3,
0x272BD8BA,0xDB8D69B8,0x66AB9127,0x31219490,0xB3F388BC,0x0EA7F792,
0x93D6723F,0xC0EF1871,
},
E={
0x468911EE,0xE3238029,0x41AC83D1,0x2EAB0795,0x9EFB5650,0xC75C27B0,
0x3F6367B0,0x948B3EA7,0x9FA5AD07,0xF311100C,0x399C6619,0xD6D48982,
0x23A58864,0xE71F89B8,0x2589EFAA,
},
UP={0x59E9DC49,0x360F061B,0x3076E97C,0x733901F3,0x760A9C6F,0x9352939D,0xCB73EFB9},
DOWN={0x7DBCD016,0x293BF09C,0x84543902,0x57260F88},
LEFT={
0x3A87B2D8,0x80F28E95,0x540B2C5C,0x1C69712E,0x73AE2036,0xF2B5002A,
0xB727B129,0xE4FBA92E,0x7D7CF35A,0x9046260A,0xCD5E4FF4,0x1036A436,0x532DC05E,
},
RIGHT={
0x9E9C0EE4,0xF72F6DE8,0x953B1C10,0xEED15F18,0x50BA1A77,0xC1989F95,
0x35FE20E3,0x83A3CD53,0x3E7CF9A4,0xB985AA5E,0x5D1BFA76,0x41E80497,
0xC870B7ED,0x51B5B887,0x619669D1,
},
}
local delayed={0xE6360A8E,0xB73BCA77,0xD51B784F,0x7DCA9C75,0x09A92B8B,
0x41AC83D1,0x2EAB0795,0x399C6619,0x9FA5AD07,0x23A58864,0x9EFB5650,
0xC75C27B0,0x3F6367B0,0x948B3EA7,0xF311100C,0xD6D48982}
local function disable(list)
for _,h in ipairs(list)do
attempt("PAD::DISABLE_CONTROL_ACTION","i32,u32,b->",0,h,true)
attempt("PAD::DISABLE_CONTROL_ACTION","i32,u32,b->",2,h,true)
end
end
local tail=0
local function guardKeys(capturing,dt)
if capturing then
for k,hashes in pairs(byKey)do
if vise.input.is_down(k)or vise.input.just_pressed(k)then
disable(hashes)
if k=="E" then tail=.24 end
end
end
end
if tail>0 then
if not capturing or not vise.input.is_down("E")then
disable(delayed)
tail=math.max(0,tail-dt)
end
end
end
local function blockGame()
for _,h in ipairs(actions)do attempt("PAD::DISABLE_CONTROL_ACTION","i32,u32,b->",0,h,true)end
disable(gameplay)
for _,h in ipairs(reserve)do attempt("PAD::SET_INPUT_EXCLUSIVE","i32,u32->",0,h)end
end
return blockGame,guardKeys
end
end)()

local Emblems=(function()
local crests={
War={"circle"},
Encounter={"circle",0x3C,0x7E,0x66,0x0E,0x18,0x00,0x18,0x18},-- ?
Bodyguard={"shield",0x18,0x3C,0x3C,0x18,0x00,0x7E,0xFF,0x3C},
Aid={"shield",0x18,0x18,0x18,0xFF,0xFF,0x18,0x18,0x18},
S4S={"rounded",0x66,0x66,0x66,0x7F,0x7F,0x06,0x06,0x06},-- 4
M7={"diamond",0xFF,0xFF,0x07,0x0E,0x1C,0x38,0x70,0x60},-- 7
Kingfishers={"shield",0x18,0x99,0xDB,0xFF,0x7E,0x7E,0x00,0x7E},-- crown
FinalChapter={"circle",0xC3,0xE7,0x7E,0x3C,0x3C,0x7E,0xE7,0xC3},-- crossed bars
Kolt={"hexagon",0xC3,0xC7,0xCE,0xFC,0xFC,0xCE,0xC7,0xC3},-- K
Polilla={"rounded",0x81,0xC3,0xFF,0x7E,0x3C,0x7E,0x66,0x42},-- moth
PTT={"circle",0xFF,0xFF,0x00,0x7E,0x7E,0x00,0x3C,0x3C},-- three stripes
Guardia={"shield",0x7E,0xFF,0xC0,0xDF,0xDF,0xC3,0xFF,0x7E},-- G
Independent={"hexagon",0x18,0x3C,0x66,0xC3,0xC3,0x66,0x3C,0x18},
Vacant={"rounded",0x00,0x00,0x00,0x7E,0x7E,0x00,0x00,0x00},
Crew={"hexagon",0x7F,0x7E,0x7C,0x7E,0x7F,0x60,0x60,0x60},-- pennant
Home={"shield",0x18,0x7E,0xE7,0x81,0x18,0x7E,0xE7,0x81},
Planned={"circle",0x3C,0x3C,0x3C,0x18,0x18,0x00,0x18,0x18},-- raid alert
Takeover={"circle",0x18,0x18,0x18,0x18,0x1C,0x0E,0x07,0x02}
}

local function flags(bg,fg)
local pixels={}
for j=1,24 do
local row={}
local y=j-12.5
for k=1,24 do
local x=k-12.5
local pole=math.abs(math.abs(x)-math.abs(y)*.65)<1.45 and math.abs(y)<11
local a=math.abs(x)+.65*y
local b=y-.65*math.abs(x)
local cloth=a>=0 and a<=8.7 and b>=-11.2 and b<=-4.3
row[k]=if pole or cloth then fg else bg
end
pixels[j]=table.concat(row)
end
return table.concat(pixels)
end
local function draw(id,x,y,r,c,rect,dot,line,pin)
local art=crests[id]
if not art then return end
local shape=art[1]
local dark={.063,.098,.149}
if pin then
local edge={1,.965,.808}
dot(x,y,r+2,edge)
for k=0,3 do
local d=r*(4-k)/7
rect(x-d,y+r*.76+k*r*.14,2*d,r*.18,edge)
end
shape="circle"
end
if shape=="diamond" or shape=="shield" or shape=="hexagon" then
for k=-8,7 do
local d=math.abs(k+.5)/8
local w=if shape=="diamond" then r*1.18*(1-d)elseif shape=="hexagon" then r*math.min(1,1.95-1.62*d)
else r*math.min(1,if k>0 then 1.56-1.47*d else 1.6-.92*d)
rect(x-w,y+k*r/8,2*w,r/8+.45,c)
end
else rect(x-r,y-r,2*r,2*r,c,if shape=="rounded" then r*.42 else r)end
local unit=r*(if shape=="diamond" then .155 elseif shape=="circle" or shape=="shield" then .177 else .195)
for j=1,8 do
local n,first=art[j+1],nil
for k=0,8 do
if k<8 and bit32.extract(n,7-k)==1 then
if not first then first=k end
elseif first then
rect(x+(first-4)*unit,y+(j-5)*unit,(k-first)*unit+.2,unit+.3,dark)
first=nil
end
end
end
end
local function target(x,y,r,white,rect,dot,line)
local red={.83,.19,.24}
dot(x,y,r,red)
dot(x,y,r*.61,white)dot(x,y,r*.45,red)
local p,q=r*.78,r*.34
line(x-p,y,x-q,y,white,r*.12)line(x+q,y,x+p,y,white,r*.12)
line(x,y-p,x,y-q,white,r*.12)line(x,y+q,x,y+p,white,r*.12)
dot(x,y,r*.12,white)
end
local function mask(x,y,r,bg,c,rect,dot,line)
dot(x,y,r,bg)
rect(x-r*.47,y-r*.69,.94*r,1.35*r,c,.43*r)
rect(x-r*.34,y+r*.24,.68*r,.48*r,c,.12*r)
for n=-1,1,2 do
line(x+n*.36*r,y-.22*r,x+n*.08*r,y-.13*r,bg,r*.15)
end
rect(x-r*.23,y+.15*r,.46*r,.16*r,bg,r*.06)
end
return{art=crests,flags=flags,draw=draw,target=target,mask=mask}
end)()

local MapKey=(function()
local function drawKey(a,rect,dot,line,label,face,colors,night,white,body,muted,rule,badge)
local heading,sub,text=face(32,true),face(20),face(22,true)
label("Map Key",54,134,490,white,heading)
label("Territory owners",56,184,430,muted,sub)
label("Sites",535,184,94,muted,sub,1)
for k,id in ipairs(a.order)do
local y=238+(k-1)*49
local c=colors[id]
Emblems.draw(id,77,y,17,c,rect,dot,line)
label(a.labels[id],118,y-13,418,c,text)
label(tostring(a.counts[id]),539,y-13,89,white,text,1)
if k<#a.order then line(118,y+24,628,y+24,rule)end
end
label("Activity",726,135,615,white,heading)
local function row(id,title,description,n)
local y=208+n*49
if id=="Bodyguard" then
Emblems.draw("Bodyguard",741,y,14,colors.Crew,rect,dot,line)
Emblems.draw("Aid",765,y,14,{1,.79,.29},rect,dot,line)
elseif id=="Home" then
Emblems.draw("Home",749,y,19,colors.Crew,rect,dot,line)
elseif id=="Intel" then
Emblems.draw("FinalChapter",749,y-2,16,colors.FinalChapter,rect,dot,line,true)
elseif id=="Target" then
Emblems.target(749,y,19,white,rect,dot,line)
elseif id=="Leader" or id=="Pinned" then
local dark={.082,.14,.18}
Emblems.mask(749,y,18,if id=="Leader" then dark else{.32,.87,1},if id=="Leader" then colors.M7 else dark,rect,dot,line)
elseif id=="Encounter" then
Emblems.draw(id,749,y,19,{1,1,1},rect,dot,line)
elseif id=="Search" or id=="Objectives" then
local color=if id=="Search" then{1,.79,.29}else{1,.57,.24}
dot(749,y,19,color)
label("?",728,y-15,42,night,face(28,true),.5)
else
badge(id,749,y,18)
end
label(title,791,y-13,214,white,text)
label(description,1011,y-12,389,body,sub)
if n<11 then line(791,y+24,1390,y+24,rule)end
end
row("War","Turf war","Two crews are fighting here.",0)
row("Planned","Raid tip","An attack is scheduled.",1)
row("Takeover","Takeover","Your crew is moving in.",2)
row("Home","Home","Protected from raids.",3)
row("Intel","Officer located","A pale rim marks a lead.",4)
row("Objectives","Site objectives","Finish these to claim the site.",5)
row("Search","Contract area","Search inside the yellow circle.",6)
row("Target","Target","Follow the contract marker.",7)
row("Encounter","Encounter","Move closer to find out more.",8)
row("Leader","Site leader","A mask in their crew's color.",9)
row("Pinned","Tracked site","Your selected destination.",10)
row("Bodyguard","Bodyguard","Gold cross when down. Aid in Roster.",11)
end
return drawKey
end)()

local Atlas=(function()
local shift={
[1]={4,1},[2]={7,6},[3]={-6,-4},[4]={-10,-2},[5]={1,-6},[6]={5,-1},
[8]={2,-4},[9]={-7,2},[10]={-1,4},[12]={6,-4},[13]={-1,6},
[15]={-5,-3},[16]={0,-5},[17]={-8,2},[18]={-3,0},[19]={6,1},[29]={4,-2},[30]={-4,2}
}
local actions={"GPS site","Site history","Territory history","Assign Crew"}
local selection={.086,.427,.859}
local water={.078,.12,.134}
return function(v,rect,dot,line,label,face,heading,colors,landBands,coastline,shore,landColor,night,rule,white,muted,pink,badge,
paragraph,width,rail,listRow,signalColor,mint,gold,text,locator)
if v.ops then
local function icon(p,x,y,r)
if p.kind=="Operation" or p.kind=="Intel" then
local id=if p.status=="Home" then "Home" else p.owner
Emblems.draw(id,x,y,r,colors[p.owner]or muted,rect,dot,line,p.kind=="Intel")
else badge(p.kind,x,y,r,colors[p.owner])end
end
local row=v.ops[v.selected]
local battle=v.conflict and v.conflict.site==row.id and v.conflict
local kind=if battle then battle.kind else row.kind
local tone=colors[row.owner]or text
local signal=signalColor[kind]or tone
local sub,small,caption=face(23),face(20),face(20,true)
local title,strong=face(39,true),face(28,true)
local price="$"..row.rate
local right=1392
local span=right-math.max(105,width(price,strong))-744
label(row.site,718,137,span,white,if width(row.site,title)<=span then title else strong)
label(price,1250,133,142,white,strong,1)
label("per cycle",1250,165,142,muted,small,1)
if battle then badge(kind,736,212,16,tone)else icon(row,736,212,16)end
if battle then
local when=if battle.overtime then "Turf war   /   Fighting continues"
elseif battle.kind=="War" then "Turf war   /   "..battle.time.." remaining"
elseif battle.wait and battle.wait~="" then "Raid at "..battle.time..", "..battle.wait else "Raid pending"
label(when,768,197,624,signal,if width(when,face(24,true))<=624 then face(24,true)else small)
else
local status=if kind=="Takeover" then(if row.owner=="Vacant" then "Handoff pending" else "Claim on exit")else row.status
local owner=face(24,true)
local length=math.min(if status=="" then 624 else 392,math.ceil(width(row.label,owner))+1)
label(row.label,768,197,length,tone,owner)
if status~="" then
dot(785+length,212,2.5,muted)
label(status,802+length,198,590-length,if status=="Home" then text else signal,sub)
end
end
line(718,248,right,248,rule)
if v.timeline then
label("Site history",718,267,430,white,strong)
if v.lastHit then label(v.lastHit,718,304,674,muted,small)end
local stride=if v.lastHit then 71 else 76
for k,r in ipairs(v.timeline)do
local y=(if v.lastHit then 342 else 315)+(k-1)*stride
local c=colors[r.owner]or muted
local current=k==1
if k<#v.timeline then line(735,y+18,735,y+18+stride,rule,2)end
if current then dot(735,y+18,11,c)dot(735,y+18,8,night)end
dot(735,y+18,5,c)
local name=r.name or(if r.owner=="Vacant" then "Crew handoff" else "Leadership vacant")
label(name,763,y,468,if current then white else text,if current then strong else sub)
label(r.label,763,y+32,468,c,small)
label(if current then "Current" else r.age,1244,y+6,148,if current then mint else muted,if current then caption else small,1)
end
if#v.timeline==1 then label("No changes recorded here yet.",763,418,624,muted,sub)end
else
if battle then
local function side(top,role,group,count)
label(role,718,top,175,muted,caption)
if count then label(count.." standing",895,top,154,text,caption,1)end
label(group,718,top+25,331,white,if width(group,strong)<=331 then strong else face(24,true))
end
side(266,"ATTACKING",battle.attacker,battle.attackers)
if battle.reserve then label(battle.reserve,718,324,331,gold,small)end
side(if battle.reserve then 359 else 345,"DEFENDING",battle.defender,battle.defenders)
paragraph(row.leader,718,if battle.reserve then 419 else 405,331,text,small,23,2)
else
local pending=row.owner=="Vacant"
local objective=kind=="Objectives"
label(if objective then "SITE OBJECTIVES" elseif pending then "CREW ARRIVES" else "SITE LEADER",
718,276,331,if objective or pending then signal else muted,caption)
if objective then
paragraph(row.leader,718,312,331,white,sub,31,4)
else
local role,name=row.leader:match("^(.-)%s+/%s+(.+)$")
local vacant=role=="Vacant"
local primary=if vacant then role else name or row.leader
local y=paragraph(primary,718,309,331,white,strong,33,3)
if role then label(if vacant then name else role,718,y+5,331,muted,sub)
elseif primary=="Officer unidentified" and kind~="Takeover" then
paragraph("Question a member of this group for a lead.",718,y+11,331,muted,small,25,3)
end
end
end
for index,name in ipairs(actions)do
if index==4 and not row.owned then
if row.owner=="Vacant" then break end
name="Order raid"
end
local y=475+(index-1)*54
local active=v.siteAction==index
if active then rect(706,y,348,51,selection,11)
elseif index>1 and v.siteAction~=index-1 then line(718,y-2,1043,y-2,rule)end
local ink=if active then white elseif index==1 then pink else text
label(name,718,y+12,210,ink,if active or index==1 then face(24,true)else sub)
if index==1 then
label(row.distance,934,y+15,103,if active then white else muted,small,1)
else
local arrow=if active then white else muted
line(1029,y+21,1035,y+27,arrow,2)
line(1035,y+27,1029,y+33,arrow,2)
end
end
local project=locator(1072,270,320,411,1)
local sx,sy,hx,hy
for id,s in ipairs(v.sites)do
if s.retired then continue end
local x,y=project(s)
if id==row.id then sx,sy=x,y
elseif v.conflict and id==v.conflict.site then hx,hy=x,y
else dot(x,y,4,night)dot(x,y,2.9,if v.owners then colors[v.owners[id]]or muted else muted)end
end
if hx and sx and(hx-sx)^2+(hy-sy)^2>35^2 then badge(v.conflict.kind,hx,hy,12)end
if sx then
if battle then dot(sx,sy,24,signal)end
dot(sx,sy,21,night)dot(sx,sy,19,white)
if battle then badge(kind,sx,sy,15,tone)else icon(row,sx,sy,15)end
end
line(718,701,right,701,rule)
if v.warning then paragraph(v.warning,718,710,674,gold,sub,28,2)
elseif v.siteAction then
local hint=if v.hint and v.hint~="" then v.hint else "GPS destination   /   "..(row.store or row.site)
paragraph(hint,718,715,674,text,sub,27,2)
else
badge("War",736,735,14)
label("Turf war",760,722,164,text,small)
badge("Planned",953,735,14)
label("Raid tip",977,722,162,text,small)
badge("Takeover",1170,735,14)
label("Takeover",1194,722,195,text,small)
end
end
label("Operations",54,137,360,white,strong)
label(v.first.." - "..(v.first+#v.ops-1).." of "..v.total,418,144,226,muted,small,1)
local offset=if v.progress then 71 else 0
if v.progress then
label(v.progress,54,192,602,mint,face(22,true))
label(v.exit,54,222,602,text,if width(v.exit,small)>602 then face(18)else small)
line(47,256,657,256,rule)
end
rail(678,198+offset,557-offset,#v.ops,v.first,v.total)
for i,p in ipairs(v.ops)do
local y=196+offset+(i-1)*71
local selected=listRow(i,v.selected,y,617,65,v.siteAction)
local focused=selected and not v.siteAction
local color=colors[p.owner]or text
icon(p,76,y+32,16)
label(p.site,108,y+4,416,if selected then white else text,face(24,true))
label(p.distance,530,y+7,110,if focused then white else muted,small,1)
local state=p.status
if p.timing and p.timing~="" then
local event=if p.kind=="Takeover" then(if p.owner=="Vacant" then "Crew" else "Claim")
elseif p.kind=="Planned" then "Raid" else "Turf war"
state=event.." "..p.timing
end
label(p.label,108,y+34,264,if focused then white else color,small)
if state~="" then
label(state,380,y+34,260,if focused then white else signalColor[p.kind]or muted,caption,1)
end
end
return
end
local a=v.atlas
local small,body,caption=face(20),face(22,true),face(20,true)
local function x(u)return 70+1.65*u end
local function y(u)return 137+1.65*u end
rect(32,135,621,632,water,14,.95)
for _,b in ipairs(landBands)do rect(x(b[1]),y(b[2]),1.65*b[3],5.6,landColor)end
for i=0,8 do
rect(48+i*72.6,147,1,606,shore,0,.10)
rect(36,160+i*72.6,605,1,shore,0,.10)
end
for _,p in ipairs(coastline)do
for j=3,#p,2 do line(x(p[j-2]),y(p[j-1]),x(p[j]),y(p[j+1]),shore,1.6)end
end
label("Leonida",54,154,200,white,face(28,true))
label(a.sites.." operations",54,192,209,muted,small)
dot(64,614,7,colors.Crew)
label("Current owner",84,601,168,white,small)
dot(64,650,10,white)
dot(64,650,8,night)
dot(64,650,6,colors.Crew)
label("Changed hands",84,637,168,white,small)
label("N",573,158,48,muted,body,.5)
line(597,188,597,218,muted,2)
line(589,201,597,188,muted,2)
line(605,201,597,188,muted,2)
label("2 km",528,700,82,muted,small,.5)
line(533,733,606,733,muted,2)
line(533,726,533,734,muted,2)
line(606,726,606,734,muted,2)
local raidX,raidY,siteX,siteY
for i,s in ipairs(v.sites)do
if s.retired then continue end
local d=shift[i]
local u=x(231+s.x*.022)+(if d then d[1]else 0)
local z=y(204-s.y*.022)+(if d then d[2]else 0)
if v.conflict and v.conflict.site==i then raidX,raidY=u,z end
if i==a.selectedSite then siteX,siteY=u,z end
local focus=not a.selectedSite and a.selectedOwner==a.owners[i]
if a.moves[i]>0 then dot(u,z,if focus then 11 else 10,white)end
dot(u,z,if focus then 9 else 8,night)
local tone=if a.selectedOwner and a.selectedOwner~=a.owners[i]then muted else colors[a.owners[i]]
dot(u,z,if focus then 7.5 elseif a.selectedOwner then 5.5 else 6.5,tone)
end
if raidX and badge then badge(v.conflict.kind,raidX,raidY,14)end
if siteX then
for _,dir in ipairs({-1,1})do
line(siteX+dir*14,siteY,siteX+dir*23,siteY,white,3)
line(siteX,siteY+dir*14,siteX,siteY+dir*23,white,3)
end
end
label("Territory history",716,137,488,white,face(39,true))
label("CAMPAIGN",1206,151,180,muted,caption,1)
local n=a.transfers
local transfers=(if a.partial then "At least " else "")..n..(if n==1 then " takeover" else " takeovers")
local across=" across "..a.touched..(if a.touched==1 then " site" else " sites")
label(if n>0 then transfers..across elseif a.partial then "No takeovers on record" else "No sites have changed hands",718,203,668,white,face(24,true))
local largest=1
for _,id in ipairs(a.order)do largest=math.max(largest,a.counts[id])end
local note
if a.peak>=2 then
note=(if a.ties>1 then a.ties.." sites tied" else v.sites[a.hot].label).."   /   "..a.peak.." takeovers"..(if a.ties>1 then " each" else "")
elseif a.counts.Vacant>0 then
note="Awaiting a new owner   /   "..a.counts.Vacant
else
note="Site ownership at the start of the campaign and today"
end
label(note,718,242,670,muted,small)
line(718,288,1389,288,rule)
label("OWNER",748,302,281,muted,caption)
label("START",1036,302,84,muted,caption,1)
label("NOW",1150,302,134,muted,caption,1)
label("NET",1300,302,85,muted,caption,1)
local loss=if signalColor then signalColor.War else pink
for k,id in ipairs(a.order)do
local first,now=a.starting[id],a.counts[id]
local diff=now-first
local z=341+(k-1)*34
local c=colors[id]
if a.selectedOwner==id then
rect(706,z-3,693,34,c,7,.18)
rect(699,z,4,28,c,2)
elseif not a.selectedOwner and id=="Crew" then rect(706,z-3,693,34,c,7,.10)end
if Emblems then Emblems.draw(id,728,z+13,12,c,rect,dot,line)else dot(729,z+14,6.5,c)end
label(a.labels[id],748,z,281,c,if id=="Crew" then body else face(23))
label(tostring(first),1036,z,84,muted,small,1)
rect(1150,z+11,80,6,muted,3,.15)
if now>0 then rect(1150,z+11,math.max(4,80*now/largest),6,c,3,.86)end
label(tostring(now),1236,z,48,white,body,1)
label(if diff==0 then "0" else string.format("%+d",diff),1300,z,85,
if diff>0 then colors.Crew elseif diff<0 then loss else muted,if diff==0 then small else body,1)
end
line(718,722,1389,722,rule)
if a.selectedSite then
label(v.sites[a.selectedSite].label,718,736,440,white,body)
label(a.labels[a.selectedOwner],1158,736,230,colors[a.selectedOwner],small,1)
else
label(if a.partial then "Earlier transfers are missing from this save." else "A takeover counts once the new owner moves in.",718,736,670,muted,small)
end
end
end)()

local MapMarkers=(function()
local function allowance(limit)
local used={}
return function(title,plain)
if used[title]then return title end
if limit==0 then return plain end
limit-=1 used[title]=true
return title
end
end
local ownerLabel=allowance(96)
local personLabel=allowance(68)
local guardLabel=allowance(12)
local intelLabel=allowance(48)
local searchLabel=allowance(48)
local function mapMarkers(vise,Nav,C,log,S,cfg)
local m={}
local tracker=Nav.BlipTracker.new()
local bridge=vise.gameui or{}
local objective=0x1857A152
local property=0xFA79D23F
local warehouse=0xD6D67A87
local npcTarget=0xBC57CCC5
local clock=0xFCB21626
local scarlet=0xD52D41
local colors={S4S=0xFF75BA,M7=0xFF9E42,Kingfishers=0x45C4FF,FinalChapter=0xBD99FF,
Kolt=0xEDDE5E,Polilla=0x42D9DB,PTT=0xA3DB54,Guardia=0x8A9EFF,Independent=0xDEDBD6,
Crew=0x5EF5C4,Vacant=0x738596,Contract=0x15242E,Target=0xFFFFFF}
local hideout,unknown=0x944E8C34,0x84BA40CC
local looks={
Contract={warehouse,0x15242E,0xFFC94A,1.18},
Search={unknown,0x15242E,0xFFC94A,1.18},
Target={npcTarget,0xFFFFFF,0xD3303E,1.32},
War={unknown,0xFFFFFF,scarlet,1.25},
Planned={unknown,0xFFFFFF,scarlet,1.18},
Pinned={hideout,0x101526,0x52DEFF,1.03},
Crew={hideout,colors.Crew,0x15242E,1.0},
Home={hideout,colors.Crew,0x15242E,1.1},
Takeover={clock,colors[C.player],0x15242E,1.04},
Objectives={unknown,0x191928,0xFF913D,1.04},
Bodyguard={hideout,colors.Crew,0x15242E,1.0},
Aid={hideout,0xFFC94A,0x15242E,1.12},
Encounter={unknown,0x101926,0xFFFFFF,1.12}
}
local styles,sites,warnings={},{},{}
local cursor,live,tracked=0,nil,nil
local contract,searchArea,legacy,following,conflict,claim,zone
local function warn(key,why)
if not warnings[key]then log(why)warnings[key]=true end
end
local api=bridge.map or{}
local rows,sprites={},{}
local groups={Contract="Contracts",Search="Contracts",Target="Contracts",Objectives="Contracts",Encounter="People",
Bodyguard="People",Aid="People",
Takeover="Crew",Crew="Crew",Home="Crew",War="Disputes",Planned="Disputes",Pinned="Tracked"}
local function acquire(f,name,opts)
local ok,id=pcall(f,name,opts)
if ok and type(id)=="number" and id>0 then return id end
return false
end
local function category(id)
if not api.style_remove or not api.row_add or not api.row_remove then return nil end
if rows.root==nil then
rows.root=acquire(api.row_add,"territory",{label="Perpetuity"})
if not rows.root then warn("row","Perpetuity filter unavailable. Keeping normal map icons.")end
end
if not rows.root then return nil end
local name=groups[id]or(if id:sub(1,7)=="Leader_" then "People" else "Territory")
if rows[name]==nil then
rows[name]=acquire(api.row_add,"territory_"..name,{parent=rows.root,label=name})
end
return rows[name]or rows.root
end
local artworkSet=Emblems or require("./emblems")
local crests=table.clone(artworkSet.art)
local intel={}
local ivory=0xFFF6CE
for owner,tint in pairs(colors)do
if crests[owner]and owner~=C.player and owner~="Vacant" then
local role="Intel_"..owner
intel[owner]=role
crests[role]=crests[owner]
looks[role]={hideout,tint,ivory,1.21}
groups[role]="Intel"
end
end
local function rgba(c)
return string.char(bit32.rshift(c,16),bit32.extract(c,8,8),bit32.band(c,255),255)
end
local near=false
local function stockParent(id)
if id=="Bodyguard" then return 0xFAAB68A9 end -- BLIP_STYLE_FRIENDLY
return if id~="Aid" and id~="Encounter" and crests[id]and id~="Planned" and id~="War" then property elseif near then(if id=="War" or id=="Planned" or id=="Target" then 0x63B83205 else property)else objective
end
local function artwork(id)
local art=crests[id]
if not art or not api.style_remove or not api.sprite_add or not api.sprite_remove then return nil end
if sprites[id]~=nil then return sprites[id]or nil end
local pin=id:sub(1,6)=="Intel_"
local tint=if pin then looks[id][2]else colors[id]or colors.Crew
if id=="Aid" then tint=looks.Aid[2]end
if id=="Encounter" then tint=looks.Encounter[3]end
local ground,mark=tint,0x101926
if id=="Takeover" then ground,mark=0x15242E,tint end
if id=="Planned" or id=="War" then tint,ground,mark=scarlet,scarlet,0xFFFFFF end
local bg,fg=rgba(ground),rgba(mark)
local pixels=table.create(8)
if id=="War" then
pixels[1]=artworkSet.flags(bg,fg)
else
for y=1,8 do
local line=""
for x=7,0,-1 do
line..=string.rep(if bit32.extract(art[y+1],x)==1 then fg else bg,3)
end
pixels[y]=string.rep(line,3)
end
end
sprites[id]=acquire(api.sprite_add,"operation_"..id,{shape=if pin then "pin" else art[1],fit="inside",width=24,height=24,
rgba=table.concat(pixels),rim=if pin then 11 elseif id=="Takeover" then 10 else 4,
rim_color=if pin then ivory else tint,ground=ground})
if not sprites[id]then warn("glyph","Custom map icons unavailable. Using tinted stock symbols.")end
return sprites[id]or nil
end
local function style(id)
if styles[id]~=nil then return styles[id]end
if type(api.style_add)~="function" then return nil end
local spec=looks[id]
local name,group,icon="operation_"..id,category(id),artwork(id)
local stock=if spec then spec[1]else warehouse
local tint=if spec then spec[2]else colors[id]
local parent=stockParent(id)
local opts={category=group,parent=parent,sprite=icon or stock,
sprite_color=if icon then 0xFFFFFF else tint,frame_color=if spec then spec[3]else 0x15242E}
local function publish()
opts.category=group
local h=acquire(api.style_add,name,opts)
if not h and group then
opts.category=nil
h=acquire(api.style_add,name,opts)
end
return h
end
local h=publish()
if not h and icon then
opts.sprite,opts.sprite_color=stock,tint
h=publish()
end
if not h then
opts.category,opts.parent=nil,if parent==property then objective else property
h=acquire(api.style_add,name,opts)
end
if h then styles[id]=h return h end
warn("style","Custom plates unavailable.")
return nil
end
local function badge(id)
local h,s=style(id),looks[id]
if h then return{style=h,scale=s[4]}end
if id=="Bodyguard" or id=="Aid" then
return{style=0x19365607,color=if id=="Aid" then Nav.COLORS.YELLOW else 0xE5F3941E,scale=s[4]}
end
local color=if id=="Encounter" then(Nav.COLORS and Nav.COLORS.WHITE)or 0x41DD2EAF
elseif id:sub(1,6)=="Intel_" then Nav.COLORS.WHITE or Nav.COLORS.YELLOW
elseif id=="Planned" or id=="War" or id=="Target" then Nav.COLORS.RED
elseif crests[id]then 0xE5F3941E else Nav.COLORS.YELLOW -- COLOR_TEAL for property markers
return{style=stockParent(id),sprite=s[1],color=color,scale=s[4]}
end
function m.contact()return badge("Encounter")end
local function legacySite(w)
local j=w.job
if j and j.active and not j.hunt and w.bases[j.site]and not w.bases[j.site].vacantUntil then return j.site end
end
function m.kind(w,i,pin)
if legacySite(w)==i then return "Contract" end
if w.war and w.war.site==i then return "War" end
if w.plan and w.plan.site==i then return "Planned" end
local cl=w.claim and w.claim.site==i and w.claim
if w.bases[i].tasks or(cl and cl.tasks)then return "Objectives" end
if w.bases[i].vacantUntil or cl then return "Takeover" end
local b=w.bases[i]
if intel[b.owner]and b.head and not b.head.due and S and S.informed and S.informed(w,i)then return "Intel" end
return if pin==i then "Pinned" else "Operation"
end
local function query(native,sig,...)
local ok,result=pcall(vise.native.call,native,sig,...)
if ok then return result end
warn(native,native.." unavailable: "..tostring(result))
return nil
end
local function present(row)
if not row or not row.id then return false end
local ok,x,y=pcall(vise.native.call,"MAP::GET_BLIP_COORDS","i32->v3",row.id)
if ok and type(x)=="number" and type(y)=="number" then
return(x-row.x)^2+(y-row.y)^2<16
end
return query("MAP::DOES_BLIP_EXIST","i32->b",row.id)==true
end
local function player()
local id=query("PLAYER::GET_PLAYER_INDEX","->i32")
return if type(id)=="number" and id>=0 then id else 0
end
local function selected(row)
return present(row)and query("MAP::_IS_STORED_ROUTE_TO_BLIP","i32,i32,b,b->b",player(),row.id,true,true)==true
end
local watch
local slot=2
local function releaseRoute()
if watch and watch.owned then tracker:stop_gps_route(slot)end
watch=nil
end
local function checkRoute(now,x,y)
if not watch or now<watch.at then return end
local row=watch.row
if not present(row)or(x and y and(x-row.x)^2+(y-row.y)^2<=35^2)then
releaseRoute()
return
end
local active=query("MAP::IS_WAYPOINT_ACTIVE","->b")
local same=false
if active then
local ok,a,b=pcall(vise.native.call,"MAP::_GET_WAYPOINT_COORDS","->v3")
same=ok and type(a)=="number" and type(b)=="number" and(a-row.x)^2+(b-row.y)^2<60^2
end
if watch.owned then
if active and not same then releaseRoute()
elseif watch.actor~=row.handle or(not row.handle and(row.x-watch.x)^2+(row.y-watch.y)^2>4)then
local stored=watch.stored
releaseRoute()
if active==false then watch={row=row,at=now+.5,stored=stored}end
else watch.at=now+.5 end
return
end
local found=query("PATH::GET_GPS_BLIP_ROUTE_FOUND","->b")
local stored=selected(row)
log("GPS check / "..row.title.." / stored="..tostring(stored).." / line="..tostring(found).." / waypoint="..tostring(active).." / matches="..tostring(same))
if found==false and(active==false or same)and(not watch.stored or stored)
and query("PATH::_HAS_ROUTE_IN_GPS_SLOT","i32->b",slot)==false
and query("PATH::_IS_PENDING_ROUTE_IN_GPS_SLOT","i32->b",slot)==false
and tracker:start_gps_route(slot,row.x,row.y,row.z,{entity=row.handle})then
watch.owned=true watch.at=now+.5
watch.actor,watch.x,watch.y=row.handle,row.x,row.y
log("Requested VISE route / "..row.title)
else watch=nil end
end
local fixed=if bridge.text_set and bridge.text_clear and vise.joaat then{}else nil
local function releaseCaption(row)
if row.key then
pcall(if row.fixed then bridge.text_clear else bridge.text_key_release,row.key)
row.fixed,row.key=nil,nil
end
end
local function remove(row)
if not row then return end
if following and following.row==row then
if selected(row)or(watch and watch.row==row and watch.owned)then following.row=nil else following=nil end
end
if watch and watch.row==row then releaseRoute()end
if row.id then tracker:remove_blip(row.id)end
releaseCaption(row)
end
local function caption(row,title,fallback,detail)
if fixed then
local n=row.index
if fixed[n]==nil then
local ok,key=pcall(vise.joaat,"perpetuity_map_site_"..n)
fixed[n]=ok and type(key)=="number" and key>0 and key or false
end
local key=fixed[n]
if key then
local ok,set=pcall(bridge.text_set,key,detail or title)
if ok and set==true then
if pcall(vise.native.call,"MAP::_BLIP_SET_TEXT_BY_HASH","i32,u32->",row.id,key)then
row.key,row.fixed,row.title,row.detail=key,true,title,detail
return true
end
pcall(bridge.text_clear,key)
if row.fixed then row.fixed,row.key=nil,nil end
end
fixed[n]=false
warn("text","Live map captions unavailable. Using shared labels and rounded timers.")
end
end
if type(bridge.text_key)=="function" and type(bridge.text_key_release)=="function" then
local ok,key,reason=pcall(bridge.text_key,title)
if ok and reason=="out_of_memory" then
warn("slots","VISE map text slots full. Check Operations for live timers until GTA restarts.")
if fallback then ok,key=pcall(bridge.text_key,fallback)end
end
if ok and type(key)=="number" and key~=0 then
local done=pcall(vise.native.call,"MAP::_BLIP_SET_TEXT_BY_HASH","i32,u32->",row.id,key)
if done then
releaseCaption(row)
row.key=key row.title=title row.detail=detail
return true
end
pcall(bridge.text_key_release,key)
end
end
warn("label","Map text unavailable. Check the VISE text bridge.")
return false
end
local function create(x,y,z,title,opts,fallback,index,detail)
local id=tracker:add_coord_blip(x,y,z,opts)
if not id then warn("marker","Map declined a marker: "..title)return nil end
local row={id=id,x=x,y=y,z=z,title=title,index=index}
caption(row,title,fallback,detail)
return row
end
function m.timing(w,i,kind)
if kind=="Takeover" then
local at=w.bases[i].vacantUntil
if not at then return "on exit" end
local minutes=math.ceil((at-w.world)/60)
if minutes<=0 then return "now" end
if minutes<60 then return "in "..minutes.."m" end
return string.format("in %dh %02dm",math.floor(minutes/60),minutes%60)
elseif kind=="Planned" then
return S.raidWait(w,true):lower()
elseif kind=="War" then
local seconds=math.ceil(w.war.ends-w.t)
if seconds<=0 then return "Live" end
return string.format("%d:%02d",math.floor(seconds/60),seconds%60)
end
return nil
end
local function clockTitle(w,i,kind)
if kind=="War" then
local left=w.war.ends-w.t
if left>180 then
return if w.bases[i].owner==C.player and left<=420 then "Turf war - within "..math.ceil(left/60).."m" else "Turf war"
end
return "Turf war - "..m.timing(w,i,kind)
end
if kind=="Planned" then return "Raid at "..S.raidTime(w)end
local at=w.bases[i].vacantUntil
if not at then return "Claim resolves on exit" end
if at-w.world<=3600 then return "Crew arrives "..m.timing(w,i,kind)end
local m15=math.ceil((at-w.world)/900)*15
if m15>1440 then return "Crew arrival pending" end
return string.format("Crew arrives within %dh %02dm",math.floor(m15/60),m15%60)
end
local arrivals={}
local focusX,focusY
local hidden={}
local function site(w,i,highlight,refresh,gps)
local p,b=C.sites[i],w.bases[i]
if p.retired then return end
local kind=m.kind(w,i,highlight and i)
local job=kind=="Contract"
local war,planned=kind=="War",kind=="Planned"
local officer=if kind=="Intel" then b.head.uid else nil
local show=w.options.sites or highlight or job or war or planned or officer~=nil or kind=="Objectives" or(w.claim~=nil and w.claim.site==i)
local old=sites[i]
if focusX and show and not highlight and not gps and not(w.claim and w.claim.site==i)
and(kind=="Operation" or kind=="Intel" or kind=="Takeover")
and(p.x-focusX)^2+(p.y-focusY)^2>1609.344^2 then
if old and((watch and watch.row==old)or selected(old))then return end
remove(old)
sites[i]=nil
hidden[i]=true
return
end
hidden[i]=nil
local timed=war or planned or kind=="Takeover"
local deadline=if planned then w.plan.at elseif war then w.war.ends else nil
local tick
if deadline and fixed and fixed[i]~=false then
tick=if planned then math.ceil((deadline-(w.lastCalendar or w.world))/60)
else math.max(0,math.ceil(deadline-w.t))
end
if timed and not refresh and old and old.id and old.kind==kind and old.show==show
and old.due==b.vacantUntil and old.owner==b.owner and old.deadline==deadline and old.tick==tick then return end
local plain="Operation - "..p.label
local title=if timed then clockTitle(w,i,kind)elseif kind=="Objectives" then "Finish site objectives" else kind.." - "..p.label
local home=kind=="Operation" and w.hq==i and b.owner==C.player
local detail
if officer then
local name=if S.displayName then S.displayName(b.head)else b.head.name
detail=(if highlight then "Pinned lead" else "Intel").." - "..name.." / "..p.label.." / "..C.groups[b.owner].label
title=intelLabel(detail,plain)
elseif kind=="Operation" and show then
detail=(if home then "Home base - "..p.label else plain).." / "..C.groups[b.owner].label
title=ownerLabel(detail,plain)
elseif timed and show and fixed and fixed[i]~=false then
if planned then
local left=m.timing(w,i,kind):gsub("^in ","")
detail=title..(if left~="" then " ("..left..")" else "").." / "..p.label
elseif war then
detail="Turf war - "..m.timing(w,i,kind).." / "..p.label.." / "..C.groups[b.owner].label
else
detail=(if b.vacantUntil then "Crew arrives "..m.timing(w,i,kind)else title).." / "..p.label
end
elseif show and fixed then
detail=title.." / "..C.groups[b.owner].label
end
arrivals[i]=if show then b.vacantUntil else nil
if timed and old and old.id and old.kind==kind and old.show==show then
old.due=b.vacantUntil old.owner=b.owner
old.deadline,old.tick=deadline,tick
if old.title~=title or(old.fixed and old.detail~=detail)then caption(old,title,old.fallback or plain,detail)end
return
end
if old and old.owner==b.owner and old.kind==kind and old.officer==officer and old.show==show and old.home==home and w.t<(old.retry or math.huge)then
if old.id and(old.title~=title or(old.fixed and old.detail~=detail))then
caption(old,title,plain,detail)
end
if not job or not old.id or w.t<(old.check or 0)then return end
old.check=w.t+2
if present(old)then return end
end
remove(old)
local opts
if officer then
opts=badge(intel[b.owner])
elseif show and home then
opts=badge("Home")
elseif show and looks[kind]then
opts=badge(kind)
elseif show then
if b.owner==C.player then opts=badge("Crew")
else
local h=style(b.owner)
opts=if h then{style=h,scale=1}else{style=property,sprite=warehouse,scale=1}
end
end
local fallback=if old and old.kind=="Operation" and old.owner==b.owner then old.title else plain
local row=if opts then create(p.x,p.y,p.z,title,opts,fallback,i,detail)else nil
if not row then
row={title=title,retry=w.t+(if job then 2 else 15)}
if w.options.sites and not opts then row.retry=w.t+30 end
elseif highlight or job or planned or war or officer then
log("Map icon: "..title.." | labelled="..tostring(row.key~=nil))
end
row.officer=officer
row.deadline,row.tick=deadline,tick
row.show=show row.kind=kind row.due=b.vacantUntil row.owner=b.owner row.fallback=fallback row.home=home
sites[i]=row
end
local px,py
local function far(p,r)return near and px and(p.x-px)^2+(p.y-py)^2>(r+150)^2 end
local function ring(p,r,c)
local id=tracker:add_radius_blip(p.x,p.y,p.z,r,{style=0x4A60B7C0,color=c})
if id and near then query("MAP::BLIP_ADD_MODIFIER","i32,u32->b",id,0xB170E8AF)end
return id
end
local function showZone(battle)
if battle and far(C.sites[battle],cfg.radius)then battle=nil end
if zone and zone.site~=battle then
if zone.id then tracker:remove_blip(zone.id)end
zone=nil
end
if battle and not zone then
local p=C.sites[battle]
zone={site=battle,id=ring(p,cfg.radius,Nav.COLORS.RED)}
if not zone.id then warn("area","No war radius on the map.")end
end
end
local function reposition(row,now,x,y,z)
if not row.id then return now<row.check end
if now>=(row.verify or 0)then
row.verify=now+2
if not present(row)then return false end
end
if(x-row.x)^2+(y-row.y)^2+(z-row.z)^2<=.16 then return true end
if not tracker:set_blip_coords(row.id,x,y,z)then
if now<row.check then return true end
local ok,bx,by=pcall(vise.native.call,"MAP::GET_BLIP_COORDS","i32->v3",row.id)
if not ok or type(bx)~="number" or type(by)~="number" or(x-bx)^2+(y-by)^2>=1 then return false end
row.check=now+1
end
row.x,row.y,row.z=x,y,z
return true
end
local function coords(x,y,z)
return type(x)=="number" and type(y)=="number" and type(z)=="number"
and math.abs(x)+math.abs(y)+math.abs(z)<math.huge
end
local mystery
function m.encounter(w,handle,x,y,z)
if mystery and mystery.handle~=handle then remove(mystery)mystery=nil end
if not handle or handle==0 or not coords(x,y,z)then return end
if not tracker.remove_blip or not(tracker.add_coord_blip or tracker.add_entity_blip)then return end
local now=w.t
if mystery and now<mystery.checkAt then return end
local native=vise.native and vise.native.call
local moving=native and tracker.set_blip_coords
if mystery and mystery.id then
if mystery.attached then
mystery.checkAt=now+2
if not native or query("MAP::DOES_BLIP_EXIST","i32->b",mystery.id)~=false then return end
mystery.x,mystery.y=x,y
if present(mystery)then return end
elseif moving then
mystery.checkAt=now+.2
if reposition(mystery,now,x,y,z)then return end
else
mystery.checkAt=now+1
if(x-mystery.x)^2+(y-mystery.y)^2+(z-mystery.z)^2<=.16 then return end
end
remove(mystery)
end
local opts=m.contact()
local id,attached
if moving and tracker.add_coord_blip then id=tracker:add_coord_blip(x,y,z,opts)end
if not id and tracker.add_entity_blip then
id=tracker:add_entity_blip(handle,opts)
attached=id and true
end
if not id and not moving and tracker.add_coord_blip then id=tracker:add_coord_blip(x,y,z,opts)end
local delay=if not id then 1 elseif attached then 2 elseif moving then .2 else 1
mystery={id=id,handle=handle,x=x,y=y,z=z,attached=attached,index=#C.sites+3,
check=now+1,verify=now+2,checkAt=now+delay}
if id and native then caption(mystery,"Nearby encounter")end
end
local funerals={}
function m.memorial(w,loss,spot,index)
index=index or 1
local funeral=funerals[index]
local family=loss and C.groups[loss.owner]
if not family or not spot or not coords(spot.x,spot.y,spot.z)
or not tracker.add_coord_blip or not tracker.remove_blip then
if funeral then remove(funeral)funerals[index]=nil end
return
end
local x,y,z=spot.x,spot.y,spot.z
if funeral then
if funeral.uid==loss.uid and funeral.x==x and funeral.y==y and funeral.z==z then
if w.t<funeral.checkAt then return end
funeral.checkAt=w.t+2
if present(funeral)then return end
end
remove(funeral)
end
local detail="Funeral / "..spot.label.." / "..family.label
if loss.name and#detail+#loss.name<=72 then detail..=" / "..loss.name end
funeral=create(x,y,z,intelLabel(detail,"Funeral"),m.contact(),"Funeral",#C.sites+3+index,detail)or{x=x,y=y,z=z}
funeral.uid,funeral.checkAt=loss.uid,w.t+2
funerals[index]=funeral
end
local escort
local function clearEscort()
if escort then remove(escort)escort=nil end
end
function m.bodyguard(w,a,pos)
if not a or not a.h or a.missing or not a.identity then clearEscort()return end
local uid,h=a.identity.uid,a.h
local role=if a.needsAid or a.aidCheck then "Aid" else "Bodyguard"
if escort and(escort.handle~=h or escort.uid~=uid or escort.role~=role)then clearEscort()end
if escort and w.t<escort.checkAt then return end
if escort and escort.attached then
if w.t>=escort.verify then
escort.verify=w.t+2
if query("MAP::DOES_BLIP_EXIST","i32->b",escort.id)==false then
local x,y,z=pos(h)
if not coords(x,y,z)then return end
escort.x,escort.y=x,y
if not present(escort)then clearEscort()end
end
end
elseif escort then
local x,y,z=pos(h)
if not coords(x,y,z)then return end
if not reposition(escort,w.t,x,y,z)then clearEscort()end
end
local name=if S and S.displayName then S.displayName(a.identity)else a.identity.name
local fallback=if role=="Bodyguard" then "Bodyguard" elseif a.aidCheck then "Checking recovery"
elseif a.usedAid then "Down, aid used" else "Bodyguard down"
local detail=fallback.." - "..name
if role=="Aid" and not a.usedAid then detail..=" / Crew > Roster > First aid" end
local title=guardLabel(detail,fallback)
if not escort then
local opts=badge(role)
local index=#C.sites+2
local id=tracker.add_entity_blip and tracker:add_entity_blip(h,opts)
if id then
escort={id=id,attached=true,index=index,title=title}
caption(escort,title,fallback,detail)
else
local x,y,z=pos(h)
if coords(x,y,z)then escort=create(x,y,z,title,opts,fallback,index,detail)end
escort=escort or{}
end
escort.uid,escort.handle,escort.role=uid,h,role
escort.check=w.t+1 escort.verify=w.t+2
elseif escort.id and(escort.title~=title or(escort.fixed and escort.detail~=detail))then
caption(escort,title,fallback,detail)
end
escort.checkAt=w.t+(if escort.id then .2 else 1)
end
local function activeHunt(w)
local j=w.job
if j and j.active and type(j.hunt)=="table" then return j,j.hunt end
end
local function huntKind(w,h)
return if h and(h.found or(w.options and w.options.easy==true))then "Target" else "Search"
end
local function radius(now,x,y,z,r)
local p={x=x,y=y,z=z}
if r and far(p,r)then r=nil end
local a=searchArea
if a and(not r or r~=a.radius or x~=a.x or y~=a.y or z~=a.z)then
remove(a)searchArea=nil a=nil
end
if not r or(a and now<a.verify)then return end
if a and a.id then
if present(a)or query("MAP::DOES_BLIP_EXIST","i32->b",a.id)==true then a.verify=now+2 return end
remove(a)
end
local id=ring(p,r,Nav.COLORS.YELLOW)
searchArea={id=id,x=x,y=y,z=z,radius=r,verify=now+2}
if not id then warn("search","No search radius on the map.")end
end
local function hunt(w,actor,x,y,z,paused)
local j,h=activeHunt(w)
local kind=huntKind(w,h)
local target=kind=="Target"
if following and(following.job~=w.job or not w.job.active)then following=nil end
if contract and(contract.job~=j or contract.uid~=j.uid or contract.kind~=kind)then
remove(contract)contract=nil
end
if not j then radius(w.t)return end
if live and(live.uid==j.uid or(actor and actor==live.handle))then m.clearLeader()end
if paused and contract and contract.handle then actor,x,y,z=contract.handle,contract.x,contract.y,contract.z end
if not target or not actor or not coords(x,y,z)then
actor=nil
if h.found and coords(h.lastX,h.lastY,h.lastZ)then x,y,z=h.lastX,h.lastY,h.lastZ
else x,y,z=h.x,h.y,h.z end
end
if not coords(x,y,z)then
remove(contract)contract=nil radius(w.t)return
end
local r
if not target then
r=if type(h.radius)=="number" and h.radius>0 and h.radius<math.huge then h.radius else 200
end
radius(w.t,x,y,z,r)
if contract and not reposition(contract,w.t,x,y,z)then remove(contract)contract=nil end
local approximate=target and not actor and not h.found
local source=if target and not approximate then(if S and S.displayName then S.displayName(j)else j.name)
else h.label
if contract and contract.source==source and contract.radius==r and contract.handle==actor and contract.approximate==approximate then return end
local plain=if approximate then "Target area" elseif target then "Contract target" else "Search area"
local detail=if approximate then plain.." - "..(source or "Contract")
elseif target then(if actor then "Target - " else "Last known - ")..(source or plain)
else plain.." - "..(source or "Contract").." / "..math.ceil(r).." m"
local title=if target and not approximate then personLabel(detail,plain)else searchLabel(detail,plain)
if not contract then
local opts=badge(kind)
contract=create(x,y,z,title,opts,plain,#C.sites+1,detail)or{title=title}
contract.job,contract.uid,contract.kind=j,j.uid,kind
contract.check,contract.verify=w.t+1,w.t+2
elseif contract.id and(contract.title~=title or(contract.fixed and contract.detail~=detail))then
caption(contract,title,plain,detail)
end
contract.source,contract.radius,contract.handle,contract.approximate=source,r,actor,approximate
end
local function restore(w,pin)
if not focusX then return end
focusX,focusY=nil,nil
for i in pairs(hidden)do site(w,i,i==pin)end
end
function m.refreshTimers(w,pin)
restore(w,pin)
showZone(w.war and w.war.site)
hunt(w,nil,nil,nil,nil,true)
for i,p in ipairs(C.sites)do
if p.retired or not w.bases[i]then continue end
local row=sites[i]
local kind=m.kind(w,i,pin)
if kind=="Intel" or kind=="War" or kind=="Planned" or
(row and(row.kind=="Intel" or row.kind=="War" or row.kind=="Planned" or
(row.id and row.kind==kind and kind=="Takeover")))then
site(w,i,i==pin,true)
end
end
end
local function restyle()
near=not near
for _,r in pairs(funerals)do remove(r)end
table.clear(funerals)
m.encounter()clearEscort()m.clearLeader()m.resetSites()showZone()radius(0)
remove(contract)contract=nil
for _,h in pairs(styles)do if h then pcall(api.style_remove,h)end end
table.clear(styles)
end
local function quiet(w)
if not near or w.t<(m.q or 0)then return end
m.q=w.t+.25
local a,b
if query("MAP::IS_WAYPOINT_ACTIVE","->b")then a,b=vise.native.call("MAP::_GET_WAYPOINT_COORDS","->v3")end
local function set(r,keep)
if not r or not r.id then return end
local far=not keep and r~=sites[tracked or 0]and not(watch and watch.row==r)and not(a and r.x and(r.x-a)^2+(r.y-b)^2<3600)
if far~=(r.q==true)then r.q=far query("MAP::BLIP_"..(if far then "ADD" else "REMOVE").."_MODIFIER","i32,u32->b",r.id,0x52521B55)end
end
set(contract)set(live)set(mystery)set(escort)
for _,r in pairs(funerals)do set(r)end
for i,r in pairs(sites)do
if r.kind and r.kind~="Operation" and r.kind~="Intel" and stockParent(r.kind)~=property then set(r,r.kind=="War" and w.bases[i].owner==C.player)end
end
end
function m.update(w,pin,x,y,actor,tx,ty,tz,focus)
if(w.options.near==true)~=near then restyle()end
px,py=x,y
if focus and x and y then
local started=not focusX
focusX,focusY=x,y
if started then
for i in pairs(sites)do site(w,i,i==pin)end
end
else restore(w,pin)end
hunt(w,actor,tx,ty,tz)
local active=legacySite(w)
if active and legacy~=active then style("Target")end
local battle=w.war and w.war.site
local hot=battle or(w.plan and w.plan.site)
local pending=w.claim and w.claim.site
showZone(battle)
if legacy and legacy~=active then site(w,legacy,legacy==pin)end
if tracked and tracked~=pin then site(w,tracked,false)end
if conflict and conflict~=hot then site(w,conflict,conflict==pin)end
if claim and claim~=pending then site(w,claim,claim==pin)end
legacy,tracked,conflict,claim=active,pin,hot,pending
if active then site(w,active,active==pin)end
if pin and pin~=active then site(w,pin,true)end
if hot and hot~=pin then site(w,hot,false)end
if pending and pending~=pin then site(w,pending,false)end
for i,due in pairs(arrivals)do
if i~=pin and w.bases[i].vacantUntil~=due then site(w,i,false)end
end
for _=1,3 do
cursor=cursor%#C.sites+1
if cursor~=pin and cursor~=active and cursor~=hot and cursor~=pending then site(w,cursor,false)end
end
tracker:tick()
checkRoute(w.t,x,y)
pcall(quiet,w)
end
function m.resetSites(keep)
focusX,focusY=nil,nil
table.clear(hidden)
for i,row in pairs(sites)do
if i~=keep then remove(row)sites[i]=nil arrivals[i]=nil end
end
cursor=0
tracked=nil
end
function m.clearLeader()
if live then remove(live)live=nil end
end
function m.leader(w,handle,i,x,y,z)
if not handle or not z then m.clearLeader()return end
local b=w.bases[i]
local job=legacySite(w)==i and w.job.uid==b.head.uid
if(activeHunt(w)and w.job.uid==b.head.uid)or(contract and contract.handle==handle)then
m.clearLeader()return
end
if not job and b.owner~=C.player and S and S.located and not S.located(w,i)then
m.clearLeader()
return
end
local plain=if job then "Contract target" else "Leader"
local name=if S and S.displayName then S.displayName(b.head)else b.head.name
local detail=(if job then "Target" else "Leader").." - "..name.." / "..C.groups[b.owner].label
local title=personLabel(detail,plain)
if live and(live.handle~=handle or live.job~=job or live.uid~=b.head.uid or live.owner~=b.owner
or not reposition(live,w.t,x,y,z))then m.clearLeader()end
if live and live.id and(live.title~=title or(live.fixed and live.detail~=detail))then
caption(live,title,plain,detail)
end
if not live then
local role=if job then "Target" else "Leader_"..b.owner
if not looks[role]then looks[role]={hideout,colors[b.owner],0x15242E,.91}end
local opts=badge(role)
live=create(x,y,z,title,opts,plain,0,detail)or{title=title}
live.job=job
live.owner=b.owner
live.uid=b.head.uid live.handle=handle live.check=w.t+1
log("Nearby "..title.." | marker="..tostring(live.id).." | labelled="..tostring(live.key~=nil))
end
end
function m.destination(w)
local i=legacySite(w)
if i then
if w.claim and w.claim.site==i then return end
local e=w.event
if e and e.field and e.person==w.job.uid and live and live.uid==w.job.uid then return live,"Target" end
return sites[i],"Base"
end
local j,h=activeHunt(w)
if not j then return end
local kind=huntKind(w,h)
if contract and contract.job==j and contract.uid==j.uid and contract.kind==kind and contract.id then
return contract,kind
end
return nil,kind
end
local function route(row,kind,manual,now)
if not present(row)then return false,"Waiting for this icon. Try GPS again shortly." end
local active=query("MAP::IS_WAYPOINT_ACTIVE","->b")
if active~=false and not manual then return false end
if active~=true and active~=false then return false,"Could not verify the current waypoint." end
if active~=true and selected(row)and query("PATH::GET_GPS_BLIP_ROUTE_FOUND","->b")~=false then
if watch and watch.row~=row then releaseRoute()end
return true
end
local previous
if active then
local read,x,y,z=pcall(vise.native.call,"MAP::_GET_WAYPOINT_COORDS","->v3")
if read and type(x)=="number" and type(y)=="number" and type(z)=="number" and
math.abs(x)+math.abs(y)>0 and math.abs(x)+math.abs(y)+math.abs(z)<math.huge then
previous={x,y,z}
end
end
if active and not tracker:clear_waypoint()then
log("Could not clear the current GPS destination.")
return false,"Could not replace the current route. Clear it on the map and try again."
end
releaseRoute()
local id=player()
local ok,result=pcall(vise.native.call,"MAP::_PLAYER_ADD_ROUTE_TO_BLIP","i32,i32->",id,row.id)
if not ok or result==false then
if previous and query("MAP::IS_WAYPOINT_ACTIVE","->b")==false then
pcall(vise.native.call,"HUD::_SET_NEW_WAYPOINT_AT_COORD","f32,f32,f32,i32->",previous[1],previous[2],previous[3],0)
end
log("GPS icon request failed: "..tostring(result))
return false,"GPS unavailable. Select the named icon on the map."
end
watch={row=row,at=now+1.5,stored=selected(row)}
log("GPS requested for player "..id.." / "..kind.." icon "..row.id.." / "..row.title.." ("..row.x..", "..row.y..")")
return true
end
function m.siteGPS(w,i)
if not C.sites[i]or C.sites[i].retired then return false,"Operation unavailable." end
site(w,i,not w.options.sites or tracked==i,nil,true)
local ok,why=route(sites[i],"Operation",true,w.t)
if ok then following=nil end
return ok,why
end
function m.navigate(w,request)
if not request and not following then return end
local j=w.job
local i=legacySite(w)
if not activeHunt(w)and(not i or(w.claim and w.claim.site==i)or w.bases[i].head.uid~=j.uid)then
following=nil
return false,if w.job and w.job.active then "Waiting for a search area." else "Contract no longer active."
end
if request and j~=request then return false,"The contract changed." end
if following and following.job~=j then following=nil end
local row,kind=m.destination(w)
if not request then
if not following or following.row==row or not row or not row.id then return end
if following.row and not selected(following.row)then following=nil return end
end
local ok,why=route(row,kind,request,w.t)
following=nil
if not ok then return false,why end
following={job=j,row=row}
return true
end
function m.stop()
m.encounter(nil,nil)
for _,row in pairs(funerals)do remove(row)end
table.clear(funerals)
clearEscort()
releaseRoute()
following=nil legacy=nil conflict=nil claim=nil
remove(contract)contract=nil
radius(0)
showZone(nil)
m.clearLeader()
m.resetSites()
tracker:cleanup()
local function drop(held,key,removeFn)
local id=held[key]
if id and removeFn then
local ok,done,why=pcall(removeFn,id)
if ok and(done or why=="not_found" or why=="game ui bridge changed")then held[key]=nil end
elseif not id then held[key]=nil end
end
for key in pairs(styles)do drop(styles,key,api.style_remove)end
if next(styles)==nil then
local children=false
for key in pairs(rows)do
if key~="root" then
drop(rows,key,api.row_remove)
if rows[key]then children=true end
end
end
if not children then drop(rows,"root",api.row_remove)end
for key in pairs(sprites)do drop(sprites,key,api.sprite_remove)end
end
if fixed then table.clear(fixed)end
end
return m
end
return mapMarkers
end)()

local Services=(function()
local service={}
function service.targetReady(call,state,h)
if state.camera==nil then
state.camera=call("CAMERA::IS_GAMEPLAY_CAM_RENDERING","->b")==true
end
local t=state.clock or 0
if not state.camera then state.resumeAt=t+500 return false end
if state.resumeAt and t<state.resumeAt and t>=state.resumeAt-500 then return false end
state.resumeAt=nil
return type(h)=="string" and#h==16 and h~=string.rep("\0",16)
and call("ENTITY::DOES_ENTITY_EXIST","h->b",h)==true
and call("ENTITY::IS_ENTITY_A_PED","h->b",h)==true
and call("ENTITY::IS_ENTITY_DEAD","h->b",h)==false
and call("PED::IS_PED_READY_TO_RENDER","h->b",h)==true
end

function service.waitFor(rt,log,reason)
rt.warmTime=0
if rt.settled or rt.ready then return end
rt.waitReasons=rt.waitReasons or{}
if not rt.waitReasons[reason]then
rt.waitReasons[reason]=true
log("Waiting for free roam / "..reason)
end
end

function service.interruption(vise,call)
if service.busy(vise)then return "mission or transition" end
if call("ANIMSCENE::_IS_CUTSCENE_PLAYING","->b")then return "cutscene" end
if call("CAMERA::IS_SCREEN_FADED_OUT","->b")then return "screen faded out" end
return nil
end

function service.settled(rt,call,me,delta,seconds,log)
if seconds==0 or rt.settled then return true end
if rt.warming~=me then
if rt.warming then service.waitFor(rt,log,"player changed")end
rt.warming=me rt.warmTime=0
end
if call("CAMERA::IS_GAMEPLAY_CAM_RENDERING","->b")==false then
service.waitFor(rt,log,"gameplay camera inactive")
return false
end
rt.warmTime+=math.min(delta,.125)
rt.settled=rt.warmTime>=seconds
return rt.settled
end
local function integer(n)
return type(n)=="number" and n>=0 and n<=2147483647 and n%1==0
end

function service.busy(vise)
if vise.story and vise.story.is_mission_active then
local ok,flag=pcall(vise.story.is_mission_active)
if ok and type(flag)=="boolean" then return flag end
end
if vise.gameui and vise.gameui.mission_flag then
local ok,flag=pcall(vise.gameui.mission_flag)
return ok and flag==true
end
return false
end

function service.population(rt,call,exists,closest,log)
local kind,tries,check=nil,0,0
local function nearby(k,x,y,z,r)
local set=call("ITEMSETS::CREATE_ITEMSET","b->i32",true)
if not integer(set)then return nil end
local ok,list=pcall(function()
local size=call("ENTITY::_GET_ENTITIES_NEAR_POINT","v3,f32,i32,i32->i32",x,y,z,r,set,k)
if not integer(size)then return nil end
local n=call("ITEMSETS::GET_ITEMSET_SIZE","i32->i32",set)
if not integer(n)or n>24 then return nil end
local rows,seen={},{}
for i=0,n-1 do
local item=call("ITEMSETS::GET_INDEXED_ITEM_IN_ITEMSET","i32,i32->i32",i,set)
if type(item)~="number" then return nil end
local h=call("MISC::_GET_PED_FROM_INDEXED_ITEM","i32->h",item)
if h and not seen[h]and exists(h)then
seen[h]=true
table.insert(rows,h)
end
end
return rows
end)
call("ITEMSETS::DESTROY_ITEMSET","i32->",set)
if ok then return list end
end
local function candidates(x,y,z,r)
if not kind or not rt.ready or r<=0 or r>16 then return nil end
return nearby(kind,x,y,z,r)
end
local function collect(x,y,z,r)
local rows=candidates(x,y,z,r)
if rows then return rows end
local h=closest(x,y,z,r,true)
return if h then{h}else{}
end
rt.candidates=candidates
rt.testPopulation=function(t)
if kind or tries>=4 or t<check or not rt.ready or not rt.me then return end
tries+=1
check=t+(if tries%2==0 then 8 else .4)
local k=if tries%2==1 then 1 else 3
local rows=nearby(k,rt.x,rt.y,rt.z,5)
if rows and table.find(rows,rt.me)then
kind=k
rt.asyncCandidates=collect
log("Nearby ped index verified / "..kind)
elseif tries==4 then
log("Nearby ped index unavailable. Using the existing search.")
end
end
end

local leads={["0X6B13B6B43F959856"]=true,["0XFBF1DAE41545B75D"]=true,
["0XB7431D4F0C0A634F"]=true,["0XA6B910D64A400959"]=true}
local function storyActor(call,h)
if not h or call("PLAYER::PLAYER_PED_ID","->h")~=h then return false end
local model=call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
return type(model)=="string" and leads[model:upper()]==true
end
function service.quote(vise,call,h)
local native=vise.native
if not vise.story or not native or not native.resolve then return nil end
for _,name in ipairs({"VISE::_BANK_ROOM","VISE::_BANK_CREDIT","VISE::_GET_BANK_BALANCE"})do
local ok,id=pcall(native.resolve,name)
if not ok or not id then return nil end
end
if not storyActor(call,h)then return{limit=0,reason="unavailable"}end
local room=call("VISE::_BANK_ROOM","->i64")
local before=call("VISE::_GET_BANK_BALANCE","u32->i64",0)
if not integer(room)or not integer(before)then return{limit=0,reason="unavailable"}end
local limit=math.max(0,math.min(room,2000000-before))
return{actor=h,limit=limit,before=before,reason=if limit==0 then "full" else nil}
end
function service.deposit(q,req,call,validSlot)
local r={id=req.id,amount=0,status=q.reason or "unavailable"}
if q.reason or req.amount>q.limit or not validSlot()or not storyActor(call,q.actor)then return r end
if call("VISE::_GET_BANK_BALANCE","u32->i64",0)~=q.before then return r end
r.before=q.before
r.status="uncertain"
local n=call("VISE::_BANK_CREDIT","i64->i64",req.amount)
if not validSlot()or not storyActor(call,q.actor)then return r end
local after=call("VISE::_GET_BANK_BALANCE","u32->i64",0)
if n==-1 and after==q.before then
r.status="unavailable"
elseif integer(n)and n<=req.amount and after==q.before+n then
r.amount=n r.after=after
r.status=if n==0 then "full" else "paid"
end
return r
end

local greetings={
Bold="Back again? Take a good look. I'm still here.",
Cautious="Keep your hands where I can see them.",
Hotheaded="You've got some nerve showing up here.",
Loyal="My people remember you, too.",
Resourceful="We could both use a clean way out."
}
function service.recognize(vise,rt,p,name,status,withFriend)
if not vise.subtitle or not vise.subtitle.show then return end
local line=if status=="Ally" then "Good to see you on your feet."
elseif status=="Truce" then "We had a deal. Let's keep it."
elseif withFriend then "Easy. You remember who I told you about?"
elseif p.tier then greetings[p.trait]or "I know that face. You remember mine?"
else "Wait. I know you."
local ok,id=pcall(vise.subtitle.show,name.."   "..line,3300)
if ok and type(id)=="number" and id>0 then rt.subtitle=id end
end
function service.silence(vise,rt)
if rt.subtitle and vise.subtitle and vise.subtitle.clear then pcall(vise.subtitle.clear,rt.subtitle)end
rt.subtitle=nil
end

function service.calm(w,rt,ui,call)
if ui.open or ui.talk or w.t<(rt.calmAt or 0)then return false end
local me=rt.me
if(call("PLAYER::GET_PLAYER_WANTED_LEVEL","h->i32",me)or 0)>0
or call("PED::IS_PED_SHOOTING","h->b",me)==true
or call("PED::IS_PED_IN_MELEE_COMBAT","h->b",me)==true
or(call("PED::COUNT_PEDS_IN_COMBAT_WITH_TARGET_WITHIN_RADIUS","h,v3,f32,i32->i32",me,rt.x,rt.y,rt.z,150,0)or 0)>0 then
rt.calmAt=w.t+4
return false
end
return true
end

function service.clearOfHunt(rt,x,y)
local q=rt.huntZone
return not q or(q.x-x)^2+(q.y-y)^2>70^2
end
function service.combine(hunt,visit)
if not visit then return hunt end
local group=table.clone(hunt)
group.roaming=visit
group.actors=table.clone(hunt.actors)
for _,a in ipairs(visit.actors)do table.insert(group.actors,a)end
if visit.e.quiet then group.e=table.clone(hunt.e)group.e.quiet=true end
return group
end

function service.streetSpots(rt,w,field,nearSite,walkable,clear,outing)
local points={}
for _,p in ipairs(rt.civilianSites or{})do
local d=(rt.x-p.x)^2+(rt.y-p.y)^2+(rt.z-p.z)^2
if w.t-p.t<=(if field then 90 else 180)and d>=25^2 and d<=(if nearSite then 60 else 105)^2
and math.abs(rt.z-p.z)<6 then table.insert(points,p)end
end
if field and#points<2 then return{}end
local plan=if field then outing(w)else nil
local offset=if plan then math.floor(math.abs(plan.ax*31+plan.by))else math.floor(w.t)
local spots={}
local function add(p)
if not p or not service.clearOfHunt(rt,p.x,p.y)then return end
if not field then
local d=(p.x-rt.x)^2+(p.y-rt.y)^2
if d<25^2 or d>105^2 then return end
end
for _,q in ipairs(spots)do
if(p.x-q.x)^2+(p.y-q.y)^2+(p.z-q.z)^2<3.2^2 then return end
end
if clear(p)then table.insert(spots,p)end
end
for n=1,math.min(14,#points)do
local p=points[1+(offset+n)%#points]
add(walkable(p.x,p.y,p.z))
end
if not field and#spots<3 then
for n=1,8 do
local angle=offset+n*.785398
local r=if n%2==0 then 35 else 49
local x,y=rt.x+math.cos(angle)*r,rt.y+math.sin(angle)*r
local p=walkable(x,y,rt.z,nil,"roam")
if p and math.abs(rt.z-p.z)<3 then x,y=p.x,p.y end
local ground=walkable(x,y,rt.z,nil,"huntGround")
if ground and math.abs(rt.z-ground.z)<3 then add(ground)end
if#spots>=4 then break end
end
end
return spots,plan
end
return service
end)()

return{localNews=LocalNews,chronicle=Chronicle,activity=Activity,contracts=Contracts,mail=Mail,controller=Controller,control=ControlPass,hunts=Hunts,huntParty=HuntParty,search=Search,assault=Assault,optics=Optics,sight=Sight,inbox=Inbox,navigation=Navigation,brand=Brand,crewPanel=CrewPanel,raid=Raid,team=Team,emblems=Emblems,mapKey=MapKey,atlas=Atlas,mapMarkers=MapMarkers,services=Services}
