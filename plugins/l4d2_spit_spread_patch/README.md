# [L4D2] Spit Spread Patch

Fix various spit spread issues.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/fixes/l4d2_spit_spread_patch.smx` under `competitive/`.

Server commands include `spit_spread_saferoom_except`.

Required providers declared by the SMX include `collisionhook.ext`, `dhooks.ext`, `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`, `sourcescramble.ext`.

The package includes [gamedata](gamedata/).

## Credits and source code

Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_spit_spread_patch.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
