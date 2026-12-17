# Rollen und Verträge – KickCoach

> **Entwurf – keine Rechtsberatung.** Ein Vorschlag zur Diskussion mit Verein und Rechtsberatung. Jede Zuordnung unten ist **zu prüfen**.

## 1. Beteiligte

| Wer | Rolle (Vorschlag) | Begründung / offene Frage |
|---|---|---|
| **Verein** (z. B. ASK Erlaa) | Verantwortlicher für die Daten der Kinder und Eltern | Trainer:innen handeln im Auftrag des Vereins. `[prüfen: Ist der Verein Verantwortlicher, oder jede Trainerin/jeder Trainer selbst? Gemeinsame Verantwortung?]` |
| **Trainer:in** | handelt für den Verein (weisungsgebunden) | `[Vereinbarung/Einweisung: Umgang mit Kinderdaten, Notfall-Info, Backups]` |
| **Betreiber** (`[BETREIBER]`) | Auftragsverarbeiter für Eltern-Links und Trainerteam | stellt App und Online-Funktionen bereit, verarbeitet nur nach Weisung |
| **Betreiber** (`[BETREIBER]`) | eigener Verantwortlicher für Feedback, Fehlermeldungen, Nutzungskennzahlen? | Zweck ist die Verbesserung des eigenen Produkts. `[prüfen]` |
| **Supabase** | Unterauftragsverarbeiter (Datenbank) | Data Processing Addendum (DPA) von Supabase; Region `[REGION]` wählen. `[prüfen: Sitz des Anbieters, Drittlandbezug, Standardvertragsklauseln/Angemessenheit]` |
| **Hosting der Web-App** | Auftragsverarbeiter oder eigener Verantwortlicher (Logs) | `[GitHub Pages vs. EU-Hosting – siehe go-live-checkliste.md]` |
| **Spracherkennungsdienst** des Browsers bzw. Handys (Google, Apple, Microsoft) | voraussichtlich eigener Verantwortlicher | nur bei der Spracheingabe per Mikrofon (ab 1.7, mit Einwilligung); kein Vertrag mit KickCoach. `[prüfen: gemeinsame Verantwortung, weil die App die Übermittlung auslöst? Drittland USA]` |
| **Eltern** | Betroffene; geben Einwilligung zur Notfall-Info | – |
| **Kinder** | Betroffene | Daten von Kindern sind besonders schutzwürdig (ErwGr. 38 DSGVO) |

## 2. Benötigte Vereinbarungen

1. **Auftragsverarbeitungsvertrag (AVV) Verein ↔ Betreiber** nach Art. 28 DSGVO
   - Gegenstand: Eltern-Links (Termine, Vorname + Initiale, Antworten) und Trainerteam (verschlüsselter Block, Trainer-Namen)
   - Dauer, Art und Zweck, Datenkategorien, Betroffene (siehe `verarbeitungsverzeichnis.md`)
   - TOM als Anlage (`tom.md`)
   - Unterauftragsverarbeiter: Supabase, Hosting – mit Zustimmung des Vereins
   - Löschfristen (14 Tage / 180 Tage), Unterstützung bei Betroffenenrechten, Meldung von Datenpannen
   - `[Vorlage durch Rechtsberatung erstellen lassen]`
2. **DPA Betreiber ↔ Supabase** – im Supabase-Konto abschließen, Region festhalten.
3. **Hosting** – Bedingungen und ggf. AVV des Hosters prüfen.
4. **Einwilligung der Eltern zur Notfall-Info** – Text, Form und Nachweis festlegen (die App speichert nur das Datum der Zustimmung).
5. **Information der Eltern** (Art. 13) – Datenschutzerklärung (`datenschutz.html`) und Kurzinfo „Info an Eltern senden“ in der App.
6. **Einwilligung zu Nutzungskennzahlen** – in der App umgesetzt (Standard aus, jederzeit widerrufbar); Text vom Betreiber prüfen lassen.
7. **Einwilligung zur Spracheingabe per Mikrofon** (ab 1.7) – in der App umgesetzt: Frage beim ersten Antippen, Zeitpunkt und Textversion werden auf dem Gerät gespeichert, Widerruf unter Mehr → Datenschutz. Text prüfen lassen; bei wesentlicher Änderung die Textversion in der App erhöhen (dann wird neu gefragt).

## 3. Wer macht was im Alltag

| Aufgabe | Zuständig `[festlegen]` |
|---|---|
| Datenschutzerklärung und Impressum ausfüllen, `PRIVACY_URL` setzen | Betreiber |
| AVV unterschreiben | Vereinsvorstand + Betreiber |
| Eltern informieren, Einwilligung Notfall-Info einholen | Trainer:in |
| Auskunft/Löschung auf Anfrage | Trainer:in (Export/Löschen in der App) + Betreiber (Serverdaten) |
| Datenpannen melden | `[Verein / Betreiber]` |
| `supabase-test.sql` nach Updates ausführen | Betreiber |
