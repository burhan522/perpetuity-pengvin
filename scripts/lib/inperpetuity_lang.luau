-- The language of everything Perpetuity draws. The campaign itself, its saves and its logs stay English;
-- a text is translated at the moment it is drawn. English texts and their translations are plain lists in the same order.
local L={}
local near=if type(vise)=="table" then "" else "./"
local need=require
local files={[2]="de",[3]="fr",[4]="es",[5]="pt"}
local exact,byHead,byTail,loose -- of the chosen language; nil is English
local cache,count={},0

local function lines(name)
    local list={}
    for s in need(near.."inperpetuity_text_"..name):gmatch("[^\n]+") do table.insert(list,(s:gsub("\\n","\n"))) end
    return list
end
local function pattern(s) return (s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]","%%%0")) end
local function template(from,to)
    local find,size,last,order="^",0,1,{}
    local head,tail
    while true do
        local a,b,n=from:find("{(%d)}",last)
        local plain=from:sub(last,(a or 0)-1)
        size+=#plain
        find..=pattern(plain)
        if not a then tail=plain break end
        head=head or plain
        table.insert(order,tonumber(n))
        -- An amount never has a word in it, everything else may be any text.
        find..=if plain:sub(-1)=="$" then "([%d%.,KkMm]*)" else "(.-)"
        last=b+1
    end
    if size<2 or not from:gsub("{%d}",""):find("%a") then return end
    local t={find=find.."$",to=to,size=size,order=order}
    local function put(where,key)
        where[key]=where[key] or {}
        table.insert(where[key],t)
    end
    if #head>=3 then put(byHead,head:sub(1,3)) elseif #tail>=3 then put(byTail,tail:sub(-3)) else table.insert(loose,t) end
end
function L.set(n)
    local file=files[n]
    if file==L.now then return end
    L.now=file
    cache,count,exact={},0,nil
    if not file then return end
    local from,to=lines("en"),lines(file)
    if #from~=#to then L.now=nil return end
    local all={["John Dog"]="John Dog"} -- never the animal
    byHead,byTail,loose={},{},{}
    for i,s in ipairs(from) do
        if to[i]~="=" then
            -- Sentences that follow another one begin with a space in the scripts.
            local text=s:match("^ ?(.-) ?$")
            if text~=s then s,to[i]=text,to[i]:match("^ ?(.-) ?$") end
            if s:find("{%d}") then template(s,to[i]) else all[s]=to[i] end
        end
    end
    local function order(list) table.sort(list,function(a,b) return a.size>b.size end) end
    for _,list in pairs(byHead) do order(list) end
    for _,list in pairs(byTail) do order(list) end
    order(loose)
    exact=all
end

local find
-- Marks where one sentence ends and the next begins.
local function sentences(s) return (s:gsub("([%.%?!]) (%u)","%1\1%2"):gsub("([%.%?!]) (%$)","%1\1%2")) end
local function fill(list,s,depth)
    for _,t in ipairs(list or {}) do
        local got={s:match(t.find)}
        if got[1] then
            local value={}
            local fits=true
            for i,n in ipairs(t.order) do
                -- A gap holds a name or a phrase. With more than one sentence in it the text is another one.
                -- "{1} of {2}" and the like say little: only for short texts, never inside of prose.
                if sentences(got[i]):find("\1") or list==loose and t.size<11 and (#got[i]>40 or got[i]:find(", ",1,true)) then fits=false break end
                value[n]=find(got[i],depth+1)
                value[n]=value[n] or got[i]
            end
            if fits then return (t.to:gsub("{(%d)}",function(n) return value[tonumber(n)] end)) end
        end
    end
    return nil
end
-- Cuts at a separator and translates the pieces; nil if none of them is known.
local function pieces(s,mark,depth)
    local a,b=s:find(mark)
    if not a then return nil end
    local out,at,known={},1,false
    while true do
        local part=s:sub(at,(a or #s+1)-1)
        local t=find(part,depth+1)
        if t then known=true end
        table.insert(out,t or part)
        if not a then break end
        table.insert(out,s:sub(a,b))
        at=b+1
        a,b=s:find(mark,at)
    end
    return if known then table.concat(out) else nil
end
-- Takes as many sentences at a time as the lists know together.
local function prose(s,depth)
    local list=string.split(sentences(s),"\1")
    if #list<2 or #list>14 then return nil end
    local out,i,known={},1,false
    while i<=#list do
        local t
        for j=#list,i,-1 do
            if j==#list and i==1 then continue end
            local part=table.concat(list," ",i,j)
            t=exact[part] or fill(byHead[part:sub(1,3)],part,depth+1) or fill(byTail[part:sub(-3)],part,depth+1)
            if t then i=j break end
        end
        t=t or find(list[i],depth+1)
        known=known or t~=nil
        table.insert(out,t or list[i])
        i+=1
    end
    return if known then table.concat(out," ") else nil
end
function find(s,depth)
    local t=exact[s]
    if t then return t end
    if depth>9 or not s:find("%a%a") then return nil end
    local before,middle,after=s:match("^(%s*)(.-)(%s*)$")
    if middle~=s then
        t=find(middle,depth+1)
        return if t then before..t..after else nil
    end
    return fill(byHead[s:sub(1,3)],s,depth) or fill(byTail[s:sub(-3)],s,depth)
        or pieces(s,"%s+/%s+",depth) or pieces(s,"%s%s+",depth) or fill(loose,s,depth)
        or prose(s,depth)
end
function L.text(s)
    if not exact or L.quiet or type(s)~="string" then return s end
    local t=cache[s]
    if t then return t end
    if count>3000 then cache,count={},0 end
    t=find(s,0) or s
    cache[s]=t
    count+=1
    return t
end
-- The letter page breaks its lines itself: it gets whole paragraphs that are already translated.
function L.letter(v)
    if not exact or not v.opening then return v end
    local copy=table.clone(v)
    for _,k in ipairs({"opening","closing"}) do
        if v[k] then
            copy[k]=table.clone(v[k])
            for i,p in ipairs(v[k]) do copy[k][i]=L.text(p) end
        end
    end
    copy.aside,copy.enclosure=L.text(v.aside),L.text(v.enclosure)
    return copy
end
-- The same drawing functions, with their text in the chosen language. While `quiet` is set the caller has already done it.
function L.surface(ui)
    if L.raw~=ui then
        L.raw=ui
        L.ui=setmetatable({
            measure_text=function(s,f) return ui.measure_text(L.text(s),f) end,
            draw_text=function(x,y,s,...) return ui.draw_text(x,y,L.text(s),...) end,
        },{__index=ui})
    end
    return if exact then L.ui else ui
end
return L
