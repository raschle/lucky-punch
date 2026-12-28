# Glückstreffer · Lucky Punch

[Spielanleitung](README.md) · [Preise und Effekte / Prices and effects](docs/prizes.md) · [Balance-Tests](docs/balancing.md)

## Noch nicht veröffentlicht / Unreleased

- Zusätzliche Treffer haben einen kräftigen, unterbrochenen orangefarbenen Ring mit dunklem Rand. Das Hauptziel behält seine goldene Markierung und die vier Ecken.
- Extra hits now have a thicker, segmented orange ring with a dark outline. The main target keeps its gold highlight and corner brackets.

- Jede Schwarzmarktkarte zeigt direkt unter dem Namen, wie lange das Angebot gilt. Beim verfluchten Los gilt das ×4 nur in der ersten der drei Runden.
- Each Black Market card shows its duration below the title. The Cursed Ticket’s ×4 applies only in the first of its three rounds.

- **Einstellungen → Alles zurücksetzen** löscht nach Bestätigung den laufenden Spielstand, Rekorde, Freischaltungen, Talente und Bonusmarken und stellt die Standardeinstellungen wieder her. Danach beginnt das Spiel mit der Einführung und nur dem Handlocher.
- **Settings → Reset everything** clears your run, records, unlocks, skills and bonus stubs after confirmation. Settings return to their defaults and the welcome screen opens with only the Standard punch available.

- Die Locherwahl zeigt drei Lose nebeneinander. Für jede Lochung markiert ein Raster das Ziel und die zusätzlichen Treffer. Auch gesperrte Locher zeigen ihre Drehungen und Lochungen. Der Hinweis zum Sternlocher passt sich an, sobald der Bürolocher frei ist.
- The tool selection screen shows three tickets side by side. Each punch has its own hit diagram. Locked tools show their punch and turn counts, and the Star Punch hint updates once the Office Punch is unlocked.

- Beim Drücken auf „Lochen“ oder Enter stanzt der Locher sofort durch alle drei Lose. Der Stanzton, der federnde Knopf und die herausfliegenden Papierstücke begleiten den Treffer. Erst danach folgen Würfel und Auszahlung. Eine laufende Drehung lässt sich mit der Lochung direkt abschließen.
- Pressing Punch or Enter immediately cuts through all three tickets. The punch sound, button rebound and paper cutouts accompany the hit. Dice and payout follow. Punching during a turn immediately completes it and uses the rotated layout.

## 2026-12-28 · v1.1.0 · Locher, Schwarzmarkt und Bosse / Punches, Black Market and bosses

### Deutsch

- **Locher freischalten** – Der Handlocher ist von Anfang an verfügbar. Triff mit einer Lochung dein Ziel und das Feld direkt rechts daneben, um den Bürolocher freizuschalten. Triff danach mit einer weiteren Lochung mindestens fünf verschiedene Positionen für den Sternlocher. Beide können in derselben Runde, aber nur mit getrennten Lochungen freigeschaltet werden. Frühes Kassieren im Training reicht nicht mehr aus. Bereits freigeschaltete Locher bleiben erhalten.
- **Locherwahl** – Eine Meldung erklärt, wodurch du den Locher freigeschaltet hast und wann du ihn wählen kannst. Die Bedingungen bleiben in der Auswahl sichtbar. Die Texte erklären, welche Felder die erste und die zweite Lochung treffen. Die Anzahl der Lochungen und Drehungen steht neben dem jeweiligen Locher.
- **Schwarzmarkt** – Alle fünf Angebote kennzeichnen den Vorteil grün mit Plus und den Nachteil schwarz mit Minus. Die Karten erklären die Dauer. Beim Doppelten Spiel hast du diese Runde eine Drehung weniger. Drehst du zwischen der ersten und zweiten Lochung ein Los, zahlt die zweite Lochung doppelt. Erreichst du damit erstmals das Ziel, erhältst du zwei Bonusmünzen.
- **Zeitmaschine** – Du kannst in dieser Runde eine Lochung zurücknehmen, auch die letzte. Der Hinweis nennt jetzt den korrekten Preis von zwei Münzen. Der Preis bleibt auch bei Nichtbenutzung bezahlt. Die Taste zum Behalten der Lochung ist als `[Enter]` lesbar.
- **Krone und Bank** – Ein goldenes Abzeichen zeigt den aktiven Kronenfaktor bis zum Rundenende. Beim Bankboss markieren ½-Symbole die vier Ecken auf allen drei Losen. Talenthinweise stehen dort rechts oben. Die Gewinnberechnung bleibt unverändert.
- **Boss-Siege** – Nach der Auszahlung erscheint bei allen vier Bossen eine Siegesanimation mit Schauplatz, Feuerwerk, Bossnamen und Stempelton. Klick, Enter, Leertaste oder Esc überspringen sie. Bei ausgeschalteten Animationen entfällt sie.
- **Version und Builds** – Hauptmenü und Hilfe zeigen die Versionsnummer aus `project.godot`. Die Release-Builds für Linux, Windows und Web sowie das Website-ZIP wurden neu erstellt. Die Godot-Tests prüfen die Freischaltreihenfolge, das Training und die Siegesanimationen.

