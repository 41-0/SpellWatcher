local P=SpellWatcher
P.clickModes={"Disabled","Left Click","Shift + Left Click","Ctrl + Left Click","Alt + Left Click"}
local sent={}
local function mode()
 local s,c,a=IsShiftKeyDown(),IsControlKeyDown(),IsAltKeyDown()
 if (s and c) or (s and a) or (c and a) then return 0 end
 if s then return 3 elseif c then return 4 elseif a then return 5 end
 return 2
end
local function allowed()
 if GetNumRaidMembers()==0 then return GetNumPartyMembers()>0 and P.channel=="PARTY" end
 if P.channel~="RAID" then return false end
 for i=1,GetNumRaidMembers() do
  local n,rank=GetRaidRosterInfo(i)
  if n==P.me then return rank==1 or rank==2 end
 end
 return false
end
local function target(e)
 if not e or not e.g or e.ends<=GetTime() or P.timers[e.key]~=e then return end
 if SpellIsTargeting and SpellIsTargeting() then return end
 local function match(u)
  if P.guid(u)~=e.g or UnitIsDead(u) then return false end
  if UnitCanAttack and not UnitCanAttack("player",u) then return false end
  TargetUnit(u)
  return true
 end
 if P.guid("target")==e.g then return end
 -- A GUID is a usable token only if the client can resolve it.
 if string.find(e.g,"^0[xX]%x+$") and match(e.g) then return end
 if match("mouseover") or match("pettarget") or match("targettarget") then return end
 for _,r in ipairs(P.rows) do if match(r.u.."target") then return end end
end
local function request(b,v)
 local n=b.player
 local r=P.members[n]
 if not r or n==P.me or not allowed() or not UnitIsConnected(r.u) or UnitName(r.u)~=n then return end
 if not P.prefs(n).show or not P.allowed(n,v,false) then return end
 local now=GetTime()
 local a=(P.cd[n] or {})[v.n]
 if a and (a.block or a.ends>now) then return end
 local key=n.."|"..v.n
 if sent[key] and now-sent[key]<5 then return end
 local msg="[Spell Watcher] Please use "..v.n.." now."
 if string.find(msg,"[|%c%z]") or string.len(msg)>255 then return end
 sent[key]=now
 SendChatMessage(msg,"WHISPER",nil,n)
 b.flash=now+.45
end
local function perform(b)
 if b.action=="clickBuff" then P.rebuff(b.effect) return end
 if b.action=="clickTarget" then target(b.effect) return end
 local v=b.spec
 if not v or v.c=="COMMON" then return end
 if b.action=="clickCast" and b.player==P.me then
  local slot=P.book[v.n]
  if not slot or GetSpellName(slot.slot,"spell")~=slot.name then return end
  if SpellIsTargeting and SpellIsTargeting() then return end
  CastSpell(slot.slot,"spell")
 elseif b.action=="clickRequest" then request(b,v) end
end
local function enabled(b)
 return b.action and not P.db.disabled and not P.preview and P.db[b.action]==mode()
end
function P.installClick(b,f)
 b:RegisterForClicks("LeftButtonUp","RightButtonUp")
 b:RegisterForDrag("LeftButton")
 b:SetScript("OnMouseDown",function()
  b.down=nil
  if arg1=="RightButton" and b.effect and b.effect.missing then b.down=b.identity end
  if arg1=="LeftButton" and enabled(b) then
   b.down=b.identity b.mods=mode()
   b.x0,b.y0=GetCursorPosition()
  end
 end)
 b:SetScript("OnDragStart",function() b.down=nil f.beginDrag() end)
 b:SetScript("OnDragStop",function() b.down=nil f.stopDrag() end)
 b:SetScript("OnHide",function() b.down=nil b.hover=nil end)
 b:SetScript("OnClick",function()
  local id=b.down b.down=nil
  if arg1=="RightButton" and id and id==b.identity and not P.preview and b.effect and b.effect.missing then
   P.activeBuffs[id]=nil P.buffDirty=true P.draw() return
  end
  if not id or arg1~="LeftButton" or id~=b.identity or not enabled(b) or mode()~=b.mods then return end
  local x,y=GetCursorPosition()
  if math.abs(x-b.x0)>4 or math.abs(y-b.y0)>4 then return end
  perform(b)
 end)
 b:SetScript("OnEnter",function()
  b.hover=true
  if not b.tip then return end
  GameTooltip:SetOwner(b,"ANCHOR_RIGHT")
  local slot=b.spec and b.player==P.me and P.book[b.spec.n]
  if slot and GameTooltip.SetSpell then GameTooltip:SetSpell(slot.slot,"spell")
  else GameTooltip:SetText(b.tip) end
  if b.effect and b.effect.buff then
   local e=b.effect
   if e.grouped then for _,v in ipairs(e.grouped) do GameTooltip:AddLine(v.mob.."  "..(v.missing and "Missing" or P.secondsText(v.ends-GetTime()).."s"),.88,.9,.95) end end
   if e.missing then GameTooltip:AddLine("Right click to dismiss "..e.mob,1,.6,.4) end
   if P.canRebuff(e) and P.db.clickBuff>1 then GameTooltip:AddLine(P.clickModes[P.db.clickBuff].." / Rebuff "..e.mob,.45,.95,.8) end
  elseif b.action and not P.preview and P.db[b.action]>1 then
   local hint=({clickTarget="Target",clickCast="Cast",clickRequest="Whisper request"})[b.action]
   GameTooltip:AddLine(P.clickModes[P.db[b.action]].."  /  "..hint,.45,.95,.8)
  end
  GameTooltip:Show()
 end)
 b:SetScript("OnLeave",function() b.hover=nil b.down=nil GameTooltip:Hide() end)
 local glow=b:CreateTexture(nil,"OVERLAY")
 glow:SetAllPoints(b) glow:SetTexture(1,1,1,.15) glow:Hide() b.glow=glow
 b.edges={}
 for i=1,4 do
  local t=b:CreateTexture(nil,"OVERLAY")
  local p=({"TOPLEFT","BOTTOMLEFT","TOPLEFT","TOPRIGHT"})[i]
  local q=({"TOPRIGHT","BOTTOMRIGHT","BOTTOMLEFT","BOTTOMRIGHT"})[i]
  t:SetPoint(p,b,p,0,0) t:SetPoint(q,b,q,0,0)
  if i<3 then t:SetHeight(1) else t:SetWidth(1) end
  t:SetTexture(1,.86,.38,1) t:Hide() b.edges[i]=t
 end
end
function P.bindClick(b,n,v,e)
 local id,action
 if e then id=e.key action=e.buff and "clickBuff" or "clickTarget"
 elseif v and v.c~="COMMON" then id=n.."|"..v.n action=n==P.me and "clickCast" or "clickRequest" end
 if b.identity~=id then b.down=nil b.flash=nil end
 b.identity=id b.action=action b.effect=e b.player=n b.spec=v
 if e and b.hover then b.glow:Show() else b.glow:Hide() end
 if b.flash and GetTime()>=b.flash then b.flash=nil end
 local highlight=(e and e.g and e.g==P.target) or (b.flash and GetTime()<b.flash)
 for i=1,4 do if highlight then b.edges[i]:Show() else b.edges[i]:Hide() end end
end
