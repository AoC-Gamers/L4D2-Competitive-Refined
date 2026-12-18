# L4D2 Water Slowdown

Deadman and ProMod Elite apply a movement multiplier to survivors in water and Jockeys riding them. [Slowdown Control](../l4d2_slowdown_control/README.md) handles top speed limits separately, including Tank fights.

Build with `make deps-smx` and `make build-smx`. Install the updated CFGs and plugins together. For a custom profile, add `sm plugins load optional/l4d2_water_slowdown.smx` after `sm plugins load confoglcompmod.smx` in `confogl_plugins.cfg`. Requires [Confogl](../confoglcompmod/README.md) 3.0.0 or later and SDKTools. The plugin waits for the configured map and also supports loading into a ready match.

- `confogl_waterslowdown` defaults to `1`. Setting it to `0` releases the penalty immediately.
- `confogl_slowdown_factor` defaults to `0.90`. A value of `1.0` leaves movement unchanged.

Keep these settings out of profiles that omit this plugin. On a test server, check entry, jumping and exit in shallow water, riding a survivor across the water line, and unloading the profile while in water. Check that switching to ZoneMod unloads this plugin.

## Credits and source code

Confogl Team and A1m&#96;, [WaterSlowdown in SirPlease and contributors' revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/confoglcompmod/WaterSlowdown.sp). Refined extracted the module, moved movement checks to SDKTools and added per-client restoration.

## Licenses and notices

The [GPLv3 text](LICENSE) accompanies this adaptation of the Confogl module. The upstream module has no separate license header. See the [Confogl notices](../confoglcompmod/README.md#licenses-and-notices).
