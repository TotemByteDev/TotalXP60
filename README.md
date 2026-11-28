# TotalXP60

Track XP, estimated kills, and quests to level 60 or your next level, with progress
and remaining views for WoW Forever. Use `/txp` for commands.

Level XP requirements and normal, equal-level solo mob XP follow
[Wowhead's Forever Experience Calculator](https://www.wowhead.com/forever/classicplus-experience-calculator-outro)
(checked November 28, 2026). Cumulative totals are derived from the per-level
requirements: level 59 to 60 requires **209,800 XP**, and level 1 to 60 requires
**4,084,700 XP**. Current-level views use the game's live `UnitXPMax` requirement.

Mob XP is `5 × level + 45`, with no additional multiplier: **340 XP** at level 59.
This baseline excludes rested XP, group adjustments, elites, and other bonuses.
Quest estimates use a separate configured average-reward curve, not sourced
per-quest rewards. The former `/txp scaling` toggle has been removed; existing
saved settings retain other preferences and frame position.

## Releases

Pushing a version tag matching `v*` runs `.github/workflows/release.yml`.
BigWigs Packager builds the addon ZIP, uploads it to CurseForge project **1832340**,
and creates a GitHub release with the ZIP attached and notes from `CHANGELOG.md`.
Ordinary branch pushes and pull requests do not publish anything.

The workflow uses the existing `CF_API_TOKEN` repository secret and GitHub's
automatic `GITHUB_TOKEN` with `contents: write` permission.

Before each release, update `CHANGELOG.md` with only that version's player-facing
notes. Previous notes remain in Git history and published releases.

When ready to publish, commit and push the intended changes to `main`, then create
and push **one annotated tag**. For example:

```sh
git switch main
git pull --ff-only origin main
git tag -a v1.2.0 -m "Release v1.2.0"
git push origin v1.2.0
```

Choose the tag for the intended release channel:

| Example tag | CurseForge channel | GitHub release |
| --- | --- | --- |
| `v1.2.0` | Release | Stable release |
| `v1.2.0-beta.1` | Beta | Prerelease |
| `v1.2.0-alpha.1` | Alpha | Prerelease |

Packager detects `alpha` or `beta` in the tag automatically. Use a new version tag
for each upload. Keep `@project-version@` in the source TOC; packaging replaces it
with the tagged version. Check the **Package and release** workflow in GitHub
Actions after pushing a tag.

### WoW Forever compatibility

The addon supports WoW Forever only, with TOC interface `16001`. Publishing explicitly targets
**WoW Forever** using `-g forever`, which BigWigs Packager v2.7.0 supports. It selects
interface **16001** (game version **1.60.1**) for the packaged TOC and upload.

The package directory is `TotalXP60`. Repository dotfiles/directories are excluded
automatically; `.pkgmeta` also excludes this README and the `assets/` directory.
The original CurseForge project image is in `assets/project-icon.png` and is uploaded
separately through CurseForge project settings. The packaged `Media/Icon.tga` is a
128 × 128 texture used for the in-game AddOns-list icon.

References: [Packager documentation](https://github.com/BigWigsMods/packager/tree/v2.7.0),
[GitHub Actions workflow](https://github.com/BigWigsMods/packager/wiki/GitHub-Actions-workflow),
and [PackageMeta format](https://github.com/BigWigsMods/packager/wiki/Preparing-the-PackageMeta-File).
