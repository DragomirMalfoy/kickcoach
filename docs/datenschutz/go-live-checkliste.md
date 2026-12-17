# Go-Live-Checkliste Datenschutz – KickCoach 1.7

> **Entwurf – keine Rechtsberatung.** Offene Rechtsfragen zuerst klären, dann die technischen Schritte abhaken.

## Recherche-Stand 17.12.2026 (Grundlage der Freigabeliste)

Vorschläge, keine Rechtsberatung – die Rechtsberatung bestätigt oder korrigiert sie.

- **Hosting:** Für den Pilot GitHub Pages (wie in `06_PILOT_SETUP.md`). GitHub protokolliert laut eigener Dokumentation die IP-Adressen der Besucher aus Sicherheitsgründen; GitHub ist ein US-Anbieter (EU-U.S. Data Privacy Framework). Für den öffentlichen Go-Live wird ein EU-Webspace empfohlen – die App läuft dort unverändert.
- **Supabase:** Region Frankfurt (eu-central-1). Laut Supabase werden die Daten in der gewählten Region gespeichert und überwiegend verarbeitet; Übermittlungen nach Singapur und in die USA stützt Supabase auf die Standardvertragsklauseln im DPA (Durchführungsbeschluss (EU) 2021/914). Supabase stellt ein Transfer Impact Assessment bereit.
- **DSFA:** Voraussichtlich nicht nötig. Die Verarbeitung ähnelt der Mitgliederverwaltung eines Vereins, die die Ausnahmenliste der Datenschutzbehörde (DSFA-AV, BGBl. II Nr. 108/2018, DSFA-A03) von der DSFA-Pflicht ausnimmt; Gesundheitsangaben bleiben lokal auf dem Handy. Kurze Schwellwertanalyse trotzdem dokumentieren.
- **Impressum:** § 25 MedienG (Offenlegung) gilt für jede Website, für „kleine Websites“ eingeschränkt; § 5 ECG gilt für kommerzielle Websites. Bei privatem, unentgeltlichem Betrieb voraussichtlich nur die Offenlegung.
- **Einwilligung Notfall-Info:** Vorlage `einwilligung-notfall-info.md` (schriftlich, Speicherort nur Trainer-Handy, Widerruf, Nachweis im Verein).

## A. Offene Rechtsfragen (vor dem Go-Live klären)

- [ ] **Hosting-Standort:** GitHub Pages (GitHub Inc., USA) oder EU-Hosting? Beim Aufruf verarbeitet der Hoster Verbindungsdaten (IP-Adresse) von Trainer:innen und Eltern.
  - Bei GitHub Pages: Drittlandbezug, Rechtsgrundlage der Übermittlung, Hinweis in der Datenschutzerklärung.
  - Alternative: Hoster mit Sitz und Rechenzentrum in der EU – die App ist eine statische Seite und läuft auf jedem Webspace mit HTTPS.
- [ ] **Drittlandbezug Supabase:** Region in der EU wählen (z. B. Frankfurt). Klären, ob trotz EU-Region ein Drittlandbezug über den Anbieter besteht und welche Garantien gelten (DPA, Standardvertragsklauseln, ggf. Angemessenheitsbeschluss).
- [ ] **DSFA nötig?** (Art. 35 DSGVO) Zu bedenken: Kinder als schutzbedürftige Betroffene, Gesundheitsangaben (Notfall-Info – nur lokal), geringe Datenmenge, keine Profilbildung, Ende-zu-Ende-Verschlüsselung. Liste der Datenschutzbehörde zu DSFA-pflichtigen Verarbeitungen prüfen. Ergebnis dokumentieren.
- [ ] **Einwilligung Notfall-Info:** Text, Form (schriftlich/digital), wer holt sie ein, wie wird sie nachgewiesen und widerrufen? Die App speichert nur das Datum.
- [ ] **Zuständigkeit im Verein:** Wer ist Verantwortlicher (Vorstand)? Gibt es eine Ansprechperson für Datenschutz? Wer unterschreibt den AVV? Wer beantwortet Anfragen?
- [ ] **Rolle des Betreibers** bei Feedback und Nutzungskennzahlen (eigener Verantwortlicher?) und Rechtsgrundlagen aller Verarbeitungen (siehe `verarbeitungsverzeichnis.md`).
- [ ] **Einwilligung Nutzungskennzahlen:** Text in der App prüfen (pseudonym, Zweck, Dauer, Widerruf); ggf. § 165 Abs. 3 TKG 2021.
- [ ] **Eltern-Links:** Rechtsgrundlage für Termin, Vorname + Initiale und Antworten; Information der Eltern vor dem ersten Link.
- [ ] **Spracheingabe per Mikrofon (ab 1.7):** Einwilligungstext in der App und Abschnitt 3.6 der Datenschutzerklärung prüfen. Offen:
  - Rolle der Spracherkennungsanbieter (Google, Apple, Microsoft): eigene Verantwortliche – oder gemeinsame Verantwortung, weil die App die Übermittlung auslöst?
  - Drittland (USA): EU-U.S. Data Privacy Framework der Anbieter oder ausdrückliche Einwilligung nach Art. 49 Abs. 1 lit. a DSGVO; Hinweis im Einwilligungstext reicht?
  - Zugriff auf das Mikrofon: § 165 Abs. 3 TKG 2021 – deckt die Einwilligung in der App das ab?
  - Stimme ist personenbezogen; die App erkennt keine Sprecher – daher voraussichtlich keine biometrischen Daten nach Art. 9 `[prüfen]`. In der DSFA-Frage mit bedenken.

