# Glückstreffer · Lucky Punch

**Drei Lose. Ein Locher. Kein Erbarmen.**

*Three tickets. One punch. No mercy.*

![Glückstreffer](docs/menu.png)

[Änderungen / Changelog](CHANGELOG.md) · [Spielansicht](docs/glueckstreffer.png) · [English menu](docs/lucky-punch.png)

## Deutsch

Öffne `project.godot` in Godot 4.8 Standard und drücke F5. Lokal erstellte Builds liegen in `build/`.

- Linux startet mit `./build/Linux/Glueckstreffer.x86_64`.
- Windows startet mit `build/Windows/Glueckstreffer.exe`.
- Für den Browser starte `python3 -m http.server 8080 --bind 127.0.0.1 --directory build/Web` und öffne [Glückstreffer](http://127.0.0.1:8080/Glueckstreffer.html).

Beim ersten Start zeigt dir [die Einführung](docs/willkommen.png), wie die erste Lochung funktioniert. Starte die Übung mit Eingabe oder wechsle mit Esc ins Hauptmenü. Dort kannst du die Übung jederzeit starten. **Einstellungen → Einführung zurücksetzen** öffnet den Willkommensbildschirm erneut. Dabei bleibt dein Spielstand erhalten.

**Einstellungen → Alles zurücksetzen** löscht nach Bestätigung deinen Spielstand, Rekorde, Freischaltungen, Talente und Bonusmarken. Alle Einstellungen werden zurückgesetzt. Du beginnst wieder mit dem Handlocher.

Die **Übung** hat zwei Runden. Der Hinweis unter den Losen passt sich deiner Auswahl an. Wenn eine Drehung hilft, markiert die Übung den passenden Pfeil und zeigt die Rechnung für das gedrehte Los. Der Bon zeigt weiterhin den aktuellen Gewinn. Nach beiden Runden führt dich [der Übungsabschluss](docs/uebung-abschluss.png) zurück ins Hauptmenü. Dort startest du mit **Neuer Durchlauf** die Kampagne. [Vor der Drehung](docs/uebung.png) · [Nach der Drehung](docs/uebung-gedreht.png)

**Neuer Durchlauf** führt dich über vier Schauplätze ins Casino. Vor dem Update gespeicherte Kampagnen enden weiterhin nach acht Runden.

| Runden | Schauplatz | Boss in der letzten Runde |
|---|---|---|
| 1–4 | Kiosk | Papierstau sperrt alle Drehungen. |
| 5–8 | Tankstelle | Das Finanzamt halbiert jeden Feldgewinn und rundet ab. |
| 9–12 | [Jahrmarkt](docs/jahrmarkt.png) | Das [Karussell](docs/karussell.gif) dreht nach jeder Lochung das rechte Los um 90° im Uhrzeigersinn. Das verbraucht keine Drehung. |
| 13–16 | [Casino](docs/casino.png) | Die Bank halbiert Eckgewinne und rundet ab, auch bei Ketten. Die roten ½-Marken gelten für die gesamte Position. |

Auf dem Jahrmarkt hat das Wirbel-Los zwei Sterne. Das Poker-Los im Casino enthält einen ×4-Multiplikator und zwei Nieten. Beide Lose lassen sich wie gewohnt behalten.

Das Spiel prüft beim Austeilen, ob du das Ziel auch mit den niedrigsten Würfen erreichst. Manchmal musst du dafür ein Los um eine Vierteldrehung drehen.

Wähle eine Stelle und prüfe den Bon. Gold markiert dein Ziel auf allen drei Losen, orange die zusätzlichen Treffer. Geld zählt zusammen, dann wirken Multiplikatoren. Eine Niete streicht den Gewinn und alle Effekte dieses Feldes. Der Stern trifft die vier direkten Nachbarn, die Bombe auch diagonale. Der Würfel multipliziert mit 1 bis 4. Der gezinkte Würfel macht aus jeder 1 eine 4. Die Krone verdoppelt ab der nächsten Lochung alle Gewinne der Runde.

Beim Lochen fliegen die Geldbeträge und die Zusätze der Extras zur Rechnung. Danach erscheint jeder Multiplikator in der Reihenfolge auf dem Bon. Das zuständige Extra leuchtet links auf. Unten siehst du seinen Namen und den jeweiligen Beitrag. Bei mehreren Treffern wird jedes Feld einzeln abgerechnet. Der Gewinn wandert zum Rundenziel. Mit Klick, Eingabe oder Leertaste überspringst du die Animation. Der Gewinn ist bereits gebucht. Unter **Einstellungen → Animationen** kannst du die Effekte abschalten.

Im Beispiel werden aus $5 mit Eckbonus (+$3) und Kleingedrucktem (+$10) zunächst $18. Die aufgedruckten ×2 und ×3 ergeben $108. Der Goldstempel verdoppelt den Gewinn auf $216.

![Auszahlung mit Eckbonus, Kleingedrucktem und Goldstempel](docs/gewinn.gif)

Links siehst du deine Extras. Ein goldener Punkt zeigt, welche Extras gerade wirken. Bereits genutzte Einmaleffekte werden abgedunkelt. Zeige auf ein Symbol für die Erklärung oder öffne mit **G** die Übersicht. Grüne Beträge auf dem Los enthalten den Bonus bereits. Kleine grüne Marken zeigen Zusätze für die jeweilige Position. Ein Eckbonus gilt zum Beispiel einmal für alle drei Lose zusammen.

[Extras auf den Losen](docs/extras.png) · [Alle 25 Kiosk-Effekte und Rechenbeispiele](docs/extras.md)

Beim Lochen zeigt jeder Würfel kurz seinen Multiplikator direkt auf dem Los. Auf dem Bon (B) kennzeichnen eckige Klammern den Würfelwert. Bei $5 × [3] × 2 = $30 ist 3 der gewürfelte Multiplikator. Auch bei ausgeschalteten Animationen bleibt er auf dem Bon sichtbar.

[Vor dem Kassieren](docs/bonus-vorher.png) · [Nach dem Kassieren](docs/bonus-nachher.png)

Ein dunkles Loch ohne Zahl ist verbraucht. Ein gestrichelter Goldring mit ×3 zeigt, welches Loch beim Kassieren golden wird. Nur das Los, das du behältst, kommt mit in die nächste Runde. Ein ausgefülltes goldenes ×3 kannst du sofort nutzen.

Kassiere, sobald das Ziel erreicht ist, oder loche weiter. Für jede ungenutzte Lochung gibt es eine Münze. Jedes frische Loch auf dem Los, das du behältst, wird zum goldenen ×3. Triffst du es in der nächsten Runde, werden aus $10 auf diesem Feld einmalig $30. Mit Fensterplatz zählt das erste Bonusloch jeder Runde ×4. Münzen und Konfetti gelten für den aktuellen Durchlauf.

### Rekorde und Bossrunden

Im Hauptmenü und auf der Abrechnung findest du unter [Rekorde](docs/rekorde.png) zwölf Werte für dein lokales Profil. Der beste Bon zählt den Nettogewinn einer Lochung. Die größte Kette zählt verschiedene getroffene Positionen auf dem Raster. Bei den Losen zählen die drei Startlose und neu ausgeteilte Lose einschließlich Kopien. Behaltene Lose zählen nicht erneut. Abgebrochene Durchläufe zählen als gestartet. Die Übung ist ausgenommen. Frühere, bereits abgeschlossene Partien lassen sich nicht nachtragen.

Vor jeder [Bossrunde](docs/bosse.webp) zeigt ein kurzes Beispiel die Regel. Beim Papierstau blockieren die Zahnräder. Das Finanzamt macht aus $25 noch $12. Auf dem Karussell dreht sich nur das rechte Los. Bei der Bank siehst du die vier halbierten Eckfelder. Starte per Klick, Eingabe oder Leertaste. Bei ausgeschalteten Animationen erscheint die Karte sofort. Wenn du das Spiel hier schließt, bleibt die Karte beim Fortsetzen sichtbar.

### Musik

Im Menü und beim Einkaufen läuft **Lichterbude**, in den Bossrunden **Feierabend**. Für die regulären Runden gibt es je ein eigenes Stück. Am Kiosk läuft **Losparade**, an der Tankstelle **Nachtfahrt**, auf dem Jahrmarkt **Riesenrad** und im Casino **Samtnacht**. Unter **Einstellungen** kannst du Musik und Geräusche getrennt in 25-Prozent-Schritten einstellen. Nach dem Kioskbesuch geht die Musik dort weiter, wo sie aufgehört hat.

### Schwierigkeitsstufen und Sonderlose

Wähle bei **Neuer Durchlauf** zuerst die [Stufe](docs/stufen.png) und dann den Locher. Erhöhte Rundenziele werden auf volle Dollar aufgerundet. **Noch mal** startet mit derselben Stufe. Alte Spielstände laufen auf Normal weiter, bisherige Siege schalten Schwer frei.

| Stufe | Freischaltung | Ziele | Grundbetrag beim Kassieren | Marken bei 16 Siegen |
|---|---|---|---|---|
| Normal | sofort | unverändert | 3 Münzen | 24 |
| Schwer | Sieg auf Normal | +15 % | 3 Münzen | 28 |
| Profi | Sieg auf Schwer | +30 % | 2 Münzen | 32 |

In Runde 3, 7, 11 und 15 erhältst du ein [Sonderlos](docs/sonderlose.png), sofern ein freier Platz bleibt. Die ersten drei Sonderlose sind verschieden, wenn du alle drei erhältst. Auch im Kiosk ist jedes neu angebotene Los mit einer Chance von 1 zu 8 ein Sonderlos, zum normalen Lospreis. Zeige auf den Losnamen, um die Regel zu lesen.

- **Silberlos** gibt eine zusätzliche Drehung pro Runde. Mehrere Exemplare geben zusammen eine Drehung. Papierstau blockiert sie.
- **Goldlos** bringt beim Kassieren eine Bonusmünze, wenn du direkt vor einer Lochung ein beliebiges Los drehst und ein Geldbetrag vom Goldlos zum Gewinn beiträgt. Höchstens einmal pro Runde, auch mit Kopien.
- **Fluchlos** startet mit einem ×5 und drei Nieten. Das Band zeigt den aktuellen Stand. Anders als der Handel „Verfluchtes Los“ am Schwarzmarkt bindet es dich nicht an das Los.

### Prämienwand

[Prämienwand ansehen](docs/praemienwand.png) · [Alle 40 Preise und Effekte](docs/prizes.md) · [Balance-Tests](docs/balancing.md)

Pro geschaffter Kampagnenrunde erhältst du eine Marke, pro Boss je nach Stufe zwei, drei oder vier zusätzliche. Ein Sieg bringt insgesamt 24, 28 oder 32 Marken. Für die erste Niederlage gibt es einmalig eine Trostmarke. Die Übung vergibt keine Marken.

Gold zeigt den Weg zur Auswahl. Türkis markiert andere freigeschaltete Verbindungen. Sind vor einem Abzeichen beide Wege goldfarben, reicht einer davon.

Ziehe die Wand mit der Maus und zoome mit dem Mausrad oder +/−. Ein Klick auf die Prozentzahl setzt die Ansicht zurück. Wähle ein Talent per Klick oder Pfeiltasten. Prüfe die Kosten und bestätige den Kauf separat. Mit Esc kehrst du zurück.

Die ersten beiden Talente eines Zweigs wirken dauerhaft. Wähle danach eine von zwei Alternativen, um das Abzeichen freizuschalten. Du kannst beide kaufen und kostenlos wechseln. Bis zu zwei Abzeichen sind gleichzeitig aktiv. Änderungen gelten ab dem nächsten Durchlauf. Für gezielte Aktionen wie das Reparieren wählst du zuerst das Feld und öffnest dann mit T die Talente.

### Schwarzmarkt

![Ein Angebot im Hinterhof](docs/schwarzmarkt.png)

Nach den ersten drei Bossen geht es über die Prämienauswahl und den Kiosk in den Hinterhof. Vor Runde 5, 9 und 13 kannst du eines von bis zu drei Angeboten auswählen und mit **Einschlagen** bestätigen. **Ohne Handel** oder Esc bringt dich mit denselben Losen in die Runde. Dazu spielt der neue Titel **Hinterhof**.

| Handel | Vorteil | Preis oder Risiko |
|---|---|---|
| Doppeltes Spiel | Drehe direkt vor der zweiten Lochung für ×2. Erreichst du damit erstmals das Ziel, bekommst du 2 Münzen extra. | Eine Drehung weniger. Das Angebot erscheint erst ab zwei verfügbaren Drehungen. |
| Blindflug | Sofort drei Münzen. | Bis zur ersten Lochung bleibt das rechte Los verdeckt. Vorschau, Bon und Talente sind gesperrt. |
| Falschgeld | Jeder gedruckte Geldbetrag steigt diese Runde um $8. | Zwei Geldfelder auf den beiden rechten Losen werden zu Nieten. |
| Zeitmaschine | Eine Lochung dieser Runde zurücknehmen, auch die letzte. | Zwei Münzen beim Kauf. |
| Verfluchtes Los | Ein Geldfeld links wird diese Runde zum ×4. Schaffst du alle drei Runden, bekommst du 2 Münzen extra. | Das linke Los bleibt für insgesamt drei Runden bei dir. |

Mit der Zeitmaschine bestätigst du nach jeder Lochung mit Enter oder spulst einmal mit R zurück. Bei derselben Lochung fällt wieder dieselbe Zahl. Die Entscheidung bleibt beim Speichern offen. Temporäre Aufdrucke verschwinden am Rundenende. Die Bindung an das verfluchte Los gilt auch mit Durchschlag.

### Kiosk

![Kiosk mit sechs belegten Plätzen](docs/kiosk.png)

Behalte nach einer Kampagnenrunde ein Los. Im Kiosk kannst du aus drei Verbesserungen wählen oder direkt weiterspielen. Nach den ersten drei Bossen darfst du jeweils zuerst eine kostenlose Verbesserung nehmen. Die Übung überspringt den Kiosk.

- Die 25 Verbesserungen kosten je nach Seltenheit 3, 5 oder 8 Münzen. Bei sechs belegten Plätzen wählst du vor dem Kauf, welchen Effekt du abgibst.
- Das Vorschau-Los kostet 2 Münzen und belegt einen freien Platz. Neu mischen kostet zuerst 1 Münze, danach bei jedem Versuch eine mehr. Ein gekauftes Los bleibt reserviert.
- Mit dem Kopierer kannst du das behaltene Los duplizieren. Sind durch Kauf und Kopie alle Lose festgelegt, prüft das Spiel die Aufstellung auch mit einer einzelnen Drehung, sofern erlaubt. Findet es keinen sicheren Weg, kannst du die Kopie abwählen oder die Ausrüstung ändern.
- Der Kehrbesen bringt 2 weitere Konfetti pro Lochung. Die Papierfabrik verbraucht bei mindestens 20 Konfetti einmal pro Zug 20 Stück und locht das beste Geldfeld eines Bonusloses. Das neue Loch bringt 1 Konfetti zurück. Auf dem Bon steht der Ertrag in der Zeile „Fabrik“.
- Rote Tinte zahlt bei einer Niete $5. Mit Schadensersatz fließen diese zusätzlich in die nächste Gewinnbasis ein. Die Versicherung prüft vor der Entschädigung, ob sie eine Lochung erstattet.
- **Goldstempel** verdoppelt das erste gewinnende Feld pro Runde. **Alles auf eins** verdreifacht bei der letzten Lochung nur das gewählte Feld. Alle Lochungen bleiben erhalten.

Angebote, Käufe und Ausrüstung werden automatisch gespeichert.

| Werkzeug | Wirkung | Freischaltung |
|---|---|---|
| Handlocher | Ein Feld, 3 Lochungen, 2 Drehungen | Von Anfang an |
| Bürolocher | Ab der zweiten Lochung zusätzlich rechts, 2 Lochungen, 2 Drehungen | Triff mit einer Lochung auch das Feld direkt rechts neben deinem Ziel. |
| Sternlocher | Ab der zweiten Lochung zusätzlich diagonal, 2 Lochungen, 1 Drehung | Schalte zuerst den Bürolocher frei. Triff danach mit einer Lochung mindestens fünf verschiedene Felder. |

| Taste | Aktion |
|---|---|
| Pfeile | Feld, Los oder Menüpunkt wählen |
| Tab | Los zum Drehen oder Menüpunkt wechseln |
| Q / E | Nach links / rechts drehen |
| Esc | Drehungen zurücknehmen, Menü öffnen oder zurück |
| Eingabe | Bestätigen oder lochen |
| Leertaste | Kassieren |
| B | Bon öffnen oder schließen |
| T | Freigeschaltete Talente öffnen |
| G | Ausrüstung im Durchlauf ansehen |
| H / F1 | Hilfe im Spiel |
| L | Deutsch / Englisch |

Durchlauf, Marken und Talente liegen gemeinsam in `user://progress.json`. Ältere Durchläufe werden aus `user://run.json` übernommen. Optionen liegen in `user://settings.json` und dauerhafte Werkzeugfreischaltungen in `user://tools.json`. Die Übung und die Kampagne teilen sich einen Spielstand. Ein Neustart während eines laufenden Spiels erfordert Bestätigung.

## English

Open `project.godot` in Godot 4.8 Standard and press F5. Press **L** for English and **H** for help in play. On first launch, press Enter to start the tutorial or Esc to skip to the menu. **Settings → Reset introduction** reopens the welcome screen without clearing your save or unlocks. **Settings → Reset everything** clears your run, records, unlocks, skills and bonus stubs after confirmation. It restores default settings and leaves only the Standard punch available. Use **Tutorial** for two fixed deals or **New Run** for 16 rounds. The tutorial highlights a suggested turn and shows its projected payout below the tickets. The receipt shows the current selection. After both tutorial rounds, return to the main menu and choose **New Run** to start the campaign. Paper Jam blocks rotations in round 4. The Taxman halves each spot’s payout, rounding down, in round 8. In round 12, the Carnival’s Carousel turns the right ticket clockwise after each punch. In round 16, the Casino halves corner payouts, rounded down, including chained hits. The Whirl ticket has two stars. Poker has a ×4 and two VOIDs. The game checks that even minimum rolls can win each deal. Some deals need a quarter turn first.

Select a spot, press **B** to check the receipt, then press Enter to punch through all three tickets. Stars hit orthogonal neighbors, bombs also hit diagonals, dice multiply by 1–4 and crowns double subsequent punches this round. VOID cancels its own spot. Tab switches tickets, Q/E rotate, Esc undoes staged turns or opens the menu. Cash out with Space and keep one ticket. Each unused punch earns 1 coin. Dark holes without a number are spent. A dashed gold ring marks a hole for next round. A solid gold ×3 is ready to use now. Each fresh hole on the ticket you keep becomes a gold ×3. Hit it next round to turn $10 at that spot into $30 once. Window Seat boosts the first bonus hole each round to ×4.

Cash values fly into the calculation, followed by each multiplier. The relevant upgrade lights up and its name and contribution appear below. [Watch the $216 payout](docs/gewinn.gif). Each spot in a chain pays separately. Click or press Enter or Space to skip the animation. The payout has already been recorded. Turn animations off in Settings for instant results.

[All 25 upgrades with examples](docs/extras.md)

The left column shows your upgrades. Gold dots indicate active effects. Spent one-use effects dim. Hover over an icon for details or press **G** to inspect all slots. Green amounts already include the upgrade. Small green tags show extra effects at that position across the three tickets.

Loaded Die turns every 1 into a 4. Dice briefly show their multipliers on the tickets. The receipt (B) puts rolled multipliers in square brackets even with animations off.

Hit your target and the spot directly to its right in one punch to unlock the Office Punch. Hit at least five distinct spots in a later punch to unlock the Star Punch. The tutorial and campaign share a save slot. Settings and tool unlocks persist separately. The campaign shop opens after you keep a ticket. Choose from three offers, buy the displayed ticket for 2 coins, or continue without spending. The first reroll costs 1 coin and the price increases by 1 each time during a visit. A purchased ticket stays reserved. The first three bosses each award a free upgrade before shopping. From the second punch each round, Office Punch also hits the spot on the right and Star Punch hits diagonals. Golden Stamp doubles the first winning spot. One Punch triples just the selected spot on your last punch.

Press **G** in play to inspect your six slots. Upgrades cost 3, 5 or 8 coins. At capacity, select and confirm which effect to replace. If buying and copying fix both fresh tickets, the game checks for a safe route with up to one turn. Remove the copy or adjust your loadout if the check fails. Offers, purchases and gear are saved automatically. The tutorial skips the shop.

Sweeper adds 2 scraps per punch. Paper Mill spends 20 scraps for a bonus punch once per turn and earns 1 scrap back. Red Ink pays $5 for a VOID. Claim Adjuster adds that compensation to the next winning base. Insurance checks for a zero payout before compensation.

### Black Market

![Black Market offers](docs/black-market.png)

After each of the first three bosses, pick your reward and visit the shop. Before rounds 5, 9 and 13, the dealer offers up to three deals. Select one and confirm with **Take deal**, or choose **Walk away** (Esc) to play the same tickets unchanged. **Hinterhof** plays in the alley.

| Deal | Benefit | Cost or risk |
|---|---|---|
| Double Stakes | Rotate immediately before punch two for ×2. Reach the target for the first time on that punch to earn 2 extra coins. | One fewer rotation. Requires at least two available rotations. |
| Flying Blind | Gain three coins now. | The right ticket, preview, receipt and talents stay hidden until the first punch. |
| Funny Money | Each printed cash value gains $8 this round. | Two cash spots on the middle and right tickets become VOIDs. |
| Time Machine | Undo one punch this round, even the last. | Pay two coins up front. |
| Cursed Ticket | One cash spot on the left becomes ×4 this round. Clear all three rounds for 2 extra coins. | Keep playing that ticket for three rounds in total. |

With Time Machine, press Enter to accept each punch or R to rewind once. Repeating the same punch gives the same roll. Saving preserves a pending decision. Temporary prints expire at the end of the round. Carbon Copy still requires you to keep the cursed ticket.

### Difficulty and special tickets

Choose a level before your punch in **New Run**. Winning Normal unlocks Hard (+15% targets). Winning Hard unlocks Expert (+30% targets, 2 base coins instead of 3). Targets round up to whole dollars. Existing wins unlock Hard. Retry keeps your level.

In rounds 3, 7, 11 and 15, a [special ticket](docs/special-tickets.png) fills an unreserved slot if available. Every new ticket offer in the shop also has a 1 in 8 chance to be special at the regular price. Hover over the ticket title for details.

- **Silver** gives one extra rotation per round, even with multiple copies. Paper Jam blocks it.
- **Gold** pays 1 bonus coin at cash-out if a punch after rotating any ticket wins with cash from Gold. Once per round across all copies.
- **Cursed** starts with one ×5 and three VOIDs. You can discard it freely. The Black Market deal has its own retention rule.

### Prize Wall

[View the wall](docs/prize-wall.png) · [Prices and effects](docs/prizes.md)

Gold traces the path to your selection. Teal marks other unlocked connections. If both paths to a badge are gold, either one is enough.

Each campaign round cleared earns one stub, plus 2, 3 or 4 per boss depending on difficulty. A win earns 24, 28 or 32 in total. Your first loss grants one extra stub once. Practice earns none. Drag to pan, scroll to zoom, select a skill and confirm to buy it. Unlock two base skills and one of the two alternatives to reach a badge. Switch purchased alternatives freely and equip up to two badges. Changes apply next run. Press T to use unlocked abilities.

### Records and bosses

Open **Records** from the main menu or results screen. Best receipt measures the highest net payout for a single punch. Longest chain counts distinct positions hit. Tickets include the initial three and newly dealt tickets, including copies. Retained tickets do not count again. Practice is excluded. Abandoned runs count as starts. Earlier completed runs cannot be recovered. [Animated boss cards](docs/bosse.webp) demonstrate the rule and show the target until you click, press Enter or press Space.

### Soundtrack

**Lichterbude** plays in the menu and shop, **Losparade** at the kiosk, **Nachtfahrt** at the gas station, **Riesenrad** at the carnival, **Samtnacht** at the casino and **Feierabend** during all four boss rounds. Open **Settings** to adjust music and sound effects independently. Setting either to 0% mutes it.

| Track | Time | Target BPM |
|---|---:|---:|
| [Hinterhof](assets/music/Hinterhof.ogg) | 0:40 | 96 |
| [Lichterbude](assets/music/Lichterbude.ogg) | 0:40 | 96 |
| [Losparade](assets/music/Losparade.ogg) | 1:04 | 120 |
| [Nachtfahrt](assets/music/Nachtfahrt.ogg) | 0:40 | 108 |
| [Riesenrad](assets/music/Riesenrad.ogg) | 0:40 | 120 |
| [Samtnacht](assets/music/Samtnacht.ogg) | 0:40 | 96 |
| [Feierabend](assets/music/Feierabend.ogg) | 0:40 | 144 |

Original instrumental music generated with Sound for Glückstreffer. The Godot loops use stereo Ogg Vorbis with short edge fades. WAV and MP3 listening copies are in the local `build/Soundtrack/` directory.

## Website

[Vorschau / Preview](docs/website.png) · [Spielfenster / Game window](docs/spielfenster.png) · [Quellcode / Source](website/)

Die Website startet auf Deutsch. Mit `?lang=en` öffnet sich die englische Version. Die Proberunde ist unabhängig vom Spielstand. Nach jedem neuen Webexport mit Bash, ImageMagick, woff2_compress und FFmpeg neu erstellen.

The standalone demo works without loading the full game. Rebuild after each Godot Web export and serve the contents of `build/site/` on a static host that supports WebAssembly.

```sh
bash website/build.sh
python3 -m http.server 8076 --bind 127.0.0.1 --directory build/site
```

[Lokale Vorschau / Local preview](http://127.0.0.1:8076/)

## Tests & builds

```sh
godot --headless --import
godot --headless --script tests/game_test.gd
godot --headless --script tests/music.gd
XDG_DATA_HOME=$(mktemp -d /tmp/gl-profile-XXXXXX) godot --headless --script tests/market.gd
godot --headless --script tests/market_balance.gd
godot --headless --script tests/market_balance.gd -- --bare
godot --script tests/market_view.gd
godot --headless --script tests/dice.gd
godot --script tests/dice_view.gd
godot --headless --script tests/campaign.gd
XDG_DATA_HOME=$(mktemp -d /tmp/gl-profile-XXXXXX) godot --headless --script tests/specials.gd
godot --headless --script tests/difficulty_balance.gd
godot --script tests/special_view.gd
godot --headless --script tests/venues.gd
godot --script tests/venue_view.gd
godot --headless --script tests/payout.gd
godot --script tests/payout_view.gd
godot --script tests/animation_view.gd
godot --script tests/showcase.gd
XDG_DATA_HOME=$(mktemp -d /tmp/gl-profile-XXXXXX) godot --headless --script tests/records.gd
godot --headless --script tests/shop_test.gd
godot --headless --script tests/descriptions.gd
godot --script tests/shop_view.gd
godot --script tests/view.gd
godot --script tests/layout.gd
godot --headless --script tests/prizes.gd
godot --headless --script tests/prize_routes.gd
XDG_DATA_HOME=$(mktemp -d /tmp/gl-profile-XXXXXX) godot --headless --script tests/prize_save.gd
XDG_DATA_HOME=$(mktemp -d /tmp/gl-profile-XXXXXX) godot --headless --script tests/reset_profile.gd
godot --script tests/wall_view.gd
mkdir -p build/Linux build/Windows build/Web
godot --headless --export-release Linux
godot --headless --export-release Windows
godot --headless --export-release Web
```

Der Grafiktest benötigt ein Display und schreibt Screenshots in den Systemcache. The visual test needs a display and writes screenshots to the system cache.

Godot 4.8 · [Lizenz / License](https://godotengine.org/license/) · Fira Sans [SIL OFL](assets/OFL.txt)
