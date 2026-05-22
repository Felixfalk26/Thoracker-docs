# THAPP — Lokale Entwicklung

## Voraussetzungen

- [Flutter SDK](https://docs.flutter.dev/get-started/install) ≥ 3.0
- Android Studio / Xcode (für Mobile)
- Firebase-Projekt: `thoracker-resturant`
- Stripe Publishable Key (Test oder Live)

## Projekt klonen & Dependencies

```bash
git clone <THAPP-repo-url>
cd THAPP
flutter pub get
```

## Firebase einrichten

1. Firebase Console → Projekt `thoracker-resturant`
2. Android/iOS App registrieren
3. Config-Dateien platzieren:
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`
4. Firebase Auth aktivieren: E-Mail/Passwort + Google

### Google Sign-In (Android)

SHA-Fingerprints in Firebase hinterlegen — sonst Fehler Code 10:

```bash
cd android
gradlew signingReport
```

Fingerprints in Firebase Console → Projekteinstellungen → Android-App → SHA hinzufügen.

Danach `google-services.json` neu laden und App rebuilden:

```bash
flutter clean && flutter pub get && flutter run
```

## Stripe konfigurieren

Publishable Key via Dart Define übergeben (empfohlen):

```bash
flutter run --dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_...
```

Ohne Define nutzt die App einen Fallback-Key aus `main.dart` — für Produktion immer explizit setzen.

## API-Verbindung

Die App zeigt standardmässig auf:

```
https://api.beetwo.dev
```

Konfiguriert in `lib/services/api_service.dart` → `baseUrl`.

Für lokales Backend: URL anpassen oder per Environment-Variable (falls implementiert).

## App starten

```bash
# Android Emulator / Gerät
flutter run

# Web
flutter run -d chrome

# Mit Stripe Key
flutter run --dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_xxx
```

## Erstes Login

1. App öffnen → Registrieren oder Google Sign-In
2. **ProfileGate** → Profil ausfüllen (Name, Adresse, Telefon)
3. Start-Screen mit Feature-Grid

## Admin-Zugang testen

Admin erfordert Firebase Custom Claim `admin: true`:

```http
POST /api/admin/users/{uid}/grant-admin
Authorization: Bearer <admin-token>
```

→ Siehe [Admin-Benutzerverwaltung](../guides/admin-user-management.md)

## Projektstruktur

```
lib/
├── main.dart              # Firebase + Stripe Init
├── screens/               # UI Screens
├── services/              # API & Business Logic
├── widgets/               # Luxury UI Components
└── theme/                 # Dark Gold Theme
```

## Bekannte Hinweise

- **Bestellungen-Tab** ist noch Platzhalter
- Reservierung filtert Tische noch nicht nach Verfügbarkeit im gewählten Slot
- Google Sign-In braucht korrekte SHA-Fingerprints pro Build-Keystore
