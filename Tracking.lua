local P=SpellWatcher
P.petGUID={} P.activeBuffs={} P.buffObserved={} P.slotsByID={}
function P.near(u)
 if UnitPosition then
  local x,y,z=UnitPosition("player")
  local a,b,c=UnitPosition(u)
  if type(x)=="number" and type(y)=="number" and type(a)=="number" and type(b)=="number" and (x~=0 or y~=0) and (a~=0 or b~=0) then

   local h=(z or 0)-(c or 0)
   return (a-x)^2+(b-y)^2+h*h<=1600
  end
 end
 if CheckInteractDistance and CheckInteractDistance(u,4) then return true end
end
function P.identifyVeins(id,label)
 if not id or id<=0 or P.class~="MAGE" then return end
 if not P.bids[id] and (label or P.localName(id))=="Icy Veins" then
  local b=P.buffByName["Icy Veins"]
  P.bids[id]={b=b,n=b.n,r=1,d=60}
 end
 return P.bids[id] and P.bids[id].n=="Icy Veins"
end
function P.buffBook()
 P.buffNames={} P.buffSlots={} P.slotsByID={}
 for _,b in ipairs(P.buffs) do
  b.localized=P.localName(b.ranks[1])
  if not b.derived then b.tex=P.iconById(b.ranks[1]) or b.tex end
  P.buffNames[b.localized or b.n]=b
  for i,id in ipairs(b.ranks) do
   local info=P.bids[id]
   if id>0 and not b.procOnly and not b.seals and b.n~="Bloodlust" and GetSpellDuration and not b.untilRemoved and not b.baseDuration and not b.rogueDuration and not b.racialDuration then
    local d=GetSpellDuration(id,1)
    if d and d>0 then info.d=d/1000 if i==table.getn(b.ranks) then b.d=info.d end end
   end
  end
 end
end
function P.recordSlot(i,n,r,id,t)
 if id and id>0 then P.slotsByID[id]=i end
 local b=P.buffByName[P.hands[n] or n] or P.buffNames[n] or (P.bids[id] and P.bids[id].b)
 if id==5229 or (P.class=="DRUID" and n=="Enrage") then b=P.bids[5229].b end
 if not b then return end
 local _,_,rank=string.find(r or "","(%d+)")
 local num=tonumber(rank) or 1
 local sid=b.ranks[num]
 if id and id>0 and (not P.bids[id] or P.excluded(P.bids[id])) and P.hands[n] then
  P.bids[id]={n=b.n,b=b,r=num,d=b.d} sid=id
  if P.by[b.n] then P.family[id]=P.by[b.n] end
 end
 if sid then P.buffSlots[sid]={slot=i,name=n,rank=r} end
 b.tex=t or b.tex b.localized=n
end
local function selfEnabled(e)
 if e.b.noRefresh or e.d<60 then return P.db.selfShort end
 return P.db.selfLong
end
-- Player and demon receive independent copies. Never add their stacks together.
local potentialIDs={}
function P.potentialID(id)
 if not id or id<=0 or P.class~="WARLOCK" then return false end
 if potentialIDs[id]~=nil then return potentialIDs[id] end
 local b=P.potential
 local name=P.localName(id)
 local match=name==b.n or (name and name==b.localized)
 potentialIDs[id]=match or false
 if match then
  if b.ranks[1]<0 then b.ranks[1]=id end
  P.bids[id]={n=b.n,b=b,d=20,r=1}
  b.tex=P.iconById(id) or b.tex
 end
 return match
