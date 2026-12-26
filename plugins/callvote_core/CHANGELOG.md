# Call Vote Core changelog

## 2.0.8 — 2026-12-26

- Document the client index passed to `IsValidClient` in `callvote_stock.inc`. The stock still accepts only human clients in game.

## 2.0.7 — 2026-12-21

- Install `callvote_core.smx` in `plugins/fixes/` for automatic startup. Remove the previous copy in `plugins/optional/` before restarting.

## 2.0.6 — 2026-12-21

- Use the bare filename `callvote_core.smx` in the shared plugin declaration. Refined still installs the binary under `optional/`.

## 2.0.5 — 2026-12-21

- Register only the `callvote_core` library. Recompile all consumers with the updated include. The natives and forwards now use `CallVoteCore_*`. Install `callvote_core.games.txt` and migrate the enable setting to `sm_callvote_core_enable`.

## 2.0.4 — 2026-12-21

- Remove `CallVoteEndReason` from the shared header. Use `L4D2VoteResult` for vote results.
- Remove `CVLogMask_Identity`, `CVLogMask_Forwards` and `CVLogMask_Session`. Keep the unused bits reserved so existing mask values stay valid.
- Remove `SourceDB` and `FormatDurationLocalized()` from the Refined header. Both remain available in CallVote-Manager.

## 2.0.3 — 2026-12-21

- Derive vote flags from validated vote indices. Use the shared normal log path directly and always include the label in log entries.

## 2.0.2 — 2026-12-21

- Rely on SourceMod to create `logs/` at startup. Remove `CallVoteLogger.EnsureLogFolder()` and `CALLVOTE_LOG_FOLDER` from the shared include.

## 2.0.1 — 2026-12-21

- Write plugin debug logs directly under `logs/`. The shared logger checks one directory for both log modes.

## 2.0.0 — 2026-12-21

- Replace the output parameters of `L4D2Votes_GetRequest` and `L4D2Votes_GetVote` with size-checked snapshots. Recompile and deploy consumers with this Core.
- Fix a server crash when the policy cache reaches the last plugin on SourceMod 1.12.

## 1.0.9 — 2026-12-21

- Keep the public headers independent of SteamIDTools. Consumers using Steam identity helpers must include the relevant adapter directly.

## 1.0.8 — 2026-12-21

- Cache request policy callbacks in plugin order. Refresh the list when the listener count changes, a plugin unloads or Core resumes. Keep first-veto and error handling.

## 1.0.7 — 2026-12-21

- Move debug filtering, directory checks and path construction into `CallVoteLogger`. Use `IsDebugEnabled()`, `EnsureLogFolder()` and the cached paths instead of global helpers.

## 1.0.6 — 2026-12-21

- Store logger paths and ConVars in an `enum struct`. Initialize with `Init()` and remove handle cleanup. Check the debug directory on the first matching message.

## 1.0.5 — 2026-12-21

- Cache successful log directory checks and build log paths directly. Remove unused logger setters, `FormatDuration` and the `LoadTranslation` wrapper.

## 1.0.4 — 2026-12-21

- Remove `CallVoteEnsureLogModeConVar` from `callvote_stock.inc`.

## 1.0.3 — 2026-12-21

- Remove the configuration folder helpers from `callvote_stock.inc`. Use SourceMod’s `AutoExecConfig` directly.

## 1.0.2 — 2026-12-21

- Report `AoC-gamers` as the plugin author in SourceMod.

## 1.0.1 — 2026-12-21

- Install under `optional/` for match-only loading from `generalfixes.cfg`. Retire the previous `callvote/` copy.

## 1.0.0 — 2026-12-21

- Add Windows x86 patterns alongside the Linux symbols in the shared gamedata.
- Import the component from CallVote-Manager revision `9cf5a3d`. See the [installation notes](README.md).
