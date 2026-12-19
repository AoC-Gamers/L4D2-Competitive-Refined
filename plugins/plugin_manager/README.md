# Plugin Manager

Registers `pm_unload_plugins`, `pm_protect` and `pm_protect_list`. Requires SourceMod only. It protects itself and executes [protectedplugins.cfg](../../cfg/protectedplugins.cfg) on startup. Unprotected plugins unload in reverse order during match transitions. Review the protection list before using this on a customized server.

Build from the repository root with `make deps-smx` and `make build-smx`. See [metadata](metadata.json) for the imported version.

## Deferred ConVar restoration

The `plugin_manager` library exposes [plugin_manager.inc](scripting/include/plugin_manager.inc). `PM_DeferConVarRestore` copies one map of lowercase ConVar names to original strings before the calling plugin unloads. A second pending request is rejected. `PM_TakeConVarRestore` transfers ownership to the replacement with the same filename. The receiver must close the returned map.

[Confogl](../confoglcompmod/README.md#changing-profiles) uses this handoff across plugin refreshes. If the receiver never claims the map, Plugin Manager restores the values after five seconds of server timer time or when Plugin Manager unloads. No state is written to disk.

## Credits and source code

Sir, heavily influenced by keyCat. This copy and its resources come from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/plugin_manager.sp).

## Licenses and notices

The source has no separate license header. The license below comes from the SirPlease repository. See the [GPLv3 text](LICENSE).
