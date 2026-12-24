# GTO Trainer: Projekt und Arbeitsliste

> **Für Claude und andere Agenten:** Diese Datei zuerst komplett lesen. Danach unter
> „Aktueller Stand“ schauen und beim ersten offenen Punkt weitermachen, außer es wird etwas
> anderes gewünscht. Antworten auf Deutsch, kurz und einfach.

## Aktueller Stand

- **Stand:** 2026-12-24
- **Nächster Schritt:** 3.1 (GPU-PC einrichten), erst nach ausdrücklichem Go. 2.7 wartet auf eine Entscheidung
- **Gearbeitet wird direkt in diesem Ordner**, auch in den fertigen App-Dateien.

## Was ist das?

Web-App zum Poker-Lernen: 6-Max No-Limit Hold'em Cash, 100 BB, Rake 5 % / Cap 3 BB.
Ziel: regelmäßig kurz nebenbei üben und dadurch am Tisch besser werden.
Nur zwischen den Sessions nutzen. Während des Spielens gilt so etwas als verbotene Echtzeithilfe.

- Online: https://rekrueger.github.io/gto-trainer/ (GitHub Pages, öffentlich)
- Sprache der App: Deutsch, läuft auch als App auf dem Handy (PWA)

| Bereich | Inhalt |
|---|---|
| Preflop Study | 13x13-Raster für 35 Situationen: 5x Open, 15x vs Open, 15x vs 3-Bet |
| Preflop Practice | Zufallshände, Bewertung nach Häufigkeit |
| Postflop Study | 10 Spots mit je 184 Flops, Strategie, EV und Equity je Kombo, Report über alle Flops |
| Postflop Practice | Zufallshände, Bewertung nach EV-Verlust, Fehler-Wiederholung, Leak-Statistik |

## Was liegt wo?

**Dieser Ordner ist das Projekt.** Er enthält die fertig gebaute App, der ursprüngliche Quellcode ist
nicht hier. Änderungen kommen deshalb direkt in `assets/index-*.js` (App-Logik ganz am Ende der Datei).

**Bei jeder Änderung an `assets/`:** Datei neu benennen (neuer Hash) und den Namen in `index.html` und
`sw.js` anpassen, dazu in `sw.js` die `revision` von `index.html`. Sonst sehen Handy und Browser
weiter die alte Version. Würde die App je aus dem alten Quellcode neu gebaut, gingen die Änderungen
hier verloren.

| Datei | Zweck |
|---|---|
| `PROJEKT.md` | diese Datei |
| `CLAUDE.md` | verweist Agenten auf diese Datei |
| `PRIVAT.md` | persönliche Auswertung, steht in `.gitignore` (das Repo ist öffentlich) |
| `start.bat` | App lokal starten, braucht keine Installation |
| `setup.bat` | Werkzeuge zum Entwickeln prüfen und installieren |
| `scripts/` | PowerShell-Skripte zu den beiden .bat-Dateien |
| `data/postflop/index.json` | alle Spots und Flops mit Häufigkeiten |
| `data/postflop/<spot>/<flop>.json.gz` | Lösung für einen Flop |
| `.nojekyll` | wird von GitHub Pages gebraucht, nicht löschen |

**Alter Quellcode:** nicht vorhanden. Aus dem Build bekannt: React mit Vite und vite-plugin-pwa, Ranges als
Textdateien unter `spots/ranges/preflop/*.txt`, Skripte `start.sh` (`nachtlauf`, `export`),
`indexer.sh` und `deploy.sh`. Welcher Solver benutzt wurde, ist unbekannt.

### Datenformat eines Flops

