# [L4D2] Script Command Swap - Mem Leak Fix

Blocks the script command and replaces with a logic_script entity to execute the code instead.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/fixes/l4d2_script_cmd_swap.smx` under `competitive/`.

Required providers declared by the SMX include `sdktools.ext`.

## Credits and source code

SilverShot (Timocop's idea). Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_script_cmd_swap.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
