local P=SpellWatcher
local box,fill=P.box,P.fill
local D,F,B,menu,dialog,map,face
local tab,page,ci,wi,other,sort,filter=1,1,1,1,false,1,""
local tabs={"General","Cooldowns","Crowd Controls","Debuffs","Raid","Sounds","Appearance","Buffs","Profiles","Discovery"}
local symbols={"INV_Misc_Gear_01","Spell_Nature_TimeStop","Spell_Nature_Polymorph","Spell_Shadow_AbominationExplosion","INV_BannerPVP_02","Spell_Holy_Silence","INV_Misc_Spyglass_03","Spell_Holy_WordFortitude","INV_Misc_Book_09","INV_Misc_Spyglass_02"}
local pool,used={},0
local font=STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
local mint={.39,.9,.8}
local grey={.65,.71,.77}
local white={.94,.96,1}
local help={
 showWhileResting="Use your usual frame settings in rest areas. Cooldown ready sounds stay muted.",
 lockAllFrames="Block dragging all tracker frames. Set individual exceptions in Appearance.",
 frameSnapping="Attach nearby frames on release. Hold Shift to bypass. Turning this off keeps existing links. Use Detach all to remove them.",
 snapDistance="Maximum gap for snapping and edge alignment. Higher values attract frames from farther away.",
 General="Set frame visibility, scale, opacity, sync and sound preferences.",
 Cooldowns="Choose cooldowns for your character and other party or raid members.",
 ["Crowd Controls"]="Select crowd controls to track on individual enemies.",
 Debuffs="Track debuffs and group DoTs by target.",
 Buffs="Track your casts on yourself or others and configure rebuffing.",
 Profiles="Share a layout or reset this character.",
 Discovery="Review spells detected during play.",
 Raid="Select individual raid members to display and hear.",
 Sounds="Assign and preview a tone for each tracked cooldown.",
 Appearance="Adjust the selected frame's layout and skin.",
 Fix="Set durations by rank for your own casts only. Other players use automatic or synced values.",
 Apply="Save all valid values. Blank ranks return to automatic timing.",
 ["Reset to Auto"]="Clear every rank. Click Apply to save.",
 Cancel="Discard edits and close this window.",
 Reset="Restore the default for this setting.",
 Preview="Simulate enabled frames outside combat. Hidden frames stay hidden.",
 ["End preview"]="Leave the simulation and return to live timers.",
 ["Add spell"]="Enter a spell ID, a name, or ID,Name to bind a known entry.",
 ["Add CC"]="Add a crowd control using its numeric spell ID and name.",
 ["Add DoT"]="Add a periodic damage effect by spell ID and name.",
 ["Reset frame values"]="Reset all six frame scales and opacities to 100%.",
 ["Clear all"]="Remove all players from the raid display list.",
 ["Mute all"]="Mute every current raid member.",
 ["Only this class"]="Replace your selection with members of the chosen class.",
 ["My group"]="Select only your own raid subgroup.",
 Default="Use the group sound preference for this member.",
 Search="Filter the roster by name, class or subgroup number. Leave empty for all.",
 Play="Play the selected tone once. Disabled while paused.",
 Mute="Silence this spell for the selected audience.",
 ["Enable NP events"]="Enable Nampower spell and aura events for the entire client.",
 ["Mute all members"]="Disable party and raid alerts, including individual overrides.",
 ["Clear sound overrides"]="Use the party and raid defaults for all members.",
 ["Reset all positions"]="Return all frames, settings and the minimap icon to their initial positions.",
 Prev="Open the previous page. You can also use the mouse wheel.",
 Next="Open the next page. You can also use the mouse wheel.",
 Close="Close settings. Preview stays active until turned off.",X="Close settings.",
 on="Show this frame, including in preview mode.",
 combat="Only show during combat. Preview ignores this restriction.",
 show="Include this player in the raid cooldown display.",
 scale="Multiply the frame size by this percentage. Master and frame scales stack.",
 opacity="Opacity of the entire frame. Zero makes it invisible.",
 min="Minimum original CC duration, not remaining time.",
 warn="Seconds before expected CC expiration to play an alert.",
 cap="Maximum number of players drawn at once. This does not limit sound overrides.",
 size="Base icon or bar height before scaling.", gap="Space between adjacent items.",
 font="Base text size before scaling.",cols="Maximum icons per row. The width follows visible icons.",
 dots="Include your periodic damage effects.",partyDots="Show other group members' periodic damage.",
 important="Include non-DoT debuffs such as armor or healing reduction.",control="Include CC in target debuff frames.",
 ["COMBAT ONLY"]="Hide outside combat while tracking continues.",
 ["IGNORE MIN."]="Include this effect even if it is shorter than the threshold.",
 ["ESTIMATE (sec)"]="Fallback duration for a cooldown observed without synchronization."
}
local outside
local function closeMenu()
 menu:Hide()
 menu.owner=nil
 outside:Hide()
end
local dragging
local function tip(b,title,body)
 b.swTitle=title b.swBody=body or help[title] or "Configure this option in "..tabs[tab].."."
 if b.hasTip then return b end
 b.hasTip=true
 b:SetScript("OnMouseDown",function()
  if menu and menu:IsShown() and menu.owner~=b and b:GetParent()~=menu then closeMenu() end
 end)
 b:SetScript("OnEnter",function()
  if dragging then return end
  local a="ANCHOR_RIGHT"
  if this:GetLeft()*this:GetEffectiveScale()>UIParent:GetWidth()*UIParent:GetEffectiveScale()*.55 then a="ANCHOR_LEFT" end
  GameTooltip:SetOwner(this,a)
  if GameTooltip.SetClampedToScreen then GameTooltip:SetClampedToScreen(true) end
  GameTooltip:SetText(this.swTitle)
  GameTooltip:AddLine(this.swBody,.82,.88,.92,1)
  GameTooltip:Show()
 end)
 b:SetScript("OnLeave",function() GameTooltip:Hide() end)
 return b
end
local function hover(c,x,y,w,h,title,body)
 if not c.hover then c.hover=CreateFrame("Frame",nil,c) c.hover:EnableMouse(true) end
 box(c.hover,w,h,x,y) tip(c.hover,title,body) c.hover:Show()
end

local function text(f,x,y,w,str,size,col,h)
 local t=f:CreateFontString(nil,"OVERLAY")
 box(t,w,h or 17,x,y) t:SetFont(font,size or 11) t:SetJustifyH("LEFT")
 t:SetTextColor(unpack(col or white)) t:SetText(str)
 return t
end
local function line(f,x,y,w)
 local t=f:CreateTexture(nil,"BORDER") box(t,w,1,x,y) t:SetTexture(.23,.32,.39,.5)
end
local function style(b,on)
 if on then b.bg:SetTexture(.06,.27,.27,1) else b.bg:SetTexture(.12,.17,.21,1) end
end
local function button(f,x,y,w,str,fn,h)
 local b=box(CreateFrame("Button",nil,f),w,h or 23,x,y)
 b.bg=fill(b,.12,.17,.21)
 b.title=text(b,0,0,w,str,11,white,h or 23) b.title:SetJustifyH("CENTER")
 local t=b:CreateTexture(nil,"HIGHLIGHT") t:SetAllPoints(b) t:SetTexture(.28,.85,.8,.17)
 b:SetScript("OnClick",fn) tip(b,str)
 return b
