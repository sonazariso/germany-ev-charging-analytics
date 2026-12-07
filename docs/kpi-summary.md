# KPI summary and readiness boundary

The canonical KPI inventory is the [59-row Batch 18 readiness register](../reports/batch18_kpi_readiness_register.csv), reconciled by the
[KPI catalog](kpi-catalog.md). The status counts are:

| Readiness status | Rows |
|---|---:|
| `HEADLINE_READY` | 16 |
| `HEADLINE_READY_WITH_DATES` | 11 |
| `CONTEXT_ONLY` | 8 |
| `EXPLORATORY` | 17 |
| `NOT_SUPPORTED` | 7 |
| **Total** | **59** |

The web dashboard is a presentation layer; it does not promote the entire
register. Its visible measures are limited to the validated facts below.

## Dashboard measures

| Surface | Measures and scope | Dates/grain |
|---|---|---|
| National Summary | Equipment rows, populated charging-point slots, nominal equipment MW, nested point-power bands, equipment status | BNetzA published register; 2026-09-30; equipment/point grains kept separate |
| National Summary | BEV/PHEV passenger-car stock history | KBA national history; 33 observations from 2018-07-01 to 2026-07-01 |
| Geographic View | State charging equipment/points, fast share, >=150 kW and >=350 kW bands | BNetzA; 16 states; 2026-09-30 |
| Geographic View | State passenger-car, BEV and PHEV stock; BEV penetration | KBA state scope; 2026-07-01 |
| Geographic View | Cross-source state comparison | Descriptive, explicitly cross-snapshot: KBA 2026-07-01 vs BNetzA 2026-09-30 |
| Urban vs. Rural Charging Infrastructure | Historical BBSR Type 1–4 units, source components, charging points, fast share, >=150 kW share, and >=350 kW share | BBSR geographic stand 2025-12-31 paired with BNetzA 2026-09-30; charging-only, 400 target units from 401 source components |
| EV Fleet & Charging Regional Distribution | State BEV stock, charging points, BEV share, charging-point share, share difference in percentage points, `CONTEXT_ONLY` BEVs per point, fast-point share, and BEV penetration | KBA 2026-07-01 vs BNetzA 2026-09-30; 16 states; descriptive status-only view |

The four displayed power bands are mutually exclusive and sum to 211,253
point slots: normal (`<=22 kW`) 156,155, fast below 150 kW 14,148, high power
below 350 kW 34,000, and ultra-fast (`>=350 kW`) 6,950. The status view keeps
the exact 117,642 `In Betrieb` and 20 `In Wartung` equipment rows visible.

The national KBA total includes the published national scope. The state
comparison uses the validated 16-state total of 2,362,218 BEVs and keeps the
2,829 `Sonstige` residual outside that state sum. See
[`docs/data-dictionary.md`](data-dictionary.md) and
[`docs/geographic-methodology.md`](geographic-methodology.md) for keys,
denominators, Trier handling, BBSR boundaries, and the four web routes. Fleet
share formulas and status-only limitations are documented in the [web user
guide](web-user-guide.md) and the [Report 04 contract](report04_fleet_charging_design.md).
