# Datenflüsse – KickCoach 1.7

> **Entwurf – keine Rechtsberatung.** Zeigt, welche Daten wann wohin gehen. Platzhalter in `[eckigen Klammern]`.

```mermaid
flowchart LR
  subgraph G["Handy Trainer:in (Browser-Speicher)"]
    D["Team, Kinder, Termine, Trainings, Spiele<br/>Eltern-Kontakte, Notizen, Entwicklungsfelder, Notfall-Info<br/>Tipps (lokal)"]
  end
  subgraph S["Supabase [REGION]"]
    E["kc_events / kc_rsvps<br/>Termin + Vorname/Initiale + Antworten"]
    T["kc_teams / kc_team_members<br/>nur verschlüsselter Block"]
    F["kc_feedback<br/>Feedback, Fehlermeldungen"]
    M["kc_metrics<br/>pseudonyme Wochenwerte"]
  end
  H["Hosting [HOSTING]<br/>App-Dateien, Verbindungsdaten"]
  V["Spracherkennungsdienst des Browsers/Handys<br/>z. B. Google, Apple, Microsoft"]
  P["Handy Eltern"]
  C["Handy Co-Trainer:in"]
  D -- "Eltern-Link teilen (optional)" --> E
  P -- "Zu-/Absage" --> E
  E -- "Antworten (mit Bearbeitungsschlüssel)" --> D
  D <-- "Trainerteam (Ende-zu-Ende verschlüsselt)" --> T
  T <--> C
  D -- "Feedback (optional)" --> F
  D -- "nur mit Einwilligung" --> M
  D -- "Mikrofon: Sprache, nur mit Einwilligung (ab 1.7)" --> V
  V -- "erkannter Text (nicht gespeichert)" --> D
  H -- "App laden" --> G
  H -- "Eltern-Seite laden" --> P
```

## 1. Gerät der Trainerin / des Trainers

Alle Daten liegen im Browser-Speicher (`localStorage`) des Geräts. Ohne Online-Funktionen verlässt nichts das Gerät – außer die Trainerin/der Trainer teilt selbst etwas (Abschnitt 5).

**Spracheingabe (ab 1.6):** Der Satz beim Erstellen eines Trainings wird nur auf dem Gerät ausgewertet, nicht gespeichert und nicht an den KickCoach-Server oder das Trainerteam übertragen. Wer per Tastatur-Mikrofon diktiert, nutzt die Diktierfunktion des Betriebssystems – ein Datenfluss zwischen Gerät und Hersteller, den die App weder auslöst noch sieht. In den Nutzungskennzahlen (nur mit Einwilligung) wird nur gezählt, wie viele Trainings per Spracheingabe erstellt wurden und wie viele davon mit dem Mikrofon in der App.

**Mikrofon in der App (ab 1.7, Entscheidung des Betreibers vom 17.12.2026 – Ausnahme von „keine Anfragen an Dritte“):** Der Mikrofon-Knopf nutzt die Spracherkennung des Browsers (Web Speech API). Ablauf:

1. Erstes Antippen → Einwilligungstext in der App (wohin die Sprache geht, nichts gespeichert, keine Kindernamen, freiwillig, Widerruf). Gespeichert wird nur `settings.voiceMic = { at: Zeitpunkt, v: Textversion }` auf dem Gerät (auch im Backup; „Alle Daten löschen“ entfernt es).
2. Erst danach startet die Erkennung – der Browser fragt beim ersten Mal nach der Mikrofon-Freigabe.
3. Solange das Mikrofon an ist (ein Satz, höchstens 20 Sekunden; Abbruch beim Schließen, beim Tippen und wenn die App in den Hintergrund geht), schickt der Browser die Sprache an seinen Erkennungsdienst: Chrome/Android → Google, Safari/iPhone → Apple, Edge → Microsoft; Firefox erkennt auf dem Gerät. Je nach Anbieter Server außerhalb der EU `[Drittland prüfen]`.
4. Zurück kommt nur Text. Die App wertet ihn aus, zeigt ihn im Textfeld und speichert ihn nicht.

KickCoach startet keine eigene Tonaufnahme und ruft die Spracherkennung vor der Einwilligung nicht einmal auf (automatisch getestet). Widerruf: Mehr → Datenschutz → Spracheingabe per Mikrofon.

**Store-App (nach dem Pilot):** In einer Hülle für Google Play bzw. den App Store (z. B. Capacitor) gibt es die Web Speech API nicht zuverlässig. Dort liefert ein natives Plugin die Erkennung über `window.KC_NATIVE_SPEECH` – Android `SpeechRecognizer`, iOS `SFSpeechRecognizer`, wo möglich auf dem Gerät. Dieser Abschnitt und die Datenschutzerklärung werden dafür vor der Veröffentlichung angepasst.

## 2. Supabase (nur wenn Online-Funktionen eingerichtet sind)