- `hands[0]` = Kombos OOP, `hands[1]` = Kombos IP, `acc` = Genauigkeit (Stichprobe: 0,38 bis 0,5)
- `nodes[]`: `h` = bisherige Aktionen, `p` = wer dran ist (0 OOP, 1 IP), `a` = mögliche Aktionen
- `s` = Häufigkeit in %, `ev` = EV in 1/100 BB, beide je Aktion und Kombo
- `eq` = Equity in Promille, `w` = Gewicht mal passende Gegner-Kombos x 1000, beide je Spieler und Kombo
- Aktionen: `x` Check, `c` Call, `f` Fold, `b` Bet, `r` Raise, `a` All-in

### Was die App im Browser speichert (localStorage)

`gto-trainer-preflop-stats`, `gto-trainer-preflop-show-range`, `gto-trainer-auto-next`,
`gto-trainer-preflop-hands` (letzte 5000 Hände: `spot`, `hand`, `action`, `grade`, `error`, `time`),
`gto-trainer-preflop-review` (`count`, `items` mit `spot`, `hand`, `due`, `misses`),
in beiden Review-Listen dazu `stage` (0 = nach 5 Händen, 1 bis 4 = Tagesstufe) und `day` (fällig ab),
`gto-trainer-daily` (`goal`, `size`, `days` mit `n` und `done` je Tag),
`gto-trainer-weekly` (`pre` und `post`, je Montag `n`, `wrong`, `loss` als Summe),
`gto-trainer-postflop-stats` (letzte 5000 Hände), `gto-trainer-postflop-review`.
Diese Namen und Formate beibehalten oder umwandeln, sonst geht der Fortschritt verloren.

## Regeln

1. **Nur Windows.** Skripte als `.ps1` mit `.bat` zum Doppelklicken. Keine neuen `.sh`-Dateien.
2. `.ps1`-Dateien nur mit ASCII-Zeichen (ae, oe, ue), sonst zeigt Windows PowerShell Umlaute falsch an.
3. Einen Punkt nach dem anderen. Erst abhaken, wenn er getestet ist.
4. Beim Abhaken: `[x]`, Datum und kurzer Kommentar darunter. Danach „Aktueller Stand“ anpassen.
5. Commit und Push nur nach Rückfrage. Ein Push veröffentlicht die Website.
6. Nichts Persönliches in dieses Repo, das gehört in `PRIVAT.md`.

**Zeichen:** `[ ]` offen, `[~]` in Arbeit, `[x]` fertig, `[-]` gestrichen.
**Aufwand:** S klein, M mittel, L groß.

---

# Arbeitsliste

Reihenfolge: erst die Grundlage, dann die kleinen Verbesserungen, dann die großen Sachen.

## 0. Grundlage

- [-] **0.1 Alten Quellcode besorgen**
  - 2026-12-23: Auf diesem PC und in den öffentlichen GitHub-Repos nicht gefunden. Gearbeitet wird hier im Ordner.
- [-] **0.2 Quellcode sichern**: entfällt mit 0.1.
- [x] **0.3 Linux-Hinweise in der App entfernen (S)**
  - Texte mit `./start.sh` und `./indexer.sh` stehen noch in der App (nur sichtbar, wenn Daten fehlen).
  - 2026-12-23: Ersetzt. Auch der Hinweis auf `spots/ranges/preflop/` in Study ist weg, den Ordner gibt es hier nicht.
- [x] **0.4 Lokaler Start und Setup für Windows (S)**
  - 2026-12-23: `start.bat` und `setup.bat` angelegt. `.gitattributes` regelt die Zeilenenden.

## 1. Kleine Fixes und Verbesserungen

- [x] **1.1 Fehler: Feldhöhe im Postflop-Raster war fast immer voll (S)**
  - 2026-12-23: Behoben. Die Gegner-Range steckte im Gewicht mit drin und wird jetzt herausgerechnet.
  - Test: vier Flops stimmen am Start genau mit den Preflop-Ranges überein (A2s 25 %, A2o 100 %).
- [x] **1.2 Preflop-Spots realistisch mischen (S)**
  - 2026-12-23: Jetzt 50 % Open, 35 % vs Open, 15 % vs 3-Bet (vorher 14 / 43 / 43).
  - Test: 60.000 Hände gezogen, alle 35 Spots kommen vor. Werte ändern: `spotMix` in der App-Datei.
