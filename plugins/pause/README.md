# Pause plugin

Pauses the match and prevents special infected from spawning during the pause.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/pause.smx` under `competitive/`.

Player commands include `sm_hide`, `sm_nr`, `sm_pause`, `sm_r`, `sm_ready`, `sm_s`, `sm_show`, `sm_spec`, `sm_spectate`, `sm_toggleready`, `sm_unpause`, `sm_unready`.

Admin commands include `sm_forcepause`, `sm_forcestart`, `sm_forceunpause`, `sm_fs`.

Public API files include [pause.inc](scripting/include/pause.inc).

Required providers declared by the SMX include `builtinvotes.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `readyup.smx`.

The package includes [translations](translations/).

## Credits and source code

CanadaRox, Sir, Forgetest, A1m\`. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/pause.sp).

## Licenses and notices

The plugin header specifies GPLv3 or later. See the [GPLv3 text](LICENSE). Preserve all individual file notices.
