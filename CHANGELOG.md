# v0.0.1-beta.2

## Fixed

- Corrected cumulative XP values for levels 42–59 using Wowhead's Forever XP table.
- Fixed level 59 → 60 to require 209,800 XP. Total XP from level 1 to 60 remains 4,084,700.
- Corrected normal, equal-level solo mob XP estimates to use `5 × level + 45`, removing the previous 0.89 multiplier.

## Changed

- TotalXP60 now supports WoW Forever only.
- Removed `/txp scaling`. Existing display preferences and frame position are preserved.
- Updated estimate explanations in the tooltip and `/txp info`.

## Added

- Added an icon to WoW's AddOns list.
