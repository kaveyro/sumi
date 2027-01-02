class_name Aschehund extends Wolf
# Aschehund: jagt wie ein Wolf. Wo er vom Sprung aufkommt, faengt der Boden an zu glimmen
func _gestalt() -> void:
	super(); wer = 29; feuerfest = true; lebenMax = (6.4 + sp.lauf.st() * .7) * zf(); leben = lebenMax; tausche("samurai_hund", "kopf_hund", "kralle"); setze("da", 0.); setze("akzent", Vector3(.9, .36, .1)); setze("glut", Vector3(1., .5, .08))
func _schlag_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	var flog := direkt; var s := super(dt, ab, r)
	if flog and not direkt and Brand.drin(sp) and randf() < .55: sp.glut.lege(global_position, .1)
	return s
