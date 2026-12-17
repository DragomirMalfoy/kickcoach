# Verzeichnis von Verarbeitungstätigkeiten (Art. 30 DSGVO) – KickCoach

> **Entwurf – keine Rechtsberatung.** Vorlage für Verein und Betreiber. Alle Angaben in `[eckigen Klammern]` ergänzen und das ganze Dokument vor dem Go-Live rechtlich prüfen lassen. Stand: KickCoach 1.7 (Pilot).

**Verantwortlicher:** `[VEREIN, Anschrift, Kontakt]` (Vorschlag – siehe `rollen-und-vertraege.md`)
**Auftragsverarbeiter für die Online-Funktionen:** `[BETREIBER]` mit Unterauftragsverarbeiter Supabase (`[REGION]`)
**Datenschutzkontakt:** `[NAME, E-MAIL]`

Gemeinsam für alle Tätigkeiten:

- **Technische und organisatorische Maßnahmen:** siehe `tom.md`
- **Datenflüsse:** siehe `datenfluesse.md`
- **Rechtsgrundlagen:** überall `[… – prüfen]` – das Verzeichnis nennt nur Vorschläge (seit 1.4.1 für jede Tätigkeit ausformuliert)
- **Drittlandübermittlung:** hängt vom Hosting ab (GitHub Pages / Supabase) – offene Frage, siehe `go-live-checkliste.md`

---

## 1. Trainings- und Teamorganisation auf dem Gerät

| | |
|---|---|
| Zweck | Teams, Kinder, Termine, Trainings, Spiele und Anwesenheit organisieren |
| Betroffene | Kinder, Trainer:innen |
| Daten | Team (Name, Verein, Altersklasse, Wappen, Trainingsort Platz/Halle/Funcourt und Material), Kinder (Vorname; optional Nachname, Geburtstag – Jahr optional –, Position), Termine, Zu-/Absagen, Anwesenheit, Trainingspläne und Bewertungen, Spiele mit Toren und Einsatzzeiten (ab 1.4 auch als Saison-Auswertung je Kind, nur für das Trainerteam, nie in Eltern-Texten), Eltern-Updates |
| Speicherort | nur Browser-Speicher des Trainer-Handys |
| Empfänger | keine (Ausnahmen: Funktionen 4–6 und vom Nutzer ausgelöstes Teilen, siehe `datenfluesse.md`) |
| Löschung | durch die Trainerin/den Trainer: pro Kind „Vollständig löschen“, „Alle Daten löschen“, Saisonwechsel-Assistent (Kinder entfernen, Einträge älter als 24 Monate löschen) |
| Rechtsgrundlage | `[Vorschlag: Art. 6 Abs. 1 lit. b DSGVO (Mitgliedschaft im Verein) bzw. lit. f (berechtigtes Interesse an der Trainings- und Teamorganisation) – im Verein klären]` |

## 2. Eltern-Kontakte, Notizen zum Kind, Entwicklungsfelder

| | |
|---|---|
| Zweck | Eltern erreichen; Beobachtungen nur für die Trainerin/den Trainer |
| Betroffene | Kinder, Eltern |
| Daten | Name und Telefonnummer der Eltern, Freitext-Notiz (ohne Gesundheitsdaten – Hinweis in der App), Entwicklungsfelder und Fortschritt |
| Speicherort | **nur** auf dem Gerät – nie im Trainerteam, nie am Server |
| Löschung | wie 1 |
| Rechtsgrundlage | `[Vorschlag: Art. 6 Abs. 1 lit. f DSGVO (Erreichbarkeit der Eltern, Betreuung des Kindes) – prüfen]` |

## 3. Notfall-Info (besondere Kategorie, Art. 9 DSGVO)

| | |
|---|---|
| Zweck | im Notfall richtig reagieren (z. B. Allergie, Asthmaspray) |
| Betroffene | Kinder |
| Daten | Freitext, Datum der Zustimmung der Eltern |
| Speicherort | **nur** auf dem Gerät; nicht im Trainerteam, nicht am Server; speicherbar nur mit gesetztem Häkchen „Eltern haben zugestimmt“ |
| Löschung | wie 1 |
| Rechtsgrundlage | `[ausdrückliche Einwilligung der Eltern nach Art. 9 Abs. 2 lit. a DSGVO – Form und Nachweis prüfen]` |

