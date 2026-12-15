local P=SpellWatcher
local function texture(n) return "Interface\\Icons\\"..n end
local function control(c,n,cd,ids,d,icon)
 P.add(c,n,cd)
 local t=texture(icon)
 P.by[n].tex=t
 P.effect(n,"CC",ids,d)
 P.aura[table.getn(P.aura)].tex=t
 for _,id in ipairs(ids) do P.ids[id].tex=t end
end
control("HUNTER","Wyvern Sting",0,{19386,24132,24133},{12,12,12},"INV_Spear_02")
control("PRIEST","Psychic Scream",30,{8122,8124,10888,10890},{8,8,8,8},"Spell_Shadow_PsychicScream")
control("WARLOCK","Howl of Terror",40,{5484,17928},{10,15},"Spell_Shadow_DeathScream")
control("WARRIOR","Intimidating Shout",180,{5246},{8},"Ability_GolemThunderClap")
P.ids[20511]={n="Intimidating Shout",k="CC",d=8,r=1,tex=P.ids[5246].tex}
P.add("PALADIN","Bulwark of the Righteous",300,1)
local bul=P.by["Bulwark of the Righteous"]
bul.active=12 bul.tex=texture("Ability_Warrior_VictoryRush")
P.ids[6358].tex=texture("Spell_Shadow_SummonSuccubus")
for _,e in ipairs(P.aura) do if e.n=="Seduction" then e.tex=P.ids[6358].tex end end
-- Stable family IDs. The client resolves localized names before book scanning.
P.family={} P.wire={} P.known={} P.seen={} P.demoSound={}
local function register(n,level,talent,ids,key)
 local s=P.by[n]
 s.level=level s.talent=talent s.ids=ids
 s.wire=key or tostring(ids[1])
 P.wire[s.wire]=s
 for _,id in ipairs(ids) do P.family[id]=s end
end
register("Rebirth",20,false,{20484,20739,20742,20747,20748})
register("Innervate",40,false,{29166})
register("Tranquility",30,false,{740,8918,9862,9863})
register("Berserk",0,true,{},"D1")
register("Barkskin (Feral)",0,false,{},"D2")
register("Barkskin",44,false,{22812})
register("Nature's Swiftness",30,true,{17116})
register("Frenzied Regeneration",36,false,{22842,22895,22896})
register("Dash",26,false,{1850,9821})
register("Feign Death",30,false,{5384})
register("Deterrence",0,true,{19263})
register("Freezing Trap",20,false,{1499,14310,14311})
register("Wyvern Sting",0,false,{19386,24132,24133})
register("Ice Block",0,true,{11958})
register("Cold Snap",0,true,{12472})
register("Counterspell",24,false,{2139})
register("Evocation",20,false,{12051})
register("Divine Shield",34,false,{642,1020})
register("Lay on Hands",10,false,{633,2800,10310})
register("Blessing of Protection",10,false,{1022,5599,10278})
register("Divine Intervention",30,false,{19752})
register("Bulwark of the Righteous",40,true,{},"P1")
register("Desperate Prayer",10,false,{19236,19238,19240,19241,19242,19243})
register("Power Infusion",0,true,{10060})
register("Inner Focus",0,true,{14751})
register("Psychic Scream",14,false,{8122,8124,10888,10890})
register("Vanish",22,false,{1856,1857})
register("Evasion",8,false,{5277})
register("Kick",12,false,{1766,1767,1768,1769})
register("Blind",34,false,{2094})
register("Preparation",0,true,{14185})
register("Sprint",10,false,{2983,8696,11305})
register("Adrenaline Rush",0,true,{13750})

register("Reincarnation",30,false,{20608})
register("Earth Shock",4,false,{8042,8044,8045,8046,10412,10413,10414})
register("Mana Tide Totem",0,true,{16190,17354,17359})
register("Soulstone Resurrection",0,false,{20707,20762,20763,20764,20765})
register("Death Coil",42,false,{6789,17925,17926})
register("Spell Lock",0,false,{19244,19647})
register("Howl of Terror",40,false,{5484,17928})
register("Shield Wall",28,false,{871})
register("Last Stand",0,true,{12975})
register("Challenging Shout",26,false,{1161})
register("Pummel",38,false,{6552,6554})
register("Shield Bash",12,false,{72,1671,1672})
register("Intimidating Shout",22,false,{5246})
register("Potion",0,false,{},"I118")
control("PALADIN","Turn Undead",30,{2878,5627,10326},{10,15,20},"Spell_Holy_TurnUndead")
register("Turn Undead",24,false,{2878,5627,10326})
local function addSpell(c,n,cd,on,talent,ids,art,code)
 P.add(c,n,cd,on)
 register(n,0,talent,ids,code)
 P.by[n].tex=texture(art)
