SpellWatcher={classes={"DRUID","HUNTER","MAGE","PALADIN","PRIEST","ROGUE","SHAMAN","WARLOCK","WARRIOR"},
list={},by={},aura={},ids={},rows={},cd={},timers={},peers={},book={},owners={},frames={}}
local P=SpellWatcher
function P.add(c,n,sec,on)
 if P.by[n] then return end
 local i=table.getn(P.list)+1
 -- Preserve the existing default tones after retiring the eighth rogue entry.
 if P.by["Adrenaline Rush"] then i=i+1 end
 if P.retiredSacrifice then i=i+1 end
 local s={c=c,n=n,sec=sec,on=on,i=i}
 P.by[n]=s table.insert(P.list,s)
end
local function group(c,t)
 for _,v in ipairs(t) do P.add(c,v[1],v[2],v[3]) end
end
group("DRUID",{{"Rebirth",1800,1},{"Innervate",360,1},{"Tranquility",1800,1},{"Berserk",0,1},{"Barkskin (Feral)",0,1},{"Barkskin",0},{"Nature's Swiftness",180,1},{"Frenzied Regeneration",0,1},{"Dash",300}})
group("HUNTER",{{"Feign Death",30,1},{"Deterrence",300,1},{"Freezing Trap",0}})
group("MAGE",{{"Ice Block",300,1},{"Cold Snap",600,1},{"Counterspell",30,1},{"Evocation",0,1}})
group("PALADIN",{{"Divine Shield",300,1},{"Lay on Hands",0,1},{"Blessing of Protection",300,1},{"Divine Intervention",0}})
group("PRIEST",{{"Desperate Prayer",600,1},{"Power Infusion",180,1},{"Inner Focus",180,1},{"Psychic Scream",30}})
group("ROGUE",{{"Vanish",300,1},{"Evasion",300,1},{"Kick",10},{"Blind",300,1},{"Preparation",600,1},{"Sprint",300},{"Adrenaline Rush",180,1}})
group("SHAMAN",{{"Reincarnation",0,1},{"Earth Shock",6},{"Mana Tide Totem",0}})
group("WARLOCK",{{"Soulstone Resurrection",1800,1},{"Death Coil",120},{"Spell Lock",0}})
group("WARRIOR",{{"Shield Wall",0,1},{"Last Stand",0,1},{"Challenging Shout",0},{"Pummel",10},{"Shield Bash",12}})
function P.effect(n,k,ids,d,c)
 local e={n=n,k=k,ranks=ids,c=c} table.insert(P.aura,e)
 for i,id in ipairs(ids) do P.ids[id]={n=n,k=k,r=i,d=d and d[i]} end
end
local a=P.effect
a("Entangling Roots","Root",{339,1062,5195,5196,9852,9853},{12,15,18,21,24,27})
a("Polymorph","CC",{118,12824,12825,12826},{20,30,40,50})
a("Sap","CC",{6770,2070,11297},{25,35,45})
a("Hibernate","CC",{2637,18657,18658},{20,30,40})
a("Shackle Undead","CC",{9484,9485,10955},{30,40,50})
a("Freezing Trap","CC",{3355,14308,14309},{10,15,20})
a("Banish","CC",{710,18647},{20,30})
a("Fear","CC",{5782,6213,6215},{10,15,20})
a("Blind","CC",{2094},{10})
a("Seduction","CC",{6358},{15})
a("Repentance","Debuff",{20066},{6},"PALADIN")
a("Mind Control","CC",{605,10911,10912})
a("Kidney Shot","Debuff",{408,8643},nil,"ROGUE")
a("Cheap Shot","Debuff",{1833},{4},"ROGUE")
a("Frost Nova","Root",{122,865,6131,10230},{8,8,8,8})
a("Rupture","DoT",{1943,8639,8640,11273,11274,11275})
a("Corruption","DoT",{172,6222,6223,7648,11671,11672,25311})
a("Moonfire","DoT",{8921,8924,8925,8926,8927,8928,8929,9833,9834,9835})
a("Shadow Word: Pain","DoT",{589,594,970,992,2767,10892,10893,10894,25367})
a("Sunder Armor","Armor",{7386,7405,8380,11596,11597})
a("Expose Armor","Armor",{8647,8649,8650,11197,11198})
a("Mortal Strike","Healing",{12294,21551,21552,21553})
P.skins={
 {"Modern",.17,.84,.84,"Interface\\TargetingFrame\\UI-StatusBar",.93},
 {"Minimal",.69,.76,.83,"Interface\\Buttons\\WHITE8X8",.72},
 {"Classic",1,.75,.28,"Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar",.96},
 {"Dark Fantasy",.93,.37,.23,"Interface\\TargetingFrame\\UI-StatusBar",1}}
