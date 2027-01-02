class_name Woche
# The Weekly Scroll: jede Kalenderwoche ein fester Lauf mit zwei Regeln. Jede Regel nimmt etwas und gibt etwas. Die eigenen Schwuere ruhen so lange, was das Los sagt, gilt.
# Kennung -> [Name, Satz, Schwuere, die dazu gelten]
const REGELN := {
	"glas": ["Glass Week", "You carry three lives. Your blade cuts twice as deep.", []],
	"flut": ["High Water", "Your ink never runs dry. Bare steel cuts a third less.", []],
	"trocken": ["Dry Well", "No gourds. Every finisher closes a wound.", []],
	"eile": ["Short Days", "Everything is a fifth faster, you too. Foes pay double.", []],
	"papier": ["Paper Armour", "They have half the life. Every blow costs you one more wound.", ["gnadenlos"]],
	"menge": ["Market Day", "One more foe in every fight. Every cleared room closes two more wounds.", ["menge"]],
	"namen": ["Roll Call", "The first foe of every wave only falls to a finisher. Every finisher pays ten mon.", ["helme"]],
	"glocken": ["Bell Week", "The fallen send out a golden ring. You have one more dash.", ["atem"]],
	"eng": ["One Lane", "One gate fewer to choose from. The Ink Seller halves his prices.", ["enge"]],
	"wache": ["Slow Hands", "Your window to deflect is shorter. Each deflect fills your ink.", ["stumpf"]]}
const LOHN := ["woche1", "woche2", "woche3"]
static var zwang: Array = []      # nur fuer Pruefungen
# Kalenderwoche nach ISO: "2027-W01"
static func jetzt() -> String: return name_(int(Time.get_unix_time_from_datetime_string(Time.get_date_string_from_system())))
static func name_(zeit: int) -> String:
	var tag := floori(zeit / 86400.); var wt := posmod(tag + 3, 7); var don := tag - wt + 3; var j: int = Time.get_date_dict_from_unix_time(don * 86400)["year"]; var erster := floori(Time.get_unix_time_from_datetime_string("%04d-01-01" % j) / 86400.); return "%04d-W%02d" % [j, (don - erster) / 7 + 1]
static func rest() -> int: return 7 - posmod(floori(Time.get_unix_time_from_datetime_string(Time.get_date_string_from_system()) / 86400.) + 3, 7)
static func regeln(w := "") -> Array:
	if not zwang.is_empty(): return zwang
	var r := RandomNumberGenerator.new(); r.seed = hash("sumi-woche" + (jetzt() if w == "" else w)); var K := REGELN.keys(); var a := r.randi_range(0, K.size() - 1); var b := (a + r.randi_range(1, K.size() - 1)) % K.size(); return [K[a], K[b]]
static func hat(L: Lauf, k: String) -> bool: return L != null and L.modus == "woche" and k in L.regeln
static func zeile() -> String: var R := regeln(); return "%s, %s" % [REGELN[R[0]][0], REGELN[R[1]][0]]
# Gilt ein Schwur gerade? In der Wochenrolle zaehlen nur die der Woche
# Wie viele eigene Schwuere gelten: keiner, solange das Los der Woche gilt
static func zahl(L: Lauf) -> int: return 0 if L.modus == "woche" else Werk.schwur.size()
static func schwur(L: Lauf, s: String) -> bool:
	if L == null or L.modus != "woche": return Werk.schwur.has(s)
	return L.regeln.any(func(k: String) -> bool: return s in REGELN[k][2])
static func beginn(L: Lauf) -> void:
	var n := L.sp.ninja
	if hat(L, "glas"): n.maxLeben = 3; n.leben = 3
	if hat(L, "trocken"): n.maxFlaschen = 0; n.flaschen = 0
	L.sp.nach(3.4, func() -> void: for k: String in L.regeln: L.sp.anzeige.meldung(REGELN[k][0], REGELN[k][1], true), L)
static func takt(L: Lauf) -> void: if hat(L, "flut"): L.sp.ninja.tinte = L.sp.ninja.maxTinte
static func finisher(L: Lauf) -> void:
	var n := L.sp.ninja
	if hat(L, "trocken") and n.leben > 0: n.leben = mini(n.leben + 1, n.maxLeben); L.sp.klang.spiel("ting", n.global_position, -6., .8)
	if hat(L, "namen"): L.mon += 10; L.monGesamt += 10
static func preis(L: Lauf, p: int) -> int: return ceili(p * .5) if hat(L, "eng") else p
static func ende(L: Lauf) -> void:
	var B := Werk.beste; if B["woche"] != L.tagName: B["woche"] = L.tagName; B["wocheRaum"] = 0
	if L.stufe >= 8 and int(B["wocheRaum"]) < 8: Werk.pigment += 25; L.sp.anzeige.meldung("The Weekly Scroll", "Past room 8 for the first time this week: 25 pigment.", true)
	L.neu_rekord = L.stufe > int(B["wocheRaum"]) and int(B["wocheRaum"]) > 0; B["wocheRaum"] = maxi(int(B["wocheRaum"]), L.stufe)
	if L.sieg and B["wocheSieg"] != L.tagName: B["wocheSieg"] = L.tagName; B["wochen"] = int(B["wochen"]) + 1; Werk.pigment += 40; for i in mini(3, int(B["wochen"])): L.sp.tat(LOHN[i])