end
addSpell("MAGE","Arcane Power",0,false,true,{12042},"Spell_Nature_Lightning")
addSpell("MAGE","Combustion",0,false,true,{11129},"Spell_Fire_SealOfFire")
addSpell("HUNTER","Rapid Fire",300,true,false,{3045},"Ability_Hunter_RunningShot")
addSpell("HUNTER","Bestial Wrath",90,true,true,{19574},"Ability_Druid_FerociousBite")
P.by["Bestial Wrath"].tree="Beast Mastery"
P.by.Deterrence.tree="Survival"
addSpell("PRIEST","Lightwell",300,true,false,{724,27870,27871},"Spell_Holy_SummonLightwell")
addSpell("PRIEST","Silence",45,true,true,{15487},"Spell_Shadow_ImpPhaseShift")
P.by.Silence.tree="Shadow"
addSpell("PRIEST","Sun's Embrace",300,false,false,{},"Spell_Holy_SearingLight","PR1")
addSpell("PRIEST","Grace of the Sunwell",420,true,false,{},"Spell_Holy_BlessingOfProtection","PR2")
for _,n in ipairs({"Desperate Prayer","Sun's Embrace","Grace of the Sunwell"}) do P.by[n].racial=true end
function P.custom(c,n,d,id)
 id=tonumber(id)
 if not n or n=="" or (id and (id<1 or id~=math.floor(id))) then return end
 if id and P.family[id] then return end
 local v=P.by[n]
 if v then
  if id and v.c==c and v.ids and not v.ids[1] then v.ids[1]=id P.family[id]=v else return end
 else
  P.add(c,n,d,1)
  if id then register(n,0,false,{id}) end
 end
 return true
end
function P.localName(id)
 if id and GetSpellNameAndRankForId then
  local name=GetSpellNameAndRankForId(id)
  if type(name)=="string" and name~="" then return name end
 end
end
function P.title(s)
 return s.localized or s.n
end
function P.reindex()
 P.alias={}
 for _,s in ipairs(P.list) do
  s.localized=P.localName(s.ids and s.ids[1])
  if s.localized then P.alias[s.localized]=s end
 end
 for _,a in ipairs(P.aura) do a.localized=P.localName(a.ranks[1]) end
end
function P.excluded(v)
 return P.turtle and v.n=="Power Infusion"
end
function P.allowed(n,v,mine)
 if P.excluded(v) then return false end
 if v.c=="COMMON" then return true end
 if v.n=="Power Infusion" then
  if mine then return P.book[v.n] end
  local s=P.known[n]
  return (s and GetTime()-s.at<55 and s[v.wire]) or (P.seen[n] and P.seen[n][v.n])
 end
 local d=P.db
 if mine then return P.book[v.n] or (not v.racial and not d.hideMissing) end
 local m=P.members[n]
 if not m then return false end
 local status=P.known[n]
 if status and GetTime()-status.at<55 and v.wire then
  if status[v.wire] then return true end
  if d.hideMissing or v.racial then return false end
 end
 if P.seen[n] and P.seen[n][v.n] then return true end
 if v.racial then return false end
 if d.hideTalent and v.talent then return false end
 local level=UnitLevel and UnitLevel(m.u)
 if d.hideLevel and level and level>0 and level<(v.level or 0) then return false end
 return true
end

-- Icons are presentation data only. Never infer spell ownership from an icon.
local function validIcon(t)
 if type(t)~="string" or t=="" then return end
 if not string.find(string.lower(t),"inv_misc_questionmark",1,true) then return t end
end
local function iconById(id)
 if not id or id<=0 then return end
 if type(SpellInfo)=="function" then
  local _,_,t=SpellInfo(id)
  if validIcon(t) then return t end
 end
 if GetSpellRec and GetSpellIconTexture then
  local rec=GetSpellRec(id)
  if rec and rec.spellIconID then
   local t=GetSpellIconTexture(rec.spellIconID)
   if validIcon(t) then return t end
  end
 end
 if C_Spell and type(C_Spell.GetSpellTexture)=="function" then
  return validIcon(C_Spell.GetSpellTexture(id))
 end
end
local function key(n) return string.lower(n or "") end
local function resolve(v,ids,book,byID,talents)
 local label=v.localized or v.n
 local t
 for _,id in ipairs(ids or {}) do
  t=byID[id]
  if t then return t end
 end
 t=book[key(label)] or book[key(v.n)]
 if t then return t end
 for _,id in ipairs(ids or {}) do
  t=iconById(id)
  if t then return t end
 end
 t=talents[key(label)] or talents[key(v.n)]
 if t then return t end
 if GetSpellIdForName then
  local id=tonumber(GetSpellIdForName(label))
  if id and id>0 then return iconById(id) end
 end
