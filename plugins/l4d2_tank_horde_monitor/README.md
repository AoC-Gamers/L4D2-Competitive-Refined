# L4D2 Tank Horde Monitor

Monitors and changes state of infinite hordes during tanks.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2_tank_horde_monitor.smx` under `competitive/`.

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

The package includes [translations](translations/).

Keep [left4dhooks.l4d2.txt](../left4dhooks/gamedata/left4dhooks.l4d2.txt) from `left4dhooks` installed. Sharing this file alone does not require loading its owner.

Keep [l4d2_zombiemanager.txt](../l4d2_horde/gamedata/l4d2_zombiemanager.txt) from `l4d2_horde` installed. Sharing this file alone does not require loading its owner.

## Credits and source code

Derpduck, Visor (l4d2_horde_equaliser). Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_tank_horde_monitor.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
