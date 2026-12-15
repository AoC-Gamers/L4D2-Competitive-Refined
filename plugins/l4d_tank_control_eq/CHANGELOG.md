# L4D2 Tank Control changelog

## 0.1.0 — 2026-12-15

- Track each Tank through controller changes. Report primary and substitute IDs, their relationship and confirmed transitions through the new `TankControl_*` natives and forwards.
- Keep `GetTankSelection` and the existing queue forwards. Guard commands and debug output when a human controller is unavailable.
