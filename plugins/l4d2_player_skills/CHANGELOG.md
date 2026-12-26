# Changelog

## 1.2.3 — 2026-12-26

- Credit survivors for the combat health each hit removes from a Tank. Ignore blocked hits, ghost protection and damage during the death animation. Limit a lethal hit to the health left before incapacitation or death.
- Separate nested hits and account for the final hit before closing the session. Environmental damage stays unassigned.

Update `l4d2_player_skills.smx` in place. The public API and configuration are unchanged.

## 1.2.2 — 2026-12-26

- Keep accumulated damage and controller history when the outgoing Tank triggers `player_death` with `abort=1`. Ignore late events from the previous controller so they cannot reopen the session.
- Use `TankControl_OnTankEnded` to confirm a death even if the controller has disconnected. If Tank Control EQ reports the death first, allow one frame for `player_death` to identify the killer. Close the session once, without awarding a kill if the attacker is unknown.
- Discard Tank Control IDs when the library unloads so a reused ID cannot close an unrelated session. Round-end events still distinguish a survivor wipe from an escape.
- Keep Tank Control EQ optional. Without it, Player Skills uses Left 4 DHooks to follow direct passes even when the game skips `tank_spawn`.

Update `l4d2_player_skills.smx` in place. Existing configurations and Player Stats consumers require no changes.

## 1.2.1 — 2026-12-26

- Use the required Left 4 DHooks natives directly for game mode and safe area checks. Keep one pending update for mode changes and Player Stats transitions.
- Share the public skill types with the provider without a dependency on its own SMX. Document the infected and survivor indices for `PlayerSkills_GetSiLifeDamage`.
- Use this provider for skill announcements and Tank and Witch damage reports. The [standalone reporters](../../docs/plugins.md#historical-plugins-11) remain archived.

## 1.2.0 — 2026-12-19

- Expose `PlayerSkills_GetSiLifeDamage(infected, survivor)` for current-life damage queries. Reading the counter leaves assists, kill credit and skill classification unchanged.

## 1.1.0 — 2026-12-19

- Classify ranged Hunter pounce kills for Player Stats. Expose `properties/hunter_pounce_kill` on the existing `HunterSkeet` or `HunterKill` event. Competitive credit, ratings and announcements stay unchanged. Install Player Skills and Player Stats 1.1.0 together.

## 1.0.0 — 2026-12-19

- Import the core, public API and translations for shared use across profiles. Install the plugin under `optional/` and load it from each mode’s `shared_plugins.cfg`.
