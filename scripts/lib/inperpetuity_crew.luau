
local Economy=(function()
return function(C,cfg)
local T={cap=25000}
local function money(n)
return "$"..(if n>=1000 then string.format("%d,%03d",math.floor(n/1000),n%1000)else tostring(n))
end
function T.post(f,delta,why)
local before=f.funds
f.funds=math.clamp(before+delta,0,T.cap)
if why and before~=f.funds then f.change=f.funds-before f.reason=why end
end
local function overhead(site)
return 5*math.floor(site.rate/20+.5)
end
local function bonus(b)
return if b.head.trait=="Resourceful" then 25 else 0
end
local function replacements(f,n)
return 20*math.min(n,math.max(0,36-f.men))+3*math.min(n*4,math.max(0,100-f.supply))
end
function T.income(f,b,site,amount,n)
if b.owner~=C.player then
local cost=n*overhead(site)+replacements(f,n)
T.post(f,amount+n*bonus(b)-cost)
end
f.men=math.min(36,f.men+n)
f.supply=math.min(100,f.supply+n*4)
end
function T.summary(w,t,budget)
local f=w.families[t.id]
local gross,cost,count=0,0,0
for i,b in ipairs(w.bases)do
local site=C.sites[i]
if b.owner==t.id and not b.vacantUntil and not b.tasks and not site.retired then
gross+=site.rate+bonus(b)
cost+=overhead(site)
count+=1
end
end
t.members=f.men t.supply=f.supply t.reserve=f.funds t.pressure=f.heat
t.siteCount=count t.fundsText=money(f.funds)
t.upkeep=if budget then budget.wages or 0 else cost+replacements(f,count)
t.rate=if budget then budget.net else gross-t.upkeep
if type(f.reason)=="string" and type(f.change)=="number" then
t.cashLabel=f.reason t.cashGain=f.change>0
t.cashChange=(if t.cashGain then "+" else "-")..money(math.abs(f.change))
end
end
function T.tier(f)
return if f.funds>=15000 then 3 elseif f.funds>=7500 then 2 elseif f.funds>=2500 then 1 else 0
end
function T.power(f)
return math.min(9,math.sqrt(math.max(0,f.funds)/T.cap)*9)
end
function T.raidCost(f)return 240+150*T.tier(f)end
function T.launch(w)
local a=w.war
if a.support~=nil then return end
local f=w.families[a.attacker]
a.support=T.tier(f)
T.post(f,-T.raidCost(f),if a.support==0 then "Raid" else "Raid and reinforcements")
end
function T.vehicle(w,id)
local f=w.families[id]
if not f or id==C.player or(f.carAt and w.t-f.carAt<cfg.payEvery)then return end
T.post(f,-45,"Site vehicle")
f.carAt=w.t
end
local jobs={Patrol="Patrol",Skirmish="Street clash",DriveBy="Drive-by",Ambush="Ambush",
Reprisal="Retaliation",Extortion="Collection",Deal="Delivery",Execution="Hit"}
function T.plan(w,e)
if not e.visiting or e.quiet or not jobs[e.kind]then return end
local funds=w.families[e.owner].funds
if e.kind=="DriveBy" and funds<280 then e.kind="Skirmish" e.party=4 end
if e.kind=="Patrol" or e.kind=="Reprisal" then
e.party=math.min(e.party,math.max(1,math.floor((funds-30)/25)))
end
end
function T.deploy(w,e,actors)
local label=jobs[e.kind]
if not actors or not label or not e.visiting or e.quiet or e.billed then return end
local own,other=0,0
for _,a in ipairs(actors)do
if a.civilian then continue end
if a.other then other+=1 else own+=1 end
end
if own==0 then return end
e.billed=true
if e.owner~=C.player then
local price=if e.kind=="DriveBy" then 280 elseif e.kind=="Deal" then 90 else 30+25*own
T.post(w.families[e.owner],-price,label)
end
if other>0 and e.rival and e.rival~=C.player then
T.post(w.families[e.rival],-30-25*other,"Street clash")
end
end
function T.complete(w,e)
if not e.billed or e.settled or e.owner==C.player then return end
e.settled=true
if e.kind=="Deal" then T.post(w.families[e.owner],185,"Deal closed")
elseif e.kind=="Extortion" then T.post(w.families[e.owner],120,"Protection money")end
end
return T
end
end)()

local FamilyView=(function()
return function(v,rect,line,dot,label,paragraph,headingFit,face,width,badge,colors,ink,panel,rule,white,body,muted,focusBlue,mint,red,gold,pink,lilac,officerPerk,management,locator)
local t=v.tree
local posts=t.posts
local n=#posts
local accent=colors[t.id]or mint
local small,normal,bold=face(20),face(23),face(22,true)
local function dollars(value)
local digits=tostring(math.abs(value))
local first=digits:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
return(if value<0 then "-$" else "$")..first
end

rect(1,108,451,681,panel,0,.66)
line(452,108,452,789,rule)
headingFit(v.title,36,129,380,accent,37)
paragraph((t.profile or ""):gsub("%s+/%s+"," / "),37,182,380,body,small,24,2)
line(36,249,416,249,rule)
local function stat(x,title,value)
label(title,x,270,132,muted,small)
label(tostring(value),x,297,127,white,face(32,true))
end
stat(36,"Sites",t.siteCount or n)
stat(168,"Members",t.members)
stat(306,"Supplies",t.supply)
local function pair(y,title,value,c)
label(title,36,y,158,muted,small)
label(value,196,y,220,c,bold,1)
end
if t.crew then
label(t.crewNote,36,357,380,body,small)
else
pair(357,"Standing",t.stance or "Independent",body)
end
pair(394,"Turf wars",t.results,body)
local heat=math.clamp(t.pressure or 0,0,10)
label("Pressure",36,433,131,muted,small)
for i=1,10 do
rect(150+21*(i-1),443,17,7,if i>heat then rule elseif heat>=8 then red else gold,3)
end
label(heat.."/10",360,430,56,white,small,1)
line(36,484,416,484,rule)
label("Reserves",36,506,156,muted,normal)
headingFit(t.fundsText or dollars(t.reserve),176,494,240,white,37,1)
local rate=t.rate or 0
pair(552,"Net per cycle",(if rate>0 then "+" else "")..dollars(rate),if rate<0 then red elseif rate>0 then mint else body)
pair(589,"Upkeep",dollars(t.upkeep or 0),body)
line(36,646,416,646,rule)
label("Last transaction",36,668,380,muted,small)
if t.cashLabel and t.cashChange then
local span=math.min(155,width(t.cashChange,bold)+3)
paragraph(t.cashLabel,36,704,364-span,body,small,25,2)
label(t.cashChange,416-span,702,span,if t.cashGain then mint else red,bold,1)
else
label("No transactions yet",36,704,380,body,small)
end

local op=t.operation
local mapFocus=t.focus==false
local x,w=478,452
local left,right=978,1409
local span=right-left
line(954,130,954,764,rule)
local function title(x,text,active)
label(text,x,129,322,if active then white else body,face(26,true))
if active then rect(x,165,48,4,accent,2)end
end
title(x,"Territory",mapFocus and n>0)
title(left,if t.crew then "Crew assignments" else "Chain of command",not mapFocus and n>0)
if locator then
local project=locator(x,182,w,407,1)
if op then
label(op.index.." / "..n,x+w-100,133,100,muted,small,1)
local dense=n>8
local u,z
for _,pin in ipairs(t.pins)do
local px,py=project(pin)
px+=pin.dx py+=pin.dy
if pin.id==op.id then u,z=px,py
else
dot(px,py,if dense then 5.8 else 8,ink)
dot(px,py,if dense then 4.3 else 6,accent)
end
end
if u then
local radius=if dense then 11 else 15
dot(u,z,radius,ink)
dot(u,z,radius-1.5,if mapFocus then white else muted)
dot(u,z,radius-4,ink)
dot(u,z,radius-6,accent)
if mapFocus and not dense then
for _,s in ipairs({-1,1})do
line(u+s*16,z,u+s*20,z,white,2)
line(u,z+s*16,u,z+s*20,white,2)
end
end
end
local danger=op.kind=="War" or op.kind=="Planned"
local status=if op.status~="" then op.status else "Operating"
if op.timing then status..="   /   "..op.timing end
local state=if danger then red elseif op.kind=="Takeover" or op.kind=="Objectives" then gold else accent
dot(x+7,620,5,state)
label(status,x+22,607,302,state,face(20,true))
label(op.distance,x+w-125,607,125,body,small,1)
headingFit(op.site,x,if op.store or op.origin or op.warning then 636 else 646,w,white,30)
if op.warning then
paragraph(op.warning,x,686,w,red,small,24,3)
else
local note=op.store or op.origin
if note then label(note,x,676,w,muted,small)end
line(x,710,x+w,710,rule)
label(op.leader,x,720,w,body,small)
label("Income per cycle",x,752,250,muted,face(18))
label(dollars(op.rate),x+w-185,748,185,mint,bold,1)
end
end
end
if n==0 then
headingFit(if t.crew then "No assignments" else "No sites held",left,228,span,white,28)
paragraph(if t.crew then "Take a site to put a crew member in charge." else "Officers appear here when this family holds a site.",
left,274,span,muted,small,25,3)
return
end
local selected=math.clamp(t.selected or 1,1,n)
local chosen=posts[selected]
label(selected.." / "..n,right-100,133,100,muted,small,1)
local function status(p)
if p.unknown then return nil end
if p.down then return "Down","Down" end
if p.war then return "War","Turf war" end
if p.planned then return "Planned","Raid tip" end
if p.job then return "Contract","Contract" end
return nil
end
local rows=6
local fixed=if t.crew then 0 else math.min(2,n)
local room=rows-(if t.crew then 1 else fixed)
local offset=math.clamp(selected-fixed-math.ceil(room/2),0,math.max(0,n-fixed-room))
local bottom=right-(if n>fixed+room then 12 else 0)
local function node(i,y,level)
local p=posts[i]
local active=i==selected
local focus=active and not mapFocus
local role=if p then p.role else "Crew leader"
local name=if not p then "You" elseif p.due then "Vacant" else p.name
local mark=if p then status(p)else nil
local a=left+level*14
if level>0 then
line(a-7,y-24,a-7,y+21,rule,2)
line(a-7,y+21,a+4,y+21,rule,2)
end
if active then
rect(a,y,bottom-a,43,if focus then focusBlue else panel,10)
if not focus then rect(a,y+10,3,23,accent,2)end
end
label(role,a+12,y+11,115,if focus then white elseif level<2 then accent else muted,face(18))
local edge=bottom-(if mark then 32 else 10)
headingFit(name,a+126,y+9,edge-a-126,if p and p.due and not focus then muted else white,21,1)
if mark then badge(mark,bottom-16,y+21,10)end
end
local y=183
if t.crew then node(0,y,0)y+=47 end
for i=1,fixed do node(i,y,i-1)y+=47 end
if n>fixed+room then
local h=room*47-5
rect(right-4,y,4,h,rule,2)
rect(right-4,y+h*offset/(n-fixed),4,h*room/(n-fixed),muted,2)
end
for i=fixed+1+offset,math.min(n,fixed+room+offset)do
node(i,y,if t.crew then 1 elseif posts[i].role=="Enforcer" then 3 else 2)
y+=47
end
line(left,475,right,475,rule)
local m=v.memory
local kind,activity=status(chosen)
label(chosen.role,left,490,232,accent,face(20,true))
if activity then
label(activity,right-180,490,180,if kind=="War" or kind=="Planned" then red else gold,small,1)
elseif t.pinned and not chosen.unknown then
label("Pinned",right-180,490,180,pink,small,1)
elseif not t.crew and chosen.role=="Enforcer" and(t.lieutenants or 0)>1 and selected>2+t.lieutenants then
local lead=posts[3+(selected-3)%t.lieutenants]
if lead and not lead.due and lead.role=="Lieutenant" then
label("Under "..lead.name,left+114,492,span-114,muted,face(18),1)
end
end
headingFit(if chosen.due then "Vacant" else chosen.name,left,517,span,white,28)
if chosen.unknown then
label(if chosen.sought then "Ask a family member for a lead." else "Location unknown. Seek a lead.",
left,554,span,if chosen.sought then pink else muted,small)
else
label(chosen.site,left,554,span,body,small)
end
label(t.grudge,left,586,span,body,small)
local level=tonumber((t.grudge or ""):match("(%d+) / 5$"))
if level then
for k=1,5 do rect(right-150+(k-1)*31,595,26,7,if k>level then rule elseif t.crew then mint else gold,3)end
end
label(t.trait,left,618,span-76,white,face(20,true))
if m and m.rival then label("Rival",right-75,618,75,gold,face(20,true),1)end
local perk=t.temper and(if t.crew then management else officerPerk)[t.temper]
local detail=face(18)
y=if perk then paragraph(perk,left,646,span,body,detail,21,2)+3 else 646
y=paragraph(t.history or "",left,y,span,muted,detail,21,2)+3
if m and not chosen.unknown and not chosen.due then
local story=(m.arc~=m.trait and m.arc)or m.latest or m.change or m.turn or m.first
local room=math.floor((778-y)/21)
if story and room>1 then
y=paragraph(story,left,y,span,body,detail,21,math.min(2,room-1))+2
end
if m.bond and y<=757 then
paragraph(m.detail or m.bond,left,y,span,lilac,detail,21,math.floor((778-y)/21))
end
end
end
end)()