## B. Technische Schritte (in dieser Reihenfolge)

1. [ ] Supabase-Projekt in der EU-Region anlegen, DPA abschließen, Zwei-Faktor-Anmeldung aktivieren.
2. [ ] `supabase-setup.sql` im SQL-Editor ausführen (kann gefahrlos wiederholt werden).
3. [ ] `supabase-test.sql` ausführen – **jede Zeile muss `ok = true` zeigen**.
4. [ ] In `config.js` nur **Project URL** und **Publishable Key** eintragen – nie den Secret- oder service_role-Key (die App würde ihn ohnehin ablehnen).
5. [ ] `datenschutz.html` und `impressum.html` ausfüllen (alle `[Platzhalter]`), Hinweis „Entwurf“ erst nach rechtlicher Prüfung entfernen; `Stand` eintragen.
6. [ ] Eigene Datenschutzseite? Dann `PRIVACY_URL` in `config.js` setzen.
7. [ ] App-Dateien hochladen (Hosting laut Punkt A), HTTPS prüfen.
8. [ ] Im Browser prüfen: Netzwerk-Mitschnitt zeigt nur die eigene Adresse und Supabase; keine CSP-Fehler in der Konsole. (Die Spracherkennung des Browsers läuft außerhalb der Seite und erscheint dort nicht.)
8a. [ ] Setzt das Hosting Sicherheits-Header, dann `Permissions-Policy: … microphone=(self) …` – **nicht** `microphone=()`, sonst ist der Mikrofon-Knopf gesperrt.
9. [ ] AVV mit dem Verein unterschreiben; Verarbeitungsverzeichnis und TOM ablegen.
10. [ ] Trainer:innen einweisen: „Info an Eltern senden“ vor dem ersten Eltern-Link, Notfall-Info nur mit Zustimmung, Backups mit Passwort.
11. [x] Übungen, Skizzen und Tipps fachlich freigegeben, Regelwerte gegen die ÖFB-Fassung ab 1.7.2026 geprüft (1.4.1, Freigabeliste).

## C. Store-App (nach der Pilotphase)

- [ ] Spracherkennung über ein natives Plugin anbinden (`window.KC_NATIVE_SPEECH`, siehe `datenfluesse.md`) – Android-WebView und iOS-WKWebView bieten die Web Speech API nicht zuverlässig. Wo möglich Erkennung auf dem Gerät (iOS `requiresOnDeviceRecognition`, Android On-Device-Erkennung).
- [ ] iOS: Zweckangaben in `Info.plist` auf Deutsch – `NSMicrophoneUsageDescription` und `NSSpeechRecognitionUsageDescription`.
- [ ] Android: Berechtigung `RECORD_AUDIO` (wird zur Laufzeit abgefragt).
- [ ] Google Play „Datensicherheit“ und Apple „App-Datenschutz“: Audio/Sprachaufnahmen angeben, soweit sie das Gerät verlassen (auch wenn nur kurz verarbeitet) `[prüfen, je nach Plugin und Erkennung auf dem Gerät]`.
- [ ] Datenschutzerklärung öffentlich erreichbar verlinken (beide Stores verlangen eine Adresse) und Abschnitt 3.6 für die native App anpassen.
- [ ] Zielgruppe in den Stores: Erwachsene (Trainer:innen), nicht Kinder.

## D. Nach dem Go-Live

- [ ] Nach jedem Update `supabase-setup.sql` und `supabase-test.sql` erneut ausführen.
- [ ] Löschfristen stichprobenartig prüfen (Table Editor: keine Termine älter als 14 Tage, kein Feedback/keine Kennzahlen älter als 12 Monate).
- [ ] Anfragen von Eltern dokumentieren (Auskunft: „Daten exportieren“, Löschung: „Vollständig löschen“).
