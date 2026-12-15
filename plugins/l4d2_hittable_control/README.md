# L4D2 Hittable Control

Allows for customisation of hittable damage values (and debugging).

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2_hittable_control.smx` under `competitive/`.

Public API files include [l4d2_hittable_control.inc](scripting/include/l4d2_hittable_control.inc).

Required providers declared by the SMX include `sdkhooks.ext`, `sdktools.ext`.

The package includes [gamedata](gamedata/).

## Credits and source code

Stabby, Visor, Sir, Derpduck, Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_hittable_control.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
