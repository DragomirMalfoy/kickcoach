# KickCoach Pilot 1.7 – Funktionen & Go-Live

Stand: 17. Dezember 2026 · Version `1.7.0-pilot` (Mikrofon in der App) · Paket: `kickcoach-pilot-1.7.zip` (für GitHub Pages oder jeden anderen Webspace), Vorschau: `kickcoach-pilot-1.7.html`

## Neu in 1.7 – eigener Mikrofon-Knopf (mit Einwilligung)
Im Sprach-Fenster (Training → Neu → „Per Sprache erstellen“) gibt es jetzt einen großen **Mikrofon-Knopf**. Die Tastatur bleibt zu, du tippst einfach aufs Mikrofon und sprichst.

1. **Beim ersten Antippen** fragt KickCoach nach deiner Einwilligung und erklärt kurz: wohin die Sprache geht, dass KickCoach weder Ton noch Text speichert, dass keine Kindernamen nötig sind, dass es freiwillig ist und wo du widerrufst. **„Einverstanden – Mikrofon nutzen“** startet sofort; **„Lieber nicht“** führt zurück – tippen und das Tastatur-Mikrofon gehen weiter.
2. Danach fragt der **Browser bzw. das Handy einmal** nach der Mikrofon-Freigabe. Solange diese Frage offen ist, zeigt KickCoach „Bitte erlaube das Mikrofon im Hinweis deines Browsers bzw. Handys“ und wartet bis zu 30 Sekunden.
3. **Roter Knopf = KickCoach hört zu.** Das Gesagte erscheint schon beim Sprechen im Textfeld, die Vorschau mit ✓ darunter. Schluss ist nach deinem Satz, spätestens nach 20 Sekunden – oder du tippst nochmal.
4. Fehlt etwas: nochmal aufs Mikrofon tippen und ergänzen (z. B. „mit 12 Kindern“) – der neue Satz wird **angehängt**. **„Leeren“** löscht den Text.
5. **„Training erstellen“** oder **„Nur übernehmen“** – wie in 1.6.

- **Entscheidung vom 17.12.2026 – Ausnahme von „keine Anfragen an Dritte“:** Nur für diese Funktion und nur nach Einwilligung schickt der Browser die Sprache an seinen Spracherkennungsdienst – Chrome und Android an Google, Safari und iPhone an Apple, Edge an Microsoft; Firefox erkennt auf dem Gerät. Zurück kommt nur Text. KickCoach selbst nimmt keinen Ton auf, speichert weder Ton noch Text und schickt nichts an Supabase oder ins Trainerteam. Vor der Einwilligung wird die Spracherkennung nicht einmal angelegt (automatisch geprüft).
- **Widerruf:** Mehr → Datenschutz → **Spracheingabe per Mikrofon** zeigt „An – eingewilligt am …“ → **„Einwilligung widerrufen“**. Danach fragt KickCoach beim nächsten Antippen wieder. „Alle Daten löschen“ entfernt die Einwilligung ebenfalls. Die Mikrofon-Freigabe selbst steuert man in den Browser- bzw. Handy-Einstellungen.
- **Gespeichert wird nur** `settings.voiceMic` (Zeitpunkt und Version des Einwilligungstexts) auf dem Handy. Ändert sich der Text wesentlich, in `voice.js` `VC_CONSENT_V` erhöhen – dann wird neu gefragt.
- **Verständliche Hinweise statt Fehler:** Mikrofon gesperrt (mit Weg zu den Einstellungen), nichts gehört, kein Mikrofon gefunden, kein Internet, Spracherkennung startet nicht (nach 6 Sekunden ohne Antwort des Dienstes), österreichisches Deutsch nicht verfügbar (dann automatisch Deutsch). Das Mikrofon stoppt sofort, wenn du das Fenster schließt, zu tippen beginnst oder die App in den Hintergrund geht.
- **Kein Spracherkennungsdienst im Browser** (z. B. manche Browser, App-Hüllen): kein Knopf, sondern wie in 1.6 der Tipp zum Tastatur-Mikrofon. Mehr → Datenschutz zeigt dann „In diesem Browser nicht verfügbar“.
- **Kennzahl (nur mit Einwilligung zu Nutzungskennzahlen):** zusätzlich gezählt, wie viele per Sprache erstellte Trainings mit dem Mikrofon in der App entstanden – kein Text.
- **Datenschutzerklärung (Entwurf):** neuer Abschnitt **3.6 „Spracheingabe per Mikrofon“** (Daten, Empfänger, Drittland, Zweck, Rechtsgrundlage, Widerruf, Store-App), angepasst in 2, 3.1, 3.5, 5, 6, 7 und 8; Abschnitt 8 heißt jetzt „Auftragsverarbeiter und weitere Empfänger“. Die Einwilligung verlinkt direkt auf `datenschutz.html#spracheingabe`. Betreiber-Doku ergänzt: Verarbeitungsverzeichnis (neue Tätigkeit 11), Datenflüsse, TOM, Rollen und Verträge, Go-Live-Checkliste (offene Rechtsfragen und Teil C „Store-App“). Alles bleibt „Entwurf – vor Go-Live rechtlich prüfen“.
- **Go-Live-Header:** Wer Sicherheits-Header setzt (`07_GO_LIVE_TECHNIK.md`, `_headers`), muss jetzt `microphone=(self)` statt `microphone=()` eintragen – sonst ist der Knopf gesperrt. GitHub Pages setzt diesen Header nicht.
- **Vorbereitet für die Store-App (nach dem Pilot):** In App-Hüllen für Google Play und den App Store fehlt die Web Speech API (Android-WebView) bzw. funktioniert nicht (iOS-WKWebView). KickCoach nimmt deshalb eine native Spracherkennung entgegen: Stellt die Hülle `window.KC_NATIVE_SPEECH.create()` bereit (gleiche Schnittstelle wie die Browser-Spracherkennung, z. B. über ein Capacitor-Plugin, wo möglich auf dem Gerät), erscheint derselbe Knopf mit derselben Einwilligung – automatisch getestet. Was für die Stores noch zu tun ist, steht in `go-live-checkliste.md` Teil C und in `07_GO_LIVE_TECHNIK.md`.

## Neu in 1.6 – Training per Sprache erstellen
Im Generator (Training → Neu) steht ganz oben **„Per Sprache erstellen“**. Ein Satz genügt, z. B. „Morgen 75 Minuten Torschuss in der Halle mit 14 Kindern, wir haben Bälle, Hütchen und Langbänke“.

1. **„Per Sprache erstellen“** antippen.
2. Ab 1.7 den **Mikrofon-Knopf** in KickCoach antippen (siehe oben) – oder ins Textfeld tippen und auf der Tastatur das **Mikrofon** nutzen (iPhone: unten rechts, Android/Gboard: oben rechts) bzw. den Satz tippen. Ohne Spracherkennung im Browser ist das Textfeld sofort aktiv.
3. KickCoach zeigt sofort, was es verstanden hat (✓). Alles, was du nicht sagst, bleibt wie eingestellt.
4. **„Training erstellen“** – fertig. Oder **„Nur übernehmen“**, um im Formular noch etwas anzupassen.

| Was du sagen kannst | Beispiele | Wird zu |
|---|---|---|
| Ort und Größe | Halle, Turnsaal, kleine/große Halle, Dreifachhalle, Funcourt, Soccerhalle, Platz, draußen, Kunstrasen, Käfig; drinnen auch „wenig Platz“ | Wo? und Hallen- bzw. Court-Größe |
| Dauer | 60 Minuten, eine Stunde, eineinhalb Stunden, Dreiviertelstunde, 1 Stunde 15, einstündig | 45 / 60 / 75 / 90 Min (gerundet) |
| Schwerpunkt | Passen, Torschuss, Elfmeter, Dribbling, Technik, Finten, Ballannahme, Zweikampf, 1 gegen 1, Koordination, Schnelligkeit, Antritt, Sprints, Fitness, Ausdauer, Kondition, Sprünge, Sprungkraft, Landen, Plyometrie, Spielaufbau, Verteidigen, Abwehr, Pressing, Umschalten, Konter, Spaß | der passende Schwerpunkt der Altersstufe |
| Kinder | 14 Kinder, zwölf Spieler, wir sind 16, zu zehnt, mit allen Kindern | Wie viele Kinder? |
| Material | „wir haben Bälle, Hütchen und Minitore“ (kommt dazu) · „ohne Leibchen“ (fällt weg) · „nur Bälle und Hütchen“ (ersetzt) | Material am gewählten Ort |
| Termin | heute, morgen, übermorgen, Donnerstag, nächste Woche Dienstag, 18.12., 18. Dezember | verknüpft das Training im Kalender – Ort, Dauer und Zusagen kommen von dort |

