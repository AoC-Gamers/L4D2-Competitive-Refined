# L4D2Lib

Provides shared L4D2 natives, map data and forwards for other plugins.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2lib.smx` under `competitive/`.

Admin commands include `confogl_midata_save`, `confogl_save_location`.

Public API files include [l4d2lib.inc](scripting/include/l4d2lib.inc).

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

## MapInfo

Load L4D2Lib after Left 4 DHooks, before any map consumer. It reads the profile name from `confogl_customcfg` during plugin replacement, without importing Confogl natives. It reselects the file when Confogl appears or disappears and selects the current map after a file change. The server reads the file once per selection and reuses the KeyValues tree across maps.

The selected `cfg/cfgogl/<profile>/mapinfo.txt` takes precedence over [the default file](configs/l4d2lib/mapinfo.txt). The default also works without Confogl. A missing map in a selected file uses caller defaults and the four-medkit start heuristic. It never inherits the previous map. A file that cannot be parsed disables overrides and logs an error. Admin edits write to the selected file and restore the current map cursor.

See the [changelog](CHANGELOG.md) and [runtime check](../../tests/mapinfo/README.md).

The package includes [configs](configs/).

## Credits and source code

Confogl Team. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2lib.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
