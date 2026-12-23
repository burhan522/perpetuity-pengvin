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
            if type(r)=="table" and type(r.bank)=="boolean" then cfg.bank=r.bank cfg.fade=r.fade cfg.quiet=r.quiet end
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
# With the same switch these icons use a plain mission style: the objective style also draws a pink dot in the world at any distance
replace markers.luau '        if id=="Aid" or id=="Encounter" then return objective end
' '        if id=="Aid" or id=="Encounter" then return objective end
        if cfg.quiet and groups[id]=="Contracts" and id~="Target" then return 0x63B83205 end
'
# 0x52521B55 is blip_modifier_short_range: off the radar beyond about 150 m, still on the pause map. The content module is close to the 256 KiB limit.
# Optional: contract search areas and unfinished sites leave the edge of the radar while they are far off and not picked as waypoint
replace markers.luau '    function m.update(w,pin,x,y,actor,tx,ty,tz,focus)
' '    local function quiet(t,x,y)
        if t<(m.q or 0) or not x then return end
        m.q=t+1
        local on,a,b=cfg.quiet==true
        if on and query("MAP::IS_WAYPOINT_ACTIVE","->b") then a,b=vise.native.call("MAP::_GET_WAYPOINT_COORDS","->v3") end
        local function set(r)
            if not r.id then return end
            local far=on and (r.x-x)^2+(r.y-y)^2>9e4 and not (a and (r.x-a)^2+(r.y-b)^2<3600)
            if far~=(r.q==true) then r.q=far query("MAP::BLIP_"..(if far then "ADD" else "REMOVE").."_MODIFIER","i32,u32->b",r.id,0x52521B55) end
        end
        if contract and contract.kind=="Search" then set(contract) end
        for _,r in pairs(sites) do if r.kind=="Objectives" then set(r) end end
    end
    function m.update(w,pin,x,y,actor,tx,ty,tz,focus)
'
replace markers.luau '        tracker:tick()
        checkRoute(w.t,x,y)
' '        tracker:tick()
        checkRoute(w.t,x,y)
        pcall(quiet,w.t,x,y)
'
node "$B/source/build.cjs" --release
cp -a "$B/source/release/Perpetuity/scripts/." "$D/scripts/"; cp -a "$W/upstream/source/art/InPerpetuityFonts" "$D/scripts/"
(cd "$W" && RUSTFLAGS="--remap-path-prefix=$W=perpetuity --remap-path-prefix=${CARGO_HOME:-$HOME/.cargo}=cargo --remap-path-prefix=${RUSTUP_HOME:-$HOME/.rustup}=rustup" CARGO_TARGET_DIR=$W/target cargo build --release --locked)
cp "$W/target/release/libperpetuity.so" "$W/mod.toml" "$D/"; cp "$W/docs/README-mod.md" "$D/README.md"
mkdir "$D/licenses"; cp "$W/LICENSE" "$D/LICENSE"; cp "$W/upstream/LICENSE" "$D/licenses/LICENSE-PERPETUITY.txt"; cp "$W/upstream/NOTICE.md" "$W/upstream/NOTICES.txt" "$W/upstream/GUIDE.md" "$D/licenses/"
cp "$W/upstream/native/"LICENSE-*.txt "$D/licenses/"
# The same scripts and licences also lie in the repository, so that PengVIn's mod browser can build it with cargo alone.
rm -rf "$W/scripts" "$W/licenses"; cp -a "$D/scripts" "$D/licenses" "$W/"
(cd "$D" && find . -type f -exec sha256sum {} + | sort -k2) > "$W/dist/SHA256SUMS.txt"; echo done: "$D"
