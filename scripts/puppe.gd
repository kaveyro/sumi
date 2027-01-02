class_name Puppe extends Krieger
# Gliederpuppe des Shadow Theatre. Ohne Leben sackt sie in ihren Faeden zusammen und wird wieder hochgezogen, bis jemand die Faeden durchtrennt: mit einem Finisher oder einem Siegel
# gestalt: "" gewoehnlich, "reiher" und "schatten" sind die Huellen besiegter Meister, die The Puppeteer spaeter fuehrt
const KETTEN_P := [[["quer", .62], ["hoch", .5]], [["hoch", .72]], [["quer", .56], ["quer", .36]], [["reiss", 1.35]], [["zug", .9]]]
const KETTEN_H := [[["zug", .85], ["zug", .5]], [["quer", .5], ["quer", .36], ["hoch", .5]], [["reiss", 1.2]]]
const HUELLE := {"": ["samurai_puppe", "kopf_puppe", "katana"], "reiher": ["samurai_puppe", "kopf_reiher2", "nodachi"], "schatten": ["samurai_puppe", "kopf_schatten", "kodachi"]}
const LIEGT := 3.4; static var _fw: StandardMaterial3D; static var _fm: BoxMesh
var gestalt := ""; var altT := -1.; var von := Vector3.ZERO; var ziel := Vector3.ZERO; var L := 5.; var schnur: Array[MeshInstance3D] = []; var los := false; var mal_ := 0
func _gestalt() -> void:
	S_ = Posen.sam; satz = {"reiss": Posen.reiher["sturz"], "zug": Posen.reiher["zug"]}; typ = SPEER; wer = 20; helm = true; auf = true; punkte = 1; punkteMax = 1; spitze = 1. if gestalt == "reiher" else .72; griffweite = -.15; tempo_ = 4.8; fern = randf_range(2.8, 3.8); blockMax = randi_range(2, 4); ruhe = ["ruhe", "ruhe1", "ruhe2"].pick_random(); titel = "PUPPET"
	rang = 0; lebenMax = (9. + sp.lauf.st() * .8 + (7. if gestalt != "" else 0.)) * zf(); leben = lebenMax; var H: Array = HUELLE[gestalt]; bau(H[0], H[1], H[2]); scale = Vector3.ONE * (1.16 if gestalt != "" else randf_range(.98, 1.03))
	setze("saat", saat); setze("da", 0.); setze("akzent", Vector3(.92, .62, .28)); setze("glut", Vector3(1., .74, .3) if gestalt == "" else Vector3(.85, .5, 1.)); faedeln(self, schnur, 3)
# Helle Faeden senkrecht nach oben, aus dem Bild hinaus
static func faedeln(k: Koerper, S: Array[MeshInstance3D], zahl: int) -> void:
	if _fm == null: _fw = StandardMaterial3D.new(); _fw.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _fw.albedo_color = Color(.95, .93, .88); _fm = BoxMesh.new(); _fm.size = Vector3(.018, 1., .018); _fm.material = _fw
	for i in zahl: var m := MeshInstance3D.new(); m.mesh = _fm; m.top_level = true; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; k.add_child(m); S.append(m)
static func spanne(m: MeshInstance3D, a: Vector3, b: Vector3, br := 1.) -> void:
	var y := b - a; var x := y.cross(Vector3(.3, .1, 1.)).normalized(); m.global_transform = Transform3D(Basis(x * br, y, x.cross(y.normalized()) * br), (a + b) * .5)
func gerade() -> bool: return schlagart == "zug"
func gefaehrlich() -> bool: return schlagart == "reiss"
func naehe() -> float: return {"reiss": 8., "zug": 6.4}.get(kette[0][0], 2.95)
func _klinge_von() -> Vector3: return griff + klinge * .1
func _klinge_bis() -> Vector3: return griff + klinge * (spitze * 1.3)
func haengt() -> bool: return amEnde and zustand in [PRALL, OFFEN]
func _waehle_kette() -> void:
	kettenI = 0; if probe != "": kette = [[probe, .9]]; return
	var K: Array = KETTEN_P if gestalt == "" else KETTEN_H; kette = (K.filter(func(k: Array) -> bool: return k[0][0] != "reiss" or sp.haerte() >= .9).pick_random() as Array).duplicate()
func _gegenschlag() -> void: kettenI = 0; kette = [["quer", .46]]
func _hole_aus(schnell := 1.) -> void:
	if kette.is_empty(): _waehle_kette()
	super(schnell); eigen = schlagart in ["reiss", "zug"]; altT = -1.; von = global_position; von.y = 0.; ziel = von; start[Posen.DR] = 0.
