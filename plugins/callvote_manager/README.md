# Call Vote Manager

Load `optional/callvote_manager.smx` after Left 4 DHooks and [Core](../callvote_core/README.md). Build with `make deps-smx` and `make build-smx`. The package includes both common and Manager phrases. The private [localization module](scripting/callvote_manager/printlocalized.sp) uses [Localizer](../../libraries/localizer/README.md) and [Language Manager](../../libraries/language_manager/README.md) for vote labels. [Campaign Manager](../../libraries/campaign_manager/README.md) supplies campaign and chapter names. SQL logging, vote restrictions with their admin panels and kick quotas remain outside this package.

Manager executes `cfg/sourcemod/callvote_manager.cfg` only if it exists. It does not create the file. Review existing overrides before upgrading. Keep `sm_cvm_enable`, `sm_cvm_builtin_vote` and `sm_cvm_self_immunity` enabled to retain the protections previously enforced by Annoyance. The default policy also restricts spectators, bots, SourceTV, administrative targets and votes unavailable in the current game mode. It applies a minimum 5.5-second interval and the engine creation timer. Announcements and named ballot progress are enabled by default. See the [policy and settings](https://github.com/AoC-Gamers/CallVote-Manager/blob/9cf5a3df0fd8be611c195818a71015575c113a1a/docs/manager/README.md).

Check team and self-kicks, BuiltinVotes cooldown, admin immunity during pause, the Block Trolls loading window and CEDAPug restrictions on the server. A veto should produce at most one rejection message.

With `sm_cv_log_mode 2`, Manager writes the categories enabled by `sm_cvm_debug_mask` to `logs/callvote_manager.log` under the active SourceMod directory. Update log monitors to use this path. Existing files stay in place.

## Credits and source code

lechuga, [CallVote-Manager at 9cf5a3d](https://github.com/AoC-Gamers/CallVote-Manager/tree/9cf5a3df0fd8be611c195818a71015575c113a1a), including the language and campaign helpers. Stanislav “Dragokas” Polshyn authored Localizer. Refined uses its own copies of Colors, Left 4 DHooks and BuiltinVotes. The build uses the BuiltinVotes header. The extension is optional at runtime and registers the library as `builtinvotes`.

## Licenses and notices

Manager and its original helpers use [GPL version 3](LICENSE). Localizer carries its own GPL version 3 or later notice. Preserve individual headers and [upstream notices](https://github.com/AoC-Gamers/CallVote-Manager/blob/9cf5a3df0fd8be611c195818a71015575c113a1a/NOTICES.md).
