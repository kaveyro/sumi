class_name Mitlauf extends Node3D
# Tagesrolle mit Schatten: der beste Versuch von heute laeuft als Tuscheschatten mit. Aufgenommen wird nur im Kampf, zwoelfmal je Sekunde: Ort, Richtung und Haltung.
# Er kaempft nicht und steht niemandem im Weg. Wer ein anderes Tor nimmt als damals, geht diesen Raum allein
const TAKT := 1. / 12.; const LANG := 1800; const SATZ := 36; const GROSS := 24 * 1024 * 1024
static var datei := "user://schatten.bin"; static var halb := "user://schatten_neu.bin"      # Pruefungen biegen das um
var sp: Spiel; var L: Lauf; var alt := {}; var neu := {}; var t := 0.; var nT := 0.; var laeuft := false; var von := {}; var auf := PackedByteArray(); var n_ := 0; var k: Koerper; var da := 0.; var raumNr := 0; var vorsprung := 0.; var verglichen := 0; var wo := ""; var was := 0
static func lies(p: String, tag: String) -> Dictionary:
	if not FileAccess.file_exists(p): return {}
	var b := FileAccess.get_file_as_bytes(p); if b.size() < 8 or b.size() > GROSS or b[0] != 31 or b[1] != 139: return {}
	var r := b.decompress_dynamic(GROSS, FileAccess.COMPRESSION_GZIP); if r.size() < 8: return {}
	var d: Variant = bytes_to_var(r); if not d is Dictionary or not (d as Dictionary).has_all(["tag", "stufe", "zeit", "waffe", "raeume"]) or not d["raeume"] is Dictionary or str(d["tag"]) != tag or not Werk.WAFFEN.has(d["waffe"]): return {}
	for x: Variant in (d["raeume"] as Dictionary).values(): if not x is Dictionary or not (x as Dictionary).has_all(["raum", "art", "t", "d"]) or not x["d"] is PackedByteArray or not (x["t"] is float) or (x["d"] as PackedByteArray).size() % (SATZ * 2) != 0: return {}
	return d
static func schreibe(p: String, d: Dictionary) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE); if f == null: return
	f.store_buffer(var_to_bytes(d).compress(FileAccess.COMPRESSION_GZIP)); f.close()
func _init(l: Lauf) -> void:
	L = l; sp = l.sp; alt = lies(datei, l.tagName); neu = {"tag": l.tagName, "stufe": 0, "zeit": 0., "waffe": sp.ninja.waffe, "raeume": {}}
func wieder() -> void: var d := lies(halb, L.tagName); if not d.is_empty(): neu = d
func raum() -> void:
	_schluss(); _weg(); t = 0.; nT = 0.; n_ = 0; auf = PackedByteArray(); raumNr = L.stufe; wo = L.raum; was = L.art; laeuft = L.phase == Lauf.KAMPF; var x: Dictionary = (alt["raeume"] as Dictionary).get(raumNr, {}) if not alt.is_empty() else {}
	von = x if laeuft and not x.is_empty() and str(x["raum"]) == L.raum and int(x["art"]) == L.art and (x["d"] as PackedByteArray).size() > 0 else {}
	if von.is_empty(): return
	k = Koerper.new(); add_child(k); k.bau("leib_ninja", "hut_kasa", Werk.WAFFEN[alt["waffe"]]["netz"]); k.setze("da", 0.); k.setze("akzent", Vector3(.16, .5, .42)); k.setze("glut", Spiel.JADE); k.setze("tarn", .55); k.netz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; k.schwert.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; da = 0.
func _weg() -> void: if is_instance_valid(k): k.queue_free(); k = null
func takt(dt: float) -> void:
	if laeuft and L.phase != Lauf.KAMPF: _fertig()
	if laeuft and sp.fahrtK.is_empty() and sp.ninja.zustand != Ninja.TOT:
		t += dt; nT -= dt; if nT <= 0. and n_ < LANG: nT += TAKT; _nimm()
	if k == null: return
	var D: PackedByteArray = von["d"]; var N := D.size() / (SATZ * 2); var u := t / TAKT; var i := int(u); var aus := i >= N - 1 or not laeuft
	da = move_toward(da, 0. if aus else 1., dt * 2.5); k.visible = da > .01; k.setze("da", da)
	if aus:
		if da <= .01: sp.blut.stoss(k.global_position + Vector3(0, .9, 0), Vector3.ZERO, 1.8, false, .5); _weg()
		return
	var a := _satz(D, i); var b := _satz(D, i + 1); var w := u - i; var q := PackedFloat32Array(); q.resize(SATZ - 4); for j in SATZ - 4: var e := b[j + 4] - a[j + 4]; q[j] = a[j + 4] + (e if absf(e) < 180. else 0.) * w
	k.global_position = Vector3(a[0], a[1], a[2]).lerp(Vector3(b[0], b[1], b[2]), w); k.rotation.y = lerp_angle(a[3], b[3], w); k.stelle(q)
static func _satz(D: PackedByteArray, i: int) -> PackedFloat32Array:
	var r := PackedFloat32Array(); r.resize(SATZ); var o := i * SATZ * 2; for j in SATZ: r[j] = D.decode_half(o + j * 2)
	return r
func _nimm() -> void:
	var n := sp.ninja; if n.p.size() != SATZ - 4: return
	var o := auf.size(); auf.resize(o + SATZ * 2); var X := [n.global_position.x, n.global_position.y, n.global_position.z, wrapf(n.yaw, -PI, PI)]; for j in 4: auf.encode_half(o + j * 2, X[j])
	for j in SATZ - 4: auf.encode_half(o + 8 + j * 2, n.p[j])
	n_ += 1
# Der Raum ist geschafft: aufheben und mit dem Schatten vergleichen
func _fertig() -> void:
	laeuft = false; _schluss(); if sp.vorbei or von.is_empty() or L.phase == Lauf.WECHSEL: return
	var d := float(von["t"]) - t; vorsprung += d; verglichen += 1; sp.anzeige.meldung("Ahead of your shadow" if d >= 0. else "Your shadow was faster", "%.1f seconds in this room, %.1f so far." % [absf(d), vorsprung])
func _schluss() -> void:
	if n_ == 0: return
	(neu["raeume"] as Dictionary)[raumNr] = {"raum": wo, "art": was, "t": t, "d": auf}; n_ = 0; schreibe(halb, neu)
# Am Ende des Laufs: weiter gekommen, oder gleich weit und schneller? Dann ist das der neue Schatten
func ende() -> void:
	laeuft = false; _schluss(); _weg(); neu["stufe"] = L.stufe + int(L.sieg); neu["zeit"] = L.zeit; if FileAccess.file_exists(halb): DirAccess.remove_absolute(halb)
	if (neu["raeume"] as Dictionary).is_empty(): return
	if alt.is_empty() or int(neu["stufe"]) > int(alt["stufe"]) or int(neu["stufe"]) == int(alt["stufe"]) and float(neu["zeit"]) < float(alt["zeit"]): schreibe(datei, neu); alt = neu
