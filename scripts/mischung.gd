class_name Mischung
# Die Wege laufen ineinander: wo der letzte Lauf war, das haengt dem naechsten noch an den Schuhen. Im zweiten Gebiet eines anderen Weges gibt es dann einen Raum, den man mit dem vorigen teilt,
# und zwei, wenn dessen Meister gefallen ist. Gegner, Wetter und Regeln kommen von dort. Nur auf dem richtigen Weg, Tages- und Wochenrolle bleiben fuer alle gleich
const WIE := [["The river came with you. It never asks.", "EM"], ["You tracked the snow in.", "WL"], ["Somebody left strings hanging from the last show.", "PT"], ["You smell of smoke. So does the floor.", "GQ"], ["Some guests left the court early. They kept their faces.", "IF"], ["Your sleeves are still full of salt.", "NJ"]]
const LOHN := 30
static func merke(L: Lauf) -> void:
	if L.modus == "" and not L.sp.uebung and L.stufe >= Lauf.TOR1 + 2: Werk.beste["gast"] = {"weg": L.weg, "sieg": L.sieg or L.tief}
static func wer(L: Lauf, a: int) -> int:
	var z := int(L.sp.argumente.get("gast", "-1")); if z >= 0: return z if a in Lauf.SCHULEN else -1
	var G: Dictionary = Werk.beste["gast"]; if L.modus != "" or L.sp.uebung or L.tief or G.is_empty() or a not in Lauf.SCHULEN or L.stufe not in ([10, 12, 13] if G["sieg"] else [12, 13]) or int(G["weg"]) == L.weg: return -1
	if L.sp.pruefung and not L.sp.argumente.has("misch"): return -1
	var n := int(L.folgen.get("misch", 0)); if n >= (2 if G["sieg"] else 1): return -1
	L.folgen["misch"] = n + 1; return G["weg"]
# Nach dem Aufbau des Raums: jeder zweite Gegner kommt von dort, dazu Wetter, Feuer oder eine Maske
static func richte(L: Lauf) -> void:
	if L.fremdweg < 0: return
	var sp := L.sp; var K: String = WIE[L.fremdweg][1]; var f := ""; for i in L.folge.length(): f += L.folge[i] if i % 2 == 0 else K[(i / 2) % 2]
	L.folge = f; match L.fremdweg:
		0: sp.wetter(.8)
		1: sp.wetter(-.55)
		2: sp.wetter(0.)
		4: sp.nach(1.2, func() -> void: sp.hof.wirf(Vector3(0, 2.6, -1.), Hof.ARTEN.pick_random(), Vector3(.3, 0, .6)))
	sp.anzeige.meldung("Two roads run together", "What you left behind in %s is here." % Lauf.GEBIETE[Lauf.WEGGEBIET[L.fremdweg]][0])
static func geschafft(L: Lauf) -> void:
	if L.fremdweg < 0: return
	L.mon += LOHN; L.monGesamt += LOHN; L.sp.klang.spiel("muenze", L.sp.ninja.global_position, -2., .9); L.sp.tat("misch1"); var M: Dictionary = Werk.beste["misch"]; M[str(L.fremdweg)] = true; if M.size() >= 5: L.sp.tat("misch5")
