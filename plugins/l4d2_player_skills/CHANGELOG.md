# Changelog

## 1.2.12 — 2026-12-27

- Restore the original Spanish messages in both Spanish catalogs. Use the same style for skill announcements, assists and rescues in other languages. Keep localized weapon names and show Skeet-Rock, [xN] Skeet-Rocks and the matching damage and skill labels. Install the updated translations with the plugin.
- Shorten long announcements and table labels. Allow room for all six entries and their color tags in each `!skills` summary line.

## 1.2.11 — 2026-12-26

- Distinguish weapons, assists, kills and rescued survivors in skill announcements. Install the updated phrase files with the plugin.

## 1.2.10 — 2026-12-26

- Add 27 languages for all 270 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 1.2.9 — 2026-12-26

- Localize command replies, skill events, mode names and damage summaries for each recipient. Install the updated translations with the plugin.

## 1.2.8 — 2026-12-26

- Align skeet, deadstop, crown, level and clear announcements with their skill labels and clarify assists. Install the updated Simplified Chinese, Brazilian Portuguese, Japanese and Korean phrase files with the plugin.

## 1.2.7 — 2026-12-26

- Restore competitive skill names for skeets, deadstops, levels, crowns and clears. Clarify attackers, targets and assists in Spanish announcements. Install the updated Spanish phrase file with the plugin.

## 1.2.6 — 2026-12-26

- Complete the Simplified Chinese, Japanese, Korean and Brazilian Portuguese translations. Translate remaining English labels in the Spanish catalog. Install the full translations directory with the plugin.

## 1.2.5 — 2026-12-26

- Localize weapon names in chat and team headings and metrics in console reports. Update the plugin and translations together for the nested weapon phrases. Remove unused format arguments from perfect skeet announcements. Install the base and Spanish phrase files with the plugin.

## 1.2.4 — 2026-12-26

- Move Spanish messages to `translations/es/`. Install the language folder with the English base file.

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
