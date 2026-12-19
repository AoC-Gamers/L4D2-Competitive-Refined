# Block Pause/Unpause Spam in Console

Suppresses pause and unpause messages when the server disallows pausing.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/l4d_pause_message.smx` under `competitive/`.

The [shared fixes list](../../cfg/generalfixes.cfg) loads this plugin at match startup.

## Credits and source code

Sir (Simplified version of Silver's). Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d_pause_message.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
