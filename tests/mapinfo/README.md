# MapInfo server check

Run `make deps`, `make validate-cfg`, `make test-confogl` and `make package` at the repository root. The probe compiles in the test suite and stays out of the distribution.

Use a disposable local Versus server with the packaged `base/` and `competitive/` trees. Build the probe with the same SourceMod compiler and include directory as the plugins, adding `-iplugins/confoglcompmod/scripting/include` and `-iplugins/l4d2lib/scripting/include`. Install it as `addons/sourcemod/plugins/mapcheck.smx`. Add `pm_protect mapcheck.smx` to the disposable server's `cfg/protectedplugins.cfg` before startup.

1. Start on `c1m1_hotel`. Run `sm_forcematch zm1v1`, wait for the automatic restart and run `mapinfo_check` in the server console.
2. Expect `[MapCheck] PASS zm1v1 c1m1_hotel`. The probe compares the live provider with a separate read of the selected file, including origins, radii, Tank overrides, item limits, missing-key defaults and score distance.
3. Run `sm_forcechangematch <profile>` for each remaining entry in [the voting menu](../../plugins/match_vote/configs/matchmodes.txt). Require a PASS for the requested profile and map after each transition. Inspect SourceMod logs for errors.
   For profiles without a local `mapinfo.txt`, such as ScavOgl, the probe checks the default file in `configs/l4d2lib/`.
4. Run `sm_resetmatch` and confirm `confogl_customcfg` is empty. Discard the instance.

The test covers server-side data and lifecycle. It does not exercise player interactions.
