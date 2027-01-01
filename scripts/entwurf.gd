class_name Entwurf extends Taenzerin
# Ein verworfener Entwurf: Leib, Kopf und Waffe passen nicht zusammen. Halb besiegt wird er durchgestrichen und neu angesetzt, mit anderem Leib und anderen Schlaegen
# [Leib, Kopf, Waffe, Bild fuer die Einblendung]
const ARTEN := [["samurai_oni", "kopf_reiher", "faecher", 8], ["samurai_moench", "kopf_wolf", "kralle", 17], ["samurai_ertrunken", "kopf_tengu", "nodachi", 2], ["samurai_taenzerin", "kopf_traeger", "katana", 18], ["samurai_puppe", "kopf_speer", "kodachi", 5], ["samurai_laeufer", "kopf_moench", "hammer", 11], ["samurai_reiher", "kopf_oni", "katana", 0]]
const KETTEN_E := [[["quer", .54], ["hoch", .6]], [["zug", .84]], [["wurf", .8], ["quer", .5]], [["hoch", .66]], [["feger", 1.]], [["tanz", .85]], [["stich", .95]], [["quer", .5], ["quer", .36], ["zug", .6]]]
var nr := 0; var neuGesetzt := false; static var _i := 0
func _gestalt() -> void:
	super(); wirft = "kunai"; helm = false; punkte = 1; rang = 0; titel = "A DRAFT"; fern = randf_range(3.2, 4.4); nr = _i % ARTEN.size(); _i += 1; lebenMax = (10. + sp.lauf.st() * .8) * zf(); leben = lebenMax; _werde(nr); setze("akzent", Vector3(.56, .58, .64)); setze("glut", Vector3(.95, .06, .05))
func _werde(i: int) -> void: nr = i; var A: Array = ARTEN[i]; tausche(A[0], A[1], A[2]); wer = A[3]; spitze = {"nodachi": 1.3, "hammer": 1., "kralle": .3}.get(A[2], .8); scale = Vector3.ONE * (.9 if A[0] == "samurai_oni" else 1.)
func _waehle_kette() -> void:
	kettenI = 0; if probe != "": kette = [[probe, .85]]; return
	kette = (KETTEN_E[(nr + randi_range(0, 3) * 2) % KETTEN_E.size()] as Array).duplicate()
func _gegenschlag() -> void: kettenI = 0; kette = [["quer", .48]]
func treffer(schaden: float, richtung: Vector3, hiebdir: Vector3, ebene: Basis, hoehe: float, wucht: float) -> void:
	super(schaden, richtung, hiebdir, ebene, hoehe, wucht); if neuGesetzt or not lebt() or todgeweiht or leben > lebenMax * .5 or zustand in [TOT, FINAL, OFFEN, EIGEN]: return
	neuGesetzt = true; var o := global_position + Vector3(0, 1.1, 0); _werde((nr + 1 + randi_range(0, ARTEN.size() - 2)) % ARTEN.size()); leben = minf(lebenMax, leben + lebenMax * .2); innen = minf(innen, leben); siegel = 0
	sp.blut.stoss(o, Vector3.ZERO, 3., false, .5); sp.klang.spiel("laut_papier", o, 2., .7); sp.klang.spiel("einzug", o, -6., 1.4); setze("blitz", 0.); setze("da", .1); setzAn = 0.
var setzAn := 1.
func _process(dt: float) -> void:
	super(dt); if zustand in [TOT, KOMMT] or todgeweiht: return
	setzAn = minf(1., setzAn + dt * 2.6); setze("da", .1 + .74 * setzAn + .03 * sin(sp.zeit * 9. + saat * 40.))      # nie ganz ausgemalt
