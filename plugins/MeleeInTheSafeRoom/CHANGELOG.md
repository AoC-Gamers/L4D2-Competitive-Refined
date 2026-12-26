# Melee in the Saferoom changelog

## 3.1.1 — 2026-12-26

- Use `CONFOGL_LIBRARY` for both the initial availability check and subsequent library load and unload callbacks.

## 3.1.0 — 2026-12-18

- Skip the outgoing map during profile replacement. Keep early model, script and Scout precaching on normal map starts. Wait for assets before spawning weapons.