- **Altersgerecht:** Gibt es einen Schwerpunkt in der Altersstufe nicht, nimmt KickCoach den nächstliegenden und sagt es dazu – z. B. U6–U8: „Plyometrie“ → Koordination, „Fitness“ → Spaß & Bewegung; U12–U18: „Zweikampf“ → Verteidigen. Mehrere Schwerpunkte in einem Satz → der zuerst genannte, mit Hinweis. Nennst du eine andere Altersklasse („U14“), plant KickCoach trotzdem für das aktive Team und weist darauf hin.
- **Hinweise statt Raten:** Dauer außerhalb von 45–90 Minuten, Material, das es am Ort nicht gibt, ein Datum ohne Training im Kalender oder „Tormann-Training“ (noch kein eigener Schwerpunkt) – KickCoach sagt jeweils, was es daraus macht. „Abschlusstraining“ (vor dem Spiel) wird nicht als Torschuss gelesen, „Tore schießen“ nicht als Material.
- **Datenschutz:** KickCoach wertet den Satz nur auf dem Handy aus, speichert ihn nicht und schickt ihn nicht an den KickCoach-Server. Das Diktat über die Tastatur ist eine Funktion des Betriebssystems, die Trainer:innen selbst steuern; ob die Sprache dabei das Handy verlässt, hängt von Gerät und Tastatur-Einstellungen ab. Die Spracherkennung des Browsers schickt in Chrome und Safari die Sprache standardmäßig an Google bzw. Apple ([MDN: Using the Web Speech API](https://developer.mozilla.org/en-US/docs/Web/API/Web_Speech_API/Using_the_Web_Speech_API)) – deshalb nutzt KickCoach sie ab 1.7 nur nach ausdrücklicher Einwilligung (siehe oben). Namen von Kindern sind nicht nötig.
- **Kennzahl (nur mit Einwilligung):** gezählt wird nur, wie viele Trainings per Spracheingabe erstellt wurden – kein Text.
- **Go-Live (`07_GO_LIVE_TECHNIK.md`):** Ab 1.7 gehört in die Kopfzeile `Permissions-Policy` der Eintrag `microphone=(self)` (siehe „Neu in 1.7“). Die dort geplanten App-Änderungen für den Go-Live (Installationshilfe, Zähler, Verkleinerung) bauen jetzt auf 1.7 auf.


## Neu in 1.5 – Schwerpunkte je Altersstufe
Im Generator (Training → Neu → Schritt 3 „Schwerpunkt“) gibt es vier neue Schwerpunkte: **Technik & Dribbling**, **Fitness**, **Plyometrie** und als vierte Kategorie **Schnelligkeit**. Wie viele Schwerpunkte angeboten werden und wie sie heißen, hängt von der Altersstufe des Teams ab:

| Altersstufe | Schwerpunkte | Neu dazu |
|---|---|---|
| U6–U8 | 7 | **Reaktion & Schnelligkeit** · „Dribbling“ heißt jetzt **Technik & Dribbling** |
| U9–U11 | 9 | **Schnelligkeit**, **Fitness spielerisch**, **Springen & Landen** |
| U12–U14 | 9 | **Schnelligkeit & Agilität**, **Fitness & Athletik**, **Plyometrie** |
| U15–U18 | 9 | **Technik & Dribbling**, **Fitness & Athletik**, **Plyometrie** (Schnelligkeit gab es schon, heißt jetzt **Schnelligkeit & Agilität**) |

- **Warum Schnelligkeit als vierte Kategorie:** Reaktion, Antritt und Richtungswechsel brauchen Kinder in jedem Spiel, und sie lassen sich in jedem Alter spielerisch trainieren. Bisher gab es Schnelligkeit nur für U15–U18.
- **Komplexität wächst mit dem Alter:** U6–U8 bekommen bewusst keine Fitness- und Sprung-Schwerpunkte – Ausdauer, Kraft und Koordination entstehen dort im Spiel mit Ball. U9–U11 bekommen spielerische Varianten („Fitness spielerisch“, „Springen & Landen“). Ab U12 kommen Athletik mit Körpergewicht, Intervall-Spiele und Plyometrie dazu.
- **Belastung im Blick:** Unter dem gewählten Schwerpunkt steht ein kurzer Hinweis, z. B. Plyometrie ab U12: „Höchstens 2 Sprung-Einheiten pro Woche mit 2–3 Tagen Abstand, ca. 50–80 Bodenkontakte, nur ausgeruht“, „Springen & Landen“ (U9–U11): „Wenige, saubere Sprünge (ca. 30–40 Bodenkontakte)“. Der Generator plant höchstens **2 Sprung-Übungen** pro Training.
- **11 neue Übungen**, alle für Platz, Halle und Funcourt (mit Hallen-Hinweis und Skizze). Jede hat den Abschnitt **„Sicherheit & Belastung“**, im Live-Training steht er unter „Ablauf“. Athletik-Blöcke heißen im Plan „Athletik“ statt „Technik“. Die neuen Übungen tragen „Neu“, bis du sie nach einem Test im Training freigibst (Freigabeliste, Blatt „Athletik 1.5“); in der Bibliothek stehen sie oben.

| Schwerpunkt | Neue Übungen |
|---|---|
| Fitness | Würfel-Fitness mit Ball (U9–U11) · Fitness-Runde mit Ball (U9–U11) · Athletik-Zirkel mit Körpergewicht (U12–U18) · Intervall-Spiel 3 gegen 3 / 4 gegen 4 (U9–U18) |
| Plyometrie / Springen & Landen | Lande-Schule (U9–U14) · Hüpf-Parcours mit Ball (U9–U11) · Sprung-Quadrate (U12–U18) · Sprünge + Antritt mit Ball (U12–U18) · Einbeinige Sprünge & Stabilität (U15–U18) |
| Schnelligkeit | Tier-Startsignale (U6–U8) · Richtungswechsel mit Ball (U12–U18) |

- **8 bisherige Übungen** passen jetzt zusätzlich zu den neuen Schwerpunkten oder zu weiteren Altersklassen, z. B. Finten-Schule, Schattendribbling und Linienfußball auch für U15–U18. Liste mit Begründung: Freigabeliste, Blatt „Zuordnungen 1.5“.
- **Abschlussspiel-Regeln:** Fitness – „Tor zählt nur, wenn alle eigenen Spieler in der gegnerischen Hälfte sind“; Plyometrie – „Keine Zusatzregel – nach den Sprüngen einfach spielen lassen“. Die Entwicklungsfelder „Koordination“ und „Tempo & Antritt“ werden bei Sprung-Einheiten berücksichtigt.
- **Eigene Übungen:** neues Feld „Sicherheit & Belastung (optional)“; die neuen Schwerpunkte sind wählbar. „Als eigene Übung bearbeiten“ übernimmt den Sicherheitstext der Vorlage.
- **Trainerteam robuster:** Schwerpunkte einer späteren Version bleiben beim Abgleich erhalten, statt auf „Spaß & Bewegung“ zurückzufallen.

**Worauf die Belastungsregeln beruhen**
- Kinder und Jugendliche mit wenig Trainingserfahrung sollen viele verschiedene Sprung- und Landeaufgaben in moderatem Umfang machen; die Intensität steigt erst, wenn die Technik sitzt ([Lloyd u. a., Plyometric Training for Young Athletes](https://www.doi.org/10.4324/9781351115346-9)). Zwei Einheiten pro Woche reichen für Einsteiger ([Cardiff Metropolitan University](https://pure.cardiffmet.ac.uk/en/publications/plyometric-training-for-young-athletes-2/)).
- Übersichtsarbeit zu Nachwuchsfußballern: 2 Tage pro Woche, 72 Stunden Pause zwischen Sprung-Tagen, 3–4 Übungen mit 2–4 Serien à 6–15 Wiederholungen ([Bedoya u. a. 2015](https://lida.sport-iat.de/ta/Record/4035788?lng=en)); Studien im Fußball nutzen meist rund 80 Sprünge pro Einheit ([Review 2022](https://pmc.ncbi.nlm.nih.gov/articles/PMC9230747)) – KickCoach bleibt mit 50–80 Bodenkontakten darunter.
- Das Aufwärmprogramm „11+ Kids“ (7–13 Jahre) mit Lande-Übungen senkte die Verletzungen nach einer Saison um 48 %, schwere um 74 % ([Universität Basel](https://www.unibas.ch/en/News-Events/News/Uni-Research/Soccer-Injuries-in-Children.html)).
- Im Kinderfußball werden Koordination, Technik und Schnelligkeit großteils in spielerische Übungsformen verpackt ([SBFV, E-Jugend](https://www.sbfv.de/fileadmin/user_upload/Nav_Fussball/Kinder/Trainingsformen/E-Jugend/E-Jugend_Phase_2_UEbungsform.pdf)).

## Neu in 1.4.1 – Freigabe abgeschlossen
Alle offenen Prüfpunkte aus 1.4 sind entschieden. Jede Entscheidung mit Begründung steht in der Freigabeliste (Tabelle „KickCoach – Freigabeliste 1.4“, seit 1.5 mit den Blättern „Athletik 1.5“ und „Zuordnungen 1.5“).

| Bereich | Ergebnis |
|---|---|
| **Hallen- und Funcourt-Übungen** | 38 Übungen freigegeben (31 unverändert, 7 korrigiert: Material ergänzt, Rolle vorwärts im Abenteuer-Parcours nur freiwillig, Duell-Staffel mit Schusslinie, Ziel-Passen erst passen, wenn der Ball liegt). 6 Dubletten entfernt, weil eine bereits freigegebene Übung dasselbe drinnen schon abdeckt: Futsal-Aktivierung 4 gegen 1, Kastentor-Schießen, Funiño in der Halle, Hallen-Turnier, Auslaufen und Dehnen auf Matten, Siebenmeter-Runde. Kein „Neu“-/„Entwurf“-Hinweis mehr. |
| **Ort-Zuordnung** | 66 von 70 bisherigen Übungen passen. Geändert: „Torschuss nach Dribbling“ und „3 gegen 3 mit Schusszone“ jetzt auch in Halle und Funcourt (ab mittlerer Größe, auf Hallen- bzw. Court-Tore); Hallen-Hinweise bei „Rondo 4 gegen 1“ (Futsal-Variante) und „Funiño 3 gegen 3“ (Kastenteile, Eindribbeln) ergänzt. |
| **Skizzen** | alle 108 geprüft; zwei korrigiert (Futsal-Duell: 2 m Abstand zwischen den Feldern; Duell-Staffel: Schusslinie). |
| **Trainertipps** | alle 38 freigegeben – 19 sinngemäß aus den ÖFB-Vorschriften (mit Paragraf), 19 als geprüfte KickCoach-Praxistipps. |
| **Spielregeln** | Neue ÖFB-Fassung **gültig ab 1.7.2026** (gilt für die Saison 2026/27) gefunden und alle Werte U6–U18 dagegen geprüft. Neu in der Regelkarte: U13-Tore **2 × 5 m** (§ 16 (3)); U12 und U13: Landesverband kann alternativ Tore 2–2,2 × 6–6,4 m vorsehen (§ 30, § 16 (3)); **Powerplay** U6–U12: liegt ein Team mit 4 Toren zurück, darf es einen zusätzlichen Spieler einsetzen, bis der Rückstand wieder 3 Tore beträgt (§ 25 (5)). Kein Wert steht mehr auf „zu prüfen“. |
| **WFV** | Eine eigene WFV-Festlegung ist online nicht auffindbar – die Bestimmungen stehen im WFV-Datenservice beim jeweiligen Bewerb (Menüpunkt „Bestimmungen“). Deshalb keine WFV-Angaben in der App; der U14-Hinweis lautet neutral „Der Landesverband kann die U14 auch im 9er-Fußball austragen – maßgeblich ist die Ausschreibung deiner Liga“. Zwischenjahrgänge (der WFV führt Ligen U7–U16 und U18), Spätgeborene (prüft Fußball-Online) und Turnierformen bleiben wie sie sind. |
| **Rechtliches (Entwurf bleibt Entwurf)** | `datenschutz.html`: Supabase-Region „EU – Frankfurt (eu-central-1)“ und GitHub Pages als Pilot-Hosting eingetragen (mit Prüfvermerk). `impressum.html`: grundlegende Richtung eingetragen. Neu: `docs/datenschutz/einwilligung-notfall-info.md` (Vorlage). `verarbeitungsverzeichnis.md`: Rechtsgrundlagen-Vorschläge für jede Tätigkeit. `go-live-checkliste.md`: Recherche-Stand zu Hosting, Supabase, DSFA und Impressum. Alle Rechtstexte behalten „Entwurf – vor Go-Live rechtlich prüfen“. |

## Was jetzt noch offen ist – das kann nur ihr erledigen
1. **Eigene Angaben eintragen:** Verantwortlicher (Vorschlag: der Pilotverein, vertreten durch den Vorstand), Kontakt für Datenschutz-Anfragen, Betreiber bzw. Medieninhaber (du), Datum – in `datenschutz.html` und `impressum.html`.
2. **Rechtliche Prüfung** der Vorschläge (Rechtsgrundlagen, Rollen/AVV, Drittland bei GitHub Pages und Supabase, DSFA-Einschätzung, Einwilligungsvorlage) – danach den Hinweis „Entwurf“ entfernen.
3. **Hosting:** Pilot auf GitHub Pages; vor dem öffentlichen Go-Live auf einen EU-Webspace umziehen (die App läuft dort unverändert).
4. **Echte Handys:** Update-Hinweis einmal auf einem iPhone mit installierter App und einem Android-Handy prüfen (im Emulator mit iPhone- und Pixel-Profil bestanden).
5. **U14 im WFV:** in der Ausschreibung eurer Liga nachsehen, ob 11er oder 9er – die App lässt beides zu.
6. **Neue Übungen aus 1.5 testen:** jede Athletik-Übung ein- bis zweimal im Training ausprobieren und in der Freigabeliste (Blatt „Athletik 1.5“, Spalte „Im Training prüfen“) freigeben oder korrigieren. Bis dahin tragen sie „Neu“ – nutzen kannst du sie sofort.
7. **Mikrofon (1.7) rechtlich prüfen lassen:** Einwilligungstext in der App, Abschnitt 3.6 der Datenschutzerklärung und die offenen Punkte in `go-live-checkliste.md` (Rolle von Google/Apple/Microsoft, Drittland USA, § 165 Abs. 3 TKG 2021). Bis dahin ist der Knopf im Pilot nutzbar – die Texte tragen „Entwurf“.


## Neu in 1.4 – wo finde ich was?
| Funktion | Ort in der App |
|---|---|
| **Offene erinnern** | Termin → „Offene erinnern (4)“ – bei Spielen und Turnieren immer, bei Trainings nur, wenn „Absagen genügt“ aus ist. Holt vorher die neuesten Rückmeldungen. Kinder mit Elternkontakt auf dem Handy: je ein WhatsApp-Link mit vorbereitetem Text (Name des eigenen Kindes + Link). Alle anderen: eine Gruppen-Nachricht **ohne Namen** („Für Samstag fehlen noch ein paar Rückmeldungen – bitte kurz über den Link antworten“). Keine Serveränderung. |
| **Kurzfristige Absagen** | Beim Öffnen und beim Zurückkehren in die App holt KickCoach die Rückmeldungen für Termine der nächsten 48 Stunden. Neue Absagen erscheinen oben auf Home („2 neue Absagen für morgen“) – antippen öffnet den Termin, ✕ blendet aus. **Kein Web-Push** (Begründung unten). |
| **Einsatzzeiten über die Saison** | Team → Spieler → „Einsatzzeiten“: pro Kind Spiele, Gesamt- und Ø-Einsatzzeit, Anteil an der möglichen Spielzeit, Turniere separat; Filter „Saison 1.7.–30.6.“ oder „Alles“; neutraler Hinweis bei deutlich ungleicher Verteilung. Im Spielerprofil der Abschnitt „Einsatzzeit Saison“. Nur für dich und dein Trainerteam, nie in Eltern-Texten. |
| **Übungsskizzen** | Jede Übung (seit 1.5: 119, Platz, Halle, Funcourt) hat eine Skizze: im Übungsdetail offen, in der Plan-Vorschau eingeklappt („Skizze anzeigen“), im Live-Training unter „Aufbau“. Hell/dunkel, mit Legende und Screenreader-Beschreibung. Seit 1.4.1 alle geprüft. |

## Entscheidung: kein Web-Push (nur der In-App-Teil von B2)
Push-Nachrichten bei geschlossener App laufen technisch immer über die Push-Dienste der Browser-Hersteller (Google, Apple, Mozilla). Dafür bräuchte es zusätzlich eine Server-Funktion mit geheimem VAPID-Schlüssel, die Termin-Infos an diese Dienste schickt. Das widerspricht der Vorgabe „keine Requests an Dritte“, bringt weitere Empfänger mit möglichem Drittlandbezug ins Spiel und funktioniert auf dem iPhone nur bei installierter App. Deshalb: nur die Anzeige in der App. Wenn ihr Push später wollt, braucht es zuerst eine rechtliche Prüfung (AVV/Drittland) und eine Einwilligung pro Gerät.

## Prüfpunkte aus 1.4 – in 1.4.1 entschieden
- **Skizzen:** alle geprüft, zwei korrigiert (siehe oben). Die Skizzen sind schematisch (nicht maßstäblich).
- **Texte von „Offene erinnern“:** bleiben – neutral, Gruppentext ohne Namen.
- **Einsatzzeiten:** Definition „mögliche Spielzeit“ (Abschnitte × Minuten bzw. Spiele × Minuten, Turniere getrennt) und der neutrale Hinweis ab 25 Prozentpunkten Unterschied bleiben.

---

# Stufe 1 (1.3) – weiterhin gültig

## Neu in 1.3 – wo finde ich was?
| Funktion | Ort in der App |
|---|---|
| **Update-Hinweis** | erscheint dezent unten: „Neue Version verfügbar – Aktualisieren“ (nie während Live-Training, Live-Spiel oder offenem Formular) |
| **Speicherschutz** | Mehr → Daten → „Speicherschutz“ (Status + Tipp: als App installieren, Backup) |
| **Fehlerprotokoll** | automatisch; Feedback „Problem“ hängt die letzten 5 Meldungen an; mit Online-Funktionen max. 1× pro Stunde gebündelt (`kc_feedback`, Art „fehler“) |
| **Live-Spiel nach ÖFB** | Termin → „Spiel starten“: Werte aus den ÖFB-Vorschriften (Fassung ab 1.7.2026) der Altersklasse, U6–U8 als Spiele-Folge mit Wechsel-Signal alle 2 Min, ab U9 Abschnitte mit Pause und Mindest-Einsatzzeit; U14 mit Hinweis auf eine mögliche 9er-Ausschreibung des Landesverbands |
| **Turnier live** | Turnier-Termin → „Turnier starten“: Spiele nacheinander, Gegner je Spiel, Einsatzzeit über alle Spiele, Ergebnistext vorbefüllt |
| **Spielregeln-Karte** | Team → Spieler → „Spielregeln U9“ (Quelle, Paragraf, Stand, „ohne Gewähr“; ab 1.4.1 mit Powerplay-Regel für U6–U12) |
| **Absagen genügt** | Team bearbeiten → „Bei Trainings genügt eine Absage“ (Standard an, pro Team, **nur auf diesem Handy**); Home, Kalender und Termin zeigen „15 kommen · 0 abgesagt“ |
| **Termin absagen** | Termin → Stift → „Termin absagen“ (Grund, „Eltern informieren“, Eltern-Link zeigt „Abgesagt“, rücknehmbar) |
| **Eltern-Link merkt sich das Kind** | automatisch auf dem Eltern-Handy („Für Max K. · ändern“), „Meine Antwort löschen“ |
| **Spielplan erneut importieren** | Kalender → Kalender-Symbol → .ics: Neu / Geändert / Unverändert / Nicht mehr im Spielplan; „Heim – Gast“ wird erkannt; „Soccerhalle/Funcourt“ im Ort → Funcourt |
| **Drei Trainingsorte** | Training → „Wo?“ **Platz** (Rasen/Kunstrasen) · **Halle** (Turnhalle) · **Funcourt** (Kunstrasen indoor), je mit eigener Größe und eigenem Material; auch in Einrichtung, Termin und Team bearbeiten |
| **Hallen- und Funcourt-Übungen** | 38 eigene Hallen- und Funcourt-Übungen (seit 1.4.1 geprüft), Bibliothek-Filter „Halle“ und „Funcourt“, Sicherheits-Check in der Vorschau (Halle bzw. Funcourt), Live „Aufbau“ mit Hallen-Hinweisen |
| **Team-Einstellungen im Trainerteam** | Standard-Ort, Hallen- und Funcourt-Größe und -Material werden jetzt **mit dem Trainerteam abgeglichen** („Absagen genügt“ bleibt pro Handy) |
| **Eigene Übungen** | jedes Material wählbar, Ort Platz / Halle / Funcourt ankreuzen |
| **Info an Eltern** | Team → Eltern → „Info an Eltern senden“ (auch am Ende der Einrichtung) |
| **Notfall-Info** | Spieler bearbeiten → „Notfall-Info“ (nur mit Zustimmung der Eltern, nur auf diesem Handy) |
| **Daten eines Kindes** | Spieler → „Exportieren“ (Textdatei) / „Vollständig löschen“ (auch in Eltern-Links) |
| **Saisonwechsel** | Mehr → Daten → „Saisonwechsel“ (ab 1. Juli markiert; nichts passiert automatisch) |
| **Feedback ohne Namen** | Sprechblase → Schalter „Meinen Namen mitsenden“ (Standard aus: nur Altersklasse, Screen, Gerät, Version) |
| **Backup verschlüsseln** | Mehr → Backup speichern → „Backup mit Passwort verschlüsseln“ (mind. 8 Zeichen, „Passwort weg = Backup weg“); Wiederherstellen erkennt verschlüsselte Backups |
| **Trainertipps** | ein kurzer Tipp in der Plan-Vorschau, am Abschluss-Screen, beim Spiel-/Turnier-Start, nach dem Teilen eines Eltern-Links oder Updates, einmal nach der Einrichtung (Home) und vor dem ersten Training in Halle/Funcourt; 👍/👎, „Nicht mehr zeigen“; abschaltbar unter Mehr → Darstellung → „Trainertipps“ |
| **Nutzungskennzahlen** | nach dem ersten gespeicherten Training einmal gefragt (Standard aus); Mehr → Pilot → „Nutzungskennzahlen“ (Widerruf löscht die Daten am Server) |
| **Datenschutz & Impressum** | Mehr → Datenschutz, Einrichtung, Elternseite, Einladung; Vorlagen `datenschutz.html` / `impressum.html` |
| **Betreiber-Doku** | `docs/datenschutz/`: Verarbeitungsverzeichnis, TOM, Datenflüsse, Rollen und Verträge, Go-Live-Checkliste (alles Entwurf) |
| **Sicherheitstest** | `supabase-test.sql` im SQL-Editor: prüft, dass `anon` keine Tabelle direkt lesen/ändern kann |

## Prüfung und Freigabe (erledigt in 1.4.1)
1. **Übungen:** 38 Hallen- und Funcourt-Übungen freigegeben, 6 Dubletten entfernt. Ort-Zuordnung jetzt: 62 Übungen für Platz/Halle/Funcourt, 27 nur drinnen (Halle + Funcourt), 11 nur im Turnsaal (Langbank, Kasten, Matten, Wand), 8 nur am Platz. Abweichungen pro Spiel stellst du weiterhin im Start-Sheet ein (werden markiert).
2. **Trainertipps:** alle 38 freigegeben (Tabelle im Anhang).
3. **Regelwerte:** gegen die ÖFB-Fassung ab 1.7.2026 geprüft – kein Wert mehr „zu prüfen“.
4. **WFV:** keine WFV-eigenen Werte in der App (siehe oben); maßgeblich ist die Ausschreibung der eigenen Liga.
5. **Platzhalter** in `datenschutz.html` und `impressum.html`: Region, Pilot-Hosting und grundlegende Richtung eingetragen; offen sind nur Angaben, die ihr selbst machen müsst (`[VERANTWORTLICHER]`, `[KONTAKT]`, `[HOSTING]` der Supabase-Vertragspartei, `[BETREIBER]`, `[DATUM]`, Rechtsgrundlagen nach Prüfung).
6. **Go-Live-Checkliste** `docs/datenschutz/go-live-checkliste.md`: mit Recherche-Stand und Vorschlägen – die rechtliche Bestätigung steht aus.

## Qualitätssicherung (Stand 1.7)
- **683 automatisierte Prüfungen, alle bestanden:** Unit (reine Funktionen) 94 · SQL/RPC als anon 51 · A1 24 · A2 Live-Spiel 59 · A3–A6 49 · A7 Halle + Funcourt 47 · Trainerteam & Kompatibilität 20 · Regression & Layout 24 · A8 Datenschutz 49 · 8g–8i Sicherheit 33 · A9/A10 Tipps & Kennzahlen 44 · Stufe 2 (1.4) 42 · Handy-Profile (Emulation iPhone 13 und Pixel 7) 22 · 1.5 Schwerpunkte 40 · 1.6 Spracheingabe 25 · neu: 1.7 Mikrofon 60. Dazu `supabase-test.sql`: 94 Prüfungen, alle „ok“, und die Skizzenprüfung: 119 von 119 Übungen, 11 als Entwurf, nichts außerhalb, keine Überlappung.
- **Mikrofon (1.7)** mit nachgebauter Spracherkennung (gleiche Schnittstelle wie im Browser): vor der Einwilligung wird nichts gestartet; Einwilligungstext vollständig; „Lieber nicht“ startet nichts und fragt beim nächsten Mal wieder; „Einverstanden“ speichert Zeitpunkt und Textversion und startet sofort; Deutsch (Österreich), Zwischenergebnisse live; Satz → Vorschau → Training mit Termin; zweiter Satz wird angehängt, ohne neue Frage; Kennzahl nur mit Einwilligung; Text wird nicht gespeichert; Stoppen per Tippen, beim Schließen, beim Tippen ins Feld; alle Fehlermeldungen; Freigabe-Frage des Browsers (wartet bis 30 s, Zuhören zählt erst ab dem Start, höchstens 20 s – mit simulierter Uhr); Mikrofon im Browser gesperrt; Widerruf unter Mehr; „Alle Daten löschen“; Browser ohne Spracherkennung (wie 1.6); Anschluss für die Store-App (`KC_NATIVE_SPEECH`); echte Chromium-Spracherkennung ohne Dienst → Hinweis nach 6 s, kein Absturz; 360 px hell/dunkel; keine eigene Tonaufnahme im Code.
- **Spracheingabe:** rund 60 typische Trainer-Sätze in den Unit-Tests (Dauer in Worten und Zahlen, Zahlwörter, Orte und Größen, alle Schwerpunkte mit Ersatz je Altersstufe, Material dazu/weg/nur, Termin per Wochentag oder Datum, Uhrzeiten nicht als Dauer, „Abschlusstraining“ nicht als Torschuss). Im Browser: Einstieg, Vorschau, Plan mit Termin und Zusagen, „Nur übernehmen“ ins Formular, Hinweise, eingegebenes HTML wird nie ausgeführt, der Satz wird nicht gespeichert, keine Anfrage an andere Server, kein Zugriff aufs Mikrofon ohne Einwilligung, 360 px hell und dunkel.
- **Neue Schwerpunkte:** Anzahl und Namen je Altersstufe (7/9/9/9), Belastungshinweis, 360 px hell/dunkel mit 9 Schwerpunkten ohne Überlauf, Tippziele ≥ 44 px; 1.632 Pläne (alle Altersstufen × Schwerpunkte × Platz/Halle/Funcourt mit Größen × 45–90 Min. × wenig/viel Material) – immer vollständig, Zeitsumme korrekt, richtige Altersstufe und richtiger Ort, nie mehr als 2 Sprung-Übungen, jeder Schwerpunkt bringt mindestens eine passende Übung.
- **1.4.1 ↔ 1.5 im Trainerteam:** ein 1.4.1- und ein 1.5-Gerät im selben Team: Training und Plan mit neuen Übungen kommen an (auf 1.4.1 als „Übung nicht verfügbar“), Änderungen von 1.4.1 kommen zurück, Übungen, Ablauf und Kinder bleiben erhalten (Grenze siehe unten).
- **1.3 ↔ 1.4 im Trainerteam** (weiterhin geprüft): Änderungen in beide Richtungen, mehrere Abgleiche – keine Datenverluste.
- **Stufe-2-Tests:** „Offene erinnern“ nur für Kinder ohne Rückmeldung, Gruppentext ohne Namen; neue Absage für morgen als Hinweis auf Home; Saison-Einsatzzeiten = Summe der Einzelspiele; jede Übung hat eine Skizze, bei 360 px hell/dunkel ohne Überlappung (alle 119 einzeln geprüft).
- **Unit-Tests** (Node, ohne Browser): Regeln, Einsatzzeit, Wechselvorschlag, Zusage-Zählung, ICS-Abgleich, Heim/Gast-Erkennung, Hallen-/Funcourt-Filter, Kind-Löschung, Backup-Verschlüsselung, Kennzahlen-Aggregation, Migration, Erinnern, kurzfristige Absagen und Saison-Einsatzzeiten.
- **Generator-Stresstest Halle/Funcourt** (aus 1.4.1, weiterhin bestanden): über 10.000 Pläne – immer vollständig, nur Übungen für den Ort, keine zu große Übung, keine großen Tore drinnen.
- **ÖFB-Werte** gegen „Vorschriften für den Nachwuchsspielbetrieb, gültig ab 1.7.2026“ geprüft.
- **SQL** auf PostgreSQL 16 als `anon` getestet, zweimal hintereinander ausgeführt (idempotent) – seit 1.4.1 unverändert.
- **360 px hell/dunkel** ohne Überlauf, Tippziele ≥ 44 px, keine CSP-Verstöße, Netzwerk nur eigene Adresse + Supabase.
- Backup bleibt `v: 1`, `SCOPE_V` unverändert 1; keine neuen Daten auf dem Server.

## Bekannte Grenzen und Entscheidungen
- **Mikrofon in der App (1.7) – was es braucht:** Der Knopf nutzt den Spracherkennungsdienst des Browsers. Erkennung garantiert auf dem Gerät bieten Browser bisher nur am Computer (Chrome/Edge ab 139); Chrome auf Android und Safari auf dem iPhone schicken die Sprache an Google bzw. Apple ([Chromium: Intent to Ship On-device Web Speech API](https://groups.google.com/a/chromium.org/g/blink-dev/c/VNOok2dbmHM/m/cz7ZnL59AAAJ)) – deshalb die Einwilligung. Ohne Internet meldet der Knopf das und verweist aufs Tastatur-Mikrofon. Als App am Home-Bildschirm haben ältere iOS-Versionen die Spracherkennung gesperrt – dann erscheint der Hinweis zum Tastatur-Mikrofon. Browser ohne Erkennungsdienst (z. B. manche Chromium-Ableger) melden sich nicht – nach 6 Sekunden kommt ein Hinweis. Die Verfügbarkeitsabfrage der Browser-Spracherkennung hat im Test den Tab abstürzen lassen – KickCoach ruft sie nie auf. Bitte im Pilot auf je einem echten iPhone und Android-Handy testen (Schritt 5, Punkt 15).
- **Spracheingabe versteht Trainings-Sätze, keine Gespräche:** Ort, Dauer, Schwerpunkt, Kinderzahl, Material und Termin. Übungen tauschen, einzelne Kinder an- oder abmelden oder Zeiten einzelner Blöcke ändern geht nicht per Sprache.
- **Übergang 1.4.1 → 1.5 im Trainerteam: erst alle Handys aktualisieren.** Ein 1.4.1-Handy zeigt die neuen Übungen als „Übung nicht verfügbar“ und kennt Fitness und Plyometrie nicht. Ändert jemand auf dem alten Handy etwas, fällt der Schwerpunkt solcher Trainings auch bei den anderen auf „Spaß & Bewegung“ zurück – Übungen und Ablauf bleiben erhalten. Ein per Link geteiltes Training kommt auf einem 1.4.1-Handy ohne die neuen Übungen an. Ab 1.5 bleiben Schwerpunkte späterer Versionen beim Abgleich erhalten.
- **Neue Übungen sind Entwürfe** aus Fachliteratur und Verbandsmaterial, aber noch nicht im eigenen Training erprobt – deshalb „Neu“ bis zur Freigabe. Die Belastungsangaben sind Richtwerte für gesunde Kinder; bei Beschwerden gilt immer: aufhören.
- **Kein 1.2 mehr im Trainerteam:** Ort-, Hallen- und Funcourt-Einstellungen werden jetzt geteilt. Ein 1.2-Gerät würde sie beim Abgleich entfernen – vorher aktualisieren.
- **Trainertipps:** höchstens ein Tipp pro Moment; pro Moment höchstens ein neuer Tipp am Tag (damit es nicht nervt); derselbe Tipp frühestens nach 14 Tagen. Der Moment „Drinnen“ gilt bis zum ersten gespeicherten Training in Halle bzw. Funcourt.
- **Nutzungskennzahlen:** werden nur angeboten, wenn Online-Funktionen eingerichtet sind; gezählt wird erst ab der Einwilligung.
- **Rechtstexte und Betreiber-Doku** sind Entwürfe – vor Go-Live rechtlich prüfen.
- Update-Hinweis im Emulator mit iPhone- und Pixel-Profil bestanden; bitte im Pilot einmal echt prüfen: iPhone (installierte App) und Android.

## Go-Live – Reihenfolge

**Was ist was?**
- **KickCoach** = eine Webseite: `index.html`, `config.js`, `sw.js`, `manifest.webmanifest`, zwei Icons, Ordner `fonts/`, `datenschutz.html`, `impressum.html`. Alle Daten liegen auf dem Handy des Trainers.
- **Hosting** = Webspace für die App (z. B. GitHub Pages, kostenlos – oder ein EU-Hoster, siehe Checkliste).
- **Supabase** = Online-Postfach für Eltern-Zu-/Absagen, Trainerteam (verschlüsselt), Feedback und – nur mit Einwilligung – Nutzungskennzahlen. Ohne Supabase funktioniert alles andere trotzdem.

### Schritt 0 – Datenschutz klären (vor allem anderen)
1. `docs/datenschutz/go-live-checkliste.md` Teil A durchgehen (Hosting-Standort, Drittlandbezug, DSFA, Einwilligung Notfall-Info, Zuständigkeit im Verein, ab 1.7 Spracheingabe per Mikrofon).
2. `datenschutz.html` und `impressum.html` ausfüllen und **rechtlich prüfen lassen**; danach den Hinweis „Entwurf“ entfernen.
3. AVV Verein ↔ Betreiber vorbereiten (`rollen-und-vertraege.md`), Verarbeitungsverzeichnis und TOM ablegen.

### Schritt 1 – Supabase anlegen (10 Min.)
> **Erledigt am 17.12.2026:** Projekt `kickcoach-pilot` (ID `girxikszhbgkcvaaytwc`, Region eu-central-1) angelegt, `supabase-setup.sql` eingespielt, `supabase-test.sql` 94/94 ok, Probelauf als anon (Termin → Absage → Trainer liest, falscher Schlüssel abgewiesen) bestanden. Werte für `config.js`: `SYNC_URL: 'https://girxikszhbgkcvaaytwc.supabase.co'`, `SYNC_KEY: 'sb_publishable_EvWsi3x4S7whFnYB25wj-w_JoZx2x00'`. Offen: Zwei-Faktor-Anmeldung und DPA im Supabase-Konto.
1. supabase.com → **Start your project** → registrieren, **Zwei-Faktor-Anmeldung** aktivieren.
2. **New project**: Name `kickcoach-pilot`, Datenbank-Passwort generieren (notieren), Region **Central EU (Frankfurt)** → **Create new project**.
3. **DPA** (Data Processing Addendum) im Supabase-Konto abschließen.
4. **SQL Editor** → **New query** → kompletten Inhalt von `supabase-setup.sql` einfügen → **Run** → „Success. No rows returned“.
5. **Neue Query** → Inhalt von `supabase-test.sql` → **Run** → in der Tabelle muss **jede Zeile `ok = true`** zeigen (sortiert: Probleme stünden ganz oben).
6. **Connect** (oder Project Settings → API Keys): **Project URL** (`https://abcd1234.supabase.co`) und **Publishable key** (`sb_publishable_…`) kopieren. **Niemals** den „secret“- oder „service_role“-Key verwenden – die App lehnt ihn ab und zeigt eine Warnung.

### Schritt 2 – App hochladen (10 Min.)
**Hochladen:** `index.html`, `config.js`, `sw.js`, `manifest.webmanifest`, `icon-192.png`, `icon-512.png`, `datenschutz.html`, `impressum.html` und den Ordner `fonts`. **Nicht hochladen** (nur intern ablegen): Ordner `docs`, `supabase-setup.sql`, `supabase-test.sql` und diese Anleitung – siehe `07_GO_LIVE_TECHNIK.md` (privates Repository, EU-Hosting mit eigenen HTTP-Headern).
GitHub Pages (nur als Übergang): neues Repository `kickcoach` → „uploading an existing file“ → die oben genannten Dateien hineinziehen → Commit → **Settings → Pages** → Branch **main**, Ordner **/ (root)** → Save → nach 1–2 Min. unter `https://DEIN-NAME.github.io/kickcoach/`.
Anderer Webspace: die oben genannten Dateien in einen Ordner mit HTTPS hochladen – fertig.

### Schritt 3 – `config.js` eintragen (2 Min.)
```
SYNC_URL: 'https://abcd1234.supabase.co',
SYNC_KEY: 'sb_publishable_…',
PRIVACY_URL: ''
```
- **PRIVACY_URL** leer lassen, wenn ihr die mitgelieferte `datenschutz.html` verwendet. Habt ihr eine eigene Datenschutzseite (z. B. auf der Vereinsseite), hier deren vollständige Adresse eintragen – alle Datenschutz-Links in der App (Einrichtung, Mehr, Elternseite, Einladung) zeigen dann dorthin. Das Impressum bleibt `impressum.html`.
- `index.html` **nie** bearbeiten – die Sicherheitsrichtlinie würde die App blockieren („KickCoach konnte nicht starten“).

### Schritt 4 – Aufs Handy installieren
- **Android (Chrome):** Menü ⋮ → **App installieren**.
- **iPhone (Safari):** Teilen → **Zum Home-Bildschirm**; danach **in der installierten App** einrichten (getrennter Speicher).

### Schritt 5 – Einmal durchspielen (20 Min., zwei Handys)
1. **Eltern informieren:** Team → Eltern → **Info an Eltern senden**.
2. **Trainerteam:** Team → Trainerteam → **Co-Trainer einladen** → am zweiten Handy beitreten → am zweiten Handy Team bearbeiten → Funcourt-Größe ändern → kommt am ersten an.
3. **Eltern-Link:** Training → **Eltern-Link teilen** → am anderen Handy **Kommt nicht** → im Termin „… abgesagt“.
4. **Termin absagen** → Eltern-Link zeigt „Abgesagt“ → **Absage zurücknehmen**.
5. **Live-Spiel:** Spiel-Termin → **Spiel starten** (ÖFB-Werte der Altersklasse).
6. **Halle und Funcourt:** Training → Wo? **Halle** bzw. **Funcourt** → Größe → Plan mit Sicherheits-Check und Tipp „Drinnen“.
7. **Feedback** ohne und mit „Meinen Namen mitsenden“ → Supabase **Table Editor → kc_feedback**.
8. **Backup** mit Passwort speichern und auf dem zweiten Handy wiederherstellen (einmal mit falschem Passwort probieren).
9. **Nutzungskennzahlen:** nach dem ersten gespeicherten Training „Ja, ich helfe mit“ → **Table Editor → kc_metrics** zeigt eine Zeile → Mehr → Pilot → widerrufen → Zeile ist weg.
10. **Ab 1.4 – Offene erinnern:** Spiel-Termin → „Offene erinnern“ → Einzel-Link für ein Kind mit Elternkontakt antippen, Gruppen-Nachricht ansehen (keine Namen).
11. **Ab 1.4 – Absage-Hinweis:** am zweiten Handy für einen Termin von morgen „Kommt nicht“ → App am ersten Handy schließen und wieder öffnen → Home zeigt „1 neue Absage für morgen“.
12. **Ab 1.4 – Einsatzzeiten und Skizzen:** nach einem Live-Spiel Team → Spieler → „Einsatzzeiten“; im Training eine Übung öffnen → Skizze.
13. **Ab 1.5 – Neue Schwerpunkte:** Training → Neu → Schwerpunkt „Plyometrie“ (bei U9–U11 „Springen & Landen“) → Hinweis unter den Schwerpunkten lesen → Training erstellen → höchstens 2 Sprung-Übungen, Block „Athletik“, in der Übung der Abschnitt „Sicherheit & Belastung“.
14. **Ab 1.6 – Spracheingabe:** Training → Neu → „Per Sprache erstellen“ → ins Textfeld tippen → Mikrofon der Tastatur → „Morgen 60 Minuten Passen mit 12 Kindern“ → Liste mit ✓ prüfen → „Training erstellen“.
15. **Ab 1.7 – Mikrofon in der App (iPhone und Android):** „Per Sprache erstellen“ → grüner Mikrofon-Knopf → Einwilligung lesen → „Einverstanden – Mikrofon nutzen“ → Mikrofon im Browser erlauben → „Torschuss in der Halle, 75 Minuten“ sagen → Knopf wird wieder grün, Liste mit ✓ prüfen → nochmal tippen, „mit 12 Kindern“ ergänzen → „Training erstellen“. Danach Mehr → Datenschutz → „Spracheingabe per Mikrofon“ → widerrufen → beim nächsten Antippen fragt KickCoach wieder. Auf dem iPhone einmal in Safari und einmal als App am Home-Bildschirm probieren.

---

## Update-Anleitung
**Von 1.6 auf 1.7:**
1. Die App-Dateien (Liste in Schritt 2) hochladen und ersetzen **außer `config.js`** (deine Einträge bleiben) – auch `datenschutz.html` (neuer Abschnitt 3.6).
2. Supabase: SQL ist unverändert – `supabase-test.sql` kannst du zur Kontrolle erneut ausführen (alles `ok = true`).
3. Setzt dein Hosting Sicherheits-Header mit `Permissions-Policy`: `microphone=()` durch `microphone=(self)` ersetzen (GitHub Pages: nichts zu tun).
4. Die Handys zeigen „Neue Version verfügbar – Aktualisieren“ (nie während Live-Training/-Spiel). Am Datenformat ändert sich nichts (Backup `v: 1`, neues optionales Feld `settings.voiceMic`): 1.6- und 1.7-Handys arbeiten im Trainerteam ohne Einschränkung zusammen; den Mikrofon-Knopf gibt es nur auf 1.7. Die Einwilligung gilt pro Handy und wird nicht im Trainerteam geteilt.

**Von 1.5 auf 1.6:**
1. Die App-Dateien (Liste in Schritt 2) hochladen und ersetzen **außer `config.js`** (deine Einträge bleiben).
2. Supabase: SQL ist unverändert – `supabase-test.sql` kannst du zur Kontrolle erneut ausführen (alles `ok = true`).
3. Die Handys zeigen „Neue Version verfügbar – Aktualisieren“ (nie während Live-Training/-Spiel). Am Datenformat ändert sich nichts: 1.5- und 1.6-Handys arbeiten im Trainerteam ohne Einschränkung zusammen; die Spracheingabe gibt es nur auf 1.6. Eine Mikrofon-Freigabe ist nicht nötig.

**Von 1.4.1 auf 1.5:**
1. Alle Dateien hochladen und ersetzen **außer `config.js`** (deine Einträge bleiben).
2. Supabase: SQL ist unverändert – `supabase-test.sql` kannst du zur Kontrolle erneut ausführen (alles `ok = true`).
3. Die Handys zeigen „Neue Version verfügbar – Aktualisieren“ (nie während Live-Training/-Spiel). Im Trainerteam alle Handys aktualisieren, bevor ihr Trainings mit Fitness oder Plyometrie anlegt (siehe „Bekannte Grenzen“). Gespeicherte Trainings, Vorlagen und Backups bleiben unverändert; „Dribbling“ heißt jetzt „Technik & Dribbling“.

**Von 1.4 auf 1.4.1:**
1. Alle Dateien hochladen und ersetzen **außer `config.js`** (deine Einträge bleiben). Neu dabei: `docs/datenschutz/einwilligung-notfall-info.md`.
2. Supabase: SQL ist unverändert – `supabase-test.sql` kannst du zur Kontrolle erneut ausführen (alles `ok = true`).
3. Die Handys zeigen „Neue Version verfügbar – Aktualisieren“ (nie während Live-Training/-Spiel). Gespeicherte Vorlagen mit einer der 6 entfernten Übungen zeigen dort „Übung nicht verfügbar“ – einfach tauschen.

**Von 1.3 auf 1.4:**
1. Alle Dateien hochladen und ersetzen **außer `config.js`** (deine Einträge bleiben).
2. Supabase: `supabase-setup.sql` erneut **Run** (für 1.4 unverändert – schadet nicht) und `supabase-test.sql` → alles `ok = true`.
3. Die Handys zeigen „Neue Version verfügbar – Aktualisieren“ (nie während Live-Training/-Spiel). 1.3- und 1.4-Geräte können im Übergang gemeinsam im Trainerteam arbeiten – nichts geht verloren; Erinnern, Absage-Hinweis, Einsatzzeiten und Skizzen gibt es nur auf 1.4.

**Vom ersten 1.3-Paket (8.12.2026) auf 1.3/1.4:**
1. Alle Dateien hochladen und ersetzen **außer `config.js`** (deine Einträge bleiben). Neu dabei: `supabase-test.sql` und Ordner `docs/`.
2. Supabase **SQL Editor**: `supabase-setup.sql` erneut **Run** (gefahrlos wiederholbar; ergänzt Härtung, `kc_metrics`, `kc_submit_metrics`, `kc_delete_metrics`). Danach `supabase-test.sql` → alles `ok = true`.
3. Die Handys übernehmen das Update beim nächsten Öffnen (meist still, sonst „Neue Version verfügbar – Aktualisieren“). Laufende Trainings und Spiele laufen weiter.

**Von 1.2 auf 1.3:** wie oben, zusätzlich: hattest du in 1.2 die Keys in `index.html` eingetragen, jetzt einmal in `config.js` eintragen.

**Übergang 1.2 → 1.3 im Trainerteam:** Es gibt keine 1.2-Handys mehr – alle nutzen 1.3. Sollte doch noch eines auftauchen: **zuerst aktualisieren, dann abgleichen.** 1.2 kennt Ort-, Hallen- und Funcourt-Einstellungen nicht und würde sie im Trainerteam entfernen; außerdem zeigt 1.2 abgesagte Termine als normale Termine und Hallen-Übungen als „nicht verfügbar“.

**Spätere Updates:** alle Dateien hochladen außer `config.js`, beide SQL-Dateien erneut ausführen.

## Supabase im Alltag
- Kostenloser Plan reicht für den Pilot (500 MB). Die Datenbank-Funktionen begrenzen Größe und Menge (siehe `docs/datenschutz/tom.md`).
- 7 Tage ungenutzt → Supabase pausiert das Projekt → im Dashboard **Restore project**.
- **Table Editor → kc_feedback:** Feedback und Fehlermeldungen (Art `fehler`); Namen nur, wenn der Trainer den Schalter eingeschaltet hat. Löschung nach 12 Monaten.
- **Table Editor → kc_metrics:** eine Zeile pro Installation und Kalenderwoche (`week` z. B. `2026-W51`), Spalte `data` mit den Wochenwerten. Auswerten z. B. mit SQL:
  `select week, count(*) installationen, sum((data->>'done_p')::int + (data->>'done_h')::int + (data->>'done_f')::int) trainings from kc_metrics group by week order by week;`
  Löschung nach 12 Monaten, beim Widerruf sofort.
- Nur Supabase-Adressen `https://….supabase.co` funktionieren (Sicherheitsrichtlinie).

## Wenn etwas hakt
- **„KickCoach konnte nicht starten“:** wurde `index.html` bearbeitet? Original erneut hochladen.
- **„Test fehlgeschlagen“:** SQL ausgeführt? URL mit `https://` und `.supabase.co`? Publishable Key (nicht secret)?
- **Warnung „In config.js steht ein geheimer Schlüssel“:** sofort durch den Publishable Key ersetzen; den geheimen Schlüssel in Supabase neu erzeugen (er war öffentlich lesbar).
- **„Could not find the function …“:** 1 Minute warten oder SQL erneut ausführen.
- **„Zu viele Anfragen – bitte später erneut versuchen“:** Schutz vor Massenanfragen; nach einer Stunde geht es wieder.
- **Co-Trainer sieht nichts Neues:** beide online? Team → Trainerteam → **Jetzt**.
- **iPhone: nach Installation alles leer:** getrennte Speicher → in der App einrichten oder Backup wiederherstellen.
- **Backup: „Falsches Passwort – oder die Datei ist beschädigt“:** Groß-/Kleinschreibung prüfen; ohne Passwort ist ein verschlüsseltes Backup nicht wiederherstellbar.

## Datenschutz (kurz)
- Alle Daten liegen auf dem Handy des Trainers. Pflicht ist nur der Vorname eines Kindes.
- Eltern-Links: Termin + Vorname/Initiale, 14 Tage nach dem Termin gelöscht; Eltern können ihre Antwort löschen.
- Trainerteam: Ende-zu-Ende-verschlüsselt; gelöscht beim Auflösen oder 180 Tage nach der letzten Änderung.
- Eltern-Kontakte, Notizen, Entwicklungsfelder und die Notfall-Info verlassen nie das Handy.
- Feedback ohne Namen (Schalter), Nutzungskennzahlen nur mit Einwilligung (pseudonym, 12 Monate, Widerruf löscht sofort), Tipps nur lokal.
- Ab 1.6: Die Spracheingabe wertet den Satz nur auf dem Handy aus und speichert ihn nicht.
- Ab 1.7: Mikrofon-Knopf nur mit Einwilligung (beim ersten Antippen gefragt, Widerruf unter Mehr → Datenschutz). Solange das Mikrofon an ist, schickt der Browser die Sprache an seinen Erkennungsdienst (Google, Apple oder Microsoft); KickCoach bekommt nur Text und speichert weder Ton noch Text.
- Ab 1.4: Einsatzzeiten über die Saison nur für das Trainerteam, nie in Eltern-Texten; „Offene erinnern“ verschickst du selbst per WhatsApp (Gruppentext ohne Namen); kurzfristige Absagen nur in der App, kein Web-Push.
- Keine Werbung, keine Tracker, keine Schriften oder Skripte von fremden Servern.

## Backup
Mehr → **Backup speichern** → am besten **mit Passwort verschlüsseln** → „Teilen“ (Google Drive oder Mail an dich selbst). Die App erinnert nach 3 Wochen. Das Backup enthält **alle** Daten – auch Kinderdaten, Notfall-Infos und die Schlüssel deines Trainerteams. **Passwort weg = Backup weg.**

---

## Anhang A – Trainertipps (alle freigegeben)
| ID | Moment | Altersklassen | Ort | Status | Titel | Quelle |
|---|---|---|---|---|---|---|
| `vt_spass` | Vor dem Training | U6–U12 | – | freigegeben | Spielen bedeutet Spaß | ÖFB Anhang 1: Leitsätze zum Kinderfußball |
| `vt_grundsatz` | Vor dem Training | U6–U12 | – | freigegeben | Ausbilden statt Ergebnis | ÖFB Anhang 2: Oberster Grundsatz |
| `vt_vielseitig` | Vor dem Training | U6–U12 | – | freigegeben | Abwechslungsreich und vielseitig | ÖFB Anhang 1: Leitsätze zum Kinderfußball |
| `vt_weniger_matches` | Vor dem Training | U6–U12 | – | freigegeben | Mehr Übungen – weniger Matches | ÖFB Anhang 1: Leitsätze zum Kinderfußball |
| `vt_spezialisierung` | Vor dem Training | U6–U12 | – | freigegeben | Nicht zu früh festlegen | ÖFB Anhang 3: Zielsetzungen |
| `vt_aufbau` | Vor dem Training | alle | – | freigegeben | Aufbau vorbereiten | KickCoach-Praxistipp |
| `vt_kaelte` | Vor dem Training | U6–U12 | Platz | freigegeben | Kälte und nasser Boden | ÖFB § 22 (4) |
| `vt_ziel` | Vor dem Training | U13–U18 | – | freigegeben | Ein Ziel pro Training | KickCoach-Praxistipp |
| `vt_wettkampf` | Vor dem Training | U13–U18 | – | freigegeben | Wettkampf einbauen | KickCoach-Praxistipp |
| `nt_gewinnen` | Nach dem Training | U6–U12 | – | freigegeben | Gewinnen und Verlieren | ÖFB Anhang 1: Leitsätze zum Kinderfußball |
| `nt_einsatz` | Nach dem Training | U6–U12 | – | freigegeben | Alle gleich viel dabei | ÖFB Anhang 1: Leitsätze zum Kinderfußball |
| `nt_gluecklich` | Nach dem Training | U6–U12 | – | freigegeben | Beglückender Fußball | ÖFB Anhang 1: Leitsätze zum Kinderfußball |
| `nt_notiz` | Nach dem Training | alle | – | freigegeben | Zwei Sätze notieren | KickCoach-Praxistipp |
| `nt_lob` | Nach dem Training | alle | – | freigegeben | Ein ehrliches Lob | KickCoach-Praxistipp |
| `nt_mitreden` | Nach dem Training | U13–U18 | – | freigegeben | Spieler mitreden lassen | KickCoach-Praxistipp |
| `vs_kinder` | Vor dem Spiel | U6–U12 | – | freigegeben | Die Spiele gehören den Kindern | ÖFB Anhang 1: Leitsätze zum Kinderfußball |
| `vs_ohne_sr` | Vor dem Spiel | U6, U7, U8, U9, U10 | – | freigegeben | Ohne Schiedsrichter | ÖFB § 24 (1) |
| `vs_respekt` | Vor dem Spiel | U6–U12 | – | freigegeben | Respekt vor Gegner und Schiri | ÖFB Anhang 1 und § 2 |
| `vs_tabellen` | Vor dem Spiel | U6–U12 | – | freigegeben | Keine Tabellen | ÖFB § 22 (6) und Anhang 2 |
| `vs_rotation` | Vor dem Spiel | U6, U7, U8 | – | freigegeben | Wechsel alle 2 Minuten | ÖFB § 25 (3) und (4) |
| `vs_einsatzzeit` | Vor dem Spiel | U9, U10, U11, U12 | – | freigegeben | Einsatzzeit für alle | ÖFB § 25 (1) und (2) |
| `vs_ein_spiel` | Vor dem Spiel | alle | – | freigegeben | Ein Spiel pro Tag | ÖFB § 7 (1) |
| `vs_aufgabe` | Vor dem Spiel | U13–U18 | – | freigegeben | Aufgabe statt Druck | KickCoach-Praxistipp |
| `ek_ausruestung` | Eltern | U6–U12 | – | freigegeben | Kindgerechte Ausrüstung | ÖFB Anhang 1 und § 31 |
| `ek_schuhe` | Eltern | U6–U12 | – | freigegeben | Die richtigen Schuhe | ÖFB § 32 |
| `ek_klar` | Eltern | alle | – | freigegeben | Klare Infos sparen Nachrichten | KickCoach-Praxistipp |
| `ek_frist` | Eltern | alle | – | freigegeben | Rückmeldung bis … | KickCoach-Praxistipp |
| `ek_seitenlinie` | Eltern | U6–U12 | – | freigegeben | Eltern an der Seitenlinie | KickCoach-Praxistipp |
| `ss_freude` | Saisonstart | U6–U12 | – | freigegeben | Spielerisch und freudvoll | ÖFB Anhang 3: Zielsetzungen |
| `ss_spieldrang` | Saisonstart | U6–U12 | – | freigegeben | Spieldrang nicht bremsen | ÖFB Anhang 3: Zielsetzungen |
| `ss_eltern` | Saisonstart | alle | – | freigegeben | Eltern früh einbinden | KickCoach-Praxistipp |
| `ss_ziele` | Saisonstart | U13–U18 | – | freigegeben | Gemeinsame Saisonziele | KickCoach-Praxistipp |
| `ha_check` | Drinnen | alle | drinnen | freigegeben | Erst die Halle prüfen | ÖFB § 30 (sinngemäß) |
| `ha_wand` | Drinnen | alle | Halle | freigegeben | Abstand zu den Wänden | KickCoach-Praxistipp |
| `ha_ball` | Drinnen | alle | Halle | freigegeben | Ball mit weniger Luft | KickCoach-Praxistipp |
| `ha_bande` | Drinnen | alle | Funcourt | freigegeben | Die Bande spielt mit | KickCoach-Praxistipp |
| `ha_schuhe` | Drinnen | alle | Funcourt | freigegeben | Schuhe für Kunstrasen | KickCoach-Praxistipp |
| `ha_trinken` | Drinnen | alle | drinnen | freigegeben | Trinken nicht vergessen | KickCoach-Praxistipp |

Quelle „ÖFB …“ = ÖFB-Vorschriften für den Nachwuchsspielbetrieb, gültig ab 1.7.2026 (alle zitierten Absätze unverändert gegenüber 2024). Seit 1.4.1 sind alle 38 Tipps freigegeben; neue Tipps kommen künftig wieder als „Entwurf“ dazu.

## Anhang B – SQL-Schritte (Reihenfolge)
1. `supabase-setup.sql` – komplett, **Run** (idempotent; Basis 1.2 + Ergänzungen 1.3 inkl. Härtung und `kc_metrics`).
2. `supabase-test.sql` – **Run**, jede Zeile `ok = true`.
3. Nach jedem Update beide erneut.
