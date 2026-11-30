# Druide Makros

A WoW Forever addon for Night Elf druids on the German client. It creates a mouseover
macro for every druid spell as you learn it, adds the Night Elf racial Elunes Licht to
the spells that can crit, and puts each macro on a fixed button on the bars of every form.

Open it with the druid button on the minimap or `/dmakros ui`. `/dmakros help` lists all commands.

## Releasing

Every tag that starts with `v` is published to CurseForge as a WoW Forever file:

```
git tag v1.7.0
git push origin v1.7.0
```

The workflow in `.github/workflows/release.yml` first runs the tests in `tests/` (a
simulated game API), then builds the zip with the BigWigs packager and uploads it.
Add the release notes to `CHANGELOG.md` before tagging; CurseForge shows them as the changelog.

One-time setup:
1. `DruideMakros.toc` needs `## X-Curse-Project-ID: <your project id>`.
2. The repository needs the Actions secret `CF_API_KEY` with your CurseForge API token.
