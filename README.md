# Spell Watcher

**Version 0.5.8 Alpha** | **WoW 1.12.1** | **Requires Nampower**

Spell Watcher tracks cooldowns, crowd control, buffs, and debuffs for Turtle WoW and related servers. Choose which spells to watch, assign sound alerts, and sync timers with party or raid members. In raids, you choose whose cooldowns appear.

## Installation

1. Exit the game. If you are upgrading, back up the old `SpellWatcher` folder, each character's `SpellWatcher.lua` under `WTF`, and `Imports/SpellWatcher.txt` if it exists.
2. Install a recent [Nampower 4.x](https://github.com/brues-code/nampower) build. SuperWoW is optional.
3. Extract the `SpellWatcher` folder into `Interface/AddOns/`. Check that the resulting path is `Interface/AddOns/SpellWatcher/SpellWatcher.toc`.
4. Log in and left-click the minimap icon or type `/swatch`. Run `/swatch preview` to position your frames. Run it again to return to live tracking.

For best results, use the same version across your group. When upgrading from 0.4.5, existing character settings carry over. The redesigned **My Buffs** frame uses class defaults on its first run.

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

Drag an unlocked frame to move it. Open **Appearance** to change its size, spacing, opacity, skin, or position lock. Use **General** to show individual frames only in combat.

Left-click a player's speaker icon to toggle alerts. Shift-click to restore the inherited setting, or right-click to open **Sounds**. If alerts are silent, check **General > Master sound**.

Left-click a crowd control bar to target the mob when possible. Casting your own cooldowns and whispering requests to other players are disabled by default. Configure these actions on page 5 of **General**. In raids, only leaders and assistants can send requests.

## Cooldowns and group sync

Choose a class in **Cooldowns** and set **Self** and **Group** separately. The shared potion timer appears first when enabled. A question mark means the cooldown is unknown. A tilde indicates an estimate. Turn off **Unknown cooldowns** to hide spells you have not observed.

Spell Watcher reads your spellbook and cooldowns directly. Group members running the addon can share their learned spells and timers. For other members, Spell Watcher estimates cooldowns from observed casts. For example, it assumes a shared 30-minute cooldown for Retaliation and Shield Wall on unsynced players.

**Group Cooldowns** and **Group Debuffs** include members in your zone and nearby members across zone boundaries. When coordinates are available, the proximity threshold is 40 yards. Otherwise the addon uses an interaction distance check or, for unsynced party members without either API, visibility. Proximity does not guarantee spell range or line of sight. You can separate the group frames from your own in **General** or **Appearance**.

When sync is enabled, the addon sends zone identifiers, learned cooldowns, remaining times, target names, GUIDs, and selected effect and buff removal IDs to the group. Profiles and the discovery database stay local. Effects applied while tracking is paused may be missed.

## Crowd control and debuffs

**CCed Mobs** tracks crowd control across targets, including Scare Beast. The default minimum duration is 10 seconds. Use **Ignore Min.** to bypass it for a specific spell. **Crowd Controls** also lets you include CC on debuff frames.

In **Debuffs**, the class selector determines which spells you are editing. **Current target only** is the default. **All targets** groups damage-over-time effects by mob GUID and highlights the current target. If a mob dies or an effect ends while you are targeting something else, its timer may remain until the expected expiration.

Use **Fix** to override the duration of your own future casts by rank. Other players' durations come from observation or sync.

## Buffs and rebuffing

**My Buffs** tracks registered buffs you cast on yourself or others. It is enabled by default for Druids, Priests, Paladins, Mages, and Shamans. The frame disappears when there is nothing to show. Buffs applied before login or refreshed outside observation range may be missing.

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
| `Imports/SpellWatcher.txt` | Profiles, shared custom spells, discovery records, and client information for accounts using the same installation |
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

This alpha has passed Lua 5.0.3 syntax checks and simulated API tests. Live raid performance, patch differences, synchronization, triggered effects, rebuffing, and compatibility with other addons still need in-game testing. Start with a small group. Original Vanilla clients and older Nampower builds are unverified.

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
