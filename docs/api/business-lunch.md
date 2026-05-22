# Business Lunch API

Business Lunch ermöglicht Gästen, Mittagsgerichte im Voraus zu bestellen, optional Wallet-Guthaben anzurechnen und den Rest via Stripe zu bezahlen.

> **Hinweis:** Die aktuellen Endpoints liegen unter `/api/business-lunch/orders` — nicht unter dem älteren Pfad `/api/business-lunches`.

## Flow

```
Gast wählt Gerichte + Abholzeit
        ↓
POST /api/business-lunch/orders
        ↓
API validiert Menü, berechnet Total, erstellt Stripe PaymentIntent
        ↓
App: PaymentSheet (falls Restbetrag > 0)
        ↓
Stripe Webhook → paymentStatus = SUCCEEDED
        ↓
Admin: accept → decline → complete
```

## Konfiguration

| Parameter | Default | Beschreibung |
|-----------|---------|--------------|
| `app.business-lunch.reservation-min-lead-hours` | `2` | Mindest-Vorlauf in Stunden |
| `app.business-lunch.reservation-max-days` | `30` | Max. Tage im Voraus buchbar |

## Gast-Endpoints

### Bestellung erstellen

```http
POST /api/business-lunch/orders
Authorization: Bearer <token>
Content-Type: application/json
```

```json
{
  "reservationTime": "2026-05-22T12:00:00",
  "noteFromCustomer": "Ohne Zwiebeln",
  "items": [
    { "menuItemId": 1, "quantity": 2 },
    { "menuItemId": 5, "quantity": 1 }
  ],
  "applyWalletCents": 500
}
```

**Response:** `BusinessLunchResponse` mit `paymentIntentClientSecret` (falls Stripe-Zahlung nötig).

### Eigene Bestellungen

```http
GET /api/business-lunch/orders?status=SUBMITTED&page=0&size=10
GET /api/business-lunch/orders/{id}
POST /api/business-lunch/orders/{id}/cancel
```

### Kommentare

```http
POST /api/business-lunch/orders/{id}/comments
GET  /api/business-lunch/orders/{id}/comments
```

## Admin-Endpoints

```http
GET  /api/admin/business-lunch/orders
GET  /api/admin/business-lunch/orders/{id}
POST /api/admin/business-lunch/orders/{id}/accept
POST /api/admin/business-lunch/orders/{id}/decline
POST /api/admin/business-lunch/orders/{id}/cancel
POST /api/admin/business-lunch/orders/{id}/complete
PATCH /api/admin/business-lunch/orders/{id}
```

## Status-Modell

### Order Status

| Status | Bedeutung |
|--------|-----------|
| `SUBMITTED` | Eingegangen, wartet auf Küche |
| `ACCEPTED` | Angenommen |
| `DECLINED` | Abgelehnt (Refund) |
| `CANCELLED` | Storniert |
| `COMPLETED` | Abgeholt / erledigt |

### Payment Status

Spiegelt Stripe PaymentIntent: `REQUIRES_PAYMENT_METHOD`, `SUCCEEDED`, `CANCELED`, `REFUNDED`, etc.

**Accept** erfordert `paymentStatus = SUCCEEDED`.

## Validierung

- Jedes `menuItemId` muss existieren und `enabled = true` sein
- Preise kommen immer vom Backend (Snapshot in Order Items)
- Duplikate in `items` werden zusammengeführt
- Wallet-Abzug darf Total nicht übersteigen

→ Vollständige Referenz: [endpoints.md](endpoints.md#business-lunch-orders-apibusiness-lunchorders)
