-- Rank IDs from OctoWoW class lists. Durations are fallbacks in seconds.
local P=SpellWatcher
P.buffs={} P.bids={} P.off={} P.buffByName={}
local function put(c,n,k,d,on,ids)
 if k=="Buff" then
  local b={c=c,n=n,k=k,ranks=ids,d=d,on=on}
  table.insert(P.buffs,b) P.buffByName[n]=b
  for i,id in ipairs(ids) do P.bids[id]={n=n,r=i,d=d,b=b} end
 else
  local e
  for _,a in ipairs(P.aura) do if a.n==n then e=a end end
  if not e then P.effect(n,k,ids) e=P.aura[table.getn(P.aura)] end
  e.c=c
  if not on then P.off[n]=true end
  for i,id in ipairs(ids) do
   if not P.ids[id] then table.insert(e.ranks,id) P.ids[id]={n=n,k=k,r=i} end
   P.ids[id].d=P.ids[id].d or d
  end
 end
end
P.put=put
put("DRUID","Mark of the Wild","Buff",1800,true,{1126,5232,6756,5234,8907,9884,9885})
put("DRUID","Gift of the Wild","Buff",3600,true,{21849,21850})
put("DRUID","Thorns","Buff",600,true,{467,782,1075,8914,9756,9910})
put("DRUID","Rejuvenation","Buff",12,true,{774,1058,1430,2090,2091,3627,8910,9839,9840,9841,25299})
put("DRUID","Regrowth","Buff",21,true,{8936,8938,8939,8940,8941,9750,9856,9857,9858})
put("DRUID","Abolish Poison","Buff",8,true,{2893})
put("DRUID","Moonfire","DoT",12,true,{8921,8924,8925,8926,8927,8928,8929,9833,9834,9835})
put("DRUID","Rip","DoT",12,true,{1079,9492,9493,9752,9894,9896})
put("DRUID","Rake","DoT",9,true,{1822,1823,1824,9904})
put("DRUID","Insect Swarm","DoT",12,true,{5570,24974,24975,24976,24977})
put("DRUID","Pounce Bleed","DoT",18,true,{9007,9824,9826})
put("DRUID","Faerie Fire","Debuff",40,true,{770,778,9749,9907})
put("DRUID","Faerie Fire (Feral)","Debuff",40,true,{16857,17390,17391,17392})
put("DRUID","Demoralizing Roar","Debuff",30,true,{99,1735,9490,9747,9898})
put("DRUID","Growl","Debuff",3,false,{6795})
put("DRUID","Challenging Roar","Debuff",6,true,{5209})
P.ids[5209].watchRemoval=true
put("DRUID","Soothe Animal","Debuff",15,true,{2908,8955,9901})
put("HUNTER","Rapid Fire","Buff",15,true,{3045})
P.buffByName["Rapid Fire"].selfOnly=true
P.buffByName["Rapid Fire"].noRefresh=true
put("HUNTER","Serpent Sting","DoT",15,true,{1978,13549,13550,13551,13552,13553,13554,13555,25295})
put("HUNTER","Immolation Trap Effect","DoT",15,true,{13797,14298,14299,14300,14301})
put("HUNTER","Explosive Trap Effect","DoT",20,false,{13812,14314,14315})
put("HUNTER","Hunter's Mark","Debuff",120,true,{1130,14323,14324,14325})
put("HUNTER","Scorpid Sting","Debuff",20,true,{3043,14275,14276,14277})
put("HUNTER","Viper Sting","Debuff",8,true,{3034,14279,14280})
put("HUNTER","Concussive Shot","Debuff",4,false,{5116})
put("HUNTER","Wing Clip","Debuff",10,false,{2974,14267,14268})
put("HUNTER","Distracting Shot","Debuff",6,false,{20736,14274,15629,15630,15631,15632})
put("HUNTER","Scare Beast","CC",10,true,{1513,14326,14327})
local armors={"Frost Armor","Ice Armor","Mage Armor"}
local armorRanks={{168,7300,7301},{7302,7320,10219,10220},{6117,22782,22783}}
for i,name in ipairs(armors) do
 put("MAGE",name,"Buff",1800,true,armorRanks[i])
 P.buffByName[name].selfArmor=armors
