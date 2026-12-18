local P=SpellWatcher
local D
P.names={"My Cooldowns","Group Cooldowns","CCed Mobs","My Debuffs","Group Debuffs","My Buffs"}
local font=STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
local q="Interface\\Icons\\INV_Misc_QuestionMark"
local function box(f,w,h,x,y)
 f:SetWidth(w) f:SetHeight(h) f:ClearAllPoints() f:SetPoint("TOPLEFT",f:GetParent(),"TOPLEFT",x,-y) return f
end
P.box=box
local function fill(f,r,g,b,a)
 local t=f:CreateTexture(nil,"BACKGROUND") t:SetAllPoints(f) t:SetTexture(r,g,b,a or 1) return t
end
P.fill=fill
local function label(f,s,w,x,y,size)
 local t=f:CreateFontString(nil,"OVERLAY")
 box(t,w,18,x,y) t:SetFont(font,size or 11,"OUTLINE") t:SetText(s) t:SetJustifyH("LEFT") return t
end
P.label=label
-- Keep the same anchor from mouse-down to release, in scaled screen units.
function P.place(f,o)
 f:ClearAllPoints()
 f:SetPoint("TOPLEFT",UIParent,"TOPLEFT",o.x/(f.ratio or 1),-o.y/(f.ratio or 1))
end
-- Coordinates are UIParent units. Keep independent UI parents so hiding
-- an empty timer never hides the other members of its snap group.
local function follows(f,ancestor)
 for i=1,7 do
  if not f then return false end
  if f==ancestor then return true end
  f=P.frames[f.o.snapParent]
 end
 return true
end
local function follow(parent,depth)
 if depth>=6 then return end
 for _,child in ipairs(P.frames) do
  local o=child.o
  if o.snapParent==parent.windowID then
   local dx,dy=o.snapX or 0,o.snapY or 0
   if parent.swWidth and child.swWidth then
    if o.snapSide=="right" then dx=parent.swWidth
    elseif o.snapSide=="left" then dx=-child.swWidth
    elseif o.snapSide=="below" then dy=parent.swHeight
    elseif o.snapSide=="above" then dy=-child.swHeight end
    if o.snapAlign=="right" then dx=parent.swWidth-child.swWidth
    elseif o.snapAlign=="bottom" then dy=parent.swHeight-child.swHeight end
    o.snapX=dx o.snapY=dy
   end
   o.x=parent.o.x+dx o.y=parent.o.y+dy
   P.place(child,o)
   follow(child,depth+1)
  end
 end
end
local function detach(o)
 o.snapParent=nil o.snapSide=nil o.snapAlign=nil o.snapX=nil o.snapY=nil
end
function P.clearSnaps()
 for _,f in ipairs(P.frames) do detach(f.o) end
end
local function snap(f)
 if not D.frameSnapping or not f.swWidth or not f:IsShown() or (IsShiftKeyDown and IsShiftKeyDown()) then return end
 local o=f.o
 local w,h=f.swWidth,f.swHeight
 local distance=(D.snapDistance or 8)+.0001 -- Allow for scaled coordinate rounding.
 local best=distance+1
 for _,p in ipairs(P.frames) do
  if p.swWidth and p:IsShown() and not follows(p,f) then
   local dx,dy=o.x-p.o.x,o.y-p.o.y
   local pw,ph=p.swWidth,p.swHeight
   local function candidate(side,gap,offset,far,align)
    gap=math.abs(gap)
    if gap>distance or gap>=best then return end
    best=gap
    o.snapParent=p.windowID o.snapSide=side o.snapAlign=nil
    if math.abs(offset)<=distance and math.abs(offset)<=math.abs(offset-far) then offset=0
    elseif math.abs(offset-far)<=distance then offset=far o.snapAlign=align end
    if align=="right" then o.snapX=offset else o.snapY=offset end
   end
   if dx<pw and dx+w>0 then
    candidate("below",dy-ph,dx,pw-w,"right")
    candidate("above",dy+h,dx,pw-w,"right")
   end
   if dy<ph and dy+h>0 then
    candidate("right",dx-pw,dy,ph-h,"bottom")
    candidate("left",dx+w,dy,ph-h,"bottom")
   end
  end
 end
 if o.snapParent then follow(P.frames[o.snapParent],0) end
