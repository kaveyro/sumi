class_name Werk
# Was ueber die Laeufe hinweg bleibt: Farbpulver (Pigment), Freischaltungen, Waffe, Schal, Schwuere und Taten. Liegt neben den Rekorden in derselben Datei.
# Freigeschaltet werden Moeglichkeiten, keine Zahlenwerte: Koennen soll gewinnen, nicht Ausdauer.
const DATEI := "user://sumi.cfg"

# Waffe: folge = Hiebe der Kette, tempo, weite, schaden, wucht, fenster (Paradezeit), bruch (Haltung, die ein geblockter Hieb kostet), zwei = zweite Klinge links, hand = beide Haende am Griff
const WAFFEN := {
	"katana": {"name": "Katana", "zeile": "Balanced. The widest window to deflect.", "netz": "katana", "folge": ["h1", "h2", "h3"], "tempo": 1., "weite": 1., "schaden": 1., "wucht": 1., "fenster": 1., "bruch": 1., "mass": 1., "zwei": false, "hand": 0., "zeichen": 16},
	"nodachi": {"name": "Nodachi", "zeile": "Slow and huge. Cuts through groups and crushes a raised guard.", "netz": "nodachi", "folge": ["h1", "h2", "h3"], "tempo": .74, "weite": 1.34, "schaden": 1.7, "wucht": 1.6, "fenster": .8, "bruch": 2.1, "mass": 1., "zwei": false, "hand": 1., "zeichen": 12},
	"kodachi": {"name": "Twin Kodachi", "zeile": "Five fast cuts, close up. A finisher gives your dash back.", "netz": "kodachi", "folge": ["h1", "h2", "h1", "h2", "h3"], "tempo": 1.36, "weite": .84, "schaden": .64, "wucht": .7, "fenster": .9, "bruch": .8, "mass": 1., "zwei": true, "hand": 0., "zeichen": 47},
	"kusarigama": {"name": "Kusarigama", "zeile": "Sickle and chain. Strikes from afar, the last blow hooks past a guard and drags foes to you.", "netz": "sichel", "folge": ["h1", "h2", "h3"], "tempo": .9, "weite": 1.72, "schaden": .84, "wucht": .5, "fenster": .85, "bruch": .9, "mass": 1., "zwei": false, "hand": 0., "zeichen": 49},
	"faecher": {"name": "War Fan", "zeile": "Light and quick. Every stroke fans arrows back, and the last one throws the fan.", "netz": "faecher", "folge": ["h1", "h2", "h3"], "tempo": 1.2, "weite": .9, "schaden": .74, "wucht": .9, "fenster": 1.1, "bruch": .8, "mass": .86, "zwei": false, "hand": 0., "zeichen": 54},
	"pinsel": {"name": "The Brush", "zeile": "Your strokes stay in the air. They cut whoever walks into them and stop what flies.", "netz": "malpinsel", "folge": ["h1", "h2", "zug"], "tempo": .92, "weite": 1.06, "schaden": .74, "wucht": .8, "fenster": .95, "bruch": .9, "mass": .8, "zwei": false, "hand": 1., "zeichen": 17}}

# Schal: Farbe (linear) und wie man ihn bekommt. Tat = Kennung in TATEN, leer = von Anfang an
const SCHALE := {
	"jade": ["Jade", Vector3(.1, .85, .6), ""], "blut": ["Crimson", Vector3(.85, .03, .05), "hundert"], "gold": ["Gold", Vector3(1., .5, .04), "tor"], "nacht": ["Moonlight", Vector3(.42, .34, 1.), "reiher"],
	"tief": ["Deep Water", Vector3(.02, .32, .8), "glocke"], "glut": ["Ember", Vector3(1., .2, .02), "schwur"], "schnee": ["First Snow", Vector3(.62, .84, 1.), "weiss"], "buehne": ["Stage Red", Vector3(.62, .01, .1), "spieler"], "glutrot": ["Cinder", Vector3(1., .42, .05), "archivar"], "hoflila": ["Court Violet", Vector3(.3, .1, .85), "regent"], "salz": ["Lantern Gold", Vector3(.95, .5, .06), "faehrmann"], "papier": ["Unpainted", Vector3(.8, .78, .74), "rein"], "herz": ["His Red", Vector3(.5, .0, .01), "maler"], "sonne": ["Halted Sun", Vector3(1., .62, .1), "shogun"], "asche": ["Ash", Vector3(.2, .19, .2), "sprosse6"], "gluehend": ["White Heat", Vector3(1., .42, .2), "sprosse10"], "eid": ["Oathblood", Vector3(.3, .0, .09), "sprosse14"], "tusche": ["Last Ink", Vector3(.02, .02, .025), "drei"], "sonntag": ["Sunday Violet", Vector3(.5, .08, .62), "woche2"], "moos": ["Hunter's Moss", Vector3(.3, .48, .04), "umgedreht"], "pfuetze": ["Two Roads", Vector3(.05, .62, .95), "misch5"], "rosa": ["Table for Two", Vector3(.95, .22, .45), "duo1"]}

