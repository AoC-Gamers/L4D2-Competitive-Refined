# L4D2 Hibernation Manager

The Linux x86 package loads the extension automatically. Build 10097 is the reference for L4D2 dedicated servers. The build number is optional and used only for diagnostics. Windows packages omit this extension.

## Installation and checks

Install the binary, `l4d2_hibernation.autoload` and [gamedata](gamedata/l4d2_hibernation.games.txt) together. Keep one copy if the server already installs the standalone release. Check `sm exts list` for version 0.4.1. Both `l4d2_hibernation_block` and `l4d2_hibernation_preserve_sourcetv` default to 0. Neither setting is required by [Confogl](../../plugins/confoglcompmod/README.md#empty-server-policy).

Consumers compile against [l4d2_hibernation.inc](include/l4d2_hibernation.inc). The library exposes the current state, bounded wake requests, normal sleep requests and transition forwards. A pre-entry veto delays another evaluation by at least 250 ms. See the [upstream API guide](https://github.com/AoC-Gamers/L4D2-Hibernation-Manager/blob/c0514faee11df51a5eb53280f433e08677ea0453/docs/api/README.md).

## Engine compatibility

The six required bindings cover the game server, hibernation state and update functions, reservation cookie, sleep transition and dedicated host frame. Each address must match the expected symbol in the loaded `engine_srv.so`. A failed required binding or core hook prevents initialization.

The extension calls `build_number` only when the address matches the expected engine symbol. A missing or mismatched symbol, a nonpositive result or a build other than 10097 produces a warning and allows initialization to continue.

A symbol match alone cannot establish behavioral compatibility. After engine updates, verify the veto, wake and sleep cycle on a disposable server. The optional SourceTV path additionally checks the bot disconnect site and HLTV client identification. Verify these again after an engine or SourceMod update.

Run `make deps`, `make build-extensions` and `make test-hibernation` on Linux. The build uses the SafetyHook revision referenced by the pinned SourceMod SDK, including its bundled Zydis. The policy tests and SourcePawn probes stay outside the server ZIP. Test [the cycle probe](../../tests/hibernation/cycle.sp) only on an empty disposable server. It explicitly requests wake and sleep transitions.

## Credits and source code

[AoC-Gamers, L4D2 Hibernation Manager at c0514fae](https://github.com/AoC-Gamers/L4D2-Hibernation-Manager/tree/c0514faee11df51a5eb53280f433e08677ea0453). Refined builds the imported sources with its own SDK layout. Version 0.4.1 includes the same compatibility checks and tests as the local standalone extension, based on this original import.

## Licenses and notices

The extension uses [GPLv3](LICENSE). The [upstream notices](NOTICE.md) cover the SourceMod SDK exception, SafetyHook, Zydis and Zycore.