end
local function resized(f,w,h)
 w=w*f.ratio h=h*f.ratio
 if f.swWidth==w and f.swHeight==h then return end
 f.swWidth=w f.swHeight=h
 follow(P.frames[f.o.snapParent] or f,0)
end
local function drag(f,o)
 f:EnableMouse(true) f:SetMovable(true) f:RegisterForDrag("LeftButton")
 if f.SetClampedToScreen then f:SetClampedToScreen(false) end
 local x0,y0,ox,oy
 local function move()
  local x,y=GetCursorPosition()
  local scale=f:GetEffectiveScale()
  o.x=(ox+(x-x0)/scale)*(f.ratio or 1) o.y=(oy-(y-y0)/scale)*(f.ratio or 1)
  P.place(f,o)
  if f.windowID then follow(f,0) end
 end
 f.beginDrag=function()
  if (f.windowID and D.lockAllFrames and not o.allowDragLocked) or (f==P.map and f:GetParent()~=Minimap) then return end
  if f.windowID then detach(o) end
  x0,y0=GetCursorPosition()
  ox=f:GetLeft()-UIParent:GetLeft()*UIParent:GetEffectiveScale()/f:GetEffectiveScale()
  oy=UIParent:GetTop()*UIParent:GetEffectiveScale()/f:GetEffectiveScale()-f:GetTop()
  f:SetScript("OnUpdate",move)
 end
 f:SetScript("OnDragStart",f.beginDrag)
 local function stop()
  if x0 then
   move() f:SetScript("OnUpdate",nil) x0=nil
   if f.windowID then snap(f) end
  end
 end
 f:SetScript("OnDragStop",stop)
 f.stopDrag=stop f:SetScript("OnHide",stop)
end
P.drag=drag
function P.secondsText(v)
 if v<=0 then return "0" end
 if v<3 then return string.format("%.1f",math.max(.1,v)) end
 return tostring(math.floor(v))
end
local function clock(v)
 if v>=60 then return string.format("%d:%02d",math.floor(v/60),math.mod(math.floor(v),60)) end
 return P.secondsText(v)
end
local function layout(f,w,h,x,y)
 if f.swW==w and f.swH==h and f.swX==x and f.swY==y then return end
 f.swW=w f.swH=h f.swX=x f.swY=y
 box(f,w,h,x,y)
end
local function get(f,kind,x,y,w,h)
 f.used=f.used+1
 local z=f.cells[f.used]
 if not z then
  z=CreateFrame("Frame",nil,f) f.cells[f.used]=z
  z.bg=fill(z,0,0,0)
  z.icon=z:CreateTexture(nil,"ARTWORK")
  z.bar=z:CreateTexture(nil,"BORDER")
  z.cd=CreateFrame("Model",nil,z,"CooldownFrameTemplate") z.cd:SetAllPoints(z) z.cd.noCooldownCount=1
  z.top=CreateFrame("Button",nil,z) z.top:SetAllPoints(z) z.top:SetFrameLevel(z.cd:GetFrameLevel()+2)
  z.text=label(z.top,"",1,0,0)
  z.time=label(z.top,"",1,0,0)
  z.speaker=CreateFrame("Button",nil,z) z.speaker:SetFrameLevel(z.top:GetFrameLevel()+3) z.speaker:EnableMouse(true) z.speaker:RegisterForClicks("LeftButtonUp","RightButtonUp")
  z.speaker:SetScript("OnClick",function()
   if arg1=="RightButton" then P.open(6) return end
   if this.who==P.me then D.mine=not D.mine
   else
    local o=P.prefs(this.who)
    if IsShiftKeyDown() then o.sound=nil else o.sound=not P.soundOn(this.who) end
   end
   P.draw() P.refresh()
  end)
  P.installClick(z.top,f)
 end
 z.cachedBar=nil z.dotGroup=nil z.idleIcon=nil z.header=nil
 layout(z,w,h,x,y) z:Show()
 if kind~=2 then z.cd:Hide() z.swipeStart=nil end
 z.bar:Hide() z.time:Hide() if kind~=1 then z.speaker:Hide() end
 if z.whoText then z.whoText:Hide() end
 z.text:Show() z.icon:Show()
 z.icon:SetTexCoord(.075,.925,.075,.925) z.icon:SetVertexColor(1,1,1)
 z.text:SetJustifyH("LEFT") z.text:SetTextColor(1,1,1)
 z.top.tip=nil z.top:EnableMouse(true)
 local s=f.skin z.bg:SetTexture(s[2]*.55,s[3]*.55,s[4]*.55,.9)
 return z
