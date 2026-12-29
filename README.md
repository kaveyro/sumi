# Sumi (Arbeitstitel)

Roguelite von oben, im Prinzip „Nine Sols top-down“ mit eigenen Figuren und eigener Welt: wenige, gefährliche Gegner, Paraden, Siegel und Finisher. Comic-Konturen und Tusche, dazu gezielte Farbe. Acht Räume, fünf Schauplätze, 24 Gaben, drei Gegnerarten (Oni im Helm, Ronin, Tengu), ein Hauptmann in Oni-Räumen und The Gatekeeper als Boss am Burgtor. Wie es weitergeht, steht in `PLAN.md`.

Start: `Sumi starten.bat` (Godot 4.8 unter C:/Godot)

| | Tastatur und Maus | Controller |
|---|---|---|
| Laufen | WASD | linker Stick |
| Schlag, dreimal = Combo | linke Maustaste, J | X, RB |
| Wache: tippen = Parade, halten = Block | rechte Maustaste, Strg, I | LB |
| Dash, kurz unverwundbar | Leertaste, Umschalt, K | A, B |
| Siegel: Dash durch den Gegner, verbraucht alle Tusche | E, L, mittlere Maustaste | Y |
| Trinken, heilt 2 Leben | R, Q | Steuerkreuz hoch |
| Menü | Esc | Start |

## Kampf
- **Parade:** Der Angreifer leuchtet blau, ein Licht läuft seine Klinge hinauf. Wache antippen, wenn es an der Spitze aufblitzt (0,2 s Fenster, mit Steady Hand 0,3 s). Lädt einen Tuschestrich und macht dem Gegner inneren Schaden. Seine Schlagkette läuft weiter, jeder Schlag will einzeln pariert werden. Hämmern blockt nur.
- **Block:** gehaltene Wache. Kostet nur inneren Schaden (orange im Lebensbalken), der sich nach 1,6 s erholt. Deckt er das ganze Leben, taumelt der Ninja. Ein echter Treffer macht ihn echt.
- **Goldene Angriffe** (危, Stoß und Feger) lassen sich weder blocken noch parieren: wegdashen. Umriss und Klinge leuchten gold, ein Stoß zeigt zusätzlich eine dünne Ziellinie. Einen Bodenkegel gibt es nicht mehr (`_drohe()` in `samurai.gd`, `umriss.gdshader`, `klinge.gdshader`).
- **Siegel:** Der Dash trägt immer durch den Gegner und endet hinter ihm (`iai_ziel()` in `spiel.gd`; ist dort kein Platz, schräg dahinter oder beide tauschen die Seite). Es haftet 0,55 s, dann sprengt es. Schaden je Ladung, dazu wird aller innerer Schaden des Gegners echt.
- **Innerer Schaden beim Gegner:** jadegrüner Teil seines Balkens. Erreicht er das ganze Restleben, bricht er zusammen (破, 2,6 s): Schlagtaste = einer von acht Finishern. Der dritte Hieb der Combo macht die Hälfte davon echt.
- Gegner heben gegen Schläge von vorn die Klinge und schlagen nach ein bis drei Blocks sofort zurück. Ein begonnener Angriff lässt sich nicht unterbrechen. Helmträger fallen nur durch Siegel-Zusammenbruch und Finisher, The Gatekeeper braucht drei Finisher.
- Goldene Angriffe kommen erst ab dem zweiten Raum. Werte: `KETTEN`, `lebenMax` in `samurai.gd`, `FENSTER` in `ninja.gd`, `WELLEN` in `lauf.gd`, `parade()` und `sprengen()` in `spiel.gd`

## The Gatekeeper
Raum 8, allein im Burghof (`scripts/waechter.gd`, erbt von `samurai.gd`). Jede Phase endet mit einem eigenen Finisher:
1. **Lanze:** weite Schwingen, Hieb von oben, Stoß mit dem Schaft. Golden: langer Stoß, Feger, Sprungschlag (sein Schatten zeigt die Landestelle).
2. **Abgrund:** Er schneidet Tor und Hof durch, die rechte Hälfte stürzt ab (`abgrund.gd`). Neu: fliegende Sichel (parieren wirft sie zurück), Kreisel mit drei Treffern, goldene Schnittlinien quer über den Hof, die nacheinander zünden.
3. **Kurze Klinge:** Schaft und Helm sind zerbrochen, das Licht wird rot, die Ketten schneller.