end
put("MAGE","Arcane Intellect","Buff",1800,true,{1459,1460,1461,10156,10157})
put("MAGE","Arcane Brilliance","Buff",3600,true,{23028})
put("MAGE","Amplify Magic","Buff",600,true,{1008,8455,10169,10170})
put("MAGE","Dampen Magic","Buff",600,true,{604,8450,8451,10173,10174})
put("MAGE","Slow Fall","Buff",30,true,{130})
put("MAGE","Fireball","DoT",8,false,{133,143,145,3140,8400,8401,8402,10148,10149,10150,10151,25306})
put("MAGE","Pyroblast","DoT",12,true,{11366,12505,12522,12523,12524,12525,12526,18809})
put("MAGE","Ignite","DoT",4,true,{12654})
put("MAGE","Frostbolt","Debuff",9,false,{116,205,837,7322,8406,8407,8408,10179,10180,10181,25304})
put("MAGE","Cone of Cold","Debuff",8,false,{120,8492,10159,10160,10161})
-- Only the triggered auras are tracked. The damage spell alone is not
-- evidence of a chill, a Frostbite proc, or a Winter's Chill stack.
put("MAGE","Improved Blizzard","Debuff",4.5,false,{12484,12485,12486})
put("MAGE","Chilled (Armor)","Debuff",5,false,{6136})
put("MAGE","Frostbite","Debuff",5,true,{12494})
put("MAGE","Detect Magic","Debuff",120,false,{2855})
put("MAGE","Winter's Chill","Debuff",15,true,{12579})
put("MAGE","Fire Vulnerability","Debuff",30,true,{22959})
put("MAGE","Improved Counterspell","Debuff",4,false,{18469})
put("PALADIN","Blessing of Might","Buff",300,true,{19740,19834,19835,19836,19837,19838,25291})
put("PALADIN","Blessing of Wisdom","Buff",300,true,{19742,19850,19852,19853,19854,25290})
put("PALADIN","Blessing of Kings","Buff",300,true,{20217})
put("PALADIN","Blessing of Salvation","Buff",300,true,{1038})
put("PALADIN","Blessing of Light","Buff",300,true,{19977,19978,19979})
put("PALADIN","Blessing of Sanctuary","Buff",300,true,{20911,20912,20913,20914})
put("PALADIN","Blessing of Protection","Buff",10,true,{1022,5599,10278})
put("PALADIN","Blessing of Freedom","Buff",10,true,{1044})
put("PALADIN","Blessing of Sacrifice","Buff",30,true,{6940,20729})
put("PALADIN","Greater Blessing of Might","Buff",900,true,{25782,25916})
put("PALADIN","Greater Blessing of Wisdom","Buff",900,true,{25894,25918})
put("PALADIN","Greater Blessing of Kings","Buff",900,true,{25898})
put("PALADIN","Greater Blessing of Light","Buff",900,true,{25890})
put("PALADIN","Greater Blessing of Salvation","Buff",900,true,{25895})
put("PALADIN","Greater Blessing of Sanctuary","Buff",900,true,{25899})
put("PALADIN","Greater Blessing of Sacrifice","Buff",900,true,{45801})
put("PALADIN","Divine Intervention","Buff",180,true,{19752})
put("PALADIN","Judgement of the Crusader","Debuff",10,true,{20188,20300,20301,20302,20303})
put("PALADIN","Judgement of Wisdom","Debuff",10,true,{20186,20354,20355})
put("PALADIN","Judgement of Light","Debuff",10,true,{20185,20344,20345,20346})
put("PALADIN","Judgement of Justice","Debuff",10,true,{20184})
put("PALADIN","Hammer of Justice","Debuff",6,true,{853,5588,5589,10308})
put("PRIEST","Power Word: Fortitude","Buff",1800,true,{1243,1244,1245,2791,10937,10938})
put("PRIEST","Prayer of Fortitude","Buff",3600,true,{21562,21564})
put("PRIEST","Divine Spirit","Buff",1800,true,{14752,14818,14819,27841})
put("PRIEST","Prayer of Spirit","Buff",3600,true,{27681})
put("PRIEST","Shadow Protection","Buff",600,true,{976,10957,10958})
put("PRIEST","Prayer of Shadow Protection","Buff",1200,true,{27683})
put("PRIEST","Fear Ward","Buff",600,true,{6346})
put("PRIEST","Renew","Buff",15,true,{139,6074,6075,6076,6077,6078,10927,10928,10929,25315})
put("PRIEST","Power Word: Shield","Buff",30,true,{17,592,600,3747,6065,6066,10898,10899,10900,10901})
put("PRIEST","Abolish Disease","Buff",20,true,{552})
put("PRIEST","Power Infusion","Buff",15,true,{10060})
put("PRIEST","Enlighten","Buff",1800,true,{51476})
put("PRIEST","Chastise","Buff",8,true,{51478,51479,51480})
put("PRIEST","Apotheosis","Buff",10,true,{52964})
put("PRIEST","Grace of the Sunwell","Buff",15,true,{46042})
put("PRIEST","Shadow Word: Pain","DoT",18,true,{589,594,970,992,2767,10892,10893,10894})
put("PRIEST","Devouring Plague","DoT",24,true,{2944,19276,19277,19278,19279,19280})
put("PRIEST","Holy Fire","DoT",10,true,{14914,15262,15263,15264,15265,15266,15267,15261})
put("PRIEST","Starshards","DoT",6,false,{10797,19296,19299,19302,19303,19304,19305})
put("PRIEST","Mind Flay","Debuff",3,false,{15407,17311,17312,17313,17314,18807})
put("PRIEST","Vampiric Embrace","Debuff",60,true,{15286})
put("PRIEST","Shadow Weaving","Debuff",15,true,{15258})
put("PRIEST","Hex of Weakness","Debuff",120,false,{9035,19281,19282,19283,19284,19285})
put("PRIEST","Touch of Weakness","Debuff",120,false,{2652,2943,19249,19261,19251,19262,19252,19264,19253,19265,19254,19266})
put("PRIEST","Silence","Debuff",5,true,{15487})
put("PRIEST","Mind Soothe","Debuff",15,false,{453,8192,10953})
put("PRIEST","Weakened Soul","Debuff",15,false,{6788})
put("ROGUE","Rupture","DoT",0,true,{1943,8639,8640,11273,11274,11275})
put("ROGUE","Garrote","DoT",18,true,{703,8631,8632,8633,11289,11290})
put("ROGUE","Deadly Poison","DoT",12,true,{2818,2819,11353,11354,25349})
put("ROGUE","Expose Armor","Debuff",30,true,{8647,8649,8650,11197,11198})
put("ROGUE","Hemorrhage","Debuff",15,true,{16511,17347,17348})
put("ROGUE","Crippling Poison","Debuff",12,false,{3409,11201})
put("ROGUE","Wound Poison","Debuff",15,true,{13218,13222,13223,13224})
put("ROGUE","Mind-numbing Poison","Debuff",12,false,{5760,8692,11398})
put("ROGUE","Gouge","Debuff",4,true,{1776,1777,8629,11285,11286})
put("SHAMAN","Water Walking","Buff",600,true,{546})
put("SHAMAN","Water Breathing","Buff",600,true,{131})
put("SHAMAN","Earth Shield","Buff",600,true,{45526,45525,51525,51526})
put("SHAMAN","Bloodlust","Buff",30,true,{45509})
put("SHAMAN","Flame Shock","DoT",12,true,{8050,8052,8053,10447,10448,29228})
put("SHAMAN","Frost Shock","Debuff",8,false,{8056,8058,10472,10473})
put("SHAMAN","Earthbind","Debuff",5,false,{3600})
put("WARLOCK","Unending Breath","Buff",600,true,{5697})
put("WARLOCK","Detect Lesser Invisibility","Buff",600,true,{132})
put("WARLOCK","Detect Invisibility","Buff",600,true,{2970})
put("WARLOCK","Detect Greater Invisibility","Buff",600,true,{11743})
put("WARLOCK","Soulstone Resurrection","Buff",1800,true,{20707,20762,20763,20764,20765})
put("WARLOCK","Immolate","DoT",15,true,{348,707,1094,2941,11665,11667,11668,25309})
put("WARLOCK","Corruption","DoT",18,true,{172,6222,6223,7648,11671,11672,25311})
put("WARLOCK","Curse of Agony","DoT",24,true,{980,6217,11711,11712,11713})
put("WARLOCK","Curse of Doom","Debuff",60,true,{603})
put("WARLOCK","Death Coil","Debuff",3,true,{6789,17925,17926})
put("WARLOCK","Shadow Ward","Buff",30,true,{6229,11739,11740,28610})
P.buffByName["Shadow Ward"].selfOnly=true
P.buffByName["Shadow Ward"].noRefresh=true
for _,id in ipairs({603,6789,17925,17926,5484,17928}) do P.ids[id].watchRemoval=true end
put("WARLOCK","Siphon Life","DoT",30,true,{18265,18879,18880,18881})
put("WARLOCK","Drain Soul","DoT",15,false,{1120,8288,8289,11675,51687})
put("WARLOCK","Drain Life","DoT",5,false,{689,699,709,7651,11699,11700})
put("WARLOCK","Drain Mana","DoT",5,false,{5138,6226,11703,11704})
put("WARLOCK","Curse of Weakness","Debuff",120,true,{702,1108,6205,7646,11707,11708})
put("WARLOCK","Curse of Recklessness","Debuff",120,true,{704,7658,7659,11717})
put("WARLOCK","Curse of the Elements","Debuff",300,true,{1490,11721,11722})
put("WARLOCK","Curse of Shadow","Debuff",300,true,{17862,17937})
put("WARLOCK","Curse of Tongues","Debuff",30,true,{1714,11719})
put("WARLOCK","Curse of Exhaustion","Debuff",12,true,{18223})
put("WARLOCK","Enslave Demon","Debuff",300,false,{1098,11725,11726})
put("WARLOCK","Shadow Vulnerability","Debuff",10,false,{17800})
-- Destruction passive proc
put("WARLOCK","Aftermath","Debuff",5,true,{18118})
P.ids[18118].watchRemoval=true
put("WARRIOR","Battle Shout","Buff",120,true,{6673,5242,6192,11549,11550,11551,25289})
put("WARRIOR","Rend","DoT",21,true,{772,6546,6547,6548,11572,11573,11574})
put("WARRIOR","Deep Wounds","DoT",12,true,{12721})
put("WARRIOR","Sunder Armor","Debuff",30,true,{7386,7405,8380,11596,11597})
put("WARRIOR","Mortal Strike","Debuff",10,true,{12294,21551,21552,21553})
put("WARRIOR","Demoralizing Shout","Debuff",30,true,{1160,6190,11554,11555,11556})
put("WARRIOR","Thunder Clap","Debuff",30,false,{6343,8198,8204,8205,11580,11581})
put("WARRIOR","Hamstring","Debuff",15,false,{1715,7372,7373})
put("WARRIOR","Taunt","Debuff",3,false,{355})
put("WARRIOR","Mocking Blow","Debuff",6,false,{694,7400,7402,20559,20560})
put("WARRIOR","Disarm","Debuff",10,true,{676})
put("WARRIOR","Challenging Shout","Debuff",6,true,{1161})
put("WARRIOR","Piercing Howl","Debuff",6,false,{12323})
put("DRUID","Innervate","Buff",20,true,{29166})
P.ids[14326].d=15 P.ids[14327].d=20
for _,v in ipairs(P.aura) do v.c=v.c or "COMMON" end
function P.showEffect(n)
 local val=P.db.visible[n]
 if val==nil then return not P.off[n] end
 return val
