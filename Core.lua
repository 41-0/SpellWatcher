local P=SpellWatcher
local D
local function guid(u)
 local exists,raw=UnitExists(u)
 if not exists then return end
 if GetUnitGUID then local id=GetUnitGUID(u) if type(id)=="string" and id~="" then return id end end
 if type(raw)=="string" and raw~="" then return raw end
 if UnitGUID then return UnitGUID(u) end
end
P.guid=guid
local function class(u) local _,c=UnitClass(u) return c end
-- Keep the world map untouched. Compare localized names only within one client.
local function currentZone()
 local name=GetRealZoneText and GetRealZoneText()
 if not name or name=="" then name=GetZoneText and GetZoneText() end
 if not name or name=="" then return end
 return name
end
local function zoneKey(name)
 if not name then return end
 if P.zoneName~=name then
  P.zoneName=name P.zoneCode="N"..name
  if GetMapContinents and GetMapZones then
   local continents={GetMapContinents()}
   for c=1,table.getn(continents) do
    local zones={GetMapZones(c)}
    for z,n in ipairs(zones) do
     if n==name then P.zoneCode="M"..c..":"..z end
    end
   end
  end
 end
 return P.zoneCode
end
P.zones={}
function P.sameZone()
 P.localMembers={}
 if not P.channel then return false end
 local name=currentZone()
 local code=name and zoneKey(name)
 local now=GetTime()
 for _,r in ipairs(P.rows) do
  if (P.channel~="RAID" or D.raidDebuff or P.preview or P.prefs(r.n).show) and UnitIsConnected(r.u) then
   local zone
   if P.channel=="RAID" then
    local _,_,_,_,_,_,area=GetRaidRosterInfo(tonumber(string.sub(r.u,5)))
    if area and area~="" and area~=UNKNOWN and area~=UNKNOWNOBJECT then zone=area end
   end
   if (zone and zone==name) or P.near(r.u) then P.localMembers[r.n]=true end
   if not zone and code and not P.localMembers[r.n] then
    local peer=P.zones[r.n]
    if D.sync and peer and now-peer.at<55 then
     if peer.key==code then P.localMembers[r.n]=true end
    elseif P.channel=="PARTY" and not UnitPosition and not CheckInteractDistance and UnitIsVisible and UnitIsVisible(r.u) then
     -- Nearby unsynced party member. Zone borders can be ambiguous.
     P.localMembers[r.n]=true
    elseif GetPlayerMapPosition and GetCurrentMapContinent and GetCurrentMapZone and
      code=="M"..tostring(GetCurrentMapContinent())..":"..tostring(GetCurrentMapZone()) then
     local x,y=GetPlayerMapPosition(r.u)
     if x and y and x>0 and y>0 and x<1 and y<1 then P.localMembers[r.n]=true end
    end
   end
  end
 end
 return next(P.localMembers)~=nil
end
local warriorUse={}
function P.roster()
 local r=GetNumRaidMembers()
 local old=P.channel
 P.channel=nil
 if r>0 then P.channel="RAID" elseif GetNumPartyMembers()>0 then P.channel="PARTY" end
 if old~=P.channel then P.queue={} P.peers={} P.zones={} P.known={} P.seen={} P.cd={} P.timers={} end
 P.cdDirty=true P.buffDirty=true P.rows={} P.petGUID={} P.owners={} P.members={}
 P.me=UnitName("player") P.class=class("player")
 local function add(u,g)
  local n=UnitName(u)
  if not n then return end
  local id=guid(u) if id then P.owners[id]=n end
  local pet=u=="player" and "pet" or string.gsub(u,"(%d+)$","pet%1")
  local pid=guid(pet) if pid then P.petGUID[pid]=true P.owners[pid]=n end
  if n==P.me then P.group=g return end
  local row={n=n,c=class(u),g=g,u=u}
  table.insert(P.rows,row) P.members[n]=row
 end
 add("player",1)
 if r>0 then
  for i=1,r do local _,_,g=GetRaidRosterInfo(i) add("raid"..i,g or 1) end
 else for i=1,GetNumPartyMembers() do add("party"..i,1) end end
 for n in pairs(warriorUse) do if n~=P.me and not P.members[n] then warriorUse[n]=nil end end
 for n in pairs(P.zones) do if not P.members[n] then P.zones[n]=nil end end
 P.zoneCheck=0
 P.resync=math.min(P.resync or (GetTime()+1),GetTime()+1)
 if P.refresh and D.tab==5 and not P.combat then P.refresh() end