end
local function edit(f,x,y,w,v,commit)
 local b=box(CreateFrame("EditBox",nil,f),w,22,x,y)
 fill(b,.105,.15,.19) b:SetFont(font,11) b:SetTextColor(.9,1,1)
 tip(b,"Duration","Enter seconds up to 7200. Blank uses automatic timing.")
 b:SetAutoFocus(false) if b.SetTextInsets then b:SetTextInsets(5,4,0,0) end b:SetText(tostring(v))
 b:SetScript("OnEnterPressed",function() b:ClearFocus() end)
 b:SetScript("OnEscapePressed",function() b:SetText(tostring(v)) b:ClearFocus() end)
 b:SetScript("OnEditFocusLost",function()
  if not P.building and commit then
   local new=commit(b:GetText())
   if new~=nil then v=new end
   b:SetText(tostring(v))
  end
 end)
 return b
end
-- Recycle controls per page. Static captions are font strings.
local function cell()
 used=used+1
 local c=pool[used]
 if not c then
  c=CreateFrame("Frame",nil,B) c:SetAllPoints(B) pool[used]=c
 end
 c:Show() return c
end
local function txt(x,y,w,s,size,col,hint)
 local c=cell()
 if not c.t then c.t=text(c,x,y,w,"") end
 box(c.t,w,18,x,y) c.t:SetText(s) c.t:SetFont(font,size or 11)
 c.t:SetTextColor(unpack(col or white)) c.t:Show()
 if hint or help[s] then hover(c,x,y,w,17,s,hint) end
 return c
end
local function art(x,y,tex,v)
 local c=cell()
 if not c.pic then c.pic=c:CreateTexture(nil,"ARTWORK") end
 box(c.pic,21,21,x,y) c.pic:SetTexture(tex or "Interface\\Icons\\INV_Misc_QuestionMark")
 c.pic:SetTexCoord(.075,.925,.075,.925) c.pic:Show()
 if v then hover(c,x,y,21,21,P.title(v),v.n.."  /  "..(v.ids and v.ids[1] or v.ranks and v.ranks[1] or "Special")) end
end
local function action(x,y,w,s,fn)
 local c=cell()
 if not c.b then c.b=button(c,x,y,w,s,function() c.fn() end) end
 c.fn=fn box(c.b,w,23,x,y) c.b.title:SetWidth(w) c.b.title:SetText(s) c.b:Show()
 tip(c.b,s) return c.b
end
local function toggle(x,y,value,fn)
 local c=cell()
 if not c.sw then
  c.sw=CreateFrame("Button",nil,c)
  c.sw:SetScript("OnClick",function() c.fn() P.refresh() end)
 end
 c.fn=fn box(c.sw,32,16,x,y)
 c.sw:SetNormalTexture("Interface\\AddOns\\SpellWatcher\\Media\\"..(value and "On" or "Off"))
 c.sw:Show()
 local msg="Toggle visibility for this spell."
 if tab==2 then msg=x<300 and "Show this cooldown for your character." or "Show this cooldown for tracked group members."
 elseif tab==3 and x==286 then msg=help["IGNORE MIN."]
 elseif tab==5 then msg=x==359 and "Override this member's sound preference." or help.show end
 return tip(c.sw,value and "Enabled" or "Disabled",msg)
end
local function flag(x,y,t,k)
 local b=toggle(x,y,t[k],function() t[k]=not t[k] end)
 if help[k] and t~=D.ignore then tip(b,k,help[k]) end
 return b
end
local function field(x,y,w,v,commit)
 local c=cell()
 if not c.input then
  c.input=edit(c,x,y,w,v,nil)
  local b=c.input
  b:SetScript("OnEscapePressed",function() b:SetText(c.value) b:ClearFocus() end)
  b:SetScript("OnEditFocusLost",function()
   if P.building then return end
   local new=c.fn(b:GetText())
   if new~=nil then c.value=tostring(new) end
   b:SetText(c.value)
  end)
 end
 c.fn=commit c.value=tostring(v)
 box(c.input,w,22,x,y) c.input:SetText(c.value) c.input:Show()
 local hint="Enter a value. Press Enter to apply or Escape to undo."
 if tab==6 then hint="Enter a tone number from 1 to 44, or 0 to mute."
 elseif tab==5 then hint=help.Search
 elseif tab==2 then hint=help["Add spell"]
 elseif tab==3 or tab==4 then hint=x==0 and "Numeric spell ID." or "Name shown if the localized name is unavailable." end
 return tip(c.input,"Input",hint)
end
local function number(x,y,t,k,default,lo,hi,unit,integer)
 local b=field(x,y,49,t[k] or default,function(str)
  local v=tonumber(str)
  if v and v>=lo and v<=hi and (not integer or math.floor(v)==v) then t[k]=v return v end
 end)
 tip(b,k,(help[k] or help["ESTIMATE (sec)"]).."  "..lo.."-"..hi.." "..unit..". Default: "..default)
 txt(x+54,y+2,28,unit,10,grey)
 action(x+82,y,44,"Reset",function() t[k]=default P.refresh() end)
end
local function option(y,t,k,n,hint)
 local c=txt(0,y,448,n,12) hover(c,0,y,448,34,n,hint) txt(0,y+17,455,hint,10,grey)
 tip(flag(465,y+7,t,k),n,hint)
end
local function selectBox(x,y,w,values,current,fn)
 local picker
 picker=action(x,y,w,values[current].."   v",function()
  local same=menu:IsShown() and menu.owner==picker
  closeMenu()
  if same then return end
  local count=table.getn(values)
  local dy=y+24
  if dy+count*23>425 then dy=y-count*23-3 end
  box(menu,w,count*23+2,x,dy)
  for i=1,table.getn(menu.items) do menu.items[i]:Hide() end
  for i,v in ipairs(values) do
   local idx=i
   if not menu.items[i] then menu.items[i]=button(menu,1,1,w-2,v,function() local choose=menu.fn closeMenu() choose(idx) P.refresh() end) end
   local b=menu.items[i] box(b,w-2,22,1,1+(i-1)*23) b.title:SetWidth(w-2) b.title:SetText(v) tip(b,v,"Select "..v..".") style(b,i==current) b:Show()
  end
  menu.fn=fn menu.owner=picker outside:Show() menu:Show()
 end)
 tip(picker,values[current],"Click again or click outside the list to close it.")
end
local pages=1
local function paginate(count,per)
 pages=math.max(1,math.ceil(count/per)) page=math.max(1,math.min(pages,page))
 if pages>1 then
  action(341,407,43,"Prev",function() page=page-1 P.refresh() end)
  txt(399,410,53,page.." / "..pages,11,grey)
  action(454,407,43,"Next",function() page=page+1 P.refresh() end)
 end
end
local function rows(list,per,y,step,cb)
 paginate(table.getn(list),per)
 for i=1,per do local v=list[(page-1)*per+i] if v then cb(v,y+(i-1)*step,(page-1)*per+i) end end
