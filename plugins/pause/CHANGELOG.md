# Pause plugin changelog

## 6.12.2 — 2026-12-17

- Announce a server-initiated resume without naming Console as an administrator. Keep the player's name for admin commands.

## 6.12.1 — 2026-12-17

- Resolve the ReadyUp server name on each pause panel refresh, including automatic pauses and servers running without ReadyUp.

## 6.12.0 — 2026-12-17

- Hide elapsed time when the owner provides a countdown or play is resuming. Use neutral labels for server pauses.

## 6.11.1 — 2026-12-17

- Release the engine pause if a Versus half ends during plugin recovery. Preserve the round reset notification without announcing a live round. Keep map teardown free of client commands.

## 6.11.0 — 2026-12-17

- Resolve the panel limit using match, server and human capacity in order. Preserve other votes and menus and show the active ReadyUp configuration.
- Allow owners to publish status text and server pauses to display their trigger. Clear details on takeover or resume.

## 6.10.0 — 2026-12-17

- Add exclusive plugin pauses, caller-bound IDs, type queries and ownership loss notifications.
- Preserve the existing pause forwards and team-ready flow. Allow an admin to override a plugin pause even during its release countdown.
- Clear delayed pauses and countdowns on round and map resets. Start the release countdown when the owner unloads.
