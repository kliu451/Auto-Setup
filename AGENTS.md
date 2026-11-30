# Handover: Auto Setup (WoW Forever addon)

Read this before changing anything. It records what the addon does, the decisions the
owner has already made, what is verified and what is still a guess.

## What it is

**Auto Setup** (the owner renamed it in 1.7; it was **Druide Makros** up to 1.6, which is where
the `"DM …"` internal ids come from). Folder/TOC/Lua file `AutoSetup`, slash `/autosetup`
(`/dmakros` kept as an alias), CurseForge project 1842310. Saved variables did not carry over
from the old name (WoW stores them per addon folder): a character's first login with Auto Setup
starts at `layoutVersion = 1`, so buttons left by Druide Makros are migrated. While the old
`DruideMakros` folder is still installed, Auto Setup only prints a warning and does nothing by
itself (both would place buttons).

A World of Warcraft **Forever** addon for a **Night Elf druid on the German client**.
It creates one mouseover macro per druid spell as the player learns it, adds the Night
Elf racial **Elunes Licht** (+10% crit, 15 s, 3 min cooldown) to spells that can crit,
places each macro on a fixed button on the bars of every form, turns on Action Bars 2–5
and binds 1–5 Q E R F X C V (plain, Shift, Ctrl, Alt) to the bars and forms. All of that
happens by itself on the first login (version 1.7+). It has a window (minimap button or
`/autosetup ui`) and slash commands (`/autosetup help`).

The owner writes in English but plays the German client: every spell name and macro
text stays German; chat messages and UI labels are English.

**Goal: all classes, druid first.** The owner wants this generalised to every class
later. The key binding and bar code is already class-neutral (see Generalising below);
macros and layout are druid-only for now.

## WoW Forever facts that matter

- Patch 1.60.1, TOC `## Interface: 16001`. AddOns folder: `World of Warcraft\_forever_\Interface\AddOns`.
- Classic-style gameplay (spell ranks, trainers), but the **modern (Mainline ~12.1.5) UI and
  API**, with the Midnight addon restrictions. So `C_SpellBook`, `C_Spell`, Edit Mode bars
  etc. exist; Classic-only globals may not (`GetSpellInfo` has a fallback).
- Macro names: 16 characters max. Bodies: 255 max. Nothing may touch macros, action
  bars or key bindings in combat (everything checks `InCombatLockdown()` and retries on
  `PLAYER_REGEN_ENABLED`).

## Files

| File | Purpose |
|---|---|
| `AutoSetup.lua` | The whole addon (~1601 lines) |
| `AutoSetup.toc` | `## Version: @project-version@` is filled in by the packager from the git tag |
| `tests/*.py` | Simulated WoW API (Python + `lupa`), see Tests |
| `.github/workflows/release.yml` | Tag `v*` → check CurseForge setup → run tests → BigWigs packager → CurseForge |
| `.github/workflows/test.yml` | Runs the tests on every push to `main` and on pull requests |
| `.pkgmeta` | Packager config; keeps tests and docs out of the zip |
| `CHANGELOG.md` | Shown on CurseForge; add an entry before every tag |

## How `AutoSetup.lua` is organised (top to bottom)

1. **Body builders**: `heal`, `help`, `dead`, `nuke`, `nukeAnyForm`, `harm`, `melee`, `bleed`,
   `plain`, `form`, `fixed`. Each returns the macro text for a spell.
2. **`MACROS`**: one entry per spell in learn order:
   `{ level, internal id, German spell name, builder, optional }`.
   *optional* = talent or replaced spell, never reported as missing.
3. **`LAYOUT`** (`LAYOUT_VERSION = 3`): internal id → action slots. **`OLD_LAYOUTS[v]`**: the
   slots of layout *v* (1 is partial, 2 is complete), only used by `MigrateLayout`.
   **`KEYS`, `KEY_BARS`, `FORM_KEYS`, `KEYS_VERSION`**: the key binding plan.
   **`OLD_BODIES`**: earlier default texts that get upgraded automatically if the player never edited them.
4. **`SHORT_NAMES` / `NAME`**: internal id → macro name in the game (the spell name,
   shortened for the 10 spells over 16 characters/bytes).
5. **`Sync(verbose, overwrite)`**: renames pre-1.3 "DM …" macros, upgrades `OLD_BODIES`,
   creates missing macros (character slots first, then account slots), lists spells that
   should be known but aren't in the spellbook.
