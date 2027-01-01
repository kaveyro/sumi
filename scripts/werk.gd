class_name Werk
# Was ueber die Laeufe hinweg bleibt: Farbpulver (Pigment), Freischaltungen, Waffe, Schal, Schwuere und Taten. Liegt neben den Rekorden in derselben Datei.
# Freigeschaltet werden Moeglichkeiten, keine Zahlenwerte: Koennen soll gewinnen, nicht Ausdauer.
const DATEI := "user://sumi.cfg"

# Waffe: folge = Hiebe der Kette, tempo, weite, schaden, wucht, fenster (Paradezeit), bruch (Haltung, die ein geblockter Hieb kostet), zwei = zweite Klinge links, hand = beide Haende am Griff
const WAFFEN := {
	"katana": {"name": "Katana", "zeile": "Balanced. The widest window to deflect.", "netz": "katana", "folge": ["h1", "h2", "h3"], "tempo": 1., "weite": 1., "schaden": 1., "wucht": 1., "fenster": 1., "bruch": 1., "mass": 1., "zwei": false, "hand": 0., "zeichen": 16},
	"nodachi": {"name": "Nodachi", "zeile": "Slow and huge. Cuts through groups and crushes a raised guard.", "netz": "nodachi", "folge": ["h1", "h2", "h3"], "tempo": .74, "weite": 1.34, "schaden": 1.7, "wucht": 1.6, "fenster": .8, "bruch": 2.1, "mass": 1., "zwei": false, "hand": 1., "zeichen": 12},
	"kodachi": {"name": "Twin Kodachi", "zeile": "Five fast cuts, close up. A finisher gives your dash back.", "netz": "kodachi", "folge": ["h1", "h2", "h1", "h2", "h3"], "tempo": 1.36, "weite": .84, "schaden": .64, "wucht": .7, "fenster": .9, "bruch": .8, "mass": 1., "zwei": true, "hand": 0., "zeichen": 47}}

# Schal: Farbe (linear) und wie man ihn bekommt. Tat = Kennung in TATEN, leer = von Anfang an
const SCHALE := {
	"jade": ["Jade", Vector3(.1, .85, .6), ""], "blut": ["Crimson", Vector3(.85, .03, .05), "hundert"], "gold": ["Gold", Vector3(1., .5, .04), "tor"], "nacht": ["Moonlight", Vector3(.42, .34, 1.), "reiher"],
	"tief": ["Deep Water", Vector3(.02, .32, .8), "glocke"], "glut": ["Ember", Vector3(1., .2, .02), "schwur"], "papier": ["Unpainted", Vector3(.8, .78, .74), "rein"]}

# Freischaltungen in der Werkstatt: [Name, Erklaerung, Preis, Voraussetzung]
const WERKE := {
	"nodachi": ["Nodachi", "A second weapon: slow, huge, crushes a raised guard.", 30, ""],
	"kodachi": ["Twin Kodachi", "A third weapon: five fast cuts from close range.", 60, "nodachi"],
	"nadeln": ["Folded Steel", "Five more gifts for your throwing needles enter the scroll.", 25, ""],
	"paare": ["Paired Arts", "Gifts born from two schools at once enter the scroll.", 45, ""],
	"blick": ["Second Glance", "Once per region, redraw the cards you are offered.", 35, ""],
	"laden": ["The Long Shelf", "The Ink Seller lays out two more wares.", 30, ""],
	"fluch": ["The Black Shrine", "Shrines appear that trade power for a curse.", 40, ""],
	"anfang": ["First Stroke", "Choose a gift before the first room.", 70, "blick"],
	"rolle": ["The Long Scroll", "A trial without end. How far does the paper reach?", 50, ""]}

# Schwuere: machen den Weg haerter, jeder bringt ein Fuenftel mehr Pigment
const SCHWUERE := {
	"zaeh": ["Thick Ink", "Foes have a third more life."], "schnell": ["Swift Steel", "Foes draw their blades faster."], "durst": ["Dry Gourd", "You carry a single drink."],
	"gnadenlos": ["No Mercy", "Every blow costs one more wound."], "menge": ["Crowded Road", "One more foe in every fight."], "blind": ["Blind Choice", "Only two cards to choose from."]}

