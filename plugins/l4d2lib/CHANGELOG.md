# L4D2Lib changelog

## 3.4.11 — 2026-12-26

- Use natural Traditional Chinese labels for map point types. Install the updated phrase files with the plugin.

## 3.4.10 — 2026-12-26

- Add 27 languages for all 9 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 3.4.9 — 2026-12-26

- Clarify messages about MapInfo commands, saved positions and distance readings. Install the updated Brazilian Portuguese phrase file with the plugin.

## 3.4.8 — 2026-12-26

- Revise the Spanish wording for MapInfo commands, saved positions and distance readings. Install the updated Spanish phrase file with the plugin.

## 3.4.7 — 2026-12-26

- Complete the Simplified Chinese, Japanese, Korean and Brazilian Portuguese translations. Install the full translations directory with the plugin.

## 3.4.6 — 2026-12-26

- Provide English and Spanish messages about MapInfo commands, saved positions and distance readings. Install the base and Spanish phrase files with the plugin.

## 3.4.5 — 2026-12-26

- Remove the Tank module, its mode checks and the `L4D2_OnTankFirstSpawn`, `L4D2_OnTankPassControl` and `L4D2_OnTankDeath` forwards. MapInfo remains available in every mode.
- Keep all 18 MapInfo natives, including the six `ByName` queries. Reading another map leaves the active map and its overrides selected.
- Deploy [Tank Control](../l4d_tank_control_eq/README.md) 0.1.4 or later with this update. External consumers can track Tank lifetimes with `TankControl_OnTankStartedEx`, `TankControl_OnTankControlChanged` and `TankControl_OnTankEnded`. Use the Tank ID to correlate transfers and check the end reason to distinguish death from round end.

## 3.4.4 — 2026-12-26

- Remove the unused Rounds and Survivors sources and their compile-time switches. The public API signatures are unchanged.
- Hook Tank events only in Versus and its mutations. Cancel pending death notifications when tracking stops. MapInfo remains available in every mode.

## 3.4.3 — 2026-12-26

- Remove the unused Left 4 DHooks include and its SDKHooks dependency. Keep the existing profile load order.

## 3.4.2 — 2026-12-26

- Keep map overrides readable when a section only defines boss flags. Estimate a missing start point from four first aid kits and leave a missing end point disabled.

## 3.4.1 — 2026-12-26

- Remove four native declarations, their optional markers and two forwards from the public include. They belong to the disabled Rounds and Survivors modules. The compiled provider still exposes the same MapInfo natives and Tank forwards.

## 3.4.0 — 2026-12-26

- Use `CONFOGL_LIBRARY` for MapInfo profile changes without importing Confogl natives.
- Add six `ByName` natives to query a map in the selected MapInfo file without changing the active map or saferoom data. Update the provider before loading plugins that use these natives. Existing plugins require no changes or recompilation.

## 3.3.1 — 2026-12-26

- Expose `L4D2LIB_LIBRARY` for library lookups. Share the public enum definitions with the provider. Match parameter tags to the public signatures.

## 3.3.0 — 2026-12-18

- Own MapInfo for all profiles and keep the two Last Stand chapters in the default file. Load the selected profile without a plugin dependency on Confogl.
- Reset map data on transitions, handle missing data and restore the active map after administrative edits. Keep the existing save commands.
- Deploy with Confogl 3.0.0 and Precise Saferoom Detection 0.1.0. Review local overrides before replacing the default file.
