class_name Tracht
# Was der Ninja am Leib traegt. Jedes Stueck: [Name, Preis in Pigment, noetige Tat, Satz]. Ohne beides gehoert es von Anfang an dazu. Kein Stueck aendert den Kampf
const TEILE := ["kleid", "hut", "schnitt", "stoff", "farbe", "geist"]; const WORT := {"kleid": "GARMENT", "hut": "HEADGEAR", "schnitt": "SCARF", "stoff": "CLOTH", "farbe": "COLOUR", "geist": "SPIRIT"}
const ALT := {"kleid": "ninja", "hut": "kasa", "schnitt": "lang", "stoff": "schlicht", "geist": "kein"}
const STUECKE := {
	"kleid": {"ninja": ["Road Clothes", 0, "", "Short, dark, mended twice. What you woke up in."], "mantel": ["Long Coat", 40, "", "It opens when you run and closes when you stop."], "moench": ["Temple Robe", 60, "", "The beads are heavier than they look."], "hakama": ["Half Armour", 0, "tor", "The Gatekeeper left it lying. Most of it still fits."], "feder": ["Crow Feathers", 0, "weiss", "Nobody in the white country asked for them back."], "mino": ["Straw Raincoat", 45, "", "It smells of a harvest nobody drew."], "happi": ["Festival Coat", 70, "", "Loud sleeves. Somewhere there is a drum that goes with it."], "zettel": ["Robe of Letters", 0, "allefunde", "He wrote to all of them. He never sent one."], "kittel": ["His Work Coat", 0, "alleerinnert", "Forty years of ink on it. It still fits somebody."], "platte": ["Full Plate", 0, "stufe30", "Thirty levels heavy. You have stopped noticing."]},
	"hut": {"kasa": ["Torn Straw Hat", 0, "", "The tear is at the front. You can see out of it."], "kapuze": ["Deep Hood", 25, "", "Two lights in the dark, nothing else."], "korb": ["Basket Hat", 45, "", "For people who do not want to be thanked."], "fuchs": ["Fox Ears", 0, "freund", "A friend on the road said they would suit you."], "horn": ["Two Horns", 0, "shogun", "You won them. Nobody said you have to be polite about it."], "bluete": ["Flower Crown", 35, "", "It does not wilt. It was painted in May."], "laterne": ["Lantern Head", 65, "", "Somebody left the light on."], "reiher": ["Heron Crest", 0, "reiher", "Five feathers. She counted them."], "krone": ["Paper Crown", 0, "woche1", "King for a week. It says so on the back."], "kabuto": ["Moon Helmet", 0, "stufe10", "The moon is on the front, so you always walk towards it."]},
	"schnitt": {"lang": ["Two Long Tails", 0, "", "They drink the blood of a long chain."], "kurz": ["Torn Short", 0, "", "Something bit it off."], "kein": ["None", 0, "", "Only the knot around your neck."], "zopf": ["Braided Cord", 20, "", "Two cords with a tassel. They crack when you turn."], "breit": ["Cape", 50, "", "One wide piece of cloth, and a good deal of wind."], "papier": ["Paper Charms", 0, "fluch", "Somebody wrote on them. It seems to be working."], "koi": ["Carp Streamer", 40, "", "It swims as long as you keep running."], "flamme": ["Three Strokes", 0, "tausend", "Three strokes of a wide brush that never quite land."], "banner": ["War Banner", 0, "kette", "As long as your best chain deserves."]},
	"stoff": {"schlicht": ["Plain", 0, "", "Cloth that behaves like cloth."], "tusche": ["Running Ink", 60, "", "It never dried. It runs down you all day long."], "sterne": ["Night Sky", 80, "", "Cut from the corner he painted last."], "glut": ["Live Coals", 0, "schwur", "The hem has been burning since the oath."], "wellen": ["Nine Waves", 0, "glocke", "They roll in time with a bell you silenced."], "blueten": ["Falling Petals", 0, "spieler", "From the last act. They fall, and never land."], "gold": ["Gold Seams", 0, "maler", "Broken, and mended where everyone can see it."], "nebel": ["Northern Lights", 70, "", "He saw them once, and never found the right green."], "schuppen": ["Carp Scales", 60, "", "They catch a light that is not in the room."], "schrift": ["Running Script", 0, "fund", "A very long letter. It keeps going."], "blitz": ["Distant Storm", 0, "parade10", "Count the seconds. It is still far away."]},
	"geist": {"kein": ["None", 0, "", "You walk alone."], "blaetter": ["Loose Petals", 40, "", "They rise when you run, and settle when you wait."], "falter": ["Three Moths", 50, "", "They think you are a lamp."], "irrlicht": ["Two Wisps", 90, "", "They know the way. They will not say where."], "zettel": ["Circling Charms", 0, "raetsel", "Five of them, and every one says: keep going."], "spatz": ["A Sparrow", 0, "freund", "It sits on your head. It leaves when you dash, and comes back."], "kranich": ["Folded Cranes", 0, "woche3", "Three of a thousand. The other ones are still looking for you."], "koi": ["The Ink Koi", 0, "glocke", "It followed you out of the water."]}}
