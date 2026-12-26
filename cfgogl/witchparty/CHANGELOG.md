# WitchParty Rework changelog

## 1.0.2

### Original mode — 2026-12-19

- Import `witchparty`, `wp1v1`, `wp2v2`, `wp3v3` from [WitchParty-Rework at 0d82ec47](https://github.com/AoC-Gamers/WitchParty-Rework/tree/0d82ec479b4047afa33ff22e420648e0ce91a8e8/cfg/cfgogl). See the [WitchParty Rework notices](https://github.com/AoC-Gamers/WitchParty-Rework/blob/0d82ec479b4047afa33ff22e420648e0ce91a8e8/NOTICES.md).

### Refined integration — 2026-12-25

- Move static Tank and Witch registrations from the shared settings to the per-map flags in `mapinfo.txt` for all 4 profiles. Tankifier reads the same map lists through L4D2Lib.
- Load `l4d_boss_percent.smx` alone for boss percentages and survivor progress. It now handles the private `!cur` and `!current` commands previously provided by `current.smx`.

### Refined integration — 2026-12-19

- Track the match CFG names, lobby reservation setting and restart setting so Confogl restores the server values on unload.
- Let Confogl restore the map settings directory on profile exit. Apply map overrides after profile setup.
- Enable private pin damage reports through Player Stats in `wp2v2` and `wp3v3`. Retire the separate Nosey Parker load.
- Keep the original WitchParty filters and Witch bonus through Penalty Bonus. Use Player Skills for Witch crown events.
- Retain native scoring. Confogl 3 activates server settings automatically. Remove `confogl_setcvars` and the disabled settings for `confogl_SM_enable` and `confogl_waterslowdown`.
- Load Player Skills followed by Player Stats from the mode’s `shared_plugins.cfg`. The standalone L4D2 CVar Tracking plugin checks client settings independently of match loading.
- Enable the Player Stats 1v1 chat report and `!skeets` with `confogl_addcvar sm_stats_1v1 1` in `wp1v1.cfg`. Retire the separate SkeetStats load.
- Let Confogl manage `l4d_ready_enabled 1` and the profile name (`l4d_ready_cfg_name`) during the match and restore both previous values on exit.
- Use ReadyUp’s configured countdown delay, sound and chuckle settings. Keep the competitive survivor freeze override.
- Let Coinflip and Teamflip use the server settings for `coinflip_delay` and `teamflip_delay`. Both default to `-1` (no cooldown).
- Leave voice, logging and lobby access settings to the [server configuration](../../docs/server-configuration.md#startup).
