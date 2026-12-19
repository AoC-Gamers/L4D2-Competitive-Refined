# [L4D & 2] Consistent Escape Route

Keeps the escape route consistent across both halves of a Versus round.

The plugin stays in [generalfixes.cfg](../../cfg/generalfixes.cfg). It uses the base mode reported by Left 4 DHooks when the game computes flow distances. Only Versus runs the spawn corrections and route checks. Changing the base mode or ending the map discards the saved route and pending checks.

[Changelog](CHANGELOG.md)

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/fixes/l4d_consistent_escaperoute.smx` under `competitive/`.

Required providers declared by the SMX include `dhooks.ext`, `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`, `sourcescramble.ext`.

The package includes [gamedata](gamedata/).

## Credits and source code

Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d_consistent_escaperoute.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
