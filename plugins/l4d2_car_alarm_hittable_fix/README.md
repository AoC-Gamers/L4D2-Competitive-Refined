# L4D2 Car Alarm Fixes

Disables the Car Alarm when a Tank hittable hits the alarmed car and makes sure the Car Alarm triggers whenever a Survivor touches it.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/fixes/l4d2_car_alarm_hittable_fix.smx` under `competitive/`.

Required providers declared by the SMX include `sdkhooks.ext`, `sdktools.ext`.

The package includes [gamedata](gamedata/).

## Credits and source code

Sir & Silvers (Gamedata and general idea from l4d2_car_alarm_bots). Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_car_alarm_hittable_fix.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