end
function P.scan()
 if GetSpellIdForName and not P.harvest.ids[1] then P.bindHarvest(tonumber(GetSpellIdForName(P.harvest.n)),true) end
 local book,icons={},{}
 if P.class=="WARLOCK" and GetSpellIdForName and not P.power.ids[1] then
  P.bindPower(tonumber(GetSpellIdForName(P.power.n)),true)
 end
 local createName=P.class=="WARLOCK" and P.localName(693)
 if GetSpellIdForName then
  for name,v in pairs(P.shamanTalents) do
   if not v.ids[1] then P.bindShaman(tonumber(GetSpellIdForName(name)),v,true) end
  end
 end
 P.indexCD() P.buffBook() P.book={} P.reindex() P.resync=0
 for i=1,1024 do
  local n,r=GetSpellName(i,"spell") if not n then break end
  local actualName=n
  if n=="Barkskin" and r and string.find(r,"Feral") then n="Barkskin (Feral)" end
  local id
  if GetSpellIdForName then
   if r and r~="" then id=tonumber(GetSpellIdForName(n.."("..r..")")) end
   if not id or id<=0 then id=tonumber(GetSpellIdForName(n)) end
  end
  if P.class=="WARLOCK" and (P.soulCreate[id] or string.find(n,"^Create .*Soulstone") or n==createName) then P.soulKnown=true end
  local t=GetSpellTexture(i,"spell")
  if P.aliasRace[n] or (P.by[n] and P.by[n].c=="RACIAL") then n=P.bindRace(n,id) end
  if id and id>0 and (n=="Arcane Rupture" or n=="Icicles" or P.alias[n]==P.by["Arcane Rupture"] or P.alias[n]==P.by.Icicles) then
   P.family[id]=P.by[n] or P.alias[n]
   if P.family[id]==P.by["Arcane Rupture"] and not P.bids[id] then P.bids[id]={n="Arcane Rupture",b=P.buffByName["Arcane Rupture"],r=1,d=8} end
  end
  if P.class=="ROGUE" then
   if n=="Marked for Death" then n="Mark for Death" end
   local v=P.by[n]
   if v and v.c=="ROGUE" and id and id>0 then
    P.family[id]=v
    if not v.ids[1] then v.ids[1]=id end
    if n=="Smoke Bomb" or n=="Mark for Death" or n=="Shadow of Death" then P.rogueAura(id,n) end
   end
  end
  if P.class=="WARRIOR" and id and id>0 and P.by[n] and P.by[n].c=="WARRIOR" then
   P.family[id]=P.by[n]
   if n=="Intervene" then P.by[n].ids[1]=id end
  end
  if P.class=="SHAMAN" then P.bindShaman(id,P.shamanTalents[n] or P.alias[n],true) end
  if P.class=="WARLOCK" and (n==P.power.n or P.alias[n]==P.power) then P.bindPower(id,true) end
  if n==P.harvest.n then P.bindHarvest(id,true) end
  if P.class=="PALADIN" and id and id>0 then
   if string.find(n,"^Seal of ") then P.bindSeal(n,id) end
   if string.lower(n)=="bulwark of the righteous" then n="Bulwark of the Righteous" end
   local pal=P.by[n]
   if pal and pal.c=="PALADIN" and not P.family[id] then
    P.family[id]=pal
    if not pal.ids[1] then pal.ids[1]=id end
   end
  end
  if n=="Bulwark of the Righteous" then P.paladinAura(id) end
  P.recordSlot(i,n,r,id,t)
  book[string.lower(n)]=t
  if id and id>0 then icons[id]=t end
  local s=P.family[id] or P.alias[n] or P.by[P.hands[n] or n]
  if not s and string.lower(n)=="bulwark of the righteous" then s=P.by["Bulwark of the Righteous"] end
  if n=="Barkskin (Feral)" then s=P.by[n] end
  if s then
   local _,_,digits=string.find(r or "","(%d+)")
   local rank=tonumber(digits) or 0
   local old=P.book[s.n]
   if not old or rank>=old.rank then
    P.book[s.n]={slot=i,tex=t,id=id,name=actualName,rank=rank}
    s.localized=n
   end
  end
 end
 P.localCDs={}
 for _,v in ipairs(P.list) do if v~=P.soul and P.book[v.n] and (v.c==P.class or v.c=="RACIAL") and not P.excluded(v) then table.insert(P.localCDs,v) end end
 P.resolveIcons(book,icons)
 P.buffByName.Berserk.tex=P.by.Berserk.tex
 P.bids[5229].b.tex=P.by.Enrage.tex P.ids[5229].tex=P.by.Enrage.tex
 P.buffByName["Bulwark of the Righteous"].tex=P.by["Bulwark of the Righteous"].tex
 P.buffByName["Icy Veins"].tex=P.by["Cone of Cold"].tex
 P.buffByName["Ghostly Swiftness"].tex=P.by["Ghostly Strike"].tex
 if P.refresh then P.refresh() end
end
function P.prefs(n)
 if P.preview and not P.members[n] and n~=P.me then
  P.demoSound[n]=P.demoSound[n] or {} return P.demoSound[n]
 end
 local t=D.party
 if P.channel=="RAID" then t=D.raid end
 if not t[n] then t[n]={show=P.channel~="RAID"} end
 return t[n]
end
function P.soundOn(n)
 if n==P.me then return D.mine end
 local v=P.prefs(n).sound
 if v~=nil then return v end
 if P.channel=="RAID" then return D.rs end
 return D.ps
end
function P.tone(n,other)
 local t=D.tones if other then t=D.other end
 if t[n]~=nil then return t[n] end
 return math.mod((P.by[n] or {}).i or 1,11)+11*(D.pack-1)+1
end
function P.resting()
 local state=IsResting and IsResting()
 return state and state~=0 or false
end
function P.play(i,test,who,spell,duration)
 if D.disabled or not i or i==0 or (not test and (not D.master or GetTime()<(P.last or 0))) then return end
 if not test then P.last=GetTime()+.28 end
 if P.soundLog then
  local source=test and "Preview" or (i==44 and "CC break" or "CC warning")
  if spell then source=who.." / "..spell.." / "..tostring(duration).."s" end
  DEFAULT_CHAT_FRAME:AddMessage("Spell Watcher: "..source.." / sound "..i)
 end
 PlaySoundFile(string.format("Interface\\AddOns\\SpellWatcher\\Sounds\\%02d.wav",i))
end
function P.enabled(s,mine)
 if P.excluded(s) then return false end
 local t=D.select if mine then t=D.self end
 if t[s.n]==nil then
  if mine and s.selfDefault~=nil then return s.selfDefault end
  if not mine and s.groupDefault~=nil then return s.groupDefault end
  local window=D.windows[mine and 1 or 2]
  if window and window.only and s.c~="COMMON" and s.c~="RACIAL" and not s.racial then
   if mine or (s.sec or 0)>=30 then return true end
  end
  return s.on
 end
 return t[s.n]
end
local function send(key,msg)
 if P.channel and D.sync and string.len(msg)<230 then P.queue[key]={msg,GetTime()} end
end
-- Only collapse equal long cooldowns after observing the triggering ability.
local function rememberWarrior(n,v)
 if not n or not v or not v.warriorShared then return end
 warriorUse[n]={v=v,at=GetTime()}
 if n==P.me then send("warriorUse","W|"..v.wire) end
 P.cdDirty=true
end
function P.sharedOther(n,v,x)
 if not x or not v.warriorShared or x.total<30 then return false end
 local used=warriorUse[n]
 if not used or used.v==v or used.at+1900<GetTime() then return false end
 local active=P.cd[n] and P.cd[n][used.v.n]
 return active and active.total>=30 and math.abs(active.ends-x.ends)<1