end
local function short(str,w,size)
 local limit=math.max(1,math.floor(w/(size*.59)))
 local last,i,units=0,1,0
 while i<=string.len(str) do
  local b=string.byte(str,i)
  local bytes=b<128 and 1 or (b<224 and 2 or (b<240 and 3 or 4))
  units=units+(bytes>=3 and 2 or 1)
  if units>limit then return string.sub(str,1,last).."." end
  if units<limit then last=i+bytes-1 end
  i=i+bytes
 end
 return str
end
local function head(f,n,c,y,width)
 local on=P.soundOn(n)
 local z=f.cells[f.used+1]
 if z and z.header==n and z.headerClass==c and z.swW==width and z.headerSound==on and z.headerMaster==D.master then
  f.used=f.used+1 layout(z,width,15,3,y)
  if not z:IsShown() then z:Show() end
  return
 end
 z=get(f,1,3,y,width,15)
 z.header=n z.headerClass=c z.headerSound=on z.headerMaster=D.master
 z.bg:SetTexture(.04,.06,.08,.85)
 layout(z.icon,15,15,1,0) z.icon:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes")
 local a=CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[c]
 if a then z.icon:SetTexCoord(unpack(a)) else
  local i=({WARRIOR=0,MAGE=1,ROGUE=2,DRUID=3,HUNTER=4,SHAMAN=5,PRIEST=6,WARLOCK=7,PALADIN=8})[c] or 0
  local u,v=math.mod(i,4)/4,math.floor(i/4)/4 z.icon:SetTexCoord(u,u+.25,v,v+.25)
 end
 local col=RAID_CLASS_COLORS and RAID_CLASS_COLORS[c]
 P.bindClick(z.top)
 z.top.tip=n
 if width>=45 then
  layout(z.text,width-36,15,18,0) z.text:SetFont(font,11,"OUTLINE") z.text:SetText(short(n,width-36,11))
 else z.text:Hide() end
 if width<34 then
  local side=math.floor(width/2)
  layout(z.icon,side,side,0,math.floor((15-side)/2))
 end
 if col then z.bg:SetTexture(col.r,col.g,col.b,.45) z.text:SetTextColor(1,1,1) end
 local b=z.speaker b.who=n
 local factor=.78
 b:SetScale(factor) layout(b,17,15,width/factor-17,(15/factor-15)/2)
 b:SetAlpha(D.master and 1 or .55)
 if not b.parts then
  b.parts={}
  for _,r in ipairs({{2,7,4,5},{6,5,2,9},{8,3,2,13},{12,7,1,5},{15,5,1,9}}) do
   local t=b:CreateTexture(nil,"ARTWORK")
   t:SetWidth(r[3]) t:SetHeight(r[4]) t:SetPoint("TOPLEFT",b,"TOPLEFT",r[1],-r[2])
   table.insert(b.parts,t)
  end
  b.mark=label(b,"x",7,10,0,10) box(b.mark,7,15,10,0) b.mark:SetTextColor(1,.49,.39)
  b:SetScript("OnEnter",function() GameTooltip:SetOwner(this,"ANCHOR_RIGHT") GameTooltip:SetText(this.who.."  /  "..(D.master and "Sound: toggle" or "Master muted").."  /  Shift: default  /  Right: tones") GameTooltip:Show() end)
  b:SetScript("OnLeave",function() GameTooltip:Hide() end)
 end
 for i,t in ipairs(b.parts) do
  if on then t:SetTexture(.39,.96,.83,1) t:Show()
  elseif i<=3 then t:SetTexture(.6,.63,.68,1) t:Show() else t:Hide() end
 end
 if on then b.mark:Hide() else b.mark:Show() end
 b:Show()
