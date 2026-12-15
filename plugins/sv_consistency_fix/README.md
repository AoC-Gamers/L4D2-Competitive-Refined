# sv_consistency fixes

Fixes multiple sv_consistency issues.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/fixes/sv_consistency_fix.smx` under `competitive/`.

Admin commands include `sm_consistencycheck`.

Requires `whitelist.cfg` in the game directory. Check the server file before loading this plugin.

## Credits and source code

step, Sir, A1m\`. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/sv_consistency_fix.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
