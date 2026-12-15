# L4D2 Jockey Jump-Cap Patch

Prevent Jockeys from being able to land caps with non-ability jumps in unfair situations.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/fixes/l4d2_jockey_jumpcap_patch.smx` under `competitive/`.

Required providers declared by the SMX include `dhooks.ext`, `sdktools.ext`.

Keep [l4d2_si_ability.txt](../playermanagement/gamedata/l4d2_si_ability.txt) from `playermanagement` installed. Sharing this file alone does not require loading its owner.

## Credits and source code

Visor, A1m\`. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_jockey_jumpcap_patch.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