local World=(function()
local Catalog={
player="Crew",
nameRanges={15,25,40,60},
nameSizes={70,80,90,100,110,120,130},
nameHeights={-20,-10,0,10,20,30,40,50,60},
members={
["0x99AAB817C549B47E"]="Polilla",-- g_m_m_polillanegra_01
["0xA7612A347C55134D"]="Polilla",-- g_m_m_polillanegra_02
["0xDB2B16EA614DF668"]="PTT",-- g_m_m_fap_00
["0x7BF0A84891A9A1CD"]="PTT",
["0x304BA43AF11FFCD4"]="PTT",
["0xCD6D751BA0862BF7"]="PTT",
},
rivals={"S4S","M7","Kingfishers","FinalChapter","Kolt","Polilla","PTT","Guardia","Independent"},
groups={
Vacant={label="Vacant"},
S4S={
label="San4San",profile="S4S    /    Haitian street gang    /    La Perle",
models={
"0xAC15C475079DB8C2",-- g_m_m_san4san_ldr_00  -- vise-validate: model-hash
"0xB878414F80DF5B42",-- g_m_m_san4san_grd_00  -- vise-validate: model-hash
"0xBC50B64D025B33B9",-- g_m_m_san4san_00  -- vise-validate: model-hash
"0x9F0F8592F1316C90",-- g_m_m_san4san_cooks_00  -- vise-validate: model-hash
},
first={
"Jean","Andre","Kervens","Wesley","Fabrice","Yves","Rony","Wilner",
"Frantz","Marcel","Jocelyn","Jude","Mickael","Stevens","Jimmy","Edner",
"David","Emmanuel","Anthony","Michel","Wilson","Junior","Mackenson","Dany",
"Ricardo","Chris","Carl","Fritz","Jean-Luc","Patrick","Marlon","Luckner",
"Samuel","James","Wyclef","Lionel","Noah","Jeff","Jeremie","Maxime",
},
last={
"Pierre","Jean","Louis","Joseph","Charles","Baptiste","Michel","Etienne",
"Augustin","Francois","Jacques","Laurent","Desir","Saintil","Philippe","Toussaint",
"Alexis","Jean-Baptiste","Paul","Bonhomme","Pierre-Louis","Guillaume","Noel","Antoine",
"Dumont","Dorsainvil","Theodore","Jean-Pierre","Denis","Voltaire","Delva","Lafleur",
"Belizaire","Casseus","Chery","Moise","Celestin","Fleurant","Edouard","Dorvil",
},
},
M7={
label="M7",profile="Salvadoran street gang    /    Hamlet",
models={
"0x3A9068264B217056",-- g_m_m_m7mara_ldr_00  -- vise-validate: model-hash
"0x6EE1534010E24B98",-- g_m_m_m7mara_grd_00  -- vise-validate: model-hash
"0x738D7DEA1347CCC9",-- g_m_m_m7mara_00  -- vise-validate: model-hash
"0x704825B738D59AD6",-- g_m_m_m7mara_01  -- vise-validate: model-hash
},
first={
"Javier","Mateo","Cristian","Luis","Adrian","Andres","Jorge","Nicolas",
"Sebastian","Marco","Enrique","Hector","Raul","Emilio","Julian","Diego",
"Alejandro","Kevin","Fabian","Ruben","Manuel","Esteban","Daniel","Angel",
"Eduardo","Rafael","Josue","Victor","Oscar","Pablo","Ricardo","Miguel",
"Gabriel","David","Santiago","Roberto","Carlos","Ivan","Fernando","Tomas",
},
last={
"Rivera","Mendoza","Vargas","Ramos","Delgado","Cabrera","Ruiz","Medina",
"Navarro","Ortiz","Cruz","Serrano","Guzman","Morales","Silva","Castillo",
"Velasquez","Vega","Figueroa","Rojas","Acosta","Rosales","Torres","Campos",
"Herrera","Gomez","Soto","Jimenez","Padilla","Salazar","Pena","Santana",
"Flores","Molina","Paredes","Ponce","Estrada","Solis","Garcia","Reyes",
},
},
Kingfishers={
label="Kingfishers",profile="Smuggling gang    /    Grassrivers",
models={
"0x259B29E87849AFEE",-- g_m_m_kingfishers_ldr_00  -- vise-validate: model-hash
"0x9BF5447492AEEFE2",-- g_m_m_kingfishers_grd_00  -- vise-validate: model-hash
"0xC6781EFA67D2DAE7",-- g_m_m_kingfishers_00  -- vise-validate: model-hash
},
first={
"Levi","Clay","Wayne","Elliott","Blake","Luke","Austin","Malcolm",
"Brandon","Travis","Hugo","Jared","Seth","Isaac","Emmett","Evan",
"Walker","Leo","Omar","Rhett","Calvin","Jesse","Shane","Dylan",
},
last={
"Holland","Mercer","Miller","Landry","Dunn","King","Foster","Santos",
"Ford","Calhoun","Whitaker","Campbell","Moss","Pierce","Conrad","Parker",
"Bishop","Mack","Porter","Aguilar","Baxter","Holmes","Roy","Sawyer",
},
},
FinalChapter={
label="Final Chapter",profile="Motorcycle club    /    Ambrosia",
models={
"0x82CE64EDB982F29B",-- g_m_m_finalchapter_ldr_00  -- vise-validate: model-hash
"0x760B47539CCB62EF",-- g_m_m_finalchapter_grd_00  -- vise-validate: model-hash
"0xF409F72CEE49EDE6",-- g_m_m_finalchapter_00  -- vise-validate: model-hash
},
first={
"Cole","Logan","Bryce","Dean","Tyler","Aaron","Jace","Connor",
"Gavin","Russell","Alex","Trevor","Ethan","Max","Kyle","Derrick",
"Brady","Brian","Jackson","Cody","Jonah","Zachary","Roman","Brent",
},
last={
"Hale","Vance","Hendrix","Larson","Hayden","Ramsey","Reed","Ward",
"Steele","Graham","Higgins","Knox","Nolan","Burke","Murphy","Walsh",
"Oliver","Reeves","Fletcher","Bradley","Carver","Edwards","Ortiz","Lane",
},
},
Kolt={
label="Kolt & Associates",profile="Criminal clan    /    Port Gellhorn",
models={
"0x28A737E2064ED4DC",-- g_m_m_koltandassoc_ldr_00  -- vise-validate: model-hash
"0x575AB5E9B00466E4",-- g_m_m_koltandassoc_grd_00  -- vise-validate: model-hash
"0xBC9FF63ECE77DB3C",-- g_m_m_koltandassoc_00  -- vise-validate: model-hash
},
first={"Grant","Eli","Raymond","Wesley","Craig","Thomas","Victor","Oscar","Ryan","Ben","Aaron","Everett","Louis","Blake","Warren","Mason","Leo","Connor","Everett","Sean"},
last={"Roth","Keane","Weiss","Lang","Kingston","Hoffman","Decker","West","Boyd","Logan","Clay","Bell","Greer","Morales","Grant","Fields","Klein","Archer","Walsh","Dunn"},
},
Polilla={
label="La Polilla Negra",profile="Colombian cartel    /    Mariana County",
models={
"0x7905F33CCFC2E4E3",-- g_m_m_polillanegra_ldr_00  -- vise-validate: model-hash
"0xE3A74C7B8720055E",-- g_m_m_polillanegra_grd_00  -- vise-validate: model-hash
"0xB71CA950F8EADFE5",-- g_m_m_polillanegra_00  -- vise-validate: model-hash
},
first={"Daniel","Joaquin","Luis","Nicolas","Jose","Mario","Orlando","Rafael","Kevin","Andres","Edgar","Axel","Saul","Julio","Emmanuel","Hugo","Mateo","Oscar","Abel","David"},
last={"Vega","Diaz","Cruz","Navarro","Flores","Ruiz","Paz","Vasquez","Molina","Mejia","Ortiz","Montes","Santos","Salas","Franco","Reyes","Vera","Bravo","Soto","Solis"},
},
PTT={
label="PTT Youngin$",profile="Street gang    /    Southside",
models={
"0x724ABB11BF7F968F",-- g_m_m_cashcity_00  -- vise-validate: model-hash
"0x206AF37D527CB3E0",-- g_m_m_fap_01  -- vise-validate: model-hash
"0x344FA2B9A6AEA164",-- g_m_m_fap_02  -- vise-validate: model-hash
},
first={"Micah","Terrence","Bryce","Trey","Darnell","Terrell","Roman","Isaiah","Elijah","DeAndre","Chris","Corey","Tyler","Darius","Caleb","Tyrell","Camden","Sean","Malcolm","Jay"},
last={"Banks","Wilson","Jones","Reed","Williams","Ellis","Parker","Gaines","Barnes","Lawson","Taylor","Robinson","Young","Pierre","Wallace","Blake","Davis","Grant","Brown","Brooks"},
},
Guardia={
label="Guardia Brothers",profile="Cuban mob    /    Little Cuba and Balsero",
models={
"0xAD1E45F84BBCB6C0",-- g_m_m_guardia_ldr_00  -- vise-validate: model-hash
"0x47A40FB31D871395",-- g_m_m_guardia_grd_00  -- vise-validate: model-hash
"0x3A978560BD62CDE3",-- g_m_m_guardia_00  -- vise-validate: model-hash
},
first={"Ivan","Emilio","Ruben","Joel","Carlos","Diego","Fernando","Juan","Sebastian","Luca","Mario","Mateo","Jose","Gael","Eric","Martin","Cristian","Alex","Daniel","Xavier"},
last={"Ortiz","Salazar","Velez","Morales","Torres","Estrada","Ruiz","Castro","Pacheco","Delgado","Andrade","Correa","Martinez","Suarez","Ayala","Aguirre","Campos","Arias","Blanco","Rivas"},
},
Independent={
label="Other Criminals",profile="Unaffiliated crews across Leonida",
models={
"0xE530E201D561E896",-- g_m_m_cmp_ccart_00  -- vise-validate: model-hash
"0x0E84B9588F32D6CF",-- g_m_m_cmp_chop_grd_00  -- vise-validate: model-hash
"0x8B26CEBE69D22564",-- g_m_m_cmp_indwg_00  -- vise-validate: model-hash
},
first={"Ari","Ben","Kai","Ruben","RJ","Tom","Isaac","Alex","Luca","Caleb","Dean","Daniel","Felix","Damon","Kenny","Hector","Ian","Jordan","Brian","Vic"},
last={"Patel","Hart","Rivers","Park","Brooks","Shaffer","White","Cruz","Ali","Wu","Tran","Chen","Smith","Adams","Myers","Castro","Reed","Jones","Connor","Hall"},
},
Crew={
label="Your crew",profile="Your operation network",
models={
"0xF469F100A0C99134",-- a_m_x_aa_criminalcity_casual_mixed_mid_00  -- vise-validate: model-hash
"0x2D0764B63AE0CB7E",-- a_m_y_aa_streetwear_casual_mixed_mid_00  -- vise-validate: model-hash
"0xCB497456903293DE",-- a_m_x_aa_hiphop_casual_mixed_mid_00  -- vise-validate: model-hash
"0xBE87B459DB325423",-- a_m_y_aa_criminalinnercity_casual_mixed_low_00  -- vise-validate: model-hash
"0x7C560DE7DD8B77C6",-- a_m_x_aa_streetartist_casual_mixed_mid_00  -- vise-validate: model-hash
"0xF1B508C8730603AF",-- a_m_y_aa_skatewear_casual_mixed_mid_00  -- vise-validate: model-hash
"0xBDA922EA28C10A17",-- a_m_x_aa_criminalcitycrime_casual_mixed_mid_00  -- vise-validate: model-hash
},
legacy={
"0x4C526F3BBA2D8444",-- s_m_x_privatesecuritybodyguard_00  -- vise-validate: model-hash
"0x416BE529F9324D33",-- s_m_x_aa_privatesecurityhigh_00  -- vise-validate: model-hash
"0xB6652B39F971B7F6",-- s_m_x_di_privatesecurity_00  -- vise-validate: model-hash
},
first={
"Nick","Jamal","Leo","Rico","Kai","Ben","Marco","Marcus",
"Micah","Felix","Reggie","Josh","Ryan","Sean","Tony","Drew",
"Jae","Russ","Joel","Liam","Caleb","Nate","Eli","Owen",
},
last={
"Reyes","Bennett","Wallace","Clark","Grant","Lam","Patel","Morgan",
"Lin","Baker","Diaz","Payne","Silva","Nguyen","Rogers","Lopez",
"Park","Chen","Glover","Freeman","Martin","Velez","Perry","Frank",
},
},
},
siteCount=38,
sites={
{label="Casa Guardia",compound=0x2163727E,x=-1127.6,y=389.3,z=8,owner="Guardia",rate=95},-- /place/casa-guardia | elevation reference 8m away
{label="Cigar Import Front",compound=0x61D8ECE9,storefront="Palmis Liquor",x=-1065,y=1258.8,z=6,owner="Independent",rate=75},-- /place/cigar-import-front | elevation reference 8m away
{label="Illegal Sneaker Trade",compound=0x8D415898,x=-995.6,y=1490.6,z=5.5,owner="S4S",rate=110},-- /place/illegal-sneaker-trade | elevation reference 6m away
{label="JanJak's Garage",compound=0x0199CF00,x=-1263.9,y=1202.3,z=5.5,owner="S4S",rate=90},-- /place/janjaks-garage | elevation reference 7m away
{label="Kamar Devon Community Center",compound=0xCBC14F15,x=-1680.6,y=-1968.8,z=13.6,owner="PTT",rate=125},-- /place/kamar-devon-community-center | elevation reference 18m away
{label="La Perle Trap House",compound=0x67370147,x=-783.2,y=1707.5,z=4.8,owner="S4S",rate=105},-- /place/la-perle-trap-house | elevation reference 4m away
{label="Leonida Carrier Warehouse",compound=0x5FE3C3EA,x=-2341.3,y=692.8,z=4.5,owner="Independent",rate=85},-- /place/leonida-carrier-warehouse | elevation reference 6m away
{label="Parlor Apartments",compound=0x0C5EAB74,x=-1333.2,y=699.4,z=4,owner="S4S",rate=120},-- /place/parlor-apartments | elevation reference 7m away
{label="Saber Shipping Facility",compound=0xAE6567C4,x=-1537,y=579.3,z=4.4,owner="Guardia",rate=100},-- /place/saber-shipping-facility | elevation reference 28m away
{label="Saber Shipping Yard",compound=0xF7CAB3C1,x=-1417.7,y=181.4,z=3.5,owner="Guardia",rate=80},-- /place/saber-shipping-yard | elevation reference 6m away
{label="Slator Towing Inc",compound=0x28173BC2,x=-1426.6,y=-1343.4,z=4.9,owner="Independent",rate=115},-- /place/slator-towing-inc | elevation reference 2m away
{label="Sound4Sound Studio",compound=0xAE66D898,x=-390,y=1920.5,z=3.6,owner="S4S",rate=95},-- /place/sound4sound-studio | elevation reference 20m away
{label="Southside Trap House",compound=0x889F3695,x=-1713.2,y=-2158.6,z=7.5,owner="PTT",rate=75},-- /place/southside-trap-house | elevation reference 7m away
{label="Backroom Weed Front",retired=true,x=-6330.2,y=3286.8,z=5.8,owner="Independent",rate=110},-- /place/backroom-weed-front | elevation reference 6m away
{label="Brooks Boatworks",compound=0x8D5605C5,x=-6548,y=4338.2,z=3.5,owner="Kolt",rate=90},-- /place/brooks-boatworks | elevation reference 49m away
{label="June Warehouse",compound=0xE0937F4B,x=-6492.8,y=3557.9,z=4.3,owner="Kolt",rate=125},-- /place/june-warehouse | elevation reference 7m away
{label="Kingpin Bowling",compound=0xAB25EE93,x=-6380.4,y=3215.5,z=4.2,owner="Kolt",rate=105},-- /place/kingpin-bowling | elevation reference 8m away
{label="La Cascara Motel",compound=0xD07A0139,x=-6853.4,y=3958.9,z=5.7,owner="Kolt",rate=85},-- /place/la-cascara-motel | elevation reference 10m away
{label="Stash House",compound=0x4A01380E,x=-6355.4,y=4324.6,z=13.3,owner="Kolt",rate=120},-- /place/stash-house | elevation reference 5m away
{label="Fishing Shacks",compound=0x2E7A0F25,x=-4497.9,y=-4433.2,z=4.4,owner="Kingfishers",rate=100},-- /place/fishing-shacks | named venue 7m away
{label="Manatee Motel",compound=0x0043448F,x=-3008.1,y=-4114.9,z=3,owner="Kingfishers",rate=80},-- /place/manatee-hotel | elevation reference 9m away
{label="Mill Station Radar Base",compound=0xC6168629,x=-4941.5,y=-2545.4,z=3,owner="Independent",rate=115},-- /place/mill-station-radar-base | elevation reference 10m away
{label="Sunrise RV Park",compound=0x96C8A5C5,x=-3473.7,y=-4487.4,z=3,owner="Kingfishers",rate=95},-- /place/sunrise-rv-park | elevation reference 9m away
{label="Chatfield Storage & Logistics",compound=0xC41C3DEF,x=124.9,y=359.2,z=7.5,owner="Independent",rate=75},-- /place/chatfield-storage-and-logistics | elevation reference 19m away
{label="Ocean Beach Lab",compound=0x865FF13B,x=1814,y=602.5,z=4.5,owner="Independent",rate=110},-- /place/ocean-beach-lab | elevation reference 10m away
{label="Vespucci Mansion",compound=0x4058221E,x=495.5,y=1212.7,z=3,owner="Independent",rate=90},-- /place/vespucci-mansion | elevation reference 6m away
{label="Biker Hideout",compound=0x1DFA8E0E,x=-2012.4,y=3915.4,z=25.8,owner="FinalChapter",rate=125},-- /place/biker-hideout | elevation reference 9m away
{label="Farm Fix Meth Lab",compound=0x43CBEA22,x=-1196.8,y=3721.2,z=35.4,owner="FinalChapter",rate=105},-- /place/fam-fix-meth-lab | elevation reference 8m away
{label="Hog Stars Garage",compound=0x9571600D,x=-2763.5,y=4062.6,z=23.6,owner="FinalChapter",rate=85},-- /place/hog-stars-garage | elevation reference 8m away
{label="Irons Building Supply",compound=0x7BDF2CA6,x=-3017.3,y=3963.1,z=25.4,owner="FinalChapter",rate=120},-- /place/irons-building-supply | elevation reference 6m away
{label="Exotic Animals Front",compound=0x02FF4AE9,x=-2453.3,y=-5979.6,z=4.4,owner="Independent",rate=100},-- /place/exotic-animals-front | elevation reference 7m away
{label="Palmer Fishing Warehouse",compound=0xDFBBA237,x=-5349.1,y=-3135.2,z=5.5,owner="Polilla",rate=80},-- /place/palmer-fishing-warehouse | elevation reference 16m away
{label="Nova Auto Junkyard",compound=0x8E304CE4,x=-2473.7,y=-3406.7,z=9.3,owner="M7",rate=115},-- /place/nova-auto-junkyard | elevation reference 11m away
{label="Weed Grow",compound=0x2C2805FA,x=-1356,y=7112.8,z=32.3,owner="M7",rate=95},-- /place/weed-grow | elevation reference 96m away
{label="Watson Bay Safehouse",compound=0x70E97B95,x=-4569.8,y=-2935.7,z=0,owner="Polilla",rate=75},-- /place/watson-bay-safehouse | elevation reference 12m away
{label="Industrial Weed Grow",compound=0x4B3CABC3,x=-5334,y=-1167.1,z=41.5,owner="Independent",rate=110},-- /place/industrial-weed-grow | elevation reference 355m away
{label="Gas Station Meth Front",compound=0x7C52E132,x=-3375,y=2821.6,z=12.8,owner="Independent",rate=90},-- /place/gas-station-meth-front | elevation reference 7m away
{label="Carter Mining Boathouse",compound=0xD8E66F3B,x=-3886.3,y=8594.9,z=6.2,owner="Independent",rate=125},-- /place/carter-mining-boathouse | elevation reference 12m away
{label="Walker Farm",compound=0xE1BE0096,x=-4709.6,y=4151.1,z=43.8,owner="Independent",rate=105},-- /place/walker-farm | elevation reference 31m away
},
}

Catalog.women={
S4S={"0x339426C6C267F239"},-- g_f_m_san4san_00
Guardia={"0xD507B1E6ED90A635"},-- g_f_m_guardia_00
Kolt={"0x31409CE62C250BDE"},-- g_f_m_koltandassoc_00
M7={"0xE0C62E31266A361A"},-- g_f_m_m7mara_00
FinalChapter={"0x1FBF3726A9B86031"},-- g_f_m_finalchapter_00
Kingfishers={"0xE04258F0C2377648"},-- g_f_m_kingfishers_00
Polilla={"0x9739BBF778300C33"},-- g_f_m_polillanegra_00
PTT={"0xBD770653856867A6","0x2565FF1B35C166F7"},-- cashcity and fap
Independent={
"0x177DF0988D6088B1",-- cmp_bowl_f_00  -- vise-validate: model-hash
"0xE3DA5522A9365C52",-- cmp_seed_f_00  -- vise-validate: model-hash
"0x7DEDF9D2224F94BC",-- ie_flrob_f_00  -- vise-validate: model-hash
},
Crew={
"0x3BB7CAE8B80323BC",-- a_f_x_aa_criminalcity_mixed_mixed_mid_00  -- vise-validate: model-hash
"0xDA38B803052ADE88",-- a_f_y_aa_streetwear_casual_mixed_mid_00  -- vise-validate: model-hash
"0x09BA59DF13C72376",-- a_f_y_aa_hiphop_casual_mixed_mid_00  -- vise-validate: model-hash
},
}
local women={}
for owner,pool in pairs(Catalog.women)do
local g=Catalog.groups[owner]
for _,id in ipairs(pool)do
women[id:upper()]=id
table.insert(g.models,id)
if owner~=Catalog.player and owner~="Independent" then Catalog.members[id]=owner end
end
end
function Catalog.womanModel(model)
if type(model)=="string" then return women[model:upper()]end
return nil
end
function Catalog.isWoman(p)
return p.female==true or Catalog.womanModel(p.look or p.guardModel)~=nil
end
function Catalog.pickWoman(owner,seed)
local pool=Catalog.women[owner]
if not pool then return end
local n=bit32.bxor(math.floor(seed),0x72AB31)*48271%2147483647
n=bit32.bxor(n,bit32.rshift(n,13))*48271%2147483647
if n%3==0 then return pool[1+math.floor(n/3)%#pool]end
return nil
end
return Catalog
end)()

local Districts=(function()
local places={
{label="247 Gas - West Kalaga",x=-4049.1,y=7184.3,z=65.6,radius=115},
{label="Redshaw's Gasoline",x=-3155.3,y=6972.4,z=139.8,radius=95},
{label="Lennie's Diner",x=-5173.8,y=6900.4,z=39,radius=105},
{label="Globe Oil Gas - Grayson",x=-5765.9,y=6619.7,z=16.1,radius=90},
{label="Trotman's Supermarket",x=-1124.6,y=6470.7,z=31.7,radius=100},
{label="One-Eyed Willie's Auto Shop",x=-1850.2,y=5649.4,z=28.7,radius=105},
{label="Paradise Wines Vineyard Bar",x=-3351.4,y=5342,z=45,radius=120},
{label="Thrillbilly Mud Club Drinks Tent",x=-3776.5,y=4914.1,z=19,radius=120},
{label="Ambrosia Raceway Park",x=-2978.9,y=4638.7,z=25.7,radius=120},
{label="Wine Stand",x=-5744.9,y=4245.6,z=25.9,radius=95},
{label="Arrow Gas - Waning Sands",x=-321.3,y=4232.3,z=6,radius=105},
{label="Ambrosia Farms",x=-3757,y=4214.1,z=48.8,radius=130},
{label="Frontier Mini Golf",x=-278.3,y=3736.3,z=8.6,radius=100},
{label="Port Gellhorn Motel",x=-5362.8,y=3483.1,z=67.3,radius=90},
{label="Arrow Gas - Belville",x=-781.3,y=2837.6,z=8.3,radius=100},
{label="Cellerica Center",x=-1294.6,y=2700,z=11.2,radius=105},
{label="Raceway Garage",x=-6786.2,y=2331.2,z=18.8,radius=110},
{label="Pay 'n' Spray - Washington Beach",x=1488.3,y=2146.1,z=5.5,radius=90},
{label="Y Hotel Outdoor Bar",x=2061.3,y=1608.3,z=4.7,radius=90},
{label="Swampy Sal's Safari",x=-3303.3,y=1402.7,z=4.7,radius=125},
{label="Mamma Cita's Cafe - Ocean Beach",x=1682.6,y=1343.9,z=3.1,radius=95},
{label="RON Car Wash - Balsero",x=-2032.1,y=1146.6,z=6.4,radius=95},
{label="Xero Food Mart - South Kelly County",x=-5332.2,y=1097.7,z=57.5,radius=85},
{label="Elena's Fruit Market",x=-2883.3,y=758.7,z=3.7,radius=105},
{label="King Gator Adventure Golf",x=-3880.6,y=705.8,z=5.1,radius=125},
{label="Galina Opera House",x=-491.7,y=700.7,z=4.2,radius=95},
{label="Harrison Harbor",x=1322.3,y=301,z=3.9,radius=85},
{label="Coffee Bandstand",x=-6975.5,y=276.4,z=13.6,radius=85},
{label="Marbles - West Vice-Dale County",x=-4411.6,y=241.3,z=11.2,radius=125},
{label="RON Car Wash - Salton",x=-1984.7,y=198.3,z=3.3,radius=95},
{label="Knick Knack Paddle Shack",x=-268.7,y=-49.3,z=3,radius=95},
{label="Romeo Cole Beachside Bar",x=2015,y=-54.4,z=2.8,radius=90},
{label="Wyman's Auto Salvage",x=-5982.3,y=-177.1,z=3.6,radius=115},
{label="Shady Grove Mall",x=-791.7,y=-253.3,z=3,radius=100},
{label="Hickston Haul",x=-4273.3,y=-353,z=12.3,radius=120},
{label="Willie's Service Center",x=-1425.1,y=-550.4,z=3.4,radius=95},
{label="Sunrise Motel",x=-947.4,y=-930.3,z=3.2,radius=95},
{label="South Shore Tower",x=-654,y=-1290.4,z=2.8,radius=95},
{label="Brodies Snack Bar - Catalan Key",x=43.5,y=-1659,z=7.1,radius=95},
{label="Aqua Stadium",x=597.2,y=-1856.6,z=2.3,radius=120},
{label="Vice City Hall",x=-971.5,y=-2165.6,z=3.7,radius=110},
{label="Pelican Valley Center",x=-3815.3,y=-2650.4,z=14,radius=95},
{label="Leonida Truck Stop",x=-3271.6,y=-2961.4,z=8.8,radius=110},
{label="Paradise RV Park",x=-4043.7,y=-3123.8,z=7.5,radius=95},
{label="Randy's Big Gas Mart",x=-4849.5,y=-3373.8,z=4.1,radius=90},
{label="Grassrivers Cafe & Deli",x=-2667.2,y=-4724.9,z=3,radius=90},
{label="The Rusty Anchor Outdoor Bar",x=-2258.6,y=-5264.9,z=4.3,radius=90},
{label="Jeb's Snack Bar",x=-2028,y=-5644.8,z=3.7,radius=95},
{label="The Wonder Whale Picnic Area",x=-2907.2,y=-6384.2,z=3.8,radius=90},
{label="Xero Gas - Southwind",x=-6393.8,y=-6403.9,z=3.2,radius=85},
}
for _,venue in ipairs(places)do venue.radius*=1.5 end
return places
end)()

local Tips=(function()
return{
"Five dollars of gas buys a remarkably long wait for change.",
"The price at Redshaw's prompted a request to speak to Redshaw.",
"Lennie's will keep a cup full long after the conversation has run out.",
"A driver from Grayson owes a little money and an explanation for the mileage.",
"Someone has gone into Trotman's with a grocery list in two handwritings.",
"Willie promised ten minutes. I understand that was some time ago.",
"The vineyard owes a refund on a case that improved very little with age.",
"They came to collect a wager. The color of the winning truck is in dispute.",
"There is a small fortune riding on a lap time taken with a wristwatch.",
"A bottle is on hold until somebody remembers the year of the wedding.",
"A ride is due at Arrow. The driver was told only to look for sand.",
"Someone at the farm is counting a delivery for the third time.",
"Two adults have asked for a ruling on a very short putt.",
"A guest in Gellhorn is waiting for the return of a surprisingly large deposit.",
"An old acquaintance buys gas in Belville on the company card. Lunch, too.",
"Both parties agreed on Cellerica. Each expects the other to speak first.",
"The garage is fitting a part with a more respectable history than the car.",
"They are waiting for a shade of blue a witness might call green.",
"One drink went on a room bill. The hotel would now like a room number.",
"A refund was requested at Sal's. Apparently the wildlife was too far away.",
"Mamma Cita's is a good place to wait for an apology over coffee.",
"They've paid for a second wash. A little of the old lettering still shows.",
"A winning ticket from Xero is being checked by several interested parties.",
"Elena has been asked to put aside a crate until the buyer finds a car.",
"The loser at King Gator is supposed to pay up in person.",
"An admirer of the opera has promised the same two tickets to three people.",
"A boat is due in. Its owner has given the harbor a rather generous estimate.",
"The invitation for coffee at the bandstand left out the hour.",
"The receipt says Marbles. Whoever signed it has agreed to come and explain.",
"At Salton the wash is quick. Getting a dent acknowledged takes a little longer.",
"One paddle went missing. The owner would like the matter settled on dry land.",
"A stranger at Romeo Cole offered to settle an old tab. It runs to four pages.",
"Wyman's may have the other half of a very expensive car.",
"A shopping bag is changing hands at Shady Grove. The buyer wants a receipt.",
"A pickup at Hickston Haul is already two lunches late.",
"Willie's has offered to show them exactly what a diagnostic fee buys.",
"Two guests are due to check out of Sunrise under the same name.",
"A delivery for South Shore Tower requires a signature nobody will volunteer.",
"The lunch order at Brodies was placed one sandwich at a time.",
"Somebody at Aqua Stadium has a spare ticket and a high opinion of it.",
"City Hall has promised a decision by the close of somebody's business day.",
"The invitation said Pelican Valley Center. The host is still giving directions.",
"Try the tree line first. A man can watch the trucks for hours from a little shade.",
"A space at Paradise is paid for. The RV is still a matter of negotiation.",
"A debt at Randy's is due when the shift ends. Interest is payable in cash.",
"A regular at the deli is due to return a borrowed car over lunch.",
"At the Rusty Anchor, an offer of one last round has been renewed twice.",
"Jeb's has agreed to make change for a bill of questionable parentage.",
"Someone volunteered to bring ice to the picnic. The matter is growing urgent.",
"A Southwind driver is bringing a gas can and, one hopes, the right fuel.",
}
end)()

local Venues=(function()
return{
{label="Robinsons Bakery",x=-300.2,y=2298.9,z=3.5,radius=150,limit=44,
tip="The baker once put my name on a cake and asked how many people knew.",area="city",poi=630},
{label="RON Car Wash - Bayside",x=-56.4,y=1933.8,z=3.1,radius=155,limit=42,
tip="A second wash costs less than explaining where the first lot of mud came from.",area="city",poi=637},
{label="Pronto Art",x=-316.7,y=1667.3,z=3,radius=135,limit=38,
tip="I had my portrait done here in ten minutes and have spent years growing into it.",area="city",poi=2337},
{label="Status Auto Imports",x=-587.6,y=1457,z=5,radius=140,limit=40,
tip="The salesman let me choose the mileage before we discussed the price.",area="city",poi=2482},
{label="Dynamix Fitness",x=-367.4,y=1510,z=4,radius=135,limit=38,
tip="My membership has survived three changes of management without a visit from me.",area="city",poi=209},
{label="Y Hotel Outdoor Bar",x=2061.3,y=1608.3,z=4.7,radius=155,limit=38,
tip="At the Y, I once charged a drink to a room the hotel had yet to build.",area="city",poi=752},
{label="Mamma Cita's Cafe - Ocean Beach",x=1682.6,y=1343.9,z=3.1,radius=145,limit=36,
tip="Mamma Cita's coffee gave me time to reconsider an apology I had nearly made.",area="city",poi=542},
{label="Vice City Pawn",x=-669.3,y=1173.8,z=4.1,radius=145,limit=36,
tip="I bought my watch back here and found somebody had kindly wound it.",area="city",poi=255},
{label="Rideout Customs",x=-872.3,y=975,z=4.8,radius=140,limit=39,
tip="I asked for a discreet color and was shown a photograph of my own car.",area="city",poi=59},
{label="Black Spot Tattoo",x=1798.3,y=965.8,z=4,radius=140,limit=36,
tip="A lady here offered to put a date under my name once I was through with it.",area="city",poi=218},
{label="Aural Expert",x=1576.3,y=512.1,z=3.5,radius=145,limit=38,
tip="I tried a pair of headphones here and heard a little cough I recognized.",area="city",poi=764},
{label="Galina Ballet Opera House Deli",x=-497.8,y=688.3,z=3.6,radius=160,limit=44,
tip="The deli once sold me a sandwich in two acts, with a pickle at the interval.",area="city",poi=457},
{label="Wildland Zoo Beach Bar",x=105.7,y=583.3,z=3.1,radius=135,limit=34,
tip="I rather envy an animal whose visiting hours are posted in advance.",area="city",poi=742},
{label="Caribbean Cuisine",x=-1376.3,y=439.4,z=2.4,radius=135,limit=35,
tip="I still owe the cook an apology for asking how hot the sauce could possibly be.",area="city",poi=1684},
{label="Muscle Sands",x=2016.1,y=403.8,z=3.2,radius=155,limit=42,
tip="It takes considerable strength to put a weight down quietly on a public beach.",area="city",poi=211},
{label="Las Palomas Restaurant",x=-1015,y=164.4,z=1.5,radius=135,limit=35,
tip="I booked a table for one here and was asked if I was quite sure.",area="city",poi=2075},
{label="Crust Fund - Downtown",x=-387.2,y=323.7,z=3,radius=150,limit=40,
tip="The last time I bought a slice here the fellow cut round a thumbprint for me.",area="city",poi=405},
{label="Lizzy's Glizzies",x=-17.1,y=98.2,z=2.9,radius=145,limit=36,
tip="Lizzy once asked whether I was any relation, a courtesy I seldom receive.",area="city",poi=527},
{label="The Good Dough Bagel Co. - Downtown",x=-862,y=87.7,z=2.9,radius=135,limit=34,
tip="I have a standing order for a dozen bagels and a private arrangement for the thirteenth.",area="city",poi=686},
{label="Spire Theatre",x=-1212.8,y=73.4,z=1.1,radius=140,limit=36,
tip="At the Spire I once applauded a man who was trying to find his seat.",area="city",poi=2466},
{label="Romeo Cole Beachside Bar",x=2015,y=-54.4,z=2.8,radius=150,limit=38,
tip="A beach bar is a poor place to resign if your employer has bought the next round.",area="city",poi=632},
{label="Spicy Mermaid Outdoor Bar",x=-475.1,y=-208.8,z=3.4,radius=150,limit=40,
tip="The Mermaid sent me a birthday drink in April and I have kept that birthday.",area="city",poi=654},
{label="Gino's Nitrogen Ice Cream",x=-990.5,y=-1020.3,z=2.6,radius=145,limit=36,
tip="Gino's is the only place I have been asked how cold I wanted my ice cream.",area="city",poi=460},
{label="Frank's Waffles",x=-1210.3,y=-1216.9,z=3.9,radius=140,limit=35,
tip="Frank gave me a little jug of syrup and left the important decisions to me.",area="city",poi=452},
{label="Voodoo Tiki",x=-1267.2,y=-1631.6,z=8.7,radius=145,limit=36,
tip="I took the little umbrella home and have since mislaid the suit it came in.",area="city",poi=738},
{label="Reggie's Family Soul Food",x=-1977.6,y=-2003.8,z=4.9,radius=155,limit=42,
tip="Reggie once packed me a second supper on the strength of my appearance.",area="city",poi=621},
{label="The Rusty Anchor Outdoor Bar",x=-2258.6,y=-5264.9,z=4.3,radius=155,limit=38,
tip="My tab at the Anchor is old enough to order a drink of its own.",area="keys",poi=692},
{label="The Inked Mermaid",x=-2115.6,y=-5481.2,z=5.2,radius=140,limit=34,
tip="The Mermaid quoted me by the letter, so I am grateful to both my parents.",area="keys",poi=2572},
{label="Key Lento Yard Sale",x=-2278.8,y=-5542.7,z=3.3,radius=140,limit=37,
tip="I found my good hat at this sale a full day before I noticed it was gone.",area="keys",poi=118},
{label="The Cheeky Mutineer",x=-2530.2,y=-5715.5,z=3.1,radius=145,limit=36,
tip="I made a small speech on loyalty here and the barman gave me a drink on the house.",area="keys",poi=680},
{label="Island Dreams Boat Charters",x=-2028.1,y=-5704.3,z=5.6,radius=150,limit=35,
tip="I always ask a charter captain what time he expects to be missed.",area="keys",poi=2002},
{label="Key Lento Canoes & Kayaks",x=-2312.9,y=-5732,z=4.2,radius=140,limit=33,
tip="A canoe for two is quite a good place to find out who thought of the outing.",area="keys",poi=2037},
{label="Key Lento Candy",x=-2661.8,y=-6095.5,z=4.4,radius=145,limit=35,
tip="The last time I bought a quarter pound of fudge here I ate the evidence by the ounce.",area="keys",poi=506},
{label="Shrimp & Save",x=-2812.4,y=-6320.6,z=4.7,radius=150,limit=39,
tip="I have always admired a grocer who can propose dinner and a pension in three words.",area="keys",poi=645},
{label="Psychic Fortune Teller",x=-2956.1,y=-6512,z=4.6,radius=150,limit=35,
tip="The lady told me I would be back, then gave me an appointment.",area="keys",poi=2338},
{label="The Siren's Chest",x=-3177.8,y=-6659.3,z=4,radius=155,limit=39,
tip="I had a ring valued here and took the precaution of sitting down first.",area="keys",poi=824},
{label="Lennie's Diner",x=-5173.8,y=6900.4,z=39,radius=160,limit=46,
tip="Lennie once warmed my coffee three times before asking who had let me down.",area="county",poi=523},
{label="Paradise Wines Vineyard Bar",x=-3351.4,y=5342,z=45,radius=175,limit=49,
tip="I was invited to describe the finish and said I had been hoping for another glass.",area="county",poi=590},
{label="Thrillbilly Mud Club BBQ Tent",x=-3769.7,y=4909.1,z=18.6,radius=165,limit=44,
tip="At the mud club I was given a clean napkin and a very short time to use it.",area="county",poi=709},
{label="Blood Sugar Tattoo",x=-2744.5,y=4365.1,z=23.5,radius=145,limit=38,
tip="A man here had his wedding date corrected, which I thought unusually hopeful.",area="county",poi=219},
{label="Game Horde",x=-6360,y=3880.7,z=20.3,radius=145,limit=39,
tip="I once paid full price for a game that asked me if I was still there.",area="county",poi=792},
{label="Frontier Mini Golf",x=-278.3,y=3736.3,z=8.6,radius=160,limit=45,
tip="My opponent here made a hole in one and asked if we might start keeping score.",area="county",poi=790},
{label="Leonida Truck Stop",x=-3271.6,y=-2961.4,z=8.8,radius=165,limit=50,
tip="Try the tree line if there's shade, as a trucker's five minutes once cost me an afternoon.",area="county",poi=524},
{label="Swampy Sal's Safari",x=-3303.3,y=1402.7,z=4.7,radius=170,limit=45,
tip="Sal offered me a second trip free if I could persuade the first alligator to sign.",area="county",poi=2502},
{label="Gator Shack",x=-5558.1,y=-1453.5,z=40.3,radius=155,limit=40,
tip="I asked the cook what alligator tasted like and he asked how I liked my chicken.",area="county",poi=458},
{label="Timeless Peculiars",x=-4878.7,y=-3425,z=6.3,radius=145,limit=38,
tip="I sold them a clock that ran a little fast and bought it back a week early.",area="county",poi=827},
{label="Cash's Crawfish",x=-5195.1,y=-3237.7,z=4,radius=140,limit=32,
tip="Cash supplied a bib with my lunch and had the good manners to look away.",area="county",poi=371},
{label="Draper Island",x=-7412.7,y=5068.4,z=6.3,radius=155,limit=36,
tip="I sent a clerk out to Draper for a signature and he came back with a tan.",area="island",poi=1128},
{label="Chicky's Tiki Bar",x=-6322.5,y=-6533.9,z=2.8,radius=145,limit=34,
tip="Out in the Riquezas Keys, Chicky once took a sea captain's word as a deposit.",area="island",poi=378},
{label="Smooth Sand Meditation",x=-8691.6,y=1085.7,z=1.4,radius=135,limit=30,
tip="I went all that way for a little peace and could still hear my watch.",area="island",poi=1241},
}
end)()

local ScenePlay=(function()
local scene={}
local two={Extortion=true,Execution=true,Deal=true}
local stages={
Extortion={"stand_armscrossed_gangvibe","stand_stressed"},
Deal={"stand_cellphone_gangvibe","stand_wait"},
Execution={"stand_generic_gangvibe","sit_ground_depressed"},
Defection={"stand_exhausted"},
Wounded={"sit_ground_exhausted"},
}
local prompts={
Extortion="Challenge the collector on foot within 9 m. H / D-pad Left",
Execution="Warn the captive on foot within 10 m. H / D-pad Left",
Deal="Listen in for 3 seconds. Stay 3 to 10 m from the dealer.",
Defection="Offer protection on foot within 5 m. H / D-pad Left",
Wounded="Give first aid on foot within 3 m. H / D-pad Left",
}
local function alive(c,h)
return h and h~=c.rt.me and c.exists(h)and c.dead(h)==false
end
local function down(c,h)
return c.call("PED::IS_PED_INCAPACITATED","h->b",h)==true
end
local function harmed(c,h)
return c.hit(h,c.rt.me)or(c.rt.car and c.hit(h,c.rt.car))
end
local function gap(c,h,b)
local x,y,z=c.pos(h)
local i,j,k=c.rt.x,c.rt.y,c.rt.z
if b then i,j,k=c.pos(b)end
if not z or not k then return math.huge end
return math.sqrt((x-i)^2+(y-j)^2+(z-k)^2)
end
local function clearView(c,h)
return c.call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",c.rt.me,h,true,false)==true
end
local function close(c,h,meters)
return not c.rt.car and gap(c,h)<=meters and clearView(c,h)
end
local function help(c,h,meters)
return close(c,h,meters)and c.pressed("H","DPAD_LEFT")
end
local function follow(c,h,target,meters,speed)
c.call("TASK::TASK_GO_TO_ENTITY","h,h,i32,f32,f32->",h,target,16000,meters,speed)
end
local function gesture(c,h,pose,ms)
if not c.NPC.set_scenario(h,pose,{duration_ms=ms,keep_blocking=true})then
c.call("TASK::TASK_STAND_STILL","h,i32->",h,ms)
end
end
local function leave(c,h,threat)
if not alive(c,h)or down(c,h)then return end
if threat and c.exists(threat)and c.NPC.set_flee_from_player(h,threat)then return end
c.NPC.set_ambient_wander(h)
end
local function releaseWatch(c,v)
for _,a in ipairs(v.actors)do
if a.kind=="walker" and alive(c,a.h)then
if a.against==v.lead then c.call("TASK::CLEAR_PED_TASKS","h,b->",a.h,true)end
leave(c,a.h,c.rt.me)
end
end
end

local function removePrompt(c,p)
local list=c.rt.notices
local i=p.card and list and table.find(list,p.card)
if i then table.remove(list,i)end
p.card=nil
end
local function cue(c,p,title,body,seconds)
if not c.w.options.alerts then
removePrompt(c,p)
return
end
local list=c.rt.notices
if p.card and list and table.find(list,p.card)then
p.card.title,p.card.body=title,body
p.card.remaining,p.card.slide=seconds+3,nil
else
local n=if list then#list else 0
c.notify(title,body,seconds)
list=c.rt.notices
if list and#list>n then p.card=list[#list]end
end
end
local function finish(c,v,title,text)
local p=v.play
p.ends=c.w.t+14
v.outcome=title
cue(c,p,title,text,4)
p.card=nil -- the result can outlive a lead's succession or a departure
local actor=v.actors[1].identity
c.S.news(c.w,v.e.kind,text,v.e.site,actor and c.S.context(actor),{person=actor})
c.rt.dirtyAt=c.w.t
end
local function setHealth(c,h,hp)
local zero="0x0000000000000000"
c.call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",h,hp,zero,zero,false,false)
end
function scene.start(c,v)
local kind=v.e.kind
local p={kind=kind}
v.play=p
local first,second=v.actors[1],v.actors[2]
if not stages[kind]or not first or first.kind~="lead" or first.h~=v.lead or not alive(c,v.lead)then return end
if two[kind]then
if not second or second.kind~="contact" or not alive(c,second.h)or second.h==v.lead then return end
p.contact=second.h
end
p.ready=true
for _,a in ipairs(v.actors)do
if not alive(c,a.h)or c.inCombat(a.h)or down(c,a.h)then continue end
local pose=if a.kind=="walker" then "stand_guard_unarmed" elseif a.kind=="contact" then stages[kind][2]else stages[kind][1]
if not pose then continue end
c.call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h,b->",a.h,true)
gesture(c,a.h,pose,95000)
end
if kind=="Wounded" and not harmed(c,v.lead)and not down(c,v.lead)and not c.inCombat(v.lead)then
local hp=c.call("ENTITY::GET_ENTITY_HEALTH","h->i32",v.lead)
local cap=c.call("PED::GET_PED_MAX_HEALTH","h->i32",v.lead)
if type(hp)=="number" and hp>=100 and hp==cap then
setHealth(c,v.lead,math.floor(hp*.8))
end
end
end
function scene.approach(c,v)
local p=v.play
if not p or not p.ready or p.start or not alive(c,v.lead)or(p.contact and not alive(c,p.contact))then return end
local kind,h=p.kind,v.lead
p.start=c.w.t
p.name=c.S.displayName(v.actors[1].identity or{uid=v.e.person,name=v.e.name})
local title=kind
if kind=="Defection" or kind=="Wounded" then title=p.name.." needs help" end
cue(c,p,title,prompts[kind],14)
if down(c,h)or c.inCombat(h)or harmed(c,h)then return end
if kind=="Defection" then
follow(c,h,c.rt.me,2.5,2)
for _,a in ipairs(v.actors)do
if a.kind=="walker" and alive(c,a.h)and not down(c,a.h)then follow(c,a.h,h,3,1.15)end
end
elseif p.contact then
if kind=="Execution" then
local preset=c.NPC.LOADOUTS and c.NPC.LOADOUTS.POLICE_OFFICER
if preset and c.NPC.give_loadout then c.NPC.give_loadout(h,preset)end
end
follow(c,h,p.contact,if kind=="Execution" then 2.8 else 1.6,1.1)
end
end

local function deal(c,v,p,t)
local h,b=v.lead,p.contact
local d=gap(c,h)
if(d<3 and clearView(c,h))or down(c,h)or down(c,b)or harmed(c,h)or c.inCombat(h)or c.inCombat(b)then
leave(c,b,c.rt.me)
leave(c,h,c.rt.me)
releaseWatch(c,v)
finish(c,v,"Deal interrupted","The buyer broke off the deal with "..p.name..".")
return
end
local span=gap(c,h,b)
local together=span<=3.5
if span<=2.25 and not p.exchange then
p.exchange=true
gesture(c,h,"stand_checkmap",7000)
gesture(c,b,"stand_cellphone",7000)
end
if together and d>=3 and d<=10 and clearView(c,h)then
p.listen=p.listen or t
if t-p.listen>=3 then
if c.S and c.S.bank then c.S.bank.complete(c.w,v.e)end
if not c.rt.pin then c.rt.pin=v.e.site end
local where=c.C.sites[v.e.site].label
local pin=if c.rt.pin==v.e.site then " Location pinned." else ""
finish(c,v,"Overheard",p.name.." told the buyer to collect at "..where.."."..pin)
end
else p.listen=nil end
if not p.ends and t-p.start>=18 then
if together and c.S and c.S.bank then c.S.bank.complete(c.w,v.e)end
finish(c,v,"Deal over",if together then p.name.." and the buyer went their separate ways."
else "The buyer left before "..p.name.." could close the deal.")
end
if p.ends then
leave(c,b)
leave(c,h)
releaseWatch(c,v)
end
end

local function rescue(c,v,p,t)
local h,b=v.lead,p.contact
local execution=p.kind=="Execution"
local incapacitated=c.call("PED::IS_PED_INCAPACITATED","h->b",b)
if incapacitated==nil then return end
if incapacitated then
finish(c,v,"Victim down","A civilian went down in a confrontation with "..p.name..".")
return
end
local dead=c.dead(h)==true
local leadDown=dead or down(c,h)
local hit=harmed(c,h)
if dead and not hit then
local source=c.call("PED::GET_PED_SOURCE_OF_DEATH","h->h",h)
hit=source==c.rt.me or(c.rt.car and source==c.rt.car)
end
if not p.warned and(hit or(not leadDown and(if execution then help(c,b,10)else help(c,h,9))))then
p.warned=t
leave(c,b,h)
releaseWatch(c,v)
if not leadDown then
if execution then
if p.attack then c.call("TASK::CLEAR_PED_TASKS","h,b->",h,true)end
c.engage(v.actors[1],c.rt.me)
cue(c,p,"Cover the escape","Keep the captive alive until they get clear.",9)
else leave(c,h,c.rt.me)end
end
end
if not execution and p.warned then
finish(c,v,"Extortion stopped","You broke up "..p.name.."'s shakedown before the victim paid.")
return
end
local distance=if p.warned and not leadDown then gap(c,b,h)else 0
if leadDown or(distance>=12 and distance<math.huge)then
if not p.warned then
leave(c,b,h)
releaseWatch(c,v)
finish(c,v,"Threat over","The confrontation with "..p.name.." ended with the civilian alive.")
else
local contact=v.actors[2].identity
if contact then c.people.memory.aid(contact)end
finish(c,v,"Rescue","You saved the captive from "..p.name..".")
end
return
end
if p.warned then
if t-p.warned>=18 then
finish(c,v,"Intervention","You drew "..p.name.."'s attention. The captive's fate is unclear.")
end
elseif not execution then
local span=gap(c,h,b)
if span<=2.25 and not p.demand and not c.inCombat(h)then
p.demand=true
gesture(c,h,"stand_armscrossed_gangvibe",12000)
end
if t-p.start>=15 then
local paid=span<=4
if paid and c.S and c.S.bank then c.S.bank.complete(c.w,v.e)end
leave(c,b,h)
leave(c,h)
releaseWatch(c,v)
finish(c,v,"Extortion",if paid then p.name.." collected protection money from a local."
else p.name.." left without collecting.")
end
elseif t-p.start>=12 then
if not p.attack then
p.attack=t
cue(c,p,"Execution attempt","Stop the attacker or warn the captive within 10 m. H / D-pad Left",7)
end
if t-p.attack>=20 then
c.call("TASK::CLEAR_PED_TASKS","h,b->",h,true)
leave(c,b,h)
leave(c,h)
finish(c,v,"Execution attempt","The captive was still alive after "..p.name.."'s attack.")
else c.engage(v.actors[1],b)end
end
end

local function helped(c,v,p)
local person=v.actors[1].identity
if not person or person.uid~=v.e.person or person.fallen then return true end
local aid=p.kind=="Wounded"
local memory=c.people.memory
memory.peace(person)
if aid then memory.aid(person)end
person.metAt=c.w.t
if not aid and c.S.displace and c.w.bases[v.e.site].head.uid~=person.uid then
local ex=c.S.displace(c.w,v.e.site,person,v.e.owner)
ex.defected=true ex.hurtAt=nil
v.actors[1].identity=ex
if c.people.reunion then c.people.reunion(v.actors[1])end
end
releaseWatch(c,v)
leave(c,v.lead)
finish(c,v,memory.status(person.uid)or "Help given",if aid then "You treated "..p.name.."'s wounds."
else "You sheltered "..p.name.." from the crew chasing them.")
return false
end
local function firstAid(c,v,p,t)
local h=v.lead
if p.check then
local hp=c.call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
if type(hp)=="number" and hp>0 and(not p.before or hp>p.before)
and c.call("PED::IS_PED_INCAPACITATED","h->b",h)==false
and c.call("TASK::IS_PED_IN_WRITHE","h->b",h)==false then
return helped(c,v,p)
elseif t>=p.check then finish(c,v,"First aid","No recovery confirmed for "..p.name..".")end
return false
end
if not p.accepted then
if not help(c,h,3)then return false end
p.accepted=t
cue(c,p,"First aid","Stay beside "..p.name.." for two seconds.",3)
elseif not close(c,h,3.5)then
p.accepted=nil
cue(c,p,"Treatment interrupted",prompts.Wounded,7)
elseif t-p.accepted>=2 then
local hp=c.call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
if type(hp)~="number" or hp<=0 then return true end
p.check=t+4
if down(c,h)then
c.call("PED::REVIVE_INJURED_PED","h->",h)
else
local cap=c.call("PED::GET_PED_MAX_HEALTH","h->i32",h)
p.before=hp
if type(cap)=="number" and cap>hp then setHealth(c,h,cap)end
end
end
return false
end
local function defection(c,v,p,t)
local h=v.lead
if not p.accepted and help(c,h,5)then
p.accepted=t
follow(c,h,c.rt.me,2,1.8)
cue(c,p,"Protection","Stay within 7 m for six seconds while the pursuers close in.",6)
end
if p.accepted and not close(c,h,7)then
p.accepted=nil
cue(c,p,"Separated",prompts.Defection,7)
end
if p.accepted and t-p.accepted>=6 then
if c.call("PED::IS_PED_INCAPACITATED","h->b",h)~=false then return true end
return helped(c,v,p)
end
if t-p.start>=14 then
for _,a in ipairs(v.actors)do
if a.kind=="walker" and alive(c,a.h)and not down(c,a.h)then
c.engage(a,h)
end
end
end
return false
end
function scene.tick(c,v)
local p,t=v.play,c.w.t
if not p or not p.ready then return true end
if p.ends then return t>=p.ends end
local h,b=v.lead,p.contact
if not c.exists(h)or(b and not c.exists(b))then return true end
if not p.start then return c.dead(h)==true or(b and c.dead(b)==true)or false end
local kind=p.kind
if b then
if c.dead(b)==true then
finish(c,v,"Civilian killed","A civilian died during the encounter with "..p.name..".")
return true
end
if c.dead(b)~=false or c.dead(h)==nil then return true end
if harmed(c,b)or v.actors[2].lastState=="Wounded" then
leave(c,b,c.rt.me)
finish(c,v,"Civilian hit","You hit the civilian in the encounter with "..p.name..".")
elseif kind=="Deal" then
if c.dead(h)then return true end
deal(c,v,p,t)
else rescue(c,v,p,t)end
elseif c.dead(h)~=false then return true
elseif harmed(c,h)or v.actors[1].lastState=="Wounded" or c.inCombat(h)or(kind=="Defection" and down(c,h))then
leave(c,h,c.rt.me)
finish(c,v,"Help lost",p.name.." never reached safety.")
elseif t-p.start>=90 and not p.check and not p.accepted then
releaseWatch(c,v)
leave(c,h)
finish(c,v,"No help",p.name.." was left without help.")
elseif kind=="Wounded" then return firstAid(c,v,p,t)
else return defection(c,v,p,t)end
return false
end
function scene.clear(c,v)
if v.play then
removePrompt(c,v.play)
v.play=nil
end
end
return scene
end)()

local DriveBy=(function()
local parking={}
local api={parking=parking}
local sedan="0xBF0A70C52349C98F" -- vise-validate: model-hash (VISE cookbook four-door)
local zero=string.rep("\0",16)
local required={
"VISE::_CREATE_VEHICLE","STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED",
"MISC::_GET_VEHICLE_FROM_INDEXED_ITEM","ENTITY::GET_ENTITY_MODEL","ENTITY::GET_ENTITY_HEADING",
"VEHICLE::GET_PED_IN_VEHICLE_SEAT","VEHICLE::IS_VEHICLE_SEAT_FREE","ITEMSETS::DESTROY_ITEMSET",
"ITEMSETS::GET_INDEXED_ITEM_IN_ITEMSET","ENTITY::GET_ENTITY_COORDS",
"VEHICLE::GET_VEHICLE_MAX_NUMBER_OF_PASSENGERS","ENTITY::GET_ENTITY_SPEED",
"ENTITY::DELETE_ENTITY","ENTITY::SET_ENTITY_AS_NO_LONGER_NEEDED","ENTITY::SET_ENTITY_AS_MISSION_ENTITY"
}
function parking.available(c,extra)
local native=c.vise and c.vise.native
if not native or not native.resolve then return false end
for _,list in ipairs({required,extra})do
for _,name in ipairs(list)do
local ok,id=pcall(native.resolve,name)
if not ok or not id then return false end
end
end
return true
end
local function alive(c,h)
return h and h~=c.rt.me and c.exists(h)and c.dead(h)==false
end
local function cast(c:any,v:any)
if v.e.kind~="DriveBy" or not(v.e.rival or v.e.personal)or c.rt.driveCleanup or c.rt.ownershipCleanup then return end
if not parking.available(c,{"PED::SET_PED_INTO_VEHICLE","TASK::_TASK_VEHICLE_DRIVE_TO_COORD_2",
"TASK::TASK_DRIVE_BY","TASK::TASK_VEHICLE_SHOOT_AT_PED"})then return end
local d={age=0,probe=0,driver=v.lead,rivals={}}
local seen={}
for _,a in ipairs(v.actors)do
if not alive(c,a.h)or seen[a.h]or c.call("PED::IS_PED_A_PLAYER","h->b",a.h)~=false then return end
seen[a.h]=true
if a.other then table.insert(d.rivals,a)
elseif a.kind=="lead" and a.h==v.lead then d.lead=a
elseif not d.gunner then d.gunner=a.h
else return end
end
if not d.lead or not d.gunner then return end
if v.e.personal then
if d.rivals[1]or not v.e.z then return end
d.target,d.victim=d.driver,c.rt.me
d.x,d.y,d.z=v.e.x,v.e.y,v.e.z
return d
end
if not d.rivals[1]then return end
d.target=d.rivals[1].h
local x,y,z=c.pos(d.target)
if not z then return end
d.x,d.y,d.z=x,y,z
return d
end

local height,normal,ped=buffer.create(4),buffer.create(16),buffer.create(16)
local function road(call,x,y,z)
buffer.writef32(normal,8,0)
if call("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD","v3,buf,buf->b",x,y,z+3,height,normal)~=true then return end
local h=buffer.readf32(height,0)
if math.abs(h-z)<3 and buffer.readf32(normal,8)>.92 and call("PATH::IS_POINT_ON_ROAD","v3->b",x,y,h)==true then
return{x=x,y=y,z=h}
end
return nil
end
local function clear(c,p)
local r=c.rt
local delta=(r.x-p.x)^2+(r.y-p.y)^2+(r.z-p.z)^2
return delta>16^2 and delta<108^2
and c.call("VEHICLE::GET_CLOSEST_VEHICLE","v3,f32,u64,i32->h",p.x,p.y,p.z,7,0,0)==zero
and c.call("PED::GET_CLOSEST_PED","v3,f32,b,b,buf,b,b,b,b->b",p.x,p.y,p.z,4,true,true,ped,true,true,true,true)==false
end
local function route(c,d)
local a,r=d.probe*math.pi/16,6+6*math.floor(d.probe/32)
d.probe+=1
local u,v=math.cos(a),math.sin(a)
local x,y=d.x-v*r,d.y+u*r
if c.call("PATH::IS_POINT_ON_ROAD","v3->b",x,y,d.z)~=true then return end
local start=road(c.call,x-u*25,y-v*25,d.z)
if not start or not clear(c,start)then return end
local finish=road(c.call,x+u*46,y+v*46,d.z)
if not finish then return end
for _,t in ipairs({-13,0,12,24,36})do
if not road(c.call,x+u*t,y+v*t,d.z)then return end
end
for _,side in ipairs({-1,1})do
local edge=road(c.call,start.x-v*side,start.y+u*side,start.z)
if not edge or math.abs(edge.z-start.z)>.25 then return end
end
d.start,d.finish,d.u,d.v,d.heading=start,finish,u,v,math.atan2(-u,v)
end

local function nearby(c,p)
local call=c.call
local set=call("ITEMSETS::CREATE_ITEMSET","b->i32",true)
if type(set)~="number" or set<0 then return end
local ok,list=pcall(function()
local n=call("ENTITY::_GET_ENTITIES_NEAR_POINT","v3,f32,i32,i32->i32",p.x,p.y,p.z,18,set,2)
if type(n)~="number" or n<0 or n>24 or n~=call("ITEMSETS::GET_ITEMSET_SIZE","i32->i32",set)then return end
local cars={}
for i=0,n-1 do
local item=call("ITEMSETS::GET_INDEXED_ITEM_IN_ITEMSET","i32,i32->i32",i,set)
if type(item)~="number" then return end
local h=call("MISC::_GET_VEHICLE_FROM_INDEXED_ITEM","i32->h",item)
if not c.exists(h)then return end
cars[h]=true
end
return cars
end)
call("ITEMSETS::DESTROY_ITEMSET","i32->",set)
return if ok then list else nil
end
local function same(c,h,model)
local id=c.exists(h)and c.call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
return type(id)=="string" and id:upper()==(model or sedan):upper()
end
local function occupant(c,h,seat)
return c.call("VEHICLE::GET_PED_IN_VEHICLE_SEAT","h,i32->h",h,seat)
end
local function vacant(c,h)
if h==c.rt.car then return false end
if c.call("VEHICLE::GET_VEHICLE_MAX_NUMBER_OF_PASSENGERS","h->i32",h)~=3 then return nil end
for i=-1,2 do
local who=occupant(c,h,i)
if who==nil then return nil end
if who~=zero then return false end
local free=c.call("VEHICLE::IS_VEHICLE_SEAT_FREE","h,i32->b",h,i)
if free~=true then return free end
end
return true
end
local function match(c:any,d:any)
local p,found=d.start,nil
local cars=nearby(c,p)
if not cars then return end
for h in pairs(cars)do
if not d.before[h]and same(c,h,d.model)then
local x,y,z=c.pos(h)
local a=c.call("ENTITY::GET_ENTITY_HEADING","h->f32",h)
local speed=c.call("ENTITY::GET_ENTITY_SPEED","h->f32",h)
if z and((x-p.x)^2+(y-p.y)^2>=1.5^2 or math.abs(z-p.z)>=1.7)then
d.before[h]=true
continue
end
local empty=vacant(c,h)
if empty==false then d.before[h]=true end
if empty and z and a and math.cos(a-d.heading)>.96 and speed and speed<1.5 then
if found then
d.ambiguous=true
return
end
found=h
end
end
end
return found
end
local function release(c,d)
if d.loading then
c.call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",d.model)
d.loading=nil
end
end

function parking.prepare(c:any,d:any)
local call=c.call
if not d.loading then
call("STREAMING::REQUEST_MODEL","u64->",d.model)
d.loading=true
d.limit=d.age+5
end
if not d.queued then
if d.age>d.limit then return "failed","vehicle unavailable" end
if call("STREAMING::HAS_MODEL_LOADED","u64->b",d.model)~=true then return "pending" end
if call("VEHICLE::GET_VEHICLE_MODEL_NUMBER_OF_SEATS","u64->i32",d.model)~=4 then return "failed","four seats required" end
local p=d.start
if not clear(c,p)then return "failed","space occupied" end
d.before=nearby(c,p)
if not d.before then return "failed","traffic index unavailable" end
local result=call("VISE::_CREATE_VEHICLE","u64,v3,f32->i32",d.model,p.x,p.y,p.z+.5,d.heading)
if result==0 then return "pending" end
if result~=1 then return "failed","request declined" end
d.queued=d.age
return "pending"
end
d.car=match(c,d)
if d.ambiguous or d.age-d.queued>3 then return "failed","vehicle unconfirmed" end
if not d.car then return "pending" end
release(c,d)
call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY","h,b,b->",d.car,true,true)
return "ready"
end

function parking.still(c:any,d:any)
if not same(c,d.car,d.model)or not vacant(c,d.car)or c.dead(d.car)~=false then return false end
local x,y,z=c.pos(d.car)
local p=d.start
return z and(p.x-x)^2+(p.y-y)^2+(p.z-z)^2<3^2
and(c.call("ENTITY::GET_ENTITY_SPEED","h->f32",d.car)or 10)<1
end
local function seated(c,d)
return d.car~=c.rt.car and occupant(c,d.car,-1)==d.driver and occupant(c,d.car,0)==d.gunner
and occupant(c,d.car,1)==zero and occupant(c,d.car,2)==zero
end
local function drive(c,d,speed)
local p=d.finish
c.call("TASK::_TASK_VEHICLE_DRIVE_TO_COORD_2","h,v3,f32,i32,i32,f32,f32->",d.car,p.x,p.y,p.z,speed,0,0x104083,5,8)
end
local function progress(c,d)
local x,y,z=c.pos(d.car)
if not z or math.abs(z-d.z)>5 then return end
return(x-d.x)*d.u+(y-d.y)*d.v,x,y
end
local function roadside(c,d)
if d.victim then
if d.victim~=c.rt.me or c.dead(d.victim)~=false then return end
local r=c.rt
if(r.x-d.x)^2+(r.y-d.y)^2<32^2 and math.abs(r.z-d.z)<5 then return r.x,r.y,r.z end
return
end
if not alive(c,d.target)or c.call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",d.target,true,false,false)~=false then return end
local x,y,z=c.pos(d.target)
if z and(x-d.x)^2+(y-d.y)^2<9^2 and math.abs(z-d.z)<4 then return x,y,z end
return nil
end
local function fail(c,reason)
c.log("Drive-by cancelled / "..reason)
return "failed"
end

function api.prepare(c:any,v:any)
local d=v.drive or cast(c,v)
if not d then return fail(c,"cast or native unavailable")end
v.drive=d
d.age+=c.dt
local call=c.call
if d.age>12 then return fail(c,"setup timeout")end
if not alive(c,d.driver)or not alive(c,d.gunner)or not alive(c,d.target)then return fail(c,"actor lost")end
if not d.start then
for _=1,4 do
route(c,d)
if d.start then break end
end
if not d.start then return if d.probe>=96 then fail(c,"no clear road")else "pending" end
d.model=sedan
end
if not d.car then
local state,why=parking.prepare(c,d)
if state=="failed" then return fail(c,why)end
if state=="pending" then return state end
local npc=c.NPC
local preset=npc.LOADOUTS and npc.LOADOUTS.POLICE_OFFICER
if not preset or not npc.give_loadout or not npc.give_loadout(d.gunner,preset)then return fail(c,"loadout unavailable")end
for _,h in ipairs({d.driver,d.gunner})do
if call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",h,true,false,false)~=false then return fail(c,"actor moved")end
call("TASK::CLEAR_PED_TASKS","h,b->",h,true)
call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h,b->",h,true)
call("PED::SET_PED_INTO_VEHICLE","h,h,i32->",h,d.car,if h==d.driver then -1 else 0)
end
d.limit=d.age+1.5
return "pending"
end
if not same(c,d.car)or c.dead(d.car)~=false then return fail(c,"car lost")end
if d.age>d.limit then return fail(c,"boarding or motion unconfirmed")end
if not seated(c,d)then return "pending" end
if not d.rolling then
if v.e and v.e.visiting and c.rt and c.rt.x then
local fast=c.rt.car and(call("ENTITY::GET_ENTITY_SPEED","h->f32",c.rt.car)or 0)>8
local gap=(c.rt.x-d.x)^2+(c.rt.y-d.y)^2+((c.rt.z or d.z)-d.z)^2
if gap>24^2 or fast or(not d.victim and gap>8^2 and call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",c.rt.me,d.target,true,false)==false)then
if not d.victim and not roadside(c,d)then return fail(c,"rival moved")end
d.waiting=true
d.age-=c.dt
return "pending"
end
d.waiting=nil
end
for _,h in ipairs({d.driver,d.gunner})do
call("ENTITY::SET_ENTITY_VISIBLE","h,b->",h,true)
call("ENTITY::SET_ENTITY_ALPHA","h,i32,b->",h,255,false)
end
call("VEHICLE::SET_VEHICLE_ENGINE_ON","h,b,b,b->",d.car,true,true,false)
drive(c,d,10)
d.rolling=true
d.limit=d.age+4
return "pending"
end
local t=progress(c,d)
if t and t>-23 and t<0 and(call("ENTITY::GET_ENTITY_SPEED","h->f32",d.car)or 0)>1 then
if not roadside(c,d)then return fail(c,"rival moved")end
d.elapsed=0
return "ready"
end
return "pending"
end

function api.tick(c:any,v:any)
local d=v.drive
if not d or not d.elapsed or not same(c,d.car)or c.dead(d.car)~=false or not alive(c,d.driver)
or not alive(c,d.gunner)or not seated(c,d)then return true end
d.elapsed+=c.dt
local t,cx,cy=progress(c,d)
if not t or t>36 or d.elapsed>16 then return true end
if d.leaving then return false end
local x,y,z=roadside(c,d)
if not z or t>10 or d.elapsed>7 then
if d.fired then c.call("TASK::CLEAR_PED_TASKS","h,b->",d.gunner,true)end
d.leaving=true
drive(c,d,18)
elseif(not d.victim or v.e.approached)and(cx-x)^2+(cy-y)^2<25^2 and(c.call("ENTITY::GET_ENTITY_SPEED","h->f32",d.car)or 0)>1 then
if not d.fired then
c.call("TASK::TASK_DRIVE_BY","h,h,h,v3,f32,i32,b,u32->",d.gunner,d.victim or d.target,zero,x,y,z,30,45,false,0)
d.fired=d.elapsed
for _,a in ipairs(d.rivals)do
if alive(c,a.h)then c.engage(a,d.gunner)end
end
elseif not d.checked and d.elapsed-d.fired>1.1 then
d.checked=true
if c.call("PED::IS_PED_DOING_DRIVEBY","h->b",d.gunner)==false and
c.call("PED::IS_PED_SHOOTING","h->b",d.gunner)==false then
c.call("TASK::TASK_VEHICLE_SHOOT_AT_PED","h,h,f32->",d.gunner,d.victim or d.target,1.0)
end
end
end
return false
end

function parking.sweep(c:any,key:string)
local d=c.rt[key]
if not d then return end
d.waited+=c.dt or 0
if not d.car and not d.ambiguous then d.car=match(c,d)end
if d.car and same(c,d.car,d.model)then
local b=buffer.create(16)
buffer.writestring(b,0,d.car,16)
if not d.releaseOnly and not d.deleted and vacant(c,d.car)and d.waited<3 then
c.call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY","h,b,b->",d.car,true,true)
c.call("ENTITY::DELETE_ENTITY","buf->",b)
d.deleted=true
if c.exists(d.car)then return end
elseif not d.releaseOnly and d.waited<2 and d.car~=c.rt.car then return
else
c.call("ENTITY::SET_ENTITY_AS_NO_LONGER_NEEDED","buf->",b)
end
elseif not d.ambiguous and d.waited<3 then return end
release(c,d)
c.rt[key]=nil
end
function parking.clear(c:any,d:any,key:string)
if not d then return end
if not d.queued then
release(c,d)
return
end
d.waited=0
c.rt[key]=d
parking.sweep(c,key)
end
function api.sweep(c:any)
parking.sweep(c,"driveCleanup")
end
function api.clear(c:any,v:any)
parking.clear(c,v.drive,"driveCleanup")
v.drive=nil
end
return api
end)()

local Memorials=(function()
return{
S4S={x=-637,y=1944.5,z=2.4,label="La Perle by Xero"},-- 1171 near 193 and 1009
M7={x=-3002.6,y=-3243.7,z=10.1,label="Hamlet Car Wash"},-- 1953
Kingfishers={x=-2682,y=-4732.4,z=3.1,label="Grassrivers Center"},-- 1915
FinalChapter={x=-2978.9,y=4638.7,z=25.7,label="Ambrosia Raceway Park"},-- 1501
Kolt={x=-6536.8,y=3975.8,z=9.6,label="Gellhorn Drive-In"},-- 1896
Polilla={x=-4582.9,y=-3290.2,z=2.7,label="Royal Bay Marina"},-- 2389
PTT={x=-1769.9,y=-2504.4,z=5.8,label="Chacey's - Southside"},-- 374
Guardia={x=-1220.4,y=-120.2,z=2.1,label="Riverbank Waterside Bar"},-- 629
Independent={x=1322.3,y=301,z=3.9,label="Harrison Harbor"},-- 1964
}
end)()

local Encounters=(function()
local E={}
local play=ScenePlay or require("./sceneplay")
local places=Memorials or require("./memorials")
local car=DriveBy or require("./driveby")
local paired={Execution=true,Deal=true,Extortion=true}
local staged={Execution=true,Deal=true,Extortion=true,Wounded=true,Defection=true}
local special={Ambush=true,Funeral=true,DriveBy=true,Informant=true}
local civilian={"0x37E46824DE0001A9","0xFD8BE3600D59CC8B","0x58F87C69C353258B"}
function E.pace(w,rt,dt,cfg)
if not cfg.encounters or(cfg.arrivalQuiet or 0)<=0 then return end
local last=rt.travelSample
local settling=not last
if last then
local dx,dy,dz=rt.x-last.x,rt.y-last.y,rt.z-last.z
settling=dx*dx+dy*dy+dz*dz>math.max(2,dt*12)^2
else
last={}
rt.travelSample=last
end
local arrived=last.car and not rt.car
last.x,last.y,last.z,last.car=rt.x,rt.y,rt.z,rt.car
if settling or arrived then
w.encounterAt=math.max(w.encounterAt,w.t+dt+cfg.arrivalQuiet)
rt.street=nil
end
end
function E.loss(w,p,owner,site)
local list=w.losses or{}
for _,q in ipairs(list)do
if q.uid==p.uid or(owner==q.owner and w.t-q.at<=3600 and(q.revealed or w.t-q.at<60))then return end
end
table.insert(list,1,{uid=p.uid,name=p.name,owner=owner,at=w.t,site=site})
if#list>5 then
local i=#list
while i>1 and list[i].revealed and w.t-list[i].at<=3600 do i-=1 end
table.remove(list,i)
end
w.losses=list
end
function E.memorial(w,owner,x,y,revealed,radius)
if not w.losses then return end
local chosen,where,host
for _,loss in ipairs(w.losses or{})do
local spot=places[loss.owner]
if not spot or(owner and owner~=loss.owner)or loss.at+60>w.t or w.t-loss.at>3600
or(revealed and not loss.revealed)
or(x and(spot.x-x)^2+(spot.y-y)^2>(if loss.revealed and radius then radius else 110)^2)then continue end
for i,b in ipairs(w.bases)do
if b.owner==loss.owner and not b.vacantUntil and not b.head.due and not b.head.fallen
and b.head.uid~=loss.uid and not(w.war and w.war.site==i)and not(w.claim and w.claim.site==i)then
if loss.revealed then return loss,spot,i end
if not chosen then chosen,where,host=loss,spot,i end
break
end
end
end
return chosen,where,host
end
function E.ground(spot,walkable,clear)
for n=0,15 do
local a,r=n*2.399963,if n==0 then 0 else 3+math.floor(n/4)*4
local x,y=spot.x+math.cos(a)*r,spot.y+math.sin(a)*r
local p=walkable(x,y,spot.z,nil,"huntGround")or walkable(x,y,spot.z,nil,"auto")
if p and(p.x-spot.x)^2+(p.y-spot.y)^2<=19^2 and math.abs(p.z-spot.z)<5 and clear(p)then return{p}end
end
return{}
end
function E.choose(w,e,person,remembered,pick,S,loss)
local function odds(n)return pick(w,100)<=n end
if loss then
e.kind="Funeral" e.memorial=loss e.party=3
elseif e.rival then
if w.lastVisit~="DriveBy" and odds(42)then e.kind="DriveBy" e.party=3 end
elseif remembered and(person.hurtAt or(person.grudge or 0)>0 or person.motive)
and not(S.peaceful and S.peaceful(person.uid))then
if person.hurtAt and w.lastVisit~="Wounded" and odds(12)then
e.kind="Wounded" e.party=1
else
local options={"Reprisal","Ambush"}
if w.families[e.owner].funds>=280 then table.insert(options,"DriveBy")end
e.kind=options[pick(w,#options)]
if e.kind=="DriveBy" then e.personal=true e.party=2
elseif e.kind=="Ambush" then e.party=3 end
end
elseif remembered and person.hurtAt and w.lastVisit~="Wounded" and odds(29)then
e.kind="Wounded" e.party=1
elseif not remembered or odds(34)then
local k=pick(w,100)
local kind=if k<=16 then "Extortion" elseif k<=30 then "Deal" elseif k<=39 then "Execution"
elseif k<=46 then "Defection" elseif k<=55 then "Informant" else nil
if kind and w.lastVisit~=kind and(kind~="Defection" or(not remembered and#(w.displaced or{})<18))then
e.kind=kind
e.party=if kind=="Informant" then 1 elseif kind=="Extortion" and odds(40)then 3 else 2
end
end
end
function E.returnVisit(w,person,peace,job,pick)
if pick(w,100)>40 then return false,false end
local canMeet=not w.plan and w.lastVisit~="Reunion" and(w.reunionGap or 0)==0
and(w.lastReunion~=person.uid or w.t-(w.reunionAt or 0)>=1200)
if peace then return canMeet,canMeet end
local quiet=canMeet and pick(w,12)==1
return not job or quiet,quiet
end
function E.commit(w,e)
if e.kind=="Reunion" then
w.reunionGap=3
w.lastReunion=e.person
w.reunionAt=w.t
elseif(w.reunionGap or 0)>0 then
w.reunionGap-=1
end
w.lastVisit=e.kind
if e.memorial then
for i,loss in ipairs(w.losses or{})do
if loss.uid==e.memorial.uid then table.remove(w.losses,i)break end
end
end
end
function E.cast(c,v,from,lead,group,add,walkable,clear)
local e=v.e
if not(special[e.kind]or staged[e.kind])then return false end
local seed=math.atan2(c.rt.y-from.y,c.rt.x-from.x)
for slot=2,e.party do
local contact=slot==2 and paired[e.kind]
local rival=e.kind=="DriveBy" and slot>2
local base=if rival then c.C.groups[e.rival]else group
local model=if contact then civilian[1+e.person%#civilian]else base.models[2+slot%2]
local angle=seed+(if e.kind=="Ambush" then(if slot==2 then 1.08 else -1.08)
elseif e.kind=="Defection" then math.pi else(slot-2)*2.25+.7)
local radius=if e.kind=="Defection" then 11 elseif e.kind=="Ambush" then 14 elseif rival then 9 else 4.3
for n=0,5 do
local a=angle+n*1.047
local p=walkable(from.x+math.cos(a)*radius,from.y+math.sin(a)*radius,from.z,nil,"huntGround")
if not p or math.abs(p.z-from.z)>1.5 or not clear(p)then continue end
local before=#v.rows
add(p,model,if contact then "contact" else "walker",rival,contact)
if#v.rows>before then
local row=v.rows[#v.rows]
row.civilian=contact or nil
row.hidden=e.kind=="DriveBy" and not rival
row.face=math.atan2(p.x-from.x,from.y-p.y)
break
end
end
end
return true
end
local function role(c,v,a)
local e=v.e
if a.civilian then
a.owner="Civilian"
a.identity=c.S.identity(c.w,"Civilian",nil,true,a.p.x,a.p.y)
a.peaceful=true
elseif a.kind=="lead" then
a.owner=e.owner a.identity=c.S.roster(c.w,e.site,e.person)
a.peaceful=e.kind=="Wounded" or e.kind=="Defection" or e.kind=="Informant"
end
if e.kind=="Funeral" then a.peaceful=true end
end
function E.prepare(c,v)
local e,k=v.e,v.e.kind
if special[k]or staged[k]then
if not v.cast then
v.cast=true
for i,a in ipairs(v.actors)do
if not c.exists(a.h)or c.dead(a.h)~=false then return "failed" end
role(c,v,a)
end
if paired[k]and not v.contact then return "failed" end
if(k=="Defection" or k=="Funeral" or k=="Ambush")and#v.actors<2 then return "failed" end
end
if k=="DriveBy" then
local state=car.prepare(c,v)
if state=="failed" and e.personal and not(v.drive and v.drive.car)then
car.clear(c,v)
e.kind="Reprisal" e.personal=nil e.party=#v.actors
for _,a in ipairs(v.actors)do
c.call("ENTITY::SET_ENTITY_VISIBLE","h,b->",a.h,true)
c.call("ENTITY::SET_ENTITY_ALPHA","h,i32,b->",a.h,255,false)
end
return "ready"
end
return state
end
end
return "ready"
end
function E.start(c,v)
local k=v.e.kind
if not(special[k]or staged[k])then return false end
v.phase="scene"
if k=="Defection" then
local model=c.C.womanModel(v.actors[1].model)
local p=c.S.identity(c.w,v.e.owner,nil,not model)
if model then p.look=model:upper()end
v.actors[1].identity=p
v.e.person,v.e.name=p.uid,p.name
end
if staged[k]then play.start(c,v)
elseif k=="Funeral" or k=="Informant" then
for i,a in ipairs(v.actors)do
local pose=if k=="Informant" then "stand_wait" elseif i==1 then "sit_ground_depressed" else "stand_stressed"
c.NPC.set_scenario(a.h,pose,{duration_ms=if k=="Funeral" then 360000 else 180000})
end
elseif k=="Ambush" then
for _,a in ipairs(v.actors)do
c.call("TASK::TASK_STAND_STILL","h,i32->",a.h,98000)
if c.NPC.LOADOUTS and c.NPC.give_loadout then c.NPC.give_loadout(a.h,c.NPC.LOADOUTS.POLICE_OFFICER)end
end
end
return true
end
function E.approach(c,v)
local e,k=v.e,v.e.kind
local w,S=c.w,c.S
local p=v.actors[1].identity or S.roster(w,e.site,e.person)
if not p then return end
local name=S.displayName(p)
if staged[k]then play.approach(c,v)
elseif k=="Ambush" then
S.say(w,"Ambush",name.." set a trap. Watch the flanks.",e.site,S.context and S.context(p),nil,{person=p})
elseif k=="Funeral" then
local loss=e.memorial
local text=c.C.groups[e.owner].label.." gathered to mourn "..loss.name.."."
S.news(w,"Funeral",text,e.site,"You killed "..loss.name..". "..name.." attended the service.",{person=loss})
if w.options.alerts then c.notify("In memory of "..loss.name,"Stand quietly with the mourners for 20 seconds.",9)end
elseif k=="Informant" and w.options.alerts then
c.notify("Informant",name.." has a tip. Meet them on foot within 5 m.",8)
end
end
function E.tick(c,v,near)
local e,k=v.e,v.e.kind
local w,S=c.w,c.S
if staged[k]then return play.tick(c,v)end
if k=="DriveBy" then
local done=car.tick(c,v)
if v.drive and v.drive.fired and not v.reported then
v.reported=true
local victim=if e.personal then "you" else c.C.groups[e.rival].label
S.news(w,"DriveBy",c.C.groups[e.owner].label.." opened fire on "..victim.." from a passing car.",nil,
e.name.." was behind the wheel.",{person=v.actors[1].identity})
end
return done
end
if k=="Ambush" then
if e.approached or c.inCombat(v.lead)or c.hit(v.lead,c.rt.me)then
for _,a in ipairs(v.actors)do
if c.exists(a.h)and c.dead(a.h)==false and not a.prone then c.engage(a,c.rt.me)end
end
end
return
end
if not e.approached or v.settled then return end
for _,a in ipairs(v.actors)do
if c.dead(a.h)or c.inCombat(a.h)or c.hit(a.h,c.rt.me)or(c.rt.car and c.hit(a.h,c.rt.car))then
v.settled=true v.outcome="interrupted" return
end
end
if c.rt.car or near>(if k=="Funeral" then 7 else 5)or c.ui.open or c.ui.talk
or c.call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",c.rt.me,v.lead,true,false)~=true then
v.stood=nil return
end
if k=="Funeral" and c.call("PED::IS_PED_SHOOTING","h->b",c.rt.me)==true then v.stood=nil return end
v.stood=v.stood or w.t
if w.t-v.stood<(if k=="Funeral" then 20 else 1.5)then return end
v.settled=true
v.outcome=if k=="Funeral" then "respects paid" else "tip received"
local p=S.roster(w,e.site,e.person)
if not p then return end
if k=="Funeral" then
c.people.memory.peace(p)
S.say(w,"Respect",S.displayName(p).." let you stand with the family.")
else
local raid=w.plan and w.plan.attacker==e.owner and S.raidTime(w)~="Pending"
local at=if raid then w.plan.site else S.findLead(w,e.owner,p.uid)or e.site
local b,place=w.bases[at],c.C.sites[at].label
if not c.rt.pin then c.rt.pin=at end
S.discover(w,at)
local line
if raid then
line=c.C.groups[e.owner].label.." plan to hit "..place.." at "..S.raidTime(w).."."
else
b.tipUid=b.head.uid
if w.seek==b.head.uid then w.seek=nil end
line=if p.uid==b.head.uid then S.displayName(p).." runs "..place..". "..p.trait.." type."
else S.displayName(p).." named "..b.head.name.." as the "..S.rank(w,at):lower().." at "..place.."."
end
S.say(w,"Informant",line,at,nil,if raid then "Planned" else nil,{person=p})
end
end
function E.progress(c,v,near)
local e,t=v.e,c.w.t
if v.drive then return false end
local rivals,fighting,talking=false,false,false
for _,a in ipairs(v.actors)do
if c.exists(a.h)and c.dead(a.h)==false then
if a.other then rivals=true end
if c.ui.talk and c.ui.talk.h==a.h then talking=true end
if c.inCombat(a.h)then fighting=true end
end
end
if v.phase=="skirmish" and not rivals then v.outcome="rivals defeated" end
if v.broken then v.outcome="reunion broken" end
if fighting or talking then
v.resolvedAt=nil
e.ends=math.max(e.ends,t+45)
elseif v.outcome then
v.resolvedAt=v.resolvedAt or t
local linger=if near<25 then 180 else 60
e.ends=math.max(e.ends,v.resolvedAt+linger+1)
return near>65 or t-v.resolvedAt>=linger
elseif near<=70 and(v.stood or(v.play and(v.play.accepted or v.play.check))
or(v.discovered and t-v.discovered<300 and(e.quiet or e.kind=="Meeting" or e.kind=="Informant" or e.kind=="Funeral")))then
e.ends=math.max(e.ends,t+30)
end
return false
end
function E.clear(c,v)
if v.play then play.clear(c,v)end
if v.drive then car.clear(c,v)end
end
E.sweep=car.sweep
return E
end)()

local Ownership=(function()
local loadModule=require
local parking=(DriveBy or loadModule("./driveby")).parking
local api={}
local zero=string.rep("\0",16)
local key="ownershipCleanup"
local styles={
Crew={"0xAC66DA55BED1EB5F","stand_checkmap","stand_drink"},-- vise-validate: model-hash (Baller)
S4S={"0x334A71C4C0F2E29E","stand_drink_gangvibe","stand_generic_gangvibe"},-- vise-validate: model-hash (Primo)
M7={"0x8DB3B5E206EACA67","stand_smoke_gangvibe","stand_armscrossed_gangvibe"},-- vise-validate: model-hash (Emperor)
Kingfishers={"0x109C27150483CB0F","stand_checkmap","stand_smoke"},-- vise-validate: model-hash (Dorado)
FinalChapter={"0x6CA96923A869BA29","stand_armscrossed_gangvibe_smoke","stand_drink"},-- vise-validate: model-hash (Arcturus)
Kolt={"0x98DF87F7F6F8963D","stand_tablet","stand_write_notebook"},-- vise-validate: model-hash (Rebla GTS)
Polilla={"0xF859BABFBA9680C7","stand_cellphone_gangvibe","stand_drink_gangvibe"},-- vise-validate: model-hash (Intruder)
PTT={"0xD955DFF62D34D472","stand_clipboard_inventory","stand_cellphone_gangvibe"},-- vise-validate: model-hash (Impaler)
Guardia={"0x2E0B7176D1978A5C","stand_inspect","stand_armscrossed"},-- vise-validate: model-hash (Dubsta)
Independent={"0x096412BE222F408B","stand_write_notebook","stand_smoke"},-- vise-validate: model-hash (Feroci)
}

local height,normal=buffer.create(4),buffer.create(16)
local function floorAt(call,x,y,z)
buffer.writef32(normal,8,0)
if call("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD","v3,buf,buf->b",x,y,z+2,height,normal)~=true
or buffer.readf32(normal,8)<.985 then return nil end
local floor=buffer.readf32(height,0)
if math.abs(floor-z)>2 or call("PATH::IS_POINT_ON_ROAD","v3->b",x,y,floor)~=false then return nil end
return floor
end
local function shoulder(c,s,d)
local call,p=c.call,s.center
local a,r=d.probe*math.pi/8,12+8*math.floor(d.probe/16)
d.probe+=1
local u,v=math.cos(a),math.sin(a)
local x,y=p.x+r*u,p.y+r*v
if call("PATH::IS_POINT_ON_ROAD","v3->b",x+6*u,y+6*v,p.z)~=true then return end
local z=floorAt(call,x,y,p.z)
if not z or(x-c.rt.x)^2+(y-c.rt.y)^2<17^2
or call("INTERIOR::GET_INTERIOR_AT_COORDS","v3->i32",x,y,z+1)~=0 then return end
local wet=call("WATER::GET_WATER_HEIGHT_NO_WAVES","v3,buf->b",x,y,z+.5,height)
if wet~=false and not(wet==true and buffer.readf32(height,0)<z-.3)then return end
for _,side in ipairs({-1.3,1.3})do
for _,along in ipairs({-2.8,2.8})do
local h=floorAt(call,x+u*side-v*along,y+v*side+u*along,z)
if not h or math.abs(h-z)>.16 then return end
end
end
local id=call("SHAPETEST::START_SHAPE_TEST_BOX","v3,v3,v3,i32,i32,h,i32->i32",
x,y,z+1.4,6,6,2.2,0,0,0,2,511,zero,0)
if type(id)=="number" and id>0 then
d.box,d.at=id,d.age
d.candidate,d.heading={x=x,y=y,z=z},a
end
end
local hit,point,norm,entity=buffer.create(16),buffer.create(16),buffer.create(16),buffer.create(16)
local function checkBox(c,d)
buffer.writei32(hit,0,1)
local status=c.call("SHAPETEST::GET_SHAPE_TEST_RESULT","i32,buf,buf,buf,buf,b->u32",d.box,hit,point,norm,entity,false)
if status==1 and d.age-d.at<.6 then return end
d.box=nil
if status==2 and buffer.readi32(hit,0)==0 then d.start=d.candidate end
end
local function stopCar(c,o,reason)
local d=o.vehicle
if not d then return end
o.vehicle=nil
if d.car and not parking.still(c,d)then d.releaseOnly=true end
parking.clear(c,d,key)
if reason then c.log("Parking skipped / "..o.owner.." / "..reason)end
end
local function park(c,s,o)
local d=o.vehicle
if not d then return end
d.age+=c.dt
if d.car then
if d.age>=(d.check or 0)then
d.check=d.age+.5
if not parking.still(c,d)then stopCar(c,o)end
end
return
end
if d.age>12 then
stopCar(c,o,"timeout")
return
end
if d.box then checkBox(c,d)end
if not d.start then
if d.box then return end
if d.probe>=48 then
stopCar(c,o,"no clear shoulder")
return
end
for _=1,2 do
shoulder(c,s,d)
if d.box or d.probe>=48 then break end
end
return
end
local status,why=parking.prepare(c,d)
if status=="failed" then stopCar(c,o,why)
elseif status=="ready" then
d.check=d.age+1
if c.S and c.S.bank then c.S.bank.vehicle(c.w,s.owner)end
c.log("Parked / "..s.center.label.." / "..s.owner)
end
end

local function calm(call,h)
return call("PED::IS_PED_IN_COMBAT","h,h->b",h,zero)==false
and call("PED::IS_PED_SHOOTING","h->b",h)==false
end
local function eligible(c,s,a)
local r,call,h=c.rt,c.call,a.h
if a.owner~=s.owner or s.roster[h]~=a or not a.identity or(a.role~="head" and a.role~="guard")
or(a.role=="head" and(r.focus~=h or a.identity.uid~=s.uid))
or a.staff or a.transferred or a.reinforcement or a.down or a.killed or a.prone or a.calm
or a.against or a.intruder or a.objective or a.warnedAt or a.postBlock
or h==r.me or(r.guard and r.guard.h==h)or not c.exists(h)or c.dead(h)~=false then return end
local model=call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
if type(model)~="string" then return end
if a.onDuty and not a.resident and s.guest then
if not a.group or a.site~=s.i or model:upper()~=a.model
or call("PED::GET_PED_RELATIONSHIP_GROUP_HASH","h->u32",h)~=a.group then return end
else
if s.owner==c.C.player or not(a.arrived and s.guest or
(a.resident and call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)==false))then return end
local matched=false
for _,id in ipairs(c.C.groups[s.owner].models)do
if id:upper()==model:upper()then
matched=true
break
end
end
if not matched then return end
end
local x,y,z=c.pos(h)
if not z or(x-s.center.x)^2+(y-s.center.y)^2>38^2 or math.abs(z-s.center.z)>3
or(x-r.x)^2+(y-r.y)^2<3^2 or(call("ENTITY::GET_ENTITY_SPEED","h->f32",h)or 1)>=.25
or call("PED::IS_PED_A_PLAYER","h->b",h)~=false or call("PED::IS_PED_HUMAN","h->b",h)~=true
or call("PED::_IS_PED_A_COP","h->b",h)~=false or call("PED::IS_PED_FLEEING","h->b",h)~=false
or call("PED::IS_PED_INCAPACITATED","h->b",h)~=false or call("PED::IS_PED_RAGDOLL","h->b",h)~=false
or call("PED::IS_PED_FALLING","h->b",h)~=false or call("ENTITY::IS_ENTITY_IN_WATER","h->b",h)~=false
or call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",h,true,false,false)~=false
or call("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",h,false)~=false or not calm(call,h)then return end
return{x=x,y=y,z=z,h=h,actor=a}
end
local function gesture(c,p,name)
if c.NPC.set_scenario then
pcall(c.NPC.set_scenario,p.h,name,{duration_ms=6000,keep_blocking=true})
end
end
local function near(c,a,b,radius)
return math.abs(a.z-b.z)<1.6 and(a.x-b.x)^2+(a.y-b.y)^2<=radius^2
and c.call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",a.h,b.h,true,false)==true
end
local function rounds(c,s,o)
local t=c.w.t
if t<o.nextAt or(s.shift and s.shift.check)then return end
o.nextAt=t+3
local plan,now=c.w.plan,c.w.lastCalendar
if plan and plan.site==s.i and plan.uid==s.uid and plan.at and now and plan.at-now<=3600 then return end
local a,b
for _,row in ipairs(c.rt.actors)do
if row.against or row.intruder or row.calm or row.role=="raider" then return end
if not(a and b)then
local p=eligible(c,s,row)
if p then
if row.role=="guard" and not a then a=p else b=p end
end
end
end
if not a and not b then return end
if not a and o.phase=="return" and t<o.busyUntil-8 then return end
local style=styles[s.owner]
local d=o.vehicle
local car=d and d.car and parking.still(c,d)and{h=d.car,x=d.start.x,y=d.start.y,z=d.start.z}
if o.phase=="face" and a and b and near(c,a,b,4)then
gesture(c,a,style[2])
gesture(c,b,style[3])
elseif o.phase=="meet" and a and b and near(c,a,b,4)then
c.call("TASK::TASK_TURN_PED_TO_FACE_COORD","h,v3,i32->",a.h,b.x,b.y,b.z,1200)
c.call("TASK::TASK_TURN_PED_TO_FACE_COORD","h,v3,i32->",b.h,a.x,a.y,a.z,1200)
o.phase,o.nextAt="face",t+1.4
return
elseif not o.phase and a and car and near(c,a,car,24)and not near(c,a,car,4)then
c.call("TASK::TASK_GO_TO_ENTITY","h,h,i32,f32,f32->",a.h,car.h,8500,2.6,1.1)
o.phase,o.nextAt,o.busyUntil="return",t+9,t+23
return
elseif not o.phase and a and b and not a.actor.resident and c.NPC.set_ambient_wander and near(c,a,b,12)then
local ok,walk=pcall(c.NPC.set_ambient_wander,a.h,{x=b.x,y=b.y,z=b.z,
radius=6,min_length=3,time_between_walks=4,keep_blocking=true})
if ok and walk then
o.phase,o.nextAt,o.busyUntil="return",t+7,t+22
return
end
elseif(o.phase=="return" or not o.phase)and a and b and near(c,a,b,25)then
local close=near(c,a,b,4)
if not close then c.call("TASK::TASK_GO_TO_ENTITY","h,h,i32,f32,f32->",a.h,b.h,9000,1.9,1.1)end
o.phase,o.nextAt,o.busyUntil="meet",t+(if close then .1 else 9.5),t+19
return
else
gesture(c,a or b,style[2])
end
o.phase,o.nextAt,o.busyUntil=nil,t+24,t+7
end

function api.clear(c,s)
if s and s.ownership then
stopCar(c,s.ownership)
s.ownership=nil
end
end
function api.sweep(c)
parking.sweep(c,key)
end
function api.tick(c:any,s:any)
local w,r=c.w,c.rt
local b=w.bases[s.i]
local style=styles[s.owner]
if not style or not b or not r.ready or r.stopped or r.scene~=s or s.center.retired
or s.handoff or s.battle or w.claim or(w.war and w.war.site==s.i)
or(w.job and w.job.active and w.job.site==s.i)or b.owner~=s.owner or b.vacantUntil or b.head.due
or b.head.uid~=s.uid or(s.ownership and(s.ownership.owner~=s.owner or s.ownership.uid~=s.uid))then
api.clear(c,s)
return
end
local o=s.ownership
if o and o.vehicle and o.vehicle.car then park(c,s,o)end
if s.seen or s.alert or c.ui.open or c.ui.talk or r.visit or(w.t-s.since)<4
or(s.center.x-r.x)^2+(s.center.y-r.y)^2>85^2 then
if o and o.vehicle and not o.vehicle.car then stopCar(c,o)end
return
end
if not o then
o={owner=s.owner,uid=s.uid,nextAt=w.t+5}
s.ownership=o
if not r[key]and not r.driveCleanup and parking.available(c,
{"SHAPETEST::START_SHAPE_TEST_BOX","SHAPETEST::GET_SHAPE_TEST_RESULT"})then
o.vehicle={age=0,probe=0,model=style[1]}
end
end
if w.t>=(o.check or 0)then
o.check=w.t+.5
o.quiet=c.call("PLAYER::GET_PLAYER_WANTED_LEVEL","h->i32",r.me)==0 and calm(c.call,r.me)
end
if o.quiet then
if o.vehicle and not o.vehicle.car then park(c,s,o)end
rounds(c,s,o)
elseif o.vehicle and not o.vehicle.car then stopCar(c,o)end
end
return api
end)()

local Notices=(function()
local N={}
local sounds={menu=.3,contract=.68,promotion=.82,death=.15,betrayal=.65,revenge=.68,event=.5}
local priority={contract=7,betrayal=6,revenge=5,death=4,promotion=3,event=2}
local function play(vise,w,s,key)
if not vise.audio or not vise.audio.play or w.options.sounds==false then return end
if w.t<(s.free or 0)then return end
local ok,started=pcall(vise.audio.play,"InPerpetuityAudio/"..key..".wav")
if ok and started then s.free=w.t+sounds[key]end
end
local function relationships(w,s,post)
s.nextLinks=w.t+.5
s.front=w.links and w.links[1]
for _,r in ipairs(w.links or{})do
local prev=s.known[r]
if not prev then
prev={}
s.known[r]=prev
end
if post and not r.dead and r.name then
if r.crossed and not prev.crossed then
post("betrayal","Betrayal",r.name.." remembers the broken truce.")
elseif r.blames and r.loss and r.lossAt and prev.loss~=r.lossAt then
post("revenge","Revenge",r.name.." blames you for the death of "..r.loss..".")
end
end
prev.crossed,prev.loss=r.crossed,r.lossAt
end
end
function N.reset(w,rt)
local s={stories=w.news,head=w.news and w.news[1],known=setmetatable({},{__mode="k"}),pool={}}
rt.bulletins=s
relationships(w,s)
end
function N.menu(vise,w,rt)
if not rt.bulletins then N.reset(w,rt)end
play(vise,w,rt.bulletins,"menu")
end

local multiple={promotion="promotions",death="deaths",betrayal="betrayals",revenge="grudges"}
local deathRanks={Boss=true,Captain=true,Lieutenant=true,Enforcer=true,Manager=true,Foreman=true,Bodyguard=true,Reserve=true}
local function collect(w,rt,s,notify)
local function post(key,title,text,important)
local list=rt.notices
local slot=s.pool[key]
local active=slot and list and not slot.card.slide and w.t-slot.at<6 and table.find(list,slot.card)
local existing
for _,n in ipairs(list or{})do
if n.body==text or(key=="death" and n.title=="Bodyguard" and n.body:sub(-6)==" died."
and text:sub(1,#n.body-6)==n.body:sub(1,-7))then
existing=n
break
end
end
if existing and existing.title=="Bodyguard" then existing.motif=key return end
if active and multiple[key]and slot.card~=existing then
if existing then
if existing.offer or existing.signal or existing.shortcut or existing.pay then return end
table.remove(list,table.find(list,existing))
end
slot.count+=1
slot.card.title=slot.count.." "..multiple[key]
if important and not slot.important then
slot.card.body=text
slot.important=true
end
slot.card.remaining=math.max(slot.card.remaining or 0,3)
return
end
if not existing then
notify(title,text,2.5)
list=rt.notices
existing=list and list[#list]
end
if not existing then return end
existing.motif=key
if existing.title=="Crew" or existing.title=="Grudge" or existing.title=="Rival" then existing.title=title end
if multiple[key]then
s.pool[key]={card=existing,at=w.t,count=1,important=important}
end
end
local news=w.news or{}
local stop=if s.head then table.find(news,s.head)else#news+1
s.head=news[1]
if stop then
for i=stop-1,1,-1 do
local e=news[i]
local k,text=e.who,e.text
if not text or text=="" or text:find(" was spotted ",1,true)then continue end
if k=="Death" then
local role=e.actor and rt.deathRole and rt.deathRole(e.actor)
if(role and not deathRanks[role])or(not role and e.brief)then continue end
local summary=text:match("^(.- died%.) The last known posting was ")or text
post("death","Death",summary,not e.brief)
elseif k=="Promotion" or(k=="Succession" and(text:find(" now leads ",1,true)or text:find(" took over at ",1,true)))then
post("promotion","Promotion",text)
elseif k=="Betrayal" or(k=="Crew" and text:find(" defected to ",1,true))then
post("betrayal","Betrayal",text)
elseif k=="Revenge" or k=="Reprisal" or(k=="Rival" and text:find(" has come looking for you.",1,true))
or(k=="Grudge" and text:find(" remembers you.",1,true))then
post("revenge","Revenge",text)
elseif k=="DriveBy" then post("event","Drive-by",text)
elseif k=="Informant" then
for index,n in ipairs(rt.notices or{})do
if n.title=="Informant" and n.body:find("Meet them on foot",1,true)and n.body~=text then
table.remove(rt.notices,index)
break
end
end
end
end
end
return post
end

local important={Rescue="event",Alliance="event",Truce="event",Respect="event",["Extortion stopped"]="event",
Ambush="event",Informant="event",["Turf war"]="event",["Defend your turf"]="event",
["Raid underway"]="event",["Takeover failed"]="event",["Leader down"]="death",
["Rival reunion"]="event",Betrayal="betrayal",Revenge="revenge",Promotion="promotion",Death="death"}
function N.tick(vise,w,rt,ui,notify)
local room=vise.storage
if room and room.remove and not rt.noSave and not rt.full then
rt.roomAt=rt.roomAt or w.t+30
if w.t>=rt.roomAt then
rt.roomAt=w.t+600
local ok,fits=pcall(room.set,"room",string.rep("x",8192))
pcall(room.remove,"room")
if ok and fits==false then
rt.full=true
notify("Campaign storage almost full","Set max_storage_bytes = 1048576 in vise.ini. The README shows how.",20)
end
end
end
local s=rt.bulletins
if not s or s.stories~=w.news then
N.reset(w,rt)
s=rt.bulletins
end
local changed=w.news and w.news[1]~=s.head
local links=w.links and(changed or s.front~=w.links[1]or w.t>=s.nextLinks)
local enabled=w.options.alerts
if enabled and(changed or links)then
local post=collect(w,rt,s,notify)
if links then relationships(w,s,post)end
elseif not enabled then
s.head=w.news and w.news[1]
if links then relationships(w,s)end
end
local list=rt.notices
if not list or ui.open or ui.talk or rt.noSave then return end
local cue
for i=1,math.min(#list,4)do
local n=list[i]
if n.heard or n.slide then continue end
local key=n.motif or(if n.offer then "contract" elseif n.signal then "event"
elseif n.title:sub(1,13)=="In memory of " then "death" else important[n.title])
if not key then continue end
n.motif=key
if not enabled or w.options.sounds==false then
n.heard=true
continue
end
if w.t<(s.free or 0)then continue end
n.heard=true
if not cue or priority[key]>priority[cue]then cue=key end
end
if cue and(cue=="contract" or w.t>=(s.nextSound or 0))then
play(vise,w,s,cue)
s.nextSound=w.t+2.4
end
end

local ink={.063,.071,.096}
local text={.98,.985,1}
local detail={.84,.858,.904}
local mint={.42,.9,.73}
local accent={promotion=mint,death={.79,.81,.92},betrayal={1,.69,.35},
revenge={1,.46,.46},event={.48,.75,1},contract={1,.82,.48}}
local function symbol(k,rect,line)
local color=accent[k]or accent.event
rect(14,13,32,32,color,10,.15)
local function stroke(x,y,a,b)line(30+x,29+y,30+a,29+b,color,2.2)end
if k=="promotion" then
for _,y in ipairs({-2,4})do
stroke(-7,y,0,y-4)
stroke(0,y-4,7,y)
end
elseif k=="death" then
stroke(-6,8,4,-4)
stroke(4,-4,2,-8)
stroke(2,-8,-2,-8)
stroke(-2,-8,-4,-4)
stroke(-4,-4,6,8)
elseif k=="betrayal" then
stroke(-7,4,-7,-6)
stroke(-7,-6,-1,-6)
stroke(1,6,7,6)
stroke(7,6,7,-4)
stroke(4,-8,-4,8)
elseif k=="revenge" then
stroke(-7,-3,3,-3)
stroke(-7,-3,-2,-8)
stroke(-7,-3,-2,2)
stroke(3,-3,7,1)
stroke(7,1,7,6)
stroke(7,6,1,6)
else
for _,d in ipairs({-1,1})do
stroke(0,-8,3*d,-2)
stroke(3*d,-2,8*d,0)
stroke(8*d,0,3*d,2)
stroke(3*d,2,0,8)
end
end
end

function N.draw(notices,count,bottom,face,width:(string,any)->number,rect,line,label,paragraph,badge,anchor)
local title,font,hint=face(20,true),face(18),face(18,true)
for i=1,math.min(count,#notices)do
local t=notices[i]
local badgeName=t.signal or(if t.shortcut then "Contract" else nil)
local x=if t.motif or badgeName then 58 else 16
local summary=t.body
if t.motif=="death" and t.title~="Bodyguard" and summary:find(" of ",1,true)then
summary=summary:gsub(" died%.$","")
end
local n=width(summary,font)
local span=math.clamp(math.max(n,width(t.title,title),if t.pay then width(t.pay,font)else 0,
if t.shortcut then width(t.shortcut,hint)else 0),239,if t.motif and not badgeName then 372 else 456)
local h=68+(if n>span then 22 else 0)+(if t.pay then 22 else 0)+(if t.shortcut then 23 else 0)
local w=x+span+16
local a=1-(1-(t.arrival or 1))^3
local exit=t.slide or 0
local collapse=math.max(0,exit*2-1)
local visible=1-collapse*collapse*(3-2*collapse)
local opacity=(.2+.8*a)*math.max(0,1-2*exit)
if opacity==0 then
bottom+=(h+8)*visible
continue
end
anchor(w,bottom+h,h,opacity,15*(1-a)+13*exit)
rect(-1,3,w+2,h+1,ink,18,.19)
rect(0,0,w,h,detail,17,.19)
rect(1,1,w-2,h-2,ink,16,.92)
if badgeName then badge(badgeName,30,29,14)
elseif t.motif then symbol(t.motif,rect,line)end
label(t.title,x,10,span,text,title)
local y=paragraph(summary,x,35,span,detail,font,22,2)
if t.pay then
label(t.pay,x,y,span,mint,font)
y+=22
end
if t.shortcut then label(t.shortcut,x,y+1,span,accent.event,hint)end
bottom+=(h+8)*visible
end
end
return N
end)()

local Figure=(function()
local F={}
local tags={
0x8133DE19,0xE07293B0,0x2B3FA955,0x5F057D66,0x34C53E77,
0x3363E579,0x052EA8FA,0xA49BBD43,0x0295D8F8,0xB409B89D,0xB35ABA83,
0x3314F242,0xAF6F89C0,0x3EC3BB37,0x7E92B994,0x364E7F26,0xD1BD2D01,0xAFCE3373,0xC5AE0503,
0x405767FB,0x501587A3,
}
local old={11816,24816,24818,39317,31086,45509,61163,18905,40269,28252,57005,58271,63931,14201,2108,51826,36864,52301,20781}
local extra={}
local function hash(name)
local n=0
for c in("skel_"..name):gmatch(".")do
n+=c:byte()n+=bit32.lshift(n,10)n=bit32.bxor(n,bit32.rshift(n,6))
end
n+=bit32.lshift(n,3)n=bit32.bxor(n,bit32.rshift(n,11))
return bit32.band(n+bit32.lshift(n,15),0xffffffff)
end
local function parts(region,title,keys,legacy)
local info={region,title}
for key in keys:gmatch("%S+")do extra[hash(key)]=info end
for _,id in ipairs(legacy or{})do extra[id]=info end
end
parts("Head","Neck","neck0 neck2 neck3 neck_1 neck_2")
parts("Torso","Lower spine","spine_root spine0",{57597,23553})
parts("Torso","Mid spine","spine2",{24817})
parts("Torso","Upper spine","spine4 spine5 spine6")
parts("Tail","Tail","tail1 tail2 tail3")
for i,side in ipairs({"Left","Right"})do
local k=if i==1 then "l_" else "r_"
parts(side.." arm",side.." clavicle",k.."clavicle",{if i==1 then 64729 else 10706})
for n=0,4 do
local f=k.."finger"..n
parts(side.." arm",side.." "..({"thumb","index finger","middle finger","ring finger","little finger"})[n+1],f.."0 "..f.."1 "..f.."2")
end
end
function F.region(id)
return extra[id]and extra[id][1]
end
local function joint(id)
if not id then return end
return table.find(tags,id)or table.find(old,id)
end
local rigs={}
local function family(r,words)
for name in words:gmatch("%S+")do rigs[name]=r end
end
family("mammal","Armadillo Bear Boar Bobcat Cat Cattle Chimpanzee Coyote Deer Dog Fox Goat Horse Macaque Monkey Mouse Muskrat Nutria Opossum Otter Panther Pig Rabbit Raccoon Rat Sheep Skunk Squirrel Tiger")
family("reptile","Caiman Crocodile Alligator Iguana Monitor")
family("shell","Tortoise Turtle")
family("frog","Frog Toad")
family("wing","Anhinga Bat Bird Caracara Cardinal Chickadee Chicken Cockatoo Cormorant Crane Crow Dodo Dove Duck Eagle Egret Falcon Finch Flamingo Frigatebird Gallinule Gannet Goose Gull Hawk Heron Ibis Jay Killdeer Loon Mockingbird Oriole Osprey Owl Parakeet Parrot Peafowl Pelican Pigeon Robin Sanderling Sandpiper Sparrow Spoonbill Stork Swan Tern Turkey TurkeyHen Vulture Woodpecker")
family("fin","Dolphin Whale Manatee Shark")
family("ray","Ray Stingray")
family("long","Snake Eel")
family("fish","Barracuda Bass Bluegill Carp Catfish Chubsucker Cobia Damselfish Dolphinfish Drum Fish Frankenfish Gar Grouper Grunt Herring Hogfish Jack Lionfish Mackerel Parrotfish Permit Pickeral Porgy Sailfish Snapper Snook Spadefish Sunfish Swordfish Tarpon Tuna")
family("crab","Crab Lobster Crawfish")
family("insect","Tarantula Fly")
family("bell","Jellyfish")
local aliases={}
for name in pairs(rigs)do aliases[name:lower()]=name end
local labels=[[
Frog:american bullfrog|southern leopard frog|american green tree frog|bullfrog|pig frog
Toad:cane toad|southern toad
Caracara:northern crested caracara
Cardinal:northern cardinal
Chickadee:carolina chickadee
Cockatoo:yellow-crested cockatoo
Cormorant:double-crested cormorant
Crane:whooping crane
Crow:american crow
Duck:mottled duck|mutated duck|american pekin duck|rare colored duck
Eagle:bald eagle|golden eagle
Egret:great egret
Falcon:american peregrine falcon
Finch:american goldfinch|house finch
Flamingo:american flamingo
Frigatebird:magnificent frigatebird
Gallinule:american purple gallinule
Gannet:northern gannet
Goose:canada goose
Gull:american herring gull|laughing gull|mutated gull
Hawk:red-shouldered hawk|eastern red-tailed hawk
Heron:great blue heron|tricolored heron
Ibis:glossy ibis|american white ibis
Jay:florida blue jay|florida scrub jay
Loon:common loon
Oriole:baltimore oriole|spot-breasted oriole|orchard oriole
Osprey:western osprey
Owl:american barn owl|eastern great horned owl
Parakeet:monk parakeet
Parrot:red-crowned amazon|blue-and-yellow macaw|scarlet macaw
Dove:party dove
Peafowl:indian peafowl
Pelican:eastern brown pelican|mutated pelican|american white pelican
Pigeon:rock pigeon
Robin:american robin
Sandpiper:spotted sandpiper
Spoonbill:roseate spoonbill
Stork:wood stork
Swan:trumpeter swan
Tern:caspian tern
Vulture:black vulture|turkey vulture
Woodpecker:red-cockaded woodpecker|red-bellied woodpecker
Bear:american black bear|legendary bear|polar bear
Boar:legendary boar|rare spotted boar|wild boar
Bobcat:florida bobcat|rare black bobcat
Chimpanzee:western chimpanzee
Coyote:legendary coyote
Fox:gray fox|legendary fox|rare black fox|rare golden fox|american red fox
Goat:alpine goat
Horse:quarter horse
Macaque:rhesus macaque
Monkey:white-headed capuchin
Mouse:house mouse
Muskrat:round-tailed muskrat
Opossum:virginia opossum
Otter:north american river otter
Panther:black panther|florida panther|legendary panther|rare southern black panther
Pig:american yorkshire pig
Rabbit:eastern cottontail|marsh rabbit
Raccoon:northern raccoon
Rat:brown rat
Sheep:gulf coast sheep
Skunk:eastern spotted skunk
Tiger:bengal tiger
Mockingbird:northern mockingbird
Sparrow:house sparrow
Turkey:leonida wild tom|leonida wild turkey|florida wild turkey|florida wild tom|wild turkey|wild tom
TurkeyHen:leonida wild hen|florida wild hen|turkey hen|wild turkey hen
Chicken:hen|wild hen|domestic hen|domestic chicken|rooster|cubalaya chicken|leghorn chicken|cubalaya hen|leghorn hen
Cat:bombay|domestic cat|feral cat|american shorthair cat|american shorthair
Crab:florida stone crab|cuban land crab|blue land crab
Crawfish:louisiana crawfish|crayfish
Lobster:caribbean spiny lobster|spiny lobster
Tarantula:red-knee tarantula|red-kneed tarantula
Fly:blow fly|blowfly
Barracuda:great barracuda
Bass:largemouth bass|rock sea bass|striped bass
Carp:koi
Catfish:channel catfish
Chubsucker:lake chubsucker
Damselfish:yellowtail damselfish
Dolphinfish:mahi-mahi
Drum:black drum
Eel:american eel|green moray|spotted moray
Fish:salt fish|sugar fish
Gar:florida gar
Grouper:black grouper|atlantic goliath grouper|tiger grouper
Grunt:bluestriped grunt
Herring:atlantic thread herring
Jack:greater amberjack
Jellyfish:portuguese man o' war|moon jellyfish
Lionfish:red lionfish
Mackerel:atlantic spanish mackerel
Parrotfish:stoplight parrotfish
Pickeral:redfin pickerel
Porgy:littlehead porgy
Ray:spotted eagle ray|giant oceanic manta ray|southern eagle ray
Sailfish:atlantic sailfish
Shark:blacktip shark|bull shark|great hammerhead shark|nurse shark|tiger shark|hammerhead shark|great white shark
Snapper:northern red snapper|yellowtail snapper
Snook:common snook
Spadefish:atlantic spadefish
Stingray:atlantic stingray
Sunfish:redbreast sunfish
Swordfish:north atlantic swordfish
Tarpon:atlantic tarpon
Tuna:atlantic bluefin tuna|yellowfin tuna
Armadillo:nine-banded armadillo
Bat:big brown bat
Cattle:runaway cow|cow|holstein cattle
Deer:legendary deer|white-tailed deer|rare pileated deer
Dog:boxer|carolina dog|catahoula cur|american foxhound|belgian malinois|doberman pinscher|labrador retriever|rottweiler|german shepherd|american pit bull terrier|chihuahua|stray dog|pit bull|pitbull|pit bull terrier|doberman|labrador|malinois|german shepherd dog|french bulldog|border collie|yorkshire terrier|standard poodle|maltese|foxhound|dachshund|australian shepherd
Dolphin:short-beaked common dolphin|bottlenose dolphin|common bottlenose dolphin
Manatee:florida manatee
Squirrel:eastern gray squirrel
Whale:orca|sperm whale|humpback whale
Alligator:american alligator|legendary alligator|two-headed alligator|gator
Caiman:spectacled caiman
Crocodile:american crocodile|legendary crocodile|mutated crocodile
Iguana:green iguana|rare blue iguana|rare red iguana
Monitor:nile monitor
Snake:eastern coral snake|florida cottonmouth|florida kingsnake|burmese python|eastern diamondback rattlesnake|cottonmouth|corn snake|rattlesnake|python
Tortoise:bedazzled tortoise|gopher tortoise
Turtle:florida box turtle|florida snapping turtle|florida softshell turtle|green sea turtle
]]
for key,words in labels:gmatch("(%a+):([^\n\r]+)")do
for word in words:gmatch("[^|]+")do aliases[word]=key end
end
local modifiers={juvenile=true,young=true,hatchling=true,baby=true,adult=true,subadult=true,male=true,female=true}
local function species(name)
if type(name)~="string" then return end
if rigs[name]then return name end
local label=name:lower()
local key=label:gsub("%s*%b()",""):gsub("%s+"," "):match("^%s*(.-)%s*$"):gsub(" #%d+$",""):gsub(" %d+$",""):gsub(",%s*stray$","")
for _=1,2 do
local prefix,rest=key:match("^(%a+) (.+)$")
if not modifiers[prefix]then break end
key=rest
end
local kind=aliases[key]or aliases[(key:gsub("^leonida ","florida "))]
if not kind then
local base=key:gsub("^leonida ","florida ")
for _,word in ipairs({"albino","leucistic","melanistic","white","black","piebald","golden","rare","mutated","legendary"})do
base=base:gsub("%f[%a]"..word.." ","")
if aliases[base]then kind=aliases[base]break end
end
end
if kind=="Turkey" and label:find("female",1,true)then return "TurkeyHen" end
return kind
end
function F.subject(p)
if p.owner~="Animal" then return false end
return if rigs[p.rig]and species(p.name)~=p.rig then p.rig else p.name
end
F.species=species
function F.supports(name)
return rigs[species(name)]~=nil
end
local function v(x,y,z)return{x,y,z}end
local function diff(a,b)return v(a[1]-b[1],a[2]-b[2],a[3]-b[3])end
local function shift(a,b,t)return v(a[1]+b[1]*t,a[2]+b[2]*t,a[3]+b[3]*t)end
local function cross(a,b)
return v(a[2]*b[3]-a[3]*b[2],a[3]*b[1]-a[1]*b[3],a[1]*b[2]-a[2]*b[1])
end
local function len(a)return math.sqrt(a[1]^2+a[2]^2+a[3]^2)end
local function unit(a)
local n=math.max(.0001,len(a))
return v(a[1]/n,a[2]/n,a[3]/n)
end
local function mid(a,b)return shift(a,diff(b,a),.5)end
local function number(x)return type(x)=="number" and math.abs(x)<50000 end
local function valid(p,animal)
if not(p[1]and p[5])then return false end
local span=len(diff(p[1],p[5]))
if span<.04 or span>(animal and 6 or 1.55)then return false end
if animal then return true end
local n=0
for i in pairs(p)do if i<=21 then n+=1 end end
if n<15 or span<.18 then return false end
for _,i in ipairs({1,3,5,6,7,8,9,10,11,12,13,14,16,17,18})do
if not p[i]then return false end
end
for _,i in ipairs({6,7,9,10,12,13,16,17})do
local d=len(diff(p[i],p[i+1]))
if d<.065 or d>.87 then return false end
end
return true
end
local function resolve(call,h,i,id)
local raw=id or tags[i]
local tag=if raw>=0x80000000 then raw-0x100000000 else raw
local index=call("PED::GET_PED_BONE_INDEX","h,i32->i32",h,tag)
if not id and(not number(index)or index<0)and old[i]then
tag=old[i]
index=call("PED::GET_PED_BONE_INDEX","h,i32->i32",h,tag)
end
if number(index)and index>=0 and index<4096 then return tag,index end
end
function F.lying(call,h,x,y,z,talk)
local function joint(i)
local tag=resolve(call,h,i)
if not tag then return end
local a,b,c=call("PED::GET_PED_BONE_COORDS","h,i32,v3->v3",h,tag,0,0,0)
if number(a)and number(b)and number(c)and(a-x)^2+(b-y)^2+(c-z)^2<9 then return v(a,b,c)end
end
local hips,head=joint(1),joint(5)
if not hips or not head then return end
local span=len(diff(head,hips))
if span<.3 or span>1.3 then return end
if math.abs(head[3]-hips[3])>.6*span then return false end
local function flat(foot)
if not foot or len(diff(foot,hips))<.15 then return end
return math.abs(hips[3]-foot[3])<.45 and math.abs(head[3]-foot[3])<.65
end
local left=joint(14)
if talk then return flat(left)or flat(joint(18))end
return flat(left or joint(18))
end
local function packed(i,p)
return string.format("%d,%d,%d,%d",i,math.round(p[1]*1000),math.round(p[2]*1000),math.round(p[3]*1000))
end
local function between(p,id)
local key=extra[id]and extra[id][2]
if key=="Mid spine" and p[2]and p[3]then return mid(p[2],p[3])end
if key=="Lower spine" and p[2]then return mid(p[1],p[2])end
if key=="Upper spine" and p[3]then return mid(p[3],p[4]or p[5])end
if key=="Neck" and p[4]then return mid(p[4],p[5])end
end
function F.capture(call,h,animal,source,x,y,z,impact)
if not(number(x)and number(y)and number(z))then return end
impact=impact or(source and source[4])
local known=source and number(source[1])and number(source[2])and number(source[3])
and(joint(impact)or extra[impact])
local points,samples={},{}
local ox,oy,oz
for i=1,if animal then#tags else 19 do
local tag,index=resolve(call,h,i)
if index and not samples[index]then
local a,b,c=call("PED::GET_PED_BONE_COORDS","h,i32,v3->v3",h,tag,0,0,0)
if number(a)and number(b)and number(c)and(a~=0 or b~=0 or c~=0)
and(a-x)^2+(b-y)^2+(c-z)^2<(animal and 64 or 9)then
if i==1 then ox,oy,oz=a,b,c end
samples[index]=true
if ox then
local p=v(a-ox,c-oz,oy-b)
local unique=true
for _,q in pairs(points)do if len(diff(p,q))<.004 then unique=false break end end
if unique then points[i]=p end
end
end
end
if i==1 and not ox then break end
end
if not valid(points,animal)then
if not animal or not known then return end
local a,b=call("ENTITY::GET_ENTITY_FORWARD_VECTOR","h->v3",h)
if not(number(a)and number(b))then return end
local m=math.sqrt(a*a+b*b)
if m<.2 or m>1.05 then return end
local dx,dy=source[1]-x,source[2]-y
local d=v((dx*a+dy*b)/m,source[3]-z,(dx*b-dy*a)/m)
if len(d)>.3 then return packed(27,unit(d))end
return
end
local function measure(id)
local tag,index=resolve(call,h,1,id)
if not index or samples[index]then return end
local a,b,c=call("PED::GET_PED_BONE_COORDS","h,i32,v3->v3",h,tag,0,0,0)
if number(a)and number(b)and number(c)and(a~=0 or b~=0 or c~=0)
and(a-x)^2+(b-y)^2+(c-z)^2<(animal and 64 or 9)then
local point=v(a-ox,c-oz,oy-b)
for j,q in pairs(points)do
if j<=21 and len(diff(point,q))<.002 then return end
end
return point
end
end
if animal and points[20]then
for k=1,3 do points[23+k]=measure(hash("tail"..k))end
end
local at=points[joint(impact)]
if not at and extra[impact]then
at=measure(impact)
points[23]=at
end
if not at and known and animal then at=between(points,impact)or v(x-ox,z-oz,oy-y)end
if not animal and known and at and source[5]then
local mark=source[5]
if number(mark[1])and number(mark[2])and number(mark[3])and(mark[1]~=0 or mark[2]~=0 or mark[3]~=0)then
local q=v(mark[1]-ox,mark[3]-oz,oy-mark[2])
local j=joint(impact)
local limb=j==6 or j==7 or j==9 or j==10 or j==12 or j==13 or j==16 or j==17
local limit=if j==12 or j==16 then .156 elseif limb then .098 else .205
local nearest=at
if limb then
local axis=diff(points[j+1],at)
local t=0
for k=1,3 do t+=(q[k]-at[k])*axis[k]end
nearest=shift(at,axis,math.clamp(t/len(axis)^2,0,1))
end
if len(diff(q,nearest))<=limit then points[28]=q at=q end
end
end
if at and known then
local direction=diff(v(source[1]-ox,source[3]-oz,oy-source[2]),at)
if len(direction)>.3 then points[22]=unit(direction)end
end
local s={}
for i,p in pairs(points)do
table.insert(s,packed(i,p))
end
return table.concat(s," ")
end

local names={"Pelvis","Lower spine","Upper spine","Neck","Head",
"Left upper arm","Left forearm","Left hand","Right upper arm","Right forearm","Right hand",
"Left thigh","Left calf","Left foot","Left toes","Right thigh","Right calf","Right foot","Right toes","Tail","Tail"}
local captions={
[0x63701876]="Duke 1922",[0x29EB8AE0]="Fairview Kalinga .50",[0xB46F4EFE]="Girardi ES18",[0x362C337E]="Girardi ES9",[0x5875B5DC]="Klose K17",[0x58A6DAA2]="Klose K17 MCD",[0x9FCAD864]="Schlamm DRX",[0xA0F6D6A7]="Scorpio Nipper .38",[0x63900E61]="Duke Mustang .357",[0xB0942FB7]="Hawk & Little .38",[0x796A1F2A]="Hawk & Little Morgan",[0xA96D4140]="Scorpio Akulus",[0x40C2BFB8]="Wortham WCR1",[0x78F78BAD]="AdB PD-90",[0x5EA6E528]="BZI Vatra",[0x3B209582]="Deever Tech DSG",[0x42A2194A]="Schlamm DW-9",[0x9B877501]="Vom Feuer VF5",[0xEDDA1BF8]="Vom Feuer VF5C",[0x241C85A2]="Wortham W-10",[0x817F229B]="Zhang Wu Type 9",[0x73C0E6BD]="Fortune & Son Gorse 425",[0xF238661C]="Fortune & Son Moreland 850",[0x2E40179C]="Girardi AZ1200",[0xA4C51AAE]="Girardi Super400",[0x218CBD7D]="Girardi Verro",[0x8A47693C]="Goodwin Comshot 12",[0x62315124]="Kozlov KVGA-12",[0x6EE185AC]="Mason & Keen Longshot",[0xDD26FA33]="Mason & Keen Shortstraw",[0x3A7F4DE1]="Shrewsbury Drifter",[0xF6A49C8C]="Shrewsbury Hobo",[0xD20C3144]="AdB FRA",[0x298D4E30]="Duke 556",[0x1CDD313E]="Hillinger Heathen",[0x01B42DD9]="Kozlov Hind",[0x5DD5E66D]="Kozlov KZ-59",[0xB371B958]="Vom Feuer VF-G1",[0xE685E32F]="Hawk & Little Mediator",[0xACBF3E81]="Hillinger M306",[0xCF339C0D]="Hillinger M306 TMR",[0x77080F3E]="Wortham W-14",[0x5694B416]="Wortham W-22",[0xF6F083A9]="Fairview FF-50",[0x2F824957]="Fairview FF-SR",[0x13A8DC79]="Fortune & Son Laird 350",[0x3DB03763]="Shrewsbury SM-69",[0xC4E9D4ED]="Shrewsbury SMS-01",[0xD1882243]="AdB M350 Combat MG",[0xF2FB85F4]="Goodwin LMG 6",[0x9C7767FE]="Arras Bullhead",[0x7115D13A]="Deever Tech GLR40",[0x1FEF3CBD]="Hauners H-AT RPG",[0x9A605B86]="Hillinger Boomer",[0xCECD88AB]="Arras Flasher",[0xF591E1D5]="Coil Shocker",[0x82ACE2D4]="Flash Grenade",[0xC24E18BF]="Frag Grenade",[0x517AB3F0]="Molotov",[0x25EAE03C]="Sticky Bomb",[0xA856495A]="Aluminum Bat",[0x29E48687]="Baseball Bat",[0x304358ED]="Baton",[0xE9578D10]="Brass Knuckles",[0x8D6185FC]="Bushcraft Knife",[0x98E79C22]="Chef's Knife",[0xF59F9D17]="Claw Hammer",[0xD5B28DE0]="Cleaver",[0x92B24A47]="Club Hammer",[0x4969611C]="Combat Knife",[0xD39BACD9]="Crowbar",[0xEC26DA4A]="Diving Knife",[0xBB98E9A9]="EDC Knife",[0x1F1A340C]="Fillet Knife",[0x6B992EEE]="Hunting Knife",[0xED6E6008]="Machete",[0x72E7B75C]="Mallet",[0x2EDAFB4B]="Pipe",[0xDC972F17]="Pipe Wrench",[0x25DCBACC]="Pool Cue",[0xFB1F3128]="Shovel",[0x027DF103]="Sledgehammer",[0x44B3E022]="Spade",[0xA17B7528]="Survival Knife",[0x3DEF9F33]="Switchblade",[0xC64CC482]="Torque Wrench",[0x8A545EC9]="Vegetable Knife",[0x6531E559]="Wrench",[0x9B1C613C]="Binoculars",[0xA6023444]="Camera",[0xCCCA787D]="Fishing Rod",[0xEBA4BBDE]="Flashlight",[0xA2FB1CAE]="Gas Can",[0xD17E2826]="Metal Detector",[0x665A20B5]="Basketball",[0x0208AC5F]="Driver",[0xB77A8708]="Easter Egg",[0x300AEA9F]="Football",[0x2B14D923]="Iron",[0x9BFBEA47]="Mini Football",[0x74FBF8D2]="Mini Putter",[0x1D1EABBB]="Putter",[0x7B806ACE]="Tennis Racket",[0xC35C9BF1]="Volleyball",[0x6D3C24F6]="Wedge",[0x48281305]="Wheee Disc"

}
local groups={}
local groupCount=0
function F.caption(id,api)
if type(id)~="number" or id<=0 or id>4294967295 or id%1~=0 then return end
if captions[id]then return captions[id]end
if groups[id]~=nil then return groups[id]or nil end
api=api or(type(vise)=="table" and vise.weapon)
if not api or type(api.find)~="function" then return end
local ok,row=pcall(api.find,id)
if not ok or type(row)~="table" or row.hash~=id then return end
local label
local category=type(row.group)=="string" and row.group:match("^GROUP_([A-Z0-9_]+)$")
if category and#category<=25 then
label=if category=="SMG" or category=="MG" then category
else category:sub(1,1)..category:sub(2):lower():gsub("_"," ")
label..=" class"
end
if groupCount>=128 then table.clear(groups)groupCount=0 end
groups[id]=label or false
groupCount+=1
return label
end
local guns={
[0x63701876]=true,[0x29EB8AE0]=true,[0xB46F4EFE]=true,[0x362C337E]=true,[0x5875B5DC]=true,[0x58A6DAA2]=true,[0x9FCAD864]=true,[0xA0F6D6A7]=true,[0x63900E61]=true,[0xB0942FB7]=true,[0x796A1F2A]=true,[0xA96D4140]=true,[0x40C2BFB8]=true,[0x78F78BAD]=true,[0x5EA6E528]=true,[0x3B209582]=true,[0x42A2194A]=true,[0x9B877501]=true,[0xEDDA1BF8]=true,[0x241C85A2]=true,[0x817F229B]=true,[0x73C0E6BD]=true,[0xF238661C]=true,[0x2E40179C]=true,[0xA4C51AAE]=true,[0x218CBD7D]=true,[0x8A47693C]=true,[0x62315124]=true,[0x6EE185AC]=true,[0xDD26FA33]=true,[0x3A7F4DE1]=true,[0xF6A49C8C]=true,[0xD20C3144]=true,[0x298D4E30]=true,[0x1CDD313E]=true,[0x01B42DD9]=true,[0x5DD5E66D]=true,[0xB371B958]=true,[0xE685E32F]=true,[0xACBF3E81]=true,[0xCF339C0D]=true,[0x77080F3E]=true,[0x5694B416]=true,[0xF6F083A9]=true,[0x2F824957]=true,[0x13A8DC79]=true,[0x3DB03763]=true,[0xC4E9D4ED]=true,[0xD1882243]=true,[0xF2FB85F4]=true
}
function F.projectile(item,counted)
if guns[item]then return true end
local label=F.caption(item)
if not label then return counted==true end
return label=="Pistol class" or label=="Shotgun class" or label=="Rifle class"
or label=="SMG class" or label=="MG class" or label=="Sniper class"
end
function F.append(r,region,tag,pose,time,item,estimated,severity,projectile)
local new=table.concat({region or "",tag or 0,math.floor(time),pose or ""},"/")
if F.caption(item)then new..=(if estimated then "/e" else "/c")..item end
if projectile then new..="/p" end
if type(severity)=="number" and severity>=1 and severity<=4 and severity%1==0 then new..="/s"..severity end
local frames={new}
for item in(r.track or ""):gmatch("[^|]+")do
if#frames>=5 then break end
if item:sub(1,1)~="/" then table.insert(frames,item)end
end
r.track=table.concat(frames,"|")
end
local function partName(animal,region,id,j)
if not animal then return(j and names[j])or(extra[id]and extra[id][2])or region end
local kind=rigs[species(animal)]
local side,limb=region:match("^(%w+) (%w+)$")
if limb=="arm" or limb=="leg" then
local part=if limb=="leg" then "hind leg" else "foreleg"
if kind=="wing" then part=if limb=="arm" then "wing" else "leg"
elseif kind=="ray" or kind=="fish" then part="fin"
elseif kind=="fin" then part=if species(animal)=="Shark" then "fin" else "flipper"
elseif kind=="crab" then part=if limb=="arm" and species(animal)~="Lobster" then "claw" else "leg"
elseif kind=="insect" then part=if limb=="arm" and species(animal)=="Fly" then "wing" else "leg"
elseif kind=="long" or kind=="bell" then return "Body" end
return side.." "..part
end
if region=="Pelvis" and kind~="mammal" and kind~="reptile" then return "Rear body" end
if region=="Torso" then
if kind=="mammal" or kind=="reptile" then
local spine=(j and names[j])or(extra[id]and extra[id][2])
if spine=="Upper spine" or spine=="Lower spine" or spine=="Mid spine" then return spine end
end
return if kind=="shell" or kind=="crab" then "Shell" else "Body"
end
return if j==4 then "Neck" else region
end
function F.details(record,animal)
if not record or not record.track then return record end
local r=table.clone(record)
r.frames={}
for item in r.track:gmatch("[^|]+")do
local region,id,t,s=item:match("^([^/]*)/(%d+)/(%d+)/(.*)$")
if region then
local severity=s:match("/s([1-4])$")
if severity then s=s:sub(1,-4)end
local projectile=s:sub(-2)=="/p"
if projectile then s=s:sub(1,-3)end
local kind,key=s:match("/([ce])(%d+)$")
local caption=key and F.caption(tonumber(key))
if kind then s=s:match("^([^/]*)")end
local bone=tonumber(id)
local j=joint(bone)
local part=if region~="" then partName(animal,region,bone,j)else nil
table.insert(r.frames,{region=if region~="" then region else nil,bone=bone,t=tonumber(t),
joint=j or(if(" "..s):find(" 23,",1,true)then 23 else nil),severity=tonumber(severity),
projectile=projectile or(key~=nil and F.projectile(tonumber(key),false)),
part=part,pose=if s~="" then s else nil,caption=caption,equipped=kind=="e"})
end
end
local now=r.frames[1]
if now then
r.pose=now.pose r.part=now.part r.caption=now.caption r.equipped=now.equipped
r.severity=now.severity r.bone=now.bone r.joint=now.joint r.region=now.region
r.projectile=now.projectile
end
return r
end

local neutral={
{0,0,0},{0,.17,-.028},{0,.38,-.033},{0,.55,-.02},{0,.695,.02},
{.197,.49,0},{.27,.205,-.03},{.352,-.058,.044},{-.197,.49,0},{-.27,.205,-.03},{-.352,-.058,.044},
{.102,-.037,0},{.131,-.464,.03},{.164,-.872,-.018},{.196,-.94,.137},
{-.102,-.037,0},{-.131,-.464,.03},{-.164,-.872,-.018},{-.196,-.94,.137}
}
local function decode(pose,animal)
local p={}
if type(pose)=="string" and#pose<600 then
for i,x,y,z in pose:gmatch("(%d+),(%-?%d+),(%-?%d+),(%-?%d+)")do
local j=tonumber(i)
local a=v(tonumber(x)/1000,tonumber(y)/1000,tonumber(z)/1000)
if j>=1 and j<=28 and len(a)<9 then p[j]=a end
end
end
for _,j in ipairs({22,27})do
if p[j]and math.abs(len(p[j])-1)>.01 then p[j]=nil end
end
if not valid(p,animal)then return if animal then nil else neutral,animal and p[27]end
local axis=if p[6]and p[9]then diff(p[6],p[9])elseif p[12]and p[16]then diff(p[12],p[16])else nil
if animal then axis=diff(p[3]or p[5],p[1])end
if axis then
local a=math.atan2(axis[3],axis[1])
local c,s=math.cos(a),math.sin(a)
for _,r in pairs(p)do r[1],r[3]=c*r[1]+s*r[3],-s*r[1]+c*r[3]end
end
return p
end
local sides={"Left","Right"}
local worldX,worldZ=v(1,0,0),v(0,0,1)
local stance={}
local function viewKind(name,kind)
return if name=="Manatee" then "Manatee" else stance[name]or kind
end
for group,list in pairs({
fowl="Turkey TurkeyHen Chicken Peafowl Dodo",
wader="Crane Heron Egret Flamingo Ibis Spoonbill Stork Gallinule Killdeer Sanderling Sandpiper",
water="Swan Goose Duck Pelican Anhinga Cormorant Loon",
})do
for bird in list:gmatch("%S+")do stance[bird]=group end
end
local function wildlife(p,name,kind,scaled,shell,link,actual,variant)
local pelvis=p[1]
local amphibian=kind=="frog"
local reptile=kind=="reptile"
local iguana=name=="Iguana"
local croc=reptile and name~="Iguana" and name~="Monitor"
local shellback=kind=="shell"
local turtle=name=="Turtle"
local horse,goat=name=="Horse",name=="Goat"
local sheep,boar=name=="Sheep",name=="Pig" or name=="Boar"
local bear,rabbit=name=="Bear",name=="Rabbit"
local ape=name=="Chimpanzee"
local primate=ape or name=="Macaque" or name=="Monkey"
local hoof=name=="Cattle" or name=="Deer" or horse or goat or sheep or boar
local dog=name=="Dog" or name=="Coyote" or name=="Fox"
local cat=name=="Cat" or name=="Bobcat" or name=="Tiger" or name=="Panther"
local rodent=name=="Mouse" or name=="Rat" or name=="Muskrat" or name=="Nutria"
local otter=name=="Otter"
local masked=name=="Raccoon" or name=="Skunk"
local small=name=="Squirrel" or name=="Armadillo" or rodent or rabbit or masked or otter or name=="Opossum"
local wing=kind=="wing"
local standing=stance[name]
local wader=standing=="wader"
local water=standing=="water"
local hen=name=="Chicken"
local height=if wader or name=="Swan" then .739 elseif hen then .631 elseif water then .419 else .555
local bat=name=="Bat"
local fish=kind=="fish"
local whale=name=="Whale"
local manatee=name=="Manatee"
local shark=name=="Shark"
local aqua=fish or kind=="fin" or kind=="ray"
local walking=kind=="mammal" or shellback or amphibian or reptile
local function dot(a,b)return a[1]*b[1]+a[2]*b[2]+a[3]*b[3]end
local function mix(a,b,k)return shift(a,diff(b,a),k)end
local function perpendicular(a,b)return shift(a,b,-dot(a,b))end
local center=unit(diff(p[5],pelvis))
local forward=if not actual or kind=="bell" then worldX else center
local function pair(i,j)
if p[i]and p[j]and len(diff(p[i],p[j]))>.027*scaled then return unit(diff(p[i],p[j]))end
end
local flank=pair(6,9)or pair(12,16)
local vertical=v(0,1,0)
if actual and walking then
local spine=p[3]or p[2]
local base=if p[6]and p[9]then mid(p[6],p[9])else nil
local hip=if p[12]and p[16]then mid(p[12],p[16])else pelvis
local body=spine and unit(diff(spine,pelvis))
local axis=base and unit(diff(base,hip))
if axis and dot(axis,center)>.5 then
forward=if body and dot(body,axis)>.7 then unit(mix(axis,body,.26))else axis
elseif body and dot(body,center)>.74 then forward=body end
if shellback and dot(forward,center)<.95 then forward=unit(mix(forward,center,.68))end
end
local up=perpendicular(vertical,forward)
if len(up)<.05 then up=perpendicular(worldX,forward)end
if flank and math.abs(dot(flank,forward))<.75 then
local normal=unit(cross(forward,flank))
local down=v(0,0,0)
if walking then
for _,i in ipairs({6,9,12,16})do
if p[i]and p[i+2]then down=shift(down,diff(p[i+2],p[i]),1/scaled)end
end
end
if(if math.abs(dot(normal,down))>.11 then dot(normal,down)>0 else dot(normal,up)<0)then normal=shift(normal,normal,-2)end
up=normal
end
up=unit(up)
local left=unit(cross(up,forward))
if flank and dot(left,flank)<0 then left=shift(left,left,-2)end
if standing and actual then
forward=unit(shift(forward,up,-height/math.sqrt(1-height*height)))
up=unit(perpendicular(up,forward))
end
local function at(ref,f,h,w)
return shift(shift(shift(ref,forward,f*scaled),up,h*scaled),left,(w or 0)*scaled)
end
local function pos(f,h,w)return at(pelvis,f,h,w)end
local function measured(i,ref,r)
if not actual or not p[i]then return ref end
local d=len(diff(p[i],ref))/scaled
if d<=r then return p[i]end
return mix(ref,p[i],r*r/(d*d))
end
local function stroke(a,b,g)link(a,b,g,2)end
local function path(g,t,k,loop)
for i=2,#t do link(t[i-1],t[i],g,k)end
if loop then link(t[#t],t[1],g,k)end
end
local function fan(center,outline,g)
local prev
for _,point in ipairs(outline)do
link(center,point,g,1)
if prev then
stroke(prev,point,g)
link(mix(center,prev,.58),mix(center,point,.58),g,0)
end
prev=point
end
end
local function tube(rows,g,n,locked)
local previous,wide=nil,left
for i,r in ipairs(rows)do
local prev,next=(rows[i-1]or r)[1],(rows[i+1]or r)[1]
local axis=if locked then forward else unit(diff(next,prev))
if len(axis)<.5 then axis=forward end
wide=perpendicular(wide,axis)
if len(wide)<.12 then wide=perpendicular(if math.abs(dot(axis,up))<.85 then up else forward,axis)end
wide=unit(wide)
local normal=if locked then up else unit(cross(axis,wide))
local ring={}
for j=1,n do
local a=2*math.pi*(j-1)/n
local point=shift(shift(r[1],wide,scaled*r[2]*math.cos(a)),normal,scaled*(r[3]or r[2])*math.sin(a))
ring[j]=point
if previous then link(previous[j],point,r[4]or g,1)end
end
path(r[4]or g,ring,0,true)
previous=ring
end
end
local function limb(a,b,g,r,t,n)
shell(a,b,g,{{0,r,r},{.42,r*.82+t*.18,r*.78+t*.22},{1,t,t}},n or 5,up)
end
local function oval(a,g,f,h,w,n)
tube({{at(a,-f,0),w*.22,h*.22},{at(a,-f*.58,0),w*.84,h*.84},
{a,w,h},{at(a,f*.58,0),w*.84,h*.84},{at(a,f,0),w*.22,h*.22}},g,n or 6,true)
end
local function eye(a,r,s)
local ring={}
for k=1,8 do
local t=math.pi*k/4
ring[k]=at(a,r*math.cos(t),r*.86*math.sin(t),r*s*.23*math.sin(t))
end
path("Head",ring,2,true)
stroke(at(a,-r*.23,0),at(a,r*.23,0),"Head")
end
local high=if name=="Deer" or horse then .44 elseif primate then .52 elseif rabbit or goat then .33
elseif name=="Tiger" or name=="Panther" then .126
elseif dog or cat or sheep then .24 elseif standing then height elseif wing then .13 elseif hoof then .08
elseif amphibian then .064 elseif shellback then .036 elseif kind=="bell" then 1 else .01
local skull=if actual and kind~="bell" then p[5]else pos(if kind=="bell" then 0 else math.sqrt(1-high*high),high)
local function head(x,y,z)return at(skull,x,y,z)end
if shellback then
local box=variant:find("box",1,true)
local soft=variant:find("softshell",1,true)
local tall=if box then .396 elseif soft then .17 elseif turtle then .269 else .39
local wide=if turtle then .396 else .369
local rim=-.055
local function surface(u,z)
local d=math.max(0,1-u*u-z*z)
return pos(.318+.516*u,rim+tall*d^.62-.026*u*u,wide*z*(1-.09*u))
end
local function panel(poly,growth)
local u,z=0,0
for _,a in ipairs(poly)do u+=a[1]z+=a[2]end
u/=#poly z/=#poly
local outer,inner={},{}
for i,a in ipairs(poly)do
outer[i]=surface(a[1],a[2])
if growth then inner[i]=surface(u+(a[1]-u)*.66,z+(a[2]-z)*.66)end
end
path("Torso",outer,1,true)
if growth then path("Torso",inner,0,true)end
end
local edge,lip,belly={},{},{}
for i=1,24 do
local a=i*math.pi/12
local x,z=math.cos(a),math.sin(a)
local point=surface(x,z)
edge[i]=point
lip[i]=at(point,-.013*x,-.041,-.009*z)
belly[i]=pos(.32+.445*x,-.164+.02*x*x,.278*z)
local g=if x<-.47 then "Pelvis" else "Torso"
link(point,lip[i],g,1)
if i%2==0 then link(lip[i],belly[i],g,0)end
if not soft then
local b=a+math.pi/12
local other=surface(.948*x,.948*z)
link(point,other,g,0)
link(other,surface(.948*math.cos(b),.948*math.sin(b)),g,1)
end
end
path("Torso",edge,2,true)path("Torso",lip,1,true)path("Pelvis",belly,1,true)
for i=1,5 do
local x=(i-3)*.329
local w=.334-.031*math.abs(i-3)
panel({{x-.164,-w*.72},{x,-w},{x+.164,-w*.72},{x+.164,w*.72},{x,w},{x-.164,w*.72}},not soft)
local l=.27*math.sqrt(1-(x/.875)^2)
link(pos(.32+.48*x,-.164,-l),pos(.32+.48*x,-.164,l),"Torso",0)
end
for s=-1,1,2 do
for i=1,4 do
local a,b=(i+1)*math.pi/6,(i-1)*math.pi/6+math.pi/6
local x=(i-3)*.329
local function arc(t)return{-.938*math.cos(t),s*.938*math.sin(t)}end
panel({{x,s*(.334-.031*math.abs(i-3))},{x+.164,s*.218},
{x+.329,s*(.334-.031*math.abs(i-2))},arc(a),arc((a+b)*.5),arc(b)},not soft)
end
end
for s=-1,1,2 do
local t=s*.808
panel({{t,-.19},{t,.19},{s*.812,.46},{s*.94,0},{s*.812,-.46}},not soft)
end
local tail=if turtle then .325 else .222
tube({{pos(-.062,-.082),.052},{pos(-.154,-.112),.038},
{measured(21,pos(-tail,-.154,.025),.108),.007}},"Tail",6)
local neck=measured(4,mix(pos(.644,-.043),skull,.48),.121)
tube({{pos(.609,-.044),.124,.101},{at(neck,-.068,-.009),.114,.087},{neck,.086,.075},
{head(-.084,-.017),.076,.072},{head(-.038,.004),.082,.079},{head(.03,.008),.087,.074},
{head(.085,-.004),.064,.051},{head(.116,-.021),.033,.024},{head(.119,-.038),.012,.008}},"Head",9)
for i,side in ipairs(sides)do
local s=if i==1 then 1 else -1
eye(head(.048,.026,.073*s),.018,s)
path("Head",{head(.012,-.032,.076*s),head(.084,-.03,.058*s),head(.119,-.038)},2)
stroke(head(.095,.009,.035*s),head(.102,.006,.032*s),"Head")
for k=1,2 do
local hind=k==2
local g=side..(if hind then " leg" else " arm")
local j=if hind then 12+(i-1)*4 else 6+(i-1)*3
local step=(if hind then 1 else -1)*s*.045
local root=measured(j,pos(if hind then .055 else .587,-.073,.217*s),.114)
local knee=measured(j+1,pos(if hind then -.018 else .607,-.105,.36*s),.124)
local pad=measured(j+2,pos((if hind then -.055 else .767)+step,-.235,.392*s),.179)
local foot=at(pad,if hind then .022 else .054,-.05,s*.016)
local w=if turtle then .059 else .087
local endWidth=if hind then w*.99 else w*1.19
tube({{root,w,.081},{mid(root,knee),w*1.08,.085},{knee,w,.073},
{mid(knee,pad),endWidth*.91,if hind then w*.86 else .057},{pad,endWidth,.053},
{foot,endWidth*.84,.044}},g,7)
oval(foot,g,if hind then .083 else .079,.042,endWidth,6)
for n=-2,2 do
local t=n*endWidth*.35
local base=at(foot,.048,.018,s*t)
local tip=at(base,.061-.009*math.abs(n),-.05,s*t*.32)
stroke(base,tip,g)
link(tip,at(base,-.012,0,.011*s),g,1)
end
end
end
return
end
local function tail(rows)
local skin={}
for i,r in ipairs(rows)do
local next=rows[i+1]
table.insert(skin,r)
if next then
local center=mid(r[1],next[1])
local neighbors=mid((rows[i-1]or r)[1],(rows[i+2]or next)[1])
table.insert(skin,{shift(center,diff(center,neighbors),.125),(r[2]+next[2])*.5,((r[3]or r[2])+(next[3]or next[2]))*.5})
end
end
tube(skin,"Tail",6)
end
if not kind then
local function chain(g,...)
local last
for _,j in ipairs({...})do
if p[j]then
if last then limb(last,p[j],g,.034,.025)end
last=p[j]
end
end
end
chain("Torso",1,2,3,4,5)
chain("Tail",1,20,24,25,26,21)
for i,side in ipairs(sides)do
local j,k=6+(i-1)*3,12+(i-1)*4
chain(side.." arm",j,j+1,j+2)
chain(side.." leg",k,k+1,k+2,k+3)
end
return
end
if walking then
local cow=name=="Cattle"
local tiger=name=="Tiger"
local bigcat=tiger or name=="Panther"
local deer=name=="Deer"
local squirrel=name=="Squirrel"
local armored=name=="Armadillo"
local stout=dog and(variant:find("rottweiler",1,true)or variant:find("bull",1,true)or variant:find("boxer",1,true))
local toad=name=="Toad"
local depth=if cow then .279 elseif deer then .189 elseif toad then .289 elseif amphibian then .227 elseif croc then .151 elseif reptile then .121
elseif stout then .215 elseif small then .186 else .192
local width=if cow then .203 elseif deer then .124 elseif toad then .421 elseif amphibian then .351 elseif croc then .214 elseif reptile then .176
elseif small then .184 elseif stout then .169 else .143
local hip=if amphibian then .093 else 0
if bear then depth,width=.301,.244
elseif bigcat then depth,width=if tiger then .231 else .202,if tiger then .176 else .151
elseif boar or sheep then depth,width=.253,.207
elseif horse then depth,width=.236,.167
elseif primate then depth,width=.179,.166
elseif rabbit then depth,width=.235,.201
elseif otter then depth,width=.134,.126 end
local x=if deer or horse or primate then .594 elseif amphibian then .721 elseif small then .702 elseif reptile then .735 else .677
local shoulder=pos(x,0)
local curve=measured(2,pos(.238,.024),.129)
local midline=measured(3,pos(x*.75,.034),.157)
local rise=math.clamp(dot(diff(midline,pelvis),up)/scaled,-.085,.083)
local function trunk(a,b,w,h,g)
local k=math.clamp(a/x,0,1)
local arch=(if rabbit then .158 elseif bear then .075 elseif small and not otter then .078 else 0)*math.sin(k*math.pi)
if primate then arch+=.329*k end
local bend=if k<.5 then mix(pelvis,curve,k*2)else mix(curve,midline,(k-.5)*2)
local z=dot(diff(bend,pelvis),left)/scaled
return{pos(a,arch+b*depth+rise*k,z),width*w,depth*h,g}
end
if amphibian or reptile then
local frog=amphibian
tube({trunk(-.095,0,.46,.54,"Pelvis"),trunk(.026,0,.76,.78,"Pelvis"),trunk(.192,.02,1,.98),
trunk(.365,0,1.09,1.08),trunk(.554,0,1.03,1),trunk(.72,0,.88,.89),trunk(.815,.02,.73,.76)},"Torso",10,true)
if reptile then
for s=-1,if iguana then -1 else 1,2 do
local ridge={}
for k=if iguana then -4 else 0,if iguana then 14 else 12 do
local a=k/12
local row=trunk(.763*a,0,1,.77+.26*math.sin(math.pi*a))
local o=at(row[1],0,row[3],if iguana then 0 else s*.056)
table.insert(ridge,o)
local tip=at(o,if iguana then -.044 else -.021,if iguana then .069+.081*a else .022)
path("Torso",{o,tip,at(o,.028,-.006)},1)
end
path("Torso",ridge,1)
end
end
local size=if toad then .379 elseif frog then .331 elseif croc then .153 elseif iguana then .135 else .112
local length=if frog then .206 elseif name=="Caiman" then .31 elseif croc then .419 else .137
local y=if toad then .237 elseif frog then .194 elseif iguana then .137 else .097
local tip=if frog then .38 elseif name=="Alligator" then .659 elseif name=="Caiman" or iguana then .495 else .353
if iguana then
fan(head(.081,-.057),{head(.023,-.218),head(-.098,-.31),head(-.179,-.273),
head(-.269,-.124),head(-.221,-.068)},"Head")
end
tube({{pos(.685,0),width*.89,depth*.88},{head(-.158,0),size*.9,y*.91},
{head(-.05,0),size,y},{skull,size,y},{head(length*.32,-.012),size*.87,y*.78},
{head(length*.75,-.026),size*tip*1.23,y*.575},{head(length,-.019),size*tip,y*.48},
{head(length+.024,-.021),size*tip*.68,y*.21}},"Head",10)
for s=-1,1,2 do
local o=head(.008,y*.78,s*size*.7)
local r=if toad then .052 elseif frog then .072 elseif croc then .035 else .024
oval(o,"Head",r*1.26,r,r)
eye(at(o,r*.52,r*.15,s*r*.79),r*.562,s)
path("Head",{head(-.039,-.036,s*size*.98),head(length*.35,-.04,s*size*.83),
head(length*.86,-.041,s*size*tip*1.15),head(length+.022,-.034,s*size*tip*.62)},2)
if iguana then
oval(head(-.066,-.018,s*.123),"Head",.054,.062,.021)
elseif croc then
local nostril=head(length-.018,.023,s*size*tip*.58)
path("Head",{head(-.149,.065,.079*s),at(o,-.019,.034),at(o,.038,.029),
head(.137,.049,.051*s),head(length*.72,.024,.04*s),nostril,at(nostril,.006,.016),at(nostril,.036,-.014)},2)
stroke(head(length+.022,-.034),head(length+.022,-.034,s*size*tip*.62),"Head")
end
end
else
local tuck=if bear or boar or rabbit or sheep then .997 elseif cow or armored then .88 else .72
if primate then shoulder=pos(x,.316)end
tube({trunk(-.158,-.22,.45,.49,"Pelvis"),trunk(-.113,-.225,.85,.832,"Pelvis"),
trunk(.013,-.141,1,.97,"Pelvis"),trunk(.14,-.091,.9,.876),trunk(.235,-.025,.85,tuck),
trunk(.367,-.167,.959,.912),trunk(.492,-.242,1.05,1.049),trunk(x-.052,-.217,1.017,1.12),
trunk(x+.057,-.186,.85,.97),trunk(x+.112,-.12,.62,.64)},"Torso",10,true)
local n=measured(4,mix(shoulder,skull,.459),.154)
local neckWidth=if stout or cow then .154 elseif deer then .085 elseif small then .101 else .126
local hw=if stout then .14 elseif deer then .083 elseif armored then .089 elseif squirrel then .122 else .118
local snout=if armored then .239 elseif stout then .171 elseif dog then .205 elseif hoof then .235 else .137
local dip=if hoof then -.121 elseif armored then -.098 elseif squirrel then -.036 else -.06
local endw=if armored then .013 elseif stout then .081 elseif deer then .042 else .054
if horse then
hw,snout,dip,neckWidth=.099,.205,-.242,.132
for i=0,8 do
local a=mix(at(shoulder,-.096,.17),head(-.066,.084),i/8)
path("Head",{a,at(a,-.054,.024),at(a,-.057,-.092,.068)},2)
end
elseif rabbit then hw,snout,dip=.16,.143,-.082
elseif boar then
hw,snout,dip,endw,neckWidth=.162,.198,-.082,.066,.194
oval(head(.202,-.072),"Head",.027,.061,.069)
elseif bear then hw,snout,dip,endw,neckWidth=.159,.184,-.061,.081,.203
elseif cow then hw,snout,dip,endw,neckWidth=.132,.233,-.157,.087,.172
elseif bigcat then
hw,snout,dip,endw,neckWidth=if tiger then .154 else .132,.133,-.068,.078,if tiger then .168 else .137
elseif primate then hw,snout,dip,endw=.159,.136,-.063,.082
elseif rodent then hw,snout,endw=.121,.185,.021
elseif goat or sheep then hw,snout,dip=.112,.141,-.123 end
tube({{pos(x-.135,.012),width*.86,depth*.91},{at(shoulder,-.012,.044),neckWidth*1.17,neckWidth*1.2},
{n,neckWidth,neckWidth*1.136},{mix(n,skull,.621),hw*.94,hw},{head(-.05,.013),hw,hw},
{head(.014,.012),hw*1.01,hw*1.064},{head(snout*.364,dip*.207),hw*.834,hw*.814},
{head(snout*.572,dip*.54),endw*1.164,hw*.514},{head(snout*.919,dip),endw,hw*.437},
{head(snout,dip+.004),endw*.832,hw*.287}},"Head",9)
if not armored then oval(head(snout*.966,dip+.027),"Head",.026,.027,endw*.795)end
for s=-1,1,2 do
eye(head(hw*.428,hw*.326,s*hw*.883),if squirrel then .022 else .016,s)
if cat then
for n=-1,1 do link(head(.103,-.029,.052*s),head(.151,n*.044,.181*s),"Head",1)end
end
path("Head",{head(.021,-hw*.53,s*hw*.803),head(.099,dip-.013,s*endw*1.11),
head(snout,dip-.009,s*endw*.804)},2)
local ear=head(-.048,hw*.766,s*hw*.692)
if rabbit then
local midEar=at(ear,-.117,.178,.032*s)
tube({{ear,.029,.039},{midEar,.046,.071},{at(ear,-.218,.337,.068*s),.034,.045},
{at(ear,-.231,.367,.067*s),.01,.008}},"Head",7)
stroke(ear,at(midEar,-.076,.131,s*.044),"Head")
continue
elseif bigcat then
local o=at(ear,-.012,.009,s*.011)
local rim={}
for i=0,8 do
local t=i*math.pi/8
table.insert(rim,at(o,.055*math.cos(t),.071*math.sin(t),s*.024*math.sin(t)))
end
fan(at(o,-.014,-.023,s*.034),rim,"Head")
if tiger then
fan(head(-.027,-.121,s*.168),{head(-.09,.051,s*.11),head(.028,.003,s*.144),head(.066,-.079,s*.088)},"Head")
end
continue
elseif squirrel then
oval(at(ear,-.012,.012,.009*s),"Head",.041,.067,.032)
continue
elseif bear or primate or rodent then
oval(at(ear,-.027,if primate then -.097 else .008,.032*s),"Head",.072,.073,.036)
continue
elseif goat then
local base=head(-.034,.073,.063*s)
local curve=at(base,-.056,.132,.025*s)
limb(base,curve,"Head",.036,.023)
limb(curve,at(base,-.163,.205,.036*s),"Head",.023,.006)
fan(head(.034,-.269,.02*s),{head(.001,-.093),head(.064,-.141),head(.114,-.138)},"Head")
elseif name=="Boar" then
limb(head(.125,-.132,.064*s),head(.161,-.034,.094*s),"Head",.023,.003)
end
local flap=stout or variant:find("retriever",1,true)or variant:find("hound",1,true)
local tip=if flap then at(ear,.005,-.102,s*.078)
elseif hoof then at(ear,-.099,.076,s*.134)else at(ear,-.058,if armored then .06 else .124,s*.058)
fan(tip,{at(ear,-.063,-.037),at(ear,-.035,.02,s*.029),at(ear,.027,.011,s*.029),at(ear,.05,-.037),at(ear,-.063,-.037)},"Head")
end
if armored then
for k=1,9 do
local a=.142+.036*k
local top={}
for j=0,8 do
local b=math.pi*j/8
table.insert(top,pos(a,.067+depth*.986*math.sin(b),width*math.cos(b)))
end
path("Torso",top,1)
end
end
end
if croc then
local rows={{pelvis,.165,.132}}
local last=0
local joints={20,24,25,26,21}
for i,t in ipairs({.096,.29,.536,.812,1})do
local j=joints[i]
local pt=measured(j,pos(-1.56*t,-.135*t,.296*math.sin(4.04*t)*t),.34)
local a=rows[i]
local w,h=.163*(1-t)^1.4+.004,.123*(1-t)^.6+.009
rows[i+1]={pt,w,h}
local n=math.ceil(19*(t-last))
last=t
for k=1,n do
local u=(k-.5)/n
local y=a[3]+(h-a[3])*u
for s=-1,if i<4 then 1 else -1,2 do
local b=if i<4 then s*.41*(a[2]+(w-a[2])*u)else 0
local crest=at(mix(a[1],pt,u),-.016,y*1.166,b)
path("Tail",{at(mix(a[1],pt,(k-1)/n),0,y*.81,b),crest,at(mix(a[1],pt,k/n),0,y*.83,b)},2)
end
end
end
tail(rows)
elseif bear or ape or rabbit or name=="Bobcat" then
if bear then oval(pos(-.147,.016),"Tail",.043,.043,.052)
elseif not ape then oval(pos(-.167,.023),"Tail",.081,.075,.069)end
elseif not amphibian then
local base=measured(20,pos(-.106,.04),.149)
local a,b,c,d,r,h
if rodent or name=="Opossum" or otter then
a,b,c,d=pos(-.316,-.124),pos(-.591,-.258,.088),pos(-.869,-.29,.175),pos(-1.191,-.266,.088)
r,h=if otter then .118 else .034,if otter then .075 else .021
elseif bigcat then
a,b,c,d=pos(-.317,-.066),pos(-.484,-.374,.04),pos(-.692,-.564,.097),pos(-.923,-.456,.162)
r,h=.062,if tiger then .049 else .038
elseif masked or name=="Fox" or name=="Coyote" or primate then
local lift=if name=="Skunk" then .65 elseif primate then -.63 else -.35
a,b,c,d=pos(-.29,lift*.23),pos(-.51,lift*.62),pos(-.692,lift),pos(-.91,lift*.94)
r,h=.055,if cat or primate then .033 else .109
elseif horse then
a,b,c,d=pos(-.176,.055),pos(-.232,-.232),pos(-.275,-.546),pos(-.4,-.794)
r,h=.047,.067
elseif goat or sheep or boar then
a,b,c,d=pos(-.14,.073),pos(-.216,.071),pos(-.262,.126),pos(-.259,.192)
r,h=.037,.027
elseif squirrel then
a,b,c,d=pos(-.301,.179),pos(-.314,.512),pos(-.031,.691),pos(.418,.515)
r,h=.071,.144
elseif reptile then
a,b,c,d=pos(-.42,-.019,.042),pos(-.86,-.053,.193),pos(-1.32,-.088,.21),pos(-1.67,-.095,-.123)
r,h=.119,.061
elseif cat then
a,b,c,d=pos(-.254,.124),pos(-.297,.419),pos(-.238,.636),pos(-.333,.777)
r,h=.037,.031
elseif cow then
a,b,c,d=pos(-.172,-.078),pos(-.194,-.334),pos(-.216,-.53),pos(-.246,-.716)
r,h=.024,.016
elseif deer then
a,b,c,d=pos(-.155,.035),pos(-.214,-.008),pos(-.263,-.05),pos(-.269,-.108)
r,h=.046,.056
elseif armored then
a,b,c,d=pos(-.247,-.128),pos(-.414,-.209),pos(-.614,-.244),pos(-.861,-.247,.116)
r,h=.084,.052
else
a,b,c,d=pos(-.234,.079),pos(-.37,.175),pos(-.406,.332),pos(-.325,.464)
r,h=.042,.036
end
local tip=measured(21,d,if dog then 1.3 else .52)
local function follow(i,ref,t)
local point=ref
if actual and p[21]and not p[i]then
point=mix(base,tip,t)
if dog then point=at(point,-.077*math.sin(t*math.pi),.021*math.sin(t*math.pi))end
end
return measured(i,point,.51)
end
if squirrel or cat or name=="Dog" then
local keys={pelvis,base,follow(24,a,.25),follow(25,b,.51),follow(26,c,.76),tip}
local sizes=if squirrel then{r,r,.092,h,.157,.014}else{r,r,h,h*.89,h*.82,h*.66}
local rows={{pelvis,r}}
for k=1,5 do
local l,r=keys[k],keys[k+1]
local u=shift(l,diff(r,keys[k-1]or l),1/6)
local v=shift(r,diff(l,keys[k+2]or r),1/6)
for i=1,3 do
local t=i/3
local x,y,z=mix(l,u,t),mix(u,v,t),mix(v,r,t)
local w=if squirrel and k==5 then t*t else t
table.insert(rows,{mix(mix(x,y,t),mix(y,z,t),t),sizes[k]*(1-w)+sizes[k+1]*w})
end
end
if cat then
local axis=unit(diff(tip,rows[#rows-1][1]))
table.insert(rows,{shift(tip,axis,h*.48*scaled),h*.18})
end
tube(rows,"Tail",6)
else
tail({{pelvis,r},{base,r},{follow(24,a,.25),.5*(r+h)},{follow(25,b,.51),h},
{follow(26,c,.76),if cow then .028 else h*.61},{tip,.008}})
end
end
for i,side in ipairs(sides)do
local s=if i==1 then 1 else -1
for k=1,2 do
local hind=k==2
local g=side..(if hind then " leg" else " arm")
local j=if hind then 12+(i-1)*4 else 6+(i-1)*3
local root=measured(j,pos(if hind then hip else x,-.054,s*width*.732),.275)
local reach=if deer then .942 elseif cow then .769 elseif small then .37 else .678
local w=if cow then .071 elseif deer then .044 elseif small then .043 else .056
if horse then reach,w=.911,.059
elseif goat or sheep then reach,w=.623,.046
elseif boar then reach,w=.492,.065
elseif bear then reach,w=.64,.107
elseif bigcat then reach,w=.617,if tiger then .081 else .068
elseif primate then
reach,w=.56,.068
if not hind then root=measured(j,pos(x,.259,s*.149),.27)end
elseif rabbit then reach,w=.368,if hind then .082 else .041
elseif otter then reach,w=.238,.044 end
local knee,ankle,pad
local step=s*(if hind then -.047 elseif small then -.028 else -.052)
if amphibian then
if hind then
knee,ankle,pad=pos(.45,-.108,s*.41),pos(-.09,-.22,s*.474),pos(.082,-.317,s*.51)
else
knee,ankle,pad=pos(.553,-.178,s*.424),pos(.769,-.299,s*.488),pos(.875,-.319,s*.509)
end
w=if hind then .104 else .054
elseif reptile then
local z=if hind then .051 else .699
local d=if hind then 1 else -1
knee=pos(z+.094*d,-.034,s*.254)
ankle=pos(z-.111*d+step,-.183,s*.31)
pad=at(ankle,-.049*d,-.018,s*.037)
w=if croc then(if hind then .074 else .052)elseif hind then .056 else .041
else
local z=if hind then hip else x
local spread=s*(width*.812+.018)
knee=pos(z+(if hind then .143 else -.103),-.473*reach,spread)
ankle=pos(z+(if hind then -.086 else -.015)+step,-(if hind then .721 else .894)*reach,spread)
pad=pos(z+(if hind then -.087 else .016)+step,-reach,spread)
end
if bear or cow or bigcat then
local span=s*width*.874
if hind then
knee=pos(if bigcat then .153 else .074,-.485*reach,span)
ankle=pos((if bear then -.039 else -.077)+step,-(if bear then .842 else .674)*reach,span)
pad=pos((if bear then .026 elseif cow then -.043 else .004)+step,-reach,span)
else
knee=pos(x-.065,-.51*reach,span)
ankle=pos(x+step,-.862*reach,span)
pad=pos(x+.015+step,-reach,span)
end
elseif rabbit and hind then
knee,ankle,pad=pos(.282,-.193,s*.156),pos(-.058,-.311,s*.165),pos(.132,-.364,s*.165)
elseif primate and not hind then
knee,ankle,pad=pos(.542,-.131,s*.202),pos(.803+step,-.426,s*.194),pos(.801+step,-.558,s*.194)
end
knee=measured(j+1,knee,.37)
ankle=measured(j+2,ankle,.42)
pad=if hind then measured(j+3,pad,.43)elseif actual and p[j+2]then at(ankle,.024,-.058)else pad
local thigh=if hind then w*1.92 else w*1.49
if amphibian then thigh=w*1.14 elseif bear then thigh=w*1.54 end
tube({{root,thigh},{mix(root,knee,.354),thigh*1.026,thigh*1.186},{mix(root,knee,.782),thigh*.708},
{knee,w},{mix(knee,ankle,.376),w*.972},{mix(knee,ankle,.829),w*.572},
{ankle,w*.618},{pad,w*.554}},g,6)
if croc then
local toes={}
for n=-2,if hind then 1 else 2 do
local f=n+(if hind then .5 else 0)
local toe=at(pad,.147-.035*math.abs(f),-.034,s*(.049*f+.04))
table.insert(toes,toe)
stroke(pad,toe,g)
end
if hind then path(g,toes,1)end
elseif amphibian or reptile then
local foot=at(pad,.059,-.022,s*.025)
limb(pad,foot,g,.039,.041,4)
for n=-2,2 do
local toe=at(foot,(if amphibian then .138 else .084)-.023*math.abs(n),.009,n*.044*s)
local joint=at(mid(foot,toe),0,.016)
path(g,{foot,joint,toe},1)
link(at(foot,.016,0,s*.009*n),toe,g,0)
end
elseif bear or bigcat then
local foot=at(pad,.035,-.01)
oval(foot,g,.092,.049,if bear then .086 else .072,6)
for n=-2,2 do
local toe=at(foot,.101-.007*n*n,-.02,n*.031)
path(g,{at(foot,.035,.032,n*.028),toe,at(foot,.028,-.041,n*.029)},1)
if bear then stroke(toe,at(toe,.022,-.018),g)end
end
elseif hoof then
tube({{at(pad,-.017,-.029),.025,.036},{at(pad,.012,-.033),.041,.048},
{at(pad,.063,-.046),.039,.031},{at(pad,.086,-.059),.026,.018}},g,6,true)
stroke(at(pad,.048,-.024),at(pad,.086,-.068),g)
else
local foot=at(pad,.041,-.004)
oval(foot,g,.071,.039,.053,5)
for n=-1,1 do
local claw=at(foot,.083-.012*math.abs(n),-.019,n*.023)
path(g,{at(foot,.031,.032,n*.024),claw,at(foot,.029,-.036,n*.025)},1)
end
end
end
end
return
end
if kind=="bell" then
local last
for _,profile in ipairs({{.022,.111},{.162,.092},{.307,.046},{.411,-.045},{.458,-.176},{.435,-.244},{.369,-.206}})do
local row={}
for k=1,24 do
local t=k*math.pi/12
local a=profile[1]
row[k]=head(a*math.cos(t),profile[2]+.017*math.sin(8*t)*a/.46,a*math.sin(t))
if last then link(last[k],row[k],"Head",k%2)end
end
path("Head",row,1,true)
last=row
end
for j=1,16 do
local t=j*math.pi/8
local r=if j%4==0 then .113 else .389
local prev=head(r*math.cos(t),-.195,r*math.sin(t))
local strand={{prev,.045}}
for k=1,14 do
local d=k/14
local off=.066*d*math.sin(8*d+t)
local next=head(r*(1-d*.32)*math.cos(t)+off,-.195-d*(if j%4==0 then .874 else .576+.093*math.sin(j)),
r*(1-d*.26)*math.sin(t)+.071*d*math.cos(6*d-t))
if j%4==0 then
if k%2==0 then table.insert(strand,{next,.036*(1.08-d)})end
else link(prev,next,"Torso",1)end
prev=next
end
if j%4==0 then tube(strand,"Torso",5)end
end
return
end
if kind=="long" then
local snake=name=="Snake"
local r=if snake then .041 else .074
local bend=if snake then .34 else .19
tail({{pelvis,r},{measured(20,pos(-.236,-.012,bend*.763),.299),r*.884},
{measured(24,pos(-.561,-.016,bend),.566),r*.704},{measured(25,pos(-.882,-.018,bend*.377),.67),r*.572},
{measured(26,pos(-1.165,-.016,-bend*.246),.753),r*.362},{measured(21,pos(-1.491,-.018,-bend*.351),.94),.006}})
local rows={{pelvis,r}}
local back=measured(2,pos(.301,-.013,-bend),.379)
local chest=measured(3,pos(.624,-.01,-bend*.717),.38)
local neck=measured(4,head(-.131,-.022,-.068),.173)
for i=1,17 do
local t=i/17
local a,b,c=mix(pelvis,back,t),mix(back,chest,t),mix(chest,neck,t)
local o=mix(mix(a,b,t),mix(b,c,t),t)
table.insert(rows,{o,r*(1-.271*t),r*.856})
end
tube(rows,"Torso",8)
tube({{neck,r*.718},{head(-.071,-.005),r*.986,r*.825},{head(-.018,.004),r*1.261,r},
{skull,r*1.101,r*.919},{head(.056,-.006),r*.879,r*.648},{head(.095,-.007),r*.493,r*.362}},"Head",8)
for s=-1,1,2 do
eye(head(.028,r*.47,s*r*.844),r*.221,s)
path("Head",{head(-.021,-r*.388,s*r*1.063),head(.065,-r*.433,s*r*.779),head(.092,-r*.31,s*r*.381)},1)
end
if snake then
local tip=head(.193,-.018)
stroke(head(.093,-.017),tip,"Head")
for s=-1,1,2 do stroke(tip,at(tip,.043,0,s*.014),"Head")end
end
return
end
if standing then
local turkey=name=="Turkey"
local pea=name=="Peafowl"
local dodo=name=="Dodo"
local pink=name=="Flamingo"
local pouch=name=="Pelican"
local spoon=name=="Spoonbill"
local smallBird=name=="Killdeer" or name=="Sanderling" or name=="Sandpiper"
local diver=name=="Anhinga" or name=="Cormorant"
local coot=name=="Gallinule"
local broad=turkey or dodo
local size=if broad then .355 elseif hen or coot then .30 elseif smallBird then .232 elseif wader then .155
elseif diver then .17 elseif name=="Duck" or name=="Loon" then .254 elseif water then .215 else .267
local r=if dodo then .154 elseif coot or smallBird then .118 elseif hen or water then .104 elseif wader then .064 else .089
local base=pos(.542,.061)
tube({{pos(-.268,.114),.065,.052,"Pelvis"},{pos(-.128,.071),size*.66,size*.59,"Pelvis"},
{pelvis,size*.91,size*.874,"Pelvis"},{measured(2,pos(.21,-.015),.111),size,size},
{measured(3,pos(.403,.004),.117),size*.97,size*.99},
{pos(.547,.016),size*.793,size*.881},{pos(.655,.084),size*.41,size*.456}},"Torso",10,true)
local neck=measured(4,head(-.136,-.109),.103)
local t=if hen or dodo then .154 elseif smallBird or coot then .104 elseif wader then .037
elseif diver or name=="Swan" then .054 elseif water or turkey then .082 else .068
local bend=at(mid(neck,base),if smallBird or coot then .029 elseif wader then -.125 elseif name=="Swan" then -.069 else .018,.014)
tube({{base,size*.549},{pos(.608,.146),t*1.19},{bend,t},
{at(mix(bend,neck,.53),if wader then -.032 else 0,0),t*.89},
{neck,t*.803},{head(-r*.6,-r*.48),r*.792},{skull,r*.908}},"Torso",8)
oval(skull,"Head",r*1.18,r,r,8)
local bill=if pouch then .54 elseif pink or name=="Killdeer" or coot or turkey then .176
elseif name=="Ibis" or name=="Stork" then .388 elseif spoon then .434
elseif wader or diver then .314 elseif water or dodo then .276 else .202
local dip=if pink then -.164 elseif name=="Ibis" then -.181 elseif pouch or dodo then -.108 else -.041
local endw=if spoon then .087 elseif pink or name=="Duck" then .042 else .004
tube({{head(r*.79,-.011),r*.61,r*.49},{head(bill*.61,dip*.208),.032,if pouch then .091 elseif pink or dodo then .063 else .029},
{head(bill*.855,dip*.59),endw*1.16,if spoon then .037 elseif dodo then .051 else .026},
{head(bill,dip),endw*.63,.009}},"Head",7,true)
if hen then
path("Head",{head(-.09,.066),head(-.099,.146),head(-.052,.128),head(-.036,.186),
head(.006,.143),head(.051,.179),head(.096,.068)},2,true)
oval(head(.072,-.126),"Head",.026,.059,.029,4)
elseif turkey or name=="TurkeyHen" then
tube({{head(.028,-.058),.021},{head(.013,-.123),.038},{head(-.025,-.172),.027},
{head(-.04,-.207),.043},{head(-.074,-.254),.016}},"Head",6)
if turkey then
tube({{head(.064,.054),.019},{head(.117,.03),.024},{head(.132,-.016,.03),.015},
{head(.121,-.076,.041),.007}},"Head",5)
for i=-1,1 do
path("Torso",{pos(.591,-.066,i*.016),pos(.641,-.18,i*.021),pos(.621+i*.018,-.344,i*.012)},2)
end
end
elseif pea then
for k=-2,2 do
local endpt=head(-.099+k*.037,.225-.007*k*k)
stroke(head(-.028,.071),endpt,"Head")
stroke(endpt,at(endpt,-.022,.015),"Head")
end
end
local endpt=measured(21,if hen then pos(-.541,.431)elseif turkey or pea then pos(-.464,1.116)
elseif dodo then pos(-.373,.226)elseif standing=="fowl" or diver then pos(-.787,-.037)else pos(-.394,.133),.192)
if turkey or pea then
local baseTail=pos(-.132,.079)
local function vane(k,t)
local a=k*.146
local endrow=at(mix(baseTail,endpt,math.cos(a)),.145*math.sin(a),0,math.sin(a))
return at(mix(baseTail,endrow,t),-.142*math.sin(math.pi*t),-.081*(1-math.cos(a))*t)
end
for n=-9,9 do
local edge=vane(n,1)
local low,high=vane(n-.5,.977),vane(n+.5,.977)
local shaft={baseTail}
for _,k in ipairs({.388,.616,.814,.91})do table.insert(shaft,vane(n,k))end
table.insert(shaft,edge)
path("Tail",shaft,if n%2==0 then 2 else 1)
path("Tail",{low,edge,high},2)
path("Tail",{vane(n-.5,.814),low},1)
for _,t in ipairs({.388,.616,.814,.91})do
link(vane(n-.5,t),vane(n+.5,t),"Tail",if t==.91 then 2 else 1)
end
if pea then
path("Tail",{vane(n-.256,.754),vane(n,.794),vane(n+.256,.754),vane(n,.674)},2,true)
end
end
end
for i,side in ipairs(sides)do
local s=if i==1 then 1 else -1
local arm,leg=side.." arm",side.." leg"
eye(head(.041,.023,s*r*.885),r*.182,s)
path("Head",{head(.08,-.031,s*r*.45),head(bill*.65,dip*.238,s*.033),head(bill,dip)},2)
if turkey then
path("Head",{head(-.084,.055),head(0,.095),head(.073,.061),head(.122,.027),head(bill,dip)},2)
path("Head",{head(.059,-.066),head(.031,-.128),head(.004,-.216),head(-.071,-.263)},2)
path("Torso",{head(-.08,-.21),pos(.68,.108,s*.055),pos(.642,-.049,s*.136),pos(.51,-.213,s*.172)},2)
end
if not turkey and not pea then
local feathers={}
for k=0,7 do
table.insert(feathers,at(endpt,.0012*k*k,(if hen then -.004 else .001)*k*k,s*.022*k))
end
fan(pos(.038,.036,s*.045),feathers,"Tail")
end
local j,k=6+(i-1)*3,12+(i-1)*4
local root=measured(j,pos(.502,size*.479,s*.634*size),.119)
local elbow=measured(j+1,pos(.243,size*.56,s*size*.874),.105)
local wrist=measured(j+2,pos(.358,-.051,s*size),.104)
local tips={}
for f=0,10 do
local u=f/10
local edge=pos(.353-(if turkey then .693 else .59)*u,-size*(.728*math.sin(3.46*u)+(if turkey then u*.9 else 0)),s*size*(1.102-u*u*.709))
table.insert(tips,edge)
if f>0 then
local notch=mix(wrist,mid(tips[f],edge),.965)
path(arm,{tips[f],notch,edge},2)
link(wrist,edge,arm,1)
end
end
path(arm,{tips[1],wrist,root,elbow,tips[11]},2)
local line={}
for n=1,11 do
local cover=mix(wrist,tips[n],.56)
table.insert(line,cover)
if n%2==1 then link(mix(root,elbow,n/11),cover,arm,1)end
end
path(arm,line,1)
local h=if coot or smallBird then .493 elseif wader then 1 elseif water then .418
elseif turkey or dodo then .626 else .671
local z=s*size*.5
local hip=measured(k,pos(.184,-.044,z),.125)
local tucked=pink and i==1
local ankle=measured(k+1,pos(if tucked then .016 else .086-s*.068,-h*(if tucked then .366 else .625),z),.185)
local foot=measured(k+2,pos(if tucked then .486 else .207-s*.135,if tucked then -.16 else -h,z),.194)
local scale=if broad then .032 elseif wader and not coot then .017 else .023
tube({{hip,size*.36},{pos(.276,-h*.303,z),size*.246},{mix(hip,ankle,.84),scale},
{ankle,scale*1.17},{mix(ankle,foot,.242),scale*.752},{foot,scale*.833}},leg,6)
local toes={}
for f=-1,1 do
local toe=at(foot,(if smallBird then .127 elseif coot then .263 else .209)-.094*math.abs(f),-.026,f*.131)
table.insert(toes,toe)
if not water then
local knuckle=at(mid(foot,toe),0,.009)
path(leg,{foot,knuckle,toe,at(toe,.024,-.011)},2)
path(leg,{foot,at(knuckle,0,-.016),toe},1)
end
end
if water then fan(foot,toes,leg)
else
path(leg,{foot,at(foot,-.061,.003),at(foot,-.107,-.028)},2)
if turkey or hen then stroke(mix(foot,ankle,.283),at(foot,-.083,.104),leg)end
end
end
return
end
if wing then
local owl=name=="Owl"
local falcon=name=="Falcon"
local parrot=name=="Cockatoo" or name=="Parrot" or name=="Parakeet"
local eagle=name=="Eagle" or name=="Hawk" or name=="Caracara" or name=="Osprey"
local raptor=eagle or owl or name=="Vulture"
local fork=name=="Frigatebird" or name=="Tern"
local ocean=fork or name=="Gull" or name=="Gannet"
local crest=name=="Cockatoo" or name=="Cardinal" or name=="Jay"
local corvid=name=="Crow" or name=="Jay"
local seed=name=="Finch" or name=="Sparrow" or name=="Cardinal" or name=="Chickadee"
local hook=parrot or raptor or falcon
local w=if bat then .131 elseif owl or parrot or seed then .251 elseif ocean then .148 else .202
local r=if owl then .25 elseif seed or parrot then .181 elseif ocean or name=="Vulture" then .109 else .142
local bill=if bat then .153 elseif name=="Woodpecker" or ocean then .365 elseif corvid then .31
elseif hook or name=="Mockingbird" then .287 else .246
local neck=measured(4,head(-.217,-.052),.163)
tube({{pos(-.118,0),.051,.036,"Pelvis"},{pelvis,.096,.071,"Pelvis"},{pos(.205,-.016),w*.833,w*.807},
{measured(2,pos(.381,-.024),.138),w,w*1.101},{measured(3,pos(.568,.01),.147),w*.937,w},
{pos(.701,.031),w*.786,w*.797},{neck,.094,.113}},"Torso",10)
local dip=if hook then -.145 else -.046
local reach=if parrot then .064 elseif hook then .037 else 0
tube({{neck,.096,.119},{head(-r*.73,-.019),r*.827,r},{skull,r,r},
{head(r*.67,-.014),r*.76,r*.782},{head(r*.92,-.022),r*.498,r*.431},
{head(bill*.865+reach,-.028),if hook then .049 else .026,if hook then .062 else .023},
{head(bill,dip),if bat then .038 else .005,.009}},"Head",8)
local tail=if bat then .197 elseif owl then .334 elseif seed or name=="Pigeon" then .453
elseif name=="Mockingbird" or name=="Parakeet" or name=="Jay" then 1.064
elseif fork then .568 elseif falcon or raptor then .717 else .794
local tip=measured(21,pos(-tail,-.04),.408)
local span=if bat then 1 elseif owl then .92 elseif eagle or ocean then 1.32 elseif raptor then 1.158
elseif seed then .686 elseif parrot or name=="Robin" then .779 else .907
for i,side in ipairs(sides)do
local s=if i==1 then 1 else -1
local arm,leg=side.." arm",side.." leg"
if owl then
local brow=head(.107,.066,s*.18)
eye(brow,.083,s)
fan(head(-.088,.137,s*.104),{head(-.12,.315,s*.196),head(.015,.184,s*.17),brow},"Head")
else eye(head(.049,.036,s*r*.852),if raptor then .043 else .032,s)end
if crest then
local h=if name=="Cockatoo" then .347 else .271
fan(head(.094,.084,s*.075),{head(-.048,h*.923,s*.05),head(-.154,h,s*.063),
head(-.226,h*.866,s*.036),head(-.146,.119,s*.08)},"Head")
end
if bat then
local ear=head(-.036,.035,.12*s)
fan(ear,{at(ear,-.093,.041,s*.024),at(ear,-.112,.169,s*.038),at(ear,-.064,.226,s*.044),
at(ear,.011,.212,s*.037),at(ear,.052,.09,s*.028),at(ear,.032,-.013)},"Head")
else
path("Head",{head(.106,-.048,s*.062),head(.851*bill+reach,-.056,s*.024),head(bill,dip)},2)
for k=0,4 do
local a=pos(.078,.012,s*k*.018)
local b=at(tip,(if fork then -.025 elseif raptor then .012 else .007)*k*k,.013*k,s*(if raptor or fork then .083 else .054)*k)
local q=at(b,.041,0,s*.054)
path("Tail",{a,b,q,a},1)
link(mix(a,b,.595),mix(a,q,.595),"Tail",0)
end
end
local j,k=6+(i-1)*3,12+(i-1)*4
local root=measured(j,pos(.646,.047,s*.132),.26)
local elbow=measured(j+1,pos(.327,.156,s*.479*span),.41)
local wrist=measured(j+2,pos(if ocean then .882 else .691,.214,s*.993*span),.614)
local backsweep=if ocean or falcon then .902 elseif raptor then .126 else .401
local outer=at(wrist,-backsweep,if owl or parrot then .226 else -.117,s*1.066*span)
tube({{root,.073},{elbow,.055},{wrist,.043},{mid(wrist,outer),.024},{outer,.004}},arm,6)
local heel=measured(k+1,pos(.034,-.132,s*.122),.288)
local foot=measured(k+2,pos(-.14,-.109,s*.157),.274)
limb(measured(k,pos(.213,-.068,s*.082),.193),heel,leg,.033,.021)
limb(heel,foot,leg,.021,.014)
for f=-1,1 do
local toe=at(foot,-.097,-.021,f*.04)
stroke(foot,toe,leg)
if raptor or falcon then path(leg,{toe,at(toe,.025,-.051),at(toe,.059,-.046)},2)end
end
if bat then
fan(tip,{foot,pelvis},"Tail")
local prev=foot
for n=0,4 do
local t=n/4
local out=at(mix(pos(-.042,-.061,s*.527),outer,t),-.419*math.sin(t*math.pi),-.103*math.sin(t*math.pi))
local peak=at(mid(prev,out),.092,.027)
path(arm,{prev,peak,out},1)
local hinge=at(mix(wrist,out,.459),-.038,.056)
path(arm,{wrist,hinge,out},2)
link(hinge,peak,arm,0)link(wrist,peak,arm,0)
prev=out
end
fan(root,{foot,elbow,wrist},arm)
stroke(wrist,at(wrist,.137,.031,.09*s),arm)
else
local slots=raptor and not owl
local last,prev
for n=0,16 do
local t=n/16
local base=if n<4 then mix(root,elbow,n/4)elseif n<8 then mix(elbow,wrist,(n-4)/4)else mix(wrist,outer,(n-8)/9)
local x=math.sin(math.pi*t)
local f=if slots then .77 elseif ocean or falcon then .034 elseif owl then .612 else .414
local lead=if slots then .031*math.sin(n*1.76)else 0
local out=at(mix(pos(.041,-.077,s*.157),outer,t),-f*x,-.058*x,s*span*x*(.32+lead))
local u=if slots and n>9 then .027 else .048
local edge=at(out,.025,-.003,s*span*u)
local rib=at(mix(base,edge,.514),-.039,.056)
local peak=at(mid(out,edge),-.038,0,s*(if slots and n>9 then .109 else .027))
path(arm,{base,out,peak,edge,rib,base},1)
if last then
local tuck=if slots and n>9 then .28 elseif n>8 then .093 else .032
path(arm,{prev,mix(mid(prev,out),base,tuck),out},2)
link(last,rib,arm,1)
end
last,prev=rib,edge
end
end
end
return
end
if kind=="insect" or(kind=="crab" and name~="Crab")then
local fly,spider,claws=name=="Fly",name=="Tarantula",name=="Crawfish"
if kind=="crab" then
local rings={}
for i=0,6 do
local t=i/6
rings[i+1]={pos(-.91+.98*t,-.17*(1-t)^2),.124+.092*t,.079+.083*t}
end
tube(rings,"Tail",8)
tube({{pelvis,.214,.163,"Pelvis"},{pos(.26,.017),.251,.192},{pos(.65,.011),.267,.208},
{skull,.126,.116},{head(.17,-.03),.013,.021}},"Torso",10)
else
oval(pelvis,"Pelvis",.492,.299,.337,9)
oval(pos(.653,0),"Torso",.366,.237,.278,8)
if fly then oval(skull,"Head",.201,.222,.311,8)end
end
for i,side in ipairs(sides)do
local s=if i==1 then 1 else -1
local arm,leg=side.." arm",side.." leg"
if fly then
oval(head(.053,.046,s*.19),"Head",.165,.179,.149)
fan(pos(.752,.182,.17*s),{pos(.26,.35,.847*s),pos(-.295,.446,1.16*s),
pos(-.523,.415,1.11*s),pos(-.564,.389,.898*s),pos(-.235,.337,.529*s),pos(.352,.264,.327*s)},arm)
limb(head(.12,-.127),head(.234,-.301),"Head",.052,.027)
elseif spider then
eye(head(-.077,.137,s*.087),.041,s)
limb(head(-.048,-.079,s*.091),head(.04,-.227,s*.052),"Head",.073,.011)
tube({{head(-.113,-.064,s*.166),.054},{head(.171,-.081,s*.243),.049},
{head(.253,-.211,s*.213),.032}},"Head",5)
else
local base=pos(-.887,-.159)
fan(base,{at(base,-.166,0,s*.266),at(base,-.313,-.034,s*.294),at(base,-.38,-.06,s*.161),
at(base,-.322,-.089,s*.079),at(base,-.367,-.108)},"Tail")
oval(head(0,.092,s*.108),"Head",.052,.053,.047)
local reach=if claws then .843 else 1.811
tube({{head(.011,.024,s*.088),.032},{head(.21,.112,s*.167),.022},
{head(reach*.62,.221,s*.42),.015},{head(reach,.179,s*.791),.003}},"Head",5)
if claws then
local hand=head(.163,-.055,s*.555)
tube({{pos(.695,-.095,.177*s),.071},{head(-.207,-.123,s*.603),.053},
{hand,.129,.084},{at(hand,.17,0),.089,.059}},arm,7)
for k=-1,1,2 do
limb(at(hand,.151,0,k*.061),at(hand,.423,0,k*.127),arm,.06,.011)
end
end
end
local n=if fly then 3 elseif name=="Lobster" then 5 else 4
local r=if spider then .063 elseif fly then .023 else .039
local span=if spider then 1.4 elseif fly then .89 else .709
for k=1,n do
local t=(2*k-n-1)/(n-1)
local g=if not fly and t>0 and not claws then arm else leg
local x=if kind=="crab" then .454 else .633
local reach=span*(1-.38*t*t)
tube({{pos(x+.225*t,-.07,s*.168),r},{pos(x+.43*t,-.037,s*reach*.53),r*.868},
{pos(x+.64*t,span*.174,s*reach*.714),r},{pos(x+span*t,-.225,s*reach),r*.56},
{pos(x+span*1.155*t,-.422,s*(reach+.133)),.007}},g,5)
end
end
return
end
if kind=="crab" then
tube({{pos(-.063,0),.413,.076,"Pelvis"},{pelvis,.588,.127,"Pelvis"},{pos(.233,.023),.739,.181},
{pos(.551,.027),.817,.203},{pos(.762,.036),.751,.176},{pos(.893,.043),.607,.138},
{skull,.419,.078}},"Torso",12,true)
for i,side in ipairs(sides)do
local s=if i==1 then 1 else -1
local arm,leg=side.." arm",side.." leg"
local j=6+(i-1)*3
local a=measured(j,pos(.622,0,s*.541),.343)
local b=measured(j+1,pos(.844,.021,s*1.078),.444)
local claw=measured(j+2,pos(1.223,.107,s*.921),.433)
local r=if i==1 then .208 else .177
limb(a,b,arm,.154,.114,6)
tube({{b,.119},{mix(b,claw,.566),r,r*1.231},{claw,r,r*1.167},
{at(claw,.091,0,-s*.071),r*.763,r*.91}},arm,8)
for k=-1,1,2 do
local toe=at(claw,.276,k*.16,-s*.187)
tube({{at(claw,.046,.089*k),.084},{toe,.06},{at(toe,.135,-k*.112,-s*.136),.007}},arm,6)
end
local dot=head(-.012,.117,s*.317)
limb(head(-.089,.044,s*.311),dot,"Head",.038,.041)
oval(dot,"Head",.081,.071,.071)
eye(at(dot,.067,.012,s*.028),.032,s)
for k=1,4 do
local a=(k-2.5)*.211
local root=pos(.313+a,-.016,s*.521)
local tip=pos(.315+2.337*a,.132,s*1.211)
tube({{root,.079},{mix(root,tip,.41),.105,.079},{tip,.059},{at(tip,a*.421,-.146,s*.253),.043},
{at(tip,a*.678,-.464,s*.418),.008}},leg,5)
end
end
return
end
if kind=="ray" then
local manta=name=="Ray"
tube({{pelvis,.079,.055,"Pelvis"},{pos(.178,.017),.234,.083},{pos(.449,.032),.368,.142},
{pos(.682,.039),.354,.148},{head(-.123,.022),.262,.109,"Head"},{skull,.139,.059,"Head"}},"Torso",10,true)
tail({{pelvis,.047},{measured(20,pos(-.235,0),.146),.029},{measured(24,pos(-.757,-.088,.102),.372),.016},
{measured(25,pos(-1.153,-.124,.196),.412),.009},{measured(21,pos(-1.548,-.091,.466),.683),.003}})
for i,side in ipairs(sides)do
local s=if i==1 then 1 else -1
local g=side.." arm"
local j=6+(i-1)*3
local tip=measured(j+2,pos(if manta then .321 else .466,.203,s*(if manta then 1.409 else .945)),.514)
local prev
for k=0,10 do
local t=k/10
local a=if manta then .062 else -.104
local x=if k==10 then .041 else(1-t)^.694
local o=at(mix(pos(.483,0,s*.158),tip,t),a*math.sin(t*math.pi),-.161*math.sin(t*math.pi))
local row={}
for n=1,8 do
local q=n*math.pi/4
row[n]=at(o,.487*x*math.cos(q),.085*x*math.sin(q))
if prev then link(prev[n],row[n],g,1)end
end
path(g,row,0,true)prev=row
end
if manta then
tube({{head(-.126,.026,s*.207),.102,.064},{head(.041,-.02,s*.234),.064,.051},
{head(.238,-.078,s*.181),.027,.019}},"Head",6)
end
eye(head(-.144,.11,.177*s),.024,s)
end
return
end
if aqua then
local bill=name=="Sailfish" or name=="Swordfish"
local long=bill or name=="Gar" or name=="Barracuda" or name=="Pickeral" or name=="Mackerel"
local disk=name=="Bluegill" or name=="Spadefish" or name=="Sunfish" or name=="Permit" or name=="Damselfish"
local tuna=name=="Tuna" or name=="Jack"
local lion,mahi,snake=name=="Lionfish",name=="Dolphinfish",name=="Frankenfish"
local dolphin=name=="Dolphin"
local giant=whale or manatee
local hammer=variant:find("hammerhead",1,true)
local h=if disk then .336 elseif manatee then .282 elseif giant then .253 elseif long then .112 elseif tuna then .224 elseif shark then .186
elseif name=="Grouper" then .264 elseif name=="Herring" then .134 else .167
local w=if disk then .077 elseif giant then .227 elseif shark then .15 elseif dolphin then .133
elseif long then .078 elseif name=="Catfish" then .133 else .111
if lion then h,w=.271,.149 elseif snake then h,w=.143,.138 elseif mahi then h,w=.205,.081 end
local caudal=if giant then -.486 elseif shark or dolphin or snake then -.593 else -.358
local root=measured(21,pos(caudal,0,.023),.328)
local depth=if giant then .041 elseif dolphin then .033 elseif shark then .048 else h*.287
local snout=if bill then .588 elseif name=="Gar" then .342 elseif dolphin then .226 elseif shark then .186
elseif name=="Barracuda" then .186 else .136
local jaw=if manatee then .655 elseif giant or shark then .759 elseif dolphin then .369 elseif long then .431 else .591
if lion then jaw,snout=.793,.161 elseif snake then jaw,snout,depth=.554,.204,.081
elseif mahi then jaw,snout=.851,.124 end
local neck=measured(4,pos(.838,0),.15)
local brow=if mahi then .074 else 0
tube({{root,if fish or shark then .026 else .082,depth,"Tail"},
{measured(20,mix(root,pelvis,.49),.179),w*.416,h*.372,"Tail"},
{pelvis,w*.552,h*.613,"Pelvis"},{pos(.146,.017),w*.736,h*.821,"Pelvis"},
{measured(2,pos(.312,.018),.139),w*.896,h*.964},{pos(.5,.011),w,h},
{measured(3,pos(.672,0),.139),w*1.017,h*.996},{neck,w*.916,h*(if whale then .963 else .852)},
{head(-.076,.004),w*.884,h*(if whale then .921 else .729),"Head"},
{at(skull,0,brow*.42),w*(if hammer then 1.274 else jaw),h*jaw,"Head"},
{head(snout*.42,-.011+brow*.55),w*jaw*.863,h*jaw*.817+brow*.427,"Head"},
{head(snout*.881,-.022),w*jaw*.631,h*jaw*.399,"Head"},
{head(snout,-.019),if bill then .004 else w*jaw*.341,if bill then .004 else h*jaw*.214,"Head"}},"Torso",12)
for i,side in ipairs(sides)do
local s=if i==1 then 1 else -1
local g=side.." arm"
local j=6+(i-1)*3
local fin=measured(j,pos(.691,-h*.223,s*w*.85),.19)
local endpt=measured(j+2,at(fin,if fish then -.313 else -.396,-.127,s*(if fish then .139 else .362)),.276)
if manatee then
local pad=measured(j+2,at(fin,-.098,-.292,s*.206),.19)
tube({{fin,.079,.071},{mid(fin,pad),.094,.054},{pad,.105,.04},
{at(pad,-.071,-.059),.079,.028},{at(pad,-.082,-.078),.021,.014}},g,8)
oval(head(.102,-.043,s*.062),"Head",.092,.099,.076)
eye(head(.158,.034,s*.061),.013,s)
for k=1,4 do
local o=head(.149,-.033*k,s*.101)
link(o,at(o,.046,-.017,s*.03),"Head",1)
end
elseif lion then
local fanRays={}
for k=0,12 do
local t=k*math.pi/18
local tip=at(fin,-.54*math.cos(t),-.445*math.sin(t)+.041,s*(.311+.209*math.sin(t)))
table.insert(fanRays,mix(fin,tip,.8))
stroke(fin,tip,g)
end
fan(fin,fanRays,g)
local eye=head(-.061,h*.254,s*w*.829)
path("Head",{eye,at(eye,-.028,.176),at(eye,-.039,.237)},2)
else
fan(fin,{at(fin,.063,0),at(mid(fin,endpt),.063,-.025,s*.052),endpt,at(mid(fin,endpt),-.103,.031),
at(fin,-.186,-.031,-s*.016)},g)
end
if hammer then
local tip=head(.031,0,s*.389)
tube({{skull,.092,.093},{mid(tip,skull),.067,.062},{tip,.116,.059}},"Head",7)
eye(at(tip,.042,.039,s*.051),.021,s)
else eye(head(-.061,h*.254,s*w*.829),if fish then .024 else .015,s)end
path("Head",{head(-.091,-.036,s*w*.838),head(.042,-.044,s*w*jaw*.907),head(snout*.93,-.023,s*w*jaw*.39)},2)
if name=="Catfish" then
for n=1,3 do
local o=head(.096,-.01*n,s*.031)
path("Head",{o,at(o,-.083,-.031,s*n*.072),at(o,-.295,-.066,s*n*.109)},1)
end
end
if shark or fish then
local o=pos(.253,-.743*h,s*w*.403)
fan(o,{at(o,.127,0),at(o,-.164,-.137,s*.122),at(o,-.091,-.014)},side.." leg")
for j=1,if shark then 5 else 1 do
local a=.819-.024*j
path("Head",{pos(a,h*.427,s*w*.862),pos(a-.021,0,s*w*.992),pos(a,-h*.532,s*w*.843)},1)
end
end
local axis=if shark or fish then up else left
local amount=if shark and i==1 then .404 elseif giant or tuna or mahi then .322 else .247
local function tip(a,b)return shift(at(root,a,0),axis,s*b*amount*scaled)end
if manatee then
if i==1 then
tube({{root,.084,.043},{at(root,-.114,.004),.207,.052},{at(root,-.226,.009),.239,.049},
{at(root,-.328,.021),.215,.036},{at(root,-.409,.034),.125,.018},{at(root,-.433,.04),.024,.006}},"Tail",12,true)
end
elseif snake or lion then
local rays={}
for k=0,7 do
local t=k*.157
table.insert(rays,tip(-.249*math.cos(t),math.sin(t)*(if lion then 1 else .667)))
end
table.insert(rays,tip(0,.269))
fan(root,rays,"Tail")
elseif mahi then
fan(root,{tip(.007,.101),tip(-.032,.297),tip(-.297,1),tip(-.207,.475),tip(-.105,0)},"Tail")
else
local d=if shark and i==1 then -.426 elseif tuna then -.284 else -.196
fan(root,{tip(-.073,.524),tip(d,1),tip(d*.816,.556),tip(if tuna then -.061 else -.114,0)},"Tail")
end
end
if lion then
for k=0,12 do
local t=k/12
local a=pos(.059+.748*t,h*(.62+.103*t))
local peak=at(a,-.21+.242*t,.155+.27*math.sin(t*2.7))
path("Torso",{a,peak,at(a,.038,0)},2)
end
elseif snake or mahi then
for s=-1,1,2 do
local last
for k=0,19 do
local t=k/19
local x=caudal+.056+t*((if s<0 then .237 elseif snake then .675 else .856)-caudal)
local bottom=if snake then .417 else .211
local rib=bottom+(.799-bottom)*math.clamp((x-caudal)/(.304-caudal),0,1)
local a=pos(x,s*h*rib)
local rise=math.sin(t*math.pi)^.57
local b=at(a,-.067*rise,s*rise*(if mahi and s>0 then .166+t^5*.241 else .093))
if last then stroke(last,b,"Torso")end
link(at(a,0,-s*.038),b,"Torso",1)
last=b
end
end
elseif not manatee then
local sail=name=="Sailfish"
local top=if sail then .365 elseif shark or whale then .254 elseif tuna then .191 else .126
local fin={}
for n=0,10 do
local t=n/10
local peak=if sail then 1-(2*t-1)^4 elseif fish and not tuna then math.sin(math.pi*t)^.65 else 1-math.abs(2*t-1)
local x=if sail then t*.744 else .146+.457*t-peak*(if fish then .074 else .157)
local a=pos(x,h*(.696+.288*t)+top*peak)
table.insert(fin,a)
end
fan(pos(.378,h*.836),fin,"Torso")
if shark or tuna or bill then
for i=1,if shark then 1 else 6 do
local o=pos(.043-i*.039,h*(.697-.037*i))
fan(o,{at(o,-.044,0),at(o,-.063,if shark then .07 else .03),at(o,.015,0)},"Torso")
end
end
end
end
end
local function construct(pose,animal,region,tag)
local p,bearing=decode(pose,animal)
local name=species(animal)
local kind=rigs[name]
local actual=p~=nil and p~=neutral
if not p then
if not kind then return end
local high=if name=="Deer" then .472 elseif name=="Cattle" then .1
elseif kind=="wing" then .28 elseif kind=="mammal" then .197 else .008
p={v(0,0,0),v(.31,.025,if kind=="long" then -.25 else 0),v(.63,0,0),v(.79,high*.66,0),if kind=="bell" then v(0,1,0)else v(1,high,0)}
end
local nodes,edges={},{}
local function node(a)
if not a.id then nodes[#nodes+1]=a a.id=#nodes end
return a.id
end
local q={}
for i,a in pairs(p)do q[i]=v(a[1],a[2],a[3])end
p=q
local function link(a,b,group,grade)
if a and b then
local l,r=node(a),node(b)
edges[#edges+1]={l,r,group and group==region,grade or 1}
end
end
local shoulder=if p[6]and p[9]then mid(p[6],p[9])else p[3]or mid(p[1],p[5])
local up=unit(diff(shoulder,p[1]))
local side=if p[6]and p[9]then unit(diff(p[6],p[9]))else worldX
local front=unit(cross(side,up))
local width=if p[6]and p[9]then len(diff(p[6],p[9]))else 0
local size=if animal then len(diff(p[5],p[1]))else math.clamp(width/.394,.74,1.35)
local function shell(a,b,group,profile,n,reference)
if not a or not b then return end
local axis=diff(b,a)
if len(axis)<.002 then return end
local axisY=unit(axis)
local axisX=cross(axisY,reference or front)
if len(axisX)<.1 then axisX=cross(axisY,if math.abs(axisY[1])<.8 then worldX else worldZ)end
axisX=unit(axisX)
local axisZ=cross(axisX,axisY)
local prev
for _,s in ipairs(profile)do
local row={}
local center=shift(shift(a,axis,s[1]),axisZ,(s[4]or 0)*size)
for i=1,n do
local angle=2*math.pi*(i-1)/n
local t=shift(shift(center,axisX,s[2]*size*math.cos(angle)),axisZ,s[3]*size*math.sin(angle))
row[i]=t
if prev then link(prev[i],t,group,1)end
if i>1 then link(row[i-1],t,group,0)end
end
link(row[n],row[1],group,0)
prev=row
end
end
local point=actual and region and((not animal and p[28])or p[joint(tag)]or(extra[tag]and p[23]))
local function result()
local source=bearing or p[22]
local estimate
if animal and region and not point and source then
estimate=between(p,tag)
if not estimate then
local count=0
local sum=v(0,0,0)
for _,e in ipairs(edges)do
if e[3]then
count+=1
sum=shift(sum,mid(nodes[e[1]],nodes[e[2]]),1)
end
end
if count>0 then estimate=shift(v(0,0,0),sum,1/count)end
end
end
if point then
local radius=size*(if animal then .17 else .125)
for _,edge in ipairs(edges)do
if edge[3]then
local a,b=nodes[edge[1]],nodes[edge[2]]
edge[3]=len(diff(a,point))<=radius or len(diff(b,point))<=radius
end
end
end
local partial=actual and kind and(not p[2]or not p[3]or(kind=="mammal" or kind=="reptile" or kind=="frog"
or kind=="wing" or kind=="shell")and not(p[6]and p[8]and p[9]and p[11]and p[12]and p[14]and p[16]and p[18]))
local anchor=point or estimate
return{nodes=nodes,edges=edges,hit=if anchor then node(anchor)else nil,actual=actual,partial=partial,
source=if anchor then source else nil,kind=viewKind(name,kind),estimated=estimate~=nil}
end
if animal then
wildlife(p,name,kind,size,shell,link,actual,if type(animal)=="string" then animal:lower()else "")
return result()
end
local function bone(a,b,g)
link(a,b,g,2)
end
local neck=p[4]or mid(shoulder,p[5])
local pelvis=p[1]
local spine=pelvis
for i=2,4 do
if p[i]then bone(spine,p[i],"Torso")spine=p[i]end
end
bone(spine,p[5],"Head")
bone(shoulder,neck,"Torso")
bone(shoulder,p[3],"Torso")
bone(p[12],p[16],"Pelvis")
do
shell(pelvis,shoulder,"Torso",{{.06,.127,.094},{.29,.118,.091},{.5,.15,.11},{.73,.176,.119,.01},{.94,.192,.093},{1.10,.069,.065}},10)
shell(pelvis,shoulder,"Pelvis",{{-.19,.08,.063},{-.07,.137,.095},{.08,.13,.097}},8)
local vertical=unit(diff(p[5],neck))
local facing=unit(cross(side,vertical))
local cap=shift(p[5],vertical,.112*size)
shell(neck,cap,"Head",{{.15,.043,.054,.03},{.32,.077,.095,.02},{.58,.087,.108},{.8,.079,.098},{.98,.036,.042}},10)
shell(shoulder,neck,"Head",{{0,.069,.061},{1,.052,.057}},8)
local function facePoint(x,y,z)
return shift(shift(shift(p[5],side,x*size),vertical,y*size),facing,z*size)
end
local chin=facePoint(0,-.084,.085)
for s=-1,1,2 do
local last
for i=0,8 do
local a=i*math.pi/4
local point=facePoint(s*(.036+.023*math.cos(a)),.013+.017*math.sin(a),.107-.009*math.cos(a))
link(last,point,"Head",1)last=point
end
local jaw=facePoint(.059*s,-.062,.046)
link(jaw,chin,"Head",2)link(jaw,facePoint(.071*s,-.006,.008),"Head",1)
link(shift(shoulder,front,.071*size),if s==1 then p[6]else p[9],"Torso",2)
end
for i=1,6 do
local t=.44+i*.075
local origin=shift(pelvis,diff(shoulder,pelvis),t)
for s=-1,1,2 do
local last=shift(origin,front,-.086*size)
for k=1,5 do
local angle=k*math.pi/5
local r=shift(shift(shift(origin,side,s*(.112+.024*math.sin(i*.48))*size*math.sin(angle)),front,-.09*size*math.cos(angle)),up,-.025*size*math.sin(angle))
link(last,r,"Torso",0)last=r
end
end
end
end
for n,limb in ipairs(sides)do
local a,b=6+(n-1)*3,12+(n-1)*4
local arm=limb.." arm"
local leg=limb.." leg"
bone(shoulder,p[a],arm)
bone(p[a],p[a+1],arm)bone(p[a+1],p[a+2],arm)
bone(pelvis,p[b],"Pelvis")
bone(p[b],p[b+1],leg)bone(p[b+1],p[b+2],leg)bone(p[b+2],p[b+3],leg)
shell(p[a],p[a+1],arm,{{-.05,.038,.045},{.25,.051,.054},{.96,.031,.03}},6)
shell(p[a+1],p[a+2],arm,{{0,.032,.031},{.29,.041,.04},{1,.022,.022}},6)
shell(p[b],p[b+1],leg,{{-.07,.056,.07},{.24,.079,.081},{.66,.058,.065},{1,.044,.049}},6)
shell(p[b+1],p[b+2],leg,{{0,.045,.042},{.29,.054,.06,-.01},{.72,.033,.04},{1,.027,.03}},6)
shell(p[b+2],p[b+3],leg,{{0,.032,.04},{.61,.047,.031},{1.18,.045,.023}},6,up)
local wrist=p[a+2]
local palm=unit(diff(wrist,p[a+1]))
local knuckles=shift(wrist,palm,.088*size)
local spread=unit(cross(palm,front))
shell(wrist,knuckles,arm,{{0,.019,.022},{.46,.031,.028},{1,.039,.016}},6)
for k=1,4 do
local root=shift(knuckles,spread,(k-2.5)*.017*size)
local tip=shift(root,palm,(.084-.009*math.abs(k-2))*size)
link(root,shift(tip,spread,(k-2.5)*.006*size),arm,1)
end
link(mid(wrist,knuckles),shift(knuckles,spread,(if n==1 then -.06 else .06)*size),arm,1)
end
return result()
end
local cache
local cool={{.10,.235,.274},{.16,.32,.365},{.22,.43,.484},{.32,.54,.59},{.43,.66,.71},{.58,.78,.81},{.74,.91,.94}}
local warm={{.43,.30,.11},{.65,.44,.14},{.83,.56,.18},{1,.69,.20},{1,.78,.24},{1,.86,.4},{1,.94,.69}}
local hot={{.39,.105,.12},{.58,.16,.15},{.78,.19,.17},{.93,.24,.22},{1,.33,.29},{1,.46,.42},{1,.70,.58}}
local canvas={.036,.069,.092}
local grid={.068,.126,.158}
local bracket={.22,.42,.46}
local function clip(a,b,u,v,x,y,r,t)
if a>=x and a<=r and b>=y and b<=t and u>=x and u<=r and v>=y and v<=t then return a,b,u,v end
local dx,dy=u-a,v-b
local lo,hi=0,1
if dx==0 then if a<x or a>r then return end
else
local l,h=(x-a)/dx,(r-a)/dx
lo,hi=math.max(lo,math.min(l,h)),math.min(hi,math.max(l,h))
end
if dy==0 then if b<y or b>t then return end
else
local l,h=(y-b)/dy,(t-b)/dy
lo,hi=math.max(lo,math.min(l,h)),math.min(hi,math.max(l,h))
end
if hi>=lo then return a+lo*dx,b+lo*dy,a+hi*dx,b+hi*dy end
end
local function elevation(kind)
return if kind=="wing" or kind=="ray" or kind=="crab" or kind=="insect" then .68
elseif kind=="shell" or kind=="frog" or kind=="Manatee" then .36
elseif kind=="long" or kind=="reptile" then .39 else .148
end
function F.openAngle(record,animal)
local name=species(animal)
local kind=viewKind(name,rigs[name])
local preferred=if name=="Turkey" or name=="Peafowl" then .72 elseif kind=="shell" or kind=="Manatee" or kind=="reptile" then -.72 elseif kind=="wing" then -.26 else .38
if not record or not record.region or not record.pose then return preferred end
local p,relative=decode(record.pose,animal)
local d=relative or(p and p[22])
if not d then return preferred end
local tilt=elevation(kind)
local rise=math.sqrt(1-tilt*tilt)
local function depth(a)
return math.abs(rise*(d[3]*math.cos(a)-d[1]*math.sin(a))+tilt*d[2])
end
if depth(preferred)<.72 then return preferred end
local best,score=preferred,math.huge
for i=-9,9 do
local a=i*.1
local cost=depth(a)^2+.24*(math.abs(a)-math.abs(preferred))^2
if cost<score then best,score=a,cost end
end
return best
end
local function project(model,cx,cy,w,h,yaw,zoom)
local c,s=math.cos(yaw),math.sin(yaw)
local tilt=elevation(model.kind)
local rise=math.sqrt(1-tilt*tilt)
local low,high,left,right,near,far=math.huge,-math.huge,math.huge,-math.huge,-math.huge,math.huge
for _,a in ipairs(model.nodes)do
local z=a[3]*c-a[1]*s
a.u=a[1]*c+a[3]*s
a.v=-rise*a[2]+tilt*z
a.d=rise*z+tilt*a[2]
low,high=math.min(low,a.v),math.max(high,a.v)
left,right=math.min(left,a.u),math.max(right,a.u)
far,near=math.min(far,a.d),math.max(near,a.d)
end
local focus=if model.hit then model.nodes[model.hit]else nil
local src=model.source
local du,dv,projection
if src and focus then
du=src[1]*c+src[3]*s
dv=-rise*src[2]+tilt*(src[3]*c-src[1]*s)
projection=math.sqrt(du*du+dv*dv)
local d=.20*math.max(right-left,high-low)/math.max(.12,projection)
local u,b=focus.u+du*d,focus.v+dv*d
left,right=math.min(left,u),math.max(right,u)
low,high=math.min(low,b),math.max(high,b)
end
local scale=math.min((w-32)/math.max(.001,right-left),(h-32)/math.max(.001,high-low))*zoom
local mx,my=(left+right)*.5,(low+high)*.5
if focus and zoom>1 then
local t=math.min(1,(zoom-1)*1.25)
mx+=(focus.u-mx)*t my+=(focus.v-my)*t
end
for _,a in ipairs(model.nodes)do
a.u=cx+(a.u-mx)*scale a.v=cy+(a.v-my)*scale
end
local span=math.max(.001,near-far)
local bands=model.bands
if not bands then
bands={}
for i=1,14 do bands[i]={}end
model.bands=bands
end
for _,b in ipairs(bands)do table.clear(b)end
local x,y=cx-w*.5,cy-h*.5
for _,e in ipairs(model.edges)do
local a,b=model.nodes[e[1]],model.nodes[e[2]]
local depth=((a.d+b.d)*.5-far)/span
local i=math.clamp(math.floor(depth*6)+e[4],1,7)+(if e[3]then 7 else 0)
e[5],e[6],e[7],e[8]=clip(a.u,a.v,b.u,b.v,x+6,y+6,x+w-6,y+h-6)
if e[5]then table.insert(bands[i],e)end
end
model.du,model.dv,model.projection=du,dv,projection
model.cx,model.cy,model.w,model.h,model.yaw,model.zoom=cx,cy,w,h,yaw,zoom
end
function F.draw(line,dot,rect,x,y,w,h,record,animal,dead,yaw,zoom)
local pose,region,tag=record.pose,record.region,record.bone
if not cache or pose~=cache.pose or region~=cache.region or tag~=cache.tag or animal~=cache.animal then
cache={pose=pose,region=region,tag=tag,animal=animal,model=construct(pose,animal,region,tag)}
end
local model=cache.model
if not model then return end
local large=w>400
rect(x,y,w,h,canvas,10)
local cx,cy=x+w*.5,y+h*.5
local interval=if large then 40 else 28
for i=-math.floor((w-14)/(2*interval)),math.floor((w-14)/(2*interval))do line(cx+i*interval,y+7,cx+i*interval,y+h-7,grid)end
for i=-math.floor((h-14)/(2*interval)),math.floor((h-14)/(2*interval))do line(x+7,cy+i*interval,x+w-7,cy+i*interval,grid)end
for s=-1,1,2 do for k=-1,1,2 do
local a,b=cx+s*(w/2-10),cy+k*(h/2-10)
line(a,b,a-s*13,b,bracket,1.6)line(a,b,a,b-k*13,bracket,1.6)
end end
if model.cx~=cx or model.cy~=cy or model.w~=w or model.h~=h or model.yaw~=yaw or model.zoom~=zoom then
project(model,cx,cy,w,h,yaw,zoom)
end
local src,bands=model.source,model.bands
local focus=if model.hit then model.nodes[model.hit]else nil
local du,dv,projection=model.du,model.dv,model.projection
local color=if dead then hot else warm
for i,band in ipairs(bands)do
local tint=if i>7 then color[i-7]else cool[i]
for _,e in ipairs(band)do
local weight=(if e[4]==2 then 1.85 elseif e[3]then 1.45 else .92)*(if large then 1.25 else 1)
line(e[5],e[6],e[7],e[8],tint,weight)
end
end
if src and focus then
local k=(if large then 174 else 73)*math.min(zoom,1.5)/math.max(.12,projection)
local stroke=if large then 3 else 2
for i=0,13 do
local a,b=i/14,(i+.7)/14
local u,v,r,t=clip(focus.u+k*du*a,focus.v+k*dv*a,focus.u+k*du*b,focus.v+k*dv*b,x+8,y+8,x+w-8,y+h-8)
if u then line(u,v,r,t,canvas,stroke+2)line(u,v,r,t,color[7],stroke)end
end
if large and projection>.12 then
local scale=1/projection
for n=-1,1,2 do
local a,b,u,v=clip(focus.u+du*14*scale,focus.v+dv*14*scale,focus.u+(du*27-dv*7*n)*scale,focus.v+(dv*27+du*7*n)*scale,x+8,y+8,x+w-8,y+h-8)
if a then line(a,b,u,v,color[7],2.7)end
end
end
end
if focus and math.abs(focus.u-cx)<w/2-12 and math.abs(focus.v-cy)<h/2-12 then
local r=if large then 10 else 6
if model.estimated then
for a=-1,1,2 do for b=-1,1,2 do
line(focus.u+r*a,focus.v,focus.u,focus.v+r*b,canvas,5)
line(focus.u+r*a,focus.v,focus.u,focus.v+r*b,color[7],2.5)
end end
else
dot(focus.u,focus.v,r,color[6])dot(focus.u,focus.v,r-2,canvas)dot(focus.u,focus.v,r*.38,color[7])
end
if large and not model.estimated and math.abs(focus.u-cx)<w/2-26 and math.abs(focus.v-cy)<h/2-26 then
for k=-1,1,2 do
line(focus.u+k*13,focus.v,focus.u+k*19,focus.v,color[7],1.65)
line(focus.u,focus.v+k*13,focus.u,focus.v+k*19,color[7],1.65)
end
end
end
return if model.partial then "Partial pose" elseif model.actual then "Recorded pose" else "Reference pose",
src~=nil,focus~=nil and not model.estimated,model.estimated
end
return F
end)()

local Journal=(function()
local Journal={}
Journal.__index=Journal
local KEY,MAX,BLOCK,BYTES="inPerpetuityJournalV1",10000,128,94
local category={G="Gang",C="Civilian",A="Animal"}
local states={S="Seen",M="Met",W="Wounded",D="Dead",P="Promoted",R="Replaced",X="Departed"}
local codes={}
for k,v in pairs(states)do codes[v]=k end

local function block(data)
return{data=data,All=0,Gang=0,Civilian=0,Animal=0,Dead=0}
end
local function count(b,group,status,n)
local filter=category[group]
b.All+=n
b[filter]+=n
if status=="D" then b.Dead+=n end
end
local function integer(n)
return type(n)=="number" and n>=0 and n<=9007199254740991 and n%1==0
end
local function field(s)
if type(s)~="string" or#s==0 then return nil end
return(s:gsub('[%c~|"\\]'," "))
end
local function clip(s,n)
if#s<=n then return s end
while n>0 and math.floor(string.byte(s,n+1)/64)==2 do n-=1 end
return s:sub(1,n)
end
local function decode(s,personalName)
local uid,g,code,t,site,owner,name,role=s:match("^~(%d+)|([GCA])([SMWDPRX])|(%d+)|(%d+)|([^|]+)|([^|]+)|([^|]+)$")
if not g then return nil end
uid=tonumber(uid)
if personalName and g~="A" then name=personalName(uid,name)end
local rig
if g=="A" then
local base,kind=role:match("^(.+)@(%a+)$")
if kind then role=base rig=kind end
end
return{uid=uid,rig=rig,status=states[code],t=tonumber(t),site=tonumber(site),
owner=owner,name=name,role=if role=="Soldier" or role=="Second" then "Member" else role},g,code
end

local function load(self,items,limit)
if items==nil then return true end
if type(items)~="table" or#items>160 or(#items==0 and next(items)~=nil)then return false end
for i=#self.blocks+1,math.min(#items,#self.blocks+limit)do
local data=items[i]
if type(data)~="string" or#data>BLOCK*BYTES or data:sub(1,1)~="~" then return false end
local b=block(data)
local start=1
while start<=#data do
local stop=data:find("~",start+1,true)or#data+1
local sep=data:find("|",start+1,true)
if not sep or stop-start>BYTES or sep>=stop-3 then return false end
local k=tonumber(data:sub(start+1,sep-1))
local g,code=data:sub(sep+1,sep+1),data:sub(sep+2,sep+2)
if not k or k<=0 or self.index[k]or not category[g]or not states[code]then return false end
local first=sep+4
for _=1,3 do
local bar=data:find("|",first,true)
if not bar or bar>=stop then return false end
first=bar+1
end
local last=data:find("|",first,true)
if not last or last>=stop or last==first then return false end
self.names[data:sub(first,last-1):lower()]=true
self.index[k]=b
count(b,g,code,1)
start=stop
end
if b.All==0 or b.All>BLOCK then return false end
self.blocks[i]=b
self.total+=b.All
end
return self.total<=MAX
end

function Journal:loadNext(limit)
local items=self.loading
if not load(self,items,limit or 8)then
self.log("Journal unreadable. Original records preserved.")
self.blocks,self.index,self.names,self.total,self.locked={},{},{},0,true
elseif items and#self.blocks<#items then return end
self.loading=nil
end

function Journal.new(storage,log,incremental)
local self=setmetatable({storage=storage,log=log or function()end,blocks={},index={},names={},total=0},Journal)
self.key=KEY
local read,history=pcall(storage.get,"encounterReports")
self.reportsUnavailable=not read or(history~=nil and type(history)~="table")
self.entries=if read and type(history)=="table" then history else{}
self.byId={}
for _,row in ipairs(self.entries)do self.byId[row.uid]=row end
local ok,items=pcall(storage.get,KEY)
if ok and items==nil and type(storage.keys)=="function" then
local listed,keys=pcall(storage.keys)
if listed and type(keys)=="table" then
for _,key in ipairs(keys)do
if type(key)=="string" and key~=KEY and key:match("JournalV1$")then
self.key=key
ok,items=pcall(storage.get,key)
break
end
end
end
end
self.loading=if ok then items else false
self:loadNext(if incremental then 8 else 160)
return self
end

local function compact(self,b)
local blocks=self.blocks
local i=table.find(blocks,b)
if b.All==0 then
table.remove(blocks,i)
return
end
if i>1 and blocks[i-1].All+b.All<=BLOCK then i-=1 end
local a,other=blocks[i],blocks[i+1]
if not other or a.All+other.All>BLOCK then return end
a.data..=other.data
for uid in other.data:gmatch("~(%d+)|")do self.index[tonumber(uid)]=a end
for _,k in ipairs({"All","Gang","Civilian","Animal","Dead"})do a[k]+=other[k]end
table.remove(blocks,i+1)
end

function Journal:members(labels,assign)
if self.locked then return end
local needed=false
for label in pairs(labels)do if self.names[label]then needed=true break end end
if not needed then return end
for _,b in ipairs(self.blocks)do
b.data=b.data:gsub("~(%d+)|([GC])(%a)|(%d+|%d+|)([^|]+)|([^|]+)|([^~]+)",function(id,g,state,stamp,owner,name,role)
local family=labels[name:lower()]
if not family then return end
local civilian=g=="C"
if civilian then
if owner~="Civilian" or(role~="Member" and role~="Local")then return end
b.Civilian-=1 b.Gang+=1
owner=family role="Member"
end
local head="~"..id.."|G"..state.."|"..stamp..owner.."|"
local full=assign(tonumber(id),family,not civilian)
self.dirty=true
return head..clip(full,BYTES-#head-1-#role).."|"..role
end)
end
end

local models={["'95 Impaler SZ"]=true,["'98 Stanier"]=true,["Stanier G2"]=true,D7700=true,Allander=true}
function Journal:cleanSightings(w)
if self.locked or self.loading or self.reportsUnavailable or type(w.sightings)~="string" then return end
local notes=w.sightings:gsub("~(%d+)|([^~]*)",function(key,note)
if not note:match("^[1-9]%d*|[^|]+|[^|]*|%d+|[^|]+$")then return end
local uid=tonumber(key)
local b=self.index[uid]
if not b or self.byId[uid]or(w.job and w.job.uid==uid)then return end
local first=b.data:find("~"..key.."|CS|",1,true)
if not first then return end
local stop=b.data:find("~",first+1,true)or#b.data+1
local name=b.data:sub(first,stop-1):match("^~%d+|CS|%d+|0|Civilian|([^|]+)|Local$")
if not models[name]then return end
b.data=b.data:sub(1,first-1)..b.data:sub(stop)
count(b,"C","S",-1)
self.index[uid]=nil
self.total-=1
compact(self,b)
if self.total==0 then table.clear(self.names)end
self.dirty=true self.search=nil
return ""
end)
w.sightings=notes
end

function Journal:record(row)
if self.locked or type(row)~="table" or not integer(row.uid)or row.uid==0
or not integer(row.t)or not integer(row.site)or row.site>999 then return false end
local code,owner,name,role=codes[row.status],field(row.owner),field(row.name),field(row.role)
if not code or not owner or not name or not role or#owner>18 then return false end
local g=if owner=="Animal" then "A" elseif owner=="Civilian" then "C" else "G"
local prefix=string.format("~%.0f|",row.uid)
local head=prefix..g..code..string.format("|%.0f|%d|",row.t,row.site)..owner.."|"
local room=BYTES-#head-1
local rig=if g=="A" and type(row.rig)=="string" and row.rig:match("^%a+$")and#row.rig<=18 then row.rig else nil
local suffix=if rig then "@"..rig else ""
room-=#suffix
role=clip(role,math.max(room-#name,math.floor(room/3)))
name=clip(name,room-#role)
local packed=head..name.."|"..role..suffix
local b=self.index[row.uid]
local blocks=self.blocks
if b then
local start=b.data:find(prefix,1,true)
local stop=b.data:find("~",start+1,true)or#b.data+1
local prior,group,status=decode(b.data:sub(start,stop-1))
if not prior or status=="D" or row.t<prior.t or(code=="S" and status~="S")then return false end
if not row.reunion and prior.status==row.status and prior.name==name and prior.owner==owner
and prior.role==role and prior.rig==rig and prior.site==row.site then return false end
b.data=b.data:sub(1,start-1)..b.data:sub(stop)
count(b,group,status,-1)
compact(self,b)
elseif self.total>=MAX then
local tail=blocks[#blocks]
local pos=tail.data:match("()~[^~]+$",-BYTES)
local old,group,status=decode(tail.data:sub(pos))
if not old then return false end
self.index[old.uid]=nil
tail.data=tail.data:sub(1,pos-1)
count(tail,group,status,-1)
compact(self,tail)
else
self.total+=1
end
local front=blocks[1]
if not front or front.All>=BLOCK then
front=block("")
table.insert(blocks,1,front)
end
front.data=packed..front.data
self.index[row.uid]=front
self.names[name:lower()]=true
count(front,g,code,1)
self.search=nil
self.dirty=true
return true
end

local order={"Recent","Name A-Z","Family","Rank"}
local roles={"All ranks","Boss","Captain","Lieutenant","Enforcer","Member","Raider","Foreman"}
local ordinals={}
for i,role in ipairs(roles)do ordinals[role]=string.char(64+i)end
local types={"All","Gang","Civilian","Animal","Dead","Rivals"}
local fields={"order","family","rank"}

local function sameRivals(q,active)
local n=0
for uid,yes in pairs(active)do
if yes then
if not q.ids[uid]then return false end
n+=1
end
end
return n==q.count
end

function Journal:preview(ui)
if not ui.filterCursor and not ui.pick then return ui end
local q={filter=ui.filter,order=ui.order,family=ui.family,rank=ui.rank,person=ui.person}
if ui.filterCursor and ui.filterCursor~=ui.filter then
q.filter=ui.filterCursor q.person=1
if q.filter==3 or q.filter==4 then
q.family=1 q.rank=1
if q.order>2 then q.order=1 end
end
elseif ui.pick then
q.findCol=ui.findCol q.pick=ui.pick
local field=fields[ui.findCol]
q.committed=ui[field]
q[field]=ui.pick
if ui.pick~=q.committed then q.person=1 end
end
return q
end

function Journal:filters(C,teams,ui)
local families=self.families
if not families then
families={"All families"}
for _,key in ipairs(teams)do table.insert(families,C.groups[key].label)end
self.families=families
end
local gang=ui.filter~=3 and ui.filter~=4
local col=ui.findCol
local labels={order[ui.order],families[ui.family],roles[ui.rank]}
local choices=if col==2 then families elseif col==3 then roles
elseif gang then order else{"Recent","Name A-Z"}
return{labels=labels,enabled=gang,col=col,field=fields[col],choice=ui.pick,committed=ui.committed,choices=if ui.pick then choices else nil,
size=#choices,color=teams[ui.family-1],active=ui.family>1 or ui.rank>1}
end

function Journal:find(C,teams,ui,first,limit)
local filter=types[ui.filter]
local active=if filter=="Rivals" then self.rivalIds or{}else nil
if not active and ui.order==1 and ui.family==1 and ui.rank==1 then
self.search=nil
return self:page(filter,first,limit)
end
local q=self.search
local family,rank,sort=teams[ui.family-1],if ui.rank>1 then roles[ui.rank]else nil,ui.order
if not q or q.category~=filter or q.sort~=sort or q.family~=family or q.rank~=rank
or(active and not sameRivals(q,active))then
q={category=filter,sort=sort,family=family,rank=rank,keys={},cursor=1}
if active then
q.ids,q.count,q.blocks={},0,{}
local needed={}
for uid,yes in pairs(active)do
if not yes then continue end
q.ids[uid]=true
q.count+=1
local b=self.index[uid]
if b then needed[b]=true end
end
for _,b in ipairs(self.blocks)do
if needed[b]then table.insert(q.blocks,b)end
end
end
self.search=q
end
local keys=q.keys
if not q.done then
local blocks=q.blocks or self.blocks
local last=math.min(q.cursor+5,#blocks)
for i=q.cursor,last do
local b=blocks[i]
if b[filter]==0 or(family or rank)and b.Gang==0 then continue end
for start,uid,g,status,owner,name,role,stop in b.data:gmatch("()~(%d+)|([GCA])([SMWDPRX])|%d+|%d+|([^|]+)|([^|]+)|([^~]+)()")do
if active then
if status=="D" or not q.ids[tonumber(uid)]then continue end
elseif filter~="All" and category[g]~=filter and not(filter=="Dead" and status=="D")then continue end
if family and owner~=family then continue end
if role=="Soldier" or role=="Second" then role="Member" end
if rank and role~=rank then continue end
local key=""
if sort==2 then
if self.personalName and g~="A" then name=self.personalName(tonumber(uid),name)end
key=name:lower()
elseif sort==3 then key=if C.groups[owner]then C.groups[owner].label:lower()else "z"..owner
elseif sort==4 then key=ordinals[role]or "Z" end
local prefix=if sort==1 then "" else key..string.format("\001%05d",#keys)
table.insert(keys,prefix..b.data:sub(start,stop-1))
end
end
q.cursor=last+1
if last<#blocks then return{},0,true end
if sort~=1 then table.sort(keys)end
q.done=true
end
local rows={}
for n=first,math.min(#keys,first+limit-1)do
local key=keys[n]
local start=key:find("~",1,true)
local row=decode(key:sub(start),self.personalName)
if row then table.insert(rows,row)end
end
return rows,#keys,false
end

function Journal:lookup(uid)
local b=self.index[uid]
if not b then return end
local start=b.data:find(string.format("~%.0f|",uid),1,true)
if not start then return end
local stop=b.data:find("~",start+1,true)or#b.data+1
return(decode(b.data:sub(start,stop-1),self.personalName))
end
function Journal:introductions(limit)
local rows={}
for _,b in ipairs(self.blocks)do
if b.Civilian==0 then continue end
for line in b.data:gmatch("~%d+|CM|[^~]+")do
local r=decode(line,self.personalName)
if r and r.role=="Local" then
table.insert(rows,r)
if#rows>=limit then return rows end
end
end
end
return rows
end
function Journal:page(filter,first,limit)
local rows,total={},0
local skip=math.max(0,math.floor(first or 1)-1)
limit=math.clamp(math.floor(limit or 10),0,MAX)
for _,b in ipairs(self.blocks)do
local n=b[filter]
if type(n)~="number" then return{},0 end
total+=n
if skip>=n then skip-=n
elseif#rows<limit then
for start,g,status,stop in b.data:gmatch("()~%d+|([GCA])([SMWDPRX])|[^~]*()")do
if filter=="All" or category[g]==filter or(filter=="Dead" and status=="D")then
if skip>0 then skip-=1
else
local row=decode(b.data:sub(start,stop-1),self.personalName)
if row then table.insert(rows,row)end
if#rows>=limit then break end
end
end
end
skip=0
end
end
return rows,total
end

function Journal:detail(uid,write)
local r=self.byId[uid]
if not write or self.locked then return r or(if write then{}else nil)end
if r then table.remove(self.entries,table.find(self.entries,r))
else r={uid=uid}self.byId[uid]=r end
table.insert(self.entries,1,r)
if#self.entries>96 then self.byId[table.remove(self.entries).uid]=nil end
self.reportsDirty=true
return r
end
function Journal:save(part)
if self.locked then return false end
if self.reportsDirty and part~=3 then
local ok,done=pcall(self.storage.set,"encounterReports",self.entries)
if ok and done then self.reportsDirty=false else self.log("Report save deferred.")end
end
if part==2 or not self.dirty then return true end
local values={}
for i,b in ipairs(self.blocks)do values[i]=b.data end
local ok,stored=pcall(self.storage.set,self.key,values)
if not ok or not stored then
if not self.warned then self.log("Journal save deferred. Records remain in memory.")end
self.warned=true
return false
end
self.dirty,self.warned=false,false
return true
end
return Journal
end)()

local GivenNames=(function()
return{
Guardia={
"Adriana Ana Beatriz Caridad Carmen Celia Clara Consuelo Daisy Dalia Dulce Elena Emilia Estela Eva Gloria Graciela Haydée Ileana Inés Isabel Ivette Josefina Lidia Lourdes Lucía Luisa Maribel Maritza Marlen Marta Mercedes Milagros Miriam Natalia Niurka Olga Raquel Rosa Valeria Xiomara",
"Alberto Alexis Armando Arturo Camilo César Darío Eduardo Ernesto Esteban Federico Francisco Gustavo Humberto Jorge José-Luis Leonardo Lorenzo Luis Manuel Miguel Nelson Pablo Pedro Rafael Ramón Reinaldo Tomás Yordan",
"Acosta Aguilera Alonso Álvarez Batista Benítez Cabrera Calvo Cárdenas Carrasco Cedeño Céspedes Chacón Collazo Cortés Cuesta Díaz Domínguez Duarte Espinosa Fajardo Fernández Ferrer Fuentes García Gómez González Guerra Gutiérrez Hernández Iglesias Jiménez León Lima López Machado Márquez Méndez Montes Navarro Núñez Padrón Pérez Prieto Rodríguez Romero Sánchez Santana Valdés",
},
S4S={
"Adeline Agnès Altagrâce Anaïse Anne-Marie Carline Cassandra Claudette Darline Daphnée Déborah Éliane Emmanuella Esther Fabienne Farah Fabiola Florence Gaëlle Guerline Jacqueline Johanne Judith Ketsia Laure Lovely Lucienne Magalie Manoucheka Marie-Claire Micheline Mireille Nadège Nathalie Pascale Roseline Ruth Sabine Solange Tamara Vanessa",
"Alain Amos Anderson Richard Dimitri Davidson Dieudonné Eddy Éric Émilien Enock Ernst Kenny Evans Gérard Georges Gérald Jackson Jameson Jean-Marc Jonas Josué Kensley Luc Lucien Marc Mathias Ronald Serge",
"Abraham Alcide Alphonse Ambroise Anglade Armand Aubert Auguste Benoît Bernard Bertrand Bien-Aimé Blaise Boisvert Brice Cadet Charlier Clément Constant Damas Daniel Délice Desrosiers Dieujuste Dorval Dupré Duval Elie Exantus Faustin Félix Fortuné Gabriel Germain Guerrier Henry Hilaire Honoré Joseph-Louis Laguerre Laroche Léger Mathurin Nicolas Olivier Potin Saint-Fleur Saint-Louis Vincent",
},
PTT={
"Aaliyah Alexis Alicia Alisha Amara Amber Angela Anita April Brianna Candace Carmen Cierra Dana Danielle Ebony Erica Faith Gabrielle Imani Jade Janelle Jasmine Joy Kiara Latoya Leah Lisa Monique Nia Nicole Patrice Renee Rochelle Simone Talia Tamika Tasha Tiffany Valerie Whitney",
"Andre Anthony Brandon Cameron Curtis Damon Desmond Devin Donovan Quentin Eric Everett Jamal Jason Jordan Kendrick Kenneth Khalil Leon Marcus Marquise Miles Nathan Omar Quincy Russell Shawn Stefan Xavier",
"Adams Allen Anderson Austin Bailey Bell Bennett Bishop Boyd Bradley Butler Campbell Carter Clark Coleman Collins Cook Crawford Daniels Dixon Douglas Edwards Evans Fields Fisher Freeman Green Hall Harris Henderson Hill Howard Jackson Johnson Lewis Martin Mitchell Moore Morris Nelson Powell Richardson Scott Simmons Smith Thomas Walker Washington Wright",
},
M7={
"Abigail Alba Alejandra Alicia Alma Amanda Andrea Araceli Beatriz Brenda Cecilia Claudia Concepción Diana Doris Elena Eliana Esmeralda Estefanía Evelyn Fátima Flor Gabriela Guadalupe Irma Jacqueline Karla Laura Leticia Lorena Marisol María Nancy Noemí Patricia Reina Rocío Sandra Silvia Verónica Wendy",
"Abel Alfredo Alexander Alonso Antonio Armando Ariel Bryan César Darwin Dennis Douglas Edwin Elmer Ernesto Francisco Gerardo Guillermo Henry Hugo José Juan Mauricio Nelson Omar René Salvador Sergio Walter",
"Aguilar Alvarado Amaya Aquino Arévalo Ávila Ayala Ávalos Barahona Benítez Bonilla Cáceres Canales Carballo Castellanos Cea Cerén Chicas Claros Cortez Domínguez Dubón Escobar Espinoza Galdámez Granados Hernández Iraheta Lara Lemus López Martínez Mejía Menjívar Miranda Montoya Morán Orellana Palacios Pérez Portillo Quintanilla Ramírez Rivas Rodríguez Sánchez Vásquez Ventura Zelaya",
},
Polilla={
"Adela Adriana Alejandra Amparo Ángela Antonia Aura Camila Carolina Catalina Clara Cristina Daniela Diana Fernanda Gloria Isabel Juliana Laura Lina Lorena Lucía Luz Marcela Mariana Marina Marleny Martha Mónica Natalia Paola Paula Pilar Rocío Sara Sofía Tatiana Teresa Valentina Violeta Viviana",
"Alejandro Álvaro Andrés-Felipe Antonio Camilo César Diego Emilio Esteban Felipe Fernando Gabriel Germán Gonzalo Hernán Jaime Jorge Juan Julián Leonardo Mauricio Miguel Pablo Pedro Ricardo Santiago Sergio Simón Wilson",
"Acosta Álvarez Arango Arias Becerra Beltrán Bernal Botero Calderón Cárdenas Cardona Carmona Carvajal Castaño Castro Córdoba Correa Cortés Cuéllar Delgado Escobar Espitia García Gaviria Giraldo González Gómez Gutiérrez Hernández Jaramillo Londoño López Marín Martínez Medina Mendoza Montoya Moreno Muñoz Ocampo Ospina Pardo Ramírez Restrepo Ríos Rodríguez Salazar Vargas Zapata",
},
General={
"Abby Aisha Alexia Alice Alicia Alison Amelia Amira Angela Anika April Audrey Avery Beth Bianca Brooke Cara Carla Carmen Casey Celeste Charlotte Chelsea Chloe Christina Claire Cora Dana Daria Dawn Debra Eleanor Elena Emma Eva Evelyn Fatima Fiona Gina Grace Hailey Hannah Irene Iris Isabel Jade Janet Jasmine Jessica June Karen Kayla Laura Lauren Leah Leila Linh Lisa Lucy Luna Maria Marisol Maya Mei Melanie Melissa Mia Michelle Naomi Nina Nora Olivia Paige Paula Priya Quinn Rachel Renee Rina Rose Ruth Sandra Sarah Sasha Serena Simone Sofia Stella Susan Tara Tessa Valeria Victoria Vivian Yvonne Zoe",
"Aaron Adam Adrian Alberto Allen Amir Andrew Anthony Antonio Arjun Arturo Axel Benjamin Bernard Billy Brad Brett Carlos Charles Charlie Chris Christopher Cody Colin Daniel David Derek Devin Diego Dominic Don Dustin Eduardo Elias Elliot Eric Ethan Evan Ezra Felix Fernando Finn Frank Gabriel Garrett Gary George Gordon Hector Henry Hugh Ian Isaiah Jack Jacob James Javier John Jonathan Jose Julian Justin Keith Kenji Kevin Kyle Leon Liam Luis Luke Manuel Mark Martin Mateo Matt Michael Miguel Miles Minh Nathan Nicholas Noah Oliver Patrick Paul Peter Phillip Rafael Raul Ravi Reza Richard Robert Ryan Samuel Sebastian Shawn Simon Stephen Steven Tariq Tim Todd Trent Trey Vincent Wesley William Zach",
"Adams Ahmed Alvarez Anderson Archer Bailey Baker Becker Bell Bennett Bishop Blake Brooks Brown Burton Byrne Campbell Carr Carter Chang Chavez Choi Clark Cohen Cole Collins Cooper Cruz Daniels Das Davis Dawson Delgado Desai Diaz Douglas Dunn Ellis Evans Fields Fischer Flores Fong Ford Foster Fox Garcia Gomez Gonzalez Gray Green Griffin Hall Halloran Harris Harrison Hernandez Hill Holmes Howard Hu Hughes Ito Jackson James Jimenez Johnson Jones Jordan Kapoor Kelly Khan Kim King Kowalski Kumar Lam Lee Lewis Li Liu Lopez Ma Martinez McCoy Mendoza Miller Mitchell Moore Morales Morgan Murphy Nelson Nguyen Okafor Ortiz Osei Owens Palmer Parker Perez Price Ramirez Reed Reyes Richardson Riley Rivera Roberts Robinson Rodriguez Rogers Romero Ross Ruiz Russo Sanders Sato Scott Silva Singh Smith Spencer Stewart Tan Taylor Thomas Thompson Torres Turner Valdez Walker Wallace Ward Washington Watson White Williams Wilson Wong Wood Wright Young Zhang",
},
}
end)()

local Bodyguard=(function()
return function(C,S,w,rt,call,exists,dead,pos,NPC,people,notify,log,closest,Ambient)
local g={}
local who,me,dir,model,backup,reply,created,delay,rejoin
local pass,retry,stream=0,0,nil
local zero=string.rep("\0",16)
local name=S.displayName or function(p)return p.name end
local function ped(name,...)
return call("PED::"..name,...)
end
local function same(h)
local id=h~=rt.me and exists(h)and call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
return type(id)=="string" and id:upper()==model:upper()
end
local function owned(h)
return h~=me and same(h)and ped("IS_PED_A_PLAYER","h->b",h)==false
and not(rt.scene and(rt.scene.roster[h]or rt.scene.dogs and rt.scene.dogs[h]))
and not(rt.outside and rt.outside[h])
end
local function enlisted(h)
local group=ped("GET_PED_GROUP_INDEX","h->h",h)
return group and group~=zero and ped("IS_PED_GROUP_MEMBER","h,h,b->b",h,group,true)==true
end
local function candidates(x,y,z,r)
local list=if rt.asyncCandidates then rt.asyncCandidates(x,y,z,r)else{closest(x,y,z,r)}
local free={}
for _,h in ipairs(list)do
if owned(h)and not enlisted(h)then table.insert(free,h)end
end
return free
end
local function reserve(p)
local found,i=S.crew.find(w,p.uid)
return found==p and i==0 and not p.fallen
end
local function setHP(h,hp)
local zero="0x0000000000000000"
call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",h,hp,zero,zero,false,false)
end
local function bonuses(h)
local t=who.trait
local preset=NPC.LOADOUTS and NPC.LOADOUTS.POLICE_OFFICER
if preset and NPC.give_loadout then pcall(NPC.give_loadout,h,preset)end
ped("SET_PED_COMBAT_ABILITY","h,i32->",h,2)
ped("SET_PED_ACCURACY","h,i32->",h,S.crew.guardAim(who))
local max=ped("GET_PED_MAX_HEALTH","h->i32",h)
if max and max>0 and call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)==max then
local goal=math.round(max*S.crew.guardHealth(who))
ped("SET_PED_MAX_HEALTH","h,i32->",h,goal)
local hp=ped("GET_PED_MAX_HEALTH","h->i32",h)
if hp and hp>max and hp<=goal then setHP(h,hp)end
end
if t=="Cautious" then
ped("_SET_TOTAL_PED_DAMAGE_MODIFIER","h,f32->",h,.5)
elseif t=="Hotheaded" then
for i=0,18 do ped("_SET_DAMAGE_MODIFIER_FOR_DAMAGE_TYPE","h,i32,f32->",h,i,2)end
elseif t=="Resourceful" then
call("WEAPON::_SET_PED_INFINITE_AMMO_ALL","h,b->",h,true)
call("WEAPON::_SET_PED_INFINITE_AMMO_CLIP","h,b->",h,true)
end
end
local function party(h,state,repair)
local group=ped("GET_PED_GROUP_INDEX","h->h",me)
if type(group)~="string" or#group~=16 then return nil,"party lookup" end
if group==zero then
if not created and not state.tried and not repair then
state.tried=true
local new=ped("CREATE_GROUP","i32->h",0)
if type(new)=="string" and#new==16 and new~=zero then created=new end
end
if not created then return nil,"party creation" end
if not state.led and not repair then
state.led=true
ped("SET_PED_AS_GROUP_LEADER","h,h,b->",me,created,true)
ped("SET_GROUP_SEPARATION_RANGE","h,f32->",created,250)
ped("_SET_ENABLE_GROUP_FOLLOW","h,b->",created,true)
end
if ped("GET_PED_GROUP_INDEX","h->h",me)~=created then return nil,"party leader" end
group=created
elseif ped("DOES_GROUP_EXIST","h->b",group)~=true then
return nil,"party lookup"
end
local member=ped("IS_PED_GROUP_MEMBER","h,h,b->b",h,group,true)
if member==true then return group end
if repair or state.askAt then
local current=ped("GET_PED_GROUP_INDEX","h->h",h)
if current==group then return group end
if repair and(not current or member~=false)then return nil,"membership lookup" end
end
if w.t>=(state.askAt or 0)then
state.askAt=w.t+1
ped("SET_PED_AS_GROUP_MEMBER","h,h->",h,group)
if ped("IS_PED_GROUP_MEMBER","h,h,b->b",h,group,true)==true
or ped("GET_PED_GROUP_INDEX","h->h",h)==group then return group,nil,true end
end
return nil,"membership"
end
local function join(h,state)
local rel=ped("GET_PED_RELATIONSHIP_GROUP_HASH","h->u32",me)
if type(rel)~="number" or rel==0 or rel==0x252FF97D then return false,"player affinity" end
local group,why,added=party(h,state,false)
if added or state.rel~=rel or group~=state.party or(w.t>=(state.affinityAt or 0)
and ped("GET_PED_RELATIONSHIP_GROUP_HASH","h->u32",h)~=rel)then
ped("SET_PED_RELATIONSHIP_GROUP_DEFAULT_HASH","h,u32->",h,rel)
ped("SET_PED_RELATIONSHIP_GROUP_HASH","h,u32->",h,rel)
state.rel,state.affinityAt=rel,w.t+1
end
state.party=group
if ped("GET_PED_RELATIONSHIP_GROUP_HASH","h->u32",h)~=rel then return false,"guard affinity" end
if group then
ped("SET_PED_CAN_TELEPORT_TO_GROUP_LEADER","h,h,b->",h,group,true)
elseif w.t<state.deadline then return false,why
else
log("Bodyguard / Using direct follow / "..why)
end
for _,k in ipairs({31,33,41,222})do ped("SET_PED_CONFIG_FLAG","h,i32,b->",h,k,k==31 or k==222)end
for _,k in ipairs({7,8,65})do ped("SET_PED_COMBAT_ATTRIBUTES","h,i32,b->",h,k,k==7)end
ped("SET_PED_KEEP_TASK","h,b->",h,true)
ped("SET_PED_FLEE_ATTRIBUTES","h,i32,b->",h,0,false)
ped("_SET_ROBBERY_IGNORES_PED","h,b->",h,true)
ped("_BUDDY_ADD_PED","h,h->",me,h)
ped("_SET_ENABLE_BUDDY_MODE","h,b->",h,true)
return true
end
function g.active()
return who and who.uid
end
function g.pending()
return who~=nil and not rt.guard
end
local function nearby(a,radius)
if not a or not who or a.identity~=who or rt.me~=me or not reserve(who)
or not same(a.h)or dead(a.h)~=false or ped("IS_PED_A_PLAYER","h->b",a.h)~=false then return false end
local x,y,z=pos(a.h)
local u,v,q=pos(me)
return z and q and(x-u)^2+(y-v)^2+(z-q)^2<=radius^2
end
function g.onContract()
local a=rt.guard
if not a or a.lastJob==w.jobs then return end
a.lastJob=w.jobs
if not nearby(a,90)or(who.trust or 1)>=5 or a.aidCheck or(S.hostile and S.hostile(who.uid))
or people.downed(a.h,a)or ped("IS_PED_INCAPACITATED","h->b",a.h)~=false
or call("TASK::IS_PED_IN_WRITHE","h->b",a.h)==true then return end
who.trust=(who.trust or 1)+1
if who.trust==5 then who.trustProgress=nil end
if who.trust>=3 and not who.nickname and S.trusted then S.trusted(who,true)end
people.memory.escort(who)
S.news(w,"Crew",name(who).." backed you up. Trust "..who.trust.."/5. Perks update on the next call.")
rt.dirtyAt=w.t
end
function g.condition()
local a=rt.guard
if not a then return end
if a.aidCheck then return "treating" end
if a.needsAid then return if a.usedAid then "spent" else "down" end
end
local function aid(p)
local a=rt.guard
if who~=p or g.condition()~="down" then return false,"Their condition changed." end
if rt.car or not nearby(a,3.5)
or call("ENTITY::HAS_ENTITY_CLEAR_LOS_TO_ENTITY","h,h,b,b->b",me,a.h,true,false)~=true then
return false,"Stand within 3.5 m with a clear view."
end
local hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",a.h)
if type(hp)~="number" or hp<=0 or not people.downed(a.h,a)
or ped("IS_PED_INCAPACITATED","h->b",a.h)~=true then return false,"Wait for a confirmed injury." end
a.usedAid=true
a.aidCheck=w.t+4
ped("REVIVE_INJURED_PED","h->",a.h)
return true,"First aid attempted. Checking for recovery."
end
function g.clear()
local a=rt.guard
local killed
if stream then call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",model)end
pass,retry,stream=0,0,nil
if a and owned(a.h)then
local h=a.h
killed=dead(h)
ped("_SET_ENABLE_BUDDY_MODE","h,b->",h,false)
if exists(me)then ped("_BUDDY_REMOVE_PED","h,h->",me,h)end
if a.party then ped("REMOVE_PED_FROM_GROUP","h->",h)end
if killed then dir:untrack(h)end
elseif a then dir:untrack(a.h)
elseif reply and reply[1]then
local h=reply[1]
if not owned(h)or dead(h)~=false or(not reply.askAt and enlisted(h))then dir:untrack(h)
elseif reply.party then ped("REMOVE_PED_FROM_GROUP","h->",h)end
end
if dir then dir:cleanup("delete")end
if created and ped("DOES_GROUP_EXIST","h->b",created)then
local n=buffer.create(4)
buffer.writei32(n,0,-1)
ped("GET_GROUP_SIZE","h,buf,buf->",created,buffer.create(4),n)
if buffer.readi32(n,0)==0 then ped("REMOVE_GROUP","h->",created)end
end
rt.guard,who,me,dir,reply,created,rejoin=nil,nil,nil,nil,nil,nil,nil
if killed then
people.guard(a,true)
notify("Bodyguard",name(a.identity).." died.")
end
return killed
end
function g.request(p,treat)
if treat then return aid(p)end
if who then
if who.uid~=p.uid then return false,"Dismiss "..name(who).." first." end
local h=rt.guard and rt.guard.h
if h and same(h)and not dead(h)and(g.condition()or ped("IS_PED_INCAPACITATED","h->b",h)
or ped("IS_PED_IN_COMBAT","h,h->b",h,string.rep("\0",16))or people.downed(h,rt.guard))then
return false,"Wait until they are safe and back on their feet."
end
if dir and not rt.guard then who=nil
elseif g.clear()then return false,name(p).." died." end
return true,name(p).." stood down."
end
if dir then return false,"The last call is still clearing." end
if not reserve(p)then return false,"Choose someone in reserve." end
if S.stillHere and S.stillHere(p.uid)then return false,"They are already here." end
who,me=p,rt.me
backup=if C.isWoman(p)then C.women[C.player][1]else C.groups[C.player].models[1]
local id=type(p.guardModel)=="string" and p.guardModel:upper()
local hash=id and "0x"..id:sub(3)
local gang=C.groups[p.originCrew]
model=if hash and(C.womanModel(hash)or C.members[hash]or Ambient[id]or gang and gang.models and table.find(gang.models,hash))then hash else backup
return true,"Calling "..name(p).."."
end
local function fail(reason,message)
log("Bodyguard / "..tostring(reason))
g.clear()
notify("Bodyguard",message or "Could not join you. Try again in an open area.")
end
local height,normal,out=buffer.create(4),buffer.create(16),buffer.create(16)
local function floorAt(x,y,z)
buffer.writef32(normal,8,0)
buffer.writef32(height,0,-50000)
if call("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD","v3,buf,buf->b",x,y,z+2,height,normal)==true then
local nz=buffer.readf32(normal,8)
if nz>=.85 and nz<1.01 then return buffer.readf32(height,0)end
end
end
local function clear(x,y,z,inside,allowRoad)
local floor=floorAt(x,y,z)
if not floor or not(floor>=z-2.2 and floor<=z+.55)then return nil,"ground" end
local road=call("PATH::IS_POINT_ON_ROAD","v3->b",x,y,floor)
if road~=false and not(road==true and allowRoad and not rt.car)then return nil,"road" end
if call("INTERIOR::GET_INTERIOR_AT_COORDS","v3->i32",x,y,floor+.85)~=inside then return nil,"interior" end
buffer.writef32(height,0,50000)
local wet=call("WATER::GET_WATER_HEIGHT_NO_WAVES","v3,buf->b",x,y,floor+.5,height)
if wet~=false and not(wet==true and buffer.readf32(height,0)<floor-.1)then return nil,"water" end
local car=call("VEHICLE::GET_CLOSEST_VEHICLE","v3,f32,u64,i32->h",x,y,floor,if road then 16 else 4,0,0)
if car~=zero then return nil,"vehicle" end
if call("PED::GET_CLOSEST_PED","v3,f32,b,b,buf,b,b,b,b->b",x,y,floor,2.65,true,true,out,true,true,true,true)~=false then
return nil,"occupied"
end
for k=0,3 do
local a=k*math.pi/2
local side=floorAt(x+.68*math.cos(a),y+.68*math.sin(a),floor)
if not side or not(math.abs(side-floor)<=.35)then return nil,"edge" end
end
return floor
end
local function spot(round)
local x,y,z=pos(me)
if not z or call("ENTITY::IS_ENTITY_IN_WATER","h->b",me)~=false
or call("ENTITY::IS_ENTITY_IN_AIR","h->b",me)~=false then return nil,nil,nil,"player" end
local inside=call("INTERIOR::GET_INTERIOR_AT_COORDS","v3->i32",x,y,z)
if type(inside)~="number" then return nil,nil,nil,"interior" end
local u,v=call("ENTITY::GET_ENTITY_FORWARD_VECTOR","h->v3",me)
local back=if type(u)=="number" and type(v)=="number" then math.atan2(-v,-u)else 0
local why
for i=0,4 do
local n=round*5+i
local angle=back+n*2.399963
local r=4.6+(n%4)*1.47
local a,b=x+r*math.cos(angle),y+r*math.sin(angle)
local floor,reason=clear(a,b,z,inside,round>=2)
if floor then return a,b,floor end
why=reason
end
if round%3==0 then call("STREAMING::REQUEST_COLLISION_AT_COORD","v3->",x,y,z)end
return nil,nil,nil,why
end
local function inVehicle(h,entering)
return ped("IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",h,entering,false,false)
end
local function ready(h)
return dead(me)==false and ped("IS_PED_A_PLAYER","h->b",h)==false
and ped("IS_PED_INCAPACITATED","h->b",me)==false and ped("IS_PED_INCAPACITATED","h->b",h)==false
and call("TASK::IS_PED_IN_WRITHE","h->b",h)==false and ped("IS_PED_RAGDOLL","h->b",h)==false
end
local function follow(a)
a.guardFight,a.against,a.nextTask,a.protecting,a.supportAt,a.flightAt=nil,nil,nil,nil,nil,nil
ped("_SET_ENABLE_BUDDY_MODE","h,b->",a.h,true)
end
local function resist(a)
local h=a.h
if w.t<(a.resistAt or 0)or a.guardFight or a.moving
or ped("_IS_PED_INTIMIDATED","h->b",h)~=true or not ready(h)
or inVehicle(h,true)~=false or ped("IS_PED_IN_COMBAT","h,h->b",h,zero)~=false then return end
a.resistAt=w.t+2
ped("_SET_ROBBERY_IGNORES_PED","h,b->",h,true)
call("TASK::_EASE_PED_OUT_OF_INTIMIDATED_TASK","h,b->",h,true)
ped("_SET_ENABLE_BUDDY_MODE","h,b->",h,true)
end
local function freeOnFoot(a)
local h=a.h
if not ready(h)
or inVehicle(h,true)~=false or inVehicle(me,true)~=false
or ped("IS_PED_GETTING_INTO_A_VEHICLE","h->b",h)==true
or ped("IS_PED_GETTING_INTO_A_VEHICLE","h->b",me)==true
or call("TASK::IS_PED_GETTING_UP","h->b",h)~=false
or ped("_IS_PED_INTIMIDATED","h->b",h)~=false
or ped("IS_PED_FLEEING","h->b",h)~=false
or ped("IS_PED_IN_COMBAT","h,h->b",h,zero)~=false
or ped("IS_PED_SHOOTING","h->b",h)~=false
or ped("IS_PED_IN_MELEE_COMBAT","h->b",h)~=false then return false end
local function opponent(target)
return target~=me and target~=h and exists(target)and dead(target)~=true
end
return not opponent(ped("GET_CURRENT_TARGET_FOR_PED","h->h",h))
and not opponent(ped("GET_MELEE_TARGET_FOR_PED","h->h",h))
end
local function jog(a,x,y,d)
if d<5^2 or a.guardFight or a.against then a.stride=nil return end
local s=a.stride
if not s then
a.stride={x=x,y=y,gap=math.sqrt(d),check=w.t+.75}
return
end
if w.t<s.check then return end
local gap=math.sqrt(d)
local moving=(x-s.x)^2+(y-s.y)^2>=.6^2
local keepingUp=moving and gap<=s.gap+(if gap>=10 then .15 else 1)
s.x,s.y,s.gap,s.check=x,y,gap,w.t+.75
if keepingUp or(s.sent and w.t-s.sent<(if moving then 8 else 3))or not freeOnFoot(a)then return end
if w.t>=(a.repairAt or 0)then
local group,_,added=party(a.h,a,true)
if group and(added or group~=a.party)then
local rel=ped("GET_PED_RELATIONSHIP_GROUP_HASH","h->u32",me)
if type(rel)=="number" and rel~=0 and rel~=0x252FF97D then
ped("SET_PED_RELATIONSHIP_GROUP_DEFAULT_HASH","h,u32->",a.h,rel)
ped("SET_PED_RELATIONSHIP_GROUP_HASH","h,u32->",a.h,rel)
end
ped("SET_PED_CAN_TELEPORT_TO_GROUP_LEADER","h,h,b->",a.h,group,true)
ped("_BUDDY_ADD_PED","h,h->",me,a.h)
ped("_SET_ENABLE_BUDDY_MODE","h,b->",a.h,true)
end
a.party=group
a.repairAt=if not group then w.t+12 else nil
end
call("TASK::TASK_GO_TO_ENTITY","h,h,i32,f32,f32->",a.h,me,10000,2.4,2.0)
s.sent=w.t
end
local function passenger(car)
local n=call("VEHICLE::GET_VEHICLE_MAX_NUMBER_OF_PASSENGERS","h->i32",car)
if type(n)~="number" or n%1~=0 or n<1 then return end
local id=call("ENTITY::GET_ENTITY_MODEL","h->u64",car)
if type(id)=="string" then
local total=call("VEHICLE::GET_VEHICLE_MODEL_NUMBER_OF_SEATS","u64->i32",id)
if type(total)=="number" then
if total<2 or total%1~=0 then return end
n=math.min(n,total-1)
end
if call("VEHICLE::IS_THIS_MODEL_A_BICYCLE","u64->b",id)==true then return end
if call("VEHICLE::IS_THIS_MODEL_A_BIKE","u64->b",id)==true then n=1 end
end
for seat=0,math.min(n,7)-1 do
if call("VEHICLE::IS_VEHICLE_SEAT_FREE","h,i32->b",car,seat)==true
and call("VEHICLE::GET_PED_IN_VEHICLE_SEAT","h,i32->h",car,seat)==zero then return seat end
end
end
local function sitting(h,car)
if ped("IS_PED_SITTING_IN_VEHICLE","h,h->b",h,car)==true then return true end
if inVehicle(h,false)~=true then return false end
local id=call("ENTITY::GET_ENTITY_MODEL","h->u64",car)
return type(id)=="string" and call("VEHICLE::IS_THIS_MODEL_A_BIKE","u64->b",id)==true
and ped("IS_PED_GETTING_INTO_A_VEHICLE","h->b",h)==false
and ped("GET_VEHICLE_PED_IS_USING","h,b->h",h,false)==car
end
local function leave(a,r)
local h=a.h
if exists(r.car)and sitting(h,r.car)then
if w.t>=(r.exitAt or 0)and ready(h)then
local speed=call("ENTITY::GET_ENTITY_SPEED","h->f32",r.car)
if type(speed)=="number" and speed>=0 and speed<2 then
call("TASK::TASK_LEAVE_ANY_VEHICLE","h,i32,i32->",h,0,0)
r.exitAt=w.t+4
end
end
return
end
if inVehicle(h,false)~=false then return end
if r.sent and not r.aboard and ready(h)then call("TASK::CLEAR_PED_TASKS","h,b->",h,true)end
a.ride,a.moving,a.rideScan=nil,nil,nil
follow(a)
end
local function ride(a,d)
local h,car,r=a.h,rt.car,a.ride
if r and r.car~=car then
if car and sitting(h,car)then a.ride={car=car,aboard=true}
else leave(a,r)end
return
end
if not car then return end
if a.trip~=car then a.trip,a.rideScan,a.behind=car,nil,nil end
a.behind=if d>=24^2 then a.behind or w.t+2 else nil
if dead(car)~=false or not sitting(me,car)then
if r and inVehicle(me,true)==false then leave(a,r)end
return
end
if sitting(h,car)then
if not r or not r.aboard then
a.ride={car=car,aboard=true}
if a.guardFight or a.moving then follow(a)end
a.moving=nil
end
return
end
if r and r.sent then
local occupant=call("VEHICLE::GET_PED_IN_VEHICLE_SEAT","h,i32->h",car,r.seat)
if occupant==h then return end
if occupant~=zero then leave(a,r)return end
if d<24^2 and w.t<r.untilAt then return end
end
if w.t<(a.rideScan or 0)then return end
if inVehicle(h,true)~=false or ped("IS_PED_GETTING_INTO_A_VEHICLE","h->b",h)==true then return end
if r and r.aboard then a.ride=nil r=nil end
if r and w.t<r.catchAt then return end
a.rideScan=w.t+.7
if not ready(h)then return end
local seat=passenger(car)
if not seat then
if r and w.t>=r.untilAt then leave(a,r)end
return
end
if not r then
if a.guardFight then follow(a)end
r={car=car,catchAt=a.behind or w.t+2,untilAt=w.t+7}
a.ride=r
if d<24^2 then
r.sent,r.seat=true,seat
call("TASK::TASK_ENTER_VEHICLE","h,h,i32,i32,f32,i32->",h,car,7000,seat,2.0,0)
return
end
if w.t<r.catchAt then return end
end
ped("SET_PED_INTO_VEHICLE","h,h,i32->",h,car,seat)
r.catchAt=w.t+1
a.moving=true
end
local function recall(a)
local h,car=a.h,rt.car
local x,y,z=pos(h)
if a.prone or a.needsAid or a.aidCheck then a.awayHP=nil a.far=nil a.moving=nil a.stride=nil return end
if not z then return end
local d=(x-rt.x)^2+(y-rt.y)^2+(z-rt.z)^2
a.awayHP=if d>=35^2 then call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)else nil
if car or a.ride then
if a.moving and d<15^2 and inVehicle(h,false)==true then follow(a)a.moving=nil end
a.far,a.search,a.stride=nil,nil,nil
ride(a,d)
return
end
a.rideScan,a.trip,a.behind=nil,nil,nil
resist(a)
if not(d>=55^2)then
if a.moving and d<15^2 and not a.guardFight and not a.against then follow(a)end
a.far=nil a.moving=nil a.search=nil
jog(a,x,y,d)
return
end
a.stride=nil
a.far=a.far or w.t+2
if w.t<a.far then return end
a.far=w.t+1 a.moving=nil
if not ready(h)or inVehicle(h,true)~=false or inVehicle(me,true)~=false then return end
x,y,z=spot(a.search or 0)
a.search=(a.search or 0)+1
if z then
call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",h,x,y,z+.85,false,false,false,0)
a.moving=true
end
end
function g.tick(dt)
if not who and not dir then return end
if rt.guard then
delay-=dt
if delay>0 then return end
delay=.25
local h=rt.guard.h
if me~=rt.me or not reserve(who)then g.clear()return end
local a=rt.guard
local present=call("ENTITY::DOES_ENTITY_EXIST","h->b",h)
if present==nil then return end
if present==false and type(a.awayHP)=="number" and a.awayHP>0 then
a.missing=a.missing or w.t+2
if w.t>=a.missing then
dir:untrack(h)
rejoin={hp=a.awayHP,usedAid=a.usedAid,warned=a.warned,lastJob=a.lastJob}
rt.guard=nil
end
return
end
a.missing=nil
local id=present and call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
if id==nil then return end
if h==me or type(id)~="string" or id:upper()~=model:upper()then g.clear()return end
local gone=dead(h)
if gone then g.clear()return end
if gone~=false then return end
local was=a.needsAid
a.needsAid=people.downed(h,a)and ped("IS_PED_INCAPACITATED","h->b",h)==true
if a.aidCheck then
if w.t>=a.aidCheck then
a.aidCheck=nil
notify("Bodyguard","No recovery confirmed. Keep them safe.")
elseif not a.needsAid and nearby(a,6)and ped("IS_PED_INCAPACITATED","h->b",h)==false
and call("TASK::IS_PED_IN_WRITHE","h->b",h)==false then
a.aidCheck=nil
local hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
local maximum=ped("GET_PED_MAX_HEALTH","h->i32",h)
if type(hp)=="number" and type(maximum)=="number" and hp>0 and hp<maximum/2 then
setHP(h,math.floor(maximum/2))
end
people.memory.aid(who)
rt.dirtyAt=w.t
notify("Bodyguard",name(who).." is back on their feet.")
end
elseif a.needsAid and not was and not a.usedAid and not a.warned then
a.warned=true
notify("Bodyguard",name(who).." is down. Move close and open Crew / Roster for first aid.")
end
recall(a)
return
end
if who and(me~=rt.me or not exists(me)or not reserve(who))then who=nil end
if not who and(not dir or dir:pending_count()==0)then g.clear()return end
dir=dir or NPC.Director.new({auto_cleanup_on_unload=false})
if not reply and dir:pending_count()==0 then
if rejoin and(rt.car or inVehicle(me,true)~=false)then return end
if call("STREAMING::HAS_MODEL_LOADED","u64->b",model)~=true then
if not stream then call("STREAMING::REQUEST_MODEL","u64->",model)stream=0 end
stream+=dt
if stream>=3.5 then
if model==backup then fail("Model unavailable")return end
call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",model)
stream=nil model=backup
end
return
end
retry-=dt
if retry>0 then return end
local x,y,z,reason=spot(pass)
if not z then
pass+=1
retry=.32
if pass>=9 then
if rejoin then pass,retry=0,3 else fail("No free space / "..tostring(reason))end
end
return
end
pass,retry,stream=0,0,nil
dir:spawn_async({model=model,x=x,y=y,z=z,snap_ground=false,search_radius=2,
async_candidates=if rt.asyncCandidates or closest then candidates else nil,behavior="none",timeout_ms=3500},
function(h,err)reply={h,err}end)
end
if not reply then dir:tick(dt)end
if not reply then return end
local h,err=reply[1],reply[2]
if not who then g.clear()return end
if not h then
reply=nil
if model~=backup and err~="spawned ped did not arrive before timeout" and err~="Occupied" then model=backup return end
fail(err)return
end
if w.t<(reply.poll or 0)then return end
reply.poll=w.t+.25
reply.deadline=reply.deadline or w.t+2.5
if not owned(h)or not reply.askAt and enlisted(h)then dir:untrack(h)reply=nil fail("Occupied")return end
local gone=dead(h)
if gone then dir:untrack(h)reply=nil fail("Dead on arrival")return end
local ready,reason=false,"life check"
if gone==false then ready,reason=join(h,reply)end
if not ready then
if w.t>=reply.deadline then fail("Could not confirm "..reason,"Could not confirm a friendly escort. Try calling again.")end
return
end
rt.guard={h=h,identity=who,owner=C.player,post="Bodyguard",model=model:upper(),crewSite=0,lastJob=w.jobs,
party=reply.party,repairAt=if not reply.party then w.t+12 else nil}
reply=nil
delay=.25
bonuses(h)
if rejoin then
local hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
if type(hp)=="number" and hp>rejoin.hp then setHP(h,rejoin.hp)end
rt.guard.usedAid,rt.guard.warned,rt.guard.lastJob=rejoin.usedAid,rejoin.warned,rejoin.lastJob
rejoin=nil
end
people.guard(rt.guard,false)
notify("Bodyguard",name(who).." joined you.")
end
return g
end
end)()

local CrewName=(function()
local Name={}
local limit=22
local rows={"1234567890","QWERTYUIOP","ASDFGHJKL'","ZXCVBNM-.,","!@$&()_+?="}
local actions={"Case","Space","Backspace","Cancel","Save"}
local last=#rows+1
local keys={}
for i=1,26 do
local k=string.char(64+i)
table.insert(keys,{k,k:lower(),k})
end
local shiftedDigits={[0]=")",[1]="!",[2]="@",[4]="$",[7]="&",[9]="("}
for i=0,9 do
local k=tostring(i)
table.insert(keys,{k,k,shiftedDigits[i]})
table.insert(keys,{"NUMPAD"..k,k,k})
end
for _,key in ipairs({{"SPACE"," "," "},{"APOSTROPHE","'"},{"MINUS","-","_"},
{"COMMA",","},{"PERIOD","."},{"EQUALS","=","+"},{"SLASH",nil,"?"}})do
table.insert(keys,key)
end

function Name.clean(value)
if type(value)~="string" then return "" end
local s=value:gsub("[^%w '.,!@$&()_+?=%-]",""):gsub(" +"," "):gsub("^ ","")
return(s:sub(1,limit):gsub(" $",""))
end

function Name.open(currentName)
return{text=if currentName=="Your crew" then "" else Name.clean(currentName),
row=2,col=1,upper=true}
end

local function edit(s,key)
if key=="Cancel" then return false end
if key=="Save" then
local text=Name.clean(s.text)
if text~="" then return text end
s.warning="Enter a crew name first"
elseif key=="Case" then s.upper=not s.upper
elseif key=="Backspace" then
s.text=s.text:sub(1,-2)
s.warning=nil
else
if key=="Space" then key=" " end
if key==" " and(s.text=="" or s.text:sub(-1)==" ")then return nil end
if#s.text>=limit then
s.warning="Name is full"
else
s.text..=key
s.warning=nil
end
end
return nil
end

local function keyAt(s,row,col)
if row==last then return actions[col]end
local key=rows[row]:sub(col,col)
return if s.upper then key else key:lower()
end

function Name.input(s,input,dx,dy,enter,gamepad)
local pressed=input.just_pressed
if pressed("ESC")then return false end
if pressed("BACKSPACE")or pressed("DELETE")then return edit(s,"Backspace")end
if not input.is_down("CTRL")and not input.is_down("ALT")then
local shifted=input.is_down("SHIFT")
for _,key in ipairs(keys)do
if pressed(key[1])then
local ch=if shifted then key[3]else key[2]
if ch then edit(s,ch)end
end
end
end
if enter then
return edit(s,if gamepad then keyAt(s,s.row,s.col)else "Save")
end
local row=(s.row-1+dy)%last+1
if row==last and s.row~=last then
s.side=(s.col-1)%2
s.col=math.ceil(s.col/2)
elseif row~=last and s.row==last then
s.col=2*s.col-1+s.side
end
s.row=row
s.col=(s.col-1+dx)%(if row==last then#actions else#rows[row])+1
return nil
end

function Name.draw(s,rect,dot,line,label,paragraph,face,heading,colors,night,rule,white,muted,pink,mint,lilac)
local x,w=120,1200
label("Crew name",x,137,300,white,heading(31))
label(s.warning or "Type a name or select keys below",x+310,152,w-310,
if s.warning then pink else muted,face(20),1)
rect(x,192,w,80,rule,17,.56)
label(if s.text=="" then "Your crew" else s.text,x+24,209,w-200,
if s.text=="" then muted else white,face(39,true))
label(tostring(#s.text).." / "..limit,x+w-144,220,120,
if#s.text==limit then pink else muted,face(20,true),1)
local letters,commands=face(28,true),heading(29)
for row=1,last do
local command=row==last
local count=if command then#actions else#rows[row]
local step=(w+8)/count
local y=296+(row-1)*74+(if command then 12 else 0)
for col=1,count do
local key=keyAt(s,row,col)
local selected=row==s.row and col==s.col
local left=x+(col-1)*step
rect(left,y,step-8,64,if selected then{.086,.427,.859}else rule,13,if selected then 1 elseif command then .4 else .66)
local color=if selected then white elseif key=="Save" then mint
elseif command then lilac else white
label(key,left+8,y+16,step-24,color,if command then commands else letters,.5)
end
end
end

return Name
end)()

local Crew=(function()
return function(C,S)
local M={limit=12}
local wage,signing=8,50
local crew=C.player
local function name(p)
return if S.displayName then S.displayName(p)else p.name
end
local function manager(b)
if b.owner==crew and b.head.originCrew and not b.head.fallen then return b.head end
return nil
end
function M.find(w,id)
for n,p in ipairs(w.crew or{})do if p.uid==id then return p,0,n end end
for i,b in ipairs(w.bases)do if b.head.uid==id and manager(b)then return b.head,i end end
return nil
end
function M.list(w)
local rows={}
for _,p in ipairs(w.crew or{})do table.insert(rows,{person=p,site=0})end
for i,b in ipairs(w.bases)do
if manager(b)then table.insert(rows,{person=b.head,site=i})end
end
table.sort(rows,function(a,b)return a.person.uid<b.person.uid end)
return rows
end

local function busy(w,i)
return(w.war and w.war.site==i)or(w.plan and w.plan.site==i)or(w.claim and w.claim.site==i)
end
local function present(id)return S.stillHere and S.stillHere(id)end
local function candidate(w,r)
if not r or not r.uid or r.uid<=0 or r.status=="Dead" or r.status=="Wounded" or r.waiting then
return nil,"Unavailable."
end
local id,owner=r.uid,r.owner
local civil=owner=="Civilian"
local bond
if civil then
if r.role~="Local" or not r.name or r.name=="" or r.name=="Stranger" or r.name=="Club dancer" then
return nil,"Only named locals can join."
end
if r.status~="Met" then return nil,"Meet this person first." end
if S.hostile and S.hostile(id)then return nil,"They still hold a grudge." end
else
if owner==crew then
return nil,if r.status=="Departed" then "Left your crew." else "Already in your crew."
end
if not w.families[owner]then return nil,"Unavailable." end
bond=S.peaceful and S.peaceful(id)
if not bond then return nil,"Make peace at a reunion first." end
end
if w.job and w.job.uid==id or w.event and(w.event.person==id or w.event.friend==id)
or not civil and present(id)then return nil,"Wait until the encounter ends." end
local count=0
for _,p in ipairs(w.crew or{})do
if p.uid==id then return nil,"Already in your crew." end
count+=1
end
local pool,slot
for i,b in ipairs(w.bases)do
if b.head.uid==id then return nil,"Already holds a senior post." end
if manager(b)then count+=1 end
for n,p in ipairs(b.vets or{})do
if p.uid~=id then continue end
if b.owner~=owner or busy(w,i)or pool then return nil,"Still on duty." end
pool,slot=b.vets,n
end
end
if count>=M.limit then return nil,"Your crew is full." end
for n,p in ipairs(w.displaced or{})do
if p.uid~=id then continue end
if p.family~=owner or pool then return nil,"Still on duty." end
pool,slot=w.displaced,n
end
if not civil and not pool then return nil,"No longer in touch." end
local p=if pool then pool[slot]else S.identity(w,owner,id)
if p.fallen or p.due then return nil,"Unavailable." end
return p,nil,pool,slot,if bond=="Ally" then 2 else 1
end
function M.offer(w,r)
local p,reason,_,_,trust=candidate(w,r)
if not p then return nil,reason end
local preview=table.clone(p)
preview.originCrew=r.owner
preview.trust=trust
if r.owner=="Civilian" then preview.name=r.name end
return preview
end
local function reserve(w,p,why)
w.crew=w.crew or{}
table.insert(w.crew,p)
if S.onCrew then S.onCrew(p,0,why)end
end
local function say(w,text)
S.say(w,"Crew",text)
return true,text
end
function M.hire(w,r)
local p,why,pool,n,trust=candidate(w,r)
if not p then return false,why end
if pool then
table.remove(pool,n)
if pool==w.displaced and#pool==0 then w.displaced=nil end
else p.name=r.name end
S.forgetLocal(w,p.uid)
p.originCrew=r.owner
p.trust=trust
p.trustProgress=nil
if p.look then p.guardModel=p.look end
if S.hired then S.hired(p)elseif S.retireRival then S.retireRival(p)end
p.family,p.origin,p.look,p.tier,p.grudge=nil,nil,nil,nil,0
p.oldRank,p.rankAt=nil,nil
reserve(w,p,"Joined")
w.signingFees=(w.signingFees or 0)+signing
return say(w,name(p).." joined. $"..signing.." from operation income, then $"..wage.." per cycle.")
end
function M.release(w,id)
local p,_,n=M.find(w,id)
if not p then return false,"Select a recruit." end
if not n then return false,"Recall this manager first." end
if present(id)then return false,"Wait until the encounter ends." end
table.remove(w.crew,n)
if S.onCrew then S.onCrew(p,0,"Released")end
return say(w,name(p).." left your crew.")
end
function M.protected(w,i)
return w.hq==i and w.bases[i]~=nil and w.bases[i].owner==crew
end
function M.homeWait(w)
local minutes=math.ceil(((w.homeMoveAt or 0)-w.world)/60)
if minutes>0 then return string.format("%dh %02dm",math.floor(minutes/60),minutes%60)end
return nil
end
function M.homeBlock(w,i)
local b=w.bases[i]
if not b or b.owner~=crew or C.sites[i].retired then return "Choose an owned site." end
if w.hq==i then return "Already home." end
if w.war and w.war.site==i then return "Raid in progress here." end
if w.plan and w.plan.site==i then return "A raid is scheduled here." end
if busy(w,i)or w.hq and busy(w,w.hq)then return "Wait for the handoff or raid to end." end
local wait=M.homeWait(w)
return if wait then "Home can move in "..wait.."." else nil
end
function M.home(w,i)
local why=M.homeBlock(w,i)
if why then return false,why end
w.hq=i
w.homeMoveAt=w.world+86400
return say(w,C.sites[i].label.." is now home.")
end

local function locked(w,i)
local b=w.bases[i]
if not b or b.owner~=crew then return "Choose an owned site." end
if busy(w,i)then return "Wait until the raid ends." end
if present(b.head.uid)then return "Leave the site before changing managers." end
return nil
end
function M.relief(b)
for n,p in ipairs(b.vets or{})do if p.relief then return p,n end end
return nil
end
local function relieve(w,i)
local b=w.bases[i]
local replacement,n=M.relief(b)
if n then table.remove(b.vets,n)end
S.city.track(w,i)
b.head=replacement or S.newMember(w,crew)
b.head.relief=nil
S.city.track(w,i)
if S.onPromotion then S.onPromotion(i,b.head,"Foreman")end
end
function M.defect(w,r)
local id=r.uid
if r.dead then return false end
if present(id)then return nil end
local p,from,n=M.find(w,id)
local at=if from and from>0 then from else r.leaveSite
if not C.sites[at]then at=w.hq or S.land(w,crew)[1]end
if busy(w,at)then return nil end
local base,site=w.bases[at],C.sites[at]
if base and base.owner==crew then p=p or S.roster(w,at,id)end
if p and p.fallen then return false end
local prior=(p and p.originCrew)or r.priorCrew or(site and site.owner)
local to,best,home
for i,b in ipairs(w.bases)do
if b.owner==crew or b.vacantUntil then continue end
if S.roster(w,i,id)then return false end
if b.head.due or b.tasks or busy(w,i)then continue end
local q=C.sites[i]
local d=if site then(site.x-q.x)^2+(site.y-q.y)^2 else i
local original=b.owner==prior
if not to or original and not home or original==home and d<best then
to,best,home=i,d,original
end
end
if not to then return nil end
local target=w.bases[to]
local full=target.vets and#target.vets>=8
if full and w.displaced and#w.displaced>=18 then return nil end
if not p then
p=S.identity(w,crew,id,nil,nil,nil,r.name)
p.trait=r.leaveTrait or p.trait
elseif n then table.remove(w.crew,n)
elseif base.head.uid==id then relieve(w,at)
else S.replace(w,at,id)end
if p.originCrew=="Civilian" then p.recruited=true end
p.originCrew,p.trust,p.trustProgress,p.relief=nil,nil,nil,nil
p.look,p.grudge,p.hurtAt=r.leaveModel or p.look,math.max(1,p.grudge),w.t
if full then p=S.displace(w,at,p,target.owner)else S.contact(w,to,p)end
S.say(w,"Crew",name(p).." defected to "..C.groups[target.owner].label..".")
return p,to
end
function M.assign(w,id,i)
local p,from,n=M.find(w,id)
if not p then return false,"Select a recruit." end
if from==i then return false,"Already managing this site." end
local why=locked(w,i)or(from>0 and locked(w,from))
if why then return false,why end
if present(id)then return false,"Let this person leave the scene first." end
if from>0 then relieve(w,from)else table.remove(w.crew,n)end
local b=w.bases[i]
local prior=b.head
S.city.track(w,i)
b.head=p
S.city.track(w,i)
if prior.originCrew then
if not prior.fallen then reserve(w,prior,"Reserve")end
elseif not prior.due then
for _,q in ipairs(b.vets or{})do q.relief=nil end
prior.relief=true
S.contact(w,i,prior)
end
if S.onCrew then S.onCrew(p,i,"Manager")end
return say(w,name(p).." now runs "..C.sites[i].label..".")
end
function M.recall(w,i)
local why=locked(w,i)
if why then return false,why end
local p=manager(w.bases[i])
if not p then return false,"No manager assigned." end
relieve(w,i)
reserve(w,p,"Reserve")
return say(w,name(p).." returned to reserve.")
end
function M.lost(w,i)
if w.hq==i then w.hq=nil w.homeMoveAt=nil end
local p=manager(w.bases[i])
if p then reserve(w,p,"Reserve")end
end
function M.dead(w,id)
local p,_,n=M.find(w,id)
if p then
p.fallen=true
if n then table.remove(w.crew,n)end
end
end

function M.guardHealth(p)
local base=if p.trait=="Loyal" then 3 else 2
return base+(math.clamp(p.trust or 1,1,5)-1)*.25
end
function M.guardAim(p)
return if p.trait=="Bold" then 100 else 60+7*(math.clamp(p.trust or 1,1,5)-1)
end
function M.role(p)
local level=(p.trust or 1)-1
if p.trait=="Resourceful" then
return p.trait,15+level,level
elseif p.trait=="Cautious" or p.trait=="Loyal" then
return p.trait,10+level,4+level
end
return p.trait,5+level,8+level
end
function M.personal(w,p,defending)
if not p or p.due then return 0 end
local n=math.min(4,p.wins or 0)
if p.trait=="Bold" then n+=2 end
if defending and p.trait=="Loyal" then n+=4 end
if p.hurtAt and not p.lastWin and w.t-p.hurtAt<300 then n-=4 end
return n
end
function M.output(w,i,p)
local extra,points=0,0
if p and p.originCrew and not p.fallen then
local _,money,defense=M.role(p)
extra,points=money,defense
end
return C.sites[i].rate+extra,points+(if M.protected(w,i)then 4 else 0)
end
function M.rate(w,i)
local rate=M.output(w,i,manager(w.bases[i]))
return rate
end
function M.budget(w,preview)
local idle=#(w.crew or{})+(if preview then 1 else 0)
local count,gross=idle,0
for i,b in ipairs(w.bases)do
if b.owner~=crew or C.sites[i].retired then continue end
if manager(b)then count+=1 end
if not b.vacantUntil and not b.tasks then gross+=M.rate(w,i)end
end
local wages=count*wage
local net=math.max(0,gross-wages)
local fees=(w.signingFees or 0)+(if preview then signing else 0)
return{gross=gross,count=count,reserves=idle,wages=wages,net=net,fees=fees,
next=math.max(0,net-fees),wage=wage,signing=signing}
end
function M.takeHome(w,gross,period,cycles,wages)
if gross<=0 then return 0 end
local rate=gross/cycles
local fresh=if w.wagePeriod then math.clamp(period-w.wagePeriod,0,cycles)else cycles
local net=rate*(cycles-fresh)
if fresh<cycles and period>=w.wagePeriod then
local left=w.wageLeft or 0
net-=math.min(rate,left)
w.wageLeft=if left>rate then left-rate else nil
end
if fresh>0 then
local cost=wages or M.budget(w).wages
net+=math.max(0,rate-cost)*fresh
w.wageLeft=if cost>rate then cost-rate else nil
w.wagePeriod=period
end
local fees=w.signingFees or 0
w.signingFees=if fees>net then fees-net else nil
return math.max(0,net-fees)
end
function M.defense(w,i)
local b=w.bases[i]
if b.owner~=crew then return 0 end
local _,points=M.output(w,i,manager(b))
return points
end
function M.paid(w,i,elapsed)
local p=manager(w.bases[i])
if not p then return end
local progress=(p.trustProgress or 0)+elapsed*(if w.hq==i then 2 else 1)
p.trust=math.min(5,p.trust+math.floor(progress/4))
p.trustProgress=if p.trust<5 and progress%4>0 then progress%4 else nil
if p.trust>=3 and not p.nickname and S.trusted then S.trusted(p)end
end
function M.accrue(w,i,first,elapsed,changes)
local p=manager(w.bases[i])
local amount=0
for phase=1,5 do
local span=elapsed
if phase<5 and p and p.trust<5 then
local step=if w.hq==i then 2 else 1
span=math.clamp(math.ceil((4-(p.trustProgress or 0))/step),1,elapsed)
end
local rate=M.rate(w,i)
changes[first]=(changes[first]or 0)+rate
first+=span
changes[first]=(changes[first]or 0)-rate
amount+=rate*span
M.paid(w,i,span)
elapsed-=span
if elapsed<=0 then break end
end
return amount
end
function M.settle(w,changes)
local dates={}
for period in pairs(changes)do table.insert(dates,period)end
table.sort(dates)
local rate,net=0,0
local wages=M.budget(w).wages
for k=1,#dates-1 do
local date,after=dates[k],dates[k+1]
rate+=changes[date]
local cycles=after-date
if rate>0 then net+=M.takeHome(w,rate*cycles,after-1,cycles,wages)end
end
return net
end
return M
end
end)()

return{economy=Economy,familyView=FamilyView,world=World,venues=Venues,districts=Districts,tips=Tips,encounters=Encounters,ownership=Ownership,notices=Notices,figure=Figure,journal=Journal,given=GivenNames,bodyguard=Bodyguard,crewName=CrewName,crew=Crew}