### English

- **Punch unlocks** – Start with the Standard punch. Hit your target and its immediate right neighbor in one punch to unlock the Office Punch. Hit at least five distinct positions in a later punch to unlock the Star Punch. Both can unlock in the same round, but each requires a separate punch. Cashing out early in practice no longer unlocks a tool. Existing unlocks carry over.
- **Tool selection** – A message explains what earned each unlock and when the tool becomes available. The selection screen keeps the requirements visible, explains the first and second punches separately and lists punches and turns beside each tool.
- **Black Market** – All five deals show a green plus for the benefit and a black minus for the drawback, with details on duration. Double Stakes costs one turn this round. Rotate a ticket between punches one and two to double the second payout. Reach the target for the first time on that punch to earn two extra coins.
- **Time Machine** – Undo one punch this round, including the last. The prompt now shows the correct two-coin cost, paid even if you never rewind. The Keep punch button displays `[Enter]` correctly.
- **Crowns and the House** – A gold badge shows the active crown multiplier until the round ends. All three tickets show ½ markers on their four corners during the House fight. Skill markers move to the upper right on those spots. Payout calculations are unchanged.
- **Boss victories** – After payout, each boss gets a victory animation with the venue, fireworks, boss name and stamp sound. Click or press Enter, Space or Esc to skip it. Turning animations off skips it automatically.
- **Version and builds** – The main menu and help screen display the version from `project.godot`. Rebuilt the Linux, Windows and Web releases and the website ZIP. Godot tests cover unlock order, practice and boss victories.

## 2026-12-27 · Sonderlose und Stufen / Special tickets and difficulty

