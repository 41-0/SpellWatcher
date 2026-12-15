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
put("DRUID","Soothe Animal","Debuff",15,true,{2908,8955,9901})
put("HUNTER","Aspect of the Pack","Buff",0,false,{13159})
put("HUNTER","Trueshot Aura","Buff",0,false,{19506})
put("HUNTER","Mend Pet","Buff",5,true,{136,3111,3661,3662,13542,13543,13544})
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
put("PALADIN","Hammer of Justice","CC",6,true,{853,5588,5589,10308})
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
put("PRIEST","Chastise","CC",2,true,{51478,51479,51480})
put("ROGUE","Rupture","DoT",0,true,{1943,8639,8640,11273,11274,11275})
put("ROGUE","Garrote","DoT",18,true,{703,8631,8632,8633,11289,11290})
put("ROGUE","Deadly Poison","DoT",12,true,{2818,2819,11353,11354,25349})
put("ROGUE","Expose Armor","Debuff",30,true,{8647,8649,8650,11197,11198})
put("ROGUE","Hemorrhage","Debuff",15,true,{16511,17347,17348})
put("ROGUE","Crippling Poison","Debuff",12,false,{3409,11201})
put("ROGUE","Wound Poison","Debuff",15,true,{13218,13222,13223,13224})
put("ROGUE","Mind-numbing Poison","Debuff",12,false,{5760,8692,11398})
put("ROGUE","Gouge","CC",4,true,{1776,1777,8629,11285,11286})
put("SHAMAN","Water Walking","Buff",600,true,{546})
put("SHAMAN","Water Breathing","Buff",600,true,{131})
put("SHAMAN","Earth Shield","Buff",600,true,{45526,45525,51525,51526})
put("SHAMAN","Bloodlust","Buff",0,true,{45509})
put("SHAMAN","Flame Shock","DoT",12,true,{8050,8052,8053,10447,10448,29228})
put("SHAMAN","Frost Shock","Debuff",8,false,{8056,8058,10472,10473})
put("SHAMAN","Earthbind","Debuff",5,false,{3600})
put("WARLOCK","Unending Breath","Buff",600,true,{5697})
put("WARLOCK","Detect Lesser Invisibility","Buff",600,true,{132})
put("WARLOCK","Detect Invisibility","Buff",600,true,{2970})
put("WARLOCK","Detect Greater Invisibility","Buff",600,true,{11743})
put("WARLOCK","Soulstone Resurrection","Buff",1800,false,{20707,20762,20763,20764,20765})
put("WARLOCK","Immolate","DoT",15,true,{348,707,1094,2941,11665,11667,11668,25309})
put("WARLOCK","Corruption","DoT",18,true,{172,6222,6223,7648,11671,11672,25311})
put("WARLOCK","Curse of Agony","DoT",24,true,{980,6217,11711,11712,11713})
put("WARLOCK","Curse of Doom","DoT",60,true,{603})
put("WARLOCK","Siphon Life","DoT",30,true,{18265,18879,18880,18881})
put("WARLOCK","Drain Soul","DoT",15,false,{1120,8288,8289,11675,51687})
put("WARLOCK","Drain Life","DoT",5,false,{689,699,709,7651,11699,11700})
put("WARLOCK","Drain Mana","DoT",5,false,{5138,6226,11703,11704})
put("WARLOCK","Curse of Weakness","Debuff",120,true,{702,1108,6205,7646,11707,11708})
put("WARLOCK","Curse of Recklessness","Debuff",120,true,{704,7658,7659,11717})
put("WARLOCK","Curse of the Elements","Debuff",300,true,{1490,11721,11722})
put("WARLOCK","Curse of Shadow","Debuff",300,true,{17862,17937})
put("WARLOCK","Curse of Tongues","Debuff",30,true,{1714,11719})
put("WARLOCK","Curse of Idiocy","Debuff",60,false,{1010})
put("WARLOCK","Enslave Demon","Debuff",300,false,{1098,11725,11726})
put("WARLOCK","Shadow Vulnerability","Debuff",12,false,{17800})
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
put("WARRIOR","Challenging Shout","Debuff",6,false,{1161})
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
 for _,c in ipairs(P.classes) do
  local t={} P.cdLists[c]=t
  for _,v in ipairs(P.list) do if v.c==c or v.c=="COMMON" then table.insert(t,v) end end
 end
end

put("DRUID","Tiger's Fury","Buff",6,true,{5217,6793,9845,9846})
put("DRUID","Barkskin","Buff",15,true,{22812})
put("DRUID","Barkskin (Feral)","Buff",12,true,{51401,51451,51452})
put("DRUID","Berserk","Buff",20,true,{45708})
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
