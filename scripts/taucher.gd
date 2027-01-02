class_name Taucher extends Ertrunkener
# Perlentaucher: kleine schnelle Messer. Bei Flut verschwindet er im Wasser und kommt unter dir wieder hoch, bei Ebbe und auf den Planken muss er stehen bleiben und kaempfen
const KETTEN_A := [[["quer", .54], ["quer", .36]], [["hoch", .62]], [["quer", .5], ["quer", .34], ["hoch", .5]], [["stich", .92]]]
const KETTEN_U := [[["tauch", 1.25]], [["tauch", 1.15], ["quer", .5]], [["tauch", 1.3], ["tauch", 1.05]]]
func _gestalt() -> void:
	super(); wer = 43; lebenMax = (6.6 + sp.lauf.st() * .8) * zf(); leben = lebenMax; tempo_ = 5.4; fern = randf_range(2.8, 3.8); blockMax = 2; spitze = .6; griffweite = -.1; bau("samurai_taucher", "kopf_taucher", "kodachi"); scale = Vector3.ONE * randf_range(.97, 1.01)
	setze("saat", saat); setze("da", 1.); setze("akzent", Vector3(.2, .62, .74)); setze("glut", Vector3(1., .86, .4))
func kann_tauchen() -> bool: return not sp.meer.an or sp.meer.flut() and not sp.meer.trocken(global_position)
func _waehle_kette() -> void:
	kettenI = 0; if probe != "": kette = [[probe, 1.3 if probe == "tauch" else .7]]; return
	kette = ((KETTEN_U if kann_tauchen() and randf() < .75 else KETTEN_A).pick_random() as Array).duplicate()
func _hole_aus(schnell := 1.) -> void:
	if not kette.is_empty() and kette[kettenI][0] == "tauch" and not kann_tauchen() and probe == "": kette[kettenI] = ["hoch", .6]
	super(schnell)
func _gegenschlag() -> void: kettenI = 0; kette = [["quer", .42], ["quer", .32]]