- [Silberlos, Goldlos und Fluchlos](docs/sonderlose.png) erscheinen vor Bossen auf freien Plätzen und gelegentlich im Kiosk. Behalten, Kopieren und der zweite Platz durch Durchschlag berücksichtigen diese Lose. Silber und Gold wirken höchstens einmal pro Runde.
- [Schwer und Profi](docs/stufen.png) werden durch Siege auf der vorherigen Stufe freigeschaltet. Bestehende Siege zählen. Ziele, Kioskvorschau, Münzen, Bossmarken, Fortsetzen und Neustart berücksichtigen die aktive Stufe.
- [Vergleich über 864 Runden](docs/balancing.md) und Tests mit separaten Spielständen. Linux-, Windows- und Webversion sowie Website-ZIP neu gebaut.
- English · Three rare ticket types, two unlockable difficulties, level-specific goals and rewards. [Rules and unlocks](README.md#difficulty-and-special-tickets).

## 2026-12-27 · Gewinne, Extras und Bosse / Payouts, upgrades and bosses

- [Gewinnanimation](docs/gewinn.gif) mit fliegenden Geldbeträgen, einzelnen Multiplikatoren, mechanischer Zählanzeige und kurzen Geräuschen. Jeder Schritt folgt dem gebuchten Bon. Klick, Leertaste oder Eingabe überspringen die Animation.
- Extras leuchten passend zur Rechnung auf. Die Anzeige nennt den jeweiligen Betrag oder Multiplikator. Kehrbesen und Versicherung erscheinen beim Lochen. Diese Hinweise sind temporär und ändern weder den Spielstand noch die Auszahlung.
- [Vier Bossauftritte](docs/bosse.webp) zeigen die blockierten Drehungen, die abgerundete Steuer, die Drehung des rechten Loses und die halbierten Ecken. Der Startknopf bleibt an seiner Position. Bei deaktivierten Animationen erscheint sofort das fertige Beispiel.
- Tests vergleichen Bons mit und ohne Animationsdaten und prüfen die deutsche und englische Ansicht, Talente, kombinierte Extras, Überspringen und deaktivierte Animationen.
- English · Cash and multipliers now travel to the calculation. Upgrades light up at their step. Each boss has a short animated rule demonstration and a static version. Click, Space or Enter skips the payout.

## 2026-12-27 · Talente und Effekte / Skills and effects

- Alle [40 Talente](docs/prizes.md) und [25 Kiosk-Extras](docs/extras.md) mit den Spielregeln abgeglichen. Die Texte erläutern Auslöser, Kosten, Dauer und Kombinationen. Kleingedrucktes zeigt ein Rechenbeispiel, Schadensersatz nennt die benötigte Rote Tinte.
- Die Talente zeigen bei gesperrten Aktionen den konkreten Grund. Hinweise auf den Losen berücksichtigen unter anderem Spickzettel, Rote Tinte und Hofstaat. Preise, Belohnungen und Balance bleiben gleich.
- Kleinere Symbole auf Kiosk-Karten schaffen Platz für vier Textzeilen. Automatische Prüfungen für deutsche und englische Texte sowie fehlende Ressourcen und ungültige Felder.
- English · Reviewed all 40 skills and 25 shop extras against the rules. Updated ticket hints, explained blocked actions and added examples to the bilingual guides. No price or gameplay changes.

## 2026-12-27 · Spickzettel / Sneak Peek

- Die Beschreibung zeigt mit ×[3] statt ×[1–4], woran man den ersten aufgedeckten Würfel vor der ersten Lochung jeder Runde erkennt. Die Spielregeln bleiben gleich.
- The description now illustrates how the preview reveals the first die on the opening punch of each round.

## 2026-12-27 · Prämienwand / Prize Wall

- Die [Prämienwand](docs/praemienwand.png) nutzt die Breite der Spielfläche. Kleinere Abzeichen, mehr Abstand und kräftigere Linien halten die Gabelungen frei. Gold zeigt den gewählten Weg, Türkis weitere freigeschaltete Verbindungen.
- Vor der ersten Wahl leuchten beide Alternativen zum Abzeichen. Bei zwei gekauften Alternativen folgt die Markierung dem aktiven Talent. Kosten und Freischaltregeln bleiben gleich.
- Die Gesamtansicht startet bei 100 %. Beim Zoomen über + und − bleibt die Auswahl sichtbar. Die Bildschirmtests prüfen alle 40 Talente, Beschriftungen und Zoom bis 180 %.
- English · The [Prize Wall](docs/prize-wall.png) has wider forks and clearer paths. Gold highlights the selected route. Either gold branch unlocks the badge. Zoom buttons keep the selection in view.

## 2026-12-27 · Schwarzmarkt neu abgestimmt / Black Market balance

- Doppeltes Spiel kostet eine Drehung. Nur eine Drehung direkt vor der zweiten Lochung aktiviert ×2. Wer das Ziel damit erstmals erreicht, bekommt 2 Münzen extra. Hinweise und Vorschau zeigen den aktuellen Stand.
- Blindflug zahlt 3 Münzen. Falschgeld erhöht Geldfelder um $8 und fügt zwei Nieten hinzu. Die Zeitmaschine kostet 2 Münzen.
- Das verfluchte Los ersetzt ein Geldfeld durch ×4 und zahlt nach drei gewonnenen Runden 2 Münzen. Falschgeld und Fluch werden auf sichere Sofortsiege ohne Drehung geprüft.
- Offene Angebote aus alten Spielständen werden neu berechnet. Bereits bezahlte Preise und gedruckte Werte bleiben erhalten.
- [Simulation über drei Runden](docs/balancing.md) mit und ohne Extras. Linux, Windows, Web und Website-ZIP neu gebaut.
- English · Double Stakes now rewards rotating before punch two. Reduced the blind payout, cash boost and rewind price. The ×4 curse rewards three consecutive clears. [Updated rules](README.md#black-market).

## 2026-12-27 · Schwarzmarkt / Black Market

- Optionaler Schwarzmarkt nach dem Kiosk vor Runde 5, 9 und 13. Fünf mögliche Geschäfte, bis zu drei Angebote, eigener Musikloop „Hinterhof“ und Neonanimation.
- Angebote und offene Zeitmaschinen-Entscheidungen bleiben beim Laden erhalten. Blindflug verdeckt auch die Losfarbe. Doppeltes Spiel und Verfluchtes Los entfallen bei einem garantierten Sofortsieg ohne Drehung.
- [Balancevergleich](docs/balancing.md) mit 180 Auslagen. Linux, Windows, Web und Website-ZIP neu gebaut. Beide Sprachen im eingebetteten Spielfenster geprüft.
- English · Optional Black Market before rounds 5, 9 and 13. Five deals, a new music loop and saved rewind decisions. [Rules and costs](README.md#black-market).

## 2026-12-27 · Kiosk

- Der erste Schauplatz heißt jetzt auf Deutsch und Englisch „Kiosk“.

## 2026-12-27 · Schauplätze, Bossauftritte und Rekorde

- Vier illustrierte Kulissen mit Kiosken, Zapfsäulen, Riesenrädern und Casino-Leuchtschildern. [Alle Bosskarten ansehen](docs/bosse.webp).
- Drei neue instrumentale Musikschleifen mit je 40 Sekunden Spielzeit. Nachtfahrt läuft an der Tankstelle, Riesenrad auf dem Jahrmarkt und Samtnacht im Casino. Die Losparade bleibt am Straßenkiosk.
- Vor den Runden 4, 8, 12 und 16 erklären animierte Karten die Sonderregel und zeigen das Ziel. Die Karte wartet auf Bestätigung. Die Einstellung für Animationen und der Spielstand werden berücksichtigt.
- Zwölf lokale [Statistiken](docs/rekorde.png) im Menü und auf der Abrechnung. Ein neuer Bonrekord wird am Spielende hervorgehoben. Die Übung und frühere abgeschlossene Partien zählen nicht.
- Getestet wurden alle 16 Runden, das Laden vor und nach dem Bossstart, die Zählung abgebrochener Durchläufe, Musikwechsel und beide Sprachen im Webfenster. Der Kiosk-Grafiktest verwendet die aktuellen Rundenziele.
- **English** · Four illustrated venues, three new 40-second tracks, animated boss rule cards and 12 local campaign statistics. Records are saved with the run. Past completed runs and practice are excluded.

## 2026-12-27 · Kampagne, Balance und Animationen

- Neue Kampagnen dauern 16 Runden. Alte Spielstände behalten das Finale in Runde 8. Ein vollständiger neuer Durchlauf bringt 24 Marken. Die Prämienpreise sind unverändert.
- [Jahrmarkt](docs/jahrmarkt.png) mit Wirbel-Los und Karussell, [Casino](docs/casino.png) mit Poker-Los und Bank. Vorschau, Kiosk, Abrechnung, Bossmusik und Talente berücksichtigen die neuen Schauplätze.
- Büro- und Sternlocher treffen ab der zweiten Lochung zusätzliche Felder. Der Goldstempel verdoppelt das erste Gewinnfeld. Alles auf eins lässt die Lochungen erhalten und verdreifacht das Zielfeld der letzten Lochung.
- Neue Rundenziele. Bei schwierigen Austeilungen prüft die Korrektur den tatsächlichen Ertrag des Geldfelds, damit eine Niete nicht durch Nebentreffer verdeckt wird.
- [Lochung und Auszahlung](docs/gewinn.gif) mit Metallrand, herausfliegenden Papierscheiben, synchronisiertem Geräusch und verzögertem Konfetti. Die [Karusselldrehung](docs/karussell.gif) folgt auf die Lochung. Animationen bleiben überspringbar.
- [600 Simulationen](docs/balancing.md), Tests der neuen Regeln, Layoutprüfung auf Deutsch und Englisch. Linux, Windows, Web und Website-ZIP neu erstellt.
- **English** · New runs have 16 rounds, four bosses, two new local tickets and a 24-stub payout. Office and Star Punch gain extra hits starting on punch two. Golden Stamp and One Punch now apply to individual spots. Refined impact, payout and automatic rotation animations.

## 2026-12-27 · [Website](docs/website.png)

- „Jetzt spielen“ ist ein Dialogbutton ohne Linkziel. Nur „In neuem Tab öffnen“ enthält den externen Spielstart. Website und ZIP neu gebaut. Der Klicktest in Chromium bestätigte in beiden Sprachen genau einen Tab.
- **English** · Play now opens the embedded game with a button. Only the separate toolbar link launches a new tab.

- [Spielfenster](docs/spielfenster.png) · „Jetzt spielen“ öffnet das vollständige Spiel über der abgedunkelten Seite. Die Leiste bietet Vollbild, neuen Tab und Schließen. Beim Tabwechsel lädt das Spiel neu. Die Seitenmusik pausiert während des Spiels.
- **English** · Play now opens the game in an overlay with fullscreen, new tab and close controls. Opening a new tab reloads the game.
- Zweisprachige Startseite mit einer spielbaren Proberunde, drei vergrößerbaren Spielszenen, optionaler Musik und Copyright samt Kontaktadresse.
- Die Demo bietet drei Lochungen, zwei Drehungen und ein Ziel von $75. Sie verwendet feste Lose und verändert keinen Spielstand. Der vollständige Web-Build lädt erst beim Spielstart und übernimmt die Sprachwahl.
- In Chromium wurden Layouts von 320 bis 1440 Pixeln Breite, eine Runde mit $86 Gewinn, das Mitdrehen der Löcher, Neustart, Galerie, Musik und der englische Spielstart geprüft.
- **English** · Added a bilingual retro showcase with a standalone punch demo, music, screenshots, creator credit and a link to the full game in the selected language.

## 2026-12-27 · Prämienwand

### Neu

- Die Prämienwand ist über das Hauptmenü und nach dem Durchlauf erreichbar. Acht Zweige enthalten 40 dauerhafte Freischaltungen. Die Detailansicht zeigt Wirkung, Voraussetzungen und fehlende Marken vor dem Kauf.
- Jede geschaffte Runde bringt eine Marke, jeder besiegte Boss zwei weitere. Die erste Niederlage bringt einmalig eine Trostmarke. Die Übung vergibt keine Marken.
- Pro Zweig ist eine von zwei Alternativen aktiv. Zwei Abzeichen können gleichzeitig getragen werden. Der Wechsel ist kostenlos und gilt beim nächsten Kampagnenstart.
- Die Taste T öffnet die Talente. Dazu gehören das erneute Würfeln, das Reparieren und das Überdrucken einer Niete. Durchschlag erlaubt das Behalten eines zweiten Loses für eine Münze.
- Die Abrechnung zeigt die verdienten Marken. Deutsch und Englisch sind für alle neuen Ansichten und Effekte verfügbar.

### Balance

- Die acht Wege zum ersten Abzeichen kosten je nach Wirkung 10 bis 13 Marken. Ein Sieg bringt 12. Für die letzte Stufe reicht eine der beiden Alternativen.
- Breitkopf und Echo greifen bei verschiedenen Lochungen. Die Stahlfeder gibt nur in Runde 3 und 7 eine Drehung. Frühkassierer zahlt höchstens zweimal pro Kampagne.
- Sicherer Wurf und Rückenwind verändern nur den ersten Würfel je Runde. Ohne weitere Effekte haben beide denselben Erwartungswert bei unterschiedlichem Risiko.
- Falls das Austeilen wiederholt keine sichere Lösung ergibt, passt das Spiel einen einzelnen Geldbetrag an. Zuvor konnten mehrere Felder jeweils das gesamte Ziel abdecken.

### Spielstände und Builds

- Profil, Marken und Durchlauf werden zusammen in `user://progress.json` gespeichert. Vorhandene Durchläufe aus `run.json` lassen sich übernehmen. Laden vergibt bereits verbuchte Marken kein zweites Mal.
- Der Exportfilter enthält jetzt die Grafik der Prämienwand. Linux, Windows und Web wurden neu exportiert. Der Linux-Build wurde ohne Grafik gestartet.
- Neue Tests prüfen alle 40 Käufe, Wechsel, Laden, Kampagnen mit Abzeichen und die Bedienung der Wand. 600 simulierte Durchläufe vergleichen fünf Ausstattungen mit und ohne Drehungen.

### English

The Prize Wall adds 40 permanent unlocks across eight branches. A win pays 12 stubs and the first badge costs 10–13. Equip one fork per branch and up to two badges for your next run. Press T for active abilities. Profile and run now save together. The export includes the wall artwork. Linux passed a headless launch check. Windows and Web were exported only.

## Bisheriger Prototyp · Rückblick

Dieser Abschnitt fasst den vor Beginn des Protokolls vorhandenen Stand zusammen. Einzelne frühere Änderungen sind zeitlich nicht vollständig belegt.

- **Spiel und Sprache** · Glückstreffer auf Deutsch, Lucky Punch auf Englisch. Drei Lose mit gemeinsamem Ziel, drehbaren Feldern, Multiplikatoren, Kettenreaktionen und drei freischaltbaren beziehungsweise verfügbaren Lochern.
- **Kampagne** · Acht Runden mit Straßenkiosk, Tankstelle, Papierstau und Finanzamt. Kiosk mit 25 Extras, Loskauf, Kopie und Angebotswechsel.
- **Spielerklärung** · Einführung beim ersten Start, Rücksetzoption, zwei Übungsrunden mit situationsabhängigen Drehhinweisen und eigener Abschlussansicht.
- **Lesbarkeit** · Retro-Oberfläche, Bon mit Gewinnvorschau, animierte Würfel und Auszahlung, sichtbare Zusatzbeträge auf Losen und unterschiedliche Markierungen für verbrauchte und goldene Löcher.
- **Spielentscheidungen** · Würfel auf ×1 bis ×4 begrenzt. Freie Lochungen geben beim Kassieren Münzen. Weitere Lochungen können goldene ×3-Felder auf einem behaltenen Los vorbereiten.
- **Ton** · Drei Musikstücke für Menü, Spiel und Bossrunden. Musik und Geräusche lassen sich getrennt regeln.

**English recap** · The earlier prototype includes bilingual menus, a guided tutorial, eight campaign rounds, three tools, 25 shop upgrades, animated receipts and dice, gold holes, and three music tracks. This is a retrospective summary.
