# Architektur

## Systemübersicht

Thoracker folgt einer **API-first**, **mobile-first** Architektur. Die Flutter-App ist ein dünner Client; Business-Logik, Persistenz und Zahlungen liegen im Spring-Boot-Backend.

```
                    ┌─────────────────────────────────────┐
                    │           Gäste & Admin             │
                    │         (THAPP / Flutter)           │
                    └─────────────────┬───────────────────┘
                                      │
                         Firebase ID Token (JWT)
                                      │
                    ┌─────────────────▼───────────────────┐
                    │         Thoracker-API               │
                    │    Spring Boot · Port 8090          │
                    │  ┌─────────┬─────────┬──────────┐  │
                    │  │ Security│ Services│Controllers│ │
                    │  └─────────┴─────────┴──────────┘  │
                    └───┬─────────┬─────────┬───────────┘
                        │         │         │
              ┌─────────▼──┐  ┌───▼───┐  ┌──▼──────────┐
              │   MySQL    │  │ Stripe│  │ Firebase    │
              │  thoracker │  │  CHF  │  │ Admin SDK   │
              └────────────┘  └───────┘  └─────────────┘
                        │
              ┌─────────▼──────────┐
              │  /var/app/media    │
              │  (Menü-Bilder)     │
              └────────────────────┘
```

## Komponenten

### THAPP (Client)

- **Rolle:** UI, lokaler State, Stripe PaymentSheet, Firebase Auth SDK
- **Kein Offline-First:** Alle Daten über REST
- **Admin:** Gleiche App, Zugriff via JWT Claim

### Thoracker-API (Server)

- **Rolle:** Business-Logik, DB, Stripe PaymentIntents, Webhooks, Audit
- **Security:** Stateless, Firebase Token Filter, Role-based Admin
- **Scheduling:** Cron für DSGVO User-Purge (02:00 Uhr)

### Firebase

- **Auth:** Login, Google Sign-In, Custom Claims (`admin`)
- **Kein Firestore** in der aktuellen Architektur — nur Identity

### Stripe

- PaymentIntents für Business Lunch & Gutscheine
- Webhook für `payment_intent.succeeded` etc.
- Refunds bei Storno/Ablehnung
- Währung: **CHF**

### MySQL

- Primäre Persistenz (JPA/Hibernate)
- Tabellen für Menü, Orders, Reservierungen (v1 + v2), Vouchers, Wallets, Profile

→ Schema: [database.md](database.md)

## Request-Flow (Beispiel: Business Lunch)

```
1. User wählt Gerichte in THAPP
2. POST /api/business-lunch/orders (+ optional Wallet-Abzug)
3. API erstellt Order + Stripe PaymentIntent
4. App öffnet PaymentSheet mit clientSecret
5. Stripe Webhook → API setzt paymentStatus = SUCCEEDED
6. Admin sieht Order in Queue → accept/decline/complete
```

## Request-Flow (Beispiel: Reservierung v2)

```
1. Admin definiert Bereiche & Tische (Tischplan-Editor)
2. Gast wählt Datum, Zeit, Tisch(e) visuell
3. POST /api/v2/reservations
4. API prüft Overlap (Pessimistic Lock) → 409 bei Konflikt
5. Status: REQUESTED
6. Admin: POST /api/v2/admin/reservations/{id}/decision → ACCEPTED/REJECTED
```

## Sicherheitsmodell

| Layer | Mechanismus |
|-------|-------------|
| Transport | HTTPS (Prod) |
| Auth | Firebase Bearer Token |
| Admin | Custom Claim → `ROLE_ADMIN` |
| Anti-Spam | Reservierungs-Cooldown (3/10 Min.) |
| Payments | Stripe Webhook Signature Verification |
| Audit | `audit_log` für kritische Aktionen |
| DSGVO | Löschanfrage + Scheduled Purge |

## Versionierung

| System | Pfad | Status |
|--------|------|--------|
| Reservierungen v1 | `/api/reservations` | Legacy, aktiv |
| Reservierungen v2 | `/api/v2/**` | Primary (App nutzt v2) |

Beide Systeme laufen parallel — keine Breaking Changes für Legacy-Daten.

## Skalierung & Erweiterbarkeit

- **Multi-Restaurant:** `restaurantId` in v2 (aktuell: `thoracker-1`)
- **API-first:** Web-Widget, KDS, POS könnten gleiche API nutzen
- **Medien:** Filesystem heute — S3/Blob Storage als Upgrade-Pfad
