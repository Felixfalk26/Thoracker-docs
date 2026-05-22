# Thoracker — Plattform-Übersicht & Feature-Report

**Stand:** Mai 2026  
**Projekte:** [THAPP](docs/app/README.md) (Mobile App) · [Thoracker-API](docs/api/README.md) (Backend)  
**Kontext:** Digitale Begleitplattform für **Restaurant THORACKER** — Ristorante & Pizzeria, Muri bei Bern

---

## Dokumentation

| Bereich | Beschreibung |
|---------|--------------|
| [API-Referenz](docs/api/README.md) | Backend-Übersicht, Auth, Domänen |
| [API Endpoints](docs/api/endpoints.md) | Vollständige Endpoint-Liste |
| [Reservierungen v2](docs/api/reservations-v2.md) | Floor-Plan-System, Regeln, Concurrency |
| [Business Lunch API](docs/api/business-lunch.md) | Bestell-Flow, Status, Zahlungen |
| [Gutscheine & Wallet](docs/api/vouchers-wallet.md) | Kauf, Einlösung, Ledger |
| [App (THAPP)](docs/app/README.md) | Flutter-App, Features, Navigation |
| [App Setup](docs/app/setup.md) | Lokale Entwicklung, Firebase, Stripe |
| [Admin-Leitfaden](docs/app/admin-guide.md) | Admin-Bereich in der App |
| [Architektur](docs/architecture/README.md) | Systemübersicht, Integrationen |
| [Datenbank](docs/architecture/database.md) | Tabellen, Schema, Migrationen |
| [Deployment](docs/guides/deployment.md) | API & App ausrollen |
| [Admin-Benutzerverwaltung](docs/guides/admin-user-management.md) | Firebase Admin Claims |

**Repositories:** App · API · Docs (dieses Repo)

---

## Executive Summary

Thoracker ist mehr als eine Restaurant-App. Es entsteht eine **digitale Hospitality-Plattform**, die Gäste, Küche und Betrieb unter einem Dach verbindet: Speisekarte, Mittagsgeschäft, Tischreservierung, Gutscheine und internes Wallet — alles über eine moderne Mobile-Experience mit professionellem Admin-Backend.

Die Architektur ist bewusst **API-first** aufgebaut: Die Flutter-App (`THAPP`) kommuniziert über REST mit dem Spring-Boot-Backend (`Thoracker-API`), Authentifizierung läuft über **Firebase Auth**, Zahlungen über **Stripe** (CHF). Das Fundament steht — die nächsten Ausbaustufen (Bestellhistorie, Push-Benachrichtigungen, erweiterte Gästekommunikation) sind klar vorgesehen und technisch gut vorbereitet.

---

## Die Vision

| Pfeiler | Beschreibung |
|---------|--------------|
| **Gast-Erlebnis** | Alles Wichtige in einer App: Menü entdecken, Business Lunch vorbestellen, Tisch wählen, bezahlen, Guthaben nutzen |
| **Betriebs-Steuerung** | Admin-Oberfläche für Speisekarte, Reservierungen, Tischplan, Gutscheine und Wallet — ohne Excel-Chaos |
| **Monetarisierung & Loyalty** | Gutscheine, Wallet-Guthaben und integrierte Zahlungen schaffen Wiederkehr und planbare Umsätze |
| **Skalierbarkeit** | Multi-Restaurant-fähiges Reservierungssystem (v2) — heute Thoracker, morgen weitere Standorte |

---

## Projekt 1: THAPP — Die Gäste- & Admin-App

**Stack:** Flutter · Firebase Auth · Stripe PaymentSheet · REST-API  
**Plattformen:** iOS, Android, Web, Desktop (Windows/macOS/Linux)  
**Design:** Premium Dark Theme mit Gold-Akzenten — bewusst hochwertig, passend zum Restaurant-Auftritt

→ Details: [App-Dokumentation](docs/app/README.md)

### Gäste-Features (implementiert)

| Feature | Status | Kurzbeschreibung |
|---------|--------|------------------|
| **Speisekarte** | ✅ Live | Vollständige Menü-Ansicht mit Bildern, Preisen in CHF, Filter auf aktive Gerichte |
| **Tageskarte** | ✅ Live | Saisonale Highlights — «Heute frisch & saisonal» |
| **Business Lunch** | ✅ Live | Vorbestellung mit Datums-/Zeitauswahl, Gerichtewahl, Wallet-Anrechnung oder Stripe-Zahlung |
| **Tischreservierung** | ✅ Live | Mehrstufiger Flow: Datum, Uhrzeit, Personen, Bereich, visueller Tischplan, Gästedaten, Anfrage |
| **Gutscheine & Guthaben** | ✅ Live | Gutschein kaufen (Stripe), Code einlösen, Wallet-Saldo und Transaktionsverlauf |
| **Kontakt & Info** | ✅ Live | Adresse, Öffnungszeiten, Anruf, E-Mail, Website, Maps-Navigation |
| **Login & Profil** | ✅ Live | E-Mail/Passwort, Google Sign-In, Profil-Setup, persönliche Daten, Kontolöschung (DSGVO) |
| **Bestellungen** | 🔜 Vorbereitet | Tab vorhanden — Anbindung an Order-API steht als nächster Schritt an |

