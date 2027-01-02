class_name Film extends RefCounted
# Der letzte Finisher, aufgezeichnet: Haltung und Ort beider Figuren je Bild, dazu der Ablauf (Hiebe, Blut, Schnitt). Abgespielt wird er im angehaltenen Spiel mit einer Nachbildung des Opfers, der Kampf selbst merkt davon nichts.
const MASSE := ["akzent", "glut", "saat", "blut", "da", "tarn"]; const NACH := 1.5; const TEMPO := .3
var sp: Spiel; var auf := {}; var band := {}; var laeuft := false; var haelt := false; var t := 0.; var bild := 0; var naechstes := 0; var puppe: Koerper; var geschnitten := false; var _ruhe := {}; var hiebe: Array[Hieb] = []; var runden := 0; var tempo := TEMPO
func _init(s: Spiel) -> void: sp = s
func leere() -> void: auf = {}; band = {}
func beginne(n: Ninja, g: Samurai) -> void:
	var W := {}; for k: String in MASSE: W[k] = g.netz.get_instance_shader_parameter(k)
	auf = {"n": n, "meister": g.boss and g.punkte <= 1, "titel": g.titel, "g": g, "fin": n.fin, "ziel": n.ziel, "o": n.finO, "modell": g.name_, "waffe": g.schwert.mesh, "schwert": g.schwert.visible, "masse": W, "teilt": g.punkte <= 1, "bilder": [], "raum": sp.lauf.stufe, "yaw": sp.kamYaw}
# Jedes Bild: was die beiden gerade tun. Ist der Ninja fertig, wird aus der Aufnahme das Band
func takt() -> void:
	if auf.is_empty(): return
	if not is_instance_valid(auf["n"]): auf = {}; return
	var n: Ninja = auf["n"]; var g: Variant = auf["g"]; var B: Array = auf["bilder"]
	if n.zustand != Ninja.FINAL or n.fin != auf["fin"]:
		if B.size() > 8: band = auf
		auf = {}; return
	if not B.is_empty() and n.t <= float(B[-1]["t"]): return
	B.append({"t": n.t, "n": _lage(n), "l": n.links.transform, "g": _lage(g) if is_instance_valid(g) and (g as Node3D).visible else (B[-1]["g"] if not B.is_empty() else [])})
static func _lage(k: Koerper) -> Array: return [k.global_transform, k.D.duplicate(), k.schwert.transform]
# Wer den Finisher gefuehrt hat: zu zweit kann es auch der Schatten sein
func wer() -> Ninja: return band["n"]
func groesse() -> float: return puppe.scale.y if is_instance_valid(puppe) else 1.
func da() -> bool: return not band.is_empty() and is_instance_valid(band["n"]) and int(band["raum"]) == sp.lauf.stufe
func mitte() -> Vector3: return (band["o"] as Vector3) * Vector3(1, 0, 1) + Vector3(0, 1.1, 0)
func los(langsam := TEMPO) -> void:
	tempo = langsam
	laeuft = true; haelt = false; runden = 0; _ruhe = {"n": _lage(wer()), "sichtbar": [], "tempo": Engine.time_scale, "stuecke": [], "laufend": sp.schnitt.laufend}; sp.schnitt.laufend = []
	if is_instance_valid(band["g"]) and (band["g"] as Node3D).visible: (band["g"] as Node3D).visible = false; _ruhe["sichtbar"].append(band["g"])
	for L: Array in [sp.zeichenpool, sp.funken, sp.wellen_, sp.gegner]:
		for m: Variant in L:
			if is_instance_valid(m) and (m as Node3D).visible:
				(m as Node3D).visible = false; if m is Samurai: _ruhe["sichtbar"].append(m)
	for b in sp.schnitt.stuecke: if is_instance_valid(b): b.visible = false; _ruhe["stuecke"].append(b)
	_wach(true); _vorn()
func _wach(ja: bool) -> void:
	for k: Node in [sp.blut, sp.schnitt]: k.process_mode = Node.PROCESS_MODE_ALWAYS if ja else Node.PROCESS_MODE_INHERIT
	for h in hiebe: if is_instance_valid(h): h.process_mode = Node.PROCESS_MODE_ALWAYS if ja else Node.PROCESS_MODE_DISABLED
	PhysicsServer3D.set_active(ja); Engine.time_scale = tempo if ja else 1.
# An den Anfang: Reste der letzten Runde weg, neue Nachbildung
func _vorn() -> void:
	t = 0.; bild = 0; naechstes = 0; geschnitten = false; runden += 1; _raeume()
	var N_: PackedStringArray = str(band["modell"]).split("+"); puppe = Koerper.new(); sp.add_child(puppe); puppe.bau(N_[0], N_[1] if N_.size() > 1 else ""); puppe.schwert.mesh = band["waffe"]; puppe.schwert.visible = band["schwert"]
	for k: String in MASSE: if band["masse"][k] != null: puppe.setze(k, band["masse"][k])
	puppe.setze("da", 1.); _zeige(0.)