Werte: `LEBEN_`, `REIHEN` (Ketten je Phase), `NAH_` (Abstand, ab dem er angreift). Haltungen in `posen.gd` (`wae`), Finisher „schaft“ und „tor“ in `finisher.gd`, Figur und Lanze in `werkzeug/waechter.py`.

## Farbe
Jade = du (Schal, Parade, Siegel), Blau = Angriff, den man pariert, Gold = Angriff, dem man ausweicht, Rot = nur Blut. Jeder Schauplatz hat einen eigenen Klang aus Licht, Schatten, Laub und Leuchtlinien (`FARBEN` in `spiel.gd`). Die Linien im Boden rechnet `tusche.gdshader`, die Talismane `talisman.gdshader`, die Sprengung `siegel.gdshader`. Farbwerte im Skript sind linear.

## Ein Lauf
Raum leeren, eine von drei Gaben wählen (Klick, 1 bis 3 oder Stick und Schlag), durch eines der Tore gehen. Das Zeichen über dem Tor zeigt, was dort wartet: 刀 Blade, 風 Wind, 光 Seal, 血 Blood, 心 Heart (Schule der nächsten Gabe), 休 Rast, 鬼 härterer Raum mit zwei Gaben, 王 die Burg als letzter Raum. Jeder geschaffte Raum heilt ein Leben und füllt eine Flasche. Nach dem Tod beginnt alles von vorn, nur Rekorde bleiben (`user://sumi.cfg`).

## Titel, Übung, Einstellungen
- Titelbild mit Begin, **Practice the Gatekeeper** (direkt vor den Boss, mit fünf Gaben, zählt nicht als Lauf), Settings, Quit: `scripts/titel.gd`, Schriftzug `texturen/titel.png`, `shader/schriftzug.gdshader`
- Einstellungen (Musik, Effekte, Wackeln, Blitze, Vollbild, Pergament, Bewegungen): `scripts/einst.gd`, gespeichert in `user://einstellungen.cfg`. Wackeln regelt auch die Vibration des Controllers
- Tod und Sieg: `scripts/endseite.gd`

## Musik und Klang
`werkzeug/musik.py` rechnet alle Stücke (`-- kampf`, `boss`, `titel`, `natur`), `scripts/klang.gd` mischt: Im Lauf kommen mit der Kampfstärke Schichten dazu, beim Boss eine je Phase. Dazu Ortsgeräusche je Schauplatz und Effekte, die von links oder rechts kommen.

## Schauplätze
`ORTE` in `spiel.gd`: Lampenlicht, Regen, schwebende Punkte. Lampen und Feuer trägt `werkzeug/arena.py` mit `licht()` ein (höchstens 16 je Raum). Moos, Pfützen, Ringe und das Wappen im Burghof malt `tusche.gdshader`, dazu `regen.gdshader` und `glimm.gdshader`.