6. **Bars**: `SlotContent`, `SlotFree`, `PutMacro`, `PlaceAll(explicit, force)`,
   `StopAutoPush` (sets the CVar `AutoPushSpellToActionBar` to 0),
   `ShowBars` (Action Bars 2–5 on), **keys**: `KeyPlan`, `SetupKeys`, `RefreshKeys`,
   `UndoKeys`, then `EnableBars`, `AutoSetup`, `DisableBars`.
7. **`RenameOwn`**: finds the player's own macros that cast a druid spell and renames them to
   that spell's macro name (deleting the addon's copy and taking over its buttons).
8. **`Dedupe(macros)`** and **`MigrateLayout`**: see Duplicates below.
9. **UI**: `CreateWindow` (actions left, spell list with status right), `RefreshWindow`,
   `ToggleWindow`, `CreateMinimapButton` (draggable, angle saved).
10. **Events and slash commands**: `PLAYER_LOGIN`, `SPELLS_CHANGED`, `PLAYER_REGEN_ENABLED`,
    `SPELL_PUSHED_TO_ACTIONBAR` and `UPDATE_SHAPESHIFT_FORMS` (both registered with `pcall`)
    → `Schedule()` (2 s debounce, waits for the end of combat) → first-login check → `Sync`
    → `AutoSetup` → `MigrateLayout` or `PlaceAll` → `Dedupe(false)` → `RefreshKeys`.

## Rules that must not break

- **Internal ids (`"DM Zorn"` …) never change.** They key `LAYOUT`, `OLD_LAYOUTS`,
  `OLD_BODIES`, `SHORT_NAMES` and the saved `placed` table, and identify pre-1.3 macros.
- **Never touch the player's own things**: items, mounts, other macros stay; a taken slot is
  reported, only `/autosetup bars force` overwrites. Exceptions the owner asked for: plain
  spell copies of managed spells, `/autosetup rename`, and the key bindings (set once,
  remembered in `db.keys.backup`, undoable).
- **After placing a button once, don't put it back** if the player moves it
  (`db.placed[id]`); only an explicit `/autosetup bars` does. Same for keys: a key the player
  rebinds is theirs (`RefreshKeys` and `UndoKeys` only touch keys still holding what we set),
  and Bars 2–5 are turned on once (`db.barsShown`).
