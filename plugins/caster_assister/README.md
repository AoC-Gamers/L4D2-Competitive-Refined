# Caster Assister

Allows spectators to control their own specspeed and move vertically.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/caster_assister.smx` under `competitive/`.

Player commands include `sm_decrease_specspeed`, `sm_increase_specspeed`, `sm_set_specspeed_increment`, `sm_set_specspeed_multi`, `sm_set_vertical_increment`.

Required providers declared by the SMX include `sdktools.ext`.

Optional providers declared by the SMX include `caster_system.smx`.

[Changelog](CHANGELOG.md)

## Credits and source code

CanadaRox, Sir, Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/caster_assister.sp).

Lechuga and AoC-Gamers contributed the [AoC adaptation at revision 0c38a0de](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/blob/0c38a0de748389822988fa20d13ff1f65e3e7fdc/addons/sourcemod/scripting/caster_assister.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
