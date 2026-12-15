# Lightweight Spectating

Forces low rates on spectators.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/specrates.smx` under `competitive/`.

Public API files include [specrates.inc](scripting/include/specrates.inc).

Required providers declared by the SMX include `sdktools.ext`.

Optional providers declared by the SMX include `caster_system.smx`.

## Credits and source code

Visor, lechuga. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/specrates.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