end
function P.potentialEvent(g,id,count,ms,remove,loss)
 if not g or not P.potentialID(id) then return end
 local b=P.potential
 local key=g..":"..b.n
 local old=P.activeBuffs[key]
 if remove then
  if old and old.id==id then P.activeBuffs[key]=nil P.buffDirty=true end
  return
 end
 local player=P.guid("player")
 local pet=g~=player
 if not player or (pet and g~=P.guid("pet")) or not P.buffEnabled(b) then return end
 local now=GetTime()
 if old and old.ends<=now then old=nil end
 local d=P.db.buffFixed[b.ranks[1]] or b.d
 local e=old or {key=key,g=g,b=b,n=b.n,buff=true,onSelf=true,who=P.me,class=P.class,
  petCopy=pet,mob=pet and (UnitName("pet") or "Pet") or P.me}
 e.id=id e.tex=b.tex e.d=d
 if not loss or not old then
  e.ends=now+((ms and ms>0 and not P.db.buffFixed[b.ranks[1]]) and ms/1000 or d)
  e.at=e.ends-d
 end
 if count and count>0 then e.stacks=math.min(3,count)
 elseif not e.stacks then e.stacks=1 end
 P.activeBuffs[key]=e P.buffDirty=true
end
local function recipient(e)
 if e.b.petDebuff or e.petCopy then
  if P.guid("pet")==e.g then return "pet" end
  return
 end
 if e.onSelf and e.g==P.guid("player") then return "player",P.group end
 local m=P.members[e.mob]
 if m and P.guid(m.u)==e.g then return m.u,m.g end
 if P.guid("target")==e.g then return "target" end
end
function P.trackBuff(id,c,g,d,at,restoring)
 local a=P.bids[id]
 if not a or a.b==P.potential or not g or P.owners[c]~=P.me then return end
 local onSelf=g==P.guid("player")
 if a.b.petDebuff then
  if c~=P.guid("player") or g~=P.guid("pet") or UnitIsDead("pet") then return end
  onSelf=true
  if P.pendingBuff and P.pendingBuff.g==g and P.bids[P.pendingBuff.id].b==a.b then P.pendingBuff=nil end
 elseif onSelf and c~=g then return end
 if a.n=="Arcane Rupture" and not onSelf then return end
 local exclusive=a.b.exclusive or a.b.selfArmor or a.b.seals
 if exclusive then
  if not onSelf then return end
  local when=at or GetTime()
  local v=P.pendingBuff
  if v and v.g==g and (P.bids[v.id].b.exclusive or P.bids[v.id].b.selfArmor or P.bids[v.id].b.seals)==exclusive and v.at<=when then P.pendingBuff=nil end
  -- Clear obsolete warnings even when the new exclusive buff is hidden.
  for _,name in ipairs(exclusive) do
   local key=g..":"..name
   local old=P.activeBuffs[key]
   if old and old.at>when then return end
   if old and name~=a.n then P.activeBuffs[key]=nil P.buffDirty=true end
  end
 end
 P.lastBuffID=id
 if P.pendingBuff and P.pendingBuff.g==g and P.pendingBuff.id==id then P.pendingBuff=nil end
 local n=onSelf and P.me or P.owners[g]
 if not n and g==P.guid("target") and (not UnitIsFriend or UnitIsFriend("player","target")) then n=UnitName("target") end
 if not n then
  for _,r in ipairs(P.rows) do
   if P.guid(r.u)==g then n=r.n P.owners[g]=n break end
  end
 end
 -- Supersede only on an observed application, never on a cast attempt.
 if a.b.maxTargets then
  local when=at or GetTime()
  local count,oldest=0,nil
  for _,entry in pairs(P.activeBuffs) do
   if entry.b==a.b and entry.g~=g then
    if entry.at>when then return end
    count=count+1
    if not oldest or oldest.at>entry.at then oldest=entry end
   end
  end
  if oldest and count>=a.b.maxTargets then
   P.activeBuffs[oldest.key]=nil P.buffDirty=true
  end
  local v=P.pendingBuff
  if v and v.g~=g and P.bids[v.id].b==a.b and v.at<=when then P.pendingBuff=nil end
 end
 if not n or (n==P.me and not onSelf) or (P.petGUID[g] and not a.b.petDebuff) then P.lastBuffReason="recipient unavailable" return end
 local D=P.db local b=a.b
 if (b.selfOnly or b.noRefresh) and not onSelf then return end
 -- Only infer the independent bonus from a fresh, confirmed application.
 if b.n=="Ice Barrier" and P.turtle and not restoring then
  local live=P.activeBuffs[g..":Icy Veins"]
  if not live or live.id<0 or GetTime()-live.at>1 then P.trackBuff(-11426,c,g,60,at) end
 end
 if not P.buffEnabled(b) then P.lastBuffReason="spell disabled" return end
 if b.n=="Bloodlust" and not restoring then
  if onSelf and d>0 and d<=6 then return end
  d=onSelf and 30 or 6
 end
 if b.baseDuration then d=b.baseDuration end
 if d<=0 then d=b.n=="Slice and Dice" and P.sliceSeconds() or a.d end
 if b.n~="Bloodlust" or onSelf then
  if d>0 then P.buffObserved[id]=d end
  d=D.buffFixed[id] or D.buffFixed[b.ranks[a.r]] or d
 end
 if b.untilRemoved then d=0 end
 if not b.untilRemoved and d<=0 then P.lastBuffReason="duration unavailable" return end
 P.lastBuffReason="tracked"
 local key=g..":"..b.n
 local old=P.activeBuffs[key] local now=at or GetTime()
 if old and old.id==id and now-old.at<.3 and not b.maxStacks then return end
 local m=P.members[n]
 P.activeBuffs[key]={key=key,g=g,id=id,n=b.n,b=b,buff=true,mob=n,who=P.me,at=now,d=d,untilRemoved=b.untilRemoved,ends=b.untilRemoved and 1e12 or now+d,
  tex=b.tex or P.iconById(id),onSelf=onSelf,class=onSelf and P.class or (m and m.c),member=m and true}
 if b.maxStacks then
  local entry=P.activeBuffs[key]
  entry.maxStacks=b.maxStacks entry.stacks=b.charges and b.maxStacks or (old and old.stacks or 1)
  if restoring and UnitBuff then
   for i=1,32 do
    local tex,count,sid=UnitBuff("player",i)
    if not tex then break end
    if sid==id then entry.stacks=math.min(b.maxStacks,math.max(1,count or 1)) break end
   end
  end
 end
 P.buffDirty=true