## 4. Zu- und Absagen per Eltern-Link (optional)

| | |
|---|---|
| Zweck | Eltern sagen ohne Konto zu oder ab |
| Betroffene | Kinder, Eltern |
| Daten am Server | Termin (Team, Verein, Wappen, Art, Titel, Datum, Uhrzeit, Ort, Info-Text, ggf. Absagegrund, „Absagen genügt“), Kinderliste mit **Vorname + Initiale** und zufälliger Kennung, Antworten (kommt/kommt nicht, Nachricht bis 200 Zeichen) |
| Daten auf dem Eltern-Gerät | zufällige Kennungen der gewählten Kinder (keine Namen) |
| Empfänger | Eltern mit dem Link; Trainer:in mit dem geheimen Bearbeitungsschlüssel |
| Löschung | automatisch 14 Tage nach dem Termin; Eltern: „Meine Antwort löschen“; Kind löschen entfernt Antworten und Eintrag in der Kinderliste |
| Ab 1.4 | „Offene erinnern“: die Trainerin/der Trainer schickt selbst per WhatsApp eine Erinnerung (Einzelnachricht an die Eltern des Kindes oder Gruppentext ohne Namen) – keine Serveränderung. Kurzfristige Absagen der nächsten 48 Stunden werden in der App angezeigt (häufigerer Abruf, keine neuen Daten); kein Web-Push. |
| Rechtsgrundlage | `[Vorschlag: Art. 6 Abs. 1 lit. f DSGVO (Organisation von Training und Spiel); Eltern vorab mit „Info an Eltern senden“ informieren – prüfen]` |

## 5. Trainerteam (optional)

| | |
|---|---|
| Zweck | Daten zwischen Cheftrainer:in und bis zu 2 Co-Trainer:innen abgleichen |
| Betroffene | Kinder, Trainer:innen |
| Daten am Server | ein **Ende-zu-Ende-verschlüsselter** Datenblock (Team inkl. Ort/Halle/Funcourt, Kader mit Name, Geburtstag, Position, Termine, Anwesenheit, Trainings, Spiele); Mitglieder: zufällige Kennung, SHA-256-Hash des Schlüssels, Name (max. 40 Zeichen), Zeitpunkte |
| Nicht geteilt | Notizen, Eltern-Kontakte, Entwicklungsfelder, Notfall-Info, „Absagen genügt“, Trainertipps |
| Löschung | beim Auflösen sofort; sonst 180 Tage nach der letzten Änderung; offene Einladungen nach 14 Tagen |
| Rechtsgrundlage | `[Vorschlag: Art. 6 Abs. 1 lit. f DSGVO (gemeinsame Betreuung durch das Trainerteam) – prüfen]` |

## 6. Pilot-Feedback und Fehlermeldungen (optional)

| | |
|---|---|
| Zweck | Fehler finden, App verbessern |
| Betroffene | Trainer:innen |
| Daten am Server | Text, Art (Idee/Problem/Lob/Fehler), Screen, Gerätetyp, App-Version, Altersklasse, zufällige Installations-Kennung; Trainer- und Teamname **nur mit Schalter „Meinen Namen mitsenden“** (Standard aus); technische Fehlermeldungen ohne Inhalte und Namen (höchstens stündlich gebündelt) |
| Löschung | nach 12 Monaten; „Alle Daten löschen“ entfernt die Einträge dieser Installation |
| Verantwortlich | `[BETREIBER als eigener Verantwortlicher? prüfen]` |
| Rechtsgrundlage | `[Vorschlag: Art. 6 Abs. 1 lit. f DSGVO (Verbesserung der App); Betreiber als eigener Verantwortlicher – prüfen]` |

## 7. Pseudonyme Nutzungskennzahlen (nur mit Einwilligung)

