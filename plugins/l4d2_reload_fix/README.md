# [L4D2] No Reload Animation Fix

Prevent filling the clip and skipping the reload animation when taking the same weapon.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2_reload_fix.smx` under `competitive/`.

Required providers declared by the SMX include `sdkhooks.ext`, `sdktools.ext`.

Include [l4d2_reload_fix.inc](scripting/include/l4d2_reload_fix.inc) and use `LibraryExists(L4D2_RELOAD_FIX_LIBRARY)` to detect the fix. The header exposes only the library name.

## Credits and source code

SilverShot, HarryPotter. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_reload_fix.sp).

## Licenses and notices

The plugin header specifies GPLv3 or later. See the [GPLv3 text](LICENSE). Preserve all individual file notices.
