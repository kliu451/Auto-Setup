# Handover: Druide Makros (WoW Forever addon)

Read this before changing anything. It records what the addon does, the decisions the
owner has already made, what is verified and what is still a guess.

## What it is

A World of Warcraft **Forever** addon for a **Night Elf druid on the German client**.
It creates one mouseover macro per druid spell as the player learns it, adds the Night
Elf racial **Elunes Licht** (+10% crit, 15 s, 3 min cooldown) to spells that can crit,
and places each macro on a fixed button on the bars of every form. It has a window
(minimap button or `/dmakros ui`) and slash commands (`/dmakros help`).

The owner writes in English but plays the German client: every spell name and macro
text stays German; chat messages and UI labels are English.

## WoW Forever facts that matter

- Patch 1.60.1, TOC `## Interface: 16001`. AddOns folder: `World of Warcraft\_forever_\Interface\AddOns`.
- Classic-style gameplay (spell ranks, trainers), but the **modern (Mainline ~12.1.5) UI and
  API**, with the Midnight addon restrictions. So `C_SpellBook`, `C_Spell`, Edit Mode bars
  etc. exist; Classic-only globals may not (`GetSpellInfo` has a fallback).
- Macro names: 16 characters max. Bodies: 255 max. Nothing may touch macros or action
  bars in combat (everything checks `InCombatLockdown()` and retries on `PLAYER_REGEN_ENABLED`).

## Files

| File | Purpose |
|---|---|
| `DruideMakros.lua` | The whole addon (~1,240 lines) |
| `DruideMakros.toc` | `## Version: @project-version@` is filled in by the packager from the git tag |
| `tests/*.py` | Simulated WoW API (Python + `lupa`), see Tests |
| `.github/workflows/release.yml` | Tag `v*` → run tests → BigWigs packager → CurseForge |
| `.pkgmeta` | Packager config; keeps tests and docs out of the zip |
| `CHANGELOG.md` | Shown on CurseForge; add an entry before every tag |

## How `DruideMakros.lua` is organised (top to bottom)

1. **Body builders**: `heal`, `help`, `dead`, `nuke`, `nukeAnyForm`, `harm`, `melee`, `bleed`,
   `plain`, `form`, `fixed`. Each returns the macro text for a spell.
2. **`MACROS`**: one entry per spell in learn order:
   `{ level, internal id, German spell name, builder, optional }`.
   *optional* = talent or replaced spell, never reported as missing.
3. **`LAYOUT`** (`LAYOUT_VERSION = 2`): internal id → action slots. **`OLD_LAYOUT`**: layout 1,
   only used by `MigrateLayout`. **`OLD_BODIES`**: earlier default texts that get upgraded
   automatically if the player never edited them.
4. **`SHORT_NAMES` / `NAME`**: internal id → macro name in the game (the spell name,
   shortened for the 10 spells over 16 characters/bytes).
5. **`Sync(verbose, overwrite)`**: renames pre-1.3 "DM …" macros, upgrades `OLD_BODIES`,
   creates missing macros (character slots first, then account slots), lists spells that
   should be known but aren't in the spellbook.
6. **Bars**: `SlotContent`, `SlotFree`, `PutMacro`, `PlaceAll(explicit, force)`,
   `EnableBars`, `DisableBars`, `StopAutoPush` (sets the CVar `AutoPushSpellToActionBar` to 0).
7. **`RenameOwn`**: finds the player's own macros that cast a druid spell and renames them to
   that spell's macro name (deleting the addon's copy and taking over its buttons).
8. **`Dedupe(macros)`** and **`MigrateLayout`**: see Duplicates below.
9. **UI**: `CreateWindow` (actions left, spell list with status right), `RefreshWindow`,
   `ToggleWindow`, `CreateMinimapButton` (draggable, angle saved).
10. **Events and slash commands**: `PLAYER_LOGIN`, `SPELLS_CHANGED`, `PLAYER_REGEN_ENABLED`,
    `SPELL_PUSHED_TO_ACTIONBAR` (registered with `pcall`, may not exist) → `Schedule()`
    (2 s debounce) → `Sync` → `MigrateLayout` or `PlaceAll` → `Dedupe(false)`.

## Rules that must not break

- **Internal ids (`"DM Zorn"` …) never change.** They key `LAYOUT`, `OLD_LAYOUT`,
  `OLD_BODIES`, `SHORT_NAMES` and the saved `placed` table, and identify pre-1.3 macros.
- **Never touch the player's own things**: items, mounts, other macros stay; a taken slot is
  reported, only `/dmakros bars force` overwrites. Exceptions the owner asked for: plain
  spell copies of managed spells, and `/dmakros rename`.
- **After placing a button once, don't put it back** if the player moves it
  (`db.placed[id]`); only an explicit `/dmakros bars` does.
