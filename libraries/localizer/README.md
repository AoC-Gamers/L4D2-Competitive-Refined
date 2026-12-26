# Localizer

Valve translation lookup for SourcePawn plugins. Include [`<localizer>`](include/localizer.inc) and list `localizer` in the consuming plugin’s `dependencies`. [Call Vote Manager](../../plugins/callvote_manager/README.md) uses this library at compile time.

Load the six `Localizer` phrases from [Call Vote Manager](../../plugins/callvote_manager/translations/callvote_manager.phrases.txt) before constructing the localizer. The library uses them for first-run chat notices and the consumer list.

## Credits and source code

Stanislav “Dragokas” Polshyn authored [localizer.inc](https://github.com/AoC-Gamers/CallVote-Manager/blob/9cf5a3df0fd8be611c195818a71015575c113a1a/addons/sourcemod/scripting/include/localizer.inc). Refined uses [SM-Localizer 0.96 at c989271c](https://github.com/dragokas/SM-Localizer/blob/c989271c9b7275b103ac12427d23fe760893e5b7/localizer.inc) with the SQLite shutdown safeguards from CallVote-Manager revision `9cf5a3d`. It removes the shared state hook only while waiting for another consumer. It releases the English fallback map on reinitialization. Localizer normalizes cache keys before accessing SourceMod’s built-in `StringMap`, preserving case-insensitive lookup without changing resource paths or translation text. The default resource scan skips `closecaption_*` files.

## Licenses and notices

The header is distributed under [GPL version 3](LICENSE) or later under the original header. Preserve its original notices.
