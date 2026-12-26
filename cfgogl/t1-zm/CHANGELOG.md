# Tier1 ZoneMod changelog

## 2.9.2b

### Original mode — 2026-12-19

- Import `t1_zm` from [T1-ZM at 7230d32c](https://github.com/AoC-Gamers/T1-ZM/tree/7230d32cf667fae2ef81e5e5cf73e06c1c5a1ad8/cfg/cfgogl). See the [Tier1 ZoneMod notices](https://github.com/AoC-Gamers/T1-ZM/blob/7230d32cf667fae2ef81e5e5cf73e06c1c5a1ad8/NOTICES.md).

### Refined integration — 2026-12-25

- Move static Tank and Witch registrations from the shared settings to the per-map flags in `mapinfo.txt` for `t1_zm`. Tankifier reads the same map lists through L4D2Lib.
- Load `l4d_boss_percent.smx` alone for boss percentages and survivor progress. It now handles the private `!cur` and `!current` commands previously provided by `current.smx`.

### Refined integration — 2026-12-19

- Track the match CFG names, lobby reservation setting and restart setting so Confogl restores the server values on unload.
- Keep the Tier 1 weapon rules and reuse the ZoneMod filters.
- Retain native scoring. Confogl 3 activates server settings automatically. Remove `confogl_setcvars` and the disabled settings for `confogl_SM_enable`, `confogl_waterslowdown` and `confogl_boss_unprohibit`.
- Load Player Skills followed by Player Stats from the mode’s `shared_plugins.cfg`. The standalone L4D2 CVar Tracking plugin checks client settings independently of match loading.
- Let Confogl manage `l4d_ready_enabled 1` and the profile name (`l4d_ready_cfg_name`) during the match and restore both previous values on exit.
- Use ReadyUp’s configured countdown delay, sound and chuckle settings. Keep the competitive survivor freeze override.
- Let Coinflip and Teamflip use the server settings for `coinflip_delay` and `teamflip_delay`. Both default to `-1` (no cooldown).
- Leave voice, logging and lobby access settings to the [server configuration](../../docs/server-configuration.md#startup).
