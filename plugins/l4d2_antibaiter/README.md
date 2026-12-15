# L4D2 Antibaiter

Starts a horde countdown when the survivors stop making enough progress.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2_antibaiter.smx` under `competitive/`.

Player commands include `sm_regsi`.

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `pause.smx`, `readyup.smx`.

The package includes [gamedata](gamedata/).

## Credits and source code

Visor, Sir (assisted by Devilesk), A1m\`. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_antibaiter.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