end
local resetDialog
local function askReset()
 if P.combat or UnitAffectingCombat("player") then
  DEFAULT_CHAT_FRAME:AddMessage("Spell Watcher: Leave combat before resetting settings.") return
 end
 if not resetDialog then
  local r=CreateFrame("Frame","SpellWatcherDefaults",F)
  resetDialog=r
  r:SetFrameStrata("FULLSCREEN_DIALOG") r:EnableMouse(true) r:SetAllPoints(F)
  fill(r,.02,.03,.05,.97)
  text(r,115,142,478,"Reset this character to defaults?",16,mint,25)
  text(r,115,185,478,"Clears display choices, sounds, Fix values and raid settings.",12,white)
  text(r,115,210,478,"Detaches the active profile. Shared profiles and spells stay.",12,white)
  text(r,115,235,478,"The UI will reload. This cannot be undone.",12,grey)
  button(r,115,284,190,"Reset and reload",function()
   r:Hide()
   if not P.combat and not UnitAffectingCombat("player") then P.profileOp("Purge") end
  end)
  button(r,320,284,153,"Cancel",function() r:Hide() end)
 end
 closeMenu() resetDialog:Show()
end
local function general()
 paginate(5,1)
 if page==1 then
  txt(0,3,154,"Master Scale",12,mint,help.scale)
  number(153,0,D,"scale",100,25,300,"%")
  action(340,0,157,"Reset frame values",function()
   for _,o in ipairs(D.windows) do o.scale=100 o.opacity=100 end P.refresh()
  end)
  txt(0,37,157,"FRAME",10,mint) txt(165,37,57,"SHOW",10,mint,help.on)
  txt(219,37,108,"COMBAT ONLY",10,mint) txt(335,37,70,"SCALE",10,mint,help.scale)
  txt(423,37,75,"OPACITY",10,mint,help.opacity)
  for i,n in ipairs(P.names) do
   local o=D.windows[i] local y=65+(i-1)*39
   txt(0,y+1,162,n,11,white,"Control the visibility, scale and opacity of "..n..".")
   flag(165,y+3,o,"on") flag(244,y+3,o,"combat")
   local function percent(x,key,lo,hi)
    local b=field(x,y,50,o[key],function(s)
     local v=tonumber(s)
     if v and v>=lo and v<=hi then o[key]=v return v end
    end)
    tip(b,n,help[key].."  "..lo.."-"..hi.."%. Default 100%.")
    txt(x+54,y+2,18,"%",10,grey)
   end
   percent(330,"scale",25,300) percent(423,"opacity",0,100)
  end
  txt(0,287,495,"Combat Only hides the frame outside combat. Tracking continues.",10,grey)
  txt(0,304,495,"Right-click the minimap icon to stop or resume all tracking and alerts.",10,grey)
  tip(action(0,396,162,"Reset to Defaults",askReset),"Reset to Defaults","Reset only this character. Shared data stays. Confirmation required.")
  txt(0,355,163,"Lock all frames",12,white,help.lockAllFrames)
  tip(flag(165,356,D,"lockAllFrames"),"Lock all frames",help.lockAllFrames)
  txt(232,355,230,"Show frames while resting",12,white,help.showWhileResting)
  tip(flag(465,356,D,"showWhileResting"),"Show frames while resting",help.showWhileResting)
  txt(0,326,163,"Enable frame snapping",12,white,help.frameSnapping)
  tip(flag(165,327,D,"frameSnapping"),"Enable frame snapping",help.frameSnapping)
  txt(232,326,132,"Snap distance",12,white,help.snapDistance)
  number(371,323,D,"snapDistance",8,1,32,"px",true)
  tip(action(174,396,137,"Detach all",function() P.clearSnaps() end),"Detach all","Keep current positions and remove all snap links. Merged frames stay merged.")
 elseif page==2 then
  option(0,D,"sync","Group sync","Exchange timers with other Spell Watcher users in your group.")
  option(48,D,"master","Master sound","Mute or restore all alerts. Manual previews remain available.")
  option(96,D,"mine","My cooldown sounds","Cooldown ready sounds stay muted in rest areas.")
  option(144,D,"ps","Party cooldown sounds","Default for party members without an individual preference.")
  option(192,D,"rs","Raid cooldown sounds","Default for selected raid members without an individual preference.")
  option(240,D,"ccsound","Crowd control alerts","Warn before expiration and when an early break is detected.")
  action(0,301,143,"Mute all members",function()
   D.rs=false D.ps=false
   for _,t in ipairs({D.raid,D.party}) do for _,v in pairs(t) do v.sound=false end end P.refresh()
  end)
  action(155,301,175,"Clear sound overrides",function()
   for _,t in ipairs({D.raid,D.party}) do for _,v in pairs(t) do v.sound=nil end end P.refresh()
  end)
  txt(0,336,497,"Clearing overrides restores the party and raid defaults above.",10,grey)
 elseif page==3 then
  option(0,D,"unknown","Unknown cooldowns","Show ? for unconfirmed spells, including members without Spell Watcher.")
  option(48,D,"raidCC","Crowd controls in raids","Include crowd controls from any raid member in CCed Mobs.")
  option(96,D,"raidDebuff","Raid debuffs","Show tracked target debuffs from raid members.")
  option(144,P,"debug","Aura log","Print detected spell IDs and durations to chat for testing.")
  txt(0,207,340,"Maximum group members shown",12)
  txt(0,226,480,"Limit the number of visible players. Selected alerts remain active.",10,grey)
  number(371,205,D,"cap",5,1,40,"",true)
  action(0,272,164,"Enable NP events",function() if not D.disabled then P.enable() end end)
  txt(0,300,496,"Enable client-wide Nampower spell and aura events for tracking.",10,grey)
 elseif page==4 then
  option(0,D,"hideMissing","Hide unlearned spells","Use the local spellbook and synchronized skill lists to hide missing spells.")
  option(53,D,"hideLevel","Hide level-restricted spells","Apply known minimum levels when a player is not synchronized.")
  option(106,D,"hideTalent","Hide unconfirmed talent spells","Require observed use or a synchronized spellbook for talent abilities.")
  option(224,D,"mergeCD","Merge Cooldown Frames","Stack group cooldowns below yours in the same zone.")
  option(275,D,"mergeDebuff","Merge Debuff Frames","Stack group debuffs below yours in the same zone.")
  txt(0,175,493,"Turn on Unknown cooldowns on page 3 to show unconfirmed timers as ?.",10,grey)
 else
  local function binding(y,key,title,hint)
   txt(0,y,260,title,12,white,hint)
   txt(0,y+28,495,hint,10,grey)
   selectBox(270,y,225,P.clickModes,D[key],function(i) D[key]=i end)
  end
  binding(4,"clickTarget","Click to Target","Select the exact enemy from CCed Mobs using its GUID.")
  binding(89,"clickCast","Click to Cast","Cast your highest learned rank. Potions are excluded.")
  binding(174,"clickRequest","Click to Request","Whisper a group member to use the selected spell. Potions are excluded.")
  txt(0,238,496,"Party: all members. Raid: leader and assistants only.",11,mint)
  txt(0,265,496,"Requests are limited to one per player and spell every five seconds.",10,grey)
  txt(0,288,496,"Known active cooldowns block requests. Unknown timers may still be requested.",10,grey)
  txt(0,325,496,"Preview and dragging never trigger these actions.",10,grey)
 end
end
local function classBox()
 selectBox(0,0,143,P.classes,ci,function(i) ci=i page=1 end)
