class_name Netsuke
# Kleine Anhaenger am Guertel, einer je Lauf. Jeder ist das Geschenk einer Person, der man begegnet ist, und waechst mit jedem Raum, den man ihn traegt.
# Die Tagesrolle und die Meisterprobe bleiben ohne, dort soll fuer alle dasselbe gelten.
const STUFEN := [10, 30]      # so viele Raeume bis zum zweiten und dritten Rang
# Kennung = von wem. [Name, Wirkung je Rang, Schriftzeichen, Bedingung]
const WERT := {
	"knife": ["Whetstone Chip", "", Lauf.KLINGE], "brush": ["Horsehair Knot", "", Lauf.WIND], "stamp": ["Thumb Seal", "", Lauf.LICHT], "cinnabar": ["Red Bead", "", Lauf.BLUT], "paper": ["Folded Crane", "", Lauf.HERZ], "needle": ["Bent Needle", "", Lauf.NADEL],
	"inkstone": ["Grain of Ink", "You enter every room with %d more ink.", 29, [1, 2, 3]], "seller": ["Worn Coin", "You set out with %d mon.", 32, [30, 60, 100]], "heron": ["Grey Feather", "Your window to deflect is %d%% wider.", 30, [8, 16, 25]],
	"gate": ["Gate Nail", "Once per run you get up again, with %d health.", 23, [1, 2, 4]], "shade": ["Torn Mask", "At two health or less you deal %d%% more damage.", 33, [20, 35, 50]], "katze": ["Cat Whisker", "You may redraw your cards %d more times per run.", 20, [1, 2, 3]]}
const SCHULE := ["The first gates offer %s gifts.", "The first three choices of gates offer %s gifts.", "The first three choices offer %s gifts. Its first gift counts twice."]
static var raeume := {}; static var haengt := ""; static var blicke := 0; static var auf_ := false; static var doppelt := false      # die letzten drei gelten nur fuer den Lauf

static func darf(w: String) -> bool:
	if w == "inkstone" or Werk.fest: return true
	if w in ["heron", "gate", "shade"]: return int(Stimmen.gewonnen.get({"heron": "reiher", "gate": "tor", "shade": "schatten"}[w], 0)) > 0
	return int(Stimmen.treffen.get(w, 0)) > 0
static func bedingung(w: String) -> String: return {"heron": "Defeat The Heron.", "gate": "Defeat The Gatekeeper.", "shade": "Defeat The Shade.", "katze": "Pet the half cat.", "seller": "Talk to The Ink Seller."}.get(w, "Meet %s on the road." % Stimmen.LEUTE[w][0] if Stimmen.LEUTE.has(w) else "")
static func stufe(w: String) -> int: var n := int(raeume.get(w, 0)); return 1 + int(n >= STUFEN[0]) + int(n >= STUFEN[1])
static func text(w: String, r: int) -> String:
	if w in Lauf_SCHULEN: return SCHULE[r - 1] % str(Lauf.SCHILD[WERT[w][2]][0]).to_pascal_case()
	var s: String = WERT[w][1]; var s_: String = s % WERT[w][3][r - 1]; return s_.replace("1 more times", "once more")
const Lauf_SCHULEN := ["knife", "brush", "stamp", "cinnabar", "paper", "needle"]
# Was im Menue unter der Zeile steht
static func zeile(w: String) -> String:
	if not darf(w): return "Not yours yet. " + bedingung(w)
	var r := stufe(w); return text(w, r) + ("" if r == 3 else "  Rank %s in %d rooms." % [Lauf.roem(r + 1), STUFEN[r - 1] - int(raeume.get(w, 0))])
static func haenge(w: String) -> bool:
	if not darf(w): return false
	haengt = "" if haengt == w else w; Werk.sichere(); return true

# ---- im Lauf
static func gilt(L: Lauf) -> bool: return haengt != "" and L.modus in ["", "rolle"] and not L.sp.uebung
# Wert des getragenen Anhaengers, 0 = er haengt nicht
static func wert(L: Lauf, w: String) -> int: return int(WERT[w][3][stufe(w) - 1]) if haengt == w and gilt(L) else 0
static func neu(L: Lauf) -> void:
	auf_ = false; doppelt = gilt(L) and haengt in Lauf_SCHULEN and stufe(haengt) == 3; blicke = wert(L, "katze"); L.mon += wert(L, "seller")
# Welche Schule die naechsten Tore sicher zeigen, 0 = keine. n = Nummer des naechsten Raums
static func tor(L: Lauf, n: int) -> int: return int(WERT[haengt][2]) if gilt(L) and haengt in Lauf_SCHULEN and n <= (2 if stufe(haengt) == 1 else 4) else 0
static func zaehlt_doppelt(L: Lauf, schule: int) -> bool:
	if not doppelt or not gilt(L) or L.art != int(WERT[haengt][2]) or schule != L.art: return false
	doppelt = false; return true
# Ein Raum ist geschafft. Zurueck kommt der neue Rang, wenn er eben gestiegen ist
static func wachse(L: Lauf) -> int:
	if not gilt(L): return 0
	var vor := stufe(haengt); raeume[haengt] = int(raeume.get(haengt, 0)) + 1; Werk.sichere(); return stufe(haengt) if stufe(haengt) > vor else 0