end
local function update(n,s,remain,total,guess)
 P.cdDirty=true
 P.cd[n]=P.cd[n] or {}
 local shock=P.by[s] and P.by[s].shock
 local x=P.cd[n][s] or {}
 if shock then
  for _,name in ipairs(P.shocks) do
   if P.cd[n][name] then x=P.cd[n][name] break end
  end
  for _,name in ipairs(P.shocks) do P.cd[n][name]=x end
 end
 x.ends=GetTime()+remain x.total=total x.guess=guess x.at=GetTime()
 -- Shoot can impose a short lockout on unrelated spells. Keep the
 -- visual timer, but only arm a sound for a real cooldown. Preserve
 -- any pending alert if a longer cooldown flows into the lockout.
 if remain>0 then
  local spell=P.by[s]
  if total>2.5 or (spell and spell.sec and spell.sec>0 and spell.sec<=2.5) then
   x.wait=true x.alertDuration=total
  end
 end
 P.cd[n][s]=x
end
local function potion(id)
 if not id or not P.potions[id] then return end
 local name,_,_,_,_,_,_,_,tex=GetItemInfo(id)
 return tex or P.by.Potion.tex
end
local function bags()
 P.slots={} P.soulSlot=nil
 for b=0,4 do
  for i=1,GetContainerNumSlots(b) do
   local link=GetContainerItemLink(b,i)
   if link then
    local _,_,id=string.find(link,"item:(%d+)")
    id=tonumber(id)
    if P.soulItems[id] then P.soulSlot={b,i} P.soulKnown=true end
    local tex=potion(id)
    if tex then table.insert(P.slots,{b,i,id,tex}) end
   end
  end
 end
 P.dirty=nil
end
local function checkPotion(now,force)
 if P.dirty then bags() end
 local old=(P.cd[P.me] or {}).Potion
 local finish,dur,texture=0,0,nil
 for _,v in ipairs(P.slots) do
  local s,d,en=GetContainerItemCooldown(v[1],v[2])
  if en~=0 and s and d and d>1.6 and s+d>finish then finish=s+d dur=d texture=v[4] end
 end
 local used=P.used
 local measured=finish>now
 if used and now-used.at>2 then P.used=nil used=nil end
 if finish<=now and old and old.ends>now and old.total>0 then
  if force and not old.guess then send("CPotion",string.format("C|I118|%.2f|%.2f",old.ends-now,old.total)) end
  return
 end
 if finish<=now and used then
  finish=used.at+120 dur=120 texture=used.tex
 elseif finish<=now then finish=now dur=0 end
 if used and dur>0 then texture=used.tex end
 local active=dur>0
 local fallback=active and not measured
 if not old or force or (used and old.tex~=used.tex) or old.total~=dur or (active and math.abs(old.ends-finish)>.1) or (old.guess and not fallback) then
  update(P.me,"Potion",finish-now,dur,fallback)
  local a=P.cd[P.me].Potion
  a.tex=(used and used.tex) or (active and a.tex) or texture or (P.slots[1] and P.slots[1][4]) or P.by.Potion.tex
  if not fallback then send("CPotion",string.format("C|I118|%.2f|%.2f",finish-now,dur)) end
 end
end

local function measuredCD(s,start,d,en,now,force)
 local left=math.max(0,start+d-now)
 if d==0 then left=0 end
 if en==0 then left=-1 end
 local old=P.cd[P.me] and P.cd[P.me][s.n]
 if force or not old or math.abs(old.ends-now-left)>.45 and (left>0 or old.total>0) or old.total~=d or old.block~=(en==0) then
  update(P.me,s.n,left,d)
  P.cd[P.me][s.n].block=en==0
  if s.wire then
   local key=s.shock and "CShock" or "C"..s.n
   send(key,string.format("C|%s|%.2f|%.2f",s.wire,left,d))
  end
 end
end
-- A consumed stone disappears from the bag. Preserve the last confirmed
-- cooldown independently of the recipient aura and the creation spell.
local function stoneStart(now,d)
 P.soulKnown=true P.soulEnd=now+d P.soulDuration=d
 if time then D.soulExpires=time()+d end
end
local function stoneAura(id,caster)
 if P.family[id]==P.soul and P.class=="WARLOCK" and caster==guid("player") then
  local now=GetTime()
  if not P.soulEnd or P.soulEnd<=now then stoneStart(now,P.soul.sec) end
 end
end
local function checkStone(now,force)
 if not P.soulEnd and D.soulExpires and time then
  local left=D.soulExpires-time()
  if left>0 and left<=1800 then P.soulEnd=now+left P.soulKnown=true end
  D.soulExpires=P.soulEnd and D.soulExpires or nil
 end
 if not P.soulKnown and not P.book[P.soul.n] then return end
 if P.soulSlot then
  local start,d,en=GetContainerItemCooldown(P.soulSlot[1],P.soulSlot[2])
  if en~=0 and start and d and d>3 and start+d>now and math.abs(start+d-(P.soulEnd or 0))>.25 then
   stoneStart(start,d)
   if time then D.soulExpires=time()+start+d-now end
  end
 end
 if P.soulEnd and now>=P.soulEnd then P.soulEnd=nil D.soulExpires=nil end
 local d=P.soulEnd and (P.soulDuration or P.soul.sec) or 0
 measuredCD(P.soul,P.soulEnd and P.soulEnd-d or 0,d,1,now,force)