| | |
|---|---|
| Zweck | Pilotversion verbessern (Was wird genutzt? Wo hakt es?) |
| Betroffene | Trainer:innen (pseudonym) |
| Daten am Server | Wochenwerte je zufälliger Kennung (bei jeder Einwilligung neu, nicht die Feedback-Kennung): App-Version, Altersklasse, Rolle, Kadergröße in Stufen, aktive Tage, erstellte (davon per Spracheingabe, davon mit dem Mikrofon in der App)/gestartete/abgeschlossene Trainings je Ort, Ø Bewertungen, „wieder verwenden“, Kennungen getauschter/ausgeblendeter Bibliotheks-Übungen, geteilte Eltern-Links und Rücklauf (Antworten/Kader, Training/Spiel getrennt), abgesagte Termine, erfasste Spiele/Turniere, gezeigte/hilfreiche Tipps, einmalig Zeit bis zum ersten Plan und ersten Training |
| Nicht erfasst | Namen, Freitexte, Spieler- und Termin-Kennungen, Kontakte |
| Häufigkeit | höchstens ein Upload pro Tag, offline gepuffert |
| Löschung | nach 12 Monaten; Widerruf (Mehr → Pilot) löscht sofort; „Alle Daten löschen“ ebenso |
| Verantwortlich | `[BETREIBER als eigener Verantwortlicher? prüfen]` |
| Rechtsgrundlage | `[Einwilligung – Art. 6 Abs. 1 lit. a DSGVO, ggf. § 165 Abs. 3 TKG 2021 – prüfen]` |

## 8. Auslieferung der Web-App (Hosting)

| | |
|---|---|
| Zweck | App und Rechtstexte bereitstellen |
| Betroffene | alle, die die App oder einen Eltern-Link öffnen |
| Daten | technisch notwendige Verbindungsdaten (z. B. IP-Adresse, Zeitpunkt, Browser) beim Hoster |
| Empfänger | `[HOSTING, z. B. GitHub Pages oder EU-Hoster]` |
| Löschung | `[laut Hoster]` |
| Rechtsgrundlage | `[Vorschlag: Art. 6 Abs. 1 lit. f DSGVO (sichere Auslieferung der Web-App); bei GitHub Pages Drittlandbezug USA (EU-U.S. Data Privacy Framework) – prüfen]` |

## 9. Trainertipps

Nur lokal: welche Tipps gezeigt, ausgeblendet und mit 👍/👎 bewertet wurden. Kein Server, kein Trainerteam. Gezählt werden diese Werte nur, wenn Funktion 7 eingewilligt ist.

## 10. Vom Nutzer ausgelöste Weitergaben

Backup-Datei (optional verschlüsselt), Daten-Export pro Kind, Kalender-Datei (.ics), Google-Kalender-Link, Teilen per WhatsApp/Systemmenü (Eltern-Texte, Updates, Trainingsplan, Einladungslinks). Die App überträgt hier nichts selbst – die Trainerin/der Trainer entscheidet über Empfänger und Kanal. Details: `datenfluesse.md`.

## 11. Spracheingabe per Mikrofon (ab 1.7, nur mit Einwilligung)

| | |
|---|---|
| Zweck | Training per Sprache einstellen (Dauer, Ort, Schwerpunkt, Kinderzahl, Material, Termin) |
| Betroffene | Trainer:innen (Stimme); Kinder nur, falls jemand trotz Hinweis Namen nennt |
| Daten | Sprachaufnahme und technische Daten (z. B. IP-Adresse, Spracheinstellung) beim Spracherkennungsdienst; erkannter Text nur flüchtig im Arbeitsspeicher der App |
| Bei KickCoach gespeichert | nur Zeitpunkt und Textversion der Einwilligung auf dem Gerät – kein Ton, kein Text, nichts am Server |
| Empfänger | Spracherkennungsdienst des Browsers bzw. Betriebssystems: Google (Chrome, Android), Apple (Safari, iOS), Microsoft (Edge); Firefox auf dem Gerät `[Rolle prüfen: voraussichtlich eigene Verantwortliche]` |
| Drittland | möglich (USA) `[prüfen: EU-U.S. Data Privacy Framework der Anbieter bzw. Art. 49 Abs. 1 lit. a DSGVO]` |
| Löschung | bei KickCoach nichts zu löschen; Einwilligung: Widerruf (Mehr → Datenschutz) oder „Alle Daten löschen“; beim Anbieter laut dessen Bestimmungen `[prüfen]` |
| Verantwortlich | `[prüfen: Betreiber (Funktion der App) – die Daten erreichen den Betreiber nicht]` |
| Rechtsgrundlage | `[Einwilligung – Art. 6 Abs. 1 lit. a DSGVO; Zugriff auf das Mikrofon ggf. § 165 Abs. 3 TKG 2021 – prüfen]` |
