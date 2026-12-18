local P=SpellWatcher
-- Change this only for incompatible settings releases, not each addon update.
P.settingsGeneration=2
local sharedFile="SpellWatcher_v"..P.settingsGeneration
P.sharedPath="Imports/"..sharedFile..".txt"
function P.characterSettings(saved)
 if type(saved)=="table" and saved.settingsGeneration==P.settingsGeneration then return saved end
 return {settingsGeneration=P.settingsGeneration,master=true,mine=true,ccsound=true,sync=true,min=10,warn=5,
  windows={},raid={},party={},tones={},other={},select={},self={},rules={},adjust={},custom={},pack=1,
  skin=1,extra={},seconds={},dots=true,control=false,important=true}
end
local pending,cache,dirty={}, {}, {}
-- Data only. No executable Lua is read from Imports.
local function clone(t)
 if type(t)~="table" then return t end
 local r={} for k,v in pairs(t) do r[k]=clone(v) end return r
end
local function encode(v,out)
 local t=type(v)
 if t=="table" then
  table.insert(out,"{")
  for k,x in pairs(v) do encode(k,out) encode(x,out) end
  table.insert(out,"}")
 elseif t=="boolean" then table.insert(out,v and "T" or "F")
 else
  assert(t=="number" or t=="string")
  local s=tostring(v)
  table.insert(out,(t=="number" and "N" or "S")..string.len(s)..":"..s)
 end
end
local function decode(s)
 assert(string.sub(s,1,4)=="SW1:")
 local i=5
 local function read(depth)
  assert(depth<24 and i<=string.len(s))
  local c=string.sub(s,i,i) i=i+1
  if c=="{" then
   local r={}
   while string.sub(s,i,i)~="}" do
    local k=read(depth+1) assert(type(k)=="number" or type(k)=="string")
    r[k]=read(depth+1)
   end
   i=i+1 return r
  end
  if c=="T" then return true elseif c=="F" then return false end
  assert(c=="N" or c=="S")
  local j=string.find(s,":",i,true)
  local size=tonumber(string.sub(s,i,j-1))
  assert(size and size>=0 and size==math.floor(size) and size+j<=string.len(s))
  i=j+size+1 local v=string.sub(s,j+1,i-1)
  if c=="N" then return assert(tonumber(v)) end
  return v
 end
 local r=read(1)
 assert(i==string.len(s)+1 and type(r.profiles)=="table" and type(r.found)=="table" and type(r.spells)=="table")
 for id,v in pairs(r.profiles) do
  assert(type(id)=="number" and type(v.name)=="string" and type(v.settings)=="table" and type(v.settings.windows)=="table")
 end
 for _,v in pairs(r.spells) do
  assert(type(v.n)=="string" and type(v.c)=="string" and type(v.d)=="number" and type(v.id)=="number")
 end
 return r
end
local function empty() return {profiles={},found={},spells={},client={}} end
local function load()
 local s=ImportFile(sharedFile)
 if s==nil then return empty() end
 return decode(s)
end
local D
local function busy() return P.combat or UnitAffectingCombat("player") end
local function write(fn)
 local r=load()
 for id,x in pairs(dirty) do if not r.found[id] then r.found[id]=x end end
 fn(r)
 local out={"SW1:"} encode(r,out)
 local str=table.concat(out)
 ExportFile(sharedFile,str)
 assert(ImportFile(sharedFile)==str)
 P.shared=r dirty={}
end
function P.save(fn)
 if busy() then P.note="Available out of combat only." return end
 if not P.writable then P.note="Imports unavailable. Check Nampower or file integrity." return end
 local ok=pcall(write,fn)
 if ok then P.note="Saved." return true end
 P.note="Save failed or profile changed. Check Imports and reload."
end
local keys="showWhileResting frameSnapping snapDistance lockAllFrames itemPosition cdOrder windows scale skin self select visible ignore tones other master mine ps rs ccsound min warn dots partyDots control important mergeCD mergeDebuff clickTarget clickCast clickRequest clickBuff buffShow noRebuff allDots allBuffs selfShort selfLong highlightExpiry weaponBuffs restoreBuffs missing raidBuff warnIn warnOut hideMissing hideLevel hideTalent unknown cap raidCC raidDebuff seconds"
local function snapshot()
 local a={}
 for k in string.gfind(keys,"%S+") do a[k]=clone(D[k]) end
 return a
end
-- Carry only changes relative to the last applied snapshot across revisions.
local function inherit(old,current,new)
 if type(old)=="table" and type(current)=="table" and type(new)=="table" then
  local r=clone(new)
  for k,v in pairs(current) do r[k]=inherit(old[k],v,new[k]) end
  for k in pairs(old) do if current[k]==nil then r[k]=nil end end
  return r
 end
 if old==current then return clone(new) end
 return clone(current)