end
function P.buffEnabled(b)
 if P.excluded(b) then return false end
 local val=P.db.buffShow[b.n]
 if val==nil then return b.on end
 return val
end
function P.indexCD()
 P.cdLists={}
 local positions=P.db.itemPosition or {}
 for _,c in ipairs(P.classes) do
  local t={} P.cdLists[c]=t
  local saved=P.db.cdOrder and P.db.cdOrder[c]
  local used={}
  for _,v in ipairs(P.list) do
   if v.c=="COMMON" then
    used[v]=true
    if c=="COMMON" or positions[v.n]~=2 then table.insert(t,v) end
   end
  end
  for _,name in ipairs(saved or {}) do
   local v=P.by[name]
   if v and v.c==c and not used[v] then table.insert(t,v) used[v]=true end
  end
  -- Preserve manual positions and use catalog order within each group.
  for pass=1,2 do
   for _,v in ipairs(P.list) do
    if v.c==c and not used[v] and (v.talent and 2 or 1)==pass then table.insert(t,v) end
   end
  end
  if c~="COMMON" and c~="RACIAL" then
   for _,n in ipairs(P.db.cdOrder and P.db.cdOrder.RACIAL or {}) do
    local v=P.by[n]
    if v and v.c=="RACIAL" and not used[v] then table.insert(t,v) used[v]=true end
   end
   for _,v in ipairs(P.list) do
    if v.c=="RACIAL" and not used[v] then table.insert(t,v) end
   end
  end
  if c~="COMMON" then
   for _,v in ipairs(P.list) do
    if v.c=="COMMON" and positions[v.n]==2 then table.insert(t,v) end
   end
  end
 end
