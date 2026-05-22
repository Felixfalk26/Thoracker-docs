# Gutscheine & Wallet

Das Gutschein- und Wallet-System ermöglicht den Kauf digitaler Gutscheine, deren Einlösung als Guthaben und die Verwendung bei Business-Lunch-Bestellungen.

## Gutschein-Flow

```
Gast kauft Gutschein (Stripe)
        ↓
Code: THR-XXXX-XXXX-XXXX-XXXX (Anzeige)
Hash in DB gespeichert (SHA-256)
        ↓
Empfänger löst ein → Wallet-Guthaben
        ↓
Guthaben bei Business Lunch anwendbar
```

## Gutschein kaufen

```http
POST /api/vouchers/purchase
Authorization: Bearer <token>
```

```json
{
  "amountCents": 5000,
  "recipientType": "SELF",
  "recipientEmail": "gast@example.com",
  "messageCustom": "Guten Appetit!"
}
```

| Feld | Regeln |
|------|--------|
| `amountCents` | Min. 500, Max. 50000 (CHF 5.00 – 500.00) |
| `recipientType` | `SELF`, `EMAIL`, `SMS` |

**Response:** `voucherId`, `paymentIntentClientSecret`, `voucherCodeDisplay`

## Gutschein einlösen

```http
POST /api/vouchers/redeem
```

```json
{ "code": "THR-ABCD-EFGH-IJKL-MNOP" }
```

→ Gutschrift auf Wallet des eingeloggten Users.

## Wallet

### Saldo abfragen

```http
GET /api/me/wallet
GET /api/me/wallet/transactions?page=0&size=20
```

### Transaktionstypen

| Typ | Beschreibung |
|-----|--------------|
| `VOUCHER_REDEEM` | Gutschein eingelöst |
| `ORDER_APPLY` | Bei Bestellung verwendet |
| `ORDER_REFUND` | Rückerstattung (geplant) |
| `ADJUSTMENT` | Manuelle Admin-Korrektur |

## Admin

### Gutscheine

```http
GET  /api/admin/vouchers?status=ACTIVE&q=THR
GET  /api/admin/vouchers/{id}
POST /api/admin/vouchers/{id}/void
POST /api/admin/vouchers/{id}/force-redeem
```

**Void:** Storniert offene Gutscheine (nicht bereits eingelöst).  
**Force-Redeem:** Admin löst für beliebigen User ein.

### Wallet

```http
GET  /api/admin/wallets/{uidOrEmail}
POST /api/admin/wallets/{uidOrEmail}/adjust
```

```json
{
  "amountCents": 1000,
  "note": "Kulanz-Gutschrift"
}
```

`amountCents` kann negativ sein (Debit).

## Sicherheit

- Gutschein-Codes werden **gehasht** gespeichert — Klartext nur bei Erstellung
- Audit-Log für Void, Redeem, Adjustments
- Optimistic Locking auf Wallet-Balance

## Geplant

- E-Mail/SMS-Versand (`recipientType` modelliert, Versand-Logik offen)
- QR-Code auf Gutschein (ZXing im Backend-Stack)
- Ablaufdatum (`expiresAt`) — optional setzbar

→ DDL: [voucher-wallet-ddl.sql](../sql/voucher-wallet-ddl.sql)
