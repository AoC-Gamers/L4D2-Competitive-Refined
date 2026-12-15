# L4D2 Ready-Up with convenience fixes

Tracks player readiness and starts the round once the teams are ready.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/readyup.smx` under `competitive/`.

Player commands include `sm_hide`, `sm_nr`, `sm_r`, `sm_ready`, `sm_return`, `sm_show`, `sm_toggleready`, `sm_unready`.

Admin commands include `sm_forcestart`, `sm_fs`.

Public API files include [readyup.inc](scripting/include/readyup.inc).

Required providers declared by the SMX include `builtinvotes.ext`, `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `caster_system.smx`.

The package includes [translations](translations/).

In co-op, `l4d_ready_enabled 1` requires all human survivors and at least one player. Mode `2` bases the automatic threshold on `survivor_limit`. Mode `3` accepts one ready survivor.

[Changelog](CHANGELOG.md)

## Credits and source code

CanadaRox, Target. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/readyup.sp).

Lechuga and AoC-Gamers contributed the [AoC adaptation at revision 0c38a0de](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/blob/0c38a0de748389822988fa20d13ff1f65e3e7fdc/addons/sourcemod/scripting/readyup.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
