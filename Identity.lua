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
 if n=="Hand of Sacrifice" or n=="Blessing of Sacrifice" or tonumber(id)==6940 or tonumber(id)==20729 then return end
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
 if id and id>0 and GetSpellNameAndRankForId then
  local name=GetSpellNameAndRankForId(id)
  if id==17800 and type(name)=="string" and string.find(string.lower(name),"zzold",1,true) then return "Shadow Vulnerability" end
  if type(name)=="string" and name~="" then return name end
 end
end
function P.title(s)
 if s.n=="Enrage (Druid)" then return s.localized or "Enrage" end
 if P.turtle and s.n=="Blessing of Sacrifice" and (not s.localized or s.localized==s.n) then return "Hand of Sacrifice" end
 return s.localized or s.n
end
function P.reindex()
 P.alias={}
 for _,s in ipairs(P.list) do
  s.localized=P.localName(s.ids and s.ids[1])
  if s.localized then P.alias[s.localized]=s end
 end
 for _,a in ipairs(P.aura) do
  if a.n~="Concussive Blows" and a.n~="Improved Blizzard" and a.n~="Chilled (Armor)" then a.localized=P.localName(a.ranks[1]) end
 end
end
function P.excluded(v)
 return P.turtle and (v.n=="Power Infusion" or v.n=="Greater Blessing of Sacrifice")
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
 if mine and v==P.soul and P.soulKnown then return true end
 if mine then return P.book[v.n] or (not v.racial and not d.hideMissing) end
 local m=P.members[n]
 if not m then return false end
 local status=P.known[n]
 if v.n=="Divine Protection" and ((status and status[P.by["Divine Shield"].wire]) or
    (P.seen[n] and P.seen[n]["Divine Shield"])) then return false end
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
 P.permafrost=0
 P.sliceRank=0 P.gougeRank=0 P.elusiveRank=0
 local rogue=P.class=="ROGUE"
 local slice=rogue and P.localName(14165)
 local gouge=rogue and P.localName(13741)
 local elusive=rogue and P.localName(13981)
 local frostTalent=P.class=="MAGE" and (P.localName(11175) or "Permafrost")
 if GetNumTalentTabs and GetNumTalents and GetTalentInfo then
  for tab=1,(GetNumTalentTabs() or 0) do
   for i=1,(GetNumTalents(tab) or 0) do
    local n,t,_,_,rank=GetTalentInfo(tab,i)
    if rogue and n then
     if n=="Improved Slice and Dice" or n==slice then P.sliceRank=P.rogueRank(n,rank)
     elseif n=="Improved Gouge" or n==gouge then P.gougeRank=P.rogueRank(n,rank)
     elseif n=="Elusiveness" or n==elusive then P.elusiveRank=P.rogueRank("Elusiveness",rank) end
    end
    if frostTalent and (n==frostTalent or n=="Permafrost") then
     P.permafrost=math.max(0,math.min(3,tonumber(rank) or 0))
    end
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
P.retiredSacrifice=true -- Keep the default tone indices of subsequent spells.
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

-- Keep existing sound indices stable by appending new cooldowns.
addSpell("MAGE","Arcane Rupture",15,true,true,{51949,51950,51951,51952,51953,51954},"Spell_Arcane_Arcane01","MR")
addSpell("MAGE","Presence of Mind",180,true,true,{12043},"Spell_Nature_EnchantArmor")
addSpell("MAGE","Blast Wave",30,true,true,{11113,13018,13019,13020,13021},"Spell_Holy_Excorcism_02")
addSpell("MAGE","Icicles",30,true,true,{51993,51994,51995},"Spell_Frost_FrostBolt02","MI")
addSpell("MAGE","Ice Barrier",30,true,true,{11426,13031,13032,13033},"Spell_Ice_Lament")
addSpell("MAGE","Frost Nova",25,false,false,{122,865,6131,10230},"Spell_Frost_FrostNova")
addSpell("MAGE","Cone of Cold",10,false,false,{120,8492,10159,10160,10161},"Spell_Frost_Glacier")
P.by["Arcane Power"].sec=180
P.by["Arcane Power"].on=true
for _,n in ipairs({"Arcane Rupture","Presence of Mind","Blast Wave","Icicles","Ice Barrier"}) do P.by[n].groupDefault=false end
P.coldSnapTargets={"Frost Nova","Cone of Cold","Ice Block","Icicles","Ice Barrier"}