end
-- Keep drag capture on a stationary button. Only the marker moves.
local handles,marker={}
local function cancelMove()
 if dragging then
  dragging:SetScript("OnUpdate",nil)
  dragging=nil marker:Hide()
 end
end
local function destination()
 local b=dragging
 local x,y=GetCursorPosition()
 local scale=B:GetEffectiveScale()
 x=x/scale-B:GetLeft() y=B:GetTop()-y/scale
 local first=(page-1)*8+1
 local last=math.min(first+7,b.count)
 local bottom=77+32*(last-first+1)
 marker:Hide()
 if x<0 or x>498 then return end
 local pos,top,label
 if y>=77 and y<bottom then
  local row=math.floor((y-77)/32)
  pos=first+row
  top=77+row*32
  label=P.title(b.spell).."  >  #"..pos
 elseif first>1 and y>=49 and y<77 then
  pos=first-1 top=49 label="Move to previous page"
 elseif last<b.count and y>=bottom and y<bottom+30 then
  pos=last+1 top=bottom label="Move to next page"
 end
 if not pos or pos==b.index then return end
 box(marker,251,27,0,top+2)
 marker.label:SetText(label) marker:Show()
 return pos
end
local function dragSpell(v,y,i,count,move)
 local row=i-(page-1)*8
 local b=handles[row]
 if not b then
  b=CreateFrame("Button",nil,B) handles[row]=b
  b:SetFrameLevel(B:GetFrameLevel()+4)
  box(b,168,27,0,y-3)
  b:RegisterForDrag("LeftButton")
  local hi=b:CreateTexture(nil,"HIGHLIGHT")
  hi:SetAllPoints(b) hi:SetTexture(.28,.85,.8,.15)
  b:SetScript("OnDragStart",function()
   closeMenu() GameTooltip:Hide()
   if not marker then
    marker=CreateFrame("Frame",nil,B)
    marker:SetFrameLevel(B:GetFrameLevel()+6)
    fill(marker,.04,.30,.29,.97)
    marker.label=text(marker,7,4,238,"",11,white)
   end
   dragging=b b:SetScript("OnUpdate",destination) destination()
  end)
  b:SetScript("OnDragStop",function()
   if dragging~=b then return end
   local target=destination()
   cancelMove()
   if target then b.move(b.index,target) end
  end)
 end
 b.index=i b.count=count b.spell=v b.move=move
 tip(b,P.title(v),"Drag this spell to its new row. Drop just above or below the list to change pages. Release outside to cancel.")
 b:Show()
end
local function spells()
 classBox()
 local class=P.classes[ci]
 local function saveOrder(order)
  D.cdOrder=D.cdOrder or {}
  D.cdOrder[class]=order
  P.indexCD() P.refresh()
 end
 if class~="COMMON" then
  txt(155,3,225,"Set item positions in Common.",10,grey)
  tip(action(383,0,114,"Reset order",function() page=1 saveOrder(nil) end),"Reset order","Restore base spells before talents for this class. Spell selections stay unchanged.")
 end
 txt(0,33,497,class=="COMMON" and "Place each item before or after class spells for both Self and Group." or "Drag an icon or spell name to reorder Self and Group. Drop outside to cancel.",10,grey)
 txt(0,58,165,"SPELL",10,mint) txt(173,58,78,"ORDER",10,mint)
 txt(263,58,45,"SELF",10,mint) txt(316,58,52,"GROUP",10,mint)
 txt(376,58,119,"ESTIMATE (sec)",10,mint)
 local list={}
 local slots,order={},{}
 for _,v in ipairs(P.cdLists[class]) do
  if v.c==class then
   table.insert(order,v.n)
   if not P.excluded(v) then table.insert(list,v) table.insert(slots,table.getn(order)) end
  end
 end
 local function move(i,j)
  local a,b=slots[i],slots[j]
  if not a or not b then return end
  local name=order[a]
  local step=i<j and 1 or -1
  for k=i,j-step,step do order[slots[k]]=order[slots[k+step]] end
  order[b]=name
  page=math.ceil(j/8)
  saveOrder(order)
 end
 rows(list,8,82,32,function(v,y,i)
  art(0,y,v.tex or (P.book[v.n] or {}).tex,v) txt(29,y+2,139,P.title(v),11,white,P.title(v).." / "..(v.races or v.tree or (v.n=="Divine Protection" and "Group hides this cooldown for members known to have Divine Shield.") or "Select Self or Group to track this cooldown."))
  if class=="COMMON" then
   D.itemPosition=D.itemPosition or {}
   selectBox(171,y,81,{"First","Last"},D.itemPosition[v.n]==2 and 2 or 1,function(pos)
    D.itemPosition[v.n]=pos P.indexCD()
   end)
  else
  dragSpell(v,y,i,table.getn(list),move)
  if i>1 then tip(action(171,y,32,"Up",function() move(i,i-1) end),"Move up","Show this spell one position earlier.") end
  if i<table.getn(list) then tip(action(206,y,46,"Down",function() move(i,i+1) end),"Move down","Show this spell one position later.") end
  end
  toggle(263,y+3,P.enabled(v,true),function() D.self[v.n]=not P.enabled(v,true) end)
  toggle(319,y+3,P.enabled(v,false),function() D.select[v.n]=not P.enabled(v,false) end)
  number(371,y,D.seconds,v.n,v.sec,0,172800,"sec")
 end)
 txt(0,338,498,"Estimates apply to unsynced cooldowns only. Zero disables estimation.",10,grey)
 if ci~=10 then
  local n=field(0,366,220,"",function(v) return v end)
  action(232,366,118,"Add spell",function()
   local v=n:GetText()
   local _,_,key,label=string.find(v,"^(%d+),(.+)$")
   local id=tonumber(key or v)
   local name=label or (id and ("#"..id)) or v
   if id and P.writable and not P.family[id] then
    P.storeSpell({n=name,k="CD",id=id,c=P.classes[ci],d=0,on=true}) P.refresh()
   elseif not string.find(v,"|") and P.custom(P.classes[ci],name,0,id) then
    table.insert(D.custom,{P.classes[ci],name,0,id})
    if not D.disabled then P.scan() else P.indexCD() end P.refresh()
   end
  end)
  txt(0,397,313,"Enter spell ID, name, or ID,Name.",10,grey)
 end
end
local function fix(e)
 dialog.values=e.k=="Buff" and D.buffFixed or D.fixed
 local ids=e.ranks
 local count=table.getn(ids)
 dialog:SetHeight(186+29*count)
 dialog.heading:SetText("Fix Duration   /   "..P.title(e))
 dialog.error:SetText("")
 for _,r in ipairs(dialog.rows) do r:Hide() end
 for i,id in ipairs(ids) do
  local r=dialog.rows[i]
  if not r then
   r=box(CreateFrame("Frame",nil,dialog),380,27,16,62+(i-1)*29)
   r.rank=text(r,0,2,100,"") r.base=text(r,107,2,113,"",11,grey)
   r.val=edit(r,237,0,83,"",nil) text(r,328,2,43,"sec",10,grey)
   dialog.rows[i]=r
  end
  local d=(e.k=="Buff" and P.buffObserved or P.observed)[id] or (e.k=="Buff" and P.bids[id] or P.ids[id]).d
  r.rank:SetText("Rank "..i) r.base:SetText(d and (d.." sec") or "Auto")
  r.val:SetText(dialog.values[id] and tostring(dialog.values[id]) or "") r:Show()
 end
 dialog.ids=ids
 box(dialog.bottom,390,122,16,62+29*count)
 dialog:ClearAllPoints() dialog:SetPoint("CENTER",F,"CENTER",55,0) dialog:Show()