-- Fallback art for observers who do not have the spell in their own book.
local art={
 DRUID={"Spell_Nature_Reincarnation","Spell_Nature_Lightning","Spell_Nature_Tranquility","Ability_Druid_ChallangingRoar","Spell_Nature_StoneClawTotem","Spell_Nature_StoneClawTotem","Spell_Nature_RavenForm","Ability_BullRush","Ability_Druid_Dash"},
 HUNTER={"Ability_Rogue_FeignDeath","Ability_Whirlwind","Spell_Frost_ChainsOfIce"},
 MAGE={"Spell_Frost_Frost","Spell_Frost_WizardMark","Spell_Frost_IceShock","Spell_Nature_Purge"},
 PALADIN={"Spell_Holy_DivineIntervention","Spell_Holy_LayOnHands","Spell_Holy_SealOfProtection","Spell_Nature_TimeStop"},
 PRIEST={"Spell_Holy_Restoration","Spell_Holy_PowerInfusion","Spell_Frost_WindWalkOn","Spell_Shadow_PsychicScream"},
 ROGUE={"Ability_Vanish","Spell_Shadow_ShadowWard","Ability_Kick","Spell_Shadow_MindSteal","Spell_Shadow_AntiShadow","Ability_Rogue_Sprint","Spell_Shadow_ShadowWordDominate","Ability_Warrior_PunishingBlow"},
 SHAMAN={"Spell_Nature_Reincarnation","Spell_Nature_EarthShock","Spell_Frost_SummonWaterElemental"},
 WARLOCK={"Spell_Shadow_SoulGem","Spell_Shadow_DeathCoil","Spell_Shadow_MindRot"},
 WARRIOR={"Ability_Warrior_ShieldWall","Spell_Holy_AshesToAshes","Ability_BullRush","INV_Gauntlets_04","Ability_Warrior_ShieldBash"}}
local index={}
for _,s in ipairs(P.list) do
 index[s.c]=(index[s.c] or 0)+1
 s.tex="Interface\\Icons\\"..art[s.c][index[s.c]]
end
local icons={"Spell_Nature_StrangleVines","Spell_Nature_Polymorph","Ability_Sap","Spell_Nature_Sleep","Spell_Nature_Slow","Spell_Frost_ChainsOfIce","Spell_Shadow_Cripple","Spell_Shadow_Possession","Spell_Shadow_MindSteal","Spell_Shadow_MindSteal","Spell_Holy_PrayerOfHealing","Spell_Shadow_ShadowWordDominate","Ability_Rogue_KidneyShot","Ability_CheapShot","Spell_Frost_FrostNova","Ability_Rogue_Rupture","Spell_Shadow_AbominationExplosion","Spell_Nature_StarFall","Spell_Shadow_ShadowWordPain","Ability_Warrior_Sunder","Ability_Warrior_Riposte","Ability_Warrior_SavageBlow"}
for i,v in ipairs(P.aura) do
 for _,e in pairs(P.ids) do if e.n==v.n then e.tex="Interface\\Icons\\"..icons[i] end end
end
table.insert(P.classes,"COMMON")
P.add("COMMON","Potion",120,1)
-- Keep existing tone indices while displaying Potion before class spells.
table.insert(P.list,1,table.remove(P.list))
P.by.Potion.tex="Interface\\Icons\\INV_Potion_54"
P.potions={}
for _,id in ipairs({118,858,929,1710,3928,13446,2455,3385,3827,6149,13443,13444,2456,2459,3387,5631,5633,5634,6048,6049,6050,6051,6052,9030,9172,12190,13442,13455,13456,13457,13458,13459,13460,13461,13462,18253,18841,18839,20002,20008}) do P.potions[id]=true end
for _,e in ipairs(P.aura) do
 e.ranks={}
 for id,a in pairs(P.ids) do if a.n==e.n then e.ranks[a.r]=id e.tex=a.tex end end
end