end
local function poll(force)
 local now=GetTime()
 checkPotion(now,force)
 if P.class=="WARLOCK" then checkStone(now,force) end
 if force then
  local code=zoneKey(currentZone())
  if code then send("zone","L|"..code) end
  local ids="K|"
  for _,v in ipairs(P.list) do
   if v.wire and P.book[v.n] and (v.c==P.class or v.c=="RACIAL") and not P.excluded(v) and not tonumber(v.wire) and v.autoTex then
    local _,_,leaf=string.find(v.autoTex,"([%w_%-]+)$")
    if leaf and string.len(leaf)<=90 then send("icon"..v.wire,"T|"..v.wire.."|"..leaf) end
   end
   if v.wire and (P.book[v.n] or (v==P.soul and P.soulKnown)) and (v.c==P.class or v.c=="RACIAL") and not P.excluded(v) and string.len(ids)+string.len(v.wire)<228 then ids=ids..v.wire.."," end
  end
  send("hello",ids)
  local used=warriorUse[P.me]
  local current=used and P.cd[P.me] and P.cd[P.me][used.v.n]
  if current and current.ends>now and current.total>=30 and now-used.at<1900 then send("warriorUse","W|"..used.v.wire) end
 end
 -- Use the active Shock even if other ranks report only the GCD.
 local shock,shockStart,shockDuration,shockEnabled
 for _,s in ipairs(P.localCDs) do
  local b=P.book[s.n]
  if b and (s.c==P.class or s.c=="RACIAL") then
   local start,d,en=GetSpellCooldown(b.slot,"spell")
   if (not start or not d) and b.castAt then
    start=b.castAt d=math.max(0,s.sec-45*(P.elusiveRank or 0)) en=1
    if now>=start+d then b.castAt=nil d=0 end
   elseif start and d and (d>2.5 or (b.castAt and now-b.castAt>.5)) then b.castAt=nil end
   if start and d then
    if d<=1.6 then d=0 end
    if s.shock then
     if not shock or d>shockDuration or (d==shockDuration and en~=0 and shockEnabled==0) then
      shock,shockStart,shockDuration,shockEnabled=s,start,d,en
     end
    else
     measuredCD(s,start,d,en,now,force)
    end
   end
  end
 end
 if shock then measuredCD(shock,shockStart,shockDuration,shockEnabled,now,force) end
 for n,t in pairs(P.cd) do
  for name,x in pairs(t) do
   if x.wait and now>=x.ends and not x.block then
    x.wait=false P.cdDirty=true
    local mine=n==P.me
    local m=P.members[n]
    if P.by[name] and P.by[name].shock then
     for _,v in ipairs(P.cdLists.SHAMAN) do
      if v.shock and P.enabled(v,mine) and P.allowed(n,v,mine) then name=v.n break end
     end
    end
    -- Consume ready alerts while resting so they cannot replay on departure.
    if not P.resting() and not x.guess and P.by[name] and not P.sharedOther(n,P.by[name],x) and P.allowed(n,P.by[name],mine) and (mine or (m and P.prefs(n).show and UnitIsConnected(m.u) and now-(P.peers[n] or -100)<55)) and P.soundOn(n) and P.by[name] and P.enabled(P.by[name],mine) then P.play(P.tone(name,not mine),false,n,name,x.alertDuration) end
   end
  end
 end
end
local function isCC(e) return e.k=="CC" or e.k=="Root" or e.k=="Stun" end
function P.cc(e)
 return isCC(e) and D.visible[e.n]~=false and (D.ignore[e.n] or e.d>=D.min)
end
local function aura(id,c,g,d,remote,label)
 if remote and not P.ids[id] and P.members[remote] and P.members[remote].c=="PALADIN" then P.paladinAura(id) end
 if remote and not P.ids[id] then P.shamanAura(id) P.rogueAura(id) P.bindCorrosive(id) end
 local a=P.ids[id]
 if not a or not g or not c or (not remote and not P.owners[c]) then return end
 local now=GetTime()
 local key=g..":"..id..":"..c
 local prev=P.timers[key]
 if prev and now-prev.at<.4 and not remote and not a.maxStacks then return end
 local n=remote or P.owners[c] or "?"
 if not remote then
  -- Nampower already includes caster modifiers. Only estimate absent durations.
  if not d or d<=0 then
   d=a.d
   if n==P.me and a.n=="Gouge" then d=a.d+.5*(P.gougeRank or 0) end
   if n==P.me and a.permafrost then
    d=a.d+(P.permafrost or 0)
   end
  end
  if n==P.me and (not d or d<=0) and P.cp and now-P.cpTime<1 then
   if a.n=="Rupture" then d=6+2*P.cp elseif a.n=="Kidney Shot" then d=P.cp+a.r-1 end
  end
  if n==P.me then
   if d and d>0 then P.observed[id]=d end
   d=D.fixed[id] or d
  end
 end
 if a.n=="Hurricane" then
  if remote or n~=P.me or not D.visible.Hurricane or not P.hurricaneEnd then return end
  d=P.hurricaneEnd-now
 end
 if not d or d<=0 or d>7200 then return end
 local mob=label or (guid("target")==g and UnitName("target")) or ("#"..string.sub(g,-5))
 local e={key=key,tex=a.tex,n=a.n,k=a.k,r=a.r,id=id,d=d,at=now,ends=now+d,g=g,c=c,who=n,mob=mob,cc=isCC(a)}
 if a.maxStacks then e.maxStacks=a.maxStacks e.stacks=prev and prev.stacks or 1 end
 if a.n=="Smoke Bomb" and g==guid("player") then e.smokeSelf=true e.mob=P.me end
 if prev and remote and now-prev.at<.6 then e.at=prev.at e.seen=prev.seen end
 P.timers[key]=e
 if n==P.me and a.n~="Hurricane" and a.k~="DoT" and (isCC(a) or D.visible[a.n]~=false) then send(key,"A|"..id.."|"..c.."|"..g.."|"..d.."|"..mob) end
end
-- Personal penalties stay visible across target changes and are never synced.
local function penalty(id,ms,remove,inferred)
 if not id then return end
 local a=P.ids[id]
 if not a or not a.selfPenalty then
  if not P.book["Exit Strategy"] or P.localName(id)~="Fleeing" then return end
  P.bindRace("Fleeing",id) a=P.ids[id]
  if not a or not a.selfPenalty then return end
 end
 local key="personal:"..a.n
 local old=P.timers[key]
 if remove then P.timers[key]=nil return true end
 local now=GetTime()
 if old and now-old.at<.6 and (inferred or not ms or ms<=0) then return true end
 local d=D.fixed[id] or (ms and ms>0 and ms/1000) or a.d
 P.timers[key]={key=key,personal=true,id=id,k=a.k,n=a.n,r=1,who=P.me,mob=a.n,
  tex=a.tex or P.iconById(id) or P.by["Blood Fury"].tex,at=now,d=d,ends=now+d}
 return true
end
local function clearSmoke(g,id)
 if not P.ids[id] or P.ids[id].n~="Smoke Bomb" then return end
 for k,e in pairs(P.timers) do
  if e.g==g and e.id==id then
   if e.who==P.me then send(k,"Z|"..k) end
   P.timers[k]=nil
  end
 end
