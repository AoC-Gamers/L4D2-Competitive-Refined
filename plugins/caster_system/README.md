# L4D2 Caster System

Registers casters and manages their access to spectator features.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/caster_system.smx` under `competitive/`.

Player commands include `sm_cast`, `sm_kickspecs`, `sm_uncast`.

Admin commands include `sm_caster`, `sm_caster_ls`, `sm_caster_rm`, `sm_caster_clear`, `sm_caster_wl`, `sm_caster_wl_ls`, `sm_caster_wl_rm` and `sm_caster_wl_clear`.

Public API files include [caster_system.inc](scripting/include/caster_system.inc).

Required providers declared by the SMX include `builtinvotes.ext`, `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `adminmenu.smx`, `topmenus.ext`.

The package includes [translations](translations/).

Review `caster_selfreg` and `caster_whitelist` before allowing self-registration. Entries live in memory and are cleared on unload. The optional admin menu and the console commands manage the same entries. [SteamIDTools](../../libraries/steamidtools/README.md) handles identity conversion.

[Changelog](CHANGELOG.md)

## Credits and source code

CanadaRox, Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/caster_system.sp).

Lechuga and AoC-Gamers contributed the [AoC adaptation at revision 0c38a0de](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/blob/0c38a0de748389822988fa20d13ff1f65e3e7fdc/addons/sourcemod/scripting/caster_system.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
