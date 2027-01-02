class_name Aushang
# Die Wunschtafeln im Garten: drei Auftraege haengen dort, jeder zaehlt ueber die Laeufe hinweg und bringt Pigment. Abgeholt wird zu Hause, dann haengt dort ein neuer.
# Kennung -> [Name, Satz, Ziel, Lohn, zaehlt zusammen (sonst muss es in einem Lauf gelingen)]
const ALLE := {
	"tote": ["Weed the Garden", "Slay %d foes, over as many runs as it takes.", 60, 14, true], "paraden": ["Answer Them", "Deflect %d blows, over as many runs as it takes.", 45, 14, true], "finisher": ["A Clean End", "End %d fights with a finisher, over as many runs as it takes.", 18, 14, true],
	"kette": ["Do Not Lift the Brush", "Reach a chain of %d in a single run.", 45, 16, false], "reich": ["Heavy Sleeves", "Earn %d mon in a single run.", 260, 14, false], "weit": ["Further Than Yesterday", "Reach room %d in a single run.", 10, 18, false],
	"heil": ["Untouched Paper", "Clear %d rooms without a scratch in a single run.", 4, 18, false], "trocken": ["Save Some for Later", "Reach room %d without a single drink.", 7, 16, false], "gaben": ["Full Hands", "Carry %d gifts at once.", 9, 14, false],
	"nodachi": ["The Long Way Round", "Reach room %d with the Nodachi.", 8, 18, false], "kodachi": ["Two of Everything", "Reach room %d with the Twin Kodachi.", 8, 18, false], "kusarigama": ["On a Chain", "Reach room %d with the Kusarigama.", 8, 18, false], "faecher": ["A Light Breeze", "Reach room %d with the War Fan.", 8, 18, false], "pinsel": ["His Own Tool", "Reach room %d with The Brush.", 8, 20, false], "fern": ["Arm's Length", "Slay %d foes from afar, over as many runs as it takes.", 30, 16, true],
	"fluch": ["Bad Company", "Reach room %d under a curse.", 8, 20, false], "schwur": ["Keep Your Word", "Reach room %d with two vows or more.", 9, 22, false]}
static var haengt: Array = []      # drei mal [Kennung, Stand]
static func _geht(k: String) -> bool: return Werk.hat.has(k) if Werk.WAFFEN.has(k) else Werk.hat.has("fluch") if k == "fluch" else Werk.taten.has("tor") if k == "schwur" else true
static func fuelle() -> void:
	while haengt.size() < 3:
		var K: Array = ALLE.keys().filter(func(k: String) -> bool: return _geht(k) and not haengt.any(func(x: Array) -> bool: return x[0] == k) and k != zuletzt); haengt.append([K.pick_random(), 0])
static var zuletzt := ""
static func fertig(i: int) -> bool: return i < haengt.size() and int(haengt[i][1]) >= int(ALLE[haengt[i][0]][2])
static func offen() -> int: return range(haengt.size()).filter(fertig).size()
# Was ein Lauf dazu beitraegt
static func wert(k: String, L: Lauf) -> int:
	var sp := L.sp; var weit := L.stufe
	match k:
		"tote": return sp.getoetet_n
		"paraden": return sp.ninja.paraden
		"finisher": return sp.ninja.finisher
		"fern": return sp.zweit.tote
		"kette": return sp.besteKombo
		"reich": return L.monGesamt
		"weit": return weit
		"heil": return L.heil
		"trocken": return weit if not L.getrunken else 0
		"gaben": return L.gaben.values().reduce(func(a: int, b: Variant) -> int: return a + int(b), 0)
		"fluch": return weit if L.verflucht() else 0
		"schwur": return weit if Werk.schwur.size() >= 2 else 0
	return weit if sp.ninja.waffe == k else 0
static func zaehle(L: Lauf) -> void:
	fuelle(); for x: Array in haengt: var z: int = ALLE[x[0]][2]; var w := wert(x[0], L); x[1] = mini(z, int(x[1]) + w) if ALLE[x[0]][4] else maxi(int(x[1]), mini(z, w))
static func hole(i: int) -> int:
	if not fertig(i): return 0
	var k: String = haengt[i][0]; zuletzt = k; haengt.remove_at(i); fuelle(); haengt.insert(i, haengt.pop_back()); Werk.pigment += int(ALLE[k][3]); Werk.sichere(); return int(ALLE[k][3])
static func lies(v: Variant) -> void:
	haengt = []; var A: Array = v if v is Array else []
	for x: Variant in A: if x is Array and (x as Array).size() == 2 and ALLE.has(x[0]) and x[1] is int and haengt.size() < 3: haengt.append([x[0], x[1]])
	fuelle()