end
local function broken(e)
 local now=GetTime()
 if e and now-e.at>2 and e.ends-now>.6 and D.ccsound and D.windows[3].on and P.cc(e) and (P.channel~="RAID" or D.raidCC) then
  P.last=0 P.play(44)
 end
end
local function receive(msg,n)
 if not D.sync or not P.members[n] or string.len(msg)>240 then return end
 if string.sub(msg,2,2)=="~" then msg=string.gsub(msg,"~","|") end
 if string.sub(msg,1,2)=="W|" then
  if n~=P.me and P.members[n].c=="WARRIOR" then rememberWarrior(n,P.wire[string.sub(msg,3)]) end
  return
 end
 if string.sub(msg,1,2)=="B|" then
  local g=guid(P.members[n].u)
  if g then P.lostBuff(g,tonumber(string.sub(msg,3))) end
  return
 end
 if string.sub(msg,1,2)=="L|" then P.zones[n]={key=string.sub(msg,3),at=GetTime()} P.zoneCheck=0 return end
 if string.sub(msg,1,2)=="T|" then
  local _,_,code,leaf=string.find(msg,"^T|(%w+)|([%w_%-]+)$")
  local v=code and P.wire[code]
  if v and not tonumber(code) and (v.c==P.members[n].c or v.c=="RACIAL") and not v.autoTex and string.len(leaf)<=90 then
   v.tex="Interface\\Icons\\"..leaf
  end
  return
 end
 local _,_,s,l,d=string.find(msg,"^C|([^|]+)|([%d%.%-]+)|([%d%.]+)$")
 if string.sub(msg,1,2)=="K|" then
  local known={at=GetTime()}
  for key in string.gfind(string.sub(msg,3),"(%w+),") do known[key]=true end
  P.cdDirty=true P.known[n]=known P.peers[n]=known.at
  for name in pairs(P.cd[n] or {}) do
   local v=P.by[name]
   if v and v.c~="COMMON" and not known[v.wire] then P.cd[n][name]=nil end
  end
  return
 end
 if s and P.wire[s] then s=P.wire[s].n end
 l=tonumber(l) d=tonumber(d)
 if s and P.by[s] and not P.excluded(P.by[s]) and (P.by[s].c=="COMMON" or P.by[s].c=="RACIAL" or P.members[n].c==P.by[s].c) and d and l and d>=0 and d<=172800 and l>=-1 and l<=d+.1 then
  P.peers[n]=GetTime()
  if P.channel=="RAID" and not P.prefs(n).show and not P.soundOn(n) then return end
  update(n,s,l,d) P.cd[n][s].block=l<0
 elseif msg=="Q" then P.resync=math.min(P.resync or GetTime(),GetTime()+.5)
 elseif msg=="H" then P.peers[n]=GetTime()
 else
  local _,_,id,c,g,d,m=string.find(msg,"^A|(%d+)|(%w+)|(%w+)|([%d%.]+)|([^|]+)$")
  if id and P.owners[c]==n and tonumber(d) and (P.channel~="RAID" or D.raidDebuff or D.raidCC) then aura(tonumber(id),c,g,tonumber(d),n,m) end
  local _,_,k=string.find(msg,"^[XZ]|(.+)$")
  if k and P.timers[k] and P.timers[k].who==n then if string.sub(msg,1,1)=="X" then broken(P.timers[k]) end P.timers[k]=nil end
 end
end
local active={} P.stacks={}
local function tick()
 local now=GetTime()
 local stats=P.stats
 local started=stats and debugprofilestop and debugprofilestop()
 if stats then stats.ticks=stats.ticks+1 end
 local cp=GetComboPoints()
 if cp and cp>0 then P.cp=cp P.cpTime=now end
 local g=guid("target") P.target=g
 if P.restoreAt and now>=P.restoreAt then P.restoreBuffs(now) end
 if P.pendingBuff then P.verifyBuff(now) end
 P.background(now)
 for id in pairs(active) do active[id]=nil end
 local targetName,targetDead
 local scan=false
 if g then for _,e in pairs(P.timers) do if e.g==g then scan=true break end end end
 if scan then
  targetName=UnitName("target") targetDead=UnitIsDead("target")
  if stats then stats.scans=stats.scans+1 end
  for i=1,48 do local t,count,_,id=UnitDebuff("target",i) if not t then break end
   if id then active[id]=t P.stacks[id]=count end
  end
 end
 for k,e in pairs(P.timers) do
  local left=e.ends-now
  local gone=false
  if e.personal then
   if UnitIsDead("player") then P.timers[k]=nil end
  elseif g==e.g then
   e.mob=targetName or e.mob
   if active[e.id] then e.seen=true if e.id~=6358 and e.tex~=active[e.id] then P.observeIcon(e.id,active[e.id]) e.tex=P.ids[e.id].tex end e.count=P.stacks[e.id]
    if e.maxStacks and tonumber(e.count) then
     local count=math.max(1,math.min(e.maxStacks,tonumber(e.count)))
     if e.seenCount and count>e.seenCount and now-(e.scannedAt or 0)<.6 then e.at=now e.ends=now+e.d left=e.d end
     e.stacks=count e.seenCount=count e.scannedAt=now
    end
   elseif e.seen then gone=true end
   if targetDead then gone=true end
  end
  local audible=D.ccsound and D.windows[3].on and P.cc(e) and (P.channel~="RAID" or D.raidCC)
  if gone or left<=0 then
   if gone and not (g==e.g and targetDead) then broken(e) end
   if gone and e.who==P.me then send(k,(g==e.g and targetDead and "Z|" or "X|")..k) end
   P.timers[k]=nil
  elseif audible and not e.warn and left<=D.warn then e.warn=true P.play(41) end
 end
 local force=now>=(P.resync or 0)
 if force then P.resync=now+25 end
 poll(force)
 for k,v in pairs(P.queue) do
  P.queue[k]=nil
  if D.sync and P.channel then
   local msg=v[1]
   msg=string.gsub(msg,"^(C|[^|]+|)([%d%.]+)|",function(h,l) return h..math.max(0,tonumber(l)-(now-v[2])).."|" end)
   msg=string.gsub(msg,"^(A|%d+|%w+|%w+|)([%d%.]+)|",function(h,l) return h..math.max(0,tonumber(l)-(now-v[2])).."|" end)
   -- Keep chat escape markers out of the wire format.
   msg=string.gsub(msg,"[~%c%z]"," ")
   msg=string.gsub(msg,"|","~")
   if string.len(msg)<=240 then if stats then stats.sent=stats.sent+1 end SendAddonMessage("SpellWatcherV1",msg,P.channel) end
  end
  break
 end
 P.draw(true)
 if started then
  local elapsed=debugprofilestop()-started
  if elapsed>=0 then stats.total=stats.total+elapsed stats.peak=math.max(stats.peak,elapsed) end
 end
