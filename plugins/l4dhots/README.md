# L4D HOTs

Pills and Adrenaline heal over time.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4dhots.smx` under `competitive/`.

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

The plugin captures the health value and flags separately for each medicine when healing over time starts. Disabling that medicine or leaving the profile restores its previous value and flags. When both medicines are disabled, all healing event hooks are inactive.

## Credits and source code

ProdigySim, CircleSquared, Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4dhots.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
