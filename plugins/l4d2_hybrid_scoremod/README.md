# L4D2 Scoremod+

Computes team and player bonuses for legacy, hybrid and Zone profiles.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2_hybrid_scoremod.smx` under `competitive/`.

Player commands include `sm_bonus`, `sm_damage`, `sm_health`, `sm_mapinfo`.

Public API files include [l4d2_hybrid_scoremod.inc](scripting/include/l4d2_hybrid_scoremod.inc).

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `l4d2lib.smx`, `readyup.smx`.

The package includes [translations](translations/).

Use `smplus_mode` to select legacy (`0`), hybrid (`1`) or Zone (`2`, default). The [migration table](../../docs/aoc-migration.md#scoring) lists the settings for each profile. Scoremod+ replaces both [standalone Scoremod](../l4d2_scoremod/README.md) and [standalone Zone](../l4d2_hybrid_scoremod_zone/README.md). Remove their loads from custom profiles.

[Changelog](CHANGELOG.md)

## Credits and source code

Visor. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_hybrid_scoremod.sp).

Sir, Lechuga and AoC-Gamers contributed the [AoC adaptation at revision 0c38a0de](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/blob/0c38a0de748389822988fa20d13ff1f65e3e7fdc/addons/sourcemod/scripting/l4d2_hybrid_scoremod.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
