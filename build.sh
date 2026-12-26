#!/usr/bin/env bash
# Builds Perpetuity for PengVIn into dist/ and refreshes scripts/ and licenses/: the original scripts from upstream/ with the changes below, plus the Linux library.
# Needs bash, python3, node, a C++20 compiler and Rust.
set -euo pipefail
W=$(cd "$(dirname "$0")" && pwd); B=$W/build; D=$W/dist/perpetuity
rm -rf "$B" "$W/dist"; mkdir -p "$B" "$D/scripts"; cp -a "$W/upstream/source" "$B/source"; rm -rf "$B/source/release"
S=$B/source/src
replace() { # file old new: exactly one match, or stop
  python3 -I - "$S/$1" "$2" "$3" <<'P'
import sys
p,a,n=sys.argv[1:]; t=open(p,encoding='utf-8',newline='').read(); assert t.count(a)==1,(p,a,t.count(a))
open(p,'w',encoding='utf-8',newline='').write(t.replace(a,n))
P
}
# F3 is PengVIn's FPS display
replace config.luau 'key = "F3"' 'key = "F1"'
replace controller.luau '{cfg.key,"F1","F2",' '{cfg.key,"F3","F2",'
replace people.luau 'or "F3"' 'or "F1"'
replace runtime.luau 'Check InPerpetuity.asi and the VISE log.' 'Load a Story Mode save.'
# The "Pay earnings into BuckMe" and panel switches of the mod settings
replace runtime.luau '        events.on("inperpetuity.bank.ready",function(msg)' '        events.on("inperpetuity.settings",function(r)
            if type(r)=="table" and type(r.bank)=="boolean" then cfg.bank=r.bank cfg.fade=r.fade end
        end)
        events.on("inperpetuity.bank.ready",function(msg)'
# The base panel hides after 8 seconds and returns when something changes
replace siteview.luau 'function M.card(w,rt,C,S,cfg,d)' 'local fullCard
function M.card(w,rt,C,S,cfg,d)
    local info=fullCard(w,rt,C,S,cfg,d)
    local s=rt.scene
    if not info or not cfg.fade or info.attackers then return info end
    local key=tostring(info.action)..tostring(info.status)..tostring(info.remaining)
    if s.cardKey~=key then s.cardKey=key s.cardTill=w.t+8 end
    return if w.t<s.cardTill then info else nil
end
function fullCard(w,rt,C,S,cfg,d)'
# After 45 seconds with only the game's own workers at a base, one of them leads it (it could not be taken otherwise)
replace runtime.luau '                if a.staff or a.arrived or (s.owner==CREW' '                if a.staff and w.t-s.since<45 or a.arrived or (s.owner==CREW'
replace runtime.luau '            choice.role="head"
' '            choice.role="head"
            if choice.staff then log("Worker leads / "..s.center.label) end
'
# Defenders left: also people of the owner who fight the player but have no entry in the campaign
replace siteview.luau '        info.remaining=total-n
' '        -- Nobody joins the count once the leader is down.
        s.closed=true
        info.remaining=total-n+(if s.others then s.others() else 0)
'
replace siteview.luau '        guards[uid]=true
        standing+=1
    end
' '        guards[uid]=true
        standing+=1
    end
    standing+=if s.others then s.others() else 0
'
replace localspawns.luau '        function s.probePosts()
' '        local bind,fighters=s.bind,{}
        function s.bind(h,model,x,y,z)
            local row=bind(h,model,x,y,z)
            if not row and s.owner~=C.player and not s.battle and not s.closed and z and not fighters[h] and not s.roster[h] and not Species[model]
                and (x-center.x)^2+(y-center.y)^2<=85^2 and math.abs(z-center.z)<=15 and dead(h)==false
                and call("PED::IS_PED_HUMAN","h->b",h)==true and call("PED::IS_PED_A_PLAYER","h->b",h)==false
                and call("PED::_IS_PED_A_COP","h->b",h)==false and call("PED::IS_PED_IN_COMBAT","h,h->b",h,rt.me)==true then
                -- Only people of this owner and hired guards. Police and bystanders never count.
                local id=call(current,"h->u32",h)
                if belongs(id,s.owner) or id==0xB85C6736 or id==0xB94FC338 then fighters[h]={model=model} end
            end
            return row
        end
        -- People who fight the player here but hold no place in the campaign.
        function s.others()
            local n=0
            for h,row in pairs(fighters) do
                if s.roster[h] or not same(h,row) or dead(h)~=false or call("PED::IS_PED_INCAPACITATED","h->b",h)==true then fighters[h]=nil
                else n+=1 end
            end
            return n
        end
        function s.probePosts()
'
# "Nearby or tracked", a third choice for Options > Operation icons: icons leave the minimap beyond about 150 m unless tracked or picked as waypoint.
# 0x52521B55 is blip_modifier_short_range. The icons use a plain mission style then: the objective style also draws a dot in the world at any distance.
# End-of-line comments go first, the content module is close to the 256 KiB limit.
python3 -I - "$S"/{markers,runtime,controlpass,controller,optics}.luau <<'P'
import re,sys
for p in sys.argv[1:]:
    t=open(p,encoding='utf-8',newline='').read()
    t=re.sub(r'(?m)^([^\n"\x27\[]*\S)[ \t]+-- (?!.*vise-validate)[^\n]*$',r'\1',t)
    open(p,'w',encoding='utf-8',newline='').write(t)
P
python3 -I - "$S/huntparty.luau" <<'P'
import re,sys
p=sys.argv[1]; t=open(p,encoding='utf-8',newline='').read()
t,n=re.subn(r', -- \w+ +(-- vise-validate: model-hash)',r', \1',t); assert n>=8,n
open(p,'w',encoding='utf-8',newline='').write(t)
P
replace markers.luau '    local function stockParent(id)
' '    local near=false
    local function stockParent(id)
'
replace markers.luau '        if id=="Aid" or id=="Encounter" then return objective end
        return if crests[id] and id~="Planned" and id~="War" then property else objective
' '        return if id~="Aid" and id~="Encounter" and crests[id] and id~="Planned" and id~="War" then property elseif near then (if id=="War" or id=="Planned" or id=="Target" then 0x63B83205 else property) else objective
'
replace markers.luau '    function m.update(w,pin,x,y,actor,tx,ty,tz,focus)
' '    local function restyle()
        near=not near
        for _,r in pairs(funerals) do remove(r) end
        table.clear(funerals)
        m.encounter() clearEscort() m.clearLeader() m.resetSites() showZone() radius(0)
        remove(contract) contract=nil
        for _,h in pairs(styles) do if h then pcall(api.style_remove,h) end end
        table.clear(styles)
    end
    local function quiet(w)
        if not near or w.t<(m.q or 0) then return end
        m.q=w.t+.25
        local a,b
        if query("MAP::IS_WAYPOINT_ACTIVE","->b") then a,b=vise.native.call("MAP::_GET_WAYPOINT_COORDS","->v3") end
        local function set(r,keep)
            if not r or not r.id then return end
            local far=not keep and r~=sites[tracked or 0] and not (watch and watch.row==r) and not (a and r.x and (r.x-a)^2+(r.y-b)^2<3600)
            if far~=(r.q==true) then r.q=far query("MAP::BLIP_"..(if far then "ADD" else "REMOVE").."_MODIFIER","i32,u32->b",r.id,0x52521B55) end
        end
        set(contract) set(live) set(mystery) set(escort)
        for _,r in pairs(funerals) do set(r) end
        for i,r in pairs(sites) do
            if r.kind and r.kind~="Operation" and r.kind~="Intel" and stockParent(r.kind)~=property then set(r,r.kind=="War" and w.bases[i].owner==C.player) end
        end
    end
    function m.update(w,pin,x,y,actor,tx,ty,tz,focus)
        if (w.options.near==true)~=near then restyle() end
'
# The game also draws a dot in the world for a search area or war zone, at any distance. "Nearby or tracked" shows the circle only within 150 m of its edge and only on the pause map (0xB170E8AF is blip_modifier_pause_map_only); the icon stays there at any distance.
replace markers.luau '    local function showZone(battle)
' '    local px,py
    local function far(p,r) return near and px and (p.x-px)^2+(p.y-py)^2>(r+150)^2 end
    local function ring(p,r,c)
        local id=tracker:add_radius_blip(p.x,p.y,p.z,r,{style=0x4A60B7C0,color=c})
        if id and near then query("MAP::BLIP_ADD_MODIFIER","i32,u32->b",id,0xB170E8AF) end
        return id
    end
    local function showZone(battle)
        if battle and far(C.sites[battle],cfg.radius) then battle=nil end
'
replace markers.luau 'id=tracker:add_radius_blip(p.x,p.y,p.z,cfg.radius,{style=0x4A60B7C0,color=Nav.COLORS.RED})' 'id=ring(p,cfg.radius,Nav.COLORS.RED)'
replace markers.luau 'id=tracker:add_radius_blip(x,y,z,r,{style=0x4A60B7C0,color=Nav.COLORS.YELLOW})' 'id=ring(p,r,Nav.COLORS.YELLOW)'
replace markers.luau 'Custom plates unavailable. Using stock symbols for tracked sites.' 'Custom plates unavailable.'
replace markers.luau 'Map declined the turf war radius. Keeping the site icon.' 'No war radius on the map.'
replace markers.luau 'Map declined the search radius. Keeping the search pin.' 'No search radius on the map.'
replace markers.luau '        local a=searchArea
' '        local p={x=x,y=y,z=z}
        if r and far(p,r) then r=nil end
        local a=searchArea
'
replace markers.luau '        if (w.options.near==true)~=near then restyle() end
' '        if (w.options.near==true)~=near then restyle() end
        px,py=x,y
'
replace markers.luau '        tracker:tick()
        checkRoute(w.t,x,y)
' '        tracker:tick()
        checkRoute(w.t,x,y)
        pcall(quiet,w)
'
replace options.luau '    w.options.easy=o.easy==true
' '    w.options.easy=o.easy==true
    w.options.near=o.near==true
'
replace options.luau 'if ui.option==2 then o.sites=not o.sites map.resetSites' 'if ui.option==2 then o.near,o.sites=o.sites and not o.near,not o.near map.resetSites'
replace options.luau '{"Operation icons",if o.sites then' '{"Operation icons",if o.near then "Nearby or tracked" elseif o.sites then'
replace options.luau '"Tracked sites and disputes always stay on the game map."' '"Nearby or tracked keeps icons over 150 m away off the minimap, except attacks on your own bases. The pause map keeps them all."'
# Options > Language takes the place of the update check, which belongs to the Windows plugin and its installer. It is the same setting as in PengVIn's mod settings.
python3 -I - "$S/options.luau" "$S/display.luau" <<'P'
import sys
p,d=sys.argv[1:]; t=open(p,encoding='utf-8',newline='').read()
a=t.index('-- A check belongs to the running script'); b=t.index('function M.load(')
t=t[:a]+"""local names={"English","Deutsch","Français","Español","Português (Brasil)"}
function M.updates(vise)
    local u={now=1}
    function u.set(n)
        if names[n] and n~=u.now then u.now=n u.changed=true end
    end
    function u.pick(d)
        local n=(u.now-1+d)%#names+1
        local ok,sent=pcall(vise.events.emit,"inperpetuity.language",{pick=n})
        if ok and sent~=false then u.now=n end
    end
    function u.refresh()
        local changed=u.changed
        u.changed=nil
        return changed
    end
    return u
end
"""+t[b:]
def r(x,y):
    global t
    assert t.count(x)==1,(x,t.count(x)); t=t.replace(x,y)
r('{"Check for updates",u.state,u.hint},','{"Language",names[u.now],"Changes menus, messages, news and letters at once. Your campaign stays as it is. Map labels stay English."},')
r('        v.update=u\n        v.primary=if u.waiting then nil elseif u.state=="Not checked" then "Check" else "Check again"','        v.languages=names\n        v.primary="Choose"')
r('if enter then ui.updates.check() end','if enter or dx~=0 then ui.updates.pick(if dx~=0 then dx else 1) end')
open(p,'w',encoding='utf-8',newline='').write(t)
t=open(d,encoding='utf-8',newline='').read()
a=t.index('        if v.update then\n'); b=t.index('        if v.featureGroups then\n            line(853,nextY+16',a)
t=t[:a]+"""        if v.languages then
            for i,name in ipairs(v.languages) do
                local on,row=name==opt[2],nextY+25+(i-1)*56
                rect(853,row,534,47,if on then focusBlue else tile,11)
                label(name,874,row+10,492,if on then white else body,face(24,on))
            end
            return
        end
"""+t[b:]
r('if v.update and v.update.state=="Update available" then gold else body','body')
open(d,'w',encoding='utf-8',newline='').write(t)
P
# Say in the game when VISE's script storage is nearly full (64 KiB unless vise.ini allows more), before the campaign stops saving
replace notices.luau 'function N.tick(vise,w,rt,ui,notify)
' 'function N.tick(vise,w,rt,ui,notify)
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
'
# Cards always sit above the game's own phone messages in the bottom right corner
replace display.luau 'local bottom=if v.contact or v.ask then 242 else 36' 'local bottom=242'
# The first registration makes VISE patch the game (about 110 ms): do it behind the black loading screen
replace runtime.luau '    local function enableFilter()
        if filterToken or w.t<(rt.nextHook or 0) then return end
        rt.nextHook=w.t+15' '    local function enableFilter(early)
        if filterToken or (not early and w.t<(rt.nextHook or 0)) then return end
        if not early then rt.nextHook=w.t+15 end'
replace runtime.luau '        if not rt.warnedSpawn then' '        if not early and not rt.warnedSpawn then'
replace runtime.luau '            services.waitFor(rt,log,reason)
            if rt.ready then stop() end
            return' '            services.waitFor(rt,log,reason)
            if rt.ready then stop() end
            if not rt.early and reason=="screen faded out" then rt.early=true enableFilter(true) end
            return'
# A fight whose last fighters cannot reach each other never ended: 60 s after the deadline without a casualty it is settled, for the attackers only if no defender is left standing
replace runtime.luau '            local repelled=not raider and a.wave and a.defeated>=a.wave
            if repelled or (raider and cleared) then' '            local repelled=not raider and a.wave and a.defeated>=a.wave
            local tally=a.lost+a.defeated
            if s.tally~=tally or w.t<a.ends or #rt.actors~=sampled or s.wave and s.wave:pending_count()>0 then s.tally,s.still=tally,w.t end
            local stuck=a.wave and w.t-s.still>=60
            if stuck and not repelled then cleared=raider and not front repelled=not cleared end
            if repelled or (raider and cleared) then'
# One playthrough lies in several save files (autosave, saves made by hand): the campaign follows into the one written last
replace runtime.luau '        events.on("inperpetuity.bank.ready",function(msg)' '        events.on("inperpetuity.slots.saved",function(r)
            if slot and type(r)=="table" and r.generation==loadNumber and type(r.slot)=="string" and r.slot:match("^SARC%d%d%d%d$") then rt.follow=r end
        end)
        events.on("inperpetuity.bank.ready",function(msg)'
replace runtime.luau '        if slot then return true end
        retry-=dt' '        if slot then
            local told=rt.follow
            local to=told and told.slot
            if to==slot then
                rt.follow=nil
                pcall(events.emit,"inperpetuity.slots.followed",{generation=loadNumber,load=told.load,slot=to})
            elseif to and w and journal and not journal.loading and not rt.blocked and not rt.awaiting then
                rt.follow=nil
                local from=slot
                slot,detected=to,to
                journal.dirty=true journal.reportsDirty=true rt.newsWritten=false
                if save() then
                    pcall(events.emit,"inperpetuity.slots.followed",{generation=loadNumber,load=told.load,slot=to})
                    log("Campaign follows the save / "..from.." -> "..to)
                else slot,detected=from,from log("Campaign could not follow the save to "..to) end
            end
            return true
        end
        retry-=dt'
replace runtime.luau '            slot,detected,loadNumber,retry,wait=nil,nil,gen,0,0' '            slot,detected,loadNumber,retry,wait=nil,nil,gen,0,0
            rt.follow=nil'
replace runtime.luau '        slot=detected
' '        slot=detected
        rt.follow=nil
'
replace runtime.luau '        local prefix=slot.."."
' ''
replace runtime.luau 'return vise.storage.get(prefix..k)' 'return vise.storage.get(slot.."."..k)'
replace runtime.luau 'vise.storage.set(prefix..k,v)' 'vise.storage.set(slot.."."..k,v)'
# VISE's new peds arrive as hidden mission entities: the crew filter refused every one and left them behind, invisible. A visible mission entity is still refused
replace localspawns.luau '                    if found or call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=false
' '                    if found or (call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)~=false
                            and call("ENTITY::IS_ENTITY_VISIBLE","h->b",h)~=false)