### Admin-Features (implementiert)

| Modul | Status | Kurzbeschreibung |
|-------|--------|------------------|
| **Speisekarte verwalten** | ✅ Live | CRUD für Gerichte inkl. Bild-Upload, aktiv/inaktiv, Saison-Flag |
| **Tageskarte verwalten** | ✅ Live | Saisonale Gerichte kuratieren |
| **Business-Lunch-Queue** | ✅ Live | Bestellungen filtern, Status setzen (angenommen, abgelehnt, abgeschlossen) |
| **Reservierungen** | ✅ Live | Anfragen prüfen, bestätigen oder ablehnen, Status-Tracking |
| **Tischplan-Editor** | ✅ Live | Bereiche und Tische per Drag & Drop positionieren — Grundlage für visuelle Reservierung |
| **Gutschein-Verwaltung** | ✅ Live | Suche, Detailansicht, stornieren, Force-Redeem |
| **Wallet-Administration** | ✅ Live | Guthaben manuell anpassen (Gutschriften/Korrekturen) |
| **Tisch-Blockierungen** | 🔜 API-ready | Backend unterstützt Blockierungen — UI folgt |
| **Benutzer & Rollen** | 🔜 Geplant | Admin-Verwaltung als nächster Ausbauschritt |

**Admin-Zugang:** Firebase Custom Claim `admin: true` — sicher, rollenbasiert, ohne separates Login-System.

---

## Projekt 2: Thoracker-API — Das Backend

**Stack:** Java 17 · Spring Boot 3.3 · MySQL · Firebase Admin SDK · Stripe · JPA/Hibernate  
**Deployment:** REST-API auf Port 8090, Medien unter `/media/**`, Webhook-Endpoint für Stripe

→ Details: [API-Dokumentation](docs/api/README.md)

### Kern-Domänen

| Domäne | Endpoints (Auszug) | Beschreibung |
|--------|-------------------|--------------|
| **User & Profil** | `/api/me` | Profil anlegen/ändern, Status, Lösch-Anfrage mit 30-Tage-Frist |
| **Speisekarte** | `/api/menu-items` | CRUD inkl. Multipart-Bild-Upload |
| **Business Lunch** | `/api/business-lunch/orders` | Bestellung, Zahlung, Storno, Kommentare, Admin-Workflow |
| **Reservierungen v1** | `/api/reservations` | Klassisches Reservierungssystem (Legacy, weiterhin aktiv) |
| **Reservierungen v2** | `/api/v2/**` | Floor-Plan-basiert: Bereiche, Tische, Overlap-Erkennung, Regel-Engine |
| **Gutscheine** | `/api/vouchers` | Kauf, Einlösung, Admin-Void, Force-Redeem |
| **Wallet** | `/api/me/wallet` | Saldo, Transaktions-Ledger, Admin-Adjustments |
| **Stripe Webhook** | `/api/webhooks/stripe` | Idempotente Zahlungsbestätigung |
| **Admin** | `/api/admin/**` | Rollen, Reservierungen, Orders, Vouchers, Wallets |

→ Vollständige Liste: [endpoints.md](docs/api/endpoints.md)

---

## Feature-Matrix: App ↔ Backend

| Capability | App (THAPP) | API | Anmerkung |
|------------|:-----------:|:---:|-----------|
| Speisekarte anzeigen | ✅ | ✅ | Live-Sync |
| Speisekarte pflegen | ✅ | ✅ | Admin-only in App |
| Business Lunch bestellen | ✅ | ✅ | Inkl. Stripe + Wallet |
| Business Lunch verwalten | ✅ | ✅ | Vollständiger Admin-Flow |
| Tischreservierung (visuell) | ✅ | ✅ | v2 mit Tischplan |
| Reservierung bestätigen/ablehnen | ✅ | ✅ | Admin-Entscheid |
| Gutschein kaufen & einlösen | ✅ | ✅ | Stripe → Wallet |
| Wallet-Guthaben | ✅ | ✅ | Transaktions-Ledger |
| Profil & DSGVO-Löschung | ✅ | ✅ | Inkl. Scheduled Purge |
| Bestellhistorie (Gast) | 🔜 | ✅ | API vorhanden, App-Tab folgt |
| Eigene Reservierungen (Gast) | 🔜 | ✅ (v1) | v2 Guest-Endpoints erweiterbar |
| Push-Benachrichtigungen | — | — | Firebase Messaging vorbereitbar |
| Gutschein-Versand (E-Mail/SMS) | — | 🔜 | Recipient-Typen modelliert |
| QR-Code Gutscheine | — | 🔜 | ZXing-Dependency bereits im Stack |

