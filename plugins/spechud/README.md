# Hyper-V HUD Manager

Provides different HUDs for spectators.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/spechud.smx` under `competitive/`.

Player commands include `sm_spechud`, `sm_tankhud`.

Server commands include `finale_tank_default`, `tank_map_flow_and_second_event`, `tank_map_only_first_event`.

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `l4d2_hybrid_scoremod.smx`, `l4d_boss_percent.smx`, `l4d_tank_control_eq.smx`, `pause.smx`, `readyup.smx`, `witch_and_tankifier.smx`.

The [SpecHUD catalog](translations/spechud.phrases.txt) contains English phrases. The `chi`, `es`, `jp`, `ko` and `pt` directories provide Simplified Chinese, Spanish, Japanese, Korean and Brazilian Portuguese translations. Keep the same keys and format arguments in all six files.

The bonus panel reads snapshots from [Scoremod+](../l4d2_hybrid_scoremod/README.md) in all three scoring modes.

[Changelog](CHANGELOG.md)

## Credits and source code

Visor, Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/spechud.sp).

Lechuga and AoC-Gamers contributed the [AoC adaptation at revision 0c38a0de](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/blob/0c38a0de748389822988fa20d13ff1f65e3e7fdc/addons/sourcemod/scripting/spechud.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