end
local function apply(id,p,keep)
 local t=p.settings
 local effective=t
 if keep and D.base then effective=inherit(D.base,snapshot(),t) end
 for k in string.gfind(keys,"%S+") do D[k]=clone(effective[k]) end
 D.profile=id D.base=clone(t)
end
local function fresh(r,id)
 local a,b=P.shared.profiles[id],r.profiles[id]
 assert(a and b and a.rev==b.rev)
 return b
end
function P.profileOp(op,id,name)
 if busy() then P.note="Leave combat first." return end
 local p=P.shared.profiles[id]
 if op=="Purge" then SpellWatcherDB=nil ReloadUI() return end
 if op=="Apply" and p then apply(id,p) ReloadUI() return end
 if op=="Detach" then D.profile=nil D.base=nil P.note="Character only." return end
 if op=="Reset" then
  if p then apply(id,p) else for k in string.gfind(keys,"%S+") do D[k]=nil end D.windows={} D.layout4=nil D.clickVersion=nil end
  ReloadUI() return
 end
 if op=="Create" or op=="Duplicate" or op=="Rename" then
  if not name or not string.find(name,"%S") or string.len(name)>32 or string.find(name,"[|%c]") then P.note="Enter a name (1-32 bytes)." return end
 end
 local ok=P.save(function(r)
  for _,v in pairs(r.profiles) do if v.name==name and (op=="Create" or op=="Rename" or op=="Duplicate") then error("Duplicate") end end
  if op=="Create" or op=="Duplicate" then
   r.next=(r.next or 0)+1
   r.profiles[r.next]={name=name,rev=1,settings=op=="Create" and snapshot() or clone(fresh(r,id).settings)}
  else
   local v=fresh(r,id) v.rev=v.rev+1
   if op=="Delete" then r.profiles[id]=nil
   elseif op=="Rename" then v.name=name
   elseif op=="Save" then v.settings=snapshot() end
  end
 end)
 if ok and id==D.profile then
  if op=="Delete" then D.profile=nil D.base=nil elseif op=="Save" then D.base=snapshot() end
 end
end
function P.register(x)
 if x.k=="CD" then if P.custom(x.c,x.n,x.d,x.id) and x.discovered then P.by[x.n].on=false end
 elseif not P.bids[x.id] and not P.ids[x.id] then P.put(x.c,x.n,x.k,x.d,x.on,{x.id}) end
end
function P.storeSpell(x)
 if not x.id or x.id<1 or x.id~=math.floor(x.id) or not x.n or x.n=="" or string.find(x.n,"[|%c]") then return end
 if (x.k=="CD" and P.family[x.id]) or (x.k=="Buff" and P.bids[x.id]) or (x.k~="CD" and x.k~="Buff" and P.ids[x.id]) then P.note="This spell ID is already registered." return end
 if P.save(function(r)
  r.spells[x.k..x.id]=x r.found[x.id]=nil
 end) then dirty[x.id]=nil P.register(x) P.scan() return true end