# Freischaltungen in der Werkstatt: [Name, Erklaerung, Preis, Voraussetzung]
const WERKE := {
	"nodachi": ["Nodachi", "A second weapon: slow, huge, crushes a raised guard.", 30, ""],
	"kodachi": ["Twin Kodachi", "A third weapon: five fast cuts from close range.", 80, "nodachi"],
	"kusarigama": ["Kusarigama", "A fourth weapon: a sickle on a long chain that drags foes in.", 140, "kodachi"],
	"faecher": ["War Fan", "A fifth weapon: an iron fan that sends arrows home.", 200, "kusarigama"],
	"pinsel": ["The Brush", "A sixth weapon: what you paint stays standing in the air.", 280, "maler"],
	"stern": ["Throwing Star", "For your sleeve: leaps from foe to foe and comes home.", 40, ""],
	"bogen": ["Short Bow", "For your back: draw it on the run, and let one arrow take a whole row.", 110, "stern"],
	"paare": ["Paired Arts", "Gifts born from two schools at once enter the scroll.", 60, ""],
	"blick": ["Second Glance", "Once per region, redraw the cards you are offered.", 35, ""],
	"laden": ["The Long Shelf", "The Ink Seller lays out two more wares.", 30, ""],
	"fluch": ["The Black Shrine", "Shrines appear that trade power for a curse.", 55, ""],
	"anfang": ["First Stroke", "Choose a gift before the first room.", 120, "blick"],
	"rolle": ["The Long Scroll", "A trial without end. How far does the paper reach?", 60, ""],
	"blatt1": ["Loose Sheet I", "Five new gifts on the road: Second Wind, Notch, Afterglow, Salt, Warm Bowl.", 80, ""],
	"blatt2": ["Loose Sheet II", "Five more: Wake, Curtain Call, Tight Weave, Blood Ink, Bitter Tea.", 120, "blatt1"],
	"blatt3": ["Loose Sheet III", "Five more: Forked Stroke, Red Harvest, Long Memory, Whirl, Puppet Strings.", 170, "blatt2"],
	"blatt4": ["Loose Sheet IV", "The last five: Echoing Steel, Last Rites, Gilded, Thousand Stitches, Open Letter.", 230, "blatt3"]}

# Schwuere: machen den Weg haerter, jeder bringt ein Fuenftel mehr Pigment
const SCHWUERE := {
	"zaeh": ["Thick Ink", "Foes have a third more life."], "schnell": ["Swift Steel", "Foes draw their blades faster."], "durst": ["Dry Gourd", "You carry a single drink."],
	"gnadenlos": ["No Mercy", "Every blow costs one more wound."], "menge": ["Crowded Road", "One more foe in every fight."], "blind": ["Blind Choice", "Only two cards to choose from."],
	"groll": ["Old Grudges", "Every master you have beaten returns in another guise."], "rastlos": ["No Rest", "Clearing a room heals nothing."], "leer": ["Dry Brush", "You enter every room without ink."], "stumpf": ["Slow Hands", "Your window to deflect is a quarter shorter."],
	"helme": ["Named Men", "The first foe of every wave only falls to a finisher."], "atem": ["Last Breath", "The fallen send out a golden ring. Dash through it."], "enge": ["Narrow Road", "One gate fewer to choose from."], "meute": ["Bad Manners", "One more foe may strike at the same time."]}
