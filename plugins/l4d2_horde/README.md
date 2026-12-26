# L4D2 Horde

Modifies Event Horde sizes and stops it completely during Tank.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2_horde.smx` under `competitive/`.

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

The package includes [gamedata](gamedata/).

Keep [left4dhooks.l4d2.txt](../left4dhooks/gamedata/left4dhooks.l4d2.txt) from `left4dhooks` installed. Sharing this file alone does not require loading its owner.

[Changelog](CHANGELOG.md)

## Credits and source code

Visor, Sir, A1m\`. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_horde.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