end
local function effects()
 local cc=tab==3
 if cc then
  txt(0,0,120,"Minimum duration") number(122,0,D,"min",10,0,7200,"sec")
  txt(265,0,100,"Warn before") number(371,0,D,"warn",5,0,7200,"sec")
  txt(0,29,499,"Ignore minimum keeps short effects in CCed Mobs. Fix changes your casts only.",10,grey)
  txt(265,58,130,"IGNORE MIN.",10,mint)
 else
  txt(0,0,84,"My DoTs") flag(82,1,D,"dots")
  txt(137,0,100,"Group DoTs") flag(233,1,D,"partyDots")
  txt(295,0,165,"Other debuffs") flag(464,1,D,"important")
  selectBox(0,27,152,P.classes,ci,function(i) ci=i page=1 end)
  selectBox(171,27,186,{"Current target only","All targets"},D.allDots and 2 or 1,function(i) D.allDots=i==2 end)
  txt(371,30,122,"DoT targets",10,grey)
 end
 txt(0,58,185,"SPELL",10,mint) txt(193,58,56,"SHOW",10,mint) txt(358,58,100,"DURATION",10,mint)
 local t={}
 for _,e in ipairs(P.aura) do
  if (e.k=="CC" or e.k=="Root" or e.k=="Stun")==cc and (cc or (e.c or "COMMON")==P.classes[ci]) then table.insert(t,e) end
 end
 rows(t,8,81,31,function(e,y)
  art(0,y,e.tex,e) txt(28,y+2,158,P.title(e),11,white,e.n.." / Fix only affects your own casts.")
  toggle(193,y+3,D.visible[e.n]~=false,function() D.visible[e.n]=D.visible[e.n]==false end)
  if cc then flag(286,y+3,D.ignore,e.n) end
  local str="Auto"
  for _,id in ipairs(e.ranks) do if D.fixed[id] then str="Fixed" end end
  txt(362,y+2,72,str,11,str=="Fixed" and mint or grey)
  action(443,y,54,"Fix",function() fix(e) end)
 end)
 if cc then
  txt(0,343,345,"Also show CC on target debuff frames",11)
  flag(465,343,D,"control")
 else
  txt(0,343,459,"Crowd controls are managed on the Crowd Controls page.",10,grey)
 end
 local id=field(0,372,76,"",function(s) return s end)
 local name=field(86,372,161,"",function(s) return s end)
 action(255,372,113,cc and "Add CC" or "Add DoT",function()
  local i=tonumber(id:GetText()) local n=name:GetText()
  if not i or i<=0 or i~=math.floor(i) or P.ids[i] or n=="" then return end
  for _,a in ipairs(P.aura) do if a.n==n then return end end
  local k=cc and "CC" or "DoT"
  local c=cc and "COMMON" or P.classes[ci]
  if P.writable then P.storeSpell({n=n,k=k,id=i,c=c,d=0,on=true})
  else P.put(c,n,k,0,true,{i}) table.insert(D.extra,{n,k,i,0,c}) end
  P.refresh()
 end)
 txt(0,401,320,"Add shared spell by ID and English name.",10,grey)
end
local function raid()
 if P.channel~="RAID" then
  txt(0,0,495,"Join a raid to choose players.",13,mint)
  txt(0,26,495,"Only selected members appear. Individual preferences are saved by name.",10,grey)
  return
 end
 local t={} local count=0
 for _,r in ipairs(P.rows) do
  if P.prefs(r.n).show then count=count+1 end
  if filter=="" or string.find(string.lower(r.n.." "..(r.c or "").." "..r.g),string.lower(filter),1,true) then table.insert(t,r) end
 end
 table.sort(t,function(a,b)
  if sort==1 and a.g~=b.g then return a.g<b.g end
  if sort==2 and a.c~=b.c then return (a.c or "")<(b.c or "") end
  return a.n<b.n
 end)
 txt(0,0,490,"Search by name, class or group. Selected "..count.."   /   Display limit "..D.cap,11,grey)
 local finder=field(0,24,132,filter,function(s) filter=s return s end)
 local function search() filter=finder:GetText() page=1 P.refresh() end
 finder:SetScript("OnEnterPressed",function() finder:ClearFocus() search() end)
 action(138,24,69,"Search",search)
 selectBox(216,24,122,{"Group","Class","Name"},sort,function(i) sort=i end)
 action(343,24,74,"Clear all",function() for _,r in ipairs(P.rows) do P.prefs(r.n).show=false end P.refresh() end)
 action(422,24,75,"Mute all",function() for _,r in ipairs(P.rows) do P.prefs(r.n).sound=false end P.refresh() end)
 txt(0,56,200,"GROUP / PLAYER",10,mint) txt(206,56,72,"SYNC",10,mint) txt(286,56,61,"SHOW",10,mint) txt(359,56,97,"SOUND",10,mint)
 rows(t,10,78,28,function(r,y)
  local o=P.prefs(r.n)
  local col=RAID_CLASS_COLORS[r.c]
  txt(0,y+2,202,"G"..r.g.."    "..r.n,11,col and {col.r,col.g,col.b} or white)
  txt(206,y+2,71,GetTime()-(P.peers[r.n] or -100)<55 and "Online" or "Unknown",10,grey)
  flag(286,y+3,o,"show")
  toggle(359,y+3,P.soundOn(r.n),function() o.sound=not P.soundOn(r.n) end)
  if o.sound~=nil then action(423,y,74,"Default",function() o.sound=nil P.refresh() end)
  else txt(431,y+2,66,"Default",10,grey) end
 end)
 action(0,368,105,"My group",function() for _,r in ipairs(P.rows) do P.prefs(r.n).show=r.g==P.group end P.refresh() end)
 local classes={} for i=1,9 do classes[i]=P.classes[i] end
 selectBox(114,368,135,classes,math.min(ci,9),function(i) ci=i end)
 action(255,368,135,"Only this class",function() for _,r in ipairs(P.rows) do P.prefs(r.n).show=r.c==P.classes[math.min(ci,9)] end P.refresh() end)
 txt(0,409,334,"A player must be selected to receive alerts.",10,grey)
end
local function sounds()
 classBox()
 selectBox(153,0,140,{"My cooldowns","Group"},other and 2 or 1,function(i) other=i==2 end)
 selectBox(304,0,193,{"Fantasy","Minimal","Arcane","Alert"},D.pack,function(i) D.pack=i end)
 txt(0,32,499,"Enter tone 1-44 or 0 for silence. Reset uses the selected sound pack.",10,grey)
 txt(0,58,209,"SPELL",10,mint) txt(223,58,66,"TONE",10,mint)
 local t={} local tones=other and D.other or D.tones
 for _,v in ipairs(P.cdLists[P.classes[ci]]) do if v.c==P.classes[ci] and not P.excluded(v) then table.insert(t,v) end end
 rows(t,9,82,33,function(v,y)
  art(0,y,v.tex,v) txt(30,y+2,184,P.title(v),11,white,v.n.." / Choose the sound played when this cooldown ends.")
  field(222,y,51,P.tone(v.n,other),function(str)
   local n=tonumber(str) if n and n>=0 and n<=44 and n==math.floor(n) then tones[v.n]=n return n end
  end)
  action(281,y,65,"Play",function() P.play(P.tone(v.n,other),true) end)
  action(352,y,65,"Mute",function() tones[v.n]=0 P.refresh() end)
  action(423,y,74,"Reset",function() tones[v.n]=nil P.refresh() end)
 end)
