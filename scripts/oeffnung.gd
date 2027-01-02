class_name Oeffnung
# Was schon gemalt ist: Bereiche und Stationen im Studio, Wege, Raeume und Begegnungen oeffnen sich ueber die Stufen im Copybook oder frueher ueber besiegte Meister.
# Tagesrolle, Meisterprobe, lange Rolle und Uebung bleiben davon unberuehrt, dort gilt fuer alle dasselbe. Wer schon vor dieser Fassung gespielt hat, findet alles offen
# Kennung: [Stufe, Meister, die es frueher oeffnen, Name, Satz beim Oeffnen]
const ALLE := {
	"west": [2, [], "The Armory", "Six weapons, and straw men who do not mind."],
	"truhe": [3, [], "The Clothes Chest", "Something to wear, and something to follow you."],
	"harke": [3, [], "The Raked Garden", "One more place on the road to the keep."],
	"kordel": [4, ["reiher"], "The Cord Box", "A small carving for your belt."],
	"fremde": [4, ["reiher"], "Strangers", "Not everyone on the road draws a blade."],
	"ost": [5, ["reiher"], "The Hall of Masters", "Everyone you have beaten, standing still at last."],
	"garten": [6, ["tor"], "The Garden", "He painted it from memory. Most of it is right."],
	"schnee": [7, ["glocke"], "The White Pass", "A second road leads on from the keep."],
	"duelle": [8, ["tor"], "Duels", "A single blade may wait behind a gate."],
	"ziele": [8, ["tor"], "Tasks on the Road", "Some rooms now ask for more than a fight."],
	"rand": [9, ["glocke", "weiss", "spieler", "archivar", "regent", "faehrmann"], "The Edge of the Page", "Tea, a tailor and a warm spring. Behind them, nothing."],
	"theater": [10, ["weiss"], "The Shadow Theatre", "A third road leads on from the keep."],
	"brand": [12, ["spieler"], "The Burning Library", "A fourth road leads on from the keep."],
	"hof": [14, ["archivar"], "The Court of Masks", "A fifth road leads on from the keep."],
	"meer": [16, ["regent"], "The Ink Sea", "A sixth road leads on from the keep."]}
const FLUEGEL := ["west", "ost", "garten", "rand"]      # haengen hintereinander: wer spaeter kommt, oeffnet auch, was davor liegt
const HERREN := {"reiher": "The Heron", "tor": "the Gatekeeper", "glocke": "The Drowned Bell", "weiss": "The Pale Twin", "spieler": "The Puppeteer", "archivar": "The Archivist", "regent": "The Faceless Regent", "faehrmann": "The Ferryman"}
static var stand := {}; static var neu: Array[String] = []; static var alles := true
static func ist(k: String) -> bool: return alles or stand.has(k) or not ALLE.has(k)
static func auf_weg(k: String, modus: String) -> bool: return modus != "" or ist(k)
static func wie(k: String) -> String:
	var M: Array = ALLE[k][1]; var s := "opens at level %d in the Copybook" % ALLE[k][0]
	return s if M.is_empty() else s + (", or when %s falls" % HERREN[M[0]] if M.size() == 1 else ", or when the master at the end of any road falls")
static func reif(k: String) -> bool: return Koennen.stufe() >= int(ALLE[k][0]) or (ALLE[k][1] as Array).any(func(m: String) -> bool: return Atelier.besiegt(m))
# Nach jedem Lauf und beim Betreten des Studios: was ist dazugekommen?
static func pruefe() -> void:
	if alles: return
	for k: String in ALLE: if reif(k): _oeffne(k)
	var da := false
	for i in range(FLUEGEL.size() - 1, -1, -1):
		if da: _oeffne(FLUEGEL[i])
		da = da or stand.has(FLUEGEL[i])
static func _oeffne(k: String) -> void: if not stand.has(k): stand[k] = true; neu.append(k)
static func naechste() -> String:      # was die naechste Stufe bringt, die etwas bringt
	var b := ""; for k: String in ALLE: if not ist(k) and (b == "" or int(ALLE[k][0]) < int(ALLE[b][0])): b = k
	return b
static func lies(c: ConfigFile) -> void:
	stand = {}; neu.clear(); alles = Werk.fest; if c == null or alles: return
	if c.has_section_key("werk", "offen"):
		for k: String in c.get_value("werk", "offen", []): if ALLE.has(k): stand[k] = true
	elif int(c.get_value("rekord", "laeufe", 0)) > 0 or int(c.get_value("summe", "tote", 0)) > 0:      # aelterer Spielstand: nichts wird weggenommen
		for k: String in ALLE: stand[k] = true
static func schreib(c: ConfigFile) -> void: if not alles: c.set_value("werk", "offen", stand.keys())