- **Changing the layout**: bump `LAYOUT_VERSION`, move the current `LAYOUT` slots that change
  into `OLD_LAYOUT`, and let `MigrateLayout` move existing buttons.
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

## Action bar layout 2

Bar 1 shows a different page per form. Bars 2–5 (slots 25–72) are the same in every form.

| Slots | Bar | Buttons 1–9 | Buttons 10–12 |
|---|---|---|---|
| 1–12 | Bar 1, caster | Zorn, Mondfeuer, Sternenfeuer, Insektenschwarm, Hurrikan, Feenfeuer, Wucherwurzeln, Winterschlaf, Tier besänftigen | Heil. Berührung, Verjüngung, Nachwachsen |
| 109–120 | Bar 1, Moonkin | same as caster | same as caster |
| 73–84 / 85–96 | Bar 1, Cat / Cat + Prowl | Klaue, Schreddern, Krallenhieb, Zerfetzen, Wilder Biss, Urtüml. Biss, Verheeren, Anspringen, Schleichen | Mondfeuer, Verjüngung, Nachwachsen |
| 97–108 | Bar 1, Bear | Zermalmen, Prankenhieb, Aufschlitzen, Knurren, Demo. Gebrüll, Hieb, Wilde Attacke, Wutanfall, Rasende Regen. | Mondfeuer, Verjüngung, Nachwachsen |
| 61–72 | Bar 2 | Rasche Heilung, Wildwuchs, Schnelligkeit (NS + Heilende Berührung), Gelassenheit, Anregen, Wiedergeburt, Wiederbelebung, Vergiftung heil. → aufh. (same button), Fluch aufheben | free |
| 49–60 | Bar 3 | Mal der Wildnis, Gabe der Wildnis, Dornen, Griff der Natur, Baumrinde, Spurt, Ducken, Heraus. Gebrüll | free |

Forms are not placed: the stance bar has them. The owner wants buttons 10–12 as
cross-form shortcuts; any other button should appear once per visible set of bars.

## Duplicates (`Dedupe`)

- A **plain spell** button is removed whenever that spell's macro is on any bar.
- An **extra copy of an addon macro** is removed only if every form that shows it also shows
  another copy (so a copy that's the only way to reach a spell in some form stays).
- Layout copies are never removed. Forms are skipped. Slots 13–24 are ignored.
- Runs plain-only after every placement, fully on "Remove duplicates" / `/dmakros clean`
  and once during `MigrateLayout`.

## Saved variables

- `DruideMakrosDB` (account): `minimapAngle`, `hideMinimap`.
- `DruideMakrosCharDB` (character): `barsEnabled`, `placed` (internal id → true), `hinted`,
  `autoPushWas` (CVar value to restore), `layoutVersion`.

## Tests

```
pip install lupa
python -I tests/test_addon.py DruideMakros.lua
python -I tests/test_bars.py DruideMakros.lua
python -I tests/test_names.py DruideMakros.lua tests/test_bars.py
python -I tests/test_rename.py DruideMakros.lua tests/test_bars.py
python -I tests/test_ui.py DruideMakros.lua tests/test_bars.py
python -I tests/test_dupes.py DruideMakros.lua tests/test_bars.py
```

`tests/test_bars.py` holds the WoW API stubs the others reuse. The tests run real Lua
(5.4+, not WoW's 5.1) against stubs; they **fail only on Lua errors** and otherwise print
results to read. Adding assertions is a good next step. Nothing has run in the real game yet.

## Unverified in the real game (treat as guesses until the owner confirms)

- German names: Wiederbelebung (Revive), Rasche Heilung, Schnelligkeit der Natur,
  Urtümlicher Biss, the Moonglade teleport. `/dmakros` lists spells it can't find.
- Whether Elunes Licht triggers the global cooldown, and whether it breaks Prowl.
- Whether Forever swaps Bar 1 for Prowl (85–96) and Moonkin (109–120), and supports `[bonusbar]`.
- The CVar `AutoPushSpellToActionBar`, the event `SPELL_PUSHED_TO_ACTIONBAR`,
  `BasicFrameTemplateWithInset` (fallback exists), `MAX_CHARACTER_MACROS`.
- Level-40 talent "Shifting Power": German name unknown, not in `MACROS`.

## Open items

1. **The owner's own macro "f" was not renamed by `/dmakros rename`.** Waiting for the
   chat output of that command and the macro's text to find out why.
2. **CurseForge**: waiting for the owner to create the project and send the Project ID,
   create an API token, create the GitHub repository and add the Actions secret `CF_API_KEY`.
   Then add `## X-Curse-Project-ID: <id>` to the TOC, push, and tag `v1.6.0`.
3. A German reference doc of every macro exists in the owner's Claude chat (claude.ai).
   It matches version 1.6, but agents outside that chat can't read it; this file and the code are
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
- Packager: https://github.com/BigWigsMods/packager
