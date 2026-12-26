# Precise saferoom detection

Allows checks whether a coordinate/entity/player is in start or end saferoom (uses saferoominfo.txt).

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2_saferoom_detect.smx` under `competitive/`.

Public API files include [l4d2_saferoom_detect.inc](scripting/include/l4d2_saferoom_detect.inc).

Required providers declared by the SMX include `sdktools.ext`.

Exact boxes from `saferoominfo.txt` take priority. When a map has no exact entry the plugin uses the optional [L4D2Lib provider](../l4d2lib/README.md) for map radii. A radius check returns false when its `start_point` or `end_point` is missing, even if the section defines boss flags. An explicit `0 0 0` remains a valid center. The plugin tracks provider loads and unloads. See the [changelog](CHANGELOG.md).

The package includes [configs](configs/).

## Credits and source code

Tabun, devilesk. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_saferoom_detect.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