end
function P.selfStack(id,count,loss,modified)
 if P.class=="ROGUE" then P.rogueAura(id)
 elseif P.class=="PALADIN" then P.paladinAura(id)
 else return end
 local a=P.bids[id]
 if not a or not a.b.maxStacks then return end
 local g=P.guid("player")
 if not g then return end
 local key=g..":"..a.n
 local e=P.activeBuffs[key]
 if a.b.charges and (loss or modified or (e and count and count>0 and count<e.stacks)) then
  if e and e.id==id and count then
   if count<=0 then P.activeBuffs[key]=nil else e.stacks=math.min(a.b.maxStacks,count) end
   P.buffDirty=true
  end
  return
 end
 if not loss and (not e or GetTime()-e.at>.3) then
  P.owners[g]=P.me P.trackBuff(id,g,g,0) e=P.activeBuffs[key]
 end
 if e and count and count>0 then e.stacks=math.min(a.b.maxStacks,count) P.buffDirty=true end
end
-- The duration API does not identify the caster. Only restore effects
-- that cannot be granted by another player.
local personal={["Frost Ward"]=true,["Fire Ward"]=true,["Mana Shield"]=true,["Icy Veins"]=true,["Arcane Rupture"]=true,["Presence of Mind"]=true,["Arcane Power"]=true,["Ice Block"]=true,["Ice Barrier"]=true}
for _,name in ipairs({"Tiger's Fury","Barkskin","Barkskin (Feral)","Berserk",
 "Frenzied Regeneration","Nature's Grasp","Fade","Inner Focus","Ascendance",
 "Feedback","Sun's Embrace","Spirit Walk"}) do personal[name]=true end