end

put("DRUID","Tiger's Fury","Buff",6,true,{5217,6793,9845,9846})
put("DRUID","Barkskin","Buff",15,true,{22812})
put("DRUID","Barkskin (Feral)","Buff",12,true,{51401,51451,51452})
put("DRUID","Enrage (Druid)","Buff",10,true,{5229})
P.bids[5229].b.selfOnly=true
P.bids[5229].b.noRefresh=true
P.bids[5229].b.baseDuration=10
put("DRUID","Enrage","Debuff",10,true,{5229})
P.ids[5229].selfPenalty=true
put("DRUID","Berserk","Buff",20,true,{45708})
P.buffByName.Berserk.selfOnly=true
P.buffByName.Berserk.noRefresh=true
P.buffByName.Berserk.baseDuration=20
P.buffByName.Berserk.tex=P.by.Berserk.tex
put("DRUID","Frenzied Regeneration","Buff",10,true,{22842,22895,22896})
put("DRUID","Nature's Grasp","Buff",45,true,{16689,16810,16811,16812,16813,17329})
put("PRIEST","Fade","Buff",10,true,{586,9578,9579,9592,10941,10942})
put("PRIEST","Inner Focus","Buff",0,true,{14751})
put("PRIEST","Ascendance","Buff",30,true,{52962})
put("PRIEST","Feedback","Buff",15,true,{13896,19271,19273,19274,19275})
put("PRIEST","Avatar","Buff",15,true,{51741})
put("PRIEST","Sun's Embrace","Buff",20,true,{46043,46044,46045,46046})
put("PRIEST","Spirit Walk","Buff",12,true,{52926})
put("PRIEST","Light of An'she","Debuff",9,true,{52949,52951,52953,52955,52957,52959})
P.buffByName["Inner Focus"].untilRemoved=true
P.buffByName.Enlighten.maxTargets=1
P.buffByName.Enlighten.baseDuration=1800
-- Secondary effects use the cast's registration without adding fake spellbook ranks.
for _,v in ipairs({{52963,52962},{51742,51741},{52950,52949},{52952,52951},{52954,52953},{52956,52955},{52958,52957},{52960,52959}}) do
 local t=P.bids[v[2]] and P.bids or P.ids
 t[v[1]]=t[v[2]]
end

put("MAGE","Arcane Rupture","Buff",8,true,{51949,51950,51951,51952,51953,51954})
P.buffByName["Arcane Rupture"].baseDuration=8
put("MAGE","Presence of Mind","Buff",0,true,{12043})
P.buffByName["Presence of Mind"].untilRemoved=true
put("MAGE","Arcane Power","Buff",15,true,{12042})
put("MAGE","Blast Wave","Debuff",6,true,{11113,13018,13019,13020,13021})
put("MAGE","Ice Block","Buff",10,true,{11958})
put("MAGE","Ice Barrier","Buff",60,true,{11426,13031,13032,13033})
-- Internal timer key only. Never send it as a spell ID.
put("MAGE","Icy Veins","Buff",60,true,{-11426})
local bonus=P.buffByName["Icy Veins"]
bonus.derived=true
for _,n in ipairs({"Ice Barrier","Icy Veins"}) do
 local b=P.buffByName[n]
 b.noRefresh=true b.tex=P.by[b.derived and "Cone of Cold" or "Ice Barrier"].tex
end

-- Absorption effects can end early. Mana Shield has no independent cooldown.
for _,name in ipairs({"Frost Ward","Fire Ward","Mana Shield"}) do
 local cd=P.by[name]
 local ids=cd and cd.ids or {1463,8494,8495,10191,10192,10193}
 put("MAGE",name,"Buff",cd and 30 or 60,true,ids)
 local b=P.buffByName[name]
 b.noRefresh=true
 b.tex=cd and cd.tex or "Interface\\Icons\\Spell_Shadow_DetectLesserInvisibility"
end

for i,id in ipairs({116,205,837,7322,8406,8407,8408,10179,10180,10181,25304}) do
 P.ids[id].d=math.min(9,5+math.floor(i/2))
end
for _,a in pairs(P.ids) do
 if a.n=="Frostbolt" or a.n=="Cone of Cold" then a.permafrost=true end
 if a.permafrost or a.n=="Frost Nova" or a.n=="Frostbite" or a.n=="Winter's Chill" or a.n=="Improved Blizzard" or a.n=="Chilled (Armor)" then
  a.frostEffect=true
 end
end

put("SHAMAN","Elemental Mastery","Buff",10,true,{16166})
put("SHAMAN","Ancestral Swiftness","Buff",0,true,{16188})
P.buffByName["Ancestral Swiftness"].untilRemoved=true
put("SHAMAN","Stormstrike","Buff",12,true,{17364})
-- Negative keys are internal settings keys until a client ID is available.
put("SHAMAN","Spirit Link","Buff",20,true,{-6001})
put("SHAMAN","Earthquake","Debuff",4,true,{-6002})
P.ids[-6002].tex=P.by.Earthquake.tex
for name,v in pairs(P.shamanTalents) do
 local b=P.buffByName[name]
 if b then
  b.tex=v.tex
  b.selfOnly=name=="Elemental Mastery" or name=="Ancestral Swiftness" or name=="Stormstrike"
 end
