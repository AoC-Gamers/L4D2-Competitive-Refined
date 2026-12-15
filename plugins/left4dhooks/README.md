# Left 4 DHooks Direct

Provides the Left 4 DHooks API. Requires SourceMod with SDKTools, SDKHooks and DHooks. Keep the L4D2 gamedata, activity data and public includes in sync with the plugin. The upstream updater is disabled. The [Lux library gamedata](gamedata/lux_library.txt) supports the bundled Lux include used by [Rock Trace Unblock](../l4d2_rock_trace_unblock/README.md).

The supplied [SourceMod CFG](cfg/left4dhooks.cfg) sets `l4d2_addons_eclipse` to 0, disabling client addons. Merge server overrides before installation. Plugin Manager keeps this provider loaded across match changes.

Build from the repository root with `make deps-smx` and `make build-smx`. See [metadata](metadata.json) for the imported version.

## Credits and source code

SilverShot (Silvers), LuxLuma and the contributors credited in the source, including ProdigySim, Downtown1, Visor, Attano and Accelerator74. [Author repository](https://github.com/SilvDev/Left4DHooks). This copy and its resources come from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/left4dhooks.sp).

## Licenses and notices

The main plugin uses GPLv3 or later. Individual headers retain their own terms, including the AlliedModders linking exception in left4dhooks.inc. See the [GPLv3 text](LICENSE).