function P.restoreBuffs(now)
 P.restoreAt=nil
 if not P.db.restoreBuffs or not GetPlayerAuraDuration then return end
 local g=P.guid("player")
 if not g then return end
 P.owners[g]=P.me
 if P.class=="WARLOCK" then
  for slot=32,47 do
   local id,ms=GetPlayerAuraDuration(slot)
   if ms and ms>0 and P.potentialID(id) then
    local stacks
    if UnitDebuff then
     for i=1,16 do
      local tex,count,_,sid=UnitDebuff("player",i)
      if not tex then break end
      if sid==id then stacks=count break end
     end
    end
    P.potentialEvent(g,id,stacks,ms)
    break
   end
  end
 end
 for slot=0,31 do
  local id,ms=GetPlayerAuraDuration(slot)
  if P.class=="SHAMAN" then P.shamanAura(id) end
  if P.class=="DRUID" then P.druidAura(id) end
  if P.class=="ROGUE" then P.rogueAura(id) elseif P.class=="PALADIN" then P.paladinAura(id) end
  P.identifyVeins(id)
  local a=P.bids[id]
  if a and (a.b.c==P.class or a.b.c=="RACIAL") and (a.b.selfOnly or a.b.selfArmor or personal[a.n]) and
     (a.b.untilRemoved or (type(ms)=="number" and ms>0)) and P.buffEnabled(a.b) then
   local key=g..":"..a.n
   if not P.activeBuffs[key] then
    P.trackBuff(id,g,g,a.d,nil,true)
    local e=P.activeBuffs[key]
    if e and not e.untilRemoved then
     e.ends=now+ms/1000
     e.at=e.ends-math.max(e.d,ms/1000)
    end
   end
  end
 end
end
function P.lostBuff(g,id)
 local a=P.bids[id]
 if not a or not g then return end
 local e=P.activeBuffs[g..":"..a.n]
 if e and (e.id==id or P.bids[e.id]==a or (a.b.petDebuff and e.b==a.b)) then
  if e.untilRemoved or e.b.procOnly or e.b.noRefresh or e.b.rogueDuration then P.activeBuffs[e.key]=nil else e.check=GetTime()+.4 end
  P.buffDirty=true
 end
end
local function missing(e)
 if e.b.procOnly or e.b.noRefresh or e.d<60 or not P.db.missing then P.activeBuffs[e.key]=nil
 else e.missing=true e.ends=0 end
end
local function hasBuff(u,e)
 if not UnitBuff or (UnitIsVisible and not UnitIsVisible(u)) then return end
 local known=false
 for i=1,32 do
  local t,_,id=UnitBuff(u,i)
  if not t then break end
  if type(id)=="number" and id>0 then
   known=true
   if P.bids[id] and P.bids[id].b==e.b then return true end
  elseif t==e.tex then return true end
 end
 if known then return false end
end
local function warn(e)
 local D=P.db
 if P.combat then return math.min(e.d*.2,60,D.warnIn) end
 return math.min(e.d*.2,180,D.warnOut)
end
local function eligible(e,now)
 return e.d>=60 and (e.missing or (e.ends>now and e.ends-now<=warn(e)))
end
-- Only the display window changes. Rebuff clicks always use eligible().
local function visibleWarning(e,now)
 return eligible(e,now) or (P.debugExpiry and e.d>=60 and e.ends>now and e.ends-now<=3600)
end
local function groupKey(e,sub)
 if string.find(e.n,"^Prayer of ") or e.n=="Gift of the Wild" or e.n=="Arcane Brilliance" then return e.n..":"..(sub or 0) end
 if string.find(e.n,"^Greater Blessing") then return e.n..":"..(e.class or "") end
 return e.n
end
local function earlier(a,b)
 if a.ends==b.ends then return a.key<b.key end
 return a.ends<b.ends