end
local function appearance()
 local o=D.windows[wi]
 selectBox(0,0,212,P.names,wi,function(i) wi=i end)
 selectBox(233,0,264,{"Modern","Minimal","Classic","Dark Fantasy"},o.skin,function(i) o.skin=i end)
 txt(0,34,497,"Merged frames use the position and appearance of the My frame.",10,grey)
 option(65,o,"allowDragLocked","Allow dragging when locked","Let this frame move even when Lock all frames is enabled in General.")
 if wi<3 then option(112,o,"only","Show only active cooldowns",wi==1 and "Include learned class spells by default. Hide ready spells." or "Include more 30s+ class cooldowns by default. Hide ready spells.") end
 local function metric(y,title,k,default,lo,hi,u)
  txt(0,y+2,279,title,12,white,help[k])
  number(371,y,o,k,default,lo,hi,u,true)
 end
 metric(164,wi<3 and "Icon size" or "Bar height","size",P.heights[wi],18,64,"px")
 metric(200,"Spacing","gap",1,0,30,"px")
 metric(236,"Text size","font",10,8,25,"px")
 if wi<3 then metric(272,"Icons per row","cols",10,1,16,"") end
 if wi<3 then
  option(316,D,"mergeCD","Merge Cooldown Frames","Stack group cooldowns below yours in the same zone.")
 elseif wi==4 or wi==5 then
  option(316,D,"mergeDebuff","Merge Debuff Frames","Stack group debuffs below yours in the same zone.")
 end
 action(0,375,155,"Reset all positions",function() P.reset() end)
 local b=action(310,375,187,"Reset this appearance",function()
  o.size=P.heights[wi] o.gap=1 o.font=10 o.cols=10 o.skin=1 o.allowDragLocked=false o.only=wi<3 P.refresh()
 end)
 tip(b,"Reset this appearance","Restore this frame's default layout and skin. Keep position and scale.")
end
local buffPage=1
local function buffs()
 classBox()
 selectBox(158,0,170,{"Short buffs","Long buffs","Settings"},buffPage,function(i) buffPage=i page=1 end)
 if buffPage==3 then
  txt(0,38,165,"Short buffs")
  selectBox(181,36,213,{"Current target only","All targets"},D.allBuffs and 2 or 1,function(i) D.allBuffs=i==2 end)
  txt(0,74,170,"Raid / long buffs")
  selectBox(181,72,240,{"Off","My subgroup","All raid (Grouped)","All raid (Individual)"},D.raidBuff,function(i) D.raidBuff=i end)
  txt(0,110,170,"Click to rebuff")
  selectBox(181,108,213,P.clickModes,D.clickBuff,function(i) D.clickBuff=i end)
  txt(0,146,494,"Only your own expiring or missing buffs, out of combat. Requires unit casting.",10,grey)
  option(164,D,"missing","Show missing buffs","Right click a missing buff to dismiss that recipient.")
  option(199,P,"debugExpiry","Debug buff expiration","Show long buffs with up to 60 min left. Normal rebuff limits still apply.")
  txt(0,238,340,"In combat warning") number(370,236,D,"warnIn",60,0,60,"sec")
  txt(0,272,340,"Out of combat warning") number(370,270,D,"warnOut",180,0,180,"sec")
  option(297,D,"highlightExpiry","Highlight expiring buffs","Outline for the last 5s (short) or 30s (long), capped at 20% of duration.")
  option(398,D,"restoreBuffs","Restore self buffs on load","Scan once for self-only buffs at startup. Requires Nampower.")
  option(330,D,"selfShort","Show short buffs on myself","Your own casts under 60 seconds, regardless of your current target.")
  option(364,D,"selfLong","Show long buffs on myself","Your own casts of 60 seconds or more, only when expiring or missing.")
  return
 end
 if buffPage==2 then
  option(32,D,"weaponBuffs","Weapon enchants (MH / OH)","Show expiring poisons, oils and stones when self long buffs are enabled.")
 else
 txt(0,34,490,"For your own character, enable self display under Settings.",10,grey)
 end
 txt(0,64,210,"SPELL",10,mint) txt(215,64,66,"SHOW",10,mint)
 txt(287,64,72,"SECONDS",10,mint)
 if buffPage==2 then txt(362,64,72,"REBUFF",10,mint) end
 local t={}
 for _,b in ipairs(P.buffs) do
  local dur=D.buffFixed[b.ranks[1]] or b.d
  if b.c==P.classes[ci] and not P.excluded(b) and (not b.noRefresh and dur>=60)==(buffPage==2) then table.insert(t,b) end
 end
 rows(t,8,87,31,function(b,y)
  art(0,y,b.tex,b) txt(28,y+2,182,P.title(b),11,white,b.n)
  toggle(218,y+3,P.buffEnabled(b),function() D.buffShow[b.n]=not P.buffEnabled(b) end)
  txt(288,y+2,70,b.n=="Bloodlust" and ((D.buffFixed[45509] or 30).." / 6") or b.untilRemoved and "Until used" or tostring(D.buffFixed[b.ranks[1]] or b.d),11,grey)
  if buffPage==2 and not b.procOnly then tip(toggle(370,y+3,not D.noRebuff[b.n],function() D.noRebuff[b.n]=not D.noRebuff[b.n] end),"Rebuff","Allow the configured click when out of combat.") end
  if not b.untilRemoved and not b.derived then action(441,y,55,"Fix",function() fix(b) end) end
 end)
 if not t[1] then txt(0,122,490,"No entries for this class and duration.",12,grey) end
 txt(0,338,490,"Add a shared buff by spell ID, name and duration in seconds.",10,grey)
 local id=field(0,366,77,"",function(v) return v end)
 local n=field(84,366,182,"",function(v) return v end)
 local d=field(274,366,67,"",function(v) return v end)
 action(350,366,144,"Add buff",function()
  local i=tonumber(id:GetText()) local dur=tonumber(d:GetText())
  if i and not P.bids[i] and dur and dur>=0 and dur<=7200 then
   P.storeSpell({c=P.classes[ci],id=i,n=n:GetText(),k="Buff",d=dur,on=true}) P.refresh()
  end
 end)
 txt(0,406,322,P.note or "",10,grey)