end
local f=CreateFrame("Frame")
local function updateHurricane(ms)
 local expires=ms and ms>0 and GetTime()+ms/1000 or nil
 if P.hurricaneEnd then
  for key,e in pairs(P.timers) do
   if e.n=="Hurricane" and e.who==P.me then
    if expires then e.ends=expires e.d=expires-e.at else P.timers[key]=nil end
   end
  end
 end
 P.hurricaneEnd=expires
end
local events={"SPELLCAST_CHANNEL_START","SPELLCAST_CHANNEL_UPDATE","SPELLCAST_CHANNEL_STOP","DEBUFF_ADDED_SELF","DEBUFF_REMOVED_SELF","UNIT_INVENTORY_CHANGED","DEBUFF_REMOVED_OTHER","AURA_CAST_ON_SELF","BUFF_ADDED_SELF","BUFF_ADDED_OTHER","BUFF_REMOVED_SELF","BUFF_REMOVED_OTHER","ZONE_CHANGED_NEW_AREA","PARTY_MEMBERS_CHANGED","RAID_ROSTER_UPDATE","SPELLS_CHANGED","CHAT_MSG_ADDON","SPELL_GO_SELF","SPELL_GO_OTHER","AURA_CAST_ON_OTHER","PLAYER_COMBO_POINTS","UNIT_PET","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","BAG_UPDATE"}
f:RegisterEvent("PLAYER_ENTERING_WORLD") f:RegisterEvent("PLAYER_LOGOUT")
function P.run(on)
 P.hurricaneEnd=nil
 P.resetHands()
 D.disabled=not on
 P.preview=false
 f:SetScript("OnUpdate",nil)
 for _,v in ipairs(events) do if on then f:RegisterEvent(v) else f:UnregisterEvent(v) end end
 if P.class=="WARLOCK" then
  for _,v in ipairs({"DEBUFF_ADDED_OTHER","DEBUFF_UPDATE_DURATION_SELF"}) do
   if on then f:RegisterEvent(v) else f:UnregisterEvent(v) end
  end
 end
 P.pendingBuff=nil P.lastBuffID=nil P.lastBuffReason=nil P.activeBuffs={} P.buffDirty=true P.queue={} P.peers={} P.zones={} P.known={} P.seen={} P.cd={} P.timers={} P.buffState={} P.used=nil P.cp=nil P.next=0 P.dirty=true
 for _,w in ipairs(P.frames) do w:Hide() end
 if on then
  P.enable() P.scan() P.roster()
  P.restoreAt=D.restoreBuffs and GetPlayerAuraDuration and (GetTime()+.5) or nil
  P.combat=UnitAffectingCombat("player")
  P.resync=0 send("request","Q")
  f:SetScript("OnUpdate",function()
   if not D.disabled and GetTime()>=P.next then P.next=GetTime()+.12 tick() end
  end)
 end
 P.status()
 P.refresh()
end
function P.enable()
 for _,key in ipairs({"NP_EnableSpellGoEvents","NP_EnableAuraCastEvents"}) do if pcall then pcall(SetCVar,key,"1") elseif GetCVar(key) then SetCVar(key,"1") end end
