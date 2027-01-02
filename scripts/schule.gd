class_name Schule extends Node
# Uebung beim allerersten Start, spaeter unter Trials: eine Sache nach der anderen gegen einen Gegner, der nur das tut, was gerade dran ist. Tab ueberspringt
# Schritt = [Titel, Tasten [[Name, Wort]], Erklaerung, wie oft]
const SCHRITTE := [
	["WALK", "laufen", "move", "The whole floor is yours.", 1], ["STRIKE", "hieb", "strike", "Three strikes make a chain. The last one hits hardest.", 5], ["DASH", "sprung", "dash", "Fast, and nothing can touch you halfway through.", 2],
	["DEFLECT", "wache", "deflect", "Press as his blade comes down, when the light reaches the tip.", 3], ["GOLD", "sprung", "dash", "Golden attacks go through any guard. Do not block. Dash.", 2],
	["SEAL", "iai", "plant a seal", "You dash through him and leave a seal. It bursts and wounds him from inside.", 2], ["FINISH", "hieb", "finish him", "A broken enemy kneels. Step up and end it.", 2], ["DRINK", "trank", "drink", "The gourd closes two wounds. Find a quiet moment for it.", 1]]
var sp: Spiel; var i := -1; var n := 0; var t := 0.; var fertigT := -1.; var weg := 0.; var war := false; var vorO := Vector3.ZERO; var ruhe := 0.; var stand := 0; var feld := Control.new(); var gold := false; var schluss := false
func _ready() -> void: feld.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); feld.mouse_filter = Control.MOUSE_FILTER_IGNORE; feld.draw.connect(_male); sp.anzeige.schilder.add_sibling(feld); vorO = sp.ninja.position; tree_exiting.connect(feld.queue_free)
func los() -> void:
	if Stimmen.stumm: _naechster(); return
	sp.anzeige.rede.auf("inkstone", PackedStringArray(["Ah. It stands. Good.", "I am the Inkstone. I drew you just now, so let us see whether the arm works.", "I have put someone in front of you. He is only a sketch. Do not be polite."]), _naechster)
func _kann(k: String) -> int: return int(sp.anzeige.kann.get(k, 0))
func _naechster() -> void:
	i += 1; n = 0; t = 0.; fertigT = -1.; war = false; ruhe = .8; weg = 0.; vorO = sp.ninja.position
	if i >= SCHRITTE.size(): _schluss(); return
	stand = _kann({3: "parade", 6: "finisher", 7: "trank"}.get(i, "")); if i == 7: sp.ninja.leben = mini(2, sp.ninja.leben); sp.ninja.flaschen = maxi(1, sp.ninja.flaschen)
func _schluss() -> void:
	if schluss: return
	schluss = true; Stimmen.kennt["_geuebt"] = true; Stimmen.sichere()
	if Stimmen.stumm: _heim(); return
	sp.anzeige.rede.auf("inkstone", PackedStringArray(["That will do. The arm works. The rest is the road.", "Come to the studio first. Everyone is waiting to have an opinion about you."]), _heim)
