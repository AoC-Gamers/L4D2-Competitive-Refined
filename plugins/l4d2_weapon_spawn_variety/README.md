# [L4D/2] T1 Weapon Spawn Variety

SMG/T1 shotgun spawners roll their tier pool (any_smg / tier1_shotgun), while keeping random weapon spawns identical between versus halves. (Does not overwrite enforced spawns).

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2_weapon_spawn_variety.smx` under `competitive/`.

Required providers declared by the SMX include `sdkhooks.ext`, `sdktools.ext`.

## Credits and source code

Sir. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_weapon_spawn_variety.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