end
local count=0
function P.storage(d)
 D=d
 local ok,r=false,nil
 if ImportFile and ExportFile and pcall then ok,r=pcall(load) end
 P.writable=ok P.shared=ok and r or empty()
 if ok then P.note=nil else P.note="Imports unavailable. Local settings only." end
 if D.profile then
  local v=P.shared.profiles[D.profile]
  if v then apply(D.profile,v,true)
  elseif ok then D.profile=nil D.base=nil end
 end
 for _,k in ipairs({"itemPosition","cdOrder","buffFixed","buffShow","noRebuff","seconds","visible","ignore","self","select","tones","other","windows"}) do D[k]=D[k] or {} end
 if D.showWhileResting==nil then D.showWhileResting=false end
 if D.frameSnapping==nil then D.frameSnapping=true end
 local distance=tonumber(D.snapDistance)
 D.snapDistance=distance and distance>=1 and distance<=32 and math.floor(distance) or 8
 -- Preserve the draggable subset of layouts saved before 0.5.21.
 if D.lockAllFrames==nil then
  D.lockAllFrames=false
  for i=1,6 do
   local o=D.windows[i]
   if o and o.lock then D.lockAllFrames=true break end
  end
  for i=1,6 do
   local o=D.windows[i]
   if o then
    o.allowDragLocked=D.lockAllFrames and not o.lock
    o.lock=nil
   end
  end
 end
 for _,k in ipairs({"selfShort","selfLong","highlightExpiry","weaponBuffs","restoreBuffs","missing","discover","discoverSelf","discoverParty","master","mine","ccsound","dots","important"}) do if D[k]==nil then D[k]=true end end
 D.min=D.min or 10 D.warn=D.warn or 5 D.skin=D.skin or 1 D.clickBuff=D.clickBuff or 3
 D.warnIn=D.warnIn or 60 D.warnOut=D.warnOut or 180 D.raidBuff=D.raidBuff or 3
 for _,x in pairs(P.shared.spells) do P.register(x) end
 for n in pairs(P.off) do if D.visible[n]==nil then D.visible[n]=false end end
 for id in pairs(P.shared.found) do
  cache[id]=true
  if P.family[id] or P.bids[id] or P.ids[id] then P.shared.found[id]=nil end
 end
 local version,build="1.12",""
 if GetBuildInfo then version,build=GetBuildInfo() end
 -- Recheck the installed spell data. Older profiles always recorded Turtle.
 local marker,first
 local locale=GetLocale and GetLocale()
 for _,entry in ipairs({{51476,"Enlighten"},{52962,"Ascendance"},{46042,"Grace of the Sunwell"},{51401,"Barkskin (Feral)"}}) do
  local name=P.localName(entry[1])
  if name==entry[2] then marker=name break end
  if locale and string.sub(locale,1,2)~="en" and name and name~=UNKNOWN and name~="Unknown" and name~="?" then
   if first and first~=name then marker=name break end
   first=name
  end
 end
 P.turtle=marker~=nil
 P.by.Sprint.sec=P.turtle and 240 or 300
 P.by.Evasion.sec=P.turtle and 240 or 300
 P.by.Pummel.level=P.turtle and 18 or 38
 P.by["Concussion Blow"].level=P.turtle and 40 or 30
 P.by["Shield Slam"].level=P.turtle and 30 or 40
 P.client={version=version,build=build,mode=marker and "Turtle" or "Unknown",marker=marker}
end
function P.discover(id,src,kind,ms)
 if not D.discover or not id or id<=0 or cache[id] or P.ids[id] or P.bids[id] or P.family[id] or count>=128 then return end
 local n=P.owners[src]
 if not n then return end
 local m=P.members[n]
 if n==P.me then if not D.discoverSelf then return end
 elseif not m or (P.channel=="RAID" and not D.discoverRaid) or (P.channel=="PARTY" and not D.discoverParty) then return end
 if not D.discoverPet and P.petGUID[src] then return end
 if pending[id] then
  if kind then pending[id].kind=kind pending[id].ms=ms end
  return
 end
 pending[id]={id=id,c=m and m.c or P.class,kind=kind,ms=ms,mine=n==P.me} count=count+1
end
function P.flush()
 if not P.writable or busy() then return end
 if not next(dirty) and P.shared.client and P.shared.client.build==P.client.build and P.shared.client.mode==P.client.mode then return end
 if P.save(function(r)
  r.client=P.client
  for id,x in pairs(dirty) do if not r.found[id] then r.found[id]=x end end
 end) then dirty={} end
end
function P.background(now)
 if busy() or now<(P.workAt or 0) then return end
 P.workAt=now+.35
 if P.scanLater then P.scanLater=nil P.scan() end
 if D.discover and next(pending) then
  local id,x=next(pending) pending[id]=nil count=count-1 cache[id]=true
  local n,rank
  if GetSpellNameAndRankForId then n,rank=GetSpellNameAndRankForId(id) end
  local duration=GetSpellDuration and GetSpellDuration(id,1)
  local d=(duration or 0)/1000
  local cd=0
  if x.mine and P.slotsByID[id] then local _,sec=GetSpellCooldown(P.slotsByID[id],"spell") cd=sec or 0 end
  local rec=GetSpellRec and GetSpellRec(id)
  if rec and cd<=1.6 then cd=math.max(rec.recoveryTime or 0,rec.categoryRecoveryTime or 0)/1000 end
  if n and not string.find(n,"[|%c]") and (d>0 or (x.ms or 0)>0 or cd>1.6) then
   x.n=n x.rank=rank x.tex=P.iconById(id) x.d=math.max(0,d) x.cd=cd>1.6 and cd or 0
   if x.kind==3 then x.k="DoT" elseif x.kind==8 then x.k="Buff" elseif x.cd>0 then x.k="CD" else x.k="Review" end
   dirty[id]=x P.shared.found[id]=x
  end
 end
 if now>=(P.saveAt or 0) then P.saveAt=now+20 P.flush() end
end
function P.discard(id,ignore)
 if P.save(function(r) r.found[id]=ignore and {ignore=true} or nil end) then dirty[id]=nil cache[id]=ignore end
end