end
local earthquake=P.aura[table.getn(P.aura)]
function P.bindShaman(id,v,cast)
 if not id or id<=0 or not v or v~=P.shamanTalents[v.n] then return end
 if cast then
  if P.family[id] and P.family[id]~=v then return end
  P.family[id]=v
  if not v.ids[1] then v.ids[1]=id end
 end
 if P.ids[id] or P.bids[id] then return end
 local b=P.buffByName[v.n]
 if b then
  if b.ranks[1]<0 then b.ranks[1]=id end
  P.bids[id]={n=v.n,r=1,d=b.d,b=b}
 elseif v==P.by.Earthquake then
  if earthquake.ranks[1]<0 then earthquake.ranks[1]=id end
  P.ids[id]={n=v.n,k="Debuff",d=4,r=1,tex=v.tex}
 end
end
local checked={}
function P.shamanAura(id)
 if not id or id<=0 or P.bids[id] or P.ids[id] or checked[id] then return end
 checked[id]=true
 local n=P.localName(id)
 P.bindShaman(id,P.shamanTalents[n] or P.alias[n],false)
end

put("WARLOCK","Fel Domination","Buff",15,true,{18708})
P.buffByName["Fel Domination"].selfOnly=true
P.buffByName["Fel Domination"].noRefresh=true
-- Nightfall proc
put("WARLOCK","Shadow Trance","Buff",10,true,{17941})
P.buffByName["Shadow Trance"].selfOnly=true
P.buffByName["Shadow Trance"].noRefresh=true
P.buffByName["Shadow Trance"].baseDuration=10

-- Keep pet debuff identification separate from the player's display category.
put("WARLOCK","Power Overwhelming","Buff",10,true,{-7001})
P.powerBuff=P.buffByName[P.power.n]
P.powerBuff.petDebuff=true
P.powerBuff.noRefresh=true
P.powerBuff.baseDuration=10
P.powerBuff.tex=P.power.tex
function P.bindPower(id,cast)
 if not id or id<=0 then return end
 if cast then
  P.family[id]=P.power
  P.power.ids[1]=id
 end
 if P.powerBuff.ranks[1]<0 then P.powerBuff.ranks[1]=id end
 P.bids[id]={n=P.power.n,r=1,d=10,b=P.powerBuff}
end

put("WARLOCK","Unleashed Potential","Buff",20,true,{-7002})
P.potential=P.buffByName["Unleashed Potential"]
P.potential.noRefresh=true
P.potential.baseDuration=20
P.potential.tex="Interface\\Icons\\Spell_Shadow_ShadowPact"

-- Channel duration comes from the applied aura, independently of cooldown.
put("WARLOCK","Dark Harvest","Debuff",0,false,{-7003})
local harvestAura=P.aura[table.getn(P.aura)]
harvestAura.tex=P.harvest.tex
P.ids[-7003].tex=P.harvest.tex
function P.bindHarvest(id,cast)
 if not id or id<=0 or P.ids[id] then return end
 if cast then
  P.family[id]=P.harvest
  if not P.harvest.ids[1] then P.harvest.ids[1]=id end
 end
 if harvestAura.ranks[1]==-7003 then table.remove(harvestAura.ranks,1) P.ids[-7003]=nil end
 table.insert(harvestAura.ranks,id)
 local tex=P.iconById(id) or P.harvest.tex
 harvestAura.tex=tex
 P.ids[id]={n=P.harvest.n,k="Debuff",r=table.getn(harvestAura.ranks),tex=tex,watchRemoval=true}
end

local function warriorBuff(n,d,ids)
 put("WARRIOR",n,"Buff",d,true,ids)
 local b=P.buffByName[n]
 b.selfOnly=true b.noRefresh=true
end
warriorBuff("Shield Wall",10,{871})
warriorBuff("Retaliation",15,{20230})
warriorBuff("Recklessness",15,{1719})
warriorBuff("Last Stand",20,{12975})
warriorBuff("Bloodrage",10,{2687})
warriorBuff("Berserker Rage",10,{18499})
warriorBuff("Shield Block",5,{2565})
warriorBuff("Death Wish",30,{12328})
warriorBuff("Sweeping Strikes",30,{12292})
warriorBuff("Enrage",12,{12880,14201,14202,14203,14204})
warriorBuff("Flurry",12,{12966,12967,12968,12969,12970})
warriorBuff("Blood Craze",6,{16488,16490,16491})
-- Stun IDs differ from the player-facing Charge and Intercept spell IDs.
put("WARRIOR","Charge","Debuff",1,false,{7922})
put("WARRIOR","Intercept","Debuff",3,false,{20253,20614,20615})
put("WARRIOR","Concussion Blow","Debuff",5,true,{12809})
for _,id in ipairs({7922,20253,20614,20615,12809,676,355,694,7400,7402,20559,20560,1161}) do
 P.ids[id].watchRemoval=true
end

