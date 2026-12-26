# Precise saferoom detection changelog

## 0.1.2 — 2026-12-26

- Require the corresponding MapInfo point for each radius check. Static boss flags alone cannot create a saferoom at the world origin. Exact boxes still take priority.
- Expose `L4D2_SAFEROOM_DETECT_LIBRARY` and check `L4D2LIB_LIBRARY` before reading MapInfo points.

## 0.1.1 — 2026-12-26

- Expose `L4D2_SAFEROOM_DETECT_LIBRARY` for library lookups. Document public API parameters in the include.

## 0.1.0 — 2026-12-18

- Keep exact boxes as the first choice. Use L4D2Lib for radius checks on other maps and track its availability during plugin changes.
- Remove imports of the Confogl MapInfo API. Update alongside L4D2Lib and Confogl.