## Aufbau
- `werkzeug/*.py`: erzeugt Modelle, Arena, Texturen, Schriftzeichen und Klänge mit Blender 5.3: `blender -b --factory-startup -P werkzeug/figuren.py` (ebenso `arena`, `texturen`, `klang`). In `figuren.py` baut `straehne` alles Spitze (Haar, Federn, Hörner), `stufen` die Plattenrüstung, `bahn` Stoff am Gürtel, `strich` malt Augen und Zeichnung auf Gesichter und Masken
- `scripts/einblendung.gd`, `shader/einblendung.gdshader`: Manga-Streifen beim Finisher. Beim letzten Gegner eines Raums oben der Ninja und unten der Gegner, sonst ein kleines Bild rechts oben, abwechselnd Gegner und Ninja. Beim Schnitt wird das Bild des Gegners mit zerteilt
- `werkzeug/gesichter.gd`: backt die Nahaufnahmen aus den Modellen nach `texturen/gesicht_*.png`. Nach Änderungen an den Köpfen neu backen: `bash tests/bild.sh 30 szene=gesichter` (`nur=gabe`, `nur=menue` oder `nur=gesicht_` backt nur diesen Teil, dazu kommen `gabe_*.png` und `menue.png`), dann Godot einmal mit `--headless --import` starten
- `scripts/posen.gd`: alle Haltungen und Schläge als Zahlen, `koerper.gd` löst sie per IK. Hier wird am Kampfgefühl gedreht. Das Nachschwingen (Federn je Körperteil) steht in `folge()` in `koerper.gd`.
- `scripts/bewegung.gd`: spielt aufgenommene Bewegungen ab (Ninja: Laufen, Combo, Iai, Treffer, Tod. Samurai: Gehen, Laufen, beide Schläge, Treffer, Abprall), im Menü unter „Motion“ umschaltbar. Welche Stelle der Aufnahme wann im Spiel läuft, steht in `PLAN`. `node werkzeug/bewegung.mjs` rechnet sie aus `werkzeug/quellen/` um (Universal Animation Library 1 und 2 von Quaternius, CC0)
- `scripts/finisher.gd`: die acht Finisher als Daten (Wege, Haltungen beider Figuren, Hiebe, Blut, Schnittebenen, Zeiten)
- `scripts/schnitt.gd`: zerteilt Figuren entlang einer oder mehrerer Ebenen im Hintergrund, `blut.gd`: Blutkarte (4096²), Tropfen, Fontänen
- `shader/tusche.gdshader`: flache Töne mit harter Schattenkante, Rasterpunkte am Schattenrand, Glanz und Lichtkante auf Figuren, ziehende Wolkenschatten. `hieb.gdshader`: Sichel mit glühendem Kern, `bluete.gdshader`: treibende Blütenblätter
- Werte über 1 leuchten (Glow in `spiel.gd`). Farben im Shader deshalb immer nach unten auf 0 begrenzen, ungültige Zahlen werden sonst zu weißen Flecken. Gerechnet wird bei 1080 Zeilen 1,5-fach aufgelöst (`_fein`), mit `fein=1` abschaltbar
- `shader/papier.gdshader`: Konturen, Papier, Nebel, Lichtbahnen, Tempolinien und der helle Saum um lebende Figuren (Kennung über die Rauheit: ab 0,5 = lebt)
- `scripts/spiel.gd`: Treffer, Trefferstopp, Kamera
- `scripts/lauf.gd`: Ablauf eines Laufs, Räume, Tore, Gaben (`GABEN`), Wellen und Schwierigkeit (`haerte()`), `scripts/wahl.gd`: Kartenwahl, abgelehnte Karten werden zerschnitten
- `scripts/menue.gd`, `shader/seite.gdshader`: Menü als Manga-Seite. `karte2d`, `kartenschnitt`, `schleier` und `muster.gdshaderinc` gehören zu den Karten
- `werkzeug/arena.py`: alle Räume, einzeln mit `-P werkzeug/arena.py -- hain` (schrein, hain, graeber, garten, burg, tor)
- Nach einer neuen `class_name` einmal `Godot --headless --path . --import`

## Tests
- `bash tests/pruef.sh`: Übersetzungsfehler, `bash tests/alle.sh`: Eingaben und Dauerläufe ohne Bild, `bash tests/schnell.sh szene=durchlauf saat=3 parade=.6 bilder=40000`: ein einzelner Lauf
- `bash tests/bild.sh 40 szene=kampf bilder=300,480 name=x`: Bilder nach `bilder/`, unsichtbar und stumm (Szenen: siegel = Siegel, Stoß und Feger, schlag mit `was=hoch,quer,stich,feger` = Ausholen im Spielblick, karten mit `karten=a,b,c`, pause mit `fokus=2`, figuren = alle Figuren von allen Seiten, mit `dreh=1` als Drehbühne, kampf, iai, tod, posen, nah, lauf, durchlauf = ganzer Lauf, `parade=.6` und `block=.6` = wie gut der Prüfspieler abwehrt, `ab=8 boss=1` = nur der Boss, mit `phase=2` oder `3` schneller zu dieser Phase, angriff mit `was=welle,linien phase=1` = einzelne Bossangriffe, bossende = letzter Finisher, bossneu = Prüfung der Phasenwechsel, `sicht=1` = wie oft der Boss aus dem Bild gerät, boss = Figur und Haltungen, finisher = alle acht nacheinander, mit `gross=1` in der nahen Kamera, parade, probe = Bewegungen aus der Nähe, mit `alt=1` die von Hand gebauten, laufprobe = Laufen aus der Nähe, misst das Rutschen der Füße, samprobe = Samurai aus der Nähe, schau = Karten und Tore eines Raums mit `raum=hain`)
