class_name Fund
# Lost Things: zehn Dinge aus dem Haus des Malers, die er in seine Bilder gelegt und dann nicht wiedergefunden hat. Jedes gehoert jemandem im Studio. Wer es bringt, hoert die Geschichte dazu (texte/stimmen.txt, Anlass fund), danach steht es dort.
# [Name, wem es gehoert, Gebiet, Satz beim Finden, Platz im Studio, Drehung, was es war]
const ALLE := {
	"kamm": ["A Lacquer Comb", "heron", 0, "One tooth is missing. It was thrown at somebody.", Vector3(-6.3, 0, -6.5), .35, "She combed her hair by the window, and he drew the line of her neck."],
	"tusche": ["Half an Ink Stick", "inkstone", 0, "Pine soot, very old. The other half is the whole scroll.", Vector3(-4.1, 0, -6.2), .2, "He was saving this half for the end. Then he could not find it."],
	"schluessel": ["A Gate Key", "gate", 1, "It was under the water, on their side of the gate.", Vector3(8.9, 0, -5.2), -.4, "There was always a key. Nobody on either side knew."],
	"napf": ["A Small Cracked Bowl", "inkstone", 1, "A paw is painted on it. Something used to eat here.", Vector3(-1.7, 0, -6.2), -.2, "He could not draw the part of her that walks away."],
	"feder": ["A White Feather", "heron", 2, "Not painted. This one fell off a real bird.", Vector3(-8.7, 0, -2.8), 1.2, "Forty mornings at the river, to see how a heron waits."],
	"kreisel": ["A Spinning Top", "gate", 2, "A name is cut into the wood, in small crooked letters.", Vector3(9., 0, -3.2), -1.1, "A boy stood in a doorway with a stick and said: nobody passes."],
	"maske": ["Half a Mask", "shade", 3, "Torn down the middle. It fits over a face you know.", Vector3(-9.3, 0, 1.2), 1.3, "The first one. Everything else was traced from it."],
	"lampe": ["A Puppet's Lantern", "seller", 3, "No bigger than a fist. There is a hook for a tiny hand.", Vector3(6.55, 0, -5.15), -.3, "There was a very small merchant once, and people laughed in the right places."],
	"buch": ["A Book of Debts", "seller", 4, "Rice, owed. Paper, owed. One candle, paid.", Vector3(4.3, 0, -6.1), -.3, "Every spring he wrote down: one merchant, cheerful. And crossed it out."],
	"skizze": ["A Crumpled Sketch", "shade", 4, "A young man, badly frightened. Something is written under him.", Vector3(-9.3, 0, 3.9), 1.7, "First attempt at somebody brave."]}
const ORTE := ["the Courtyards", "the Drowned Village", "the White Pass", "the Shadow Theatre", "the Unpainted", "the Burning Library", "the Court of Masks", "the Ink Sea"]; const LOHN := 15
static var stand := {}      # 1 = eingesteckt, 2 = zurueckgegeben
static var sicher := false      # Testlaeufe: im naechsten passenden Raum liegt etwas
static func fehlt(g: int) -> Array: return ALLE.keys().filter(func(k: String) -> bool: return int(ALLE[k][2]) == g and not stand.has(k))
static func traegt(wer: String) -> String:
	for k: String in ALLE: if ALLE[k][1] == wer and int(stand.get(k, 0)) == 1: return k
	return ""
static func da(k: String) -> bool: return int(stand.get(k, 0)) == 2
static func zahl() -> int: return ALLE.keys().filter(da).size()
static func netz(k: String) -> String: return "fd_" + k
static func lies(c: ConfigFile) -> void:
	stand = {}; if c == null: return
	var f: Dictionary = c.get_value("werk", "funde", {}); for k: String in f: if ALLE.has(k): stand[k] = clampi(int(f[k]), 1, 2)
static func farbe(k: String) -> Vector3: var f: Color = Stimmen.LEUTE[ALLE[k][1]][2]; return Vector3(f.r, f.g, f.b) * .75
