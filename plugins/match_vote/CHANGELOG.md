# Match Vote changelog

## 1.6.7 — 2026-12-26

- Add 27 languages for all 25 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 1.6.6 — 2026-12-26

- Clarify competitive config votes and Confogl availability. Install the updated Simplified Chinese, Brazilian Portuguese, Japanese and Korean phrase files with the plugin.

## 1.6.5 — 2026-12-26

- Clarify competitive config votes and VIP availability. Install the updated Spanish phrase file with the plugin.

## 1.6.4 — 2026-12-26

- Complete the Simplified Chinese, Japanese, Korean and Brazilian Portuguese translations. Install the full translations directory with the plugin.

## 1.6.3 — 2026-12-26

- Use English for the Back and Exit labels in the base file. Keep the existing Spanish labels in `translations/es/`.

## 1.6.2 — 2026-12-26

- Expose `MATCH_VOTE_LIBRARY` for library lookups. Share the public enum definitions with the provider. Document public API parameters in the include.
- Check `CONFOGL_LIBRARY` during initialization and on provider changes when determining whether match voting can use Confogl.

## 1.6.1 — 2026-12-19

- Add the 14 AoC profiles to the default voting menu, including `practiceogl` for 1v1 practice. Merge [matchmodes.txt](configs/matchmodes.txt) into any local menu to expose the new entries.

## 1.6.0 — 2026-12-15

- Expose menu, vote and configuration operations through `MatchVote_*`. Check `MatchVote_OnCanAccessConfig` when listing and executing configurations.
- Default `mv_maxplayers` to `-1` to restore the server slot setting. Handle a missing `sv_maxplayers` safely. Review any existing `cfg/sourcemod/match_vote.cfg` and keep the manual mode catalog.
- Validate command callers, release vote resources on unload and include the new vote messages.