func _raeume() -> void:
	if is_instance_valid(puppe): puppe.queue_free()
	puppe = null
	for h in hiebe: if is_instance_valid(h): h.queue_free()
	hiebe.clear(); var S := sp.schnitt
	for i in range(S.laufend.size() - 1, -1, -1):
		if int(S.laufend[i].get("id", -1)) >= 0: S._fertig(S.laufend[i], true)
		S.laufend.remove_at(i)
	for i in range(S.stuecke.size() - 1, -1, -1): if not S.stuecke[i] in _ruhe["stuecke"]: S.stuecke[i].queue_free(); S.stuecke.remove_at(i)
func _stelle(k: Koerper, a: Array, b: Array, u: float) -> void:
	if a.is_empty() or b.is_empty(): return
	k.global_transform = (a[0] as Transform3D).interpolate_with(b[0], u); for i in k.D.size(): k.D[i] = (a[1][i] as Transform3D).interpolate_with(b[1][i], u); k.skel.set_bone_pose_position(i, k.D[i].origin); k.skel.set_bone_pose_rotation(i, k.D[i].basis.get_rotation_quaternion())
	k.schwert.transform = (a[2] as Transform3D).interpolate_with(b[2], u)
func _zeige(z: float) -> void:
	var B: Array = band["bilder"]; while bild < B.size() - 2 and float(B[bild + 1]["t"]) < z: bild += 1
	var a: Dictionary = B[bild]; var b: Dictionary = B[mini(bild + 1, B.size() - 1)]; var u := clampf((z - float(a["t"])) / maxf(.0001, float(b["t"]) - float(a["t"])), 0., 1.); _stelle(wer(), a["n"], b["n"], u); wer().links.transform = (a["l"] as Transform3D).interpolate_with(b["l"], u)
	if not geschnitten and is_instance_valid(puppe): _stelle(puppe, a["g"], b["g"], u)
func dauer() -> float: return maxf(float(band["bilder"][-1]["t"]), float(band["fin"]["schnitt"]) + float(band["fin"]["fall"])) + NACH
# dt ist schon verlangsamt
func lauf(dt: float) -> void:
	if not laeuft or haelt: return
	t += minf(dt, .03); _zeige(t); wer().tuch(dt); var A: Array = band["fin"]["ablauf"]
	while naechstes < A.size() and t >= float(A[naechstes][0]): _schritt(A[naechstes][1], A[naechstes][2]); naechstes += 1
	if t > dauer(): _vorn()
func halte(ja: bool) -> void:
	if haelt == ja: return
	haelt = ja; _wach(not ja)
func _schritt(was: String, x: Array) -> void:
	var n := wer(); var d: Vector3 = band["ziel"]; var yaw := Ninja.winkel(d); var o := n.global_position
	match was:
		"hieb":
			var b := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, deg_to_rad(float(x[1]))); var h: Hieb
			if x.size() > 4: h = Hieb.neu(sp, n, b, float(x[2]), float(x[3]), float(x[4]), float(x[5]), float(x[6]), .4)
			else: h = Hieb.neu(sp, n, b, float(x[2]), 0, 0, 1, .5, .5, float(x[3])); h.global_position = (band["o"] as Vector3) + Vector3(0, float(x[2]), 0) - d * float(x[3]) * .5
			h.blutig(); h.process_mode = Node.PROCESS_MODE_ALWAYS; hiebe.append(h); _ton("hieb%d" % (randi() % 3), -5., .8)
		"blut": _spritz(x[1], d.rotated(Vector3.UP, -deg_to_rad(float(x[2]))), float(x[3])); _ton("schnitt%d" % (randi() % 3), -4., .8)
		"ring": sp.blut.stoss(o * Vector3(1, 0, 1) + Vector3(0, .2, 0), Vector3.ZERO, float(x[1]) * .9, true, .4)
		"klang": _ton(x[1], float(x[2]) - 2., float(x[3]) * .75)
		"schnitt":
			_ton("schnitt1", -2., .7); _ton("wumm", -1., .8); if not is_instance_valid(puppe): return
			var F: Dictionary = band["fin"]; for e: Array in F["E"]: _spritz(e[0], d, 1.1)
			if band["teilt"]: geschnitten = true; var E := Samurai.ebenen(puppe, F, d); sp.schnitt.teile(puppe, E[0], E[2], F["fall"], .5, E[1])
func _spritz(teil: String, r: Vector3, menge: float) -> void: if is_instance_valid(puppe): sp.blut.spritz(puppe.global_transform * puppe.D[Finisher.TEILE[teil]].origin, r.normalized(), menge)
func _ton(k: String, db: float, tempo: float) -> void: if runden < 2: sp.klang.spiel(k, sp.ninja.global_position, db, tempo)
func schluss() -> void:
	if not laeuft: return
	laeuft = false; _raeume(); sp.schnitt.laufend = _ruhe["laufend"]; _wach(false); haelt = false; var a: Array = _ruhe["n"]; if is_instance_valid(band["n"]): _stelle(wer(), a, a, 0.)
	Engine.time_scale = _ruhe["tempo"]
	for g: Variant in _ruhe["sichtbar"]: if is_instance_valid(g): (g as Node3D).visible = true
	for b: Variant in _ruhe["stuecke"]: if is_instance_valid(b): (b as Node3D).visible = true