- **First login does everything by itself** (owner's request, 1.7) unless the character has
  `barsEnabled == false` (`/autosetup bars off`). `/autosetup keys undo` sets `db.keys = false`,
  so keys are never set up again by themselves.
- **Changing the layout**: bump `LAYOUT_VERSION`, copy the current `LAYOUT` into
  `OLD_LAYOUTS[old version]`, and let `MigrateLayout` move existing buttons.
- **Changing the key plan**: bump `KEYS_VERSION` and make `SetupKeys`/`RefreshKeys` move only
  keys that still hold what we set.
- **Changing a default macro text**: add the old text to `OLD_BODIES[id]` so unedited macros
  upgrade by themselves.
- New macro names: 16 characters **and** 16 bytes max (umlauts are 2 bytes), unique.

## Macro rules (decided with the owner)

- Mouseover everywhere: friendly `[@mouseover,help,nodead][help,nodead][@player]`,
  enemy `[@mouseover,harm,nodead][]`, resurrection `[@mouseover,help,dead][help,dead]`.
- **Elunes Licht** only on spells whose direct hit or heal can crit:
  heals `/cast [combat] Elunes Licht` (not wasted on top-ups between fights);
  ranged damage `[@mouseover,harm,nodead][harm,nodead]`; melee `[harm,nodead]` (so the
  pull and the Ravage opener get it). Never on HoTs, DoTs, bleeds, buffs, crowd control, forms.
- Heals, buffs, cleanses: `/cancelform [form]`. Mondfeuer: `/cancelform [bonusbar:1/2/3]`
  (leave Cat/Bear, keep Moonkin).
- **Form macros have no `!`** (pressing again returns to caster form). Schleichen and Spurt
  keep `/cast !Katzengestalt` on purpose.
- Macro names are the spell names (owner's request), e.g. "Zorn", "Heil. Berührung".
- Macros use no `[mod]` conditions: the modifier keys belong to the key bindings.

## Keys (1.7)

Button *n* of a bar is key *n* of `1 2 3 4 5 Q E R F X C V`; one bar per modifier.

| Keys | Binding command | Bar / slots |
|---|---|---|
| plain | `ACTIONBUTTON1-12` | Action Bar 1, pages with the form (1–12, 73–120) |
| Shift | `MULTIACTIONBAR1BUTTON1-12` | Action Bar 2, slots 61–72 |
| Ctrl | `MULTIACTIONBAR2BUTTON1-12` | Action Bar 3, slots 49–60 |
| Alt + Q…V | `MULTIACTIONBAR3BUTTON6-12` | Action Bar 4, slots 30–36, free for the player's items |
| Alt + 1…5 (druid) | `SHAPESHIFTBUTTONn` | Bear/Dire Bear, Cat, Travel, Moonkin, Aquatic, found on the stance bar by spell name; an unknown form name gets the next free Alt key; a form not learned yet keeps Bar 4 button 1–5 |
| Action Bar 5 | none | slots 37–48, free |

Why this plan (the owner asked for a better scheme than plain 12 keys × 4 modifiers):
forms get keys without duplicating the stance bar (owner rule: forms are not placed);
the same key does the same job in every form; reactive buttons sit on Q E R F (hit without
looking); Shift (easiest modifier) is "save someone"; Alt+Q…V gives the player's own items keys.
Saved with `SaveBindings(CHARACTER_BINDINGS)`, so other characters keep their keys.
Q/E no longer strafe; the chat tells the player to hold the right mouse button with A/D.
Movement keys are not touched.

## Action bar layout 3

Bar 1 shows a different page per form. Bars 2–5 (slots 25–72) are the same in every form.

| Key | Caster 1–12 / Moonkin 109–120 | Cat 73–84 / Prowl 85–96 | Bear 97–108 | Bar 2, Shift (61–72) | Bar 3, Ctrl (49–60) |
|---|---|---|---|---|---|
| 1 | Zorn | Klaue | Zermalmen | Anregen | Mal der Wildnis |
| 2 | Mondfeuer | Krallenhieb | Aufschlitzen | Gelassenheit | Gabe der Wildnis |
| 3 | Sternenfeuer | Wilder Biss | Prankenhieb | Wiedergeburt | Dornen |
| 4 | Insektenschwarm | Zerfetzen | Demo. Gebrüll | Wiederbelebung | – |
| 5 | Hurrikan | Urtüml. Biss | Wutanfall | – | – |
| Q | Feenfeuer | Schreddern | Knurren | Vergiftung heil. → aufh. | Spurt |
| E | Wucherwurzeln | Verheeren | Hieb | Fluch aufheben | Ducken |
| R | Winterschlaf | Anspringen | Wilde Attacke | Baumrinde | Heraus. Gebrüll |
| F | Tier besänftigen | Schleichen | Rasende Regen. | Griff der Natur | – |
| X | Heil. Berührung | Mondfeuer | Mondfeuer | Schnelligkeit (NS + HB) | – |
| C | Verjüngung | Verjüngung | Verjüngung | Rasche Heilung | – |
| V | Nachwachsen | Nachwachsen | Nachwachsen | Wildwuchs | – |

Buttons 10–12 (X C V) are the owner's cross-form shortcuts; any other spell appears once
per visible set of bars. Forms are not placed (stance bar, Alt+1–5). Bars 4 and 5 hold
nothing of ours. Layout 2 (1.6) is in `OLD_LAYOUTS[2]`.

## Duplicates (`Dedupe`)

- A **plain spell** button is removed whenever that spell's macro is on any bar.
- An **extra copy of an addon macro** is removed only if every form that shows it also shows
  another copy (so a copy that's the only way to reach a spell in some form stays).
- Layout copies are never removed. Forms are skipped. Slots 13–24 are ignored.
- Runs plain-only after every placement, fully on "Remove duplicates" / `/autosetup clean`
  and once during `MigrateLayout`.

## Saved variables

- `AutoSetupDB` (account): `minimapAngle`, `hideMinimap`.
- `AutoSetupCharDB` (character): `barsEnabled` (nil = never decided → first-login setup),
  `placed` (internal id → true), `barsShown` (Bars 2–5 turned on once), `autoPushWas`
  (CVar value to restore), `layoutVersion`, `keys` (nil = not yet, false = undone,
  table `{ backup = {combo → old command or ""}, set = {combo → command we set}, version }`),
  `keysWanted` (keys requested in combat).

## Tests

```
pip install lupa
python -I tests/run_all.py        # -v prints every test's output
```

`tests/test_bars.py` holds the WoW API stubs the others reuse (now including key bindings,
the stance bar and the action bar toggles). `test_keys.py` and parts of `test_bars.py` and
`test_ui.py` **assert**; the older tests still mostly print results to read. The tests run
Lua 5.4; `test_keys.py` also passes on lupa's Lua 5.1 (`from lupa.lua51 import LuaRuntime`),
which is what WoW uses. Nothing has run in the real game yet.

## Unverified in the real game (treat as guesses until the owner confirms)

- German names: Wiederbelebung (Revive), Rasche Heilung, Schnelligkeit der Natur,
  Urtümlicher Biss, the Moonglade teleport. `/autosetup` lists spells it can't find.
- Whether Elunes Licht triggers the global cooldown, and whether it breaks Prowl.
- Whether Forever swaps Bar 1 for Prowl (85–96) and Moonkin (109–120), and supports `[bonusbar]`.
- The CVar `AutoPushSpellToActionBar`, the event `SPELL_PUSHED_TO_ACTIONBAR`,
  `BasicFrameTemplateWithInset` (fallback exists), `MAX_CHARACTER_MACROS`.
- Bars: `Settings.SetValue("PROXY_SHOW_ACTIONBAR_n", true)`, then `SetActionBarToggles`
  (+ `MultiActionBar_Update`) as fallback. Whether the bars appear without a `/reload`, and
  whether calling these from an addon causes taint ("action blocked") later.
- Keys: `SetBinding`/`SaveBindings(2)` from an addon under the Midnight rules;
  `GetShapeshiftFormInfo(i)` returning the spell id 4th; whether multi-bar keys work while the
  bar is hidden (we turn Bars 2–5 on, so it shouldn't matter); whether Alt (the default
  self-cast key) changes anything for our macros (they have explicit targets, so it shouldn't).
- Level-40 talent "Shifting Power": German name unknown, not in `MACROS`.

## Generalising to all classes (next, owner's goal)

- Class-neutral already: `KEYS`, `KEY_BARS`, `ShowBars`, `SetupKeys`/`RefreshKeys`/`UndoKeys`
  (`/autosetup keys` works on any class; a class without `FORM_KEYS` gets Alt+1–12 on Bar 4).
  Automatic setup still runs only for druids (`IsDruid()` gates).
- To add a class: move `MACROS`, `LAYOUT`, `OLD_*`, `SHORT_NAMES`, `FORMS` and the druid's
  `FORM_KEYS` into a per-class table (e.g. `CLASSES.DRUID = {...}`, ideally one file per class
  listed in the TOC), make the engine read `CLASSES[class]`, and replace `IsDruid()` with "has
  class data". Bar 1 pages per stance exist for warriors (stances), rogues (stealth) and priests
  (shadowform) too. The TOC notes, window texts and minimap icon are still druid-specific.

## Open items

1. **The owner's own macro "f" was not renamed by `/dmakros rename`** (now `/autosetup rename`). Waiting for the
   chat output of that command and the macro's text to find out why.
2. **CurseForge**: the packager side is verified. BigWigs packager `release.sh` maps interface
   `16???` to game type `forever`, so `## Interface: 16001` uploads as a Forever file with no
   extra config. The CurseForge project exists (ID 1842310, already in the TOC). Still
   waiting for the owner to add the Actions secret `CF_API_KEY` (CurseForge API token) to the
   GitHub repository https://github.com/kliu451/Auto-Setup (public, `main`). Then tag `v1.7.0`.
   The release workflow fails early with a clear message if the ID or secret is missing.
3. A German reference doc of every macro exists in the owner's Claude chat (claude.ai).
   It matches version 1.6 (layout 2), but agents outside that chat can't read it; this file and the code are
   the source of truth.

## Releasing

Update `CHANGELOG.md`, commit, then `git tag vX.Y.Z && git push origin main vX.Y.Z`.
The workflow tests, packages and uploads to CurseForge as a Forever file. Don't edit the
`## Version` line; the packager fills it from the tag.

## Sources used for spell data

- Druid spells by level: https://www.method.gg/wow-forever/all-class-spells/druid
- German names by level: https://conquestcapped.com/guides/de/wow-forever/wow-forever-druid-abilities/
- Night Elf racials: https://www.icy-veins.com/wow-forever/night-elf-race-guide
- Action slot numbers: https://warcraft.wiki.gg/wiki/Action_bar
- Macro API: https://warcraft.wiki.gg/wiki/API_CreateMacro, https://warcraft.wiki.gg/wiki/API_EditMacro
- Packager: https://github.com/BigWigsMods/packager (game type mapping in `release.sh`)
