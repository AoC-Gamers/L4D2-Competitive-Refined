# L4D2Lib

Provides shared L4D2 natives, map data and forwards for other plugins.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2lib.smx` under `competitive/`.

Admin commands include `confogl_midata_save`, `confogl_save_location`.

Public API files include [l4d2lib.inc](scripting/include/l4d2lib.inc).

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `confoglcompmod.smx`.

The package includes [configs](configs/).

## Credits and source code

Confogl Team. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2lib.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
