# [L4D2] Fix Changelevel

Fix issues due to forced changelevel + resolve partial map names before the engine sees them.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/fixes/l4d2_fix_changelevel.smx` under `competitive/`.

Required providers declared by the SMX include `dhooks.ext`, `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

The package includes [gamedata](gamedata/).

Include [l4d2_fix_changelevel.inc](scripting/include/l4d2_fix_changelevel.inc) and use `LibraryExists(L4D2_FIX_CHANGELEVEL_LIBRARY)` to detect the fix. The header exposes only the library name.

[Changelog](CHANGELOG.md)

## Credits and source code

Lux (for "l4d2_changelevel"), Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_fix_changelevel.sp).

Lechuga and AoC-Gamers contributed the [AoC adaptation at revision 0c38a0de](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/blob/0c38a0de748389822988fa20d13ff1f65e3e7fdc/addons/sourcemod/scripting/l4d2_fix_changelevel.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
