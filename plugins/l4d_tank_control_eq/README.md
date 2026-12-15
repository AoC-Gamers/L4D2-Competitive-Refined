# L4D2 Tank Control

Distributes the role of the tank evenly throughout the team, allows for overrides. (Includes forwards).

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d_tank_control_eq.smx` under `competitive/`.

Player commands include `sm_boss`, `sm_tank`, `sm_witch`.

Admin commands include `sm_givetank`, `sm_tankshuffle`.

Public API files include [l4d_tank_control_eq.inc](scripting/include/l4d_tank_control_eq.inc).

Required providers declared by the SMX include `left4dhooks.smx`, `readyup.smx`, `sdkhooks.ext`, `sdktools.ext`.

The package includes [translations](translations/).

Use the Tank ID for one Tank lifetime. A change of controller keeps that ID. A substitute has its own ID and a link to its parent.

[Changelog](CHANGELOG.md)

## Credits and source code

arti, (Contributions by: Sheo, Sir, Altair-Sossai). Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d_tank_control_eq.sp).

Lechuga and AoC-Gamers contributed the [AoC adaptation at revision 0c38a0de](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/blob/0c38a0de748389822988fa20d13ff1f65e3e7fdc/addons/sourcemod/scripting/l4d_tank_control_eq.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