end
local rows,groups={},{}
function P.buffRows(now)
 local D=P.db
 if not P.buffDirty and now<(P.buffAt or 0) and P.lastTarget==P.target and P.lastCombat==P.combat then return rows end
 P.lastTarget=P.target P.lastCombat=P.combat P.buffAt=now+.45 P.buffDirty=nil
 for i=table.getn(rows),1,-1 do rows[i]=nil end
 table.setn(rows,0)
 for k in pairs(groups) do groups[k]=nil end
 local raid=P.channel=="RAID"
 for key,e in pairs(P.activeBuffs) do
  local u,sub=recipient(e)
  e.grouped=nil
  if (e.b.petDebuff or e.b==P.potential) and (not u or UnitIsDead(u)) then P.activeBuffs[key]=nil
  elseif (e.member and not P.members[e.mob]) or (not u and now>e.at+e.d+300) then P.activeBuffs[key]=nil
  elseif u and UnitIsDead(u) then e.dead=true
  elseif u and (e.onSelf or u=="target" or UnitIsConnected(u)) then
   if e.dead then e.dead=nil if not hasBuff(u,e) then missing(e) end end
   if e.check and e.check<=now then
    e.check=nil
    if (not UnitIsVisible or UnitIsVisible(u)) and not hasBuff(u,e) then missing(e) end
   end
   if e.untilRemoved and e.onSelf and now-e.at>1 and now>=(e.nextCheck or 0) then
    e.nextCheck=now+1
    if hasBuff(u,e)==false then P.activeBuffs[key]=nil end
   end
   if e.ends<=now and not e.missing then missing(e) end
   local long=e.d>=60 and not e.b.noRefresh
   local show=long and visibleWarning(e,now) and (not raid or D.raidBuff==3 or D.raidBuff==4 or (D.raidBuff==2 and sub==P.group))
   if e.onSelf then show=selfEnabled(e) and (not long or visibleWarning(e,now))
   elseif not long then show=D.allBuffs or P.target==e.g end
   if e.petCopy then
    local own=P.activeBuffs[(P.guid("player") or "")..":"..e.n]
    if own and own.ends>now and not UnitIsDead("player") then show=false end
   end
   if P.activeBuffs[key] and show and P.buffEnabled(e.b) and (not e.missing or D.missing) then
    if not e.onSelf and raid and long and D.raidBuff==3 then
     local k=groupKey(e,sub)
     if not groups[k] then groups[k]={} end
     table.insert(groups[k],e)
    else table.insert(rows,e) end
   end
  end
 end
 for _,t in pairs(groups) do table.sort(t,earlier) t[1].grouped=t table.insert(rows,t[1]) end
 P.weaponRows(rows,now)
 table.sort(rows,earlier)
 return rows
end
function P.canRebuff(e)
 if not e or e.weapon or not e.buff or (e.b and (e.b.procOnly or e.b.noRefresh)) or P.preview or P.db.disabled or P.db.noRebuff[e.n] or P.combat or UnitAffectingCombat("player") or UnitIsDead("player") then return end
 if P.activeBuffs[e.key]~=e or not eligible(e,GetTime()) or not P.buffEnabled(e.b) then return end
 if e.onSelf and not selfEnabled(e) then return end
 if e.check or e.dead or (e.ends<=GetTime() and not e.missing) then return end
 local u=recipient(e) local slot=P.buffSlots[e.id]
 if not u or not slot or (UnitIsVisible and not UnitIsVisible(u)) or UnitIsDead(u) or not UnitIsConnected(u) or (UnitIsFriend and not UnitIsFriend("player",u)) then return end
 local n,r=GetSpellName(slot.slot,"spell")
 if n==slot.name and r==slot.rank and CastSpellNoQueue then return u,slot.slot end
end
function P.rebuff(e)
 local u,i=P.canRebuff(e)
 if not u or (SpellIsTargeting and SpellIsTargeting()) then return end
 if e.missing and hasBuff(u,e) then P.activeBuffs[e.key]=nil P.buffDirty=true return end
 if GetTime()<(e.retry or 0) then return end
 e.retry=GetTime()+1
 CastSpellNoQueue(i,0,u)
end