func _bei(x: float) -> bool: return t >= x and altT < x
func _aus_eigen(dt: float, ab: float, _r: Vector3) -> Vector3:
	var soll := Vector3.ZERO; dreh_ = 8. if t < ausT * .78 else 0.
	if schlagart == "reiss":      # die Faeden reissen sie hoch, der Schatten wandert mit, dann faellt sie
		direkt = true; var hoch := ausT * .36; if _bei(.12): sp.klang.spiel("zieh", global_position, -3., 1.5)
		if t > hoch:
			if altT <= hoch: falle(sp.ninja.global_position, ausT - t, 1.9, "")
			if not faelle.is_empty():
				var f := faelle.back() as Dictionary; if t < ausT - .36: var z: Vector3 = f["o"]; z = sp.halte(z.lerp(sp.ninja.global_position, 1. - exp(-dt * 6.)), .5); z.y = 0.; f["o"] = z; (f["f"] as Node3D).global_position = z + Vector3(0, .1, 0)
				ziel = f["o"]
			var o := global_position; o.y = 0.; soll = (o.lerp(ziel, 1. - exp(-dt * 9.)) - o) / maxf(dt, .001)
		luft = 5.2 * smoothstep(.1, hoch, t) * (1. - smoothstep(ausT - .16, ausT, t))
	altT = t
	if t > ausT:
		zustand = SCHLAG; t = 0.; altT = -1.; start = p.duplicate(); getan = false; abgelenkt_ = false; luft = 0.; var o := global_position; o.y = 0.; direkt = false
		if schlagart == "reiss": getan = true; sp.klang.spiel("bruch", o, -3., .7); sp.ruettel = maxf(sp.ruettel, .5)
		else:
			var d := Ninja.richt(yaw); von = o; L = clampf(ab + 1.8, 3., 6.6); ziel = sp.halte(o + d * L, .5); L = maxf(.5, ziel.distance_to(o)); direkt = true
			var h := Hieb.neu(sp, self, Basis(Vector3.UP, yaw), 1.2, 0, 0, 1, .5, .45, L + 1.); h.wer = null; h.global_position = o + Vector3(0, 1.2, 0) - d * .6; sp.klang.spiel("iai", o, -4., 1.2)
	return soll
func _schlag_eigen(dt: float, _ab: float, _r: Vector3) -> Vector3:
	var o := global_position; o.y = 0.; dreh_ = 0.; var soll := Vector3.ZERO; var n := sp.ninja
	if schlagart == "zug":
		if t < .18:
			var u := clampf(t / .17, 0., 1.); u = 1. - (1. - u) ** 2; soll = (von.lerp(ziel, u) - o) / maxf(dt, .001); var d := (ziel - von) / L; var z := n.global_position - von; z.y = 0.; var pr := z.dot(d)
			if not getan and u * L >= pr - .9: getan = true; if pr > -.4 and pr < L + .9 and (z - d * pr).length() < 1.: _trifft(n)
		else: direkt = false; getan = true
	if zustand != SCHLAG: return Vector3.ZERO
	if getan and t > .4 and kettenI + 1 < kette.size(): kettenI += 1; direkt = false; _hole_aus()
	elif t > (.85 if schlagart == "zug" else 1.1): _los()
	return soll
func _pose_eigen() -> PackedFloat32Array:
	if zustand == SCHLAG: return Posen.ablauf(start, art["keys"], t)
	if schlagart == "reiss": return Bewegung.misch(start, Posen.reiher["hocke"] if t < ausT * .2 else Posen.reiher["taucht"], smoothstep(0., .2, t if t < ausT * .2 else t - ausT * .2))
	return super()
func rest() -> float:
	if not eigen: return super()
	if schlagart == "reiss": return maxf(0., ausT - t) if zustand == AUS and global_position.distance_to(sp.ninja.global_position) < 2.8 else 9.
	var ab := global_position.distance_to(sp.ninja.global_position); return ausT - t + .1 * clampf(ab / 5., .2, 1.) if zustand == AUS else 9.
func reicht(o: Vector3) -> bool: return true if eigen else super(o)
# Ein Siegel an einer haengenden Puppe durchtrennt die Faeden
func treffer(schaden: float, richtung: Vector3, hiebdir: Vector3, ebene: Basis, hoehe: float, wucht: float) -> void:
	var hing := haengt(); super(schaden, richtung, hiebdir, ebene, hoehe, wucht)
	if zustand != TOT and hing and schaden > 1.3 and sp.ninja.zustand not in [Ninja.HIEB, Ninja.FINAL] and not sp.zweit.trifft_: reisst(richtung)
	elif zustand != TOT and hing: mal_ += 1; if mal_ >= 6: reisst(richtung)      # wer nur weiterschlaegt, schafft es auch, es dauert nur
func reisst(d: Vector3) -> void:
	if zustand in [TOT, FINAL] or todgeweiht: return
	_schnipp(); helm = false; leben = 0.; stirb(Basis(Vector3.UP, Ninja.winkel(d)) * Basis(Vector3.BACK, randf_range(-.6, .6)), 1.15, d if d.length() > .1 else Vector3.FORWARD, .7, 0.)
func _schnipp() -> void:
	if los: return
	los = true; sp.klang.spiel("splitter", global_position, -3., 1.5); for m in schnur: m.visible = false
	sp.blut.stoss(global_position + Vector3(0, 2., 0), Vector3.UP * 2., 1.4, false, .4)
func stirb(ebene: Basis, hoehe: float, d: Vector3, wucht: float, wart: float) -> void: _schnipp(); super(ebene, hoehe, d, wucht, wart)
func vollstreckt(f: Dictionary) -> void: _schnipp(); super(f)
func _process(dt: float) -> void:
	super(dt); if zustand == TOT or los: return
	var h := haengt(); if zustand == OFFEN and amEnde and t > LIEGT:
		amEnde = false; leben = lebenMax * .6; innen = 0.; mal_ = 0; _los(); warte = .3; sp.klang.spiel("zieh", global_position, 0., 1.3); sp.druckwelle(global_position + Vector3(0, .9, 0), 1.3, Vector3(1., .85, .55), .35); ruckeln(Vector3.UP, 1.)
	var K := [HANDL, HANDR, KOPF]
	for i in schnur.size():
		var a := global_transform * D[K[i]].origin; var zitt := .12 * sin(sp.zeit * 31. + i * 2.) if h and t > LIEGT - .8 else 0.; schnur[i].visible = netz.visible and zustand != KOMMT or t > .4; spanne(schnur[i], a, Vector3(a.x * .96 + zitt, 9.5, a.z * .96 - .5), .7 if not h else 1.5)
