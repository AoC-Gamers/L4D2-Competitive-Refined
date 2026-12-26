# ScavOgl Rework changelog

## 2.4.2

### Original mode — 2026-12-19

- Import `scavogl`, `scav1v1`, `scav2v2`, `scav3v3` from [Scavogl-Rework at 2fcb94c4](https://github.com/AoC-Gamers/Scavogl-Rework/tree/2fcb94c426295cd7ff2979d46f928efc2f1955e2/cfg/cfgogl). See the [ScavOgl Rework notices](https://github.com/AoC-Gamers/Scavogl-Rework/blob/2fcb94c426295cd7ff2979d46f928efc2f1955e2/NOTICES.md).

### Refined integration — 2026-12-25

- Remove `witch_and_tankifier.smx`, `sm_tank_can_spawn` and `sm_witch_can_spawn` from all four ScavOgl profiles. Scavenge already prevents natural Tank and Witch spawns. Removing Tankifier avoids Versus flow adjustments and drops its extra veto on forced spawns. The existing Stripper filters for scripted Witches remain in place.

### Refined integration — 2026-12-19

- Track the match CFG names, lobby reservation setting and restart setting so Confogl restores the server values on unload.
- Restore infected class limits, voted round settings and the temporary rematch delay on exit.
- Enable private pin damage reports through Player Stats in `scav2v2` and `scav3v3`. Retire the separate Nosey Parker load.
- Keep Scavenge scoring, the original gas can rules and the ScavOgl global filters. Use Refined’s Source Scramble extension.
- Retain native scoring. Confogl 3 activates server settings automatically. Remove `confogl_setcvars` and the disabled settings for `confogl_SM_enable` and `confogl_waterslowdown`.
- Load Player Skills followed by Player Stats from the mode’s `shared_plugins.cfg`. The standalone L4D2 CVar Tracking plugin checks client settings independently of match loading.
- Enable the Player Stats 1v1 chat report and `!skeets` with `confogl_addcvar sm_stats_1v1 1` in `scav1v1.cfg`. Retire the separate SkeetStats load.
- Let Confogl manage `l4d_ready_enabled 1` and the profile name (`l4d_ready_cfg_name`) during the match. Keep the ScavOgl title for all four team sizes when voting for ScavHunters. Scavenge GameMode 1.2.3 tracks the selected rules in memory. Confogl restores the original server title on reset.
- Use ReadyUp’s configured countdown delay, sound and chuckle settings. Keep the competitive survivor freeze override.
- Let Coinflip and Teamflip use the server settings for `coinflip_delay` and `teamflip_delay`. Both default to `-1` (no cooldown).
- Leave voice, logging and lobby access settings to the [server configuration](../../docs/server-configuration.md#startup).
