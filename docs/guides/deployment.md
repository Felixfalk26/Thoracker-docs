# Deployment

Anleitung zum Ausrollen von **Thoracker-API** und **THAPP**.

## Thoracker-API

### Voraussetzungen

- Java 17+
- Maven 3.8+
- MySQL 8
- Firebase Service Account JSON
- Stripe Secret Key + Webhook Secret

### Konfiguration

Wichtige Properties in `application.properties` (oder Environment Variables):

```properties
server.port=8090

spring.datasource.url=jdbc:mysql://localhost:3306/thoracker
spring.datasource.username=<db-user>
spring.datasource.password=<db-password>

firebase.service.account.path=classpath:serviceAccountKey.json

stripe.secretKey=sk_live_...
stripe.webhookSecret=whsec_...
stripe.currency=chf

app.media.root=/var/app/media
app.admin.bootstrap-uid=<firebase-admin-uid>
```

> **Sicherheit:** Secrets nie ins Git committen. In Produktion Environment Variables oder Secret Manager nutzen.

### Build & Start

```bash
cd Thoracker-API
mvn clean package -DskipTests
java -jar target/Thoracker-0.0.1-SNAPSHOT.jar
```

### Medien-Verzeichnis

```bash
mkdir -p /var/app/media/menu
chown -R <app-user>:<app-group> /var/app/media
```

Menü-Bilder werden unter `/media/menu/...` serviert.

### Stripe Webhook

In Stripe Dashboard registrieren:

```
https://api.beetwo.dev/api/webhooks/stripe
```

Events: `payment_intent.succeeded`, `payment_intent.payment_failed`, etc.

### Reverse Proxy (Nginx Beispiel)

```nginx
server {
    listen 443 ssl;
    server_name api.beetwo.dev;

    location / {
        proxy_pass http://127.0.0.1:8090;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

### Health Check

```bash
curl -I https://api.beetwo.dev/media/
```

---

## THAPP

### Android (Release)

```bash
flutter build appbundle --dart-define=STRIPE_PUBLISHABLE_KEY=pk_live_...
```

Upload `.aab` zu Google Play Console.

**Wichtig:** Release-SHA-Fingerprints in Firebase hinterlegen!

### iOS (Release)

```bash
flutter build ios --dart-define=STRIPE_PUBLISHABLE_KEY=pk_live_...
```

Xcode → Archive → App Store Connect.

### Web

```bash
flutter build web --dart-define=STRIPE_PUBLISHABLE_KEY=pk_live_...
```

Output in `build/web/` deployen.

---

## Checkliste Produktion

- [ ] Firebase: Prod SHA-Fingerprints (Android)
- [ ] Stripe: Live Keys + Webhook
- [ ] API: Secrets via Env Vars
- [ ] MySQL: Backup-Strategie
- [ ] Media: Persistent Storage + Backup
- [ ] Bootstrap Admin UID gesetzt
- [ ] HTTPS auf API und Web
- [ ] CORS bei Bedarf einschränken (aktuell `*`)

---

## Monitoring (empfohlen)

- API Logs (Spring Boot Logging)
- Stripe Dashboard für Zahlungen
- MySQL Slow Query Log
- Firebase Auth Nutzer-Monitoring

## Rollback

- API: Vorheriges JAR deployen
- App: Store-Version zurückrollen
- DB: Hibernate `ddl-auto=update` macht keine automatischen Down-Migrations — Schema-Änderungen manuell planen
