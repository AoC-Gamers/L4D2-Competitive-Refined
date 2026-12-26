# Holdout Bonus

Awards points for surviving all or part of a holdout event.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/holdout_bonus.smx` under `competitive/`.

Player commands include `sm_hbonus`.

Public API files include [holdout_bonus.inc](scripting/include/holdout_bonus.inc).

Required providers declared by the SMX include `l4d2_penalty_bonus.smx`, `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `pause.smx`, `readyup.smx`.

The package includes [configs](configs/).

Load `l4d2_penalty_bonus` before this plugin.

[Changelog](CHANGELOG.md)

## Credits and source code

Tabun. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/holdout_bonus.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
