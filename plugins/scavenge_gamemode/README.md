# Scavenge GameMode

Manages Scavenge mode selection and voting. The [ScavOgl Rework profiles](../../cfgogl/scavogl/) load `optional/scavenge_gamemode.smx`. Build with `make deps-smx` and `make build-smx`.

The mode vote updates the ReadyUp title for ScavOgl and ScavHunters. Confogl tracks `l4d_ready_cfg_name` during the match. The [shared ScavOgl shutdown CFG](../../cfgogl/scavogl/scavogl/confogl_off.cfg) clears the title after Confogl restores the server settings.

## Credits and source code

Lechuga. Imported from [Scavogl-Rework at 2fcb94c4](https://github.com/AoC-Gamers/Scavogl-Rework/blob/2fcb94c426295cd7ff2979d46f928efc2f1955e2/addons/sourcemod/scripting/scavenge_gamemode.sp).

## Licenses and notices

GPL-3.0-only. See [LICENSE](LICENSE) and the [ScavOgl Rework notices](https://github.com/AoC-Gamers/Scavogl-Rework/blob/2fcb94c426295cd7ff2979d46f928efc2f1955e2/NOTICES.md) for attribution and resource provenance.
