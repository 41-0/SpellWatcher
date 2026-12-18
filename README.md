# Spell Watcher

**Version 0.5.25 Alpha** | **WoW 1.12.1** | **Requires Nampower**

Spell Watcher tracks cooldowns, crowd control, buffs, and debuffs for Turtle WoW and related servers. Choose which spells to watch, assign sound alerts, and sync timers with party or raid members. In raids, you choose whose cooldowns appear.

## Installation

1. Exit the game. If you are upgrading, back up the old `SpellWatcher` folder, each character's `SpellWatcher.lua` under `WTF`, and any `Imports/SpellWatcher*.txt` files.
2. Install a recent [Nampower 4.x](https://github.com/brues-code/nampower) build. SuperWoW is optional.
3. Extract the `SpellWatcher` folder into `Interface/AddOns/`. Check that the resulting path is `Interface/AddOns/SpellWatcher/SpellWatcher.toc`.
4. Log in and left-click the minimap icon or type `/swatch`. Run `/swatch preview` to position your frames. Run it again to return to live tracking.

For best results, use the same version across your group. **One-time reset in 0.5.14 Alpha.** On first login, each character with settings from 0.5.13 or earlier starts with fresh defaults, including My Buffs enabled. Back up character settings before upgrading. Old profiles, custom spells and discovery records remain in `Imports/SpellWatcher.txt` and are not loaded. The new shared file is `Imports/SpellWatcher_v2.txt`. Settings saved after the reset persist across reloads and compatible updates.

## Commands and controls

| Command | Action |
| --- | --- |
| `/swatch` | Open settings. Use the mouse wheel or **Prev** and **Next** to change pages. |
| `/swatch preview` | Toggle sample data for enabled frames. |
| `/swatch raid` | Select raid members to track. |
| `/swatch buffs` | Report tracked buffs, display conditions, warning times, and the last detected buff. |
| `/swatch toggle` | Pause or resume tracking, frames, alerts, sync, and discovery. Right-clicking the minimap icon does the same. |
| `/swatch reset` | Reset frame, settings window, and minimap icon positions only. |
| `/swatch perf` | Start measuring activity. Run again to stop and print the results. |

Drag an unlocked frame to move it. Open **Appearance** to change its size, spacing, opacity or skin. Use **General** to show individual frames only in combat.

Left-click a player's speaker icon to toggle alerts. Shift-click to restore the inherited setting, or right-click to open **Sounds**. If alerts are silent, check **General > Master sound**.

Left-click a crowd control bar to target the mob when possible. Casting your own cooldowns and whispering requests to other players are disabled by default. Configure these actions on page 5 of **General**. In raids, only leaders and assistants can send requests.

## Cooldowns and group sync

Choose a class in **Cooldowns** and set **Self** and **Group** separately. The shared potion timer appears first by default. A question mark means the cooldown is unknown. A tilde indicates an estimate. Turn off **Unknown cooldowns** to hide spells you have not observed.

Spell Watcher reads your spellbook and cooldowns directly. Group members running the addon can share their learned spells and timers. For other members, Spell Watcher estimates cooldowns from observed casts. For example, it assumes a shared 30-minute cooldown for Retaliation, Recklessness, and Shield Wall on unsynced players. When the triggering cast is known and timers match, only the used ability is shown during the shared cooldown.

**Group Cooldowns** and **Group Debuffs** include members in your zone and nearby members across zone boundaries. When coordinates are available, the proximity threshold is 40 yards. Otherwise the addon uses an interaction distance check or, for unsynced party members without either API, visibility. Proximity does not guarantee spell range or line of sight. You can separate the group frames from your own in **General** or **Appearance**.

When sync is enabled, the addon sends zone identifiers, learned cooldowns, remaining times, target names, GUIDs, and selected effect and buff removal IDs to the group. Profiles and the discovery database stay local. Effects applied while tracking is paused may be missed.

## Crowd control and debuffs

**CCed Mobs** tracks crowd control across targets, including Scare Beast. The default minimum duration is 10 seconds. Use **Ignore Min.** to bypass it for a specific spell. **Crowd Controls** also lets you include CC on debuff frames.

In **Debuffs**, the class selector determines which spells you are editing. **Current target only** is the default. **All targets** groups damage-over-time effects by mob GUID and highlights the current target. If a mob dies or an effect ends while you are targeting something else, its timer may remain until the expected expiration.

Use **Fix** to override the duration of your own future casts by rank. Other players' durations come from observation or sync.

## Buffs and rebuffing

Use **Buffs > Settings > Debug buff expiration** or `/swatch buffdebug` to show tracked long buffs with up to 60 minutes remaining. This temporary display mode keeps the real countdown, filters, and normal rebuff restrictions. Toggle it again to stop. It defaults to off and resets on UI reload or logout.

**My Buffs** tracks registered buffs you cast on yourself or others. It is enabled by default for all classes. The frame disappears when there is nothing to show. **Buffs > Settings > Restore self buffs on load** is on by default. With Nampower's `GetPlayerAuraDuration`, Spell Watcher checks 32 player buff slots once after login, UI reload, or reactivation. It restores supported self-only effects such as Mage armors and Inner Focus. It skips effects that another player could have applied and never scans group members at startup. Disable this option to skip the scan. Buffs refreshed outside observation range may be missing.

In **Buffs**, use the second dropdown to choose **Short buffs**, **Long buffs**, or **Settings**.

| Type | When it appears |
| --- | --- |
| Short buffs, under 60 seconds | On the current target by default. Choose **All targets** to include other tracked recipients. Your own short buffs appear regardless of target. |
| Long buffs, 60 seconds or more | When expiring or missing. The warning window is the shorter of 20% of the original duration and the configured limit. The limits are 60 seconds in combat and 180 seconds out of combat. |

**Show short buffs on myself** and **Show long buffs on myself** are independent and enabled by default. Your own buffs stay separate from raid summaries. Players outside your group may become untrackable when you switch targets.

For long buffs in raids, choose **Off**, **My subgroup**, **All raid (Grouped)**, or **All raid (Individual)**. Grouped mode combines recipients by spell. Prayers, Gift of the Wild, and Arcane Brilliance are split by subgroup. Greater Blessings are split by class. Hover over a bar to see recipients and remaining times.

A long buff becomes **Missing** after a detected removal or its expected expiration. Dead recipients are hidden and checked again after resurrection. Right-click a missing entry to dismiss one recipient. Overwrites, range changes, and identical spell IDs from different casters can cause incorrect results.

**Shift + Left Click** attempts to recast an expiring or missing long buff out of combat. Hover first to check the recipient. Each click attempts one cast, using the usual mana and reagents. The timer updates when the addon detects the new application. Rebuffing requires a matching spellbook rank and a Nampower build that supports unit targeting with `CastSpellNoQueue`. Select **Disabled** under **Click to rebuff** to turn it off.

## Profiles and storage

| Location | Contents |
| --- | --- |
| `Imports/SpellWatcher_v2.txt` | Profiles, shared custom spells, discovery records, and client information for accounts using the same installation |
| Per-character SavedVariables | Active profile, local overrides, duration fixes, and individual raid preferences |

Use **Create** to capture your current settings. Enter a name before choosing **Duplicate** or **Rename**. **Apply** loads the selected profile and reloads the UI. Ordinary edits affect your character only. Confirm **Save profile** to update the selected shared profile. Other characters inherit changes at login or UI reload while retaining local overrides.

**Detach** keeps your settings and stops inheriting changes. **Reset overrides** restores the active profile or defaults.

**To reset the entire character**, open **General**, page 1, then choose **Reset to Defaults > Reset and reload**. This clears character settings, including legacy character-only spell entries, and detaches the profile. Shared profiles, spells, and discovery records remain intact.

If **Profiles** reports that Imports is unavailable, check Nampower's file functions and the existing shared file. Spell Watcher avoids overwriting an unreadable file. It rereads and verifies shared writes, but simultaneous edits from multiple clients can still conflict. Close the game before restoring a backup.

## Spell discovery

Discovery watches your casts and party casts by default. Raid and pet discovery start disabled. The addon queues up to 128 unknown spell IDs and processes them outside combat. Logging out, reloading the UI, or filling the queue can cause pending entries to be lost. Reopen **Discovery** after combat to refresh the list.

Choose **Review**, verify the category and base duration in seconds, then click **Register**. Newly discovered spells start hidden. Enable them on the relevant spell page. **Ignore** prevents future detection of that ID. **Delete** removes the candidate. Automatic detection may miss ranks, triggered effects, or internal spells.

## Performance and compatibility

The performance report counts events, periodic updates, target debuff scans, and outgoing messages. When `debugprofilestop` is available, it also reports average and peak time per periodic update. These measurements exclude event handlers and do not measure overall FPS.

Spell Watcher prioritizes Nampower GUIDs. If a buff application event is missing, it can match a recent cast against the target and spell ID. For older Nampower builds, it enables `NP_EnableSpellGoEvents` and `NP_EnableAuraCastEvents`. These settings remain enabled when paused because other addons may use them.

The interface is in English. Spell names may follow the client language. Spell data is provisional. Paladin Hand spells share settings with their corresponding Blessings when the spellbook matches a known ID or supported English name.

This alpha has passed simulated API tests. Live raid performance, patch differences, synchronization, triggered effects, rebuffing, and compatibility with other addons still need in-game testing. Start with a small group. Original Vanilla clients and older Nampower builds are unverified.

## Changes in 0.5.25

All six tracker frames hide automatically in rest areas. Turn on **General > Show frames while resting** on page 1 to keep your usual visibility rules there. Cooldown ready sounds remain muted either way. Tracking, synchronization, manual preview, the minimap button and settings remain available. Leaving the rest area restores the current timers.

## Changes in 0.5.24

While resting, My Cooldowns and Group Cooldowns are hidden and their ready alerts are muted. Tracking and synchronization continue. Leaving the rest area restores the current display without replaying skipped alerts. Buffs, debuffs, CC alerts and manual previews are unchanged.

## Changes in 0.5.22

On the first page of **General**, use **Enable frame snapping** to control automatic attachment when dragging ends. **Snap distance** accepts 1 to 32 UI pixels. Larger values make it easier to attach frames and align their edges. The defaults are on and 8 px. Hold Shift on release to skip snapping once.

Turning snapping off preserves attached groups. Use **Detach all** to separate them without changing their current positions. Merged frames keep their separate merge settings.

## Changes in 0.5.21

**General > Lock all frames** prevents dragging the six tracker frames. It defaults to off. Enable **Appearance > Allow dragging when locked** for a specific frame to make an exception. With the global lock off, all frames can be dragged. Existing layouts retain their previous drag permissions.

Merged pairs use the My frame's permission. Snapped children follow a moving parent. Locking only blocks direct dragging, so clicks, tooltips, the settings panel and the minimap button remain available.

## Changes in 0.5.20

- **Appearance > Show only active cooldowns** defaults to on for My Cooldowns and Group Cooldowns. Explicit settings are preserved. Each window can be configured separately.
- With active-only enabled, include learned class spells for yourself and additional class cooldowns of 30 seconds or more for the group. Explicit spell choices, dedicated group defaults, racial filters and raid selections still apply. Ready alerts use the same spell selection.
- Suppress shared lockouts of up to 2.5 seconds in active-only mode unless a spell has a registered cooldown that short.
- Added Druid Prowl for all three ranks. The local spellbook cooldown takes priority over the 10-second estimate. Group display defaults to off.

## Changes in 0.5.19

**Buffs > Settings > Highlight expiring buffs** is on by default. Visible buff rows keep their usual colors and gain a thin amber outline for the last 5 seconds of short buffs or 30 seconds of long buffs, capped at 20% of the duration. The outline turns orange during the final 3 seconds within that window. Missing buffs keep their red background. Effects that last until consumed are excluded. This setting does not change when buffs appear, rebuff eligibility or sounds.

## Changes in 0.5.17

- Class cooldowns now default to base spells followed by talent spells for both Self and Group. Existing manual orders, racial abilities and item positions are preserved. Use **Reset order** for a selected class to apply the new default.

## Changes in 0.5.16

- Reuse unchanged bar layouts, labels, group headings and ready or unknown cooldown icons. Update bar widths and countdowns at the existing refresh rate.
- Only inspect potion item metadata for recognized potion IDs. Cooldown changes use tracked bag slots. Inventory changes still trigger a scan.
- Share target name and death checks across all effects on that target.
- Settings from 0.5.15 are preserved. To compare performance, run `/swatch perf` before and after a similar encounter on each version. The timing values, when available, cover periodic updates only.

## Changes in 0.5.15

- Added Druid cooldowns, self buffs and debuffs, including Swiftmend, Feral Charge, Enrage and mutually exclusive Eclipse effects.
- Added optional Hurricane tracking for Gale Winds. Each affected enemy shares the remaining channel time. Aura loss clears that enemy and channel interruption clears the remaining entries.
- Some custom effects require English aura names for detection. Settings from 0.5.14 are preserved.

## Changes in 0.5.14

- Reset legacy character settings once and use a separate shared file. My Buffs starts enabled for every class.
- Expanded Paladin cooldowns, seals, talent effects and charge counters.
- Moved ten short control effects to Debuffs and enabled Challenging Roar and Challenging Shout debuffs by default.
- Updated Rogue icons and Hunter buff tracking, including Rapid Fire.

## Changes in 0.5.13

Added 11 racial cooldowns across 10 races. Choose RACIAL in the class menu to configure them. Group display defaults to off. Blood Fury and Exit Strategy track their buffs and penalties separately.

## Changes in 0.5.12

Expanded the Shaman, Warlock, Warrior and Rogue catalogs. Added shared cooldown handling, stack counters, and separate main-hand and off-hand enchant warnings. Channel effects default to hidden except for crowd control. Existing individual spell choices take priority.

## Changes in 0.5.11

Use Preview to arrange the timer frames. Drop a frame within 8 UI units of another visible edge to attach it. The stationary frame becomes the parent. Moving it carries all attached frames, including nested children. Drag a child to move its branch independently. Hold Shift when releasing to prevent attachment. General > Detach all clears links without moving frames. Links are saved with the layout. Empty frames retain their last dimensions. Automatic My/Group merging remains independent.

## Changes in 0.5.10

Countdowns now display whole seconds rounded down from 3 seconds onward. Below 3 seconds, timers show tenths and stay at or above 0.1 while active. Expiration times and alert thresholds are unchanged.

## Changes in 0.5.9

- Review built-in cooldowns and associated effects in [Spell coverage](SpellCoverage.md).
- Drag cooldowns into position and choose where shared item timers appear.
- Restore supported self buffs on load and preview expiration warnings with `/swatch buffdebug`.
- Expand Mage tracking, including absorption effects, Cold Snap, and frost talents.
- Remove Chastise from crowd control tracking.

## Changes in 0.5.8

Frost Armor, Ice Armor, and Mage Armor are enabled by default under Mage long buffs. Once a new armor is confirmed on you, it replaces the previous armor and clears its expiration or missing-buff warning. Hiding the new armor still clears the old warning.

## Changes in 0.5.7

The short lockout filter now covers potions and synced cooldowns too. Use `/swatch soundlog` to print the source of each sound played by Spell Watcher. Repeat the command to stop logging.

## Changes in 0.5.6

My Cooldowns still displays short lockouts such as wand Shoot. Timers of 2.5 seconds or less no longer trigger a ready sound unless the spell has a known cooldown that short. This check uses the full duration, so the last seconds of a longer cooldown still count.

## Changes in 0.5.5

Spell Watcher checks for Turtle-specific spells at startup. When it recognizes a Turtle-based client, it hides Power Infusion from Cooldowns, Buffs, and Sounds and suppresses its timers and alerts. Saved choices are preserved. If spell data is unavailable or inconclusive, the spell remains configurable and tracking still requires evidence of learning or use.

## Changes in 0.5.4

- **Druid** gained Tiger's Fury, Barkskin, Barkskin (Feral), Berserk, Frenzied Regeneration, and Nature's Grasp. Soothe Animal now defaults to visible. If an older setting hides it, enable it in **Debuffs**.
- **Rogue** gained Gouge and baseline Ghostly Strike with a 20-second cooldown. All built-in Rogue cooldowns default to visible under **Self**. Existing **Group** selections are preserved.
- **Priest** cooldowns and group defaults were updated for baseline, talent, and racial spells. Avatar uses spell ID 51741 and a 300-second cooldown. Inner Focus is a Discipline talent and stays visible until consumed. Champion spells are excluded.
- **Enlighten** tracks only the last confirmed recipient as a 30-minute buff. Switching recipients removes the old entry without marking it missing. It has no cooldown entry.
- Most built-in short buffs now default to visible. Persistent auras, discovery entries, and class-specific frame defaults retain their previous behavior. Explicit settings take priority.

## References

- [OctoWoW spell database](https://octowow.st/db/?spells=7.5) - class IDs 1, 2, 3, 4, 5, 7, 8, 9, and 11
- [OctoWoW Priest talents](https://octowow.st/talents/priest/)
- [Nampower events](https://github.com/brues-code/nampower/blob/main/EVENTS.md)
- [Nampower Lua functions](https://github.com/brues-code/nampower/blob/main/SCRIPTS.md)

### Mage cooldowns and buffs

The client supplies actual cooldowns for learned spells, including shorter Frost Nova cooldowns and early resets. Synced players report their own timers. For unsynced players, observing Cold Snap clears estimates for Frost Nova, Cone of Cold, Ice Block, Icicles, and Ice Barrier. Talent procs may still leave an estimate out of date.

Presence of Mind stays active until consumed or removed. Both Ice Barrier effects use the short buff display. Icy Veins uses the Cone of Cold icon and continues after Ice Barrier breaks. When the client identifies Icy Veins by name, Spell Watcher tracks it independently and can restore it on load. Otherwise, a fresh barrier on a detected Turtle client starts a 60-second estimate marked with ~. The estimate cannot detect early removal of Icy Veins.

Frost Ward and Fire Ward are enabled for your own cooldowns and hidden for group members by default. Mana Shield uses only the global cooldown. All three appear as short self buffs, disappear when depleted, and do not trigger missing-buff reminders.

Frost Nova applies an 8-second root with no slow. Improved Frost Nova changes its cooldown. Permafrost extends the slows from Frostbolt and Cone of Cold by one second per point when the client does not report a duration. Improved Blizzard, armor chills, Winter's Chill, and Frostbite require observed aura events. Frostbite is a separate 5-second root shown under Debuffs.

### Cooldown order

In **Cooldowns**, choose a class and drag a spell icon or name onto the desired row. The highlighted row shows its new position. Drop just above or below the list to move across pages. Release outside the drop zones to cancel. **Up** and **Down** also work. Your own and group icons share that class order. In **Cooldowns > Common**, choose **First** (default) or **Last** for Potion. This applies to all classes, including preview. **Reset order** restores only the selected class's order. Profiles include these preferences.

### Shaman shocks

Earth Shock, Flame Shock, and Frost Shock share a cooldown. Enable any combination of icons in Cooldowns. The first enabled, available entry in display order supplies the ready sound. The client reports talent-adjusted cooldowns directly. Unsynced estimates default to 6 seconds. Flame Shock damage over time and the Frost Shock slow retain their own timers.

### Shaman talents

Bloodlust shows separate timers for the caster (30 seconds) and each party recipient (6 seconds). The short party timer refreshes on observed applications. Ancestral Swiftness stays active until consumed or removed. Earthquake, Spirit Link, Lightning Strike, and secondary Bloodlust effects rely on client name resolution. Non-English clients may miss these effects.

### Warlock base spells

Death Coil and Howl of Terror default to visible for both self and group cooldowns. Curse of Doom, Shadow Ward, and Soul Fire default to self only. Death Coil and Curse of Doom appear under Debuffs. Howl of Terror is tracked as crowd control. Shadow Ward disappears when depleted. Soulstone Resurrection has a separate 30-minute cooldown, enabled for Self and disabled for Group by default. Using the stone starts the timer. Creating a stone does not. If the item is consumed, the timer uses the observed use time and survives UI reloads. Existing characters may need to enable My Buffs under General.

Power Overwhelming appears in My Buffs while its debuff is active on your current pet. It follows the short self-buff setting regardless of your target. The 14-second cooldown is separate from the 10-second pet effect. Detection depends on the client resolving the spell name.

Unleashed Potential appears once in My Buffs with a 20-second timer and a stack count from 1/3 to 3/3. Your own debuff takes priority. If only your pet has it, the bar follows your pet. This passive has no cooldown entry. Detection requires a recognizable aura name. When buff restoration is enabled, Warlocks also check up to 16 player debuff slots at login.

### Warrior

The catalog includes 29 cooldowns. Frequent attacks such as Mortal Strike, Execute, Whirlwind, and Shield Slam start hidden. Enable them separately under Cooldowns. Charge and Intercept stuns start hidden. Concussion Blow is a debuff. Intimidating Shout respects the minimum CC duration.

The Turtle defaults use the [class change notes](https://forum.turtlecraft.gg/viewtopic.php?t=15157) for Hamstring, Intervene, Pummel, and Protection talent changes. Exact values can vary by build. Intervene uses spellbook name detection. Intervene, Execute, and Concussion Blow rely on measured cooldowns or sync unless you enter an estimate for unsynced players. Bloodthirst is tracked as a cooldown. Enrage, Flurry, and Blood Craze appear on actual aura application.

### Temporary weapon enchants

Enable **Buffs → Long buffs → Weapon enchants (MH / OH)** and **Show long buffs on myself**. Both default to on. My Buffs shows one warning per enchanted hand, including Agitating, Dissolvent, and Corrosive Poison, sharpening stones, weightstones, and weapon oils. The timer uses the equipped weapon's remaining enchant time. The tooltip supplies the name where available. An unrecognized temporary enchant can appear as “Weapon enchant”. The original duration is estimated at a minimum of 30 minutes when unavailable. The normal warning caps and debug preview apply. These rows never apply items on click.

Corrosive Poison also has a separate 12-second enemy debuff under Rogue. It uses the target's reported stack count up to 5. Detection depends on recognizing the applied aura name. Coating a weapon alone does not start an enemy timer.

### Rogue

All Rogue cooldowns start enabled for Self. Cold Blood and Riposte start hidden for Group. Adrenaline Rush has a 180-second cooldown and a 15-second self buff.

- Slice and Dice uses the reported aura duration first. Without it, one to five recent combo points give 9, 12, 15, 18, or 21 seconds, increased by 15% per Improved Slice and Dice rank. Without a recent combo count the estimate uses one point.
- Improved Gouge adds 0.5 seconds per rank to the four-second fallback. Elusiveness reduces local Vanish and Blind estimates by 45 seconds per rank only if cooldown data is unavailable. Remote estimates do not infer another player's talents.
- Relentless Strikes displays up to five stacks. Cold Blood stays active until consumed or removed. Ghostly Swiftness and Cloaked in Shadows follow the short buff target filter and end on removal.
- Smoke Bomb is received as a buff and displayed under Debuffs for the current target and yourself. Riposte is a disarm. Concussive Blows appears under Debuffs.
- Client-specific effects use aura name matching where numeric IDs are unknown. Localized clients may miss these effects. Manual duration corrections take priority over estimates.

### Racial abilities

Choose RACIAL in the class menu under Cooldowns, Buffs, Debuffs, or Sounds. Self cooldowns default to on for learned abilities. Group cooldowns default to off. When enabled, they require a synced spell list or an observed cast. Racial cooldowns follow class spells and respect the potion position.

Blood Fury and Exit Strategy have independent self buffs and personal penalties. These penalties appear in My Debuffs even when changing targets. Their initial timers are estimated from the buff application until confirmed or removed. War Stomp appears under Debuffs. High Elf and Goblin entries depend on spell name resolution.

### Paladin

On Turtle clients, Hand of Sacrifice remains a buff and Greater Blessing of Sacrifice is hidden. Sacrifice has no cooldown entry. Seals are mutually exclusive short self buffs. The six built-in seals use 30 seconds when the aura duration is unavailable. Additional English spellbook entries beginning with “Seal of ” require a resolvable spell ID. Judgement and Hammer of Justice use measured cooldowns where available. Their estimates for unsynced players do not account for talents.

Of the eight added Paladin cooldowns, only Divine Protection starts enabled for Group. It is hidden for members whose synced spell list or observed casts confirm Divine Shield. Self selections are independent.
