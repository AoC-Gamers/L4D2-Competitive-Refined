# Query Rate Fix

Query Rate Fix is a Linux x86 Metamod:Source plugin for L4D2 `engine_srv.so`. The engine's global connectionless query limit can use an invalid IP-tree index when rejecting a query from a newly observed address. This writes before the tree allocation and can corrupt the heap. The plugin skips only the two IP-tree writes on the global rejection path. The query still returns `false` and the engine's per-IP handling remains unchanged.

The plugin searches the loaded engine's readable executable segments for the complete instruction sequence around those writes and the return path. It applies the guard only when the sequence appears exactly once. This allows unrelated engine updates to move the code or change the module Build ID without breaking the patch. A changed or ambiguous sequence leaves the plugin unloaded and the engine untouched. The plugin does not modify the engine file on disk. The Windows package excludes this component.

Keep the engine's default query ConVars until this fix has been validated under query load. `meta list` must show Query Rate Fix loaded and the Metamod log must report the guard as applied. An unsupported engine version leaves the server running without the guard, so monitoring must treat a load failure as actionable.

## Rationale and validation

The [archived engine source](https://github.com/3kh0/left-4-dead-2/blob/main/engine/sv_ipratelimit.cpp) returns `false` when the global limit is exceeded. The newer [L4D2node decompilation](https://binaries.l4d2node.org/b/engine_srv.so/f/0x001f5570) shows the extra writes. Its function offsets differ from the installed DEV engine and are not used as patch addresses here. The instruction sequence was confirmed from the installed DEV binary; its behavior on future engine versions still requires validation. See [server configuration](../../docs/server-configuration.md#query-rate-limits) for the observed failure and default values.

Build on Linux with `make deps-metamod && make build-metamod`. Test installation and query rejection only in an empty development server. Loading the plugin without a reproducer does not prove the corruption is fixed.

The packaged [descriptor](query_rate_fix.vdf) loads `addons/query_rate_fix/bin/query_rate_fix_mm` with the platform suffix. See the [changelog](CHANGELOG.md) for the previous path.

## Credits and source code

- **Authors:** AoC-Gamers.
- **Source code:** [L4D2 Competitive Refined](https://github.com/AoC-Gamers/L4D2-Competitive-Refined/tree/develop/metamod/query_rate_fix).
- **Engine behavior references:** [Valve's archived `sv_ipratelimit.cpp`](https://github.com/3kh0/left-4-dead-2/blob/main/engine/sv_ipratelimit.cpp) and [SirPlease's L4D2node binary catalog](https://binaries.l4d2node.org/b/engine_srv.so/c/CIPRateLimit). This component contains no copied Valve implementation.

## Licenses and notices

GPL-3.0-only. See [LICENSE](LICENSE).