end
f:SetScript("OnEvent",function()
 if event=="PLAYER_LOGOUT" then if D and not D.disabled then P.flush() end return end
 if event=="PLAYER_ENTERING_WORLD" and not D then
  SpellWatcherDB=P.characterSettings(SpellWatcherDB)
  D=SpellWatcherDB P.db=D P.queue={} P.storage(D)
  for _,key in ipairs({"hideTalent","hideMissing","hideLevel"}) do if D[key]==nil then D[key]=true end end
  D.scale=D.scale or 100
  for _,v in ipairs(D.custom) do P.custom(v[1],v[2],v[3],v[4]) end
  for _,v in ipairs(D.extra) do if not P.ids[v[3]] then P.put(v[5] or "COMMON",v[1],v[2],v[4],true,{v[3]}) end end
  D.visible=D.visible or {} D.ignore=D.ignore or {} D.fixed=D.fixed or {}
  if not D.layout2 then
   for n,v in pairs(D.rules) do D.visible[n]=v D.ignore[n]=v end
   for id,v in pairs(D.adjust) do if type(id)=="number" and tonumber(v) and tonumber(v)>0 then D.fixed[id]=tonumber(v) end end
   for _,o in pairs(D.windows) do if o.size==30 then o.size=24 end end
   D.layout2=true
  end
  if not D.clickVersion then
   D.control=false D.clickTarget=2 D.clickCast=1 D.clickRequest=1 D.clickVersion=1
  end
  if D.unknown==nil then D.unknown=true end
  if D.mergeCD==nil then D.mergeCD=true end
  if D.mergeDebuff==nil then D.mergeDebuff=true end
  P.observed={}
  P.me=UnitName("player") P.class=class("player")
  P.setup() P.run(not D.disabled) return
 end
 if not D or D.disabled then return end
 if P.stats then P.stats.events=P.stats.events+1 end
 if event=="SPELLCAST_CHANNEL_START" then
  if P.hurricaneEnd then updateHurricane() end
  if P.class=="DRUID" and D.visible.Hurricane and (arg2=="Hurricane" or (arg2 and arg2==P.localName(16914))) then updateHurricane(tonumber(arg1)) end
 elseif event=="SPELLCAST_CHANNEL_STOP" or event=="SPELLCAST_CHANNEL_UPDATE" then
  if P.hurricaneEnd then updateHurricane(event=="SPELLCAST_CHANNEL_UPDATE" and tonumber(arg1) or nil) end
 elseif event=="PLAYER_ENTERING_WORLD" then P.scan() P.roster() P.dirty=true P.combat=UnitAffectingCombat("player")
 elseif event=="UNIT_INVENTORY_CHANGED" then if arg1=="player" then P.resetHands() end
 elseif event=="ZONE_CHANGED_NEW_AREA" then P.zoneCheck=0 P.resync=0
 elseif event=="BAG_UPDATE" then P.dirty=true
 elseif event=="PLAYER_REGEN_DISABLED" then P.combat=true P.cdDirty=true
 elseif event=="PLAYER_REGEN_ENABLED" then P.combat=false P.cdDirty=true
 elseif event=="PLAYER_COMBO_POINTS" then local v=GetComboPoints() if v>0 then P.cp=v P.cpTime=GetTime() end
 elseif event=="SPELLS_CHANGED" then if P.combat then P.scanLater=true else P.scan() end
 elseif event=="UNIT_PET" or event=="PARTY_MEMBERS_CHANGED" or event=="RAID_ROSTER_UPDATE" then P.roster()
 elseif event=="CHAT_MSG_ADDON" and arg1=="SpellWatcherV1" and arg3==P.channel then receive(arg2,arg4)
 elseif event=="DEBUFF_ADDED_SELF" or event=="DEBUFF_REMOVED_SELF" or event=="DEBUFF_ADDED_OTHER" then
  if event~="DEBUFF_ADDED_OTHER" and penalty(tonumber(arg3),nil,event=="DEBUFF_REMOVED_SELF" and tonumber(arg7)~=2) then return end
  if P.class=="WARLOCK" and (event~="DEBUFF_ADDED_OTHER" or arg1==guid("pet")) then
   local loss=event=="DEBUFF_REMOVED_SELF"
   P.potentialEvent(arg1,tonumber(arg3),tonumber(arg4),nil,loss and tonumber(arg7)~=2,loss)
  end
 elseif event=="DEBUFF_UPDATE_DURATION_SELF" then
  local id=tonumber(arg4)
  if P.potentialID(id) then P.potentialEvent(guid("player"),id,nil,tonumber(arg2)) end
 elseif event=="AURA_CAST_ON_SELF" then
  local id=tonumber(arg1)
  if P.class=="DRUID" and arg2==guid("player") then P.druidAura(id) end
  if P.class=="PALADIN" and arg2==guid("player") then P.paladinAura(id) end
  if id and not P.bids[id] and (P.book["Exit Strategy"] or P.book["Quel'dorei Meditation"]) then
   local name=P.localName(id)
   if name=="Fleeing" and P.book["Exit Strategy"] or name and P.book[name] and P.by[name] and P.by[name].c=="RACIAL" then
    P.bindRace(name,id)
   end
  end
  if id==23230 or (P.ids[id] and P.ids[id].selfPenalty) then
   penalty(id,tonumber(arg8))
   if id~=5229 then return end
  end
  if P.class=="ROGUE" or (P.members[P.owners[arg2]] and P.members[P.owners[arg2]].c=="ROGUE") then
   P.rogueAura(id)
   if P.ids[id] and P.ids[id].n=="Smoke Bomb" then
    aura(id,arg2,guid("player"),(tonumber(arg8) or 0)/1000) return
   end
  end
  if P.potentialID(id) then P.potentialEvent(guid("player"),id,nil,tonumber(arg8)) return end
  stoneAura(id,arg2)
  if P.class=="SHAMAN" and arg2==guid("player") then P.shamanAura(id) end
  if P.class=="WARRIOR" and P.family[id] and P.family[id].warriorShared then rememberWarrior(P.me,P.family[id]) end
  if id and P.class=="MAGE" and not P.bids[id] and arg2==guid("player") then
   local b=P.buffByName["Arcane Rupture"]
   local label=P.localName(id)
   if label then P.identifyVeins(id,label) end
   if label and (label==b.n or label==b.localized) then P.bids[id]={n=b.n,b=b,r=1,d=8} end
  end
  if P.bids[id] and arg2 and arg2==guid("player") then
   P.owners[arg2]=P.me
   P.trackBuff(id,arg2,arg2,(tonumber(arg8) or 0)/1000)
   if P.bids[id].n=="Blood Fury" then penalty(23230,nil,false,true)
   elseif P.bids[id].n=="Exit Strategy" then penalty(P.fleeID(),nil,false,true) end
  end
 elseif event=="BUFF_ADDED_OTHER" or event=="BUFF_ADDED_SELF" then
  if event=="BUFF_ADDED_SELF" then P.selfStack(tonumber(arg3),tonumber(arg4),false,tonumber(arg7)==2) end
  if event=="BUFF_ADDED_SELF" and tonumber(arg7)~=2 and P.identifyVeins(tonumber(arg3)) then
   local g=guid("player")
   local id=tonumber(arg3)
   if g and GetPlayerAuraDuration then
    for slot=0,31 do
     local sid,ms=GetPlayerAuraDuration(slot)
     if sid==id and ms and ms>0 then
      P.owners[g]=P.me
      P.trackBuff(id,g,g,60)
      local e=P.activeBuffs[g..":Icy Veins"]
      if e and e.id==id then e.ends=GetTime()+ms/1000 end
      break
     end
    end
   end
  end
  local v=P.pendingBuff
  if v and v.g==arg1 and v.id==tonumber(arg3) and tonumber(arg7)~=2 and GetTime()-v.at<1 then v.gain=true end
 elseif event=="BUFF_REMOVED_SELF" then
  local id=tonumber(arg3)
  if tonumber(arg7)==2 then P.selfStack(id,tonumber(arg4),true) else clearSmoke(guid("player"),id) end
  if P.bids[id] and tonumber(arg7)~=2 then P.lostBuff(guid("player"),id) end
  if D.sync and P.channel and P.bids[id] and not P.excluded(P.bids[id]) and tonumber(arg7)~=2 then send("B"..id,"B|"..id) end
 elseif event=="DEBUFF_REMOVED_OTHER" then
  local id=tonumber(arg3)
  local a=P.ids[id]
  if P.bids[id] and P.bids[id].b==P.potential then
   P.potentialEvent(arg1,id,tonumber(arg4),nil,tonumber(arg7)~=2,true) return
  end
  if P.bids[id] and P.bids[id].b.petDebuff and tonumber(arg7)~=2 then
   P.lostBuff(arg1,id)
   if P.pendingBuff and P.pendingBuff.g==arg1 and P.bids[P.pendingBuff.id].b.petDebuff then P.pendingBuff=nil end
  end
  if a and (a.frostEffect or a.watchRemoval) and tonumber(arg7)~=2 then
   for key,e in pairs(P.timers) do
    if e.g==arg1 and e.id==id then
     local dead=e.g==guid("target") and UnitIsDead("target")
     if e.cc and not dead then broken(e) end
     if e.who==P.me then send(key,(dead and "Z|" or "X|")..key) end
     P.timers[key]=nil
    end
   end
  end
 elseif event=="BUFF_REMOVED_OTHER" then
  if tonumber(arg7)~=2 then clearSmoke(arg1,tonumber(arg3)) P.lostBuff(arg1,tonumber(arg3)) end
 elseif event=="AURA_CAST_ON_OTHER" then
  local id=tonumber(arg1)
  stoneAura(id,arg2)
  if P.class=="WARLOCK" and arg3==guid("pet") and P.potentialID(id) then
   P.potentialEvent(arg3,id,nil,tonumber(arg8)) return
  end
  if P.class=="WARLOCK" and id and not P.bids[id] and arg2==guid("player") and arg3==guid("pet") then
   local label=P.localName(id)
   if label and (label==P.power.n or label==P.power.localized) then P.bindPower(id,false) end
  end
  if P.class=="SHAMAN" and (P.owners[arg2]==P.me or arg2==guid("player")) then P.shamanAura(id) end
  if not P.owners[arg2] and arg2 and P.bids[id] and arg2==guid("player") then P.owners[arg2]=P.me end
  if not P.owners[arg2] or (P.ids[id] and P.ids[id].selfPenalty) then return end
  local sourceMember=P.members[P.owners[arg2]]
  if (P.class=="PALADIN" and P.owners[arg2]==P.me) or (sourceMember and sourceMember.c=="PALADIN") then P.paladinAura(id) end
  if id and not P.ids[id] and not P.bids[id] then
   local source=P.owners[arg2]
   if (source==P.me and P.class=="ROGUE") or (P.members[source] and P.members[source].c=="ROGUE") then
    P.rogueAura(id) P.bindCorrosive(id)
   end
  end
  if P.bids[id] and (not P.ids[id] or P.owners[arg3] or (UnitIsFriend and P.guid("target")==arg3 and UnitIsFriend("player","target"))) then
   P.trackBuff(id,arg2,arg3,(tonumber(arg8) or 0)/1000) return
  end
  if id and not P.ids[id] and P.class=="WARLOCK" and P.owners[arg2]==P.me and P.localName(id)==P.harvest.n then P.bindHarvest(id,false) end
  if id and not P.ids[id] and P.hurricaneEnd and P.hurricaneEnd>GetTime() and P.owners[arg2]==P.me then
   local name=P.localName(id)
   if name and (name=="Hurricane" or name==P.localName(16914)) then
    P.ids[id]={n="Hurricane",k="Debuff",r=1,watchRemoval=true,tex=P.iconById(id)}
   end
  end
  if not P.ids[id] then P.discover(id,arg2,tonumber(arg5),tonumber(arg8)) return end
  if P.channel=="RAID" and P.owners[arg2]~=P.me and not D.raidCC and not D.raidDebuff then return end
  if P.debug then DEFAULT_CHAT_FRAME:AddMessage("Aura "..tostring(arg1).." ms "..tostring(arg8)) end
  aura(tonumber(arg1),arg2,arg3,(tonumber(arg8) or 0)/1000)
 elseif event=="SPELL_GO_SELF" and arg3 then
  P.owners[arg3]=P.me
  if P.class=="WARRIOR" then rememberWarrior(P.me,P.family[tonumber(arg2)]) end
  if P.class=="ROGUE" then
   local v=P.family[tonumber(arg2)]
   if v and (v.n=="Vanish" or v.n=="Blind") then
    local b=P.book[v.n]
    if b then b.castAt=GetTime() end
   end
  end
  if P.class=="WARLOCK" and (P.family[tonumber(arg2)]==P.soul or P.soulItems[tonumber(arg1)]) then stoneStart(GetTime(),P.soul.sec) end
  if P.bids[tonumber(arg2)] then P.buffCast(tonumber(arg2),arg3,arg4,tonumber(arg6)) end
  P.discover(tonumber(arg2),arg3)
  local tex=potion(tonumber(arg1))
  if tex then P.used={tex=tex,at=GetTime()} P.dirty=true end
 elseif event=="SPELL_GO_OTHER" then
  local n=P.owners[arg3] if not n or not P.members[n] then return end
  if P.channel=="RAID" and not D.discoverRaid and not P.prefs(n).show and not P.soundOn(n) then return end
  P.discover(tonumber(arg2),arg3)
  local sid=tonumber(arg2)
  local spec=P.soulItems[tonumber(arg1)] and P.soul or P.family[sid]
  if not spec and sid then
   local label=P.localName(sid)
   spec=P.alias[label] or P.by[P.hands[label] or label]
   if spec then P.family[sid]=spec end
  end
  if n~=P.me and spec and spec.warriorShared then rememberWarrior(n,spec) end
  local name=spec and spec.n
  local tex=potion(tonumber(arg1))
  if tex then name="Potion" if n and P.cd[n] and P.cd[n].Potion then P.cd[n].Potion.tex=tex end end
  if n and P.members[n] and P.by[name] and not P.excluded(P.by[name]) and GetTime()-(P.peers[n] or -100)>55 then
   P.seen[n]=P.seen[n] or {} P.seen[n][name]=true
   -- Only estimated peers need manual resets. Local and synced
   -- cooldowns already use the measured client state.
   if name=="Cold Snap" and n~=P.me and P.cd[n] then
    for _,key in ipairs(P.coldSnapTargets) do
     local old=P.cd[n][key]
     if old and old.guess then P.cd[n][key]=nil P.cdDirty=true end
    end
   end
   local d=D.seconds[name] or P.by[name].sec
   if d>0 then
    update(n,name,d,d,true) P.cd[n][name].tex=tex
    if P.by[name].warriorShared then
     for _,other in ipairs(P.warriorShared) do
      if other~=name then update(n,other,d,d,true) end
     end
    end
   end
  end
 end
end)
