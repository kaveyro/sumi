class_name Leser extends Taenzerin
# Leser der Burning Library: wirft brennende Seiten, die dort, wo sie landen, weiterbrennen, und dreht den Fackelstab. Als meister steht er im Duell: The Last Reader
const KETTEN_L := [[["quer", .56], ["quer", .4]], [["wurf", .82], ["wurf", .5]], [["stich", .74]], [["tanz", .9]], [["quer", .54], ["wurf", .6]]]
const KETTEN_LM := [[["quer", .48], ["quer", .34], ["stich", .6]], [["wurf", .7], ["wurf", .48]], [["tanz", .76], ["wurf", .52]], [["zug", .8], ["tanz", .6]], [["feger", .95]]]
const KETTEN_LW := [[["wurf", .58], ["wurf", .38], ["zug", .6]], [["tanz", .62], ["tanz", .46]], [["zug", .66], ["zug", .42], ["quer", .38]], [["quer", .42], ["quer", .3], ["feger", .82]], [["stich", .56], ["wurf", .44], ["tanz", .52]]]
func _gestalt() -> void:
	super(); wirft = "brandseite"; feuerfest = true; wer = 28; titel = "THE LAST READER"; spitze = 1.15; griffweite = -.1; tempo_ = 4.9; fern = randf_range(4., 5.2)
	lebenMax = (36. if meister else 9.4 + sp.lauf.st() * 1.) * zf(); leben = lebenMax; tausche("samurai_leser", "kopf_leser", "fackelstab"); scale = Vector3.ONE * (1.18 if meister else 1.02); setze("da", 0.); setze("akzent", Vector3(.96, .5, .16)); setze("glut", Vector3(1., .62, .14))
func _klinge_von() -> Vector3: return griff + klinge * .5
func _klinge_bis() -> Vector3: return griff + klinge * 1.45
func gerade() -> bool: return schlagart in ["wurf", "zug", "stich"]
func naehe() -> float: return {"wurf": 8., "tanz": 4.2, "zug": 7., "stich": 4.2}.get(kette[0][0], 3.)
func _waehle_kette() -> void:
	kettenI = 0; if probe != "": kette = [[probe, .85]]; return
	kette = (((KETTEN_LW if wut else KETTEN_LM) if meister else KETTEN_L).pick_random() as Array).duplicate()
func _los() -> void:
	if schlagart in ["tanz", "feger"] and randf() < (1. if meister else .5) and Brand.drin(sp): sp.glut.lege(global_position + Ninja.richt(yaw) * 1.4, .4)
	super()