| Funktion | Auslöser | Was geht hin | Was kommt zurück | Löschung |
|---|---|---|---|---|
| Eltern-Link | Trainer:in teilt einen Termin | Termin-Infos, Kinderliste (Vorname + Initiale, zufällige Kennung), ggf. Absagegrund | Antworten der Eltern | 14 Tage nach Termin |
| Zu-/Absage | Eltern öffnen den Link | Antwort, optionale Nachricht (≤ 200 Zeichen) | – | 14 Tage nach Termin; Eltern können löschen |
| Trainerteam | Abgleich bei Änderungen, beim Öffnen | verschlüsselter Block (Server kann ihn nicht lesen), Name der Trainer:in | verschlüsselter Block | beim Auflösen / nach 180 Tagen |
| Feedback | Trainer:in sendet | Text, Screen, Gerät, Version, Altersklasse, Installations-Kennung; Namen nur mit Schalter | – | 12 Monate |
| Fehlermeldungen | automatisch, höchstens stündlich | technische Meldung, Programmstelle, Screen, Version – keine Inhalte, keine Namen | – | 12 Monate |
| Nutzungskennzahlen | nur nach Einwilligung, höchstens täglich | Wochenwerte (Zahlen, kurze Kennungen) mit eigener zufälliger Kennung | – | 12 Monate / sofort beim Widerruf |
| Löschaufträge | Kind löschen, Widerruf, „Alle Daten löschen“ | Termin-Schlüssel + Kind-Kennung bzw. Installations-/Kennzahlen-Kennung | – | – |

Zugriff nur über die Datenbank-Funktionen in `supabase-setup.sql`; direkte Tabellenzugriffe sind gesperrt (prüfen mit `supabase-test.sql`).

**Kurzfristige Absagen (ab 1.4):** Für Termine der nächsten 48 Stunden ruft die App beim Öffnen und beim Zurückkehren in die App die Antworten ab (bestehende Funktion `kc_get_rsvps`, höchstens alle 2 Minuten). Neue Absagen erscheinen als Hinweis auf Home. Was schon gesehen wurde, merkt sich nur das Gerät (Zeitpunkt je Termin, keine Inhalte).

**Kein Web-Push:** Push-Benachrichtigungen bei geschlossener App würden über die Push-Dienste der Browser-Hersteller laufen (z. B. Google, Apple, Mozilla) und einen geheimen Server-Schlüssel (VAPID) in einer zusätzlichen Server-Funktion erfordern. Das wären Anfragen an Dritte und weitere Auftragsverarbeiter mit möglichem Drittlandbezug – deshalb bewusst nicht umgesetzt.

## 3. Hosting der Web-App

`[HOSTING – z. B. GitHub Pages (GitHub Inc., USA) oder ein EU-Hoster]`. Beim Laden der App und der Eltern-Seite verarbeitet der Hoster technisch notwendige Verbindungsdaten (z. B. IP-Adresse). Die App selbst lädt nichts von anderen Servern (Schriften lokal, keine Tracker, CSP).

## 4. Eltern-Gerät

Die Eltern-Seite speichert nur die zufälligen Kennungen der zuletzt gewählten Kinder, damit sie beim nächsten Mal vorausgewählt sind – keine Namen.

## 5. Vom Nutzer ausgelöstes Teilen (die App überträgt selbst nichts)

| Was | Kanal | Inhalt | Hinweis |
|---|---|---|---|
| Eltern-Text, Absage, Update, „Info an Eltern“ | WhatsApp / Systemmenü „Teilen“ | Text mit Termin bzw. Vorname des Kindes (Update) | Empfänger wählt die Trainerin/der Trainer |
| „Offene erinnern“ (ab 1.4) | WhatsApp an die gespeicherte Nummer der Eltern eines Kindes | Termin, Vorname **dieses** Kindes, Eltern-Link | nur Kinder ohne Rückmeldung; die Nummer verlässt das Handy nur über WhatsApp |
| „Offene erinnern“ – Gruppe (ab 1.4) | WhatsApp / Systemmenü | Termin und Eltern-Link, **keine Namen** | für Kinder ohne gespeicherten Kontakt |
| Trainingsplan | WhatsApp, Link, Trainerteam | Übungen, Dauer, Material – keine Kinderdaten | Plan-Link enthält die Daten im `#`-Teil der Adresse |
| Einladung ins Trainerteam | WhatsApp / Systemmenü | Link mit Schlüssel im `#`-Teil | nur an die Co-Trainer:in schicken |
| Kalender-Export | .ics-Datei | Termine (Titel, Datum, Ort), optional Geburtstage | Datei landet in der Kalender-App des Nutzers |
| Google-Kalender-Link | Browser → calendar.google.com | ein Termin (Titel, Zeit, Ort) | erst beim Antippen; danach gelten die Bedingungen von Google |
| Backup | Datei / Teilen (z. B. Drive, Mail) | **alle** Daten inkl. Kinderdaten und Teamschlüssel | optional mit Passwort verschlüsselt – empfohlen |
| Daten-Export pro Kind | Datei / Teilen | alle Daten zu einem Kind | für Auskunftsanfragen |
