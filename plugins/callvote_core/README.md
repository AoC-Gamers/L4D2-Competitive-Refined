# Call Vote Core

Dedicated L4D2 servers on Linux and Windows x86 require DHooks and the six engine signatures in [callvote_core.games.txt](gamedata/callvote_core.games.txt). Install the gamedata and `optional/callvote_core.smx` together. Remove any older `l4d2_votes.smx` provider before loading the plugin. Keep `sm_callvote_core_enable 1` for competitive play. Disabling it bypasses all Core request policies, including the match-specific checks.

The [callvote_core API](scripting/include/callvote_core.inc) separates requests from confirmed votes. Read request data during the callback. Core caches callbacks in plugin order, skips paused consumers and stops on the first veto or callback error. A listener count change, plugin unload or Core pause invalidates the list. The controller can also start a vote without a request. ReadyUp and Pause continue reading the live controller through BuiltinVotes for panel visibility.

The provider registers only `callvote_core`. Use `CALLVOTE_CORE_LIBRARY` in library checks. Remove older providers and rebuild consumers that expect `l4d2_votes`. Replace `sm_l4d2_votes_enable` with `sm_callvote_core_enable` in server configs. Install the new gamedata with the updated signature keys. The retired API also used `callvote_core`, so verify the installed version and the `CallVoteCore_*` natives when upgrading.

Core 2.0 changes the binary interface of both context lookups. Rebuild and deploy Manager, Pause, Block Trolls, Annoyance/Exploit Fixes and any external consumers together with Core. Use `CallVoteCore_GetRequest(requestId, request)` with an `CallVoteCoreRequest` and `CallVoteCore_GetVote(voteId, vote)` with an `CallVoteCoreInfo`. The compiler supplies the size in cells. An incompatible size or expired ID returns `false` and leaves the output unchanged.

Build with `make deps-smx` and `make build-smx`. On a server, verify the six hooks, switch profiles, try a blocked request and then check a successful vote through completion. Confirm that spectators cannot change the electorate.

Windows patterns match once each in the x86 2.2.4.3 server.dll (SHA-256 `6c543884961f87b8a86cebfc980eabc8501b63387397f1ee583d9e32cecc9950`). Verify detours and real votes on Windows SRCDS before deployment.

## Credits and source code

lechuga, [CallVote-Manager at 9cf5a3d](https://github.com/AoC-Gamers/CallVote-Manager/tree/9cf5a3df0fd8be611c195818a71015575c113a1a). The public headers require only the SourceMod SDK. Consumers using SteamIDTools must include their own adapters.

## Licenses and notices

The imported Core and includes are covered by [GPL version 3](LICENSE). Preserve the individual file headers and [upstream notices](https://github.com/AoC-Gamers/CallVote-Manager/blob/9cf5a3df0fd8be611c195818a71015575c113a1a/NOTICES.md).