end
function P.resolveIcons(book,byID)
 local talents={}
 if GetNumTalentTabs and GetNumTalents and GetTalentInfo then
  for tab=1,(GetNumTalentTabs() or 0) do
   for i=1,(GetNumTalents(tab) or 0) do
    local n,t=GetTalentInfo(tab,i)
    if n and validIcon(t) then talents[key(n)]=t end
   end
  end
 end
 for _,v in ipairs(P.list) do
  if v.c~="COMMON" then
   local b=P.book[v.n]
   v.autoTex=validIcon(b and b.tex) or resolve(v,v.ids,book,byID,talents)
   v.tex=v.autoTex or v.tex
  end
 end
 for _,v in ipairs(P.aura) do
  local t=resolve(v,v.ranks,book,byID,talents)
  for _,id in ipairs(v.ranks) do
   local a=P.ids[id]
   if id~=6358 then a.tex=byID[id] or iconById(id) or t or a.tex end
  end
  v.tex=P.ids[v.ranks[1]].tex or t or v.tex
 end
end
function P.observeIcon(id,t)
 if id==6358 or not validIcon(t) then return end
 local a=P.ids[id]
 if not a or a.tex==t then return end
 a.tex=t
 for _,v in ipairs(P.aura) do if v.n==a.n then v.tex=t end end
end
P.iconById=iconById
addSpell("WARRIOR","Retaliation",1800,true,false,{20230},"Ability_Warrior_Challange")
P.by.Retaliation.level=20
P.by["Shield Wall"].sec=1800
addSpell("PRIEST","Ascendance",300,true,true,{52962},"Spell_Holy_DivineSpirit")
addSpell("PRIEST","Chastise",40,true,true,{51478,51479,51480},"Spell_Holy_Chastise")
addSpell("HUNTER","Scare Beast",30,false,false,{1513,14326,14327},"Ability_Druid_Cower")
addSpell("PALADIN","Blessing of Freedom",20,false,false,{1044},"Spell_Holy_SealOfValor")
addSpell("PALADIN","Blessing of Sacrifice",0,false,false,{6940,20729},"Spell_Holy_SealOfSacrifice")
register("Berserk",0,true,{45708},"D1")
register("Barkskin (Feral)",0,false,{51401,51451,51452},"D2")
register("Sun's Embrace",20,false,{46043,46044,46045,46046},"PR1")
register("Grace of the Sunwell",10,false,{46042},"PR2")
P.hands={["Hand of Protection"]="Blessing of Protection",["Hand of Freedom"]="Blessing of Freedom",["Hand of Sacrifice"]="Blessing of Sacrifice"}

-- 0.5.4: keep existing wire and sound keys. New defaults never override explicit choices.
addSpell("ROGUE","Gouge",10,false,false,{1776,1777,8629,11285,11286},"Ability_Gouge")
addSpell("ROGUE","Ghostly Strike",20,false,false,{14278},"Spell_Shadow_Curse")
P.by.Gouge.level=6
for _,s in ipairs(P.list) do if s.c=="ROGUE" then s.selfDefault=true end end
addSpell("PRIEST","Fade",30,true,false,{586,9578,9579,9592,10941,10942},"Spell_Magic_LesserInvisibilty")
P.by.Fade.level=8
P.by["Inner Focus"].tree="Discipline"
local function racial(n,sec,ids,art,races,group)
 if not P.by[n] then addSpell("PRIEST",n,sec,true,false,ids,art) end
 local v=P.by[n]
 v.racial=true v.races=races v.groupDefault=group
end
racial("Feedback",180,{13896,19271,19273,19274,19275},"Spell_Shadow_RitualOfSacrifice","Human",false)
racial("Desperate Prayer",600,nil,nil,"Human / Dwarf",true)
racial("Avatar",300,{51741},"Ability_Racial_Avatar","Dwarf",true)
racial("Grace of the Sunwell",420,nil,nil,"High Elf",true)
racial("Sun's Embrace",300,nil,nil,"High Elf",false)
racial("Devouring Plague",180,{2944,19276,19277,19278,19279,19280},"Spell_Shadow_BlackPlague","Undead",false)
racial("Light of An'she",90,{52949,52951,52953,52955,52957,52959},"Spell_Holy_SearingLight","Tauren",false)
racial("Spirit Walk",180,{52926},"Spell_Nature_Invisibilty","Tauren",false)
P.by.Spiritwalk=P.by["Spirit Walk"]
for _,n in ipairs({"Inner Focus","Chastise","Lightwell"}) do P.by[n].groupDefault=false end
