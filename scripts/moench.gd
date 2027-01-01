class_name Moench extends Krieger
# Der Moench mit der Handglocke: haelt sich hinten und laeutet die anderen wach. Ein Treffer oder eine Nadel unterbricht ihn
var ruf := 0.
func _gestalt() -> void:
	S_ = Posen.moench; satz = Posen.moench; typ = SPEER; auf = false; wer = 11; punkte = 1; griffweite = .5; spitze = 1.25; lebenMax = (7. + sp.lauf.st() * .9) * zf(); leben = lebenMax; fern = randf_range(5.4, 6.4); sicht = 12.; tempo_ = 4.2; halt = 1.8; blockMax = 2
	bau("samurai_moench", "kopf_moench", "wanderstab"); scale = Vector3.ONE * randf_range(1.02, 1.06); setze("saat", saat); setze("da", 0.); setze("akzent", Vector3(.36, .5, .86)); setze("glut", Vector3(.7, .85, 1.))
func gefaehrlich() -> bool: return schlagart in ["ring", "stoss"]
func gerade() -> bool: return schlagart in ["stech", "stoss"]
func _allein() -> bool: return not sp.gegner.any(func(g: Variant) -> bool: return is_instance_valid(g) and g != self and g.lebt() and not g is Moench and g.hetze < 1.)
func _waehle_kette() -> void:
	kettenI = 0; if probe != "": kette = [[probe, 1.2]]; return
	var ab := global_position.distance_to(sp.ninja.global_position); if ab < 2.8: kette = [["stiel", .5], ["weit", .66]]; return
	kette = [["ring", 1.15]] if _allein() else [["segen", 1.75]]
func _gegenschlag() -> void: kettenI = 0; kette = [["stiel", .46]]
func naehe() -> float: return 9. if kette[0][0] in ["segen", "ring"] else 3.4
func _hole_aus(schnell := 1.) -> void:
	super(schnell); eigen = schlagart in ["segen", "ring"]; ruf = 0.; if schlagart == "segen": sp.zeichen(global_position, 35, ausT, .7, false).set_meta("an", self)
func _aus_eigen(dt: float, ab: float, _r: Vector3) -> Vector3:
	dreh_ = 4.; ruf -= dt; if ruf <= 0.: ruf = .5; sp.klang.spiel("ting", global_position, -6., .62 if schlagart == "segen" else .5); sp.druckwelle(global_position, 1.5, Vector3(.3, .5, 1.) if schlagart == "segen" else Spiel.GOLD, .45, true)
	if t > ausT: _schlaegt(ab)
	return Vector3.ZERO
func _schlaegt(_ab: float) -> void:
	zustand = SCHLAG; t = 0.; start = p.duplicate(); getan = true; var o := global_position; sp.klang.spiel("gong", o, -5., 1.35)
	if schlagart == "ring": sp.ring(o, 6.4, 8.5); return
	sp.druckwelle(o, 6., Vector3(.3, .5, 1.), .6, true)
	for g in sp.gegner: if is_instance_valid(g) and g != self and g.lebt(): g.hetze = 7.; g.innen = 0.; g.leben = minf(g.lebenMax, g.leben + 2.); g.warte = 0.; sp.funke(g.global_position + Vector3(0, 1.4, 0), 1.3, Vector3(.4, .6, 1.))
func _schlag_eigen(_dt: float, _ab: float, _r: Vector3) -> Vector3:
	dreh_ = 0.; if t > .9: _los(); warte = randf_range(1.6, 2.6)
	return Vector3.ZERO
# Beim Laeuten bricht ihn jeder Treffer
func treffer(schaden: float, richtung: Vector3, hiebdir: Vector3, ebene: Basis, hoehe: float, wucht: float) -> void:
	if zustand == AUS and eigen: eigen = false; zustand = NAH; haltung -= 1.5; sp.klang.spiel("bruch", global_position, -6., 1.4)
	super(schaden, richtung, hiebdir, ebene, hoehe, wucht)
func rest() -> float: return 9. if eigen else super()
func _klinge_bis() -> Vector3: return griff + klinge * 1.1
