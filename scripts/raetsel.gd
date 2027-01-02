class_name Raetsel extends RefCounted
# Die Bilder eines Gebiets ergeben zusammen einen Satz. Wer ihn versteht und in einem geraeumten Raum dieses Gebiets danach handelt, dem reisst das Papier: dahinter liegt eine Gabe, die es sonst nirgends gibt.
# Je Gebiet: [Satz, in Stuecken auf die Bilder verteilt; Gabe; was hinter dem Papier steht; Art der Handlung]
const ALLE := [
	[["Nothing falls in her garden", "while nobody moves.", "Stand there when it is quiet,", "until the leaves forget you."], "g_still", "The Garden", "still"],
	[["It tolled three times", "and nobody answered.", "Raise your blade once for each."], "g_antwort", "The Bell Tower", "wache"],
	[["The second fox ran north.", "There is no one there to hit.", "Cut after it anyway, three times."], "g_fuchs", "The Den", "hieb"],
	[["One lamp, one hand, a hundred shadows.", "Out, and back, and out again,", "three quick steps before the light can follow."], "g_lampe", "The Lamp Room", "dash"],
	[["The black ran out before he did.", "You carry some. You are not even hurt.", "Give him a drink."], "g_rot", "The Dry Well", "trank"],
	[["Everything is kept here.", "Somebody left the lamps burning.", "Put one out before you go."], "g_asche", "The Cold Stove", "lampe"],
	[["Forty faces and one of them is yours.", "At court nobody strikes first.", "Raise your blade to the empty seat, three times."], "g_larve", "The Mask Maker", "wache"],
	[["Low water, and the wood is dry.", "Stand on a plank and not on the sand.", "Raise your blade three times, as if knocking."], "g_flut", "The Boathouse", "holz"]]
var sp: Spiel; var ruheT := 0.; var folge: Array[float] = []; var richt := Vector3.ZERO; var gelaufen: Array[int] = []; var stufe := 0; var offen := -1
func _init(s: Spiel) -> void: sp = s
func neu() -> void: gelaufen.clear(); offen = -1; raum()
func raum() -> void: ruheT = 0.; folge.clear(); richt = Vector3.ZERO; stufe = 0
static func bilder(g: int) -> Array[int]:
	var r: Array[int] = []; for i in Bildrolle.ALLE.size(): if Bildrolle.wo(i, g): r.append(i)
	return r
static func gebiet(i: int) -> int:
	for g in ALLE.size(): if Bildrolle.wo(i, g): return g
	return 0
static func ganz(g: int) -> bool: return Bildrolle.fehlt(g).is_empty()
static func stueck(i: int) -> String: var g := gebiet(i); return ALLE[g][0][bilder(g).find(i)]
# Der Satz, so weit man ihn hat
static func satz(g: int, lesbar := false) -> String:      # Stueck fuer Stueck uebersetzt: am ganzen Satz griffe nur ein Teil
	var B := bilder(g); var s := PackedStringArray(); for k in B.size(): s.append((Deutsch.t(str(ALLE[g][0][k])) if lesbar else str(ALLE[g][0][k])) if Werk.bilder.has(Bildrolle.ALLE[B[k]][0]) else ". . .")
	return " ".join(s)
func gilt() -> bool:
	var L := sp.lauf; return L.phase == Lauf.TORE and L.modus in ["", "rolle"] and not L.hinten and L.art not in [Lauf.FREMDER, Lauf.HAENDLER, Lauf.RUECKSEITE] and L.orte.is_empty() and not sp.uebung and ganz(L.gebiet()) and not L.gebiet() in gelaufen
func art() -> String: return ALLE[sp.lauf.gebiet()][3]
func takt(dt: float) -> void:
	if not gilt(): ruheT = 0.; return
	for i in folge.size(): folge[i] += dt
	while not folge.is_empty() and folge[0] > 5.: folge.pop_front()
	if art() != "still": return
	var n := sp.ninja; if n.v.length() > .15 or n.zustand != Ninja.FREI: ruheT = 0.; return
	var vor := ruheT; ruheT += dt; for k: float in [2., 4.]: if vor < k and ruheT >= k: _ton(int(k / 2.))
	if ruheT > 6.: _loese()
func _ton(k: int) -> void: sp.klang.spiel("ting", sp.ninja.global_position, -7., .6 + .2 * k); sp.druckwelle(sp.ninja.global_position, 1. + .5 * k, Spiel.GOLD, .5, true)
func druck(a: String) -> void:
	if not gilt(): return
	var n := sp.ninja
	match art():
		"wache" when a == "wache": _schritt(3)
		"holz" when a == "wache":
			if sp.meer.an and sp.meer.trocken(n.global_position): _schritt(3)
			else: folge.clear()
		"trank" when a == "trank" and n.leben >= n.maxLeben and n.flaschen > 0: n.flaschen -= 1; sp.blut.lache(n.global_position + Ninja.richt(n.yaw) * .8, 1.1); sp.klang.spiel("platsch", n.global_position, 0., .9); _loese()
func _schritt(soll: int) -> void:
	folge.append(0.); _ton(folge.size()); if folge.size() >= soll: _loese()
# Gemeldet, wenn es wirklich geschieht
func lampe() -> void: if gilt() and art() == "lampe": _loese()
func hieb(d: Vector3) -> void:
	if not gilt() or art() != "hieb": return
	if d.normalized().z < -.8: _schritt(3)
	else: folge.clear()
func dash(d: Vector3) -> void:
	if not gilt() or art() != "dash": return
	if not folge.is_empty() and d.dot(richt) > -.5: folge.clear()
	if not folge.is_empty() and folge[0] > 3.5: folge.clear()
	richt = d; _schritt(3)
func _loese() -> void:
	var L := sp.lauf; var g := L.gebiet(); gelaufen.append(g); offen = g; var o := sp.ninja.global_position; sp.klang.spiel("einzug", o, 0., .8); sp.klang.spiel("gong", o, -2., 1.3); for i in 3: sp.nach(.01 + .16 * i, func() -> void: sp.druckwelle(o, 3. + 3. * i, Spiel.GOLD, .9, true), L)
	sp.ruettel = .5; Werk.geloest[g] = true; Werk.sichere(); sp.tat("raetsel"); if Werk.geloest.size() >= ALLE.size(): sp.tat("alleraetsel")
	sp.anzeige.meldung("The Paper Tears", "The sentence was meant for you. Go and look."); L.geheimtor()