end
local function icon(f,x,y,tex,n,left,total,guess,count,player,spec)
 local w=f.o.size
 local prev=f.cells[f.used+1]
 -- Ready and unknown icons rarely change between cooldown polls.
 if prev and prev.idleIcon and prev.swW==w and prev.idleLeft==left and prev.idlePlayer==player and
    prev.idleSpec==spec and prev.idleTex==tex and prev.idleFont==f.o.font and
    prev.idleSkin==f.skin and prev.idleGuess==guess and prev.top.tip==n and
    not count and not prev.top.flash then
  f.used=f.used+1 layout(prev,w,w,x,y)
  if not prev:IsShown() then prev:Show() end
  return
 end
 local z=get(f,2,x,y,w,w)
 if (left==0 or not left) and not count then
  z.idleIcon=true z.idleLeft=left z.idlePlayer=player z.idleSpec=spec z.idleTex=tex
  z.idleFont=f.o.font z.idleSkin=f.skin z.idleGuess=guess
 end
 P.bindClick(z.top,player,spec)
 local edge=f.skin==P.skins[2] and 1 or 2
 layout(z.icon,w-2*edge,w-2*edge,edge,edge) z.icon:SetTexture(tex or q)
 z.top.tip=n
 if guess or not left then z.icon:SetVertexColor(.55,.55,.55) end
 local str="?"
 if left then
  str=""
  if left>0 then
   str=(guess and "~" or "")..clock(left)
   local start=total and GetTime()+left-total
   if start and start>0 and total>0 and type(CooldownFrame_SetTimer)=="function" then
    -- Vanilla uses a Model with a FrameXML timer, not a Cooldown widget.
    if not z.swipeStart or math.abs(start-z.swipeStart)>.05 or z.swipeDuration~=total or not z.cd:IsShown() then
     z.swipeStart=start z.swipeDuration=total
     CooldownFrame_SetTimer(z.cd,start,total,1)
    end
   else
    z.cd:Hide() z.swipeStart=nil
    z.icon:SetVertexColor(.42,.42,.42)
   end
   if left<3 then z.text:SetTextColor(1,.46,.18) elseif left<10 then z.text:SetTextColor(1,.86,.36) end
  end
 end
 if not left or left<=0 then z.cd:Hide() z.swipeStart=nil end
 if count and count>1 then layout(z.time,w,13,-1,w-14) z.time:SetJustifyH("RIGHT") z.time:SetText(count) z.time:Show() end
 layout(z.text,w,20,0,w/2-10) z.text:SetJustifyH("CENTER")
 z.text:SetFont(font,math.max(8,math.min(f.o.font,w/(math.max(2,string.len(str))*.65))),"OUTLINE") z.text:SetText(str)
end
local defaultColor={r=.43,g=.69,b=.74}
-- Keep the warning inside the row. The button's target outline is independent.
local function expiryBorder(z,level)
 if level==0 then
  if z.expiryEdges then
   for _,edge in ipairs(z.expiryEdges) do edge:Hide() end
  end
  return
 end
 if not z.expiryEdges then
  local function line(a,b,horizontal)
   local t=z.top:CreateTexture(nil,"OVERLAY")
   t:SetPoint(a,z.top,a,0,0)
   t:SetPoint(b,z.top,b,0,0)
   if horizontal then t:SetHeight(1) else t:SetWidth(1) end
   return t
  end
  z.expiryEdges={line("TOPLEFT","TOPRIGHT",true),line("BOTTOMLEFT","BOTTOMRIGHT",true),
                 line("TOPLEFT","BOTTOMLEFT"),line("TOPRIGHT","BOTTOMRIGHT")}
 end
 for _,edge in ipairs(z.expiryEdges) do
  if level==2 then edge:SetTexture(1,.34,.05,1) else edge:SetTexture(1,.8,.18,1) end
  edge:Show()
 end
