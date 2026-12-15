# Player Management Plugin

Player management!  Swap players/teams and spectate!

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/playermanagement.smx` under `competitive/`.

Player commands include `sm_s`, `sm_spec`, `sm_spectate`.

Admin commands include `sm_fixbots`, `sm_swap`, `sm_swapteams`, `sm_swapto`.

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

The package includes [gamedata](gamedata/) and [translations](translations/).

## Credits and source code

CanadaRox. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/playermanagement.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
