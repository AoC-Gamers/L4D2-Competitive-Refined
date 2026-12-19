# Scavenge GameMode

Manages Scavenge mode selection and voting. The [ScavOgl Rework profiles](../../cfgogl/scavogl/) load `optional/scavenge_gamemode.smx`. Build with `make deps-smx` and `make build-smx`.

Each [ScavOgl profile](../../cfgogl/scavogl/) sets its ReadyUp title through `confogl_addcvar l4d_ready_cfg_name`. The title stays the same when `!scavmode` changes the infected class limits. The plugin remembers the active rules in memory so the next vote offers the other variant. The vote and chat announcement still identify ScavHunters when selected.

Remove `sm_scavenge_gamemode_forcename` from custom CFGs. Confogl restores the original server title on reset.

The profile command `z_scavogl_infected_limit` waits for Confogl to finish applying the mode and restoring previous class limits. Votes can change the limits repeatedly. Leaving ScavOgl restores the values that preceded the first change.

## Credits and source code

Lechuga. Imported from [Scavogl-Rework at 2fcb94c4](https://github.com/AoC-Gamers/Scavogl-Rework/blob/2fcb94c426295cd7ff2979d46f928efc2f1955e2/addons/sourcemod/scripting/scavenge_gamemode.sp).

## Licenses and notices

GPL-3.0-only. See [LICENSE](LICENSE) and the [ScavOgl Rework notices](https://github.com/AoC-Gamers/Scavogl-Rework/blob/2fcb94c426295cd7ff2979d46f928efc2f1955e2/NOTICES.md) for attribution and resource provenance.
