# WitchParty Rework changelog

## 2.4.7 — 2026-12-26

- Clarify how many Witches return after each incap. Install the updated phrase files with the plugin.

## 2.4.6 — 2026-12-26

- Add 27 languages for all 7 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 2.4.5 — 2026-12-26

- Clarify messages about Witch spawns, health rewards and bonus limits. Install the updated Simplified Chinese, Brazilian Portuguese, Japanese and Korean phrase files with the plugin.

## 2.4.4 — 2026-12-26

- Revise the Spanish wording for Witch spawns, health rewards and bonus limits. Install the updated Spanish phrase file with the plugin.

## 2.4.3 — 2026-12-26

- Complete the Simplified Chinese, Japanese, Korean and Brazilian Portuguese translations. Install the full translations directory with the plugin.

## 2.4.2 — 2026-12-26

- Use Player Skills as the sole source of Witch crown events. Remove the archived Skill Detect include, presence checks and fallback callbacks. Custom profiles need Player Skills for crown rewards.
- Remove the unused Left 4 DHooks availability flag and local library name. WitchParty still requires Left 4 DHooks for spawning and survivor effects.
- Detect Penalty Bonus by its registered name `penaltybonus` and track ReadyUp through `READYUP_LIBRARY`. Award configured crown points when Penalty Bonus is available.

## 2.4.1 — 2026-12-19

- Compile against the shared Player Skills API without requiring the retired Skill Detect header. Keep the original scoring and fallback callbacks.
