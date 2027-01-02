class_name Hoefling extends Taenzerin
# Hoefling am Court of Masks. maske bestimmt, wie er kaempft: oni schwer und unaufhaltsam, noh deckt und antwortet, fuchs steht ploetzlich hinter dir und wirft. Ohne Maske ist er ein leeres Gewand, das nur eines will: ein Gesicht.
# Als meister steht er im Duell: The Chamberlain. Er wechselt das Gesicht nach jeder Kette
const KETTEN_O := [[["hoch", .86], ["quer", .6]], [["feger", 1.05]], [["hoch", .8], ["hoch", .62]], [["quer", .7], ["feger", .98]]]
const KETTEN_N := [[["quer", .58], ["quer", .4]], [["quer", .54], ["hoch", .5]], [["stich", .98]]]
const KETTEN_F := [[["hinter", .92]], [["wurf", .8]], [["hinter", .88], ["quer", .42]], [["wurf", .7], ["hinter", .8]]]
const KETTEN_L := [[["quer", .95]], [["hoch", 1.]]]
const KETTEN_K := {"oni": [[["hoch", .7], ["quer", .5], ["feger", .9]], [["feger", .92], ["hoch", .6]]], "noh": [[["quer", .48], ["quer", .34], ["quer", .34], ["hoch", .5]], [["stich", .86], ["quer", .4]]], "fuchs": [[["hinter", .74], ["hinter", .62]], [["wurf", .62], ["wurf", .44], ["hinter", .66]]]}
const WAFFE := {"oni": "keule", "noh": "hofklinge", "fuchs": "kodachi", "": "kodachi"}; const LEBEN_ := {"oni": 13., "noh": 9.5, "fuchs": 7.5, "": 3.6}
var maske := "?"; var gesprungen := false; var kreist: Array[MeshInstance3D] = []
func _gestalt() -> void:
	var m := maske; super(); maske = m if m != "?" else Hof.ARTEN.pick_random(); satz["hinter"] = (Posen.sam["quer"] as Dictionary).duplicate(); wirft = "fuchsfeuer"; titel = "THE CHAMBERLAIN"; ruhe = "ruhe"; scale = Vector3.ONE * (1.2 if meister else randf_range(1., 1.04))
	lebenMax = (37. if meister else float(LEBEN_[maske]) + (sp.lauf.st() * .95 if maske != "" else 0.)) * zf(); leben = lebenMax; _gesicht(); setze("da", 0.)
	if meister: for a: String in Hof.ARTEN: var k := MeshInstance3D.new(); k.mesh = Hof.netz(a); k.material_override = material(); k.top_level = true; add_child(k); Hof.faerbe(k, a); kreist.append(k)
func _gesicht() -> void:
	wer = 32 + (Hof.ARTEN + [""]).find(maske); tausche("samurai_hoefling", "kopf_hof_" + (maske if maske != "" else "leer"), WAFFE[maske]); setze("akzent", Hof.STOFF[maske]); setze("glut", Hof.TON[maske]); sattel = 0.
	spitze = {"oni": 1.05, "noh": .9}.get(maske, .6); griffweite = -.12; tempo_ = {"oni": 4.2, "noh": 4.6, "fuchs": 6., "": 3.6}[maske]; fern = {"oni": 3., "noh": 2.7, "fuchs": 4.8, "": 4.4}[maske]; blockMax = {"noh": 1}.get(maske, 3); zaeh = .4 if maske == "noh" else .7
# Er setzt eine Maske auf und ist von da an, was sie ist
func setze_auf(a: String) -> void:
	var leer := maske == ""; maske = a; _gesicht(); if leer: lebenMax = (float(LEBEN_[a]) * .8 + sp.lauf.st() * .8) * zf(); leben = lebenMax; innen = 0.
	var k := global_position + Vector3(0, 1.6, 0); sp.funke(k, 2.4, Hof.TON[a]); sp.klang.spiel("einzug", k, -4., 1.5); sp.klang.spiel("knack", k, -4., 1.2); sp.druckwelle(global_position, 1.8, Hof.TON[a], .4, true); start = p.duplicate(); mische = 1.; warte = .9; kette = []; marke = false; setze("da", 1.)
func _verliere(d: Vector3) -> void:
	if maske == "" or meister and punkte > 1 and zustand == TOT: return
	var a := maske; sp.hof.wirf(global_transform * D[KOPF].origin, a, d); sp.hof.verloren += 1; if not meister: maske = ""; _gesicht()
func brich() -> void:
	var d := (global_position - sp.ninja.global_position) * Vector3(1, 0, 1); super(); _verliere(d.normalized().rotated(Vector3.UP, randf_range(-.9, .9)))
