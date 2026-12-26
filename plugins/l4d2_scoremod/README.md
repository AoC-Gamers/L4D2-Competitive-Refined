# L4D2 Scoremod

**Obsolete in Refined.** The repository retains the source for historical reference. The default build and server ZIP exclude this plugin and its resources.

Use [Scoremod+](../l4d2_hybrid_scoremod/README.md). Replace the standalone load with `optional/l4d2_hybrid_scoremod.smx` and set `confogl_addcvar smplus_mode 0` for legacy health scoring.

[Changelog](CHANGELOG.md)

## Historical interface

L4D2 Custom Scoring System (Health Bonus).

Player commands include `say`, `say_team`, `sm_health`.

Public API files include [l4d2_scoremod.inc](scripting/include/l4d2_scoremod.inc).

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `l4d2lib.smx`.

## Credits and source code

CanadaRox, ProdigySim. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_scoremod.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
