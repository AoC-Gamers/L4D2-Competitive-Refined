# Plugin Manager

Registers `pm_unload_plugins`, `pm_protect` and `pm_protect_list`. Requires SourceMod only. It protects itself and executes [protectedplugins.cfg](../../cfg/protectedplugins.cfg) on startup. Unprotected plugins unload in reverse order during match transitions. Review the protection list before using this on a customized server.

Build from the repository root with `make deps-smx` and `make build-smx`. See [metadata](metadata.json) for the imported version.

## Shared plugins

The shipped [protectedplugins.cfg](../../cfg/protectedplugins.cfg) sets `pm_protect_shared 1`. On each unload and `pm_protect_list`, the manager combines explicit protections with the direct `sm plugins load` entries in [cfg/sharedplugins.cfg](../../cfg/sharedplugins.cfg). Paths are relative to the plugin directory. Matching ignores case and accepts a missing `.smx` suffix. Use one command per line. Comments, nested `exec` files and profile-specific lists do not add protections.

Confogl still executes the load list so missing plugins can start. SourceMod skips plugins already in memory. The manager still unloads failed plugins for recovery. Manual unloads and process restarts remain possible. Shared plugins must handle changes of mode and provider availability without depending on `OnPluginEnd`.

Set `pm_protect_shared 0` to use only explicit protections and Plugin Manager itself on the next unload. This is also the default for installations with an older configuration. If the global list cannot be read, the manager logs an error and uses only those protections. Install Plugin Manager 1.2.0 before removing duplicate protections from a custom CFG.

## Deferred ConVar restoration

The `plugin_manager` library exposes [plugin_manager.inc](scripting/include/plugin_manager.inc). `PM_DeferConVarRestore` copies one map of lowercase ConVar names to original strings before the calling plugin unloads. A second pending request is rejected. `PM_TakeConVarRestore` transfers ownership to the replacement with the same filename. The receiver must close the returned map.

[Confogl](../confoglcompmod/README.md#changing-profiles) uses this handoff across plugin refreshes. If the receiver never claims the map, Plugin Manager restores the values after five seconds of server timer time or when Plugin Manager unloads. No state is written to disk.

The compile-time stock `PM_OverrideConVar` lets a plugin keep its own temporary overrides in a `StringMap`. It saves the original string only on the first write. Call `PM_RestoreConVars` and delete the map on release. This local snapshot is independent of the handoff between Confogl instances.

## Credits and source code

Sir, heavily influenced by keyCat. This copy and its resources come from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/plugin_manager.sp).

## Licenses and notices

The source has no separate license header. The license below comes from the SirPlease repository. See the [GPLv3 text](LICENSE).
