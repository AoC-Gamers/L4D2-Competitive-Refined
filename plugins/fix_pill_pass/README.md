# [L4D/2] Fix Pill Passing

Fixes being unable to pass Pills to Survivor considered 'In Combat' + Pills being thrown away.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/fix_pill_pass.smx` under `competitive/`.

Required providers declared by the SMX include `dhooks.ext`, `sdktools.ext`, `sourcescramble.ext`.

The package includes [gamedata](gamedata/).

## Credits and source code

Alan, A1m\`, Forgetest, Sir. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/fix_pill_pass.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
