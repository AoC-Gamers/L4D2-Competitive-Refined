# [L4D & L4D2] Engine Fix

Blocking ladder speed glitch, no fall damage bug, health boost glitch.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/fix_engine.smx` under `competitive/`.

Player commands include `debug`.

Required providers declared by the SMX include `sdkhooks.ext`, `sdktools.ext`.

## Credits and source code

raziEiL [disawar1]. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/fix_engine.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
