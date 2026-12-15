# [L4D2] Allow CS weapons on every map.

Force weapon spawners to ignore the 'no_cs_weapons' KeyValue, allowing for CS weapons on every map.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2_allow_cs_weapons.smx` under `competitive/`.

Required providers declared by the SMX include `dhooks.ext`, `sdkhooks.ext`, `sdktools.ext`.

The package includes [gamedata](gamedata/).

## Credits and source code

Sir. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_allow_cs_weapons.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