const STOFF := {"schlicht": 0., "tusche": 1., "glut": 2., "wellen": 3., "sterne": 4., "blueten": 5., "gold": 6., "blitz": 7., "schuppen": 8., "nebel": 9., "schrift": 10.}
static var an := ALT.duplicate(); static var truhe := {}
static func liste(t: String) -> Array: return Werk.SCHALE.keys() if t == "farbe" else (STUECKE[t] as Dictionary).keys()
static func traegt(t: String) -> String: return Werk.schal if t == "farbe" else str(an[t])
static func name_(t: String, k: String) -> String: return Werk.SCHALE[k][0] if t == "farbe" else STUECKE[t][k][0]
static func tat(t: String, k: String) -> String: return Werk.SCHALE[k][2] if t == "farbe" else STUECKE[t][k][2]
static func preis(t: String, k: String) -> int: return 0 if t == "farbe" else int(STUECKE[t][k][1])
static func frei(t: String, k: String) -> bool:
	var w := tat(t, k); if w != "": return Werk.taten.has(w)
	return preis(t, k) == 0 or truhe.has(t + "/" + k)
static func zieh(t: String, k: String) -> bool:
	if not frei(t, k): return false
	if t == "farbe": Werk.schal = k
	else: an[t] = k
	Werk.sichere(); return true
static func kaufe(t: String, k: String) -> bool:
	if frei(t, k) or tat(t, k) != "" or Werk.pigment < preis(t, k): return false
	Werk.pigment -= preis(t, k); truhe[t + "/" + k] = true; Werk.sichere(); return true
static func zahl() -> Vector2i:
	var n := Vector2i.ZERO; for t: String in TEILE: for k: String in liste(t): n += Vector2i(1 if frei(t, k) else 0, 1)
	return n
static func lies(c: ConfigFile) -> void:
	an = ALT.duplicate(); truhe = {}; if c == null: return
	for x: String in c.get_value("tracht", "truhe", []): var q := x.split("/"); if q.size() == 2 and STUECKE.has(q[0]) and STUECKE[q[0]].has(q[1]): truhe[x] = true
	for t: String in ALT: var k := str(c.get_value("tracht", t, ALT[t])); an[t] = k if STUECKE[t].has(k) and frei(t, k) else ALT[t]
static func schreib(c: ConfigFile) -> void:
	c.set_value("tracht", "truhe", truhe.keys()); for t: String in ALT: c.set_value("tracht", t, an[t])
# Zieht Koerper, Schal und Haar an. w: was getragen wird, fuer die Vorschau auch Stuecke, die noch nicht dir gehoeren
static func kleide(k: Koerper, schal: Schal, haar: Schal, w: Dictionary) -> void:
	k.gewand("leib_" + str(w["kleid"]), "hut_" + str(w["hut"])); schal.schneide(w["schnitt"]); haar.kahl = w["hut"] in ["kapuze", "korb", "laterne", "kabuto"]; var f: Vector3 = Werk.SCHALE[w["farbe"]][1]
	k.setze("akzent", f); k.setze("tuch", STOFF[w["stoff"]]); schal.set_instance_shader_parameter("akzent", f); schal.set_instance_shader_parameter("tuch", STOFF[w["stoff"]])
static func jetzt() -> Dictionary: var w := an.duplicate(); w["farbe"] = Werk.schal; return w
static func bild() -> String: return "ninja" if an["hut"] == "kasa" else "ninja_" + str(an["hut"])
