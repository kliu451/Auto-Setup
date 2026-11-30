# Auto Setup

A WoW Forever addon that sets up a character's macros, action bars and keys by itself.
It supports Night Elf druids on the German client for now; other classes come later.
It was called Druide Makros up to version 1.6 (`/dmakros` still works). It creates a mouseover
macro for every druid spell as you learn it, adds the Night Elf racial Elunes Licht to
the spells that can crit, puts each macro on a fixed button on the bars of every form,
turns on Action Bars 2-5 and binds your keys. All of this happens on the first login.

| Keys | What they press |
|---|---|
| 1 2 3 4 5 Q E R F X C V | Action Bar 1, which changes with your form: 1-5 attacks, Q E R F control, X C V heals |
| Shift + the same keys | Action Bar 2: heals, cleanses, resurrection |
| Ctrl + the same keys | Action Bar 3: buffs, Cat and Bear extras |
| Alt + 1-5 | Bear, Cat, Travel, Moonkin, Aquatic Form |
| Alt + Q to V | Action Bar 4, free for your items and mounts |

Open the window with the druid button on the minimap or `/autosetup ui`. `/autosetup help`
lists all commands. `/autosetup keys undo` puts your old keys back.

## Releasing

Every tag that starts with `v` is published to CurseForge as a WoW Forever file:

```
git tag v1.7.0
git push origin v1.7.0
```

The workflow in `.github/workflows/release.yml` first runs the tests in `tests/` (a
simulated game API), then builds the zip with the BigWigs packager and uploads it.
Add the release notes to `CHANGELOG.md` before tagging; CurseForge shows them as the changelog.
`.github/workflows/test.yml` runs the same tests on every push.

Run the tests yourself with `pip install lupa` and `python -I tests/run_all.py`.

One-time setup:
1. `AutoSetup.toc` needs `## X-Curse-Project-ID: <your project id>`.
2. The repository needs the Actions secret `CF_API_KEY` with your CurseForge API token.