-- Resolve the applied Turtle aura separately from the weapon coating.
put("ROGUE","Corrosive Poison","Debuff",12,true,{-7101})
local corrosive=P.aura[table.getn(P.aura)]
local poisonNames={}
corrosive.tex="Interface\\Icons\\INV_Potion_19"
P.ids[-7101].tex=corrosive.tex
function P.bindCorrosive(id)
 if not id or id<=0 or P.ids[id] or poisonNames[id] then return end
 local name=P.localName(id)
 if name~=corrosive.n and name~="腐蚀毒药" and name~="腐蝕毒藥" then if name then poisonNames[id]=true end return end
 if corrosive.ranks[1]==-7101 then
  table.remove(corrosive.ranks,1) P.ids[-7101]=nil
  if P.db and P.db.fixed and P.db.fixed[-7101] then P.db.fixed[id]=P.db.fixed[id] or P.db.fixed[-7101] P.db.fixed[-7101]=nil end
 end
 table.insert(corrosive.ranks,id)
 corrosive.tex=P.iconById(id) or corrosive.tex
 P.ids[id]={n=corrosive.n,k="Debuff",r=table.getn(corrosive.ranks),d=12,tex=corrosive.tex,watchRemoval=true,maxStacks=5}
end

-- Rogue procs are learned from applied auras, not inferred from talent ownership.
local rogueNames,rogueMiss={},{}
local function rogueEffect(n,k,d,ids,group)
 put("ROGUE",n,k,d,true,ids)
 local buff=k=="Buff"
 local v=buff and P.buffByName[n] or P.aura[table.getn(P.aura)]
 v.tex=P.by[n] and P.by[n].tex or "Interface\\Icons\\Ability_Rogue_SliceDice"
 if buff then
  v.selfOnly=not group
  v.noRefresh=not group
  v.rogueDuration=true
 else
  for _,id in ipairs(ids) do P.ids[id].watchRemoval=true P.ids[id].tex=v.tex end
 end
 rogueNames[n]={v=v,d=d,buff=buff}
end
rogueEffect("Slice and Dice","Buff",9,{5171,6774})
rogueEffect("Evasion","Buff",15,{5277})
rogueEffect("Sprint","Buff",15,{2983,8696,11305})
rogueEffect("Ghostly Strike","Buff",7,{14278})
rogueEffect("Vanish","Buff",10,{1856,1857,11327,11329})
rogueEffect("Remorseless Attacks","Buff",40,{-7201})
P.buffByName["Remorseless Attacks"].tex="Interface\\Icons\\ability_fiegndead"
rogueNames.Remorseless=rogueNames["Remorseless Attacks"]
rogueEffect("Relentless Strikes","Buff",30,{-7202})
P.buffByName["Relentless Strikes"].tex="Interface\\Icons\\ability_warrior_decisivestrike"
P.buffByName["Relentless Strikes"].maxStacks=5
rogueEffect("Cold Blood","Buff",0,{14177})
P.buffByName["Cold Blood"].untilRemoved=true
rogueEffect("Adrenaline Rush","Buff",15,{13750})
rogueEffect("Ghostly Swiftness","Buff",5,{-7203},true)
P.buffByName["Ghostly Swiftness"].tex=P.by["Ghostly Strike"].tex
rogueEffect("Cloaked in Shadows","Buff",20,{-7204},true)
P.buffByName["Cloaked in Shadows"].tex="Interface\\Icons\\Ability_Rogue_EnvelopingShadows"
rogueEffect("Riposte","Debuff",6,{14251})
rogueEffect("Concussive Blows","Debuff",3,{5530})
rogueEffect("Smoke Bomb","Debuff",8,{-7210})
rogueEffect("Blinding Haze","Debuff",6,{-7211})
rogueEffect("Shadow of Death","Debuff",6,{-7212})
rogueEffect("Mark for Death","Debuff",8,{-7213})
rogueNames["Marked for Death"]=rogueNames["Mark for Death"]
for _,id in ipairs(P.by.Gouge.ids) do P.ids[id].watchRemoval=true end
function P.rogueAura(id,label)
 if not id or id<=0 or P.ids[id] or P.bids[id] or (not label and rogueMiss[id]) then return end
 local spell=P.family[id]
 local name=label or (spell and spell.c=="ROGUE" and spell.n) or P.localName(id)
 local spec=rogueNames[name]
 if not spec then if name then rogueMiss[id]=true end return end
 local v=spec.v
 local index=spec.buff and P.bids or P.ids
 local first=v.ranks[1]
 if first<0 then
  index[first]=nil table.remove(v.ranks,1)
  local fixes=spec.buff and P.db.buffFixed or P.db.fixed
  if fixes[first] then fixes[id]=fixes[id] or fixes[first] fixes[first]=nil end
 end
 table.insert(v.ranks,id)
 v.tex=v.n=="Ghostly Swiftness" and P.by["Ghostly Strike"].tex or P.iconById(id) or v.tex
 local a={n=v.n,k=v.k,d=spec.d,r=table.getn(v.ranks),tex=v.tex,watchRemoval=true}
 if spec.buff then a.b=v end
 index[id]=a
end
function P.rogueRank(n,tier)
 return math.max(0,math.min(n=="Elusiveness" and 2 or 3,tonumber(tier) or 0))
end
function P.sliceSeconds()
 local cp=P.cp and P.cpTime and GetTime()-P.cpTime<1 and P.cp or GetComboPoints()
 return (6+3*math.max(1,math.min(5,cp or 1)))*(1+.15*(P.sliceRank or 0))
end

local function raceBuff(n,d,id)
 local v=P.by[n]
 put("RACIAL",n,"Buff",d,true,id and {id} or v.ids)
 local b=P.buffByName[n]
 b.selfOnly=true b.noRefresh=true b.tex=v.tex b.races=v.races
 b.racialDuration=true
