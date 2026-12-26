# [L4D2] Block Bot Pills changelog

## 1.0.2 — 2026-12-26

- Rely on SourceMod to enforce the required Actions extension at load time. Remove the duplicate actionslib check and startup error.
- Declare SDKTools directly for entity and weapon operations. Servers can load the plugin without Left 4 DHooks or SDKHooks.
