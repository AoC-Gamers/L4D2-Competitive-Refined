# Checkpoint Rage Control

Enable tank to lose rage while survivors are in saferoom.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/checkpoint-rage-control.smx` under `competitive/`.

Server commands include `saferoom_frustration_tickdown`.

Required providers declared by the SMX include `sdkhooks.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `left4dhooks.smx`.

The package includes [gamedata](gamedata/) and [translations](translations/).

## Credits and source code

ProdigySim, Visor. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/checkpoint-rage-control.sp).

## Licenses and notices

The plugin header specifies GPLv3 or later. See the [GPLv3 text](LICENSE). Preserve all individual file notices.
