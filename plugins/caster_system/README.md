# L4D2 Caster System (Original built in readyup)

Standalone caster handler.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/caster_system.smx` under `competitive/`.

Player commands include `sm_cast`, `sm_kickspecs`, `sm_notcasting`, `sm_uncast`.

Admin commands include `sm_add_caster_id`, `sm_caster`, `sm_printcasters`, `sm_remove_caster_id`, `sm_resetcasters`.

Public API files include [caster_system.inc](scripting/include/caster_system.inc).

Required providers declared by the SMX include `builtinvotes.ext`.

The package includes [translations](translations/).

## Credits and source code

CanadaRox, Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/caster_system.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