---

## Was bereits «Production-Ready» wirkt

1. **Kompletter Business-Lunch-Flow** — von Gerichtauswahl über Wallet-Teilzahlung bis Stripe-Checkout und Küchen-Queue
2. **Gutschein-Ökosystem** — Kauf, Hash-gespeicherter Code, Einlösung ins Wallet, Admin-Eingriffsmöglichkeiten
3. **Visuelle Tischreservierung** — Admin legt Tischplan an, Gast wählt Tisch auf Karte, Betrieb bestätigt
4. **DSGVO-konformes Profil** — Löschanfrage, Pending-State in der App, automatische Bereinigung im Backend
5. **Stripe-Integration** — Webhooks, Refunds, idempotente Event-Verarbeitung
6. **Cross-Platform App** — Ein Codebase, alle relevanten Plattformen

---

## Möglichkeiten & Roadmap (Vision)

### Kurzfristig (Quick Wins)

- **Bestellungen-Tab aktivieren** — API liefert bereits Order-History; UI-Anbindung ist der fehlende Baustein
- **Gast-Reservierungsübersicht** — «Meine Reservierungen» mit Storno-Option
- **Tisch-Blockierungen UI** — Walk-ins und Wartung direkt im Admin sperren
- **Verfügbarkeits-Check** — Echtzeit-Filter im Tischplan basierend auf gewähltem Zeitfenster

### Mittelfristig (Mehrwert)

- **Push-Notifications** — Reservierung bestätigt, Business Lunch bereit, Gutschein erhalten
- **Gutschein-Versand** — E-Mail/SMS mit QR-Code
- **Öffentliche Speisekarte** — Web-Widget oder Landingpage ohne Login
- **Loyalty-Programm** — Stempelkarte oder Cashback über Wallet-Transaktionen
- **Mehrsprachigkeit** — IT/FR/EN für Touristenregion Bern-Muri

### Langfristig (Plattform-Denken)

- **Multi-Restaurant** — v2-Reservierungssystem ist bereits `restaurantId`-fähig (`thoracker-1`)
- **White-Label für Partner-Restaurants** — Gleiche API, eigenes Branding
- **Analytics-Dashboard** — Umsatz Business Lunch, Auslastung Tische, Gutschein-Conversion
- **Küchen-Display (KDS)** — Business-Lunch-Queue auf Tablet in der Küche
- **POS-Anbindung** — Wallet und Gutscheine an Kassensystem anbinden

---

## Technische Landschaft (für Tech-Reader)

```
┌─────────────────┐     Firebase Auth      ┌──────────────────┐
│   THAPP         │◄──────────────────────►│  Firebase        │
│   (Flutter)     │                        │  (Identity)      │
└────────┬────────┘                        └──────────────────┘
         │ REST + Bearer Token
         ▼
┌─────────────────┐     Webhooks           ┌──────────────────┐
│ Thoracker-API   │◄──────────────────────►│  Stripe          │
│ (Spring Boot)   │                        │  (Payments CHF)  │
└────────┬────────┘                        └──────────────────┘
         │
         ▼
┌─────────────────┐     Static Files       ┌──────────────────┐
│   MySQL         │                        │  /media (Menu)   │
│   (thoracker)   │                        │  Bilder          │
└─────────────────┘                        └──────────────────┘
```

→ Ausführlich: [Architektur](docs/architecture/README.md)

**API-Basis (App):** `https://api.beetwo.dev`  
**Locale:** Schweizer Deutsch (`de_CH`), Währung CHF  
**Restaurant-ID:** `thoracker-1`

---

## Fazit

Thoracker ist **weit über dem MVP-Stadium**. Kerngeschäft — Menü, Mittagsgeschäft, Reservierung, Zahlungen, Gutscheine — läuft durchgängig von der App bis ins Backend. Admin-Tools geben dem Betrieb echte Kontrolle, ohne externe Tools.

Die offenen Punkte (Bestellhistorie, Benutzerverwaltung, Benachrichtigungen) sind **keine Architektur-Lücken**, sondern logische nächste Schritte auf einem stabilen Fundament.

---

*Dokumentation für THAPP und Thoracker-API · [github.com/Felixfalk26/Thoracker-docs](https://github.com/Felixfalk26/Thoracker-docs)*