end
local pick,confirm,draft
local function profiles()
 local names,ids={},{} local idx=1
 for id,v in pairs(P.shared.profiles) do
  table.insert(names,v.name) table.insert(ids,id)
  if id==(pick or D.profile) then idx=table.getn(ids) end
 end
 pick=ids[idx]
 local active=P.shared.profiles[D.profile]
 txt(0,0,496,"Active profile   /   "..(active and active.name or "None"),13,mint)
 txt(0,28,496,"Edits stay on this character. Save updates the selected shared profile.",11,grey)
 if pick then selectBox(0,62,228,names,idx,function(i) pick=ids[i] confirm=nil end) else txt(0,65,219,"No saved profiles") end
 local name=field(250,62,245,draft or "",function(v) draft=v return v end)
 txt(250,89,241,"Name for Create, Duplicate or Rename",10,grey)
 local function op(x,y,k,label,ask,hint)
  local token=k..tostring(pick)
  local b=action(x,y,155,confirm==token and "Confirm "..label or label,function()
   if ask and token~=confirm then confirm=token P.refresh() return end
   confirm=nil P.profileOp(k,pick,name:GetText()) P.refresh()
  end)
  tip(b,label,hint)
 end
 op(0,121,"Create","Create",false,"Create a profile from current settings.")
 if pick then
  op(170,121,"Duplicate","Duplicate",false,"Copy the selected profile.")
  op(340,121,"Rename","Rename",false,"Change the name for all characters.")
  op(0,158,"Apply","Apply",true,"Replace local display settings and reload. Personal Fix values stay.")
  op(170,158,"Save","Save profile",true,"Publish the current settings to this shared profile.")
  op(340,158,"Delete","Delete",true,"Remove the selected shared profile.")
 end
 op(0,204,"Detach","Detach",false,"Keep the current settings without inheriting future edits.")
 op(170,204,"Reset","Reset overrides",true,"Restore the active profile or defaults. Reloads the UI.")
 txt(0,248,496,"Shared file   /   "..P.sharedPath,12,mint)
 txt(0,271,496,P.note or "Nampower   /   Turtle family",11,grey)
 txt(0,330,496,"Full character reset: General > page 1 > Reset to Defaults.",10,grey)
 txt(170,366,324,"Save operations are disabled during combat.",10,grey)
end
local kinds={"CD","Buff","Debuff","DoT","CC"}
local review,choice
local function discovery()
 option(0,D,"discover","Enable spell discovery","Collect unrecognized spell IDs. Review them here after combat.")
 for i,k in ipairs({"Self","Party","Raid","Pet"}) do
  local x=(i-1)*120 txt(x,51,67,k) tip(flag(x+65,52,D,"discover"..k),k,"Allow discovery for "..k.." spells.")
 end
 if review then
  local x=review
  txt(0,99,494,x.n.."   #"..x.id.."   "..(x.rank or ""),13,mint)
  txt(0,130,498,x.c.."   /   "..x.k.."   /   Observed "..((x.ms or 0)/1000).."s",11,grey)
  selectBox(0,159,145,kinds,choice,function(i) choice=i end)
  txt(158,162,173,"Base time (seconds)")
  local dur=field(333,159,93,choice==1 and x.cd or x.d,function(v) return v end)
  action(0,220,151,"Register",function()
   local d=tonumber(dur:GetText())
   if not d or d<0 or d>172800 then return end
   if P.storeSpell({c=x.c,id=x.id,n=x.n,k=kinds[choice],d=d,on=false,discovered=true}) then
    if choice==1 and P.by[x.n] then P.by[x.n].on=false end
    review=nil
   end
   P.refresh()
  end)
  action(169,220,145,"Back",function() review=nil P.refresh() end)
  txt(0,263,494,"New entries start disabled. Enable them on the relevant spell page.",10,grey)
 else
  local t={}
  for _,x in pairs(P.shared.found) do if not x.ignore then table.insert(t,x) end end
  table.sort(t,function(a,b) return a.id<b.id end)
  if not t[1] then txt(0,123,492,"No pending spells. Reopen after combat to refresh.",11,grey) end
  rows(t,8,92,34,function(x,y)
   art(0,y,x.tex) txt(26,y+2,183,x.n,11,white,x.c.." #"..x.id)
   txt(212,y+2,60,x.k,10,grey)
   action(274,y,70,"Review",function()
    review=x choice=3 for i,k in ipairs(kinds) do if x.k==k then choice=i end end P.refresh()
   end)
   action(352,y,66,"Ignore",function() P.discard(x.id,true) P.refresh() end)
   action(427,y,69,"Delete",function() P.discard(x.id,false) P.refresh() end)
  end)
 end
 txt(0,377,494,P.note or "Review estimates before registration.",10,grey)
end

local render={general,spells,effects,effects,raid,sounds,appearance,buffs,profiles,discovery}
function P.refresh()
 cancelMove()
 for _,h in ipairs(handles) do h:Hide() end
 P.buffDirty=true P.cdDirty=true P.zoneCheck=0
 if not F or not F:IsShown() then return end
 P.building=true closeMenu()
 for _,c in ipairs(pool) do
  if c.input then c.input:ClearFocus() c.input:SetScript("OnEnterPressed",function() this:ClearFocus() end) end
  for _,k in ipairs({"input","b","t","pic","sw","hover"}) do if c[k] then c[k]:Hide() end end
  c:Hide()
 end
 used=0 pages=1
 for i,b in ipairs(F.nav) do style(b,tab==i) if tab==i then b.line:Show() else b.line:Hide() end end
 F.heading:SetText(tabs[tab]..((tab==9 or tab==10) and "   |cff8298a4/ Shared data|r" or "   |cff8298a4/ Character only|r")) F.preview.title:SetText(P.preview and "End preview" or "Preview") tip(F.preview,P.preview and "End preview" or "Preview")
 render[tab]()
 P.building=false
end
function P.open(i)
 confirm=nil review=nil dialog:Hide() tab=i or D.tab or 1 D.tab=tab page=1 if tab==7 then wi=1 end
 if tab==4 or tab==8 then for i,c in ipairs(P.classes) do if c==P.class then ci=i end end end
 F:Show() P.refresh()
end
function P.reset()
 P.clearSnaps()
 for i,f in ipairs(P.frames) do
  local o=f.o o.x=24+math.mod(i-1,3)*226 o.y=i<=3 and 125 or 380 P.place(f,o)
 end
 D.panel.x=nil D.map.x=nil
 F:ClearAllPoints() F:SetPoint("CENTER",UIParent,"CENTER",0,0)
 if map:GetParent()==Minimap then map:ClearAllPoints() map:SetPoint("TOP",Minimap,"BOTTOM",0,-4) end
end
function P.status()
 if D.disabled then face:SetVertexColor(.35,.35,.35) else face:SetVertexColor(1,1,1) end
 if face.SetDesaturated then face:SetDesaturated(D.disabled and 1 or nil) end
 F.status:SetText(D.disabled and "|cffff986ePaused|r" or "|cff57d9bbActive|r")
