# Technische und organisatorische Maßnahmen (Art. 32 DSGVO) – KickCoach

> **Entwurf – keine Rechtsberatung.** Beschreibt den technischen Stand von KickCoach 1.7. Organisatorische Punkte in `[eckigen Klammern]` müssen Verein und Betreiber festlegen.

## 1. Datenschutz durch Technikgestaltung und Voreinstellungen (Art. 25)

- Für ein Kind ist nur der **Vorname** Pflicht; Geburtstag ohne Jahr möglich; keine Fotos, keine Leistungsbewertungen, keine Rankings.
- Daten liegen standardmäßig **nur auf dem Gerät**. Online-Funktionen sind aus, bis sie eingerichtet werden.
- **Nie am Server und nie im Trainerteam:** Eltern-Kontakte, Notizen, Entwicklungsfelder, Notfall-Info.
- Feedback ohne Namen (Schalter „Meinen Namen mitsenden“ Standard aus).
- Nutzungskennzahlen nur nach ausdrücklicher Einwilligung (Standard aus), pseudonym, mit eigener Kennung, ohne Freitexte und ohne Spieler-/Termin-Kennungen.
- Trainertipps und deren Bewertungen nur lokal.
- Ab 1.7: Mikrofon nur nach Einwilligung (beim ersten Antippen gefragt, Standard aus) und nur nach Tippen; ein Satz, höchstens 20 Sekunden; Abbruch beim Schließen, beim Tippen und im Hintergrund. Keine eigene Tonaufnahme, Ton und Text werden nicht gespeichert; vor der Einwilligung wird die Spracherkennung nicht einmal angelegt (automatisch getestet).
- Ab 1.4: Einsatzzeiten über die Saison nur für das Trainerteam, nie in Eltern-Texten; „Offene erinnern“ schreibt Gruppen-Nachrichten ohne Namen; kurzfristige Absagen nur in der App – **kein Web-Push** (wäre über Push-Dienste Dritter gelaufen).
- Eltern-Links zeigen nur **Vorname + Initiale**; Eltern sehen keine Antworten anderer.

## 2. Vertraulichkeit

| Maßnahme | Umsetzung |
|---|---|
| Transportverschlüsselung | nur HTTPS (Hosting und Supabase) |
| Ende-zu-Ende-Verschlüsselung Trainerteam | AES-GCM 256; Schlüssel nur im `#`-Teil des Einladungslinks und auf den Geräten; Server speichert nur `k1.<art>.<iv>.<daten>` – Klartext wird von der Datenbank abgelehnt |
| Zugriffsschutz Datenbank | RLS auf allen Tabellen ohne Policies, `revoke all` für `anon` und `authenticated`; Zugriff nur über Funktionen (`security definer`, fester `search_path`) – prüfbar mit `supabase-test.sql` |
| Schlüssel | Bearbeitungsschlüssel je Termin (zufällig, ≥ 20 Zeichen); Team- und Mitgliedsschlüssel nur als SHA-256-Hash gespeichert |
| Nur öffentlicher Schlüssel in der App | die App verwendet nur den Publishable-/anon-Key; `sb_secret_…`- und `service_role`-Schlüssel werden in `config.js`, in den Einstellungen und in Links erkannt und **nicht verwendet** |
| Keine Dritten | keine Tracker, keine Werbung, keine externen Bibliotheken, Schriften lokal; Content-Security-Policy: Skript nur mit Hash, Verbindungen nur zur eigenen Adresse und zu Supabase; `Referrer-Policy: no-referrer` |
| Ausgaben | alle Nutzereingaben werden beim Anzeigen maskiert (`esc()`), auch in Tipps, Feedback, Backup- und Kennzahlen-Dialogen |
| Backups | optional mit Passwort verschlüsselt (AES-GCM 256, PBKDF2-SHA256 mit 600 000 Durchläufen, zufälliges Salt/IV); Hinweis, dass Backups Kinderdaten und Teamschlüssel enthalten |

## 3. Integrität

- AES-GCM erkennt jede Veränderung verschlüsselter Daten.
- Trainerteam mit Versionsprüfung (`rev`) gegen gleichzeitiges Überschreiben; Zusammenführen auf dem Gerät.
- Alle Datenbank-Funktionen prüfen **Typen, Längen und Größen**, erlauben nur bekannte Felder (Termine, Feedback, Kader-Einträge) und nur Zahlen/kurze Kennungen bei Kennzahlen.

## 4. Verfügbarkeit und Belastbarkeit

- Offline-fähig (Service Worker), Daten bleiben ohne Netz nutzbar; Feedback, Fehlermeldungen, Kennzahlen und Löschaufträge werden gepuffert und später übertragen.
- Speicherschutz (`navigator.storage.persist`) wird angefragt, Status unter Mehr sichtbar.
- Backup und Wiederherstellung durch die Trainerin/den Trainer.
- Obergrenzen gegen Massenanfragen: neue Termine (1 000/Stunde, 20 000 gesamt, 100 MB), Teams (30/Stunde, 300 gesamt, 200 MB), Feedback (300/Stunde, 30 pro Installation und Tag, 10 000 gesamt), Kennzahlen (500 neue Zeilen/Stunde, 20 000 gesamt, gleiche Woche höchstens stündlich).

## 5. Speicherbegrenzung (automatische Löschung)

| Daten | Frist |
|---|---|
| Eltern-Links und Antworten | 14 Tage nach dem Termin |
| Offene Einladungen ins Trainerteam | 14 Tage |
| Trainerteam | sofort beim Auflösen, sonst 180 Tage nach der letzten Änderung |
| Feedback und Fehlermeldungen | 12 Monate |
| Nutzungskennzahlen | 12 Monate, beim Widerruf sofort |
| Gerät | durch die Trainerin/den Trainer; Saisonwechsel-Assistent löscht auf Wunsch Einträge älter als 24 Monate |

## 6. Betroffenenrechte technisch unterstützt

- Daten-Export pro Kind (lesbare Textdatei).
- „Vollständig löschen“ pro Kind inkl. Antworten in geteilten Eltern-Links (offline vorgemerkt).
- Eltern: „Meine Antwort löschen“.
- Widerruf der Kennzahlen-Einwilligung löscht die Serverdaten.
- „Alle Daten löschen“ entfernt lokal alles und am Server Feedback und Kennzahlen dieser Installation.

## 7. Organisatorische Maßnahmen `[festlegen]`

- `[Wer hat Zugang zum Supabase-Dashboard? Zwei-Faktor-Anmeldung aktiv?]`
- `[Ablauf für Auskunfts- und Löschanfragen – wer antwortet, in welcher Frist?]`
- `[Ablauf bei Datenpannen (Art. 33/34) – Meldung an die Datenschutzbehörde binnen 72 Stunden prüfen]`
- `[Information der Eltern vor dem ersten geteilten Termin – Vorlage „Info an Eltern senden“ in der App]`
- `[Regelmäßig supabase-test.sql ausführen, z. B. nach jedem Update]`
- `[Einweisung der Trainer:innen: Notfall-Info nur mit Zustimmung, keine Gesundheitsdaten in Notizen, Backups verschlüsseln]`