addSpell("MAGE","Frost Ward",30,true,false,{6143,8461,8462,10177,28609},"Spell_Frost_FrostWard")
addSpell("MAGE","Fire Ward",30,true,false,{543,8457,8458,10223,10225},"Spell_Fire_FireArmor")
P.by["Frost Ward"].groupDefault=false
P.by["Fire Ward"].groupDefault=false

addSpell("SHAMAN","Flame Shock",6,false,false,{8050,8052,8053,10447,10448,29228},"Spell_Fire_FlameShock")
addSpell("SHAMAN","Frost Shock",6,false,false,{8056,8058,10472,10473},"Spell_Frost_FrostShock")
P.by["Flame Shock"].level=10
P.by["Frost Shock"].level=20
P.shocks={"Earth Shock","Flame Shock","Frost Shock"}
for _,name in ipairs(P.shocks) do P.by[name].shock=true end

-- Stable sync keys also work when the client supplies a different spell ID.
P.shamanTalents={}
local function shamanTalent(n,cd,group,tree,id,icon,wire)
 addSpell("SHAMAN",n,cd,true,true,id and {id} or {},icon,wire)
 local v=P.by[n]
 v.tree=tree v.groupDefault=group
 P.shamanTalents[n]=v
end
shamanTalent("Elemental Mastery",180,false,"Elemental",16166,"Spell_Nature_WispHeal","SEM")
shamanTalent("Earthquake",16,false,"Elemental",nil,"Spell_Nature_Earthquake","SEQ")
shamanTalent("Ancestral Swiftness",180,true,"Restoration",16188,"Spell_Nature_RavenForm","SAS")
shamanTalent("Spirit Link",600,true,"Restoration",nil,"Spell_Nature_SpiritLink","SSL")
shamanTalent("Lightning Strike",9,false,"Enhancement",nil,"Spell_Nature_Lightning","SLS")
shamanTalent("Stormstrike",8,false,"Enhancement",17364,"Spell_Holy_SealOfMight","SST")
shamanTalent("Bloodlust",300,true,"Enhancement",45509,"Spell_Nature_BloodLust","SBL")
P.shamanTalents["Storm Strike"]=P.by.Stormstrike

P.soul=P.by["Soulstone Resurrection"]
P.soul.groupDefault=false
P.soul.level=18
P.soulItems={[5232]=true,[16892]=true,[16893]=true,[16895]=true,[16896]=true}
P.soulCreate={[693]=true,[20752]=true,[20755]=true,[20756]=true,[20757]=true}
P.by["Death Coil"].on=true
P.by["Howl of Terror"].on=true
addSpell("WARLOCK","Curse of Doom",60,true,false,{603},"Spell_Shadow_AuraOfDarkness")
addSpell("WARLOCK","Shadow Ward",30,true,false,{6229,11739,11740,28610},"Spell_Shadow_AntiShadow")
addSpell("WARLOCK","Soul Fire",30,true,false,{6353,17924},"Spell_Fire_Fireball02")
for _,n in ipairs({"Curse of Doom","Shadow Ward","Soul Fire"}) do P.by[n].groupDefault=false end
addSpell("WARLOCK","Fel Domination",300,true,true,{18708},"Spell_Nature_RemoveCurse")
P.by["Fel Domination"].tree="Demonology"
P.by["Fel Domination"].groupDefault=false
addSpell("WARLOCK","Power Overwhelming",14,true,true,{},"Spell_Shadow_DemonicTactics","WPO")
P.power=P.by["Power Overwhelming"]
P.power.tree="Demonology"
P.power.groupDefault=false

addSpell("WARLOCK","Dark Harvest",30,true,true,{},"Spell_Shadow_LifeDrain02","WDH")
P.harvest=P.by["Dark Harvest"]
P.harvest.groupDefault=false

addSpell("WARLOCK","Conflagrate",10,true,true,{17962,18930,18931,18932},"Spell_Fire_Fireball")
P.by.Conflagrate.tree="Destruction"
P.by.Conflagrate.groupDefault=false

