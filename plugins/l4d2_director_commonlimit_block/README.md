# Director-scripted common limit blocker

Prevents director scripted overrides of z_common_limit. Only affects scripted common limits higher than the cvar.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2_director_commonlimit_block.smx` under `competitive/`.

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

## Credits and source code

Tabun. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_director_commonlimit_block.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