end
local function bar(f,y,e,cc)
 local h=f.o.size
 local left=math.max(0,e.ends-GetTime())
 local member=P.members[e.who]
 local c=e.class or (e.who==P.me and P.class) or (member and member.c)
 local width=math.max(1,(140-h)*(e.untilRemoved and 1 or math.min(1,left/e.d)))
 local z=f.cells[f.used+1]
 local urgency=0
 if e.buff and D.highlightExpiry~=false and not e.missing and not e.untilRemoved and left>0 then
  local long=e.d>=60 and not (e.b and e.b.noRefresh)
  if left<=math.min(e.d*.2,long and 30 or 5) then
   urgency=left<=3 and 2 or 1
  end
 end
 local groupSize=e.grouped and table.getn(e.grouped)
 local same=z and z.rowUrgency==urgency and z.cachedBar==e and z.rowFont==f.o.font and z.swH==h and
  z.rowSkin==f.skin and z.rowTex==e.tex and z.rowMob==e.mob and z.rowLabel==e.label and
  z.rowStacks==e.stacks and z.rowMissing==e.missing and z.rowClass==c and
  z.rowGroup==groupSize and z.rowDots==D.allDots and z.rowTarget==P.target and
  z.rowHover==z.top.hover and not z.top.flash
 if same then
  f.used=f.used+1 layout(z,142,h,3,y)
  if not z:IsShown() then z:Show() end
  if z.bar.swW~=width then z.bar.swW=width z.bar:SetWidth(width) end
 else
  z=get(f,3,3,y,142,h)
  z.rowUrgency=urgency
  z.cachedBar=e z.rowFont=f.o.font z.rowSkin=f.skin z.rowTex=e.tex
  z.rowMob=e.mob z.rowStacks=e.stacks z.rowMissing=e.missing z.rowClass=c
  z.rowGroup=groupSize z.rowDots=D.allDots z.rowTarget=P.target z.rowHover=z.top.hover
  P.bindClick(z.top,nil,nil,(cc or (e.buff and not e.weapon and e.key)) and e or nil)
  local col=RAID_CLASS_COLORS[c] or defaultColor
  z.bg:SetTexture(.03,.04,.06,.46)
  layout(z.icon,h,h,0,0) z.icon:SetTexture(e.tex or q)
  layout(z.bar,width,h-2,h+2,1)
  z.bar:SetTexture(f.skin[5]) z.bar:SetVertexColor(col.r,col.g,col.b,.72) z.bar:Show()
  local other=cc and e.who~=P.me and e.who~="?"
  local room=136-h
  local side=other and math.floor(room*.39) or 0
  local sz=math.min(f.o.font,14)
  layout(z.text,room-side,h,h+5,0) z.text:SetFont(font,sz,"OUTLINE")
  local labelText=e.mob
  if e.stacks then labelText=e.stacks.."/"..(e.maxStacks or 3).." "..e.mob
  elseif e.grouped then labelText="x"..table.getn(e.grouped).." "..P.title(e.b)
  elseif e.buff and e.missing then labelText=e.mob.." Missing"
  elseif e.k=="DoT" and D.allDots and not cc then labelText=e.label or e.n end
  z.text:SetText(short(labelText,room-side,sz))
  if e.buff and col then z.text:SetTextColor(col.r,col.g,col.b) end
  expiryBorder(z,urgency)
  if e.missing then z.bg:SetTexture(.55,.04,.03,.9) z.text:SetTextColor(1,.85,.8) end
  if other then
   if not z.whoText then z.whoText=label(z.top,"",1,0,0) end
   layout(z.whoText,side,h,140-side,0) z.whoText:SetJustifyH("RIGHT")
   z.whoText:SetFont(font,math.max(8,sz-2),"OUTLINE")
   z.whoText:SetText(short(e.who,side,math.max(8,sz-2))) z.whoText:Show()
  end
 end
 local value=left>=3 and math.floor(left) or left
 local warn=left<=D.warn
 if same and z.rowValue==value and z.rowWarn==warn then return end
 z.rowValue=value z.rowWarn=warn
 local str=e.untilRemoved and "Active" or clock(left)
 if e.buff then
  if e.missing then str="!" end
  if e.id==-11426 then str="~"..str end
  z.top.tip=(e.b and P.title(e.b) or e.n).." / "..e.mob.." / "..(e.missing and "Missing" or str)
  if e.stacks then z.top.tip=z.top.tip.." / "..e.stacks..(e.b and e.b.charges and " charges" or " stacks") end
 else
  e.label=e.label or P.localName(e.id) or e.n
  z.top.tip=e.mob.." / "..e.label.." R"..e.r.." / "..e.who.." ~"..str
  if e.stacks then z.top.tip=z.top.tip.." / "..e.stacks..(e.b and e.b.charges and " charges" or " stacks") end
 end
 layout(z.time,h,h,0,0) z.time:SetFont(font,math.min(f.o.font,h/(.63*string.len(str))),"OUTLINE")
 z.time:SetJustifyH("CENTER") z.time:SetText(str)
 z.rowLabel=e.label
 if left<=D.warn then z.time:SetTextColor(1,.52,.18) else z.time:SetTextColor(1,1,1) end
 if e.untilRemoved then z.time:Hide() else z.time:Show() end
