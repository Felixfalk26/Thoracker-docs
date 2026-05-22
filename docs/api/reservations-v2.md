# Table Reservation System v2 (res2_*)

## 1) What changed
- Introduced a new v2 reservation stack built on `res2_*` tables with area-aware floor plans, explicit table selections, and configurable booking rules.
- Added Flyway-based, additive schema for the v2 tables while keeping legacy tables intact.
- Implemented concurrency-safe reservation/blocks using transactional locks and overlap detection.

## 2) What was added
- New entities, repositories, and services under `reservation.v2`.
- REST endpoints `/api/v2/reservations` and `/api/v2/admin/*` for creation, admin decision, and manual blocks.
- Configurable rules per restaurant (lead time, duration bounds, slot alignment, max party size).
- Integration tests validating creation, conflict handling, and manual blocking logic.

## 3) What was not touched
- Business Lunch code paths remain unchanged.
- Legacy reservation persistence and endpoints remain in place for backward compatibility.
- Existing tables outside the new `res2_*` namespace were not modified.

## 4) Runtime replacement strategy
- New v2 endpoints expose the modern reservation flow. Legacy endpoints continue to exist but should delegate to the v2 service for new bookings in future rollout phases.
- The new service enforces all reservation rules and conflict checks before persisting `res2_reservation` data.

## 5) Backward compatibility
- No destructive schema changes; legacy tables stay readable/writable.
- Old endpoints remain operable; existing data is unaffected. Migration can proxy callers to v2 incrementally without losing legacy records.

## 6) Database migration (table by table)
- `res2_area`: restaurant areas (e.g., inside/outside) with timestamps.
- `res2_table`: floor-plan tables tied to areas, capacity, and grid position metadata.
- `res2_reservation`: core reservation record including requested window, party size, notes, and audit metadata.
- `res2_reservation_table`: join table for multi-table selections.
- `res2_table_block`: staff-created blocks for walk-ins or maintenance windows.
- `res2_rule_config`: per-restaurant rule configuration (lead time, durations, slot alignment, max party size, enforcement flags).

## 7) API versioning strategy
- Legacy routes stay at `/api/**`.
- New system lives under `/api/v2/**` with explicit admin and guest flows.
- Future deprecation: legacy controllers can forward to v2 while honoring legacy DTOs.

## 8) Concurrency and locking
- Overlap checks run inside `@Transactional` methods.
- Uses `SELECT ... FOR UPDATE` via `@Lock(PESSIMISTIC_WRITE)` on overlapping accepted reservations and table blocks.
- Any overlap raises `409 CONFLICT`, preventing double-booking or conflicting blocks.

## 9) Known limitations & extension points
- No automatic table turnover; staff must release blocks manually.
- Chair rendering is visual-only; capacity enforcement relies on `res2_table.capacity`.
- Rule configuration currently read-only at runtime; extend `Res2RuleConfigService` with update endpoints to manage per-restaurant settings.
- No table-combining logic; reservations must select discrete tables.

## Diagrams
```
Restaurant -> Areas -> Tables
          \> RuleConfig
Tables <-> Reservations <-> (Admin Decisions)
Tables <-> Blocks
```
