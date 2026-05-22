# THAPP — Thoracker Mobile App

Die **Flutter-App** für Restaurant THORACKER — Gäste-Experience und Admin-Oberfläche in einer Cross-Platform-Anwendung.

## Quick Facts

| Eigenschaft | Wert |
|-------------|------|
| Framework | Flutter (SDK ≥ 3.0) |
| Version | 1.0.0 |
| API | `https://api.beetwo.dev` |
| Auth | Firebase Auth + Google Sign-In |
| Payments | Stripe PaymentSheet |
| Locale | `de_CH` (Schweizer Deutsch, CHF) |
| Restaurant-ID | `thoracker-1` |
| Theme | Dark Luxury (Gold `#C9A85D`) |

## Plattformen

- iOS & Android (primär)
- Web
- Windows, macOS, Linux (Flutter Desktop)

## App-Struktur

```
Login / Register
    ↓
ProfileGate (Profil vollständig? Löschung pending?)
    ↓
HomeScreen
├── Start (Feature-Grid)
├── Bestellungen (🔜 Platzhalter)
└── Profil (Einstellungen, Logout)
```

## Gäste-Features

### Start-Grid

| Modul | Beschreibung |
|-------|--------------|
| **Speisekarte** | Alle aktiven Gerichte mit Bild und CHF-Preis |
| **Tageskarte** | Saisonale Gerichte (`seasonal = true`) |
| **Business Lunch** | Vorbestellung Mo–Fr, 11:30–14:30 |
| **Tischreservierung** | Visueller Tischplan, Anfrage an Betrieb |
| **Kontakt** | Adresse, Öffnungszeiten, Maps/Tel/E-Mail |
| **Gutscheine** | Kaufen, einlösen, Guthaben anzeigen |

### Auth & Profil

- E-Mail/Passwort Login & Registrierung
- Google Sign-In (Firebase)
- Profil-Setup bei Erstanmeldung (Adresse, Name, Telefon)
- **Persönliche Daten** bearbeiten
- **Kontolöschung anfordern** (DSGVO, 30-Tage-Frist)

### Zahlungen

- Stripe PaymentSheet (Dark Mode)
- Wallet-Guthaben als Teilzahlung bei Business Lunch
- Gutschein-Kauf direkt in der App

## Admin-Bereich

Zugang über Schild-Icon auf dem Start-Screen → **AdminGate** prüft Firebase Claim `admin: true`.

→ Vollständiger Leitfaden: [admin-guide.md](admin-guide.md)

## Services (Code-Struktur)

```
lib/services/
├── api_service.dart          # HTTP-Client mit Firebase Token
├── auth_service.dart         # Firebase Auth, Admin-Check
├── menu_service.dart         # Speisekarte
├── business_lunch_service.dart
├── reservation_v2_service.dart
├── voucher_service.dart
├── wallet_service.dart
├── payment_service.dart      # Stripe PaymentSheet
└── admin_*.dart              # Admin-API-Calls
```

## Nächste Schritte (App)

- **Bestellungen-Tab** an Business-Lunch-History anbinden
- **Meine Reservierungen** für Gäste
- **Tisch-Blockierungen** Admin-UI
- Verfügbarkeits-Filter im Reservierungs-Tischplan

→ Setup: [setup.md](setup.md)
