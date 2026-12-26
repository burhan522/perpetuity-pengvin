-- The language of everything Perpetuity draws. The campaign itself, its saves and its logs stay English;
-- a text is translated at the moment it is drawn. English texts and their translations are plain lists in the same order.
-- VISE stops a callback after 120000 steps. So the lists are read in slices, one per frame, and a frame only looks up
-- as much as `room` allows; what is left stays English for that frame and is looked up in the next one.
local L={}
local near=if type(vise)=="table" then "" else "./"
local need=require
local files={[2]="de",[3]="fr",[4]="es",[5]="pt"}
local exact,byHead,byTail,loose -- of the chosen language; nil is English
local cache,memo,tries,count={},{},{},0 -- whole texts, parts of them, frames a text has taken so far
local loading
local full=4000 -- about 30000 steps at most
local room=0
local letters=setmetatable({},{__mode="k"})

local function pattern(s) return (s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]","%%%0")) end
local function sorted(list)
    -- Longest first. Inserted one at a time while loading, so that no frame has to sort everything.
    return function(t)
        local a,b=1,#list+1
        while a<b do
            local m=(a+b)//2
            if list[m].size>=t.size then a=m+1 else b=m end
        end
        table.insert(list,a,t)
    end
end
local function template(from,to)
    local find,size,last,order="^",0,1,{}
    local head,tail
    local key="" -- the longest fixed part
    while true do
        local a,b,n=from:find("{(%d)}",last)
        local plain=from:sub(last,(a or 0)-1)
        size+=#plain
        if #plain>#key then key=plain end
        find..=pattern(plain)
        if not a then tail=plain break end
        head=head or plain
        table.insert(order,tonumber(n))
        -- An amount never has a word in it, everything else may be any text.
        find..=if plain:sub(-1)=="$" then "([%d%.,KkMm]*)" else "(.-)"
        last=b+1
    end
    if size<2 or not from:gsub("{%d}",""):find("%a") then return end
    local t={find=find.."$",to=to,size=size,order=order,head=head,tail=tail,key=key}
    local function put(where,key)
        where[key]=where[key] or {}
        sorted(where[key])(t)
    end
    if #head>=3 then put(byHead,head:sub(1,3)) elseif #tail>=3 then put(byTail,tail:sub(-3)) else sorted(loose)(t) end
end
-- Reads the next slice; true once both lists are at their end.
local function slice(l)
    local from,to=l.from,l.to
    local n=0
    while n<300 do
        local x,y=string.find(from,"\n",l.a,true),string.find(to,"\n",l.b,true)
        if not x or not y then
            assert(not x and not y,"the lists differ in length")
            return true
        end
        local s,t=string.sub(from,l.a,x-1),string.sub(to,l.b,y-1)
        l.a,l.b=x+1,y+1
        n+=1
        if t~="=" and s~="" then
            if string.find(s,"\\n",1,true) then s,t=s:gsub("\\n","\n"),t:gsub("\\n","\n") end
            -- Sentences that follow another one begin with a space in the scripts.
            if string.byte(s)==32 or string.byte(s,-1)==32 then s,t=s:match("^ ?(.-) ?$"),t:match("^ ?(.-) ?$") end
            -- "Weapon   /   " and the like stand before a name; the text is looked up without the separator.
            if string.byte(s,-1)==32 and s:find("%s/%s+$") then s,t=s:match("^(.-)%s+/%s+$"),t:match("^(.-)%s*/?%s*$") end
            if string.find(s,"{%d}") then template(s,t) n+=9 else l.all[s]=t end
        end
    end
    return false
end
function L.set(n)
    local file=files[n]
    if file==L.now then return end
    L.now=file
    cache,memo,tries,count,exact,loading={},{},{},0,nil,nil
    table.clear(letters)
    if not file then return end
    byHead,byTail,loose={},{},{}
    loading={from=need(near.."inperpetuity_text_en"),to=need(near.."inperpetuity_text_"..file),a=1,b=1,
        all={["John Dog"]="John Dog"}} -- never the animal
end
-- Once per frame: the next slice of the lists, and new room for looking up.
function L.step()
    room=full
    if not loading then return end
    local ok,done=pcall(slice,loading)
    if not ok then
        -- Better English than a menu that does not draw.
        loading=nil
        if type(vise)=="table" then pcall(vise.log,"[Perpetuity] Language not loaded / "..tostring(done)) end
    elseif done then exact,loading=loading.all,nil end
end

local find
-- Marks where one sentence ends and the next begins.
local function sentences(s) return (s:gsub("([%.%?!]) (%u)","%1\1%2"):gsub("([%.%?!]) (%$)","%1\1%2")) end
local function fill(list,s,depth)
    if not list then return nil end
    room-=#list
    for _,t in ipairs(list) do
        if room<0 then return nil end
        -- The fixed parts first: cheap, and nearly every other template stops here.
        if #s<t.size or string.sub(s,1,#t.head)~=t.head or t.tail~="" and string.sub(s,-#t.tail)~=t.tail or not string.find(s,t.key,1,true) then continue end
        room-=#s*#t.order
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
local function seek(s,depth)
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
-- Parts already looked up are kept, so a long text goes on in the next frame where it ran out of room.
function find(s,depth)
    local t=memo[s]
    if t~=nil then return t or nil end
    room-=5+#s//8
    if room<0 then return nil end
    t=seek(s,depth)
    if room>=0 and depth<8 then memo[s]=t or false end
    return t
end
function L.text(s)
    if not exact or L.quiet or type(s)~="string" then return s end
    local t=cache[s]
    if t then return t end
    if room<0 then return s end
    if count>3000 then cache,memo,tries,count={},{},{},0 end
    t=find(s,0)
    if room<0 then
        tries[s]=(tries[s] or 0)+1
        if tries[s]<12 then return s end
        t=nil
    end
    t=t or s
    cache[s]=t
    count+=1
    return t
end
-- The letter page breaks its lines itself: it gets whole paragraphs that are already translated.
-- It keeps its layout as long as it gets the same tables, so each letter is translated once, and only shown when all of it is.
function L.letter(v)
    if not exact or not v.opening then return v end
    local copy=table.clone(v)
    for _,k in ipairs({"opening","closing"}) do
        local from=v[k]
        if from then
            local to=letters[from]
            if not to then
                to=table.clone(from)
                for i,p in ipairs(from) do
                    to[i]=L.text(p)
                    if not cache[p] then return v end
                end
                letters[from]=to
            end
            copy[k]=to
        end
    end
    for _,k in ipairs({"aside","enclosure"}) do
        local p=v[k]
        if p then
            copy[k]=L.text(p)
            if not cache[p] then return v end
        end
    end
    return copy
end
-- The same drawing functions, with their text in the chosen language. While `quiet` is set the caller has already done it.
function L.surface(ui)
    L.step()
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
