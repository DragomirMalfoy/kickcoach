# KickCoach (Arbeitstitel) – privat

Web-App (PWA) für Nachwuchstrainer. Version: 1.7.0-pilot (Test-Hosting).

**Dieses Repository ist privat.** Quellcode, SQL und Betreiber-Doku dürfen nicht öffentlich werden.

## Aufbau
| Ordner | Inhalt | Online? |
|---|---|---|
| `app/` | die App: `index.html`, `config.js`, `sw.js`, `manifest.webmanifest`, Icons, `fonts/`, `datenschutz.html`, `impressum.html`, `_headers`, `robots.txt` | **ja** – nur dieser Ordner wird veröffentlicht |
| `supabase/` | `supabase-setup.sql`, `supabase-test.sql` | nein |
| `docs/` | Anleitung (`06_PILOT_SETUP.md`), Datenschutz-Doku (TOM, Verarbeitungsverzeichnis …) | nein |
| `statichost.yml` | sagt statichost.eu: kein Build, nur `app/` veröffentlichen | – |

## Test-Hosting
- statichost.eu, Gratis-Plan, Adresse `https://<site-name>.statichost.eu`
- jeder Push auf `main` → Webhook → statichost baut neu (ca. 1 Minute)
- `app/_headers`: Sicherheits-Header und `noindex` (Testversion soll nicht in Suchmaschinen landen)

## Regeln
- `app/index.html` nie von Hand ändern – die Sicherheitsrichtlinie (CSP) blockiert sonst die App.
- In `app/config.js` nur den **Publishable Key** (`sb_publishable_…`), nie den Secret-/service_role-Key.
- Update auf eine neue Version: alle Dateien in `app/` ersetzen **außer `config.js`**.
- Keine Backups der App (enthalten Kinderdaten) ins Repository legen.

## Neue App-Version einspielen
1. Neues Paket `kickcoach-pilot-X.Y.zip` in den Chat geben – Claude sortiert es ein (App → `app/`, SQL → `supabase/`, Doku → `docs/`).
2. `app/config.js` bleibt unverändert (Supabase-Werte), `app/_headers` und `app/robots.txt` bleiben.
3. Push auf `main` → statichost baut neu → die Handys zeigen „Neue Version verfügbar – Aktualisieren“.
4. Supabase: nur wenn die Versionshinweise es verlangen `supabase/supabase-setup.sql` erneut ausführen, danach `supabase-test.sql` (alles `ok = true`).
