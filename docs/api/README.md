# Thoracker API

Das Backend für die Thoracker-Plattform — REST-API auf **Spring Boot 3.3** mit **Java 17**, **MySQL**, **Firebase Auth** und **Stripe**.

## Quick Facts

| Eigenschaft | Wert |
|-------------|------|
| Base URL (Prod) | `https://api.beetwo.dev` |
| Port (lokal) | `8090` |
| Währung | CHF |
| Auth | Firebase ID Token (`Authorization: Bearer …`) |
| Admin | Firebase Custom Claim `admin: true` |
| Medien | `/media/**` (Menü-Bilder) |
| Webhooks | `POST /api/webhooks/stripe` (öffentlich) |

## Domänen-Übersicht

```
/api/me                    → Profil, Status, Lösch-Anfrage
/api/menu-items            → Speisekarte CRUD
/api/business-lunch/orders → Mittags-Bestellungen
/api/reservations          → Reservierungen v1 (Legacy)
/api/v2/**                 → Reservierungen v2 (Floor Plan)
/api/vouchers              → Gutschein-Kauf & Einlösung
/api/me/wallet             → Wallet & Transaktionen
/api/admin/**              → Admin-only Endpoints
/api/webhooks/stripe       → Stripe Events
```

## Authentifizierung

Jeder Request unter `/api/**` (ausser Webhook) benötigt einen gültigen Firebase ID Token:

```http
GET /api/me
Authorization: Bearer <firebase-id-token>
Accept: application/json
```

**Admin-Routen** (`/api/admin/**`) erfordern zusätzlich `admin: true` im JWT Custom Claim → Spring Security `ROLE_ADMIN`.

**Öffentliche Pfade:** `/api/webhooks/stripe`, `/public/**`, `/media/**`

→ Details: [Admin-Benutzerverwaltung](../guides/admin-user-management.md)

## Pagination

Standard-Query-Parameter für Listen:

- `page` (Default: `0`)
- `size` (Default: `10`)
- `sort` (optional, Spring Pageable)

## Fehlercodes (typisch)

| Code | Bedeutung |
|------|-----------|
| `401` | Token fehlt oder ungültig |
| `403` | Kein Admin-Zugriff |
| `404` | Ressource nicht gefunden |
| `409` | Konflikt (z. B. Tisch bereits belegt, Cooldown) |
| `502` | Firebase-Kommunikationsfehler |

## Weiterführende Docs

- [Vollständige Endpoint-Referenz](endpoints.md)
- [Reservierungen v2](reservations-v2.md)
- [Business Lunch](business-lunch.md)
- [Gutscheine & Wallet](vouchers-wallet.md)
- [Datenbank-Schema](../architecture/database.md)
- [Deployment](../guides/deployment.md)
