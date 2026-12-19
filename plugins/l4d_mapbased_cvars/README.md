# L4D(2) map-based convar loader.

Loads convars on map-load, based on currently active map and confogl config.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d_mapbased_cvars.smx` under `competitive/`.

Supply `cfg/mapcvars.txt` or a profile-specific `cfg/cfgogl/<id>/mapcvars.txt`. Use `confogl_addcvar l4d_mapcvars_configdir <id>` in a profile so Confogl restores the server directory on exit.

The loader waits for the profile to be ready. Map values temporarily override the active profile settings. It restores the profile values before changing directories, ending the map or releasing the profile. Confogl then restores the original server settings or applies the next profile. Standalone installations read the file after server configuration.

## Credits and source code

Tabun. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d_mapbased_cvars.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