end
raceBuff("Perception",20)
raceBuff("Stoneform",8)
raceBuff("Quel'dorei Meditation",5,-7301)
raceBuff("Will of the Forsaken",3)
raceBuff("Blood Fury",15)
raceBuff("Berserking",10)
raceBuff("Exit Strategy",5,-7302)
put("RACIAL","War Stomp","Debuff",2,true,{20549})
P.ids[20549].watchRemoval=true
put("RACIAL","Blood Fury","Debuff",25,true,{23230})
P.ids[23230].selfPenalty=true
put("RACIAL","Fleeing","Debuff",5,true,{-7303})
local flee=P.aura[table.getn(P.aura)]
flee.tex=P.by["Exit Strategy"].tex
P.ids[-7303].tex=flee.tex P.ids[-7303].selfPenalty=true
function P.bindRace(n,id)
 n=P.aliasRace[n] or n
 local v=P.by[n]
 if not id or id<=0 then return n end
 if v and v.c=="RACIAL" then
  P.family[id]=v
  if not v.ids[1] then v.ids[1]=id end
 end
 local b=P.buffByName[n]
 local penalty=n=="Fleeing"
 if not penalty and (not b or b.c~="RACIAL") then return n end
 local t=penalty and flee or b
 local map=penalty and P.ids or P.bids
 if map[id] then return n end
 local first=t.ranks[1]
 if first<0 then
  local fixes=penalty and P.db.fixed or P.db.buffFixed
  if fixes[first] then fixes[id]=fixes[id] or fixes[first] fixes[first]=nil end
  table.remove(t.ranks,1)
  if not penalty then map[first]=nil end
 end
 table.insert(t.ranks,id)
 t.tex=P.iconById(id) or t.tex
 if penalty then
  map[id]={n=n,r=1,k="Debuff",d=5,selfPenalty=true,tex=t.tex}
 else
  map[id]={n=n,r=table.getn(t.ranks),d=b.d,b=b}
 end
 return n
end
function P.fleeID() return flee.ranks[1] end

local seals={}
local function seal(name,ids)
 put("PALADIN",name,"Buff",30,true,ids)
 local b=P.buffByName[name]
 b.seals=seals b.selfOnly=true b.noRefresh=true
 table.insert(seals,name)
end
seal("Seal of Righteousness",{21084,20287,20288,20289,20290,20291,20292,20293})
seal("Seal of the Crusader",{21082,20162,20305,20306,20307,20308})
seal("Seal of Justice",{20164})
seal("Seal of Light",{20165,20347,20348,20349})
seal("Seal of Wisdom",{20166,20356,20357})
seal("Seal of Command",{20375,20915,20918,20919,20920})
function P.bindSeal(n,id)
 if P.bids[id] or P.ids[id] then return end
 local b=P.buffByName[n]
 if not b then
  seal(n,{id})
  P.buffNames[n]=P.buffByName[n]
 elseif b.seals then
  table.insert(b.ranks,id)
  P.bids[id]={n=n,b=b,r=table.getn(b.ranks),d=b.d}
 end
end

-- Improved Lay on Hands procs have separate IDs from the instant heal.
put("PALADIN","Lay on Hands","Buff",120,true,{20233,20236})
P.buffByName["Lay on Hands"].procOnly=true
P.buffByName["Lay on Hands"].tex=P.by["Lay on Hands"].tex

-- Daybreak is a heal proc on the recipient. Bind only observed aura IDs.
put("PALADIN","Daybreak","Buff",30,true,{-7401})
local daybreak=P.buffByName.Daybreak
daybreak.procOnly=true
daybreak.tex="Interface\\Icons\\Spell_Holy_HealingAura"
put("PALADIN","Crusader Strike","Buff",30,true,{-7402})
local strike=P.buffByName["Crusader Strike"]
strike.procOnly=true strike.selfOnly=true strike.maxStacks=3
strike.tex="Interface\\Icons\\Spell_Holy_HolySmite"
put("PALADIN","Vengeance","Buff",30,true,{-7403})
local vengeance=P.buffByName.Vengeance
vengeance.procOnly=true vengeance.selfOnly=true vengeance.maxStacks=3
vengeance.tex="Interface\\Icons\\Ability_Racial_Avatar"
-- Vengeful Strikes grants the Holy Might aura.
put("PALADIN","Holy Might","Buff",20,true,{-7404})
local might=P.buffByName["Holy Might"]
might.procOnly=true might.selfOnly=true
might.tex="Interface\\Icons\\Spell_Holy_GreaterBlessingofKings"
local paladinProcs={["Holy Might"]=might,Vengeance=vengeance,Daybreak=daybreak,["Crusader Strike"]=strike}
put("PALADIN","Vindication","Debuff",10,true,{26017,67,26018})
local vindication=P.aura[table.getn(P.aura)]
vindication.tex="Interface\\Icons\\Spell_Holy_Vindication"
for _,id in ipairs(vindication.ranks) do
 P.ids[id].watchRemoval=true P.ids[id].tex=vindication.tex
