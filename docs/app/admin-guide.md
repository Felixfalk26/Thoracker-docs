# Admin-Leitfaden (THAPP)

Der Admin-Bereich ist direkt in der Thoracker-App integriert — kein separates Tool nötig.

## Zugang

1. Mit Admin-Account einloggen (Firebase User mit Claim `admin: true`)
2. Auf dem **Start-Screen** das **Schild-Icon** oben rechts tippen
3. **AdminGate** prüft Berechtigung → bei Erfolg: Admin-Hub

Ohne Admin-Claim: «Kein Zugriff».

Admin-Rechte vergeben: [Admin-Benutzerverwaltung](../guides/admin-user-management.md)

---

## Module

### Speisekarte

- Gerichte anlegen, bearbeiten, löschen
- Bild hochladen (Kamera/Galerie)
- **Aktiv/Inaktiv** schalten
- **Saison-Flag** für Tageskarte

### Tageskarte

- Zeigt nur saisonale Gerichte
- Gerichte zur Tageskarte hinzufügen oder entfernen

### Business Lunch Bestellungen

**Queue für Mittags-Bestellungen:**

| Filter | Status |
|--------|--------|
| Eingegangen | `SUBMITTED` |
| Angenommen | `ACCEPTED` |
| Abgelehnt | `DECLINED` |
| Storniert | `CANCELLED` |
| Abgeschlossen | `COMPLETED` |

Aktionen: Detail ansehen, Status ändern, Kommentare lesen.

**Wichtig:** Annehmen nur möglich wenn Zahlung erfolgreich (`SUCCEEDED`).

### Reservierungen

Eingehende Tisch-Anfragen (v2):

| Status | Bedeutung |
|--------|-----------|
| Angefragt | `REQUESTED` — wartet auf Entscheid |
| Bestätigt | `ACCEPTED` |
| Abgelehnt | `REJECTED` |
| Storniert | `CANCELLED` |

Aktionen: **Bestätigen** oder **Ablehnen** mit optionaler Admin-Notiz.

### Tischplan-Editor

Grundlage für die visuelle Reservierung:

1. **Bereiche** anlegen (z. B. «Innen», «Terrasse»)
2. **Tische** erstellen: Label, Kapazität, Position
3. Tische per Drag & Drop auf dem Plan positionieren
4. Speichern → sofort in Gäste-App sichtbar

### Gutscheine

- Alle Gutscheine durchsuchen und filtern
- Detail: Käufer, Betrag, Status, Code
- **Stornieren** (Void) — nur offene Gutscheine
- **Force-Redeem** — manuell für Gast einlösen

### Wallet

- User per UID oder E-Mail suchen
- Saldo und Transaktionsverlauf anzeigen
- **Manuelle Anpassung:** Gutschrift oder Korrektur mit Notiz

### Tisch-Blockierungen

🔜 **In Entwicklung** — Backend-API vorhanden (`POST /api/v2/admin/table-blocks`), App-UI folgt.

Für Walk-ins, Wartung oder private Events Tische temporär sperren.

### Admin-Verwaltung

🔜 **Geplant** — Benutzer & Rollen direkt in der App verwalten.

Aktuell: Admin-Rechte über API oder Firebase Console.

---

## Typischer Tagesablauf

```
Morgens
  → Tageskarte aktualisieren
  → Business-Lunch-Queue prüfen

Mittags
  → Bestellungen annehmen / als erledigt markieren

Abends
  → Reservierungen für heute bestätigen
  → Offene Anfragen bearbeiten
```

---

## Tipps

- Tischplan regelmässig pflegen — Gäste wählen Tische visuell
- Bei Storno/Ablehnung: Stripe Refund läuft automatisch
- Wallet-Korrekturen werden im Audit-Log protokolliert