const SCHWUR_ALT := 6      # die ersten sechs stehen gleich da, der Rest nach dem ersten Sieg ueber einen Endmeister
static func schwoerbar(w: String) -> bool: return SCHWUERE.keys().find(w) < SCHWUR_ALT or Lauf.ENDMEISTER.any(func(x: String) -> bool: return taten.has(x))
# Die Leiter: wer einen Lauf mit so vielen Schwueren gewinnt
const LEITER := {3: "sprosse3", 6: "sprosse6", 10: "sprosse10", 14: "sprosse14"}

# Taten: [Name, was zu tun ist]
const TATEN := {
	"erste": ["First Stroke", "Clear a room."], "reiher": ["Still Water", "Defeat The Heron."], "tor": ["Gate Crasher", "Defeat the Gatekeeper."], "glocke": ["Silence", "Defeat The Drowned Bell."], "weiss": ["Blank Page", "Defeat The Pale Twin."], "spieler": ["Cut Strings", "Defeat The Puppeteer."], "archivar": ["Overdue", "Defeat The Archivist."], "vierwege": ["Four Roads", "Reach the end of the village, the pass, the theatre and the library."], "regent": ["Bare Faced", "Defeat The Faceless Regent."], "fuenfwege": ["Five Roads", "Reach the end of the court as well."], "faehrmann": ["Paid in Full", "Defeat The Ferryman."], "sechswege": ["Every Road", "Reach the end of all six roads."], "shogun": ["At Ease", "Defeat The Shogun."], "maler": ["Brush Down", "Bring The Painter to his knees."], "vollendet": ["The Last Stroke", "Finish the scroll."], "offen": ["Left Open", "Leave the scroll unfinished."], "weiter": ["Whose Hand", "Take the brush."], "drei": ["Three Endings", "See what becomes of the scroll, every way it can go."],
	"daemon": ["Thin Skin", "Let the ink demon out."], "parade10": ["Ten Bells", "Deflect ten blows without being hit."], "kette": ["Unbroken Line", "Reach a chain of 30."], "rein": ["Clean Paper", "Clear a region's boss without being hit in the duel."], "hundert": ["Red Brush", "Slay a hundred foes in all."],
	"tausend": ["A Thousand Strokes", "Slay a thousand foes in all."], "katana": ["Plain Steel", "Win a boss duel with the Katana."], "pinsel": ["In Your Own Hand", "Win a boss duel with The Brush."], "fern": ["From Over There", "Slay 25 foes from afar in one run."], "nodachi": ["Heavy Hand", "Win a boss duel with the Nodachi."], "kodachi": ["Two Hands", "Win a boss duel with the Twin Kodachi."], "kusarigama": ["Long Arm", "Win a boss duel with the Kusarigama."], "faecher": ["Fresh Air", "Win a boss duel with the War Fan."], "dreiwege": ["Every Road", "Defeat the masters of all three roads."], "beide": ["Both Roads", "Silence the Bell and the Pale Twin."], "schwur": ["Oathkeeper", "Defeat the Gatekeeper with three vows."],
	"alle": ["Six Oaths", "Defeat the Gatekeeper with six vows."], "fassungen": ["Old Faces, New Ink", "Defeat six masters in their second guise."], "sprosse3": ["A Promise", "Win a run with three vows."], "sprosse6": ["A Burden", "Win a run with six vows."], "sprosse10": ["A Penance", "Win a run with ten vows."], "sprosse14": ["Nothing Left to Swear", "Win a run with all fourteen vows."], "reich": ["Heavy Purse", "Carry 150 mon at once."], "fluch": ["Black Ink", "Beat a boss while cursed."], "pfeil": ["Return to Sender", "Slay a foe with their own arrow."],
	"bosse": ["Three Doors", "Finish the Trial of Masters."], "gejagt": ["The Hunter, Hunted", "Fell the master who follows you."], "umgedreht": ["Turned Around", "Fell the hunter in the first room it finds you."], "misch1": ["Wet Paint", "Clear a room where two roads have run together."], "misch5": ["One Big Puddle", "See every road turn up on another."], "duo1": ["Outnumbered", "Beat a pair of masters in Two at Once."], "duo5": ["A Full Table", "Beat all five pairs in Two at Once."], "tag": ["Today's Page", "Finish a Daily Scroll."], "woche1": ["Seven Days", "Finish a Weekly Scroll."], "woche2": ["A Fortnight", "Finish the Weekly Scroll in two different weeks."], "woche3": ["Three Sundays", "Finish the Weekly Scroll in three different weeks."], "weit": ["Past the Edge", "Reach room 20 of the Long Scroll."], "auftrag": ["More Than Killing", "Fulfil four room tasks in one run."], "rollen": ["The Collector", "Find eight hidden pictures."], "rueckseite": ["The Other Side", "Find a way behind the paper."],
	"stufe10": ["Ink on Your Sleeves", "Reach level 10 in the Copybook."], "stufe30": ["The Copybook Is Full", "Reach level 30 in the Copybook."],
	"fund": ["Lost and Found", "Bring somebody in the Studio what they are missing."], "allefunde": ["Everything in Its Place", "Return all ten lost things."], "erinnert": ["What He Kept", "Play a memory behind the folding screen."], "alleerinnert": ["Where He Kept It", "Play all six memories."],
	"freund": ["Good Company", "Help somebody on the road."], "freunde": ["Nobody Walks Alone", "Win the friendship of all six companions."],
	"raetsel": ["Read the Back", "Understand one of his sentences, and do as it says."], "alleraetsel": ["Every Word of It", "Solve every picture riddle."],
	"zuzweit": ["Two Brushes", "Strike a broken foe together."],
	"zweisiegel": ["Two Stamps", "Set off one seal with another."],
	"abgerechnet": ["Settled", "Take back what somebody carried off."],
	"trocken": ["Dry Lips", "Defeat the Gatekeeper without a drink."]}