-- Warrior. Seconds are estimates for peers without sync. Zero means measured only.
local function warrior(n,seconds,level,tree,ids,art,own,group,code)
 addSpell("WARRIOR",n,seconds,own or false,tree~=nil,ids,art,code)
 local v=P.by[n]
 v.level=level v.tree=tree v.groupDefault=group or false
end
warrior("Recklessness",1800,50,nil,{1719},"Ability_CriticalStrike",true,true)
warrior("Bloodrage",60,10,nil,{2687},"Ability_Racial_BloodRage",true)
warrior("Berserker Rage",30,32,nil,{18499},"Spell_Nature_AncestralGuardian",true)
warrior("Shield Block",5,16,nil,{2565},"Ability_Defend")
warrior("Death Wish",180,30,"Fury",{12328},"Spell_Shadow_DeathPact",true,true)
warrior("Sweeping Strikes",30,30,"Arms",{12292},"Ability_Rogue_SliceDice",true)
warrior("Charge",15,4,nil,{100,6178,11578},"Ability_Warrior_Charge")
warrior("Intercept",30,30,nil,{20252,20616,20617},"Ability_Rogue_Sprint",true)
warrior("Intervene",0,20,nil,{},"Ability_Warrior_Intervene",true,false,"WIN")
warrior("Concussion Blow",0,30,"Protection",{12809},"Ability_ThunderBolt",true,true)
warrior("Disarm",60,18,nil,{676},"Ability_Warrior_Disarm",true)
warrior("Mortal Strike",6,40,"Arms",{12294,21551,21552,21553},"Ability_Warrior_SavageBlow")
warrior("Bloodthirst",6,40,"Fury",{23881,23892,23893,23894},"Spell_Nature_BloodLust")
warrior("Whirlwind",10,36,nil,{1680},"Ability_Whirlwind")
warrior("Shield Slam",6,30,"Protection",{23922,23923,23924,23925},"INV_Shield_05")
warrior("Overpower",5,12,nil,{7384,7887,11584,11585},"Ability_MeleeDamage")
warrior("Revenge",5,14,nil,{6572,6574,7379,11600,11601,25288},"Ability_Warrior_Revenge")
warrior("Taunt",10,10,nil,{355},"Spell_Nature_Reincarnation")
warrior("Mocking Blow",120,16,nil,{694,7400,7402,20559,20560},"Ability_Warrior_PunishingBlow")
warrior("Thunder Clap",4,6,nil,{6343,8198,8204,8205,11580,11581},"Spell_Nature_ThunderClap")
warrior("Hamstring",6,8,nil,{1715,7372,7373},"Ability_ShockWave")
warrior("Execute",0,24,nil,{5308,20658,20660,20661,20662},"INV_Sword_48")
P.by["Last Stand"].tree="Protection"
P.by["Intimidating Shout"].on=true
P.by["Challenging Shout"].on=true
P.by["Challenging Shout"].sec=600
P.warriorShared={"Shield Wall","Retaliation","Recklessness"}
for _,n in ipairs(P.warriorShared) do P.by[n].warriorShared=true end

-- Rogue cooldowns use stable sync codes for client-specific spells.
addSpell("ROGUE","Cold Blood",180,true,true,{14177},"Spell_Ice_Lament")
addSpell("ROGUE","Riposte",6,true,true,{14251},"Ability_Warrior_Challange")
addSpell("ROGUE","Smoke Bomb",300,true,true,{},"Ability_Vanish","RSB")
addSpell("ROGUE","Shadow of Death",60,true,true,{},"Spell_Shadow_ShadowWordPain","RSD")
addSpell("ROGUE","Mark for Death",180,true,true,{},"Ability_Hunter_SniperShot","RMD")
P.by.Riposte.groupDefault=false
P.by["Cold Blood"].groupDefault=false
P.by["Ghostly Strike"].level=20
P.by["Cold Blood"].tree="Assassination"
P.by.Riposte.tree="Combat"
P.by["Adrenaline Rush"].tree="Combat"
for _,n in ipairs({"Smoke Bomb","Shadow of Death","Mark for Death"}) do P.by[n].tree="Subtlety" end