- [x] **1.3 Mischhände fairer bewerten (S)**
  - Preflop gilt eine Aktion unter 25 % Häufigkeit als „Falsch“. Neu: gelb „Selten, aber möglich“.
  - Falsch nur noch, wenn die Aktion gar nicht vorkommt.
  - 2026-12-23: Umgesetzt, die Statistik zählt „selten, aber möglich“ getrennt (nicht als richtig).
  - Achtung: Wirkt erst mit feineren Ranges (3.3). Die jetzigen kennen nur 25-%-Schritte, und ab 25 % gilt „Richtig“.
  - Test: 1.500 Hände im Browser, dazu 1.500 mit einer Testkopie mit 20-%-Häufigkeiten.
- [x] **1.4 Automatisch weiter bei richtiger Antwort (S)**
  - Schalter an/aus, kurze Pause, bei Fehlern stehen bleiben.
  - 2026-12-23: Schalter „Automatisch weiter“ preflop und postflop, anfangs aus, Pause 1,5 Sekunden.
  - Bleibt auch stehen bei „Selten, aber möglich“ und wenn postflop die ganze Range aufgeklappt ist.
  - Test: je 40 Hände im Browser. Pause ändern: `useAutoNext` in der App-Datei.
- [x] **1.5 Preflop-Statistik je Spot (S)**
  - Je Hand Spot, Hand, Aktion, Bewertung und Datum speichern. Alte Summen behalten.
  - Tabelle „Wo machst du die meisten Fehler?“ wie postflop, dazu zu tight / zu loose.
  - 2026-12-23: Umgesetzt, die Tabelle steht unter der Statistik (ab 5 Händen). Spots mit den meisten Fehlern oben.
  - Zu tight = gefoldet, obwohl die Hand nie foldet. Zu loose = gespielt, obwohl sie immer foldet.
  - Test: 1.500 Hände im Browser, alle 35 Spots stimmen mit einer eigenen Zählung überein, alte Summen bleiben.
- [x] **1.6 Preflop-Fehler wiederholen (S)**
  - Gleiche Logik wie postflop.
  - 2026-12-23: Umgesetzt. Ein Fehler kommt nach 5 weiteren Händen wieder, bis er nicht mehr falsch ist.
  - „Zurücksetzen“ leert auch diese Liste, seit 1.7 ebenso postflop.
  - Test: 1.200 Hände im Browser, Reihenfolge und Filter stimmen mit einer eigenen Berechnung überein.
- [x] **1.7 Flop-Filter in Practice (S)**
  - Nach höchster Karte und Struktur filtern. Die Einteilung gibt es schon in der Statistik.
  - 2026-12-23: Zwei Auswahlfelder im Postflop-Training, gelten auch für Wiederholungen. Werden nicht gespeichert.
  - Monotone Flops gibt es je Höhe nur 2 bis 3, die wiederholen sich also schnell.
  - Test: alle 25 Kombinationen mit je 8 Händen im Browser.
- [x] **1.8 Fortschritt sichern und laden (S)**
  - Export und Import als JSON-Datei, damit man zwischen PC und Handy umziehen kann.
  - 2026-12-23: Unten im Training „Fortschritt sichern und laden“. Laden ersetzt den Stand, nach Rückfrage.
  - Neue Speicher-Namen auch in `backupKeys` in der App-Datei eintragen, sonst fehlen sie in der Sicherung.
  - Test: Hin und zurück identisch, 9 kaputte Dateien und voller Speicher ändern nichts. Auf dem Handy noch nicht getestet.

## 2. Mittlere Verbesserungen

