# L4D2 Auto-pause

When a player disconnects due to crash, automatically pause the game. When they rejoin, give them a correct spawn timer.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/autopause.smx` under `competitive/`.

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `pause.smx`, `readyup.smx`.

The package includes [translations](translations/).

## Credits and source code

Darkid, Griffin, StarterX4, Forgetest, J. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/autopause.sp).

## Licenses and notices

The plugin header specifies GPLv3 or later. See the [GPLv3 text](LICENSE). Preserve all individual file notices.
