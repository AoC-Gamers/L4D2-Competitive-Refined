# L4D2 Lag Compensation Manager

Provides lag compensation for entities in left 4 dead 2 (required enable sv_unlag).

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/fixes/l4d2_lagcomp_manager.smx` under `competitive/`.

Player commands include `sm_show_lagcomp_list`.

Public API files include [l4d2_lagcomp_manager.inc](scripting/include/l4d2_lagcomp_manager.inc).

Required providers declared by the SMX include `dhooks.ext`, `l4d2_lagcomp_manager.smx`, `sdktools.ext`.

The package includes [gamedata](gamedata/).

## Credits and source code

ProdigySim, A1m\`, Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_lagcomp_manager.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