end
local demo={"Spell_Nature_Tranquility","Ability_Druid_ChallangingRoar","Spell_Nature_Reincarnation","Spell_Frost_IceShock","Ability_Vanish","Spell_Nature_Lightning"}
local function sample(i) return "Interface\\Icons\\"..demo[math.mod(i,6)+1] end
local captions=P.names
local function draw(f,j,second)
 local o=f.o
 f:SetAlpha(o.opacity/100)
 if D.disabled or not o.on or (o.combat and not P.combat and not P.preview) then f:Hide() return end
 local scale=D.scale*o.scale/10000
 if f.ratio~=scale then f.ratio=scale f:SetScale(scale) P.place(f,o) end
 local previous=f.used or 0
 local now=GetTime() f.used=0 f.skin=P.skins[o.skin or D.skin]
 f.back:SetTexture(.025,.037,.055,f.skin[6]*.38)
 local y,x,w=17,3,0
 local step=o.size+o.gap
 local function put(t,n,l,d,g,c,player,spec)
  if x>=3+o.cols*step then x=3 y=y+step end
  icon(f,x,y,t,n,l,d,g,c,player,spec)
  w=math.max(w,x+o.size-3) x=x+step
 end
 local function player(n,c,mine,sample)
  f.items=f.items or {}
  local items=f.items local count=0
  local only=D.windows[mine and 1 or 2].only
  for _,v in ipairs(P.cdLists[c] or P.list) do
   if (v.c==c or v.c=="COMMON" or v.c=="RACIAL") and P.enabled(v,mine) and ((sample and v.c~="RACIAL") or P.allowed(n,v,mine)) then
    local a=(P.cd[n] or {})[v.n]
    local l=nil
    if sample then
     l=24-math.mod(now+v.i*5,24)
     if not only and count==0 then l=0 end
    elseif a and not a.block and (mine or a.guess or now-a.at<55) then
     l=math.max(0,a.ends-now) if a.guess and l==0 then l=nil end
    end
    -- Ignore the short shared lockout caused by wand shots in active-only mode.
    if only and l and l>0 and a and not sample and a.total and a.total<=2.5 and not (v.sec and v.sec>0 and v.sec<=2.5) then l=nil end
    if (sample or not l or l<=0 or not P.sharedOther(n,v,a)) and (sample or mine or a or D.unknown or (P.seen[n] and P.seen[n][v.n])) and (not only or (l and l>0)) then
     count=count+1 local it=items[count] or {} items[count]=it it.s=v it.l=l it.a=a
    end
   end
  end

  if count==0 then return end
  local width=math.max(4,math.min(count,o.cols))*step-o.gap
  w=math.max(w,width)
  head(f,n,c,y,width) y=y+16
  for pos=1,count do local it=items[pos]
   local a,v=it.a,it.s
   put((a and a.tex) or v.tex,P.title(v),it.l,sample and 24 or (a and a.total),not sample and a and a.guess,nil,n,v)
  end
  x=3 y=y+step
 end
 local function section(j)
 if j==1 then player(P.me,P.class,true,P.preview)
 elseif j==2 then
  if P.preview then
   player("Elara","MAGE",false,true) player("Thorn","DRUID",false,true)
  else
   local shown=0
   for _,r in ipairs(P.rows) do
    if shown>=D.cap then break end
    if P.localMembers[r.n] and P.prefs(r.n).show and UnitIsConnected(r.u) then
     local before=y player(r.n,r.c,false,false) if y>before then shown=shown+1 end
    end
   end
  end
 elseif j==6 then
  if P.preview then
   for i,name in ipairs({"Fortitude","Arcane Intellect","Mark of the Wild","Renew"}) do
    bar(f,y,{buff=true,mob=({"Elara","Thorn","Nora","Thorn"})[i],n=name,tex=sample(i),d=30,ends=now+30-math.mod(now+i*5,30)},false)
    y=y+step
   end
  else
   for _,e in ipairs(P.buffRows(now)) do bar(f,y,e,false) y=y+step end
  end
  w=142
 else
  f.lists=f.lists or {}
  local list=f.lists[j] or {} f.lists[j]=list
  for i=table.getn(list),1,-1 do list[i]=nil end
  table.setn(list,0)
  local function include(e)
   if j==3 then return P.cc(e) and (P.preview or P.channel~="RAID" or D.raidCC) end
   if not P.preview and ((e.g~=P.target and not e.personal and not e.smokeSelf and not (e.k=="DoT" and D.allDots)) or (j==4 and e.who~=P.me) or (j==5 and (e.who==P.me or not P.localMembers[e.who] or not P.members[e.who] or (P.channel=="RAID" and not D.raidDebuff)))) then return false end
   return D.visible[e.n]~=false and ((e.cc and D.control) or (e.k=="DoT" and ((j==4 and D.dots) or (j==5 and D.partyDots))) or (not e.cc and e.k~="DoT" and D.important))
  end
  if P.preview then
   for _,v in ipairs(P.aura) do
    local id=v.ranks[1] local a=P.ids[id]
    local i=table.getn(list)+1
    local own=j==4 or (j==3 and i==1)
    local d=(own and D.fixed[id]) or a.d or 24
    local e={id=id,n=v.n,k=v.k,cc=v.k=="CC" or v.k=="Stun" or v.k=="Root",r=1,
     d=d,ends=now+d-math.mod(now+5*i,d),mob=({"Defias Mage","Defias Pirate","Forest Spider","Murloc"})[i],
     who=own and P.me or "Elara",class=own and P.class or "MAGE",tex=v.tex}
    if include(e) then table.insert(list,e) end
    if table.getn(list)>=4 then break end
   end
  else
   for _,e in pairs(P.timers) do if include(e) then table.insert(list,e) end end
   table.sort(list,function(a,b)
    if D.allDots and j~=3 then
     local x=a.k=="DoT" and a.g or "" local z=b.k=="DoT" and b.g or ""
     if x~=z then return x<z end
    end
    return a.ends<b.ends
   end)
  end
  local last
  for _,e in ipairs(list) do
   if D.allDots and j~=3 and e.k=="DoT" and last~=(e.g or e.mob) then
    last=e.g or e.mob
    local z=f.cells[f.used+1]
    if z and z.dotGroup==last and z.dotName==e.mob and z.dotFont==o.font and z.dotTarget==P.target then
     f.used=f.used+1 layout(z,142,14,3,y)
     if not z:IsShown() then z:Show() end
    else
    z=get(f,1,3,y,142,14)
    z.dotGroup=last z.dotName=e.mob z.dotFont=o.font z.dotTarget=P.target
    z.icon:Hide() z.speaker:Hide() P.bindClick(z.top)
    z.bg:SetTexture(.035,.055,.07,.78)
    layout(z.text,138,14,2,0) z.text:SetFont(font,o.font,"OUTLINE")
    z.text:SetText(short(e.mob,136,o.font))
    if e.g and e.g==P.target then z.text:SetTextColor(1,.84,.25) end
    z.top.tip=e.mob
    end
    y=y+15
   end
   bar(f,y,e,j==3) y=y+step
  end
  w=142
 end
 end
 section(j)
 if second then section(second) end
 if x>3 then y=y+step end
 for i=f.used+1,previous do
  local cell=f.cells[i]
  cell:Hide() cell.cachedBar=nil cell.top.effect=nil
 end
 if f.used==0 then f:Hide() else
  if f.contentWidth~=w then f.contentWidth=w f:SetWidth(w+6) end
  if f.contentHeight~=y-o.gap then f.contentHeight=y-o.gap f:SetHeight(y-o.gap+3) end
  resized(f,w+6,y-o.gap+3)
  layout(f.caption,math.max(5,w),13,3,2)
  local title=second and (j==1 and "Cooldowns" or "Debuffs") or captions[j]
  if f.lastTitle~=title or f.titleWidth~=w then
   f.lastTitle=title f.titleWidth=w
   f.caption:SetFont(font,math.min(10,math.floor(w/(.59*string.len(title)))),"OUTLINE")
   f.caption:SetText(title)
  end
  f:Show()
 end
