# Sumi

*[English](README.md)*

**[Im Browser spielen](https://sumi-b2h.pages.dev)** · **[Für Windows herunterladen](https://github.com/kaveyro/sumi/releases/latest)**

![Ein Ninja in Tusche und Jade vor roter Sonne](docs/title.jpg)

Roguelite von oben, im Prinzip „Nine Sols top-down“ mit eigenen Figuren und eigener Welt: wenige, gefährliche Gegner, Paraden, Siegel und Finisher. Comic-Konturen und Tusche, dazu gezielte Farbe. Vierzehn Räume je Lauf, mit ganzem Gesicht neunzehn. Nach The Gatekeeper wählt man zwischen Dorf, Pass, Theater, Bibliothek und Maskenhof (drei davon je Lauf), am Ende wartet The Unpainted. Achtzehn Gegnerarten (Schneeläufer, Wolfskrieger, Lawinenträger, Oni im Helm, Ronin, Tengu, Speerträger, Bogenschütze, Torschild, Ertrunkener, Glockenmönch, Puppe, Tänzerin, Leser, Aschehund, Höfling, leeres Gewand, Entwurf), fünf Waffen, drei Siegelarten, 98 Gaben, 25 Umbauten, acht Meister und drei Enden. Wie es weitergeht, steht in `PLAN.md`.

Start aus dem Quelltext: `Sumi starten.bat` (Godot 4.8 unter C:/Godot), nach dem Klonen vorher einmal `Godot --headless --path . --import`

| | Tastatur und Maus | Controller |
|---|---|---|
| Laufen | WASD | linker Stick |
| Schlag, dreimal = Combo | linke Maustaste, J | X, RB |
| Wache: tippen = Parade, halten = Block | rechte Maustaste, Strg, I | LB |
| Dash, kurz unverwundbar | Leertaste, Umschalt, K | A, B |
| Siegel: Dash durch den Gegner, verbraucht alle Tusche | E, L, mittlere Maustaste | Y |
| Kaufen, Niederknien, Auswählen | E | Y |
| Trinken, heilt 2 Leben | R, Q | Steuerkreuz hoch |
| Karte und Gaben dieses Laufs | Tab, M | View / Create |
| Menü | Esc | Start |

## Kampf
- **Parade:** Der Angreifer leuchtet blau, ein Licht läuft seine Klinge hinauf. Wache antippen, wenn es an der Spitze aufblitzt (0,2 s Fenster, mit Steady Hand 0,3 s). Lädt einen Tuschestrich und macht dem Gegner inneren Schaden. Seine Schlagkette läuft weiter, jeder Schlag will einzeln pariert werden. Hämmern blockt nur.
- **Block:** gehaltene Wache. Kostet nur inneren Schaden (orange im Lebensbalken), der sich nach 1,6 s erholt. Deckt er das ganze Leben, taumelt der Ninja. Ein echter Treffer macht ihn echt.
- **Goldene Angriffe** (危, Stoß und Feger) lassen sich weder blocken noch parieren: wegdashen. Umriss und Klinge leuchten gold, ein Stoß zeigt zusätzlich eine dünne Ziellinie. Einen Bodenkegel gibt es nicht mehr (`_drohe()` in `samurai.gd`, `umriss.gdshader`, `klinge.gdshader`).
- **Siegel:** Der Dash trägt immer durch den Gegner und endet hinter ihm (`iai_ziel()` in `spiel.gd`; ist dort kein Platz, schräg dahinter oder beide tauschen die Seite). Es haftet 0,55 s, dann sprengt es. Schaden je Ladung, dazu wird aller innerer Schaden des Gegners echt.
- **Innerer Schaden beim Gegner:** jadegrüner Teil seines Balkens. Erreicht er das ganze Restleben, bricht er zusammen (破, 2,6 s): Schlagtaste = einer von zweiundzwanzig Finishern. Der dritte Hieb der Combo macht die Hälfte davon echt.
- Gegner heben gegen Schläge von vorn die Klinge und schlagen nach ein bis drei Blocks sofort zurück. Ein begonnener Angriff lässt sich nicht unterbrechen. Helmträger fallen nur durch Siegel-Zusammenbruch und Finisher, The Gatekeeper braucht drei Finisher.
- Goldene Angriffe kommen erst ab dem zweiten Raum. Werte: `KETTEN`, `lebenMax` in `samurai.gd`, `FENSTER` in `ninja.gd`, `WELLEN` in `lauf.gd`, `parade()` und `sprengen()` in `spiel.gd`

## Speer, Bogen, Torschild
`scripts/krieger.gd` (erbt von `samurai.gd`), Haltungen `speer`, `bogen`, `tor` in `posen.gd`, Figuren und Waffen in `werkzeug/krieger.py`. Wer in welchem Raum steht: `TRUPP` in `lauf.gd`.
- **Speerträger:** hält Abstand, sticht von weitem zu.
- **Bogenschütze:** Einzelne Pfeile lassen sich parieren und fliegen zurück, goldene Salven fallen auf markierte Stellen.
- **Torschild:** deckt alles von vorn. Umgehen, Siegel setzen oder den Rammstoß ins Leere laufen lassen.

## Ertrunkener und Glockenmönch
Ab Raum 9 (`scripts/ertrunkener.gd`, `scripts/moench.gd`).
- **Ertrunkener:** deckt nie, taucht unter und steigt golden unter dem Ninja auf.
- **Glockenmönch:** macht die anderen schneller und heilt sie. Jeder Treffer bricht das Gebet. Allein schickt er einen goldenen Ring über den Boden: hindurchdashen (`ring()` in `spiel.gd`).

## Waffen
`waffe` in `ninja.gd`: **Katana** (ausgewogen), **Nodachi** (langsam, weit, bricht Deckung), **Twin Kodachi** (fünf schnelle Schnitte). Dazu der Hieb aus dem Dash. Geschosse prüfen den ganzen Weg ab der Körpermitte (`streift()` in `spiel.gd`), damit sie auch aus nächster Nähe treffen.

## Siegelarten
Die erste Wahl nach Raum 1: **Bursting** (sprengt schneller und trifft Umstehende), **Binding** (hält den Gegner fest), **Linked** (springt weiter). `siegelart()` in `lauf.gd`, `sprengen()` und `_faden()` in `spiel.gd`.

## The Heron
Raum 5, allein im Mondgarten (`scripts/reiher.gd`), zwei Phasen. Greift aus dem Stand mit gezogener Klinge an, wirft Federn, stürzt von oben herab. Nach der ersten Phase zerbricht die Maske.

## The Gatekeeper
Raum 8, allein im Burghof (`scripts/waechter.gd`, erbt von `samurai.gd`). Jede Phase endet mit einem eigenen Finisher:
1. **Lanze:** weite Schwingen, Hieb von oben, Stoß mit dem Schaft. Golden: langer Stoß, Feger, Sprungschlag (sein Schatten zeigt die Landestelle).
2. **Abgrund:** Er schneidet Tor und Hof durch, die rechte Hälfte stürzt ab (`abgrund.gd`). Neu: fliegende Sichel (parieren wirft sie zurück), Kreisel mit drei Treffern, goldene Schnittlinien quer über den Hof, die nacheinander zünden.
3. **Kurze Klinge:** Schaft und Helm sind zerbrochen, das Licht wird rot, die Ketten schneller.

Werte: `LEBEN_`, `REIHEN` (Ketten je Phase), `NAH_` (Abstand, ab dem er angreift). Haltungen in `posen.gd` (`wae`), Finisher „schaft“ und „tor“ in `finisher.gd`, Figur und Lanze in `werkzeug/waechter.py`.

## The Shade und The Drowned Bell
- **The Shade** (`scripts/schatten.gd`), Raum 11 und in Duellräumen: kämpft mit zwei Klingen und weicht aus wie der Spieler.
- **The Drowned Bell** (`scripts/glocke.gd`), Raum 14, zwei Phasen: Glockenhammer, goldene Ringe, Untertauchen, Flut. Beide erben von `reiher.gd`.

## The White Pass (2.3)
- **Weg:** Nach Raum 8 stehen zwei Tore offen, `weg` in `lauf.gd` (0 Dorf, 1 Pass). Räume `hang`, `kloster`, `eissee`, Gipfel `gipfel`, gebaut von `werkzeug/schnee.py`, Figuren und Waffen von `werkzeug/weisse.py`. Flocken: `schnee.gdshader`, Boden ab `ort` 11 in `tusche.gdshader`.
- **Schneeläufer** (`laeufer.gd`): unsichtbar, solange er schleicht, nur Schatten und Spuren verraten ihn (`tarn`). **Wolfskrieger** (`wolf.gd`): springen im Rudel, fällt einer, hetzen die anderen. **Lawinenträger** (`traeger.gd`): Schlegel und Lawine; als The Landslide mit mehr Leben das Duell in Raum 11.
- **The Pale Twin** (`zwilling.gd`), Raum 14: erbt von The Shade und trägt die zwei stärksten Schulen des letzten Laufs (`Werk.letzte`): Klinge wirft Sicheln, Wind stürmt nach, Seal legt Siegel, Blood heilt, Heart fängt Hiebe ab, Thread wirft öfter. Probe: `S=40 bash tests/ort.sh <<< "name=x szene=durchlauf ab=14 weg=1 bilder=200"`.
- **Kusarigama:** Kette in `strang.gd`, Zug und Umbauten in `umbau.gd` (`_zieh`). Der letzte Hieb greift um die Deckung herum.

## The Shadow Theatre (3.0)
- **Weg:** `weg` 2 in `lauf.gd`, Räume `saal`, `kulissen`, `schnuerboden`, Bühne `buehne`, gebaut von `werkzeug/theater.py`.
- **Puppe** (`puppe.gd`): sackt ohne Leben zusammen und steht wieder auf, bis Siegel, Finisher oder mehrere Schläge die Fäden trennen. **Tänzerin** (`taenzerin.gd`): wirft Fächer, die man zurückparieren kann; als The Understudy das Duell in Raum 11.
- **The Puppeteer** (`puppenspieler.gd`), Raum 14: Seine Puppen fangen die Hiebe für ihn ab. In der zweiten Phase führt er die Hülle von The Heron.
- **War Fan:** schickt Wind voraus und Geschosse zurück, fünf Umbauten. Abgewehrte Geschosse treffen jetzt den, der sie warf (in 2.3 flogen sie vorbei).

## The Court of Masks (nach 4.0)
- **Weg:** `weg` 4 in `lauf.gd`, Räume `maskengang`, `innenhof`, `ankleide`, `thronsaal`, gebaut von `werkzeug/hof.py`. Je Lauf stehen drei der fünf Wege offen.
- **Maskenregel** (`hof.gd`): Wer gebrochen wird, verliert seine Maske. Wer darüberläuft, trägt sie zehn Sekunden: rot (Hiebe gehen durch Deckung und tiefer), weiß (jede Deckung ist eine perfekte Parade), Fuchs (der Sprung schneidet). Gegner ohne Maske suchen sich ebenfalls eine.
- **Höflinge** (`hoefling.gd`) kämpfen je nach Maske anders, im Duell The Chamberlain. **The Faceless Regent** (`regent.gd`), Raum 14, drei Phasen: eine Verbeugung, in die man nicht schlagen darf, und ein Hof, dessen Hälften nacheinander aufleuchten.
- **Ansehen:** `bash tests/neu.sh name I 3 quer "50 100" maske=oni traegt=fuchs`, der Regent mit `R`, der Chamberlain mit `I2`. Test: `bash tests/teil.sh hof`.

## The Burning Library (4.0)
- **Weg:** `weg` 3 in `lauf.gd`, Räume `regale`, `lesesaal`, `zettelkasten`, `archiv`, gebaut von `werkzeug/bibliothek.py`. Nach dem Torwächter stehen je Lauf drei der vier Wege offen (`_drei()`).
- **Feuer** (`brand.gd`, `glut.gdshader`): breitet sich über Papier aus, brennt Gegner wie Ninja, ein Siegel bläst es aus.
- **Leser** (`leser.gd`) werfen Seiten, **Aschehunde** (`aschehund.gd`) tragen das Feuer weiter. **The Archivist** (`archivar.gd`), Raum 14, drei Phasen: kippende Regale, Feuerring.

## Sprache und Bild (4.0)
- **Deutsch** (`deutsch.gd`): Übersetzt wird erst beim Zeichnen, jeder Zeichenaufruf fragt `Deutsch.t()`. Das Spiel selbst rechnet mit den englischen Sätzen, also dürfen sie weiter Schlüssel sein. `texte/de_worte.txt` hat je Zeile Englisch, Tabulator, Deutsch; Zeilen mit `%s` und `%d` gelten auch für fertig eingesetzte Sätze. `de_stimmen.txt` und `de_alltag.txt` liegen Zeile für Zeile neben dem Original. Ohne Auswahl gilt die Sprache des Rechners. Test: `teil=sprache`.
- **Grafikstufen** (`guete.gd`): fein, mittel, grob oder von selbst nach gemessener Zeit der Grafikkarte.

## The Unpainted (3.0)
- **Sieben Striche:** Jeder Sieg verdient einen, ein zum ersten Mal besiegter Endmeister zwei (`verdient()` in `stimmen.gd`), gemalt wird in `gesicht.gd`. Mit ganzem Gesicht stehen hinter Raum 14 zwei Tore: The Unpainted oder heim. Der Lauf zählt dann schon als Sieg.
- **Leeres Papier:** `gemalt.gd` führt eine Maske mit 96×96 Feldern, `tusche.gdshader` zeigt davon Farbe oder Bleistift. Räume `skizze`, `linien`, `zelt`, `pult` aus `werkzeug/ungemalt.py`, Gegner **Entwurf** (`entwurf.gd`) wechselt bei halbem Leben Gestalt und Waffe.
- **The Shogun** (`shogun.gd`), Raum 18: Bei „Halt“ trifft er nur, wer sich bewegt. **The Painter** (`maler.gd`), Raum 19: zieht Striche quer durchs Bild, zeichnet Gegner und radiert den Boden aus.
- **Drei Enden:** `_drei_wege()` und `AUSGAENGE` in `lauf.gd`, Texte und Schlussbild in `ausklang.gd`. Das dritte geht erst, wenn alle sechs Werkzeuge den Ninja gut kennen (`vertraut()`).

## Unterwegs (3.0)
Begegnungen mit Entscheidung (`ereignis.gd`), Raumziele (`auftrag.gd`), der Dieb (`dieb.gd`), 22 versteckte Bilder (`bildrolle.gd`, gestellt mit `szene=aufnahme` in `tests/pruefung.gd`), die Rückseite des Papiers. Im Studio: Übungsraum gegen jeden bekannten Gegner (`uebung.gd`) und Laufchronik (`chronik.gd`).

## Das Studio, Begleiter, Haltungen (3.1)
**Studio:** Gebäude und Garten in `werkzeug/arena.py` (`werkstatt()`, Einzelstücke `st_*`), Leben darin in `scripts/atelier.gd`: begehbare Flächen (`FLAECHE`, statt des Kreises der Arenen), Waffenkammer, Statuen besiegter Meister (`MEISTER`), Wohnplätze der Begleiter (`GARTEN`), Ausbau gegen Pigment (`AUSBAU`, gespeichert in `Werk.studio`), Koto mit den Liedern der Meister (`klang.platte`). `scripts/strohmann.gd`: Übungspuppen, die Schaden zählen und nur in der Nähe als Gegner gelten. `scripts/waffenwahl.gd`: Seite je Waffe mit Bild (eigener SubViewport, Tuscherand aus `shader/waffenbild.gdshader`), Werten, beiden Haltungen, Umbauten und Preis.

**Stationen mit Gegenstand:** jede Stelle im Studio hat ihr Objekt (`_stationen()` in `werkzeug/arena.py`, bewegliche Teile `st_schal`, `st_eid`, `st_trommel`, `st_marke`, `st_bogen`, `st_quelle`). Nicht gekaufte Ausbauten zeigt eine Staffelei mit Entwurf (`st_plan`). Waffen wählt man nur noch an The Arms Book. Neu: The Picture Table (gefundene Bilder) und The Hot Spring (sagt, was noch fehlt, `Atelier.winke`).

**Kleidertruhe:** `scripts/tracht.gd` enthält alle Stücke (Gewand, Kopf, Schalschnitt, Stoff, Farbe) mit Preis oder nötiger Tat, `scripts/garderobe.gd` die Seite mit drehender Figur. Modelle `leib_*` und `hut_*` aus `ninja()` und `fuchskopf()` in `werkzeug/figuren.py`, zusammengesetzt von `Koerper.gewand`. Schalschnitte in `schal.gd` (`FORM`), bewegte Stoffe in `muster()` in `shader/tusche.gdshader` (Instanzwert `tuch`). Neue Kopfbedeckung: Modell, Eintrag in `tracht.gd` und Porträt `gesicht_ninja_NAME` über `szene=gesichter nur=ninja_NAME`. Anprobe im Bild: `szene=ort werk=1 truhe=0 kleid=mantel hut=horn schnitt=breit stoff=glut farbe=blut`.

**Gesten:** Steht der Ninja still, schüttelt er das Blut ab, rückt den Hut, reckt sich oder setzt sich (`ninja.gd _geste`). Gegner winken, drohen und weichen vor einem Finisher zurück (`samurai.gd _geste`, `szene=drohen`).

**Langbogen (4.2):** `bogen.gd` hält Zug, Pfeile, Treffer und das Bild in der Hand, `SPANN` in `ninja.gd` den Zustand. Ein Schuss ist ein `HIEB` mit dem Feld `pfeil`. Test: `bash tests/teil.sh bogen`, Bilder: `szene=bogen los=54`.

**Sonst neu:** sechste Waffe The Brush (`linien.gd`) und zweite Haltungen (`formen.gd`), Meister in neuer Fassung (`fassung.gd`), Begleiter (`begleiter.gd`), Bilderrätsel (`raetsel.gd`), Fotomodus (`foto.gd`). Jeder Meister hat mindestens zwei Abschnitte, und kein einzelner Hieb überspringt sie mehr (Test `phasen`).

**Profil:** `sicherung.gd` legt Kopien an, sichert in eine Datei und stellt wieder her. **Selbsterneuerung (nur Windows):** `auffrischung.gd` fragt die GitHub-Veröffentlichungen ab, prüft Größe und SHA-256 und tauscht `Sumi.exe` aus. Gibt es beim Start etwas Neues, fragt `angebot.gd` auf dem Titelbild (fette Zeilen der Veröffentlichung als „was ist neu“), „Later“ gilt bis zum nächsten Start. Ansehen: `szene=ort art=32 angebot=neu|laedt|fehler`. Das Paket muss `Sumi-windows.zip` heißen. Proben am fertigen Bau gehen mit `-- quelle=http://127.0.0.1:PORT/… hole=1`.

**Der Rand des Blattes (3.2):** Wahrzeichen des Studios ist das Titelbild, Tusche, Papier, rote Sonne. `shader/bodenbild.gdshader` malt den Kreis mit den Siegeln besiegter Meister auf den Hallenboden (`art` 0) und Sonne und Berge südlich des Gartens (`art` 1, mit jedem Ende ein Bergzug mehr), malgenommen, damit Schatten und Blut sichtbar bleiben. Neue Orte in `atelier.gd`: Tee für einen Lauf (`Werk.TEE`, eingelöst in `Lauf._tee`), Siegelschneider (`Werk.SIEGEL`), Tageszeit (`LAUNEN`, rückt nach jedem Lauf weiter), Wunschtafeln (`scripts/aushang.gd`, drei Aufträge gegen Pigment). Modelle: `_rand()`, `st_schirm`, `tor_pinsel` in `werkzeug/arena.py`.

**The Copybook (3.4):** `scripts/koennen.gd` enthält Stufen, Baum (`BAUM`), Wirkung (`w()`, 0 wo der Baum nicht gilt) und Speicherung, `scripts/uebungsheft.gd` die Seite. Übung kommt am Ende jedes Laufs (`verdient()`). Tagesrolle, Meisterprobe und Übungsraum laufen ohne Baum. Ältere Spielstände bekommen Übung aus ihrer Statistik, höchstens bis Stufe acht. Balanceläufe: `szene=durchlauf baum=12`. Test: Teil `koennen`.

**Progression (3.4):** `scripts/oeffnung.gd` enthält in `ALLE`, was ab welcher Stufe oder nach welchem Meister offen ist. `Atelier.messe()` schneidet die begehbaren Flächen zu, davor hängen Seile (`sperre`). Gilt nur für den normalen Lauf. Spielstände mit Läufen aus älteren Fassungen haben alles offen, in Prüfungen ist ebenfalls alles offen. Ansehen: `szene=ort werk=1 offen=3 vorher=1`. Test: Teil `oeffnung`.

**Garderobe (4.2):** Lange Reihen zeigen zehn Felder auf einmal (`_ab()`). Ziehen, Q/R oder der rechte Stick drehen die Figur, das Rad holt sie heran. Unterste Reihe: drei gemerkte Aufzüge (`Tracht.saetze`) und der Zufall. Ansehen: `szene=schrank kleid=kimono hut=krabbe von=-25`. Test: Teil `kleider`.

**Touch (4.2):** `scripts/finger.gd` legt einen gedachten Controller auf den Bildschirm und schickt dieselben Ereignisse wie ein echter. Im Kampf ist die Maus aus Berührungen abgeschaltet, in Menüs tippt man direkt. Auf kleinen Geräten beginnt das Spiel mit großer Schrift. Test: Teil `finger`.

**Zeiger (4.2):** `zeiger()` in `anzeige.gd` entscheidet, ob der echte Mauszeiger oder das Fadenkreuz zu sehen ist. Neue Seiten dort eintragen.

**Musik als Ogg (4.2):** Schleifen liegen als wav in `klang/roh` (Godot sieht den Ordner nicht), `python -X utf8 werkzeug/ogg.py` macht daraus `klang/*.ogg`. Nach `musik.py` oder `klang.py` laufen lassen.

**Duelle, Jäger, Mischung, Schatten, Stimmen (4.2):** `scripts/paar.gd`, `jagd.gd`, `mischung.gd`, `mitlauf.gd`, `stimme.gd`. Tests: Teile `duo`, `jagd`, `misch`, `schatten`, `kehle`. Patchnotes: `scripts/neues.gd`.

**Spirit (3.4):** `scripts/gefolge.gd` bewegt die kleinen Begleiter aus der Kleidertruhe, Modelle `ge_*` aus `werkzeug/funde.py`.

**Spielstand:** Windows `%APPDATA%\Godot\app_userdata\Sumi\sumi.cfg`, Sicherungen daneben in `sicherung`. Im Browser liegt er in der IndexedDB der Seite.

**Lost Things (3.4):** `scripts/funde.gd` listet zehn Dinge mit Besitz, Gebiet und Platz. `Lauf._fund()` legt nach einem gewonnenen Raum höchstens eins je Gebiet und Lauf aus, `_bringe()` gibt es zurück, die Szenen stehen in `texte/stimmen.txt` (Anlass `fund`), der Stand in `Fund.stand` (1 eingesteckt, 2 zurückgegeben). Übersicht: drittes Blatt im Logbuch (`chronik.gd`). Mit dem Napf wird die Katze fertig (`scripts/katze.gd`: liegt, sitzt, putzt sich, geht, folgt). Modelle: `werkzeug/funde.py`. Spatzen: `scripts/voegel.gd`. Gesten der Hauptfigur an Stationen: `Posen.gesten` und `Ninja.gebaerde()`, Ruhegesten der Bewohner: `Statist.GESTEN`. Test: Teil `funde`.

**Beschriftung im Studio:** keine schwebenden Zeichen und keine Kästen mehr. `anzeige.gd` zeichnet je Stelle ein kleines rotes Siegel (`_siegel`, grau: gesperrt, goldener Punkt: etwas Neues) und Name, Satz und Taste der nächsten Stelle als ruhige Zeile unten. Unter Text liegt nirgends mehr ein Punktraster.

**Härte (nach 3.2):** liegt etwa in der Mitte zwischen 3.0 und 3.1. Gegner haben weniger Leben, holen etwas später aus, zwei zugleich greifen erst später an, und die ersten Räume steigen sanfter an (`Lauf.haerte()`). Eine Wunde heilt, wer im Raum höchstens einen Treffer nimmt, zwei von drei Räumen füllen einen Kürbis. Alle Meister behalten ihre Phasen, mit weniger Leben je Phase (`_kraft` in `reiher.gd`). Gemessen mit 33 gleichen Läufen bei halber Parade: 6,5 statt 7,5 Treffer je 100 s Kampf, Median Raum 7 statt 5.

**Lauf fortsetzen (3.2):** `scripts/fortgang.gd` hält den Stand beim Betreten jedes Raums und beim Öffnen der Tore in `Werk.angefangen` fest, je Art des Laufs (Weg, Tagesrolle, endlose Rolle, Meister) einen. Raum, Zufall, Waffe, Schwüre und Begleiter sind dabei, ein unfertiger Kampf beginnt von vorn. Gelöscht wird beim Tod und beim Sieg. Was aus der Datei kommt, prüft `stimmt()`, Unpassendes wird verworfen. Weiter geht es über „Continue“ im Titel oder über „Where You Left Off“ im Studio (nur der normale Weg). Testteil `fort`, schreibt in `web/zwischen/leer_fort`.

## Farbe
Jade = du (Schal, Parade, Siegel), Blau = Angriff, den man pariert, Gold = Angriff, dem man ausweicht, Rot = nur Blut. Jeder Schauplatz hat einen eigenen Klang aus Licht, Schatten, Laub und Leuchtlinien (`FARBEN` in `spiel.gd`). Die Linien im Boden rechnet `tusche.gdshader`, die Talismane `talisman.gdshader`, die Sprengung `siegel.gdshader`. Farbwerte im Skript sind linear.

## Ein Lauf
Raum leeren, eine von drei Gaben wählen (Klick, 1 bis 3 oder Stick und Schlag), durch eines der Tore gehen. Das Zeichen über dem Tor zeigt, was dort wartet: 刀 Blade, 風 Wind, 光 Seal, 血 Blood, 心 Heart (Schule der nächsten Gabe), 休 Rast, 鬼 härterer Raum mit zwei Gaben, 店 Händler, 決 Duell, 呪 schwarzer Schrein (Macht gegen Fluch), 王 die Burg, 水 das Dorf, 鐘 die Glocke als letzter Raum. Jeder geschaffte Raum heilt ein Leben und füllt eine Flasche. Nach dem Tod beginnt alles von vorn, Freischaltungen, Taten und Rekorde bleiben (`user://sumi.cfg`).

**Gespräche (2.1):** Alle Zeilen stehen in `texte/stimmen.txt`, der Aufbau ist oben in der Datei erklärt. `scripts/stimmen.gd` liest sie und merkt sich, was war (Abschnitt „stimmen“ im Spielstand), `gespraech.gd` zeigt sie, `gesicht.gd` malt die Striche. `tests/… teil=stimmen` spielt viele Spielerleben im Zeitraffer und meldet jede Zeile, die niemand zu hören bekäme.

**Vier Plätze (2.2, seit 4.2 ohne Wurfnadel):** Schlag, Parade, Dash und Siegel fassen je eine Gabe. Jeder der sechs Meister hat für jeden Platz eine (`Platz.WO`), eine neue tauscht die alte aus und behält deren Rang. Jeder Meister hinterlässt einen Zustand: Torn, Smudged, Marked, Bleeding, Folded, Pinned. Dazu 15 Paar-Gaben, eine je Meisterpaar. Wirkungen in `scripts/platz.gd`, Vergleich im Dauerkampf: `bash tests/mess.sh "1 2 3" - wucht:2 l_nadel:2`, einzelne Prüfung: `bash tests/teil.sh platz`.

**Umbauten (2.2):** Nach The Heron und The Shade gilt die letzte Wahl der Waffe, höchstens zwei je Lauf, fünf Möglichkeiten je Waffe. Wirkungen in `scripts/umbau.gd`, Vergleich: `WAFFE=nodachi bash tests/mess.sh "1 2 3" - u_wurf:1`, Prüfung: `bash tests/teil.sh umbau`.

**Zerstörbare Welt (nach 2.2):** Bambus, Kiefern, Kisten, Fässer, Zäune, Grabsteine, Laternen, Töpfe, Regale und mehr (rund 600 Dinge in elf Räumen) gehen durch Hiebe, Siegel, Sicheln und Gegnerangriffe kaputt. Stein hält zwei, eine Kiefer vier Hiebe aus. In `werkzeug/arena.py` meldet jede Baufunktion über `ding` oder `@als`, welche Punkte des Raumnetzes ihr gehören (`dinge` im Kopf der .bin); `scripts/welt.gd` verschiebt genau diese Punkte und lässt Stücke fallen. Beim nächsten Betreten ist alles wieder ganz. Mauern, Häuser, Torii und Felsen bleiben fest. Prüfung: `bash tests/teil.sh welt`, Bild: `bash tests/ort.sh <<< "name=x szene=platz was=welt:hain:bambus bilder=72,110"`. Klänge dazu: `klang.py -- welt`.

**Netsuke (2.3):** zwölf Anhänger in `scripts/netsuke.gd`, einer je Lauf, gewählt an The Cord Box im Studio, drei Ränge durch getragene Räume. **Bedienung (2.3):** `scripts/tasten.gd` hält die freie Belegung, `einst.gd` Schriftgröße und Hilfen (Tempo, Paradefenster, Steady hand: ein Teil der Treffer kostet nichts).

**Übersicht und Übung (2.1):** `scripts/rolle.gd` zeigt auf Tab Weg und Gaben, `scripts/schule.gd` ist die Übung in acht Schritten.

**Werkstatt und Prüfungen:** `scripts/werk.gd` enthält Freischaltungen (`WERKE`, bezahlt mit Pigment), Schwüre, Schals und Taten. `modus` in `lauf.gd` schaltet um: `tag` (Daily Scroll, täglich gleich für alle), `bosse` (Trial of Masters), `rolle` (The Long Scroll, ohne Ende), `werk` (The Studio).

## Titel, Übung, Einstellungen
- Titelbild mit Begin (führt ins Studio, beim allerersten Start in die Übung), Straight In, Trials (Tageslauf, Meister, endlose Rolle, Übung gegen jeden der drei Meister), Settings, Quit: `scripts/titel.gd`, Schriftzug `texturen/titel.png`, `shader/schriftzug.gdshader`
- Einstellungen (Musik, Effekte, Wackeln, Blitze, Vollbild, Pergament, Bewegungen): `scripts/einst.gd`, gespeichert in `user://einstellungen.cfg`. Wackeln regelt auch die Vibration des Controllers
- Tod und Sieg: `scripts/endseite.gd`

## Musik und Klang
`werkzeug/musik.py` rechnet alle Stücke (`-- kampf`, `boss`, `reiher`, `titel`, `natur`), `scripts/klang.gd` mischt: Im Lauf kommen mit der Kampfstärke Schichten dazu, beim Boss eine je Phase. Dazu Ortsgeräusche je Schauplatz und Effekte, die von links oder rechts kommen.

## Schauplätze
`ORTE` in `spiel.gd`: Lampenlicht, Regen, schwebende Punkte. Lampen und Feuer trägt `werkzeug/arena.py` mit `licht()` ein (höchstens 16 je Raum). Moos, Pfützen, Ringe und das Wappen im Burghof malt `tusche.gdshader`, dazu `regen.gdshader` und `glimm.gdshader`.

## Aufbau
- `werkzeug/*.py`: erzeugt Modelle, Arena, Texturen, Schriftzeichen und Klänge mit Blender 5.3: `blender -b --factory-startup -P werkzeug/figuren.py` (ebenso `arena`, `texturen`, `klang`). In `figuren.py` baut `straehne` alles Spitze (Haar, Federn, Hörner), `stufen` die Plattenrüstung, `bahn` Stoff am Gürtel, `strich` malt Augen und Zeichnung auf Gesichter und Masken
- `scripts/einblendung.gd`, `shader/einblendung.gdshader`: Manga-Streifen beim Finisher. Beim letzten Gegner eines Raums oben der Ninja und unten der Gegner, sonst ein kleines Bild rechts oben, abwechselnd Gegner und Ninja. Beim Schnitt wird das Bild des Gegners mit zerteilt
- `werkzeug/gesichter.gd`: backt die Nahaufnahmen aus den Modellen nach `texturen/gesicht_*.png`. Nach Änderungen an den Köpfen neu backen: `bash tests/bild.sh 30 szene=gesichter` (`nur=gabe`, `nur=menue` oder `nur=gesicht_` backt nur diesen Teil, dazu kommen `gabe_*.png` und `menue.png`), dann Godot einmal mit `--headless --import` starten
- `scripts/posen.gd`: alle Haltungen und Schläge als Zahlen, `koerper.gd` löst sie per IK. Hier wird am Kampfgefühl gedreht. Das Nachschwingen (Federn je Körperteil) steht in `folge()` in `koerper.gd`.
- `scripts/bewegung.gd`: spielt aufgenommene Bewegungen ab (Ninja: Laufen, Combo, Iai, Treffer, Tod. Samurai: Gehen, Laufen, beide Schläge, Treffer, Abprall), im Menü unter „Motion“ umschaltbar. Welche Stelle der Aufnahme wann im Spiel läuft, steht in `PLAN`. `node werkzeug/bewegung.mjs` rechnet sie aus `werkzeug/quellen/` um (Universal Animation Library 1 und 2 von Quaternius, CC0)
- `scripts/finisher.gd`: zweiundzwanzig Finisher als Daten, `waffe` = nur mit dieser Waffe, `mag` = mit ihr öfter (Wege, Haltungen beider Figuren, Hiebe, Blut, Schnittebenen, Zeiten)
- `scripts/schnitt.gd`: zerteilt Figuren entlang einer oder mehrerer Ebenen im Hintergrund, `blut.gd`: Blutkarte (4096²), Tropfen, Fontänen
- `shader/tusche.gdshader`: flache Töne mit harter Schattenkante, Rasterpunkte am Schattenrand, Glanz und Lichtkante auf Figuren, ziehende Wolkenschatten. `hieb.gdshader`: Sichel mit glühendem Kern, `bluete.gdshader`: treibende Blütenblätter
- Werte über 1 leuchten (Glow in `spiel.gd`). Farben im Shader deshalb immer nach unten auf 0 begrenzen, ungültige Zahlen werden sonst zu weißen Flecken. Gerechnet wird bei 1080 Zeilen 1,5-fach aufgelöst (`_fein`), mit `fein=1` abschaltbar
- `shader/papier.gdshader`: Konturen, Papier, Nebel, Lichtbahnen, Tempolinien und der helle Saum um lebende Figuren (Kennung über die Rauheit: ab 0,5 = lebt)
- `scripts/spiel.gd`: Treffer, Trefferstopp, Kamera
- `scripts/lauf.gd`: Ablauf eines Laufs, Räume, Tore, Gaben (`GABEN`), Wellen und Schwierigkeit (`haerte()`), `scripts/wahl.gd`: Kartenwahl, abgelehnte Karten werden zerschnitten
- `scripts/menue.gd`, `shader/seite.gdshader`: Menü als Manga-Seite. `karte2d`, `kartenschnitt`, `schleier` und `muster.gdshaderinc` gehören zu den Karten
- `werkzeug/arena.py`: alle Räume, einzeln mit `-P werkzeug/arena.py -- hain` (schrein, hain, graeber, garten, burg, tor)
- Nach einer neuen `class_name` einmal `Godot --headless --path . --import`

## Browserfassung
- `bash web/bauen.sh` baut nach `web/seite` (rund 100 MB, das Spielpaket in Stücken unter 25 MB), `node web/dienen.mjs` zeigt die Seite auf Port 8437. `web/packen.py` macht aus 110 MB Modellen 6 MB (16-Bit-Punkte als Unterschiede), `web/quelle/entpacken.js` stellt sie beim Laden wieder her.
- Der Browser rechnet mit Godots Compatibility-Renderer. Dem fehlt das Normalenbild für die Konturen, deshalb zeichnet eine zweite Kamera eines (`_lagebild()` in `spiel.gd`, `shader/lage.gdshaderinc`). Unbeleuchtete Shader enden mit `ALBEDO = zeige(ALBEDO);`, sonst sind sie im Browser zu dunkel. Vorab ansehen ohne Browser: `RM=gl_compatibility bash tests/bild.sh …`
- `web/quelle/shader.bin` enthält die Shaderprogramme, die die Seite während des Ladens parallel übersetzt (Start 5 statt 12 Sekunden). Nach größeren Änderungen an Shadern oder Licht: `bash web/bauen.sh Probe`, `node web/dienen.mjs web/zwischen/probe 8438`, `node web/shader.mjs`
- Prüfen: `node tests/browser.mjs` (Chrome ohne Fenster, `--ablauf`, `--js`, `--bild`), `node tests/firefox.mjs`
- Windows: `bash web/windows.sh`. Veröffentlichen: `web/cloudflare.mjs`

## Tests
- `bash tests/pruef.sh`: Übersetzungsfehler, `bash tests/alle.sh`: Eingaben und Dauerläufe ohne Bild, `bash tests/kopf.sh <<< "ab=14 saat=1 parade=.8 waffe=kodachi"`: einzelne Läufe ohne Bild, je Zeile einer
- `bash tests/neu.sh name S|B|D|H was "bilder"`: einzelne Schläge der neuen Gegner und der Reiherin, dazu die Szenen `neu`, `kunst` (`kunst=bersten,bannen,faden`), `reiher` (`phase=2`)
- `bash tests/bild.sh 40 szene=kampf bilder=300,480 name=x`: Bilder nach `bilder/`, unsichtbar und stumm (Szenen: siegel = Siegel, Stoß und Feger, schlag mit `was=hoch,quer,stich,feger` = Ausholen im Spielblick, karten mit `karten=a,b,c`, pause mit `fokus=2`, figuren = alle Figuren von allen Seiten, mit `dreh=1` als Drehbühne, kampf, iai, tod, posen, nah, lauf, durchlauf = ganzer Lauf, `parade=.6` und `block=.6` = wie gut der Prüfspieler abwehrt, `ab=8 boss=1` = nur der Boss, mit `phase=2` oder `3` schneller zu dieser Phase, angriff mit `was=welle,linien phase=1` = einzelne Bossangriffe, bossende = letzter Finisher, bossneu = Prüfung der Phasenwechsel, `sicht=1` = wie oft der Boss aus dem Bild gerät, boss = Figur und Haltungen, finisher = alle acht nacheinander, mit `gross=1` in der nahen Kamera, parade, probe = Bewegungen aus der Nähe, mit `alt=1` die von Hand gebauten, laufprobe = Laufen aus der Nähe, misst das Rutschen der Füße, samprobe = Samurai aus der Nähe, schau = Karten und Tore eines Raums mit `raum=hain`)
