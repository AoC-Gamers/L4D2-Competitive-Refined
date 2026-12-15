# Simple Anti-Bunnyhop

Stops bunnyhops by restricting speed when a player lands on the ground to their MaxSpeed.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2_nobhaps.smx` under `competitive/`.

Player commands include `sm_check_bhop`.

Required providers declared by the SMX include `sdktools.ext`.

Keep [left4dhooks.l4d2.txt](../left4dhooks/gamedata/left4dhooks.l4d2.txt) from `left4dhooks` installed. Sharing this file alone does not require loading its owner.

## Credits and source code

CanadaRox, ProdigySim, blodia, CircleSquared, robex, A1m\`. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_nobhaps.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
