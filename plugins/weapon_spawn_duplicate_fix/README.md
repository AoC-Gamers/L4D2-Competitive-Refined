# [L4D2] Weapon Duplicate Fix

Prevents a weapon to be taken from weapon spawn if its item counter has hit a zero.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/fixes/weapon_spawn_duplicate_fix.smx` under `competitive/`.

Required providers declared by the SMX include `dhooks.ext`, `sdkhooks.ext`, `sdktools.ext`.

The package includes [gamedata](gamedata/).

## Credits and source code

shqke. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/weapon_spawn_duplicate_fix.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
