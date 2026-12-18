# Melee In The Saferoom

Spawns a selection of melee weapons in the saferoom, at the start of each round.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/MeleeInTheSafeRoom.smx` under `competitive/`.

Admin commands include `sm_melee`.

Required providers declared by the SMX include `sdktools.ext`.

Build with the current [Confogl include](../confoglcompmod/scripting/include/confogl.inc). Confogl is optional at runtime. When installed, use version 3.0.0 or later.

A profile can load this plugin on a map that Confogl is about to replace. During this initial late load, the plugin waits for the configured map before precaching models, scripts and the Scout. Regular map starts retain early precaching for NextMod weapon conversion. Standalone late loads initialize from `OnConfigsExecuted`.

[Changelog](CHANGELOG.md)

## Credits and source code

N3wton. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/MeleeInTheSafeRoom.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
