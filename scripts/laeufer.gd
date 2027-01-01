class_name Laeufer extends Krieger
# Der Schneelaeufer: weiss auf weiss. Solange er schleicht, sieht man nur seinen Schatten und die Spuren. Wer ausholt oder blutet, ist zu sehen
const KETTEN_L := [[["quer", .62], ["quer", .36]], [["quer", .56], ["hoch", .5]], [["stich", 1.05]], [["hoch", .7], ["quer", .4], ["quer", .36]]]
var tarn := 0.; var sicht_ := 0.; var spur_ := 0.; var links_ := 1.
func _gestalt() -> void:
	S_ = Posen.sam; typ = SPEER; wer = 16; punkte = 1; helm = false; spitze = .72; ruhe = "ruhe2"; lebenMax = (7.5 + sp.lauf.st() * .9) * zf(); leben = lebenMax; tempo_ = 5.2; fern = randf_range(3.4, 4.6); blockMax = randi_range(1, 2); sicht = 7.
	bau("samurai_laeufer", "kopf_laeufer", "katana"); scale = Vector3.ONE * randf_range(.98, 1.04); setze("saat", saat); setze("da", 0.); setze("akzent", Vector3(.3, .6, .8)); setze("glut", Vector3(.5, .9, 1.))
func gerade() -> bool: return schlagart == "stich"
func gefaehrlich() -> bool: return schlagart in ["stich", "feger"]
func naehe() -> float: return 4.6 if kette[0][0] == "stich" else 2.95
func _waehle_kette() -> void:
	kettenI = 0; if probe != "": kette = [[probe, .8]]; return
	kette = (KETTEN_L.pick_random() as Array).duplicate()
func _gegenschlag() -> void: kettenI = 0; kette = [["quer", .48]]
func _klinge_von() -> Vector3: return griff + klinge * .1
func _klinge_bis() -> Vector3: return griff + klinge * (spitze * 1.3)
func treffer(schaden: float, richtung: Vector3, hiebdir: Vector3, ebene: Basis, hoehe: float, wucht: float) -> void: sicht_ = 3.; super(schaden, richtung, hiebdir, ebene, hoehe, wucht)
func _process(dt: float) -> void:
	sicht_ -= dt; spur_ -= dt; var heimlich := zustand in [NAH, KREIS] and not marke and sicht_ <= 0. and bann <= 0. and siegel == 0; tarn = move_toward(tarn, 1. if heimlich else 0., dt * (1.3 if heimlich else 7.)); setze("tarn", tarn * (1. - minf(bl * 1.6, .5)))
	if tarn > .5 and spur_ <= 0. and v.length() > .8: spur_ = .17; links_ = -links_; var q := Vector3(-v.z, 0, v.x).normalized() * .11 * links_; sp.blut.fleck(global_position + q, Vector2(.2, .34), 4 + randi() % 4, Ninja.winkel(v), .55, 0., false); sp.blut.schnee(global_position + Vector3(0, .05, 0), -v * .1, .34, .3)
	super(dt)