# Taten: [Name, was zu tun ist]
const TATEN := {
	"erste": ["First Stroke", "Clear a room."], "reiher": ["Still Water", "Defeat The Heron."], "tor": ["Gate Crasher", "Defeat the Gatekeeper."], "glocke": ["Silence", "Defeat The Drowned Bell."],
	"parade10": ["Ten Bells", "Deflect ten blows without being hit."], "kette": ["Unbroken Line", "Reach a chain of 30."], "rein": ["Clean Paper", "Clear a region's boss without being hit in the duel."], "hundert": ["Red Brush", "Slay a hundred foes in all."],
	"tausend": ["A Thousand Strokes", "Slay a thousand foes in all."], "nodachi": ["Heavy Hand", "Win a boss duel with the Nodachi."], "kodachi": ["Two Hands", "Win a boss duel with the Twin Kodachi."], "schwur": ["Oathkeeper", "Defeat the Gatekeeper with three vows."],
	"alle": ["Six Oaths", "Defeat the Gatekeeper with all six vows."], "reich": ["Heavy Purse", "Carry 150 mon at once."], "fluch": ["Black Ink", "Beat a boss while cursed."], "pfeil": ["Return to Sender", "Slay a foe with their own arrow."],
	"bosse": ["Three Doors", "Finish the Trial of Masters."], "tag": ["Today's Page", "Finish a Daily Scroll."], "weit": ["Past the Edge", "Reach room 20 of the Long Scroll."], "trocken": ["Dry Lips", "Defeat the Gatekeeper without a drink."]}

static var pigment := 0; static var hat := {}; static var taten := {}; static var schwur := {}; static var waffe := "katana"; static var schal := "jade"; static var summe := {"tote": 0, "paraden": 0, "finisher": 0}; static var beste := {"tag": "", "tagRaum": 0, "rolle": 0, "bosse": 0.}; static var fest := false; static var frisch: Array[String] = []

static func lade(pruefung: bool) -> void:
	fest = pruefung; pigment = 0; hat = {}; taten = {}; schwur = {}; waffe = "katana"; schal = "jade"; frisch = []; Netsuke.raeume = {}; Netsuke.haengt = ""; if fest: return
	var c := ConfigFile.new(); if c.load(DATEI) != OK: return
	pigment = int(c.get_value("werk", "pigment", 0)); waffe = str(c.get_value("werk", "waffe", "katana")); schal = str(c.get_value("werk", "schal", "jade"))
	for x: String in c.get_value("werk", "hat", []): if WERKE.has(x): hat[x] = true
	for x: String in c.get_value("werk", "taten", []): if TATEN.has(x): taten[x] = true
	for x: String in c.get_value("werk", "schwur", []): if SCHWUERE.has(x): schwur[x] = true
	var nr: Dictionary = c.get_value("netsuke", "raeume", {}); for x: String in nr: if Netsuke.WERT.has(x): Netsuke.raeume[x] = int(nr[x])
	Netsuke.haengt = str(c.get_value("netsuke", "haengt", "")); if not Netsuke.WERT.has(Netsuke.haengt): Netsuke.haengt = ""
	for k: String in summe: summe[k] = int(c.get_value("summe", k, 0))
	for k: String in beste: beste[k] = c.get_value("beste", k, beste[k])
	if not darf(waffe): waffe = "katana"
	if not SCHALE.has(schal) or not traegt(schal): schal = "jade"
static func sichere() -> void:
	if fest: return
	var c := ConfigFile.new(); c.load(DATEI); c.set_value("werk", "pigment", pigment); c.set_value("werk", "waffe", waffe); c.set_value("werk", "schal", schal); c.set_value("werk", "hat", hat.keys()); c.set_value("werk", "taten", taten.keys()); c.set_value("werk", "schwur", schwur.keys())
	c.set_value("netsuke", "raeume", Netsuke.raeume); c.set_value("netsuke", "haengt", Netsuke.haengt)
	for k: String in summe: c.set_value("summe", k, summe[k])
	for k: String in beste: c.set_value("beste", k, beste[k])
	c.save(DATEI)

static func darf(w: String) -> bool: return w == "katana" or hat.has(w)
static func traegt(s: String) -> bool: return SCHALE[s][2] == "" or taten.has(SCHALE[s][2])
static func kaufbar(w: String) -> bool: return not hat.has(w) and pigment >= int(WERKE[w][2]) and (WERKE[w][3] == "" or hat.has(WERKE[w][3]))
static func kaufe(w: String) -> bool:
	if not kaufbar(w): return false
	pigment -= int(WERKE[w][2]); hat[w] = true; if WAFFEN.has(w): waffe = w
	sichere(); return true
# Eine Tat gilt sofort, das Pigment dafuer gibt es dazu. true = eben erst geschafft
static func tat(n: String) -> bool:
	if taten.has(n): return false
	taten[n] = true; pigment += 8; frisch.append(n); sichere(); return true
static func faktor() -> float: return 1. + .2 * schwur.size()