-- Validate a recent successful cast only when its own aura event was absent.
-- Never infer ownership from another player's aura alone.
function P.buffCast(id,c,g,hits)
 local a=P.bids[id]
 if not a or a.b.procOnly or a.b==P.potential or not c then return end
 P.lastBuffID=id P.lastBuffReason="waiting for aura"
 if a.b.petDebuff then
  if c~=P.guid("player") then return end
  g=P.guid("pet")
 elseif a.b.selfOnly or a.b.selfArmor or a.b.noRefresh or a.n=="Arcane Rupture" then
  if c~=P.guid("player") then return end
  g=c
 elseif not P.buffEnabled(a.b) then P.lastBuffReason="spell disabled" return end
 if not g or g=="0x0000000000000000" or hits==0 then P.lastBuffReason="no direct hit" return end
 local old=P.activeBuffs[g..":"..a.n]
 if old and old.id==id and GetTime()-old.at<.25 then P.lastBuffReason="tracked" return end
 P.pendingBuff={id=id,c=c,g=g,at=GetTime()}
end
function P.verifyBuff(now)
 local v=P.pendingBuff
 if not v or now-v.at<.18 then return end
 local a=P.bids[v.id]
 local m=P.members[P.owners[v.g]]
 local u=v.g==P.guid("player") and "player" or (m and m.u or "target")
 local inspect=UnitBuff
 if a.b.petDebuff then u="pet" inspect=UnitDebuff end
 local confirmed=v.gain
 if not confirmed and (not v.attempted or now-v.at>=.65) and inspect and P.guid(u)==v.g then
  for i=1,32 do
   local t,_,id,extra=inspect(u,i)
   if not t then break end
   if a.b.petDebuff and extra and extra~=v.id then
    local name=P.localName(extra)
    if name and (name==P.power.n or name==P.power.localized) then
     P.bindPower(extra,false) v.id=extra confirmed=true break
    end
   end
   if extra==v.id or (not a.b.petDebuff and id==v.id) then confirmed=true break end
  end
 end
 if confirmed then
  P.pendingBuff=nil
  local d=GetSpellDuration and GetSpellDuration(v.id)
  P.trackBuff(v.id,v.c,v.g,a.n=="Slice and Dice" and 0 or (d and d>0 and d/1000 or a.d),v.at)
 elseif now-v.at>=.65 then
  P.pendingBuff=nil P.lastBuffReason="no matching aura received"
 else v.attempted=true end
end
function P.buffReport()
 local D=P.db local o=D.windows[6] local now=GetTime()
 local function log(s) DEFAULT_CHAT_FRAME:AddMessage("Spell Watcher / "..s) end
 local state="enabled"
 if D.disabled then state="paused" elseif not o.on then state="Show OFF" elseif o.combat and not P.combat then state="combat only" elseif o.opacity==0 then state="opacity 0" elseif P.preview then state="preview" end
 log("My Buffs: "..state.." / "..(D.allBuffs and "all targets" or "current target").." / frame "..(P.frames[6]:IsShown() and "shown" or "hidden"))
 local count=0
 for _,e in pairs(P.activeBuffs) do
  count=count+1
  if count<=6 then
   local u,sub=recipient(e)
   local reason="eligible"
   if not P.buffEnabled(e.b) then reason="spell disabled"
   elseif not u then reason="target unavailable"
   elseif UnitIsDead(u) then reason="dead"
   elseif u~="target" and not UnitIsConnected(u) then reason="offline"
   elseif e.onSelf and not selfEnabled(e) then reason=(e.b.noRefresh or e.d<60) and "self short OFF" or "self long OFF"
   elseif not e.onSelf and e.d<60 and not D.allBuffs and P.target~=e.g then reason="select recipient"
   elseif not e.onSelf and e.d>=60 and P.channel=="RAID" and (D.raidBuff==1 or (D.raidBuff==2 and sub~=P.group)) then reason="raid filter"
   elseif not e.b.noRefresh and e.d>=60 and not eligible(e,now) and visibleWarning(e,now) then reason="debug display only"
   elseif not e.b.noRefresh and e.d>=60 and not eligible(e,now) then reason="warning at "..math.floor(warn(e)).."s" end
   log(e.n.." / "..e.mob.." / "..(e.untilRemoved and "Active" or e.missing and "Missing" or P.secondsText(e.ends-now).."s").." / "..reason)
  end
 end
 log("Tracked: "..count.." / Last: "..tostring(P.lastBuffID or "-").." / "..(P.lastBuffReason or "no registered cast observed"))