end
local function visible(o)
 return o.on and (P.preview or not o.combat or P.combat)
end
function P.draw(timed)
 if D.disabled then return end
 local now=GetTime()
 if not D.showWhileResting and not P.preview and P.resting() then
  for _,frame in ipairs(P.frames) do
   if frame:IsShown() then frame:Hide() end
  end
  -- Expire tracked buffs even when their rows are not being drawn.
  if next(P.activeBuffs) then P.buffRows(now) end
  P.framesRestHidden=true
  return
 end
 if P.framesRestHidden then
  P.framesRestHidden=nil P.cdDirty=true P.buffDirty=true P.zoneCheck=0
 end
 if now>=(P.zoneCheck or 0) then
  P.inZone=P.sameZone() P.zoneCheck=now+1 P.cdDirty=true
 end
 local function pair(my,group,option)
  local merge=option and P.inZone and visible(D.windows[my]) and visible(D.windows[group])
  if merge then
   P.frames[group]:Hide()
   draw(P.frames[my],my,group)
  else
   draw(P.frames[my],my)
   draw(P.frames[group],group)
  end
 end
 if not timed or P.preview or P.cdDirty or P.drawCombat~=P.combat or now>=(P.nextCDDraw or 0) then
  pair(1,2,D.mergeCD)
  P.drawCombat=P.combat P.cdDirty=nil P.nextCDDraw=now+.5
 end
 if P.preview or next(P.timers) then
  pair(4,5,D.mergeDebuff) draw(P.frames[3],3)
 else
  for i=3,5 do if P.frames[i]:IsShown() then P.frames[i]:Hide() end end
 end
 if P.preview or next(P.activeBuffs) then draw(P.frames[6],6)
 elseif P.frames[6]:IsShown() then P.frames[6]:Hide() end
