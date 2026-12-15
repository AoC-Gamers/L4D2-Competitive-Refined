# L4D2 Scoremod+

The next generation scoring mod.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2_hybrid_scoremod.smx` under `competitive/`.

Player commands include `sm_bonus`, `sm_damage`, `sm_health`, `sm_mapinfo`.

Public API files include [l4d2_hybrid_scoremod.inc](scripting/include/l4d2_hybrid_scoremod.inc).

Required providers declared by the SMX include `l4d2lib.smx`, `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Use only one hybrid scoring variant per profile. Both export the same `SMPlus_*` natives. This upstream file registers `l4d2_hybrid_scoremod_zone` as its library name. Check consumers that use `LibraryExists`.

## Credits and source code

Visor. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_hybrid_scoremod.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