end

-- Vanilla returns (present, remaining ms, charges) for each hand.
-- Read the hidden tooltip on application or swap, never on every redraw.
local weaponTip
local coatings={
 {"Agitating Poison","INV_Potion_20"},{"Dissolvent Poison","INV_Potion_22"},
 {"Corrosive Poison","INV_Potion_19"},{"Instant Poison","Ability_Poisons"},
 {"Deadly Poison","Ability_Rogue_DualWeild"},{"Crippling Poison","Ability_PoisonSting"},
 {"Wound Poison","INV_Misc_Herb_16"},{"Mind-numbing Poison","Spell_Nature_NullifyPoison"},
 {"Wizard Oil","INV_Potion_105"},{"Mana Oil","INV_Potion_100"},
 {"Sharpening Stone","INV_Stone_SharpeningStone_05"},{"Weightstone","INV_Stone_WeightStone_05"},
 {"Sharpened","INV_Stone_SharpeningStone_05"},{"Weighted","INV_Stone_WeightStone_05"}
}
local function weaponLabel(slot)
 if not weaponTip then
  weaponTip=CreateFrame("GameTooltip","SpellWatcherCoatingTip",UIParent,"GameTooltipTemplate")
 end
 local t=weaponTip
 t:SetOwner(UIParent,"ANCHOR_NONE") t:ClearLines() t:SetInventoryItem("player",slot)
 local label,icon
 for i=2,(t:NumLines() or 0) do
  local line=getglobal("SpellWatcherCoatingTipTextLeft"..i)
  local s=line and line:GetText()
  if s then
   s=string.gsub(string.gsub(s,"|c%x%x%x%x%x%x%x%x",""),"|r","")
   local _,_,name=string.find(s,"^%s*(.-)%s*%(%s*%d+[^%)]*%)%s*$")
   if name and name~="" then
    label=name
    local lower=string.lower(name)
    for _,v in ipairs(coatings) do
     if string.find(lower,string.lower(v[1]),1,true) then
      icon="Interface\\Icons\\"..v[2] break
     end
    end
    if icon then break end
   end
  end
 end
 t:Hide()
 return label or "Weapon enchant",icon or (GetInventoryItemTexture and GetInventoryItemTexture("player",slot))
end
local hands={}
function P.resetHands()
 hands[16]=nil hands[17]=nil P.buffDirty=true
end
local function checkHand(rows,now,slot,hand,on,ms)
 if not on or on==0 or not ms or ms<=0 then hands[slot]=nil return end
 local left=ms/1000
 local e=hands[slot]
 local link=GetInventoryItemLink and GetInventoryItemLink("player",slot)
 if not e or e.link~=link or math.abs(e.ends-now-left)>2 or (e.retry and now>=e.retry) then
  local name,tex=weaponLabel(slot)
  e={key="weapon"..slot,weapon=true,buff=true,onSelf=true,class=P.class,who=P.me,
     n=name,tex=tex,mob=hand.." "..name,link=link,d=math.max(1800,left)}
  if name=="Weapon enchant" then e.retry=now+15 end
  hands[slot]=e
 end
 e.ends=now+left
 if visibleWarning(e,now) then table.insert(rows,e) end
end
function P.weaponRows(rows,now)
 if not GetWeaponEnchantInfo or not P.db.selfLong or P.db.weaponBuffs==false then return end
 local mh,mt,mc,oh,ot=GetWeaponEnchantInfo()
 checkHand(rows,now,16,"MH",mh,mt)
 checkHand(rows,now,17,"OH",oh,ot)
end
