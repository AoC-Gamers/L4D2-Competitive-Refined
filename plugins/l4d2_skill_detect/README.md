# Skill Detection (skeets, crowns, levels)

**Obsolete in Refined.** The repository retains the source for historical reference. The default build and server ZIP exclude this plugin and its resources.

Use [Player Skills](../l4d2_player_skills/README.md). Migrate skill event consumers to the Player Skills API.

[Changelog](CHANGELOG.md)

## Historical interface

Detects and reports skeets, crowns, levels, highpounces, etc.

Public API files include [l4d2_skill_detect.inc](scripting/include/l4d2_skill_detect.inc).

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

The repository retains [translations](translations/).

## Credits and source code

Tabun. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_skill_detect.sp).

Lechuga and AoC-Gamers contributed the [AoC adaptation at revision 0c38a0de](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/blob/0c38a0de748389822988fa20d13ff1f65e3e7fdc/addons/sourcemod/translations/es/l4d2_skill_detect.phrases.txt).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
