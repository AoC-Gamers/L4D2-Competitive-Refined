# Skill Detection (skeets, crowns, levels)

Detects and reports skeets, crowns, levels, highpounces, etc.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2_skill_detect.smx` under `competitive/`.

Public API files include [l4d2_skill_detect.inc](scripting/include/l4d2_skill_detect.inc).

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

The package includes [translations](translations/).

## Credits and source code

Tabun. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_skill_detect.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