-- Shared catalog, gated by learned spell / peer evidence rather than class.
table.insert(P.classes,"RACIAL")
local function racialCD(race,name,sec,ids,icon,code)
 addSpell("RACIAL",name,sec,true,false,ids,icon,code)
 local v=P.by[name]
 v.races=race v.racial=true v.groupDefault=false
end
racialCD("Human","Perception",180,{20600},"Spell_Nature_Sleep")
racialCD("Night Elf","Shadowmeld",60,{20580},"Ability_Ambush")
racialCD("Gnome","Escape Artist",90,{20589},"Ability_Rogue_Trip")
racialCD("Dwarf","Stoneform",180,{20594},"Spell_Shadow_UnholyStrength")
racialCD("High Elf","Quel'dorei Meditation",180,{},"Spell_Nature_Sleep","RQM")
racialCD("Undead","Will of the Forsaken",150,{7744},"Spell_Shadow_RaiseDead")
racialCD("Undead","Cannibalize",120,{20577},"Ability_Racial_Cannibalize")
racialCD("Tauren","War Stomp",150,{20549},"Ability_WarStomp")
racialCD("Orc","Blood Fury",120,{20572},"Racial_Orc_BerserkerStrength")
racialCD("Troll","Berserking",180,{20554,26296,26297},"Racial_Troll_Berserk")
racialCD("Goblin","Exit Strategy",180,{},"Ability_Rogue_Sprint","RES")
P.aliasRace={["Shadow Meld"]="Shadowmeld",["Stone Form"]="Stoneform",["Quel'Dorei Meditation"]="Quel'dorei Meditation"}

-- These are estimates for unsynced observers. Local timers use GetSpellCooldown.
local function paladinCD(n,cd,ids,art,code)
 addSpell("PALADIN",n,cd,true,false,ids,art,code)
 P.by[n].groupDefault=n=="Divine Protection"
end
paladinCD("Judgement",10,{20271},"Spell_Holy_RighteousFury")
paladinCD("Hammer of Justice",60,{853,5588,5589,10308},"Spell_Holy_SealOfMight")
paladinCD("Consecration",8,{26573,20116,20922,20923,20924},"Spell_Holy_InnerFire")
paladinCD("Exorcism",15,{879,5614,5615,10312,10313,10314},"Spell_Holy_Exorcism_02")
paladinCD("Hammer of Wrath",6,{24275,24274,24239},"Ability_ThunderClap")
paladinCD("Holy Wrath",60,{2812,10318},"Spell_Holy_Exorcism")
paladinCD("Divine Protection",300,{498,5573},"Spell_Holy_Restoration")
paladinCD("Hand of Reckoning",10,{},"Spell_Holy_UnyieldingFaith","PHR")

addSpell("PALADIN","Holy Shock",20,true,true,{20473,20929,20930},"Spell_Holy_SearingLight")
P.by["Holy Shock"].tree="Holy"
P.by["Holy Shock"].groupDefault=false
addSpell("PALADIN","Repentance",60,true,true,{20066},"Spell_Holy_PrayerOfHealing")
P.by.Repentance.tree="Retribution"
P.by.Repentance.groupDefault=false
addSpell("PALADIN","Holy Shield",10,true,true,{20925,20927,20928},"Spell_Holy_BlessingOfProtection")
P.by["Holy Shield"].tree="Protection"
P.by["Holy Shield"].groupDefault=false

addSpell("DRUID","Enrage",60,true,false,{5229},"Ability_Druid_Enrage")
P.by.Enrage.groupDefault=false
addSpell("DRUID","Swiftmend",15,true,true,{18562},"INV_Relics_IdolofRejuvenation")
P.by.Swiftmend.tree="Restoration"
P.by.Swiftmend.groupDefault=false
addSpell("DRUID","Feral Charge",15,true,true,{16979},"Ability_Hunter_Pet_Bear")
P.by["Feral Charge"].tree="Feral Combat"
P.by["Feral Charge"].groupDefault=false
addSpell("DRUID","Prowl",10,true,false,{5215,6783,9913},"Ability_Ambush")
P.by.Prowl.level=20
P.by.Prowl.groupDefault=false
