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
function P.buffBook()
 P.buffNames={} P.buffSlots={} P.slotsByID={}
 for _,b in ipairs(P.buffs) do
  b.localized=P.localName(b.ranks[1])
  b.tex=P.iconById(b.ranks[1]) or b.tex
  P.buffNames[b.localized or b.n]=b
  for i,id in ipairs(b.ranks) do
   local info=P.bids[id]
   if GetSpellDuration and not b.untilRemoved and not b.baseDuration then
    local d=GetSpellDuration(id,1)
    if d and d>0 then info.d=d/1000 if i==table.getn(b.ranks) then b.d=info.d end end
   end
  end
 end
end
function P.recordSlot(i,n,r,id,t)
 if id and id>0 then P.slotsByID[id]=i end
 local b=P.buffNames[n] or P.buffByName[P.hands[n] or n] or (P.bids[id] and P.bids[id].b)
 if not b then return end
 local _,_,rank=string.find(r or "","(%d+)")
 local num=tonumber(rank) or 1
 local sid=b.ranks[num]
 if id and id>0 and not P.bids[id] and P.hands[n] then
  P.bids[id]={n=b.n,b=b,r=num,d=b.d} sid=id
  if P.by[b.n] then P.family[id]=P.by[b.n] end
 end
 if sid then P.buffSlots[sid]={slot=i,name=n,rank=r} end
 b.tex=t or b.tex b.localized=n
end
local function selfEnabled(e)
 if e.d<60 then return P.db.selfShort end
 return P.db.selfLong
end
local function recipient(e)
 if e.onSelf and e.g==P.guid("player") then return "player",P.group end
 local m=P.members[e.mob]
 if m and P.guid(m.u)==e.g then return m.u,m.g end
 if P.guid("target")==e.g then return "target" end
end
function P.trackBuff(id,c,g,d,at)
 local a=P.bids[id]
 if not a or not g or P.owners[c]~=P.me then return end
 local onSelf=g==P.guid("player")
 if onSelf and c~=g then return end
 local armor=a.b.selfArmor
 if armor then
  if not onSelf then return end
  local when=at or GetTime()
  local v=P.pendingBuff
  if v and v.g==g and P.bids[v.id].b.selfArmor==armor and v.at<=when then P.pendingBuff=nil end
  -- Clear obsolete warnings even when the new armor is hidden.
  for _,name in ipairs(armor) do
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
 if not n or (n==P.me and not onSelf) or P.petGUID[g] then P.lastBuffReason="recipient unavailable" return end
 local D=P.db local b=a.b
 if not P.buffEnabled(b) then P.lastBuffReason="spell disabled" return end
 if b.baseDuration then d=b.baseDuration end
 if d<=0 then d=a.d end
 if d>0 then P.buffObserved[id]=d end
 d=D.buffFixed[id] or d
 if b.untilRemoved then d=0 end
 if not b.untilRemoved and d<=0 then P.lastBuffReason="duration unavailable" return end
 P.lastBuffReason="tracked"
 local key=g..":"..b.n
 local old=P.activeBuffs[key] local now=at or GetTime()
 if old and old.id==id and now-old.at<.3 then return end
 local m=P.members[n]
 P.activeBuffs[key]={key=key,g=g,id=id,n=b.n,b=b,buff=true,mob=n,who=P.me,at=now,d=d,untilRemoved=b.untilRemoved,ends=b.untilRemoved and 1e12 or now+d,
  tex=b.tex or P.iconById(id),onSelf=onSelf,class=onSelf and P.class or (m and m.c),member=m and true}
 P.buffDirty=true
end
function P.lostBuff(g,id)
 local a=P.bids[id]
 if not a or not g then return end
 local e=P.activeBuffs[g..":"..a.n]
 if e and (e.id==id or P.bids[e.id]==a) then
  if e.untilRemoved then P.activeBuffs[e.key]=nil else e.check=GetTime()+.4 end
  P.buffDirty=true
 end
end
local function missing(e)
 if e.d<60 or not P.db.missing then P.activeBuffs[e.key]=nil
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
  if (e.member and not P.members[e.mob]) or (not u and now>e.at+e.d+300) then P.activeBuffs[key]=nil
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
   local long=e.d>=60
   local show=long and eligible(e,now) and (not raid or D.raidBuff==3 or D.raidBuff==4 or (D.raidBuff==2 and sub==P.group))
   if e.onSelf then show=selfEnabled(e) and (not long or eligible(e,now))
   elseif not long then show=D.allBuffs or P.target==e.g end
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
 table.sort(rows,earlier)
 return rows
end
function P.canRebuff(e)
 if not e or not e.buff or P.preview or P.db.disabled or P.db.noRebuff[e.n] or P.combat or UnitAffectingCombat("player") or UnitIsDead("player") then return end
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
 if not a or not c then return end
 P.lastBuffID=id P.lastBuffReason="waiting for aura"
 if a.b.selfArmor then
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
 local confirmed=v.gain
 if not confirmed and (not v.attempted or now-v.at>=.65) and UnitBuff and P.guid(u)==v.g then
  for i=1,32 do
   local t,_,id,extra=UnitBuff(u,i)
   if not t then break end
   if id==v.id or extra==v.id then confirmed=true break end
  end
 end
 if confirmed then
  P.pendingBuff=nil
  local d=GetSpellDuration and GetSpellDuration(v.id)
  P.trackBuff(v.id,v.c,v.g,d and d>0 and d/1000 or a.d,v.at)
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
   elseif e.onSelf and not selfEnabled(e) then reason=e.d<60 and "self short OFF" or "self long OFF"
   elseif not e.onSelf and e.d<60 and not D.allBuffs and P.target~=e.g then reason="select recipient"
   elseif not e.onSelf and e.d>=60 and P.channel=="RAID" and (D.raidBuff==1 or (D.raidBuff==2 and sub~=P.group)) then reason="raid filter"
   elseif e.d>=60 and not eligible(e,now) then reason="warning at "..math.floor(warn(e)).."s" end
   log(e.n.." / "..e.mob.." / "..(e.untilRemoved and "Active" or e.missing and "Missing" or math.ceil(e.ends-now).."s").." / "..reason)
  end
 end
 log("Tracked: "..count.." / Last: "..tostring(P.lastBuffID or "-").." / "..(P.lastBuffReason or "no registered cast observed"))
end
