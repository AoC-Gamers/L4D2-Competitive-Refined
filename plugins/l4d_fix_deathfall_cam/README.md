# [L4D2] Fix DeathFall Camera

Prevent "point_deathfall_camera" and "point_viewcontrol*" permanently locking view.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/fixes/l4d_fix_deathfall_cam.smx` under `competitive/`.

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Include [l4d_fix_deathfall_cam.inc](scripting/include/l4d_fix_deathfall_cam.inc) to call `L4D_ReleaseFromViewControl(client)` with an in-game client index. Define `L4D_FIX_DEATHFALL_CAM_LIBRARY_ONLY` before the include and undefine it immediately afterwards if you only need `L4D_FIX_DEATHFALL_CAM_LIBRARY`.

## Credits and source code

Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d_fix_deathfall_cam.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