end
local function fixDialog()
 dialog=CreateFrame("Frame","SpellWatcherFix",F)
 dialog:SetFrameStrata("FULLSCREEN_DIALOG") dialog:SetWidth(410) dialog:SetHeight(360)
 dialog:SetPoint("CENTER",F,"CENTER",55,0) fill(dialog,.055,.092,.13)
 dialog.rows={} dialog:Hide() P.drag(dialog,{})
 dialog.heading=text(dialog,16,11,386,"",13,mint)
 text(dialog,16,36,90,"RANK",10,grey) text(dialog,123,36,100,"AUTO",10,grey)
 text(dialog,253,36,150,"OVERRIDE",10,grey)
 local bottom=CreateFrame("Frame",nil,dialog) dialog.bottom=bottom
 text(bottom,0,0,384,"Only spells you cast use these values. Leave blank for Auto.",10)
 text(bottom,0,18,384,"Other players' durations are automatic or received via sync.",10,grey)
 dialog.error=text(bottom,0,39,381,"",10,{1,.6,.41})
 button(bottom,0,68,102,"Apply",function()
  local changes={}
  for i,id in ipairs(dialog.ids) do
   local raw=dialog.rows[i].val:GetText() local n=tonumber(raw)
   if raw~="" and (not n or n<=0 or n>7200) then dialog.error:SetText("Enter 0 < seconds <= 7200 or leave the field blank.") return end
   changes[id]=n
  end
  for _,id in ipairs(dialog.ids) do dialog.values[id]=changes[id] end
  dialog:Hide() P.refresh()
 end)
 button(bottom,110,68,141,"Reset to Auto",function() for _,r in ipairs(dialog.rows) do r.val:SetText("") end end)
 button(bottom,260,68,116,"Cancel",function() dialog:Hide() end)
end
function P.settings()
 D=P.db D.panel=D.panel or {} D.map=D.map or {}
 ci=1 for i,v in ipairs(P.classes) do if v==P.class then ci=i end end
 -- Catch clicks outside the panel only while a dropdown is open.
 outside=CreateFrame("Frame","SpellWatcherDropdownOutside",UIParent)
 outside:Hide() outside:SetAllPoints(UIParent) outside:EnableMouse(true)
 outside:SetFrameStrata("DIALOG") outside:SetFrameLevel(1)
 outside:SetScript("OnMouseDown",closeMenu)
 F=CreateFrame("Frame","SpellWatcherOptions",UIParent)
 F:SetFrameStrata("DIALOG") F:SetFrameLevel(3) F:SetScript("OnMouseDown",closeMenu) F:SetWidth(706) F:SetHeight(514)
 if D.panel.x then P.place(F,D.panel) else F:SetPoint("CENTER",UIParent,"CENTER",0,0) end
 fill(F,.034,.053,.078,.99) P.drag(F,D.panel) F:Hide()
 local rail=box(CreateFrame("Frame",nil,F),165,514,0,0)
 fill(rail,.054,.083,.116)
 text(rail,14,15,148,"Spell Watcher",17,mint,22)
 F.status=text(rail,15,39,123,"",10)
 F.nav={}
 for i,n in ipairs(tabs) do
  local idx=i
  local pos=({1,2,3,4,6,7,8,5,9,10})[i]
  local b=button(rail,6,70+(pos-1)*35,153,n,function() P.open(idx) end,32)
  box(b.title,118,32,33,0) b.title:SetJustifyH("LEFT")
  local t=b:CreateTexture(nil,"ARTWORK") box(t,17,17,9,7)
  t:SetTexture("Interface\\Icons\\"..symbols[i]) t:SetTexCoord(.09,.91,.09,.91)
  b.line=b:CreateTexture(nil,"OVERLAY") box(b.line,3,32,0,0) b.line:SetTexture(.28,.88,.74,1)
  F.nav[i]=b
 end
 F.preview=button(rail,12,431,141,"Preview",function() if not D.disabled then P.preview=not P.preview P.refresh() end end)
 button(rail,12,465,141,"Close",function() F:Hide() end)
 F.heading=text(F,185,18,365,"",17,white,22)
 text(F,574,20,115,"v0.5.25a",10,grey)
 button(F,659,16,28,"X",function() F:Hide() end)
 line(F,185,52,497)
 B=box(CreateFrame("Frame",nil,F),498,432,185,66)
 B:EnableMouseWheel(true)
 B:SetScript("OnMouseWheel",function()
  if not dialog:IsShown() and not menu:IsShown() and not (resetDialog and resetDialog:IsShown()) then
   page=math.min(pages,math.max(1,page-arg1)) P.refresh()
  end
 end)
 menu=CreateFrame("Frame","SpellWatcherDropdown",B) menu:SetFrameStrata("FULLSCREEN") menu.items={} fill(menu,.03,.06,.08) menu:Hide()
 fixDialog()
 F:SetScript("OnHide",function() cancelMove() F.stopDrag() closeMenu() dialog:Hide() if resetDialog then resetDialog:Hide() end end)
 table.insert(UISpecialFrames,"SpellWatcherOptions")
 map=CreateFrame("Button","SpellWatcherMinimapButton",Minimap) P.map=map
 map:SetWidth(32) map:SetHeight(32) map:SetFrameStrata("MEDIUM")
 face=map:CreateTexture(nil,"ARTWORK") box(face,20,20,6,6) face:SetTexture("Interface\\Icons\\Spell_Nature_TimeStop")
 face:SetTexCoord(.07,.93,.07,.93)
 local ring=map:CreateTexture(nil,"OVERLAY") box(ring,54,54,-1,-1)
 ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
 map:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
 if D.map.x then P.place(map,D.map) else map:SetPoint("TOP",Minimap,"BOTTOM",0,-4) end
 P.drag(map,D.map) map:RegisterForClicks("LeftButtonUp","RightButtonUp")
 map:SetScript("OnEnter",function()
  GameTooltip:SetOwner(map,"ANCHOR_LEFT")
  GameTooltip:SetText("Spell Watcher  /  "..(D.disabled and "Paused" or "Active"))
  GameTooltip:AddLine("Left: settings   Right: pause / resume",1,1,1)
  GameTooltip:AddLine("Drag to move",.62,.83,.82) GameTooltip:Show()
 end)
 map:SetScript("OnLeave",function() GameTooltip:Hide() end)
 map:SetScript("OnClick",function()
  if arg1=="RightButton" then P.run(D.disabled) GameTooltip:Hide()
  elseif F:IsShown() then F:Hide() else P.open() end
 end)
 SLASH_SPELLWATCHER1="/swatch" SLASH_SPELLWATCHER2="/spellwatcher"
 SlashCmdList.SPELLWATCHER=function(m)
  if m=="preview" then if not D.disabled then P.preview=not P.preview P.refresh() end
  elseif m=="buffdebug" then
   P.debugExpiry=not P.debugExpiry
   P.refresh()
   DEFAULT_CHAT_FRAME:AddMessage("Spell Watcher: buff expiration debug "..(P.debugExpiry and "on (60 min)" or "off"))
  elseif m=="buffs" then P.buffReport()
  elseif m=="soundlog" then
   P.soundLog=not P.soundLog
   DEFAULT_CHAT_FRAME:AddMessage("Spell Watcher: sound log "..(P.soundLog and "on" or "off"))
  elseif m=="perf" then
   local a=P.stats
   if a then
    local t="Ticks "..a.ticks.." / Events "..a.events.." / Aura scans "..a.scans.." / Sent "..a.sent
    if debugprofilestop then t=t..string.format(" / Tick avg %.3f ms, peak %.3f ms",a.total/math.max(a.ticks,1),a.peak) end
    DEFAULT_CHAT_FRAME:AddMessage("Spell Watcher: "..t) P.stats=nil
   else
    P.stats={ticks=0,events=0,scans=0,sent=0,total=0,peak=0}
    DEFAULT_CHAT_FRAME:AddMessage("Spell Watcher: measuring. Repeat /swatch perf to stop.")
   end
  elseif m=="raid" then P.open(5)
  elseif m=="reset" then P.reset()
  elseif m=="toggle" then P.run(D.disabled)
  else P.open() end
 end
end
