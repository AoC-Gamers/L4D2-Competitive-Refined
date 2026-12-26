# Player Statistics

**Obsolete in Refined.** The repository retains the source for historical reference. The default build and server ZIP exclude this plugin and its resources.

Use [Player Stats](../l4d2_player_stats/README.md). Remove the separate PlayStats load when migrating statistics and MVP reports.

[Changelog](CHANGELOG.md)

## Historical interface

Tracks statistics, even when clients disconnect. MVP, Skills, Accuracy, etc.

Player commands include `say_team`, `sm_acc`, `sm_ff`, `sm_mvp`, `sm_skill`, `sm_stats`, `sm_stats_auto`.

Admin commands include `statsreset`.

Public API files include [l4d2_playstats.inc](scripting/include/l4d2_playstats.inc).

Required providers declared by the SMX include `clientprefs.ext`, `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `confoglcompmod.smx`, `readyup.smx`.

## Credits and source code

Tabun, A1m\`. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_playstats.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