end
-- Repent is a separate aura applied to immune targets.
P.ids[20066].watchRemoval=true
put("PALADIN","Repent","Debuff",20,true,{-7405})
local repent=P.aura[table.getn(P.aura)]
repent.tex=P.by.Repentance.tex
P.ids[-7405].tex=repent.tex
local bulwark=P.by["Bulwark of the Righteous"]
bulwark.tree="Protection"
put("PALADIN",bulwark.n,"Buff",bulwark.active,true,{-7406})
local shieldBuff=P.buffByName[bulwark.n]
shieldBuff.selfOnly=true shieldBuff.noRefresh=true shieldBuff.tex=bulwark.tex
paladinProcs[bulwark.n]=shieldBuff
local paladinMiss={}
function P.paladinAura(id)
 if not id or id<=0 or P.bids[id] or P.ids[id] or paladinMiss[id] then return end
 local name=P.family[id]==bulwark and bulwark.n or P.localName(id)
 if not name then return end
 if string.lower(name)=="bulwark of the righteous" then name=bulwark.n end
 if name=="Repent" then
  if repent.ranks[1]==-7405 then
   local fixes=P.db.fixed
   if fixes[-7405] then fixes[id]=fixes[id] or fixes[-7405] fixes[-7405]=nil end
   P.ids[-7405]=nil table.remove(repent.ranks,1)
  end
  table.insert(repent.ranks,id)
  repent.tex=P.iconById(id) or repent.tex
  P.ids[id]={n=name,k="Debuff",r=table.getn(repent.ranks),d=20,watchRemoval=true,tex=repent.tex}
  return
 end
 if name=="Vindication" then
  table.insert(vindication.ranks,id)
  P.ids[id]={n=name,k="Debuff",r=table.getn(vindication.ranks),d=10,watchRemoval=true,tex=P.iconById(id) or vindication.tex}
  return
 end
 local b=paladinProcs[name]
 if not b then paladinMiss[id]=true return end
 local first=b.ranks[1]
 if first<0 then
  local fixes=P.db.buffFixed
  if fixes[first] then fixes[id]=fixes[id] or fixes[first] fixes[first]=nil end
  P.bids[first]=nil table.remove(b.ranks,1)
 end
 table.insert(b.ranks,id)
 b.tex=b==shieldBuff and bulwark.tex or P.iconById(id) or b.tex
 P.bids[id]={b=b,n=b.n,d=b.d,r=table.getn(b.ranks)}
end

put("PALADIN","Holy Shield","Buff",10,true,{20925,20927,20928})
local holyShield=P.buffByName["Holy Shield"]
holyShield.selfOnly=true holyShield.noRefresh=true holyShield.maxStacks=4
holyShield.charges=true holyShield.tex=P.by["Holy Shield"].tex

put("DRUID","Aessina's Bloom","Buff",20,true,{-7501})
local bloom=P.buffByName["Aessina's Bloom"]
bloom.selfOnly=true bloom.procOnly=true
bloom.tex="Interface\\Icons\\Spell_Nature_HealingTouch"
-- Ancient Brutality
put("DRUID","Spirit of the Ancients","Buff",5,false,{-7502})
local spirit=P.buffByName["Spirit of the Ancients"]
spirit.selfOnly=true spirit.procOnly=true
spirit.tex="Interface\\Icons\\Ability_Druid_Bash"
put("DRUID","Sylvan Blessing","Buff",15,true,{-7503})
local sylvan=P.buffByName["Sylvan Blessing"]
sylvan.selfOnly=true sylvan.procOnly=true
sylvan.tex="Interface\\Icons\\Spell_Nature_Regeneration"
-- Omen of Clarity
put("DRUID","Clearcasting","Buff",15,true,{16870})
local clearcasting=P.buffByName.Clearcasting
clearcasting.selfOnly=true clearcasting.procOnly=true
clearcasting.tex="Interface\\Icons\\Spell_Shadow_ManaBurn"
put("DRUID","Nature's Grace","Buff",15,true,{-7504})
local grace=P.buffByName["Nature's Grace"]
grace.selfOnly=true grace.procOnly=true
grace.tex="Interface\\Icons\\Spell_Nature_NaturesBlessing"
-- Owlkin Frenzy has a 20s internal cooldown. Track only the active aura.
put("DRUID","Owlkin Frenzy","Buff",10,true,{-7505})
local owlkin=P.buffByName["Owlkin Frenzy"]
owlkin.selfOnly=true owlkin.procOnly=true
owlkin.tex="Interface\\Icons\\Spell_Nature_ForceOfNature"
-- Eclipse
put("DRUID","Arcane Eclipse","Buff",15,true,{-7506})
local arcaneEclipse=P.buffByName["Arcane Eclipse"]
arcaneEclipse.selfOnly=true arcaneEclipse.procOnly=true
arcaneEclipse.tex="Interface\\Icons\\Spell_Nature_StarFall"
put("DRUID","Nature Eclipse","Buff",15,true,{-7507})
local natureEclipse=P.buffByName["Nature Eclipse"]
natureEclipse.selfOnly=true natureEclipse.procOnly=true
natureEclipse.tex="Interface\\Icons\\Spell_Nature_AbolishMagic"
arcaneEclipse.exclusive={arcaneEclipse.n,natureEclipse.n}
natureEclipse.exclusive=arcaneEclipse.exclusive
local druidProcs={[natureEclipse.n]=natureEclipse,[arcaneEclipse.n]=arcaneEclipse,[owlkin.n]=owlkin,[grace.n]=grace,[clearcasting.n]=clearcasting,[bloom.n]=bloom,[spirit.n]=spirit,[sylvan.n]=sylvan}
function P.druidAura(id)
 if not id or id<=0 or P.bids[id] or P.ids[id] then return end
 local b=druidProcs[P.localName(id)]
 if not b then return end
 local first=b.ranks[1]
 if first<0 then
  local fixes=P.db.buffFixed
  if fixes[first] then fixes[id]=fixes[id] or fixes[first] fixes[first]=nil end
  P.bids[first]=nil table.remove(b.ranks,1)
 end
 table.insert(b.ranks,id)
 b.tex=P.iconById(id) or b.tex
 P.bids[id]={n=b.n,b=b,d=b.d,r=table.getn(b.ranks)}
end

put("DRUID","Feral Charge Effect","Debuff",4,true,{19675})
P.ids[19675].watchRemoval=true
P.ids[19675].tex=P.by["Feral Charge"].tex

-- Gale Winds
put("DRUID","Hurricane","Debuff",10,false,{16914,17401,17402})
for _,id in ipairs({16914,17401,17402}) do P.ids[id].watchRemoval=true end