static var pigment := 0; static var hat := {}; static var taten := {}; static var schwur := {}; static var waffe := "katana"; static var formen := {}; static var freunde := {}; static var begleiter := ""; static var geloest := {}; static var schal := "jade"; static var summe := {"tote": 0, "paraden": 0, "finisher": 0}; static var beste := {"tag": "", "tagRaum": 0, "rolle": 0, "duo": {}, "gast": {}, "misch": {}, "bosse": 0., "schwur": 0, "woche": "", "wocheRaum": 0, "wochen": 0, "wocheSieg": ""}; static var fest := false; static var frisch: Array[String] = []; static var chronik: Array[Dictionary] = []; static var bilder := {}; static var letzte := {}      # Schulen und Raenge des letzten Laufs, damit kommt The Pale Twin zurueck
static var tee := ""; static var siegel := 29; static var laune := 0      # Studio: bestellter Tee, eigenes Siegel, Tageszeit
const TEE := {"eisen": ["Iron Tea", 18, "One more life, for the next run."], "kupfer": ["Copper Tea", 12, "Sixty mon in your sleeve, for the next run."], "russ": ["Soot Tea", 14, "Your brush holds one more ink and starts full, for the next run."], "kuerbis": ["A Second Cup", 16, "One more gourd, for the next run."]}
const SIEGEL := {29: "Ink", 16: "Blade", 17: "Wind", 18: "Light", 19: "Blood", 20: "Heart", 21: "Demon", 30: "Bird"}
static func bestelle(k: String) -> bool:
	if tee == k: pigment += int(TEE[k][1]); tee = ""; sichere(); return true      # abbestellt, Geld zurueck
	var zurueck := 0 if tee == "" else int(TEE[tee][1]); if pigment + zurueck < int(TEE[k][1]): return false
	pigment += zurueck - int(TEE[k][1]); tee = k; sichere(); return true
static var angefangen := {}      # angefangene Laeufe je Art, siehe fortgang.gd
static var studio := {}      # was im Studio wieder aufgemalt ist, siehe atelier.gd
static func erinnere(gaben: Dictionary) -> void:
	letzte = {}; for k: String in gaben: var s: int = Lauf.GABEN[k][0]; s = Lauf.LICHT if s == Lauf.SIEGELART else s; if s in Lauf.SCHULEN: letzte[s] = int(letzte.get(s, 0)) + int(gaben[k])

