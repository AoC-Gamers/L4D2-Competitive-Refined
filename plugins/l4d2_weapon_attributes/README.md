# L4D2 Weapon Attributes

Allowing tweaking of the attributes of all weapons.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2_weapon_attributes.smx` under `competitive/`.

Player commands include `sm_weapon_attributes`, `sm_weaponstats`.

Server commands include `sm_weapon`, `sm_weapon_attributes_reset`.

Required providers declared by the SMX include `dhooks.ext`, `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `confoglcompmod.smx`.

The package includes [gamedata](gamedata/).

[Changelog](CHANGELOG.md)

## Credits and source code

Jahze, A1m\`, Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_weapon_attributes.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