- [x] **2.1 Kurze Einheiten (M)**: 10 oder 20 Hände mit Auswertung, Tagesziel, Serie.
  - 2026-12-23: Auswahl „Einheit“ preflop und postflop, anfangs „Ohne Ende“. Tagesziel 10 bis 100, anfangs 20.
  - Eine angefangene Einheit wird nicht gespeichert. Ein erreichter Tag bleibt erreicht, auch wenn das Ziel steigt.
  - Test: Einheiten, Automatik, Filterwechsel und Serie im Browser, preflop und postflop.
- [x] **2.2 Wiederholung über Tage (M)**: Fehler nach 1, 3, 7 und 14 Tagen. Braucht 1.6.
  - 2026-12-23: Umgesetzt, preflop und postflop. Erst nach 5 Händen, dann nach 1, 3, 7 und 14 Tagen, danach fertig.
  - Ein neuer Fehler beginnt wieder von vorn. Tages-Wiederholungen kommen höchstens jede zweite Hand.
  - Test: 45 Tage preflop und 30 Tage postflop mit verstellter Uhr simuliert.
- [x] **2.3 Verlauf (M)**: Fehlerquote und EV-Verlust pro Woche. Braucht Datum je Hand (1.5, auch postflop).
  - 2026-12-24: Umgesetzt, preflop und postflop, die letzten 12 Wochen. Eigene Wochensummen, unabhängig von der 5000er-Grenze.
  - Wiederholungen zählen nicht mit, sonst sähe der Verlauf zu schlecht aus. Ältere Hände sind nicht enthalten.
  - Test: 100 Tage preflop und 24 Tage postflop mit verstellter Uhr simuliert.
- [x] **2.4 Offline-Paket (M)**: Knopf „Spot herunterladen“. Alle Daten zusammen rund 51 MB.
  - 2026-12-24: Umgesetzt im Postflop-Training, je Spot rund 5 MB oder alle. Ohne Internet kommen nur gespeicherte Flops dran.
  - Achtung bei 3.4: Gespeicherte Flops bleiben auf den Geräten alt, bis sie online einmal benutzt werden.
  - Test: Spot geladen, Server abgeschaltet, neu geladen und geübt.
- [x] **2.5 Kurz erklären, warum (M)**: ein bis zwei Sätze nach der Antwort, z. B. Pot Odds oder Blocker.
  - Nur Aussagen, die sich aus den Daten ableiten lassen.
  - 2026-12-24: Umgesetzt als „Warum?“. Postflop mit Pot Odds, Equity, EV und Folds des Gegners.
  - Preflop mit Range-Ausschnitt, Pot Odds und zufällig simulierter Equity gegen die Range (4.000 Boards, etwa 1 % genau).
  - Test: 67.730 Postflop-Texte ohne Lücken, Equities gegen bekannte Werte geprüft.
- [x] **2.6 GGPoker-Hände importieren (M)**
  - Datei im Browser lesen, nichts hochladen. Abweichungen von den Ranges zeigen, daraus Übungen machen.
  - Vorlage: `C:\github\pokerHands\parser_gg.py`. Achtung: Der Parser zählt Raises beim Einsatz
    doppelt, wenn vorher schon Geld im Pot war. Der Gewinn stimmt dann nicht.
  - 2026-12-24: Umgesetzt im Preflop-Training, eigener Parser in der App. Nur Preflop, nur .txt, 3 bis 6 Spieler.
  - Nicht geprüft werden Limps, Caller dazwischen, Opens über 5 BB und 3-Bets über 16 BB. Ausgewertet wird nur bei Auswahl, nichts wird gespeichert.
  - Test: jede Zeile stimmt mit einer getrennt geschriebenen Python-Zählung überein.
- [ ] **2.7 Automatischer Sync zwischen Geräten (M)**: nur falls 1.8 nicht reicht.
  - 2026-12-24: Zurückgestellt. 1.8 ist auf dem Handy noch nicht ausprobiert, und ein Sync braucht einen Dienst mit Anmeldung.

## 3. Ranges und Berechnungen (GPU-PC)