static func lade(pruefung: bool) -> void:
	fest = pruefung; pigment = 0; hat = {}; taten = {}; schwur = {}; waffe = "katana"; zweit = "nadel"; formen = {}; freunde = {}; begleiter = ""; geloest = {}; schal = "jade"; angefangen = {}; tee = ""; siegel = 29; laune = 0; Aushang.lies(null); Tracht.lies(null); Fund.lies(null); Erinnerung.lies(null); Koennen.lies(null); Waffenprobe.lies(null); Beiname.lies(null); Oeffnung.lies(null); Ausbau.lies(null); Statistik.lies(null); frisch = []; letzte = {}; chronik = []; bilder = {}; Netsuke.raeume = {}; Netsuke.haengt = ""; if fest: return
	var c := ConfigFile.new(); if c.load(DATEI) != OK: return
	pigment = int(c.get_value("werk", "pigment", 0)); waffe = str(c.get_value("werk", "waffe", "katana")); schal = str(c.get_value("werk", "schal", "jade"))
	for x: String in c.get_value("werk", "hat", []): if WERKE.has(x): hat[x] = true
	if "nadeln" in c.get_value("werk", "hat", []): pigment += 25      # Folded Steel gibt es nicht mehr, das Pigment kommt zurueck
	for x: String in c.get_value("werk", "taten", []): if TATEN.has(x): taten[x] = true
	for x: String in c.get_value("werk", "schwur", []): if SCHWUERE.has(x) and schwoerbar(x): schwur[x] = true
	var nr: Dictionary = c.get_value("netsuke", "raeume", {}); for x: String in nr: if Netsuke.WERT.has(x): Netsuke.raeume[x] = int(nr[x])
	Netsuke.haengt = str(c.get_value("netsuke", "haengt", "")); if not Netsuke.WERT.has(Netsuke.haengt): Netsuke.haengt = ""
	var le: Dictionary = c.get_value("werk", "letzte", {}); for s: int in le: if s in Lauf.SCHULEN: letzte[s] = int(le[s])
	for k: String in summe: summe[k] = int(c.get_value("summe", k, 0))
	for k: String in beste: beste[k] = c.get_value("beste", k, beste[k])
	for x: Variant in c.get_value("chronik", "laeufe", []): if x is Dictionary and (x as Dictionary).has_all(["tag", "waffe", "gaben", "sieg", "stufe"]) and WAFFEN.has(x["waffe"]): chronik.append(x)
	for x: String in c.get_value("chronik", "bilder", []): bilder[x] = true
	if not darf(waffe) or not WAFFEN.has(waffe): waffe = "katana"
	zweit = str(c.get_value("werk", "zweit", "nadel")); if not Zweit.ARTEN.has(zweit) or not darf(zweit): zweit = "nadel"
	var fr: Dictionary = c.get_value("werk", "freunde", {}); for x: String in fr: if Begleiter.WER.has(x): freunde[x] = int(fr[x])
	begleiter = str(c.get_value("werk", "begleiter", "")); if not Begleiter.WER.has(begleiter): begleiter = ""
	for x: int in c.get_value("werk", "geloest", []): geloest[x] = true
	tee = str(c.get_value("werk", "tee", "")); tee = tee if TEE.has(tee) else ""; siegel = int(c.get_value("werk", "siegel", 29)); siegel = siegel if SIEGEL.has(siegel) else 29; laune = posmod(int(c.get_value("werk", "laune", 0)), 4); Aushang.lies(c.get_value("werk", "aushang", []))
	studio = {}; for x: String in c.get_value("werk", "studio", []): if Atelier.AUSBAU.has(x): studio[x] = true
	for x: String in c.get_value("werk", "formen", []): if WAFFEN.has(x): formen[x] = 1
	for x: Variant in c.get_value("werk", "meisterwaffen", []): if WAFFEN.has(x): formen[x] = 2
	if not SCHALE.has(schal) or not traegt(schal): schal = "jade"
	Tracht.lies(c); Fund.lies(c); Erinnerung.lies(c); Koennen.lies(c); Waffenprobe.lies(c); Beiname.lies(c); Oeffnung.lies(c); Ausbau.lies(c); Statistik.lies(c)
