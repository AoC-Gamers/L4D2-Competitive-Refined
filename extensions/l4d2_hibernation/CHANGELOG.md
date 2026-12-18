# L4D2 Hibernation Manager changelog

## 0.4.1 — 2026-12-18

- Allow initialization when the optional engine build number is missing or invalid. Keep the six required bindings and core hook checks mandatory.

## 0.4.0 — 2026-12-18

- Check the loaded engine symbols and required hooks at startup. Builds other than 10097 now produce a warning and can load when the checks pass. Verify sleep and wake transitions after engine updates.

## 0.3.0 — 2026-12-18

- Include the upstream Linux x86 component in Refined, with automatic loading and build 10097 gamedata.