func stirb(ebene: Basis, hoehe: float, d: Vector3, wucht: float, wart: float) -> void:
	if maske != "" and not meister: sp.hof.wirf(global_transform * D[KOPF].origin, maske, d)
	_ohne(); super(ebene, hoehe, d, wucht, wart)
func vollstreckt(f: Dictionary) -> void: _ohne(); super(f)
func _ohne() -> void:
	for m in kreist: if is_instance_valid(m): m.queue_free()
	kreist.clear()
func steht_auf(d: Vector3) -> void: super(d); _wechsle()
func _wechsle() -> void: maske = Hof.ARTEN[(Hof.ARTEN.find(maske) + 1) % 3]; _gesicht(); if wut: setze("glut", Vector3(1., .14, .06))
func _los() -> void:
	super(); gesprungen = false; if not meister or zustand == TOT: return
	_wechsle(); setze("da", 1.); var k := global_position + Vector3(0, 1.7, 0); sp.funke(k, 1.8, Hof.TON[maske]); sp.klang.spiel("knack", k, -7., 1.4)
# Ein leeres Gewand sucht ein Gesicht. Liegt eines irgendwo, vergisst es den Kampf
func _lenke(soll: Vector3, ab_: float, r: Vector3) -> Vector3:
	if maske != "" or meister: return soll
	var x := sp.hof.naechste(global_position); if x.is_empty(): return soll
	marke = false; warte = maxf(warte, .6); var d := (x["zu"] as Vector3) - global_position; d.y = 0.
	if d.length() < .75: var a: String = x["a"]; sp.hof.nimm(x); setze_auf(a); return Vector3.ZERO
	return d.normalized() * 3.1 if ab_ > 1.2 else d.normalized() * 3.1 - r
func naehe() -> float: return {"wurf": 8., "hinter": 8.5, "stich": 4.4}.get(kette[0][0], 2.9)
func gefaehrlich() -> bool: return schlagart in ["feger", "stich"]
func gerade() -> bool: return schlagart in ["wurf", "stich"]
func _waehle_kette() -> void:
	kettenI = 0; if probe != "": kette = [[probe, .85]]; return
	var K: Array = KETTEN_K[maske] if meister else {"oni": KETTEN_O, "noh": KETTEN_N, "fuchs": KETTEN_F, "": KETTEN_L}[maske]; kette = (K.pick_random() as Array).duplicate()
func _gegenschlag() -> void: kettenI = 0; kette = [["quer", .5], ["quer", .36]] if maske == "noh" else [["quer", .55]]
func _hole_aus(schnell := 1.) -> void: super(schnell); gesprungen = false; eigen = schlagart in ["wurf", "tanz", "zug"]
func deckt(von_: Vector3) -> bool: return maske in ["noh", "oni"] and super(von_)
func _process(dt: float) -> void:
	# Fuchs: er loest sich auf und steht hinter dir. Danach bleibt genug Zeit, sich umzudrehen
	if zustand == AUS and schlagart == "hinter" and bann <= 0.:
		var u := t / maxf(ausT, .1); setze("da", 1. - smoothstep(.08, .26, u) if not gesprungen else smoothstep(.3, .44, u))
		if u > .28 and not gesprungen:
			gesprungen = true; var n := sp.ninja; var o := global_position; var d := n.global_position - o; d.y = 0.; var ziel_ := sp.halte(n.global_position + (d.normalized() if d.length() > .1 else Ninja.richt(yaw)) * 1.9, .5); ziel_.y = 0.
			for q: Vector3 in [o, ziel_]: sp.funke(q + Vector3(0, 1.1, 0), 1.8, Hof.TON["fuchs"]); sp.blut.stoss(q + Vector3(0, .8, 0), Vector3.ZERO, 1.5, false, .4)
			global_position = ziel_; yaw = Ninja.winkel(n.global_position - ziel_); v = Vector3.ZERO; fx = PackedFloat32Array(); sp.klang.spiel("sprung", ziel_, 0., 1.4); sp.klang.spiel("ting", ziel_, -3., 1.3)
	elif gesprungen and zustand != AUS: gesprungen = false; setze("da", 1.)
	if maske == "" and zustand in [NAH, KREIS]: sattel = .1 + .06 * sin(sp.zeit * 2.6 + saat)
	else: sattel = move_toward(sattel, 0., dt)
	super(dt)
	if not kreist.is_empty():
		var h := (global_transform * D[KOPF]).origin; for i in kreist.size(): var w := sp.zeit * 1.3 + TAU * i / 3.; kreist[i].visible = visible and zustand not in [TOT] and Hof.ARTEN[i] != maske; kreist[i].global_transform = Transform3D((Basis(Vector3.UP, w + PI / 2.)).scaled(Vector3.ONE * 1.2), h + Vector3(cos(w) * .75, .2 + .07 * sin(w * 2.), -sin(w) * .75))
