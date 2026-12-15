# [L4D & 2] Backjump Fix

Fix hunter being unable to pounce off non-static props.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/fixes/l4d_backjump_fix.smx` under `competitive/`.

Required providers declared by the SMX include `dhooks.ext`, `sdktools.ext`.

Keep [l4d2_si_ability.txt](../playermanagement/gamedata/l4d2_si_ability.txt) from `playermanagement` installed. Sharing this file alone does not require loading its owner.

## Credits and source code

Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d_backjump_fix.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