func _heim() -> void: sp.uebung = false; sp.ins_atelier()
func ueberspringe() -> void: if not schluss: sp.klang.spiel("blink", Vector3.ZERO, -10.); schluss = true; Stimmen.kennt["_geuebt"] = true; Stimmen.sichere(); _heim()
func _gegner() -> Samurai: return sp.gegner[0] if not sp.gegner.is_empty() and is_instance_valid(sp.gegner[0]) and sp.gegner[0].lebt() else null
func _process(dt: float) -> void:
	t += dt; feld.queue_redraw(); if i < 0 or i >= SCHRITTE.size() or sp.anzeige.redet(): return
	var N_ := sp.ninja; if i != 7: N_.leben = N_.maxLeben
	elif N_.leben > 2 and fertigT < 0. and _kann("trank") == stand: N_.leben = 2
	if fertigT >= 0.:
		fertigT += dt; if fertigT > .9 and N_.zustand in [Ninja.FREI, Ninja.WACHE]: _naechster()
		return
	var g := _gegner(); ruhe -= dt
	if g == null and i != 0 and i != 7 and N_.zustand != Ninja.FINAL and sp.gegner.is_empty() and ruhe <= 0.: sp._spawne(); g = sp.gegner[0]; g.lebenMax = 20.; g.leben = 20.; ruhe = 1.3
	if g != null:
		g.warte = 9.; if i < 6 and g.zustand != Samurai.FINAL: g.leben = g.lebenMax; g.innen = minf(g.innen, g.lebenMax * .4)
		if i in [3, 4] and g.zustand in [Samurai.NAH, Samurai.KREIS] and not g.marke and ruhe <= 0.: ruhe = 1.4; g.kette = [[["hoch", "quer"][randi() % 2] if i == 3 else ["stich", "feger"][randi() % 2], .95]]; g.kettenI = 0; g.marke = true
		if i == 6 and g.zustand in [Samurai.NAH, Samurai.KREIS, Samurai.BLOCK, Samurai.WEH] and ruhe <= 0.: g.lebenMax = 2.; g.leben = 2.; g.brich(); ruhe = 2.
	var vorher := n
	match i:
		0: weg += N_.position.distance_to(vorO); vorO = N_.position; if weg > 5.: n = 1
		1: var h := N_.zustand == Ninja.HIEB and N_.getroffen; if h and not war: n += 1
		2: var s := N_.zustand == Ninja.SPRUNG; if s and not war: n += 1
		3: n = _kann("parade") - stand
		4:
			var s := N_.zustand == Ninja.SPRUNG; if s and not war and g != null and g.gefaehrlich() and g.zustand in [Samurai.AUS, Samurai.SCHLAG]: gold = true
			if gold and (g == null or not g.zustand in [Samurai.AUS, Samurai.SCHLAG]): gold = false; if N_.zustand != Ninja.WEH: n += 1
		5: N_.tinte = N_.maxTinte; var s := g != null and g.siegel > 0; if s and not war: n += 1
		6: n = _kann("finisher") - stand
		7: n = _kann("trank") - stand
	war = {1: N_.zustand == Ninja.HIEB and N_.getroffen, 2: N_.zustand == Ninja.SPRUNG, 4: N_.zustand == Ninja.SPRUNG, 5: g != null and g.siegel > 0}.get(i, false)
	if n > vorher: sp.klang.spiel("ting", N_.position, -5., 1. + n * .08)
	if n >= int(SCHRITTE[i][4]): n = SCHRITTE[i][4]; fertigT = 0.; sp.klang.spiel("gong", N_.position, -9., 1.3)
func _male() -> void:
	if i < 0 or i >= SCHRITTE.size() or sp.anzeige.redet() or schluss: return
	var S: Array = SCHRITTE[i]; var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort"); var W := feld.size.x; var a := clampf(t / .25, 0., 1.); var y := 92. - 30. * (1. - a); var hell := Color(.96, .955, .945, a); var schwarz := Color(.03, .03, .03, a); var fertig := fertigT >= 0.
	var tb := laut.get_string_size(Deutsch.t(S[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 56).x; var eb := wort.get_string_size(Deutsch.t(S[3]), HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x; var k := "%d OF %d" % [i + 1, SCHRITTE.size()]; var kb := laut.get_string_size(Deutsch.t(k), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	Bilder.kasten(feld, Rect2(W * .5 - tb * .5 - 44., y, tb + 88., 78.), Color(.1, .5, .34, a) if fertig else schwarz, 4., hell); feld.draw_string(laut, Vector2(W * .5 - tb * .5, y + 60.), Deutsch.t(S[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 56, hell)
	Bilder.kasten(feld, Rect2(W * .5 - tb * .5 - 60., y - 30., kb + 36., 36.), Color(.8, .02, .04, a)); feld.draw_string(laut, Vector2(W * .5 - tb * .5 - 42., y - 3.), Deutsch.t(k), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, hell)
	Bilder.kasten(feld, Rect2(W * .5 - eb * .5 - 30., y + 84., eb + 60., 46.), hell, 3., schwarz); feld.draw_string(wort, Vector2(W * .5 - eb * .5, y + 116.), Deutsch.t(S[3]), HORIZONTAL_ALIGNMENT_LEFT, -1, 27, schwarz)
	var m: int = S[4]; if m > 1: for j in m: Bilder.raute(feld, Vector2(W * .5 + (j - (m - 1) * .5) * 34., y + 156.), 13., j < n, Color(.0, .75, .5, a), hell)
	sp.anzeige.tasten(feld, [sp.anzeige._t(S[1], S[2])], Vector2(W * .5, feld.size.y - 128.), a); sp.anzeige.tasten(feld, [sp.anzeige._t("rolle", "skip practice")], Vector2(W - 190., feld.size.y - 50.), a * .9)
