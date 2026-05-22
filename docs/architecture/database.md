# Datenbank-Schema

Thoracker nutzt **MySQL 8** mit dem Schema `thoracker`. Hibernate `ddl-auto=update` verwaltet das Schema zur Laufzeit; zusätzliche DDL-Skripte liegen unter `docs/sql/`.

## Domänen-Übersicht

```
menu_items                    → Speisekarte
business_lunch_orders         → Mittags-Bestellungen
business_lunch_order_items    → Positionen (Preis-Snapshot)
business_lunch_order_comments → Kommentare

reservations                  → Legacy v1
res2_area                     → Bereiche (Innen/Aussen)
res2_table                    → Tische mit Position
res2_reservation              → v2 Reservierungen
res2_reservation_table        → M:N Tisch-Zuordnung
res2_table_block              → Manuelle Blockierungen
res2_rule_config              → Buchungsregeln pro Restaurant

vouchers                      → Gutscheine
wallets                       → User-Guthaben
wallet_transactions           → Ledger

user_profiles                 → Gäste-Profile
user_deletion_requests        → DSGVO-Löschanfragen
stripe_webhook_events         → Idempotente Webhook-Dedup
audit_log                     → Audit-Trail
```

## Wichtige Tabellen

### `menu_items`

| Spalte | Typ | Beschreibung |
|--------|-----|--------------|
| `id` | BIGINT | PK |
| `name` | VARCHAR | Gerichtname |
| `description` | TEXT | Beschreibung |
| `price` | DECIMAL | Preis in CHF |
| `enabled` | BOOLEAN | Sichtbar in App |
| `seasonal` | BOOLEAN | Tageskarte |
| `image_path` | VARCHAR | Relativer Pfad unter `/media/` |

### `res2_table`

| Spalte | Typ | Beschreibung |
|--------|-----|--------------|
| `id` | BIGINT | PK |
| `area_id` | FK | Bereich |
| `label` | VARCHAR | Tisch-Bezeichnung |
| `capacity` | INT | Plätze |
| `position_x`, `position_y` | DOUBLE | Floor-Plan Position |
| `status` | ENUM | `ACTIVE`, etc. |

### `res2_reservation`

| Spalte | Typ | Beschreibung |
|--------|-----|--------------|
| `status` | ENUM | `REQUESTED`, `ACCEPTED`, `REJECTED`, `CANCELLED` |
| `party_size` | INT | Personen |
| `start`, `end` | DATETIME | Zeitfenster |
| `restaurant_id` | VARCHAR | z. B. `thoracker-1` |

### `vouchers`

| Spalte | Typ | Beschreibung |
|--------|-----|--------------|
| `code_hash` | VARCHAR | SHA-256 des Codes |
| `amount_cents` | INT | Wert |
| `status` | ENUM | `PENDING`, `ACTIVE`, `REDEEMED`, `VOID` |
| `purchaser_uid` | VARCHAR | Käufer |

### `wallets`

| Spalte | Typ | Beschreibung |
|--------|-----|--------------|
| `user_uid` | VARCHAR | Firebase UID |
| `balance_cents` | INT | Aktueller Saldo |
| `version` | INT | Optimistic Lock |

## Migrationen

| Quelle | Inhalt |
|--------|--------|
| `db/migration/V1__res2_schema.sql` | Reservierung v2 Tabellen |
| [voucher-wallet-ddl.sql](../sql/voucher-wallet-ddl.sql) | Voucher & Wallet |
| [user-profile-ddl.sql](../sql/user-profile-ddl.sql) | Profile & Deletion |

## Setup (lokal)

```sql
CREATE DATABASE thoracker CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

Dann API starten — Hibernate legt fehlende Tabellen an.

## Indizes & Concurrency

- Reservierung v2: Pessimistic Lock bei Overlap-Checks
- Wallet: `@Version` für concurrent Updates
- Webhook Events: Unique Constraint auf Stripe Event ID
