# L4D2 Lag Compensation Manager changelog

## 1.3.1 — 2026-12-26

- Register `L4D2_LAGCOMP_MANAGER_LIBRARY` and reuse `LagCompensationType` from the public include. The provider guard prevents the manager from requiring its own SMX.
