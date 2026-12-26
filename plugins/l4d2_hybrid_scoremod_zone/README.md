# L4D2 Scoremod+ (standalone Zone)

**Obsolete in Refined.** The repository retains the source for historical reference. The default build and server ZIP exclude this plugin and its resources.

Use [Scoremod+](../l4d2_hybrid_scoremod/README.md). Replace the standalone load with `optional/l4d2_hybrid_scoremod.smx` and set `confogl_addcvar smplus_mode 2` for Zone scoring.

[Changelog](CHANGELOG.md)

## Historical interface

Player commands include `sm_bonus`, `sm_damage`, `sm_health`, `sm_mapinfo`.

Required providers declared by the SMX include `l4d2lib.smx`, `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

The archived [Zone include](scripting/include/l4d2_hybrid_scoremod_zone.inc) declares six bonus natives. This implementation registered the same `l4d2_hybrid_scoremod` library name as Scoremod+ and lacked the snapshot API.

## Credits and source code

Visor, Sir. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_hybrid_scoremod_zone.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
