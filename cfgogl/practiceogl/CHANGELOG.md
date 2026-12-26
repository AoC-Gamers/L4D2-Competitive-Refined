# PracticeOgl Rework changelog

## 2.4.2

### Original mode — 2026-12-19

- Import `pr1v1` from [Practiceogl-Rework at 2085a282](https://github.com/AoC-Gamers/Practiceogl-Rework/tree/2085a2827bd6e45dd757decc2b0390278aae0741/cfg/cfgogl). See the [PracticeOgl Rework notices](https://github.com/AoC-Gamers/Practiceogl-Rework/blob/2085a2827bd6e45dd757decc2b0390278aae0741/NOTICES.md).

### Refined integration — 2026-12-25

- Move static Tank and Witch registrations from the shared settings to the per-map flags in `mapinfo.txt` for `practiceogl`. Tankifier reads the same map lists through L4D2Lib.
- Load `l4d_boss_percent.smx` alone for boss percentages and survivor progress. It now handles the private `!cur` and `!current` commands previously provided by `current.smx`.

### Refined integration — 2026-12-19

- Track the match CFG names, lobby reservation setting and restart setting so Confogl restores the server values on unload.
- Let Confogl restore the map settings directory on profile exit. Apply map overrides after profile setup.
- Release temporary ammunition limits and mounted gun settings on exit.
- Combine the only 1v1 profile and its shared files under `practiceogl`. Use that ID for Match Vote, Confogl and map settings. Keep the original 1v1 rules, ZoneMod filters and reset commands.
- Retain native scoring. Confogl 3 activates server settings automatically. Remove `confogl_setcvars` and the disabled settings for `confogl_SM_enable` and `confogl_waterslowdown`.
- Load Player Skills followed by Player Stats from the mode’s `shared_plugins.cfg`. The standalone L4D2 CVar Tracking plugin checks client settings independently of match loading.
- Enable the Player Stats 1v1 chat report and `!skeets` with `confogl_addcvar sm_stats_1v1 1` in `practiceogl.cfg`. Retire the separate SkeetStats load.
- Let Confogl manage `l4d_ready_enabled 1` and the profile name (`l4d_ready_cfg_name`) during the match and restore both previous values on exit.
- Use ReadyUp’s configured countdown delay, sound and chuckle settings. Keep the competitive survivor freeze override.
- Let Coinflip and Teamflip use the server settings for `coinflip_delay` and `teamflip_delay`. Both default to `-1` (no cooldown).
- Leave voice, logging and lobby access settings to the [server configuration](../../docs/server-configuration.md#startup).