'
# Everything drawn goes through the language chosen in the mod settings (port/lang)
replace display.luau 'local Display={}
' 'local Display={}
local Lang=(if type(vise)=="table" then require else cliModule)(if type(vise)=="table" then "inperpetuity_lang" else "./lib/inperpetuity_lang")
Display.language=Lang.set
'
replace display.luau '    local sw,sh=ui.viewport_size()
    if sw<320' '    ui=Lang.surface(ui) Lang.quiet=nil
    local sw,sh=ui.viewport_size()
    if sw<320'
replace display.luau '        -- Keep family-colored names legible' '        s=Lang.text(s)
        local before=Lang.quiet
        Lang.quiet=true
        -- A translation that is too long gets the small face before it is cut off.
        if Lang.now and width(s,f)>w then f=face(18,true) end
        -- Keep family-colored names legible'
replace display.luau '        draw(start,#s,c)
    end' '        draw(start,#s,c)
        Lang.quiet=before
    end'
replace display.luau '        local n,part=1,""
        local hits' '        local n,part=1,""
        s=Lang.text(s)
        Lang.quiet=true
        local hits'
replace display.luau '        label(part,x,y,w,c,f,align)
        return y+row' '        label(part,x,y,w,c,f,align)
        Lang.quiet=nil
        return y+row'
replace display.luau 'content.inbox(v,' 'content.inbox(Lang.letter(v),'
replace runtime.luau 'cfg.bank=r.bank cfg.fade=r.fade end' 'cfg.bank=r.bank cfg.fade=r.fade Display.language(r.language) ui.updates.set(r.language) end'
node "$B/source/build.cjs" --release
cp "$W/port/lang/"*.luau "$B/source/release/Perpetuity/scripts/lib/"
cp -a "$B/source/release/Perpetuity/scripts/." "$D/scripts/"; cp -a "$W/upstream/source/art/InPerpetuityFonts" "$D/scripts/"
(cd "$W" && RUSTFLAGS="--remap-path-prefix=$W=perpetuity --remap-path-prefix=${CARGO_HOME:-$HOME/.cargo}=cargo --remap-path-prefix=${RUSTUP_HOME:-$HOME/.rustup}=rustup" CARGO_TARGET_DIR=$W/target cargo build --release --locked)
cp "$W/target/release/libperpetuity.so" "$W/mod.toml" "$W/icon.svg" "$D/"; cp "$W/docs/README-mod.md" "$D/README.md"
mkdir "$D/licenses"; cp "$W/LICENSE" "$D/LICENSE"; cp "$W/upstream/LICENSE" "$D/licenses/LICENSE-PERPETUITY.txt"; cp "$W/upstream/NOTICE.md" "$W/upstream/NOTICES.txt" "$W/upstream/GUIDE.md" "$D/licenses/"
cp "$W/upstream/native/"LICENSE-*.txt "$D/licenses/"
# The same scripts and licences also lie in the repository, so that PengVIn's mod browser can build it with cargo alone.
rm -rf "$W/scripts" "$W/licenses"; cp -a "$D/scripts" "$D/licenses" "$W/"
(cd "$D" && find . -type f -exec sha256sum {} + | sort -k2) > "$W/dist/SHA256SUMS.txt"; echo done: "$D"