end
P.heights={22,20,20,18,18,20}
local function loadStyle(o,i)
 local defaults={size=P.heights[i],font=10,gap=1,cols=10}
 for key,value in pairs(defaults) do
  local legacy={size=22,font=10,gap=2,cols=10}
  if o[key]==nil or (not D.layout4 and o[key]==legacy[key] and not (o.overrides and o.overrides[key])) then o[key]=value end
 end
 o.overrides=nil
 o.skin=o.skin or D.skin or 1
end
function P.setup()
 D=P.db P.indexCD() D.cap=D.cap or 5 D.appearance=nil P.buffState={}
 P.buffTip=CreateFrame("GameTooltip","SpellWatcherBuffTip",UIParent,"GameTooltipTemplate") P.buffTip:Hide()
 for i,n in ipairs(P.names) do
  D.windows[i]=D.windows[i] or {on=true,x=24+math.mod(i-1,3)*244,y=i<=3 and 135 or 420,alpha=.82}
  local o=D.windows[i]
  if i<=2 and o.only==nil then o.only=true end
  if i==6 and o.on==nil then o.on=true end
  o.scale=o.scale or 100 o.opacity=o.opacity or 100 loadStyle(o,i)
  local f=CreateFrame("Frame","SpellWatcherWindow"..i,UIParent)
  f.windowID=i f.o=o f.cells={} f:SetPoint("TOPLEFT",UIParent,"TOPLEFT",o.x/(f.ratio or 1),-o.y/(f.ratio or 1))
  f.back=fill(f,0,0,0)
  f.caption=label(f,"",100,3,2,10)
  f.caption:SetTextColor(.85,.88,.92)
  drag(f,o) f:Hide() P.frames[i]=f
 end
 for _,f in ipairs(P.frames) do
  local parent=P.frames[f.o.snapParent]
  if not parent or follows(parent,f) then detach(f.o) end
 end
 D.layout4=true
 P.settings()
end
