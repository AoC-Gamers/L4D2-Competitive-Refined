# EQ2 Finale Tank Manager

Either two event tanks or one flow and one (second) event tank.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/eq_finale_tanks.smx` under `competitive/`.

Server commands include `tank_map_flow_and_second_event`, `tank_map_only_first_event`.

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

## Credits and source code

Visor, Electr0. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/eq_finale_tanks.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
