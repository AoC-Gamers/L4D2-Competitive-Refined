# L4D2 Survivor Progress

**Obsolete in Refined.** The repository retains the source for historical reference. The default build and server ZIP exclude this plugin and its resources.

Use [Boss Percents](../l4d_boss_percent/README.md). Version 3.4.0 handles both `!cur` and `!current`. Remove the separate Current load and install the four Boss Percents translations.

[Changelog](CHANGELOG.md)

## Historical interface

`!current` and `!cur` privately show the progress of the leading living survivor, including bots. The percentage stays between 0 and 100. Only Versus adds `versus_boss_buffer`. In Coop, survivor progress and observed [boss spawns](../l4d_boss_percent/README.md) use the same navigation flow scale. It can decrease when the team retreats or the leader dies.

Refined uses `L4D_GetHighestFlowSurvivor()` to select the current leader. If the leader, navigation area or map flow is unavailable, the command reports that progress is unavailable. The plugin requires the game ConVar `versus_boss_buffer` at startup.

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

The repository retains [translations](translations/).

## Credits and source code

CanadaRox, Visor. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/current.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