static func sichere() -> void:
	if fest: return
	var c := ConfigFile.new(); c.load(DATEI); c.set_value("werk", "pigment", pigment); c.set_value("werk", "waffe", waffe); c.set_value("werk", "zweit", zweit); c.set_value("werk", "formen", formen.keys().filter(func(k: String) -> bool: return int(formen[k]) == 1)); c.set_value("werk", "meisterwaffen", formen.keys().filter(func(k: String) -> bool: return int(formen[k]) == 2)); c.set_value("werk", "freunde", freunde); c.set_value("werk", "studio", studio.keys()); c.set_value("werk", "angefangen", angefangen); c.set_value("werk", "tee", tee); c.set_value("werk", "siegel", siegel); c.set_value("werk", "laune", laune); c.set_value("werk", "aushang", Aushang.haengt); c.set_value("werk", "begleiter", begleiter); c.set_value("werk", "geloest", geloest.keys()); c.set_value("werk", "schal", schal); c.set_value("werk", "hat", hat.keys()); c.set_value("werk", "taten", taten.keys()); c.set_value("werk", "schwur", schwur.keys())
	Tracht.schreib(c); c.set_value("werk", "funde", Fund.stand); c.set_value("werk", "erinnerungen", Erinnerung.gespielt.keys()); Koennen.schreib(c); Waffenprobe.schreib(c); Beiname.schreib(c); Oeffnung.schreib(c); Ausbau.schreib(c); Statistik.schreib(c); c.set_value("werk", "letzte", letzte); c.set_value("netsuke", "raeume", Netsuke.raeume); c.set_value("netsuke", "haengt", Netsuke.haengt)
	c.set_value("chronik", "laeufe", chronik); c.set_value("chronik", "bilder", bilder.keys())
	for k: String in summe: c.set_value("summe", k, summe[k])
	for k: String in beste: c.set_value("beste", k, beste[k])
	Sicherung.schreibe(c, DATEI)

static func darf(w: String) -> bool: return w in ["katana", "nadel", "daemon"] or hat.has(w)
static var zweit := "nadel"      # was er im Aermel traegt
static func traegt(s: String) -> bool: return SCHALE[s][2] == "" or taten.has(SCHALE[s][2])
static func offen(w: String) -> bool: return WERKE[w][3] == "" or hat.has(WERKE[w][3]) or (not WERKE.has(WERKE[w][3]) and taten.has(WERKE[w][3]))
static func braucht(w: String) -> String: return str(WERKE[WERKE[w][3]][0]) if WERKE.has(WERKE[w][3]) else "The Painter's blessing"
static func kaufbar(w: String) -> bool: return not hat.has(w) and pigment >= int(WERKE[w][2]) and offen(w)
# Zweite Haltung: frei nach einem Sieg im Duell mit dieser Waffe
static func form_frei(w: String) -> bool: return taten.has(w)
# 0 erste Haltung, 1 zweite Haltung, 2 was ein Endmeister hinterlassen hat (meisterwaffe.gd)
static func form(w: String) -> int: return 2 if int(formen.get(w, 0)) == 2 and Meisterwaffe.frei(w) else 1 if int(formen.get(w, 0)) == 1 and form_frei(w) else 0
static func stelle(w: String, f: int) -> void:
	if f == 0: formen.erase(w)
	else: formen[w] = f
static func kaufe(w: String) -> bool:
	if not kaufbar(w): return false
	pigment -= int(WERKE[w][2]); hat[w] = true; if WAFFEN.has(w): waffe = w
	elif Zweit.ARTEN.has(w): zweit = w
	sichere(); return true
# Eine Tat gilt sofort, das Pigment dafuer gibt es dazu. true = eben erst geschafft
static func tat(n: String) -> bool:
	if taten.has(n): return false
	taten[n] = true; pigment += 8; frisch.append(n); sichere(); return true
static func faktor() -> float: return 1. + .2 * schwur.size()
