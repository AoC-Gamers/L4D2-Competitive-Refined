# Changelog

## 0.1.2 — 2026-12-18

- Install the binary at `addons/query_rate_fix/bin/query_rate_fix_mm` instead of `addons/query_rate_fix/query_rate_fix_mm` (platform suffix omitted). Update the VDF and binary together.

## 0.1.1

- Locate the verified query-limit instruction sequence in the loaded engine instead of pinning a Build ID and fixed offset.
- Refuse to patch when the sequence is missing or appears more than once, and log the matched offset.

## 0.1.0

- Add a Linux x86 runtime guard for the global query limit path in the verified L4D2 engine build.
- Reject unknown engine builds and byte sequences before modifying executable memory.
