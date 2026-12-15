# Tank and Witch ifier!

Sets a tank spawn and has the option to remove the witch spawn point on every map.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/witch_and_tankifier.smx` under `competitive/`.

Player commands include `sm_tank_witch_debug_profiler`, `sm_tank_witch_debug_test`.

Admin commands include `sm_tank_witch_debug_info`.

Server commands include `reset_static_maps`, `static_tank_map`, `static_witch_map`.

Public API files include [witch_and_tankifier.inc](scripting/include/witch_and_tankifier.inc).

Required providers declared by the SMX include `l4d2lib.smx`, `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

## Credits and source code

CanadaRox, Sir, devilesk, Derpduck, Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/witch_and_tankifier.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