Die Preflop-Ranges sind laut ihren eigenen Dateien eine Näherung von Claude und **nicht gesolvt**.
Die Flop-Lösungen bauen darauf auf (am 2026-12-23 an vier Flops geprüft). Deshalb erst 3.3, dann die Flops neu rechnen.

- [ ] **3.1 GPU-PC einrichten (S)**
  - `setup.bat` starten, es zeigt Karte und Speicher an. Die RTX 5070 hat laut NVIDIA 12 GB,
    die RTX 5070 Ti 16 GB. Der Speicher begrenzt, wie groß ein Spielbaum sein darf.
  - Kommentar:
- [ ] **3.2 Solver auswählen und messen (M)**
  - Zuerst **GTOpen** testen: Windows, CUDA, CLI und API, Preflop mit Rake, Apache-2.0.
    https://github.com/MatthewPDingle/GTOpen
  - Alternativen: OpenSolver (MIT, https://github.com/weston/OpenSolver) und TexasSolver GPU
    (privat kostenlos, Export und Nutzungsrechte vorher prüfen).
  - Denselben Spot wie im Bestand rechnen: BTN vs BB, As7h5d, 33 % und 75 % Bet, gleiche Ranges.
    Häufigkeiten und EV vergleichen, Zeit und Speicher hier notieren.
  - Fertig, wenn: Ergebnis passt, und Strategie, EV und Equity je Kombo exportierbar sind.
  - Kommentar: Ob der bisherige Solver die GPU nutzen kann, ist unbekannt.
- [ ] **3.3 Preflop-Ranges neu rechnen oder prüfen (L)**
  - Auffällig: BB 3-bettet gegen BTN 10,6 %, gegen CO nur 3,9 %, MP 2,9 %, UTG 2,6 %.
  - Auffällig: CO callt gegen 3-Bet aus den Blinds 48 % seiner Opens, BTN nur 30 %.
  - Rake für das eigene Limit prüfen, bei GGPoker kommt noch die Jackpot-Abgabe dazu.
  - Kommentar:
- [ ] **3.4 Alle Flops neu rechnen (L)**
  - 10 Spots x 184 Flops = 1.840 Lösungen. Muss nach einem Abbruch weitermachen können.
  - Vorher Laufzeit aus 3.2 hochrechnen. Alte Daten erst nach dem Vergleich ersetzen.
  - Kommentar:

## 4. Große Erweiterungen

- [ ] **4.1 Mehr Preflop-Spots (L)**: Squeeze, Limps, Cold Calls, gegen 4-Bet. Braucht 3.2.
  - Kommentar:
- [ ] **4.2 Mehr Flop-Spots (L)**: z. B. weitere 3-Bet-Pots. Braucht 3.2.
  - Kommentar:
- [ ] **4.3 Turn und River (L)**: jetzt endet jede Hand am Flop. Erst ein Spot mit wenigen Flops.
  - Vorher die Datenmenge klären, GitHub Pages hat Größengrenzen. Kommentar:
- [ ] **4.4 Andere Stacks (L)**: z. B. 40 und 150 BB. Kommentar:

---

# Protokoll

| Datum | Was |
|---|---|
| 2026-12-23 | App und Daten untersucht, Liste angelegt, Start und Setup für Windows erstellt |
| 2026-12-23 | 1.1 und 1.2 umgesetzt, direkt in der App-Datei |
| 2026-12-23 | 1.3 umgesetzt. Fehler behoben: Strg+R, Strg+C und Strg+F zählten im Training als Antwort |
| 2026-12-23 | 0.3, 1.4 bis 1.8, 2.1 und 2.2 umgesetzt. „Zurücksetzen“ leert auch postflop die Wiederholungen |
| 2026-12-24 | 2.3 bis 2.6 umgesetzt, 2.7 zurückgestellt |
| 2026-12-24 | Tisch neu: Position, Aktion und Einsatz als ein Kästchen, mittig am Platz. Derselbe Tisch (`PokerTable`) jetzt auch postflop |
