# Repositories

Übersicht aller Thoracker-Projekte und deren Rolle.

| Repository | Beschreibung | Tech |
|------------|--------------|------|
| **THAPP** | Mobile & Desktop App für Gäste und Admin | Flutter |
| **Thoracker-API** | Backend, Business-Logik, Payments | Java 17, Spring Boot |
| **Thoracker-docs** | Dokumentation (dieses Repo) | Markdown |

## Links

- Docs: [github.com/Felixfalk26/Thoracker-docs](https://github.com/Felixfalk26/Thoracker-docs)
- API (Prod): `https://api.beetwo.dev`

## Dokumentations-Struktur

```
Thoracker-docs/
├── README.md                 ← Haupt-Übersicht (Start hier)
└── docs/
    ├── api/                  ← Backend-Referenz
    ├── app/                  ← Flutter-App
    ├── architecture/         ← System & DB
    ├── guides/               ← How-To
    └── sql/                  ← DDL-Skripte
```

## Beitragen

Dokumentation aktuell halten wenn:

- Neue API-Endpoints hinzukommen → `docs/api/endpoints.md`
- App-Features sich ändern → `docs/app/README.md`
- Schema-Änderungen → `docs/architecture/database.md` + SQL unter `docs/sql/`
