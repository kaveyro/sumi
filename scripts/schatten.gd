class_name Schatten extends Reiherin
# The Shade: die Skizze des Ninja, die er selbst wegwarf. Kennt dessen Tricks: Dash, Nadeln, Zug und Hieb aus dem Ruecken
const ABLAUF_S := [
	[[["quer", .5], ["quer", .34], ["hoch", .52]], [["zug", .85]], [["federn", .7]], [["quer", .46], ["zug", .6]], [["sturz", 1.15]], [["stich", .95]]],
	[[["zug", .7], ["zug", .42], ["quer", .4]], [["federn", .55], ["federn", .42], ["zug", .56]], [["quer", .42], ["quer", .3], ["quer", .3], ["hoch", .5]], [["sturz", 1.], ["quer", .4]], [["tanz", .66], ["stich", .9]]]]
var ausweich := 0.; var ausV := Vector3.ZERO; var ausT_ := 0.
func _ketten() -> Array: return ABLAUF_S[abschnitt]
func _gestalt() -> void:
	S_ = Posen.reiher.duplicate(); for k: String in ["ruhe", "ruhe1", "ruhe2"]: S_[k] = Posen.sam["ruhe2"]
	S_["lauf"] = Posen.ninja["lauf"]; satz = Posen.reiher.duplicate(); for k: String in ["hoch", "quer", "stich", "feger"]: satz.erase(k)
	rang = 4; boss = true; helm = false; wer = 12; punkte = 2; punkteMax = 2; titel = "THE SHADE"; griffweite = -.15; dick = .4; spitze = .62; tempo_ = 6.; fern = 3.2; blockMax = 2; sicht = 11.; typ = SPEER; ruhe = "ruhe"; leben_ = [42., 48.]; ton_ = Vector3(1., .4, .85); flug = "kunai"
	if sp.lauf.stufe < 10 and sp.lauf.modus != "rolle": leben_ = [30., 34.]
	lebenMax = _kraft(0); leben = lebenMax
	bau("samurai_schatten", "kopf_schatten", "kodachi")
	setze("saat", saat); setze("da", 0.); setze("akzent", Vector3(.78, .3, .7)); setze("glut", Vector3(1., .4, .85)); scale = Vector3.ONE * 1.04
func _klinge_von() -> Vector3: return griff + klinge * .1
func _klinge_bis() -> Vector3: return griff + klinge * 1.05
func _stiebe(o: Vector3, zahl: int, kraft := 1.) -> void: for i in clampi(zahl / 6, 1, 4): sp.blut.stoss(o + Blut.zufall() * .3 * kraft, Vector3.UP, 1.7 * kraft, false, .45)
func auftritt() -> void: global_position = Vector3(0, 0, -3.6); yaw = PI; stelle(S_["ruhe"]); fx = PackedFloat32Array(); _beginne("auftritt"); von = Vector3(0, 0, -3.6); sp.ninja.unverwundbar = 2.4; if get_script() == Schatten: sp.auftritt("shade", self)
func _szene(dt: float) -> Vector3:
	var n := sp.ninja; var o := global_position; o.y = 0.; n.unverwundbar = maxf(n.unverwundbar, .3); luft = 0.; yaw = lerp_angle(yaw, Ninja.winkel(n.global_position - o), 1. - exp(-dt * 6.)); var hin := o
	match szene:
		"auftritt":
			setze("da", smoothstep(.3, 1., t)); zeigt = t > .8; if _bei(.3): _stiebe(o + Vector3(0, .9, 0), 24, 1.2); sp.klang.spiel("einzug", o, -2., .8)
			if _bei(.9): sp.anzeige.boss("THE SHADE", "A sketch he threw away."); sp.anzeige.einbl.zeige(13, false, true); sp.klang.spiel("gong", o, -1., 1.1); sp.klang.ziel = 1.
			if t > 2.3: _los(); sp.vor("shade")
		"maske":
			hin = von + ziel * 1.6 * (1. - exp(-t * 4.)); if _bei(.9): sp.druckwelle(o, 3.2, ton_, .5, true); sp.klang.spiel("welle", o, 0., 1.3); _stiebe(o + Vector3(0, 1.2, 0), 24, 1.6)
			if t > 1.3: _los(); warte = .2
	altT = t; return (hin - o) / maxf(dt, .001)
func _pose_eigen() -> PackedFloat32Array:
	if zustand == EIGEN: return S_["ruhe"] if szene == "auftritt" else Bewegung.misch(start, S_["ruhe"] if t > .8 else Posen.reiher["offen"], smoothstep(0., .3, t if t <= .8 else t - .8))
	return super()
# Weicht Hieben und Siegeln aus, aber nur, wenn sie nicht gerade selbst angreift, und nicht zweimal hintereinander
func _process(dt: float) -> void:
	ausweich -= dt; ausT_ -= dt; var n := sp.ninja
	if zustand in [NAH, KREIS] and ausweich <= 0. and bann <= 0. and ((n.zustand == Ninja.HIEB and n.t < .1) or (n.zustand == Ninja.IAI and n.t < .1)) and global_position.distance_to(n.global_position) < 3.4:
		ausweich = randf_range(1.6, 2.6) - .4 * abschnitt; if randf() < .7: var r := (global_position - n.global_position).normalized(); ausV = (r + r.cross(Vector3.UP) * randf_range(-1.4, 1.4)).normalized() * 13.; ausT_ = .2; sp.klang.spiel("sprung", global_position, -5., 1.15); _stiebe(global_position + Vector3(0, .8, 0), 8, .8)
	if ausT_ > 0. and zustand in [NAH, KREIS]: v = ausV; global_position = sp.halte(global_position + ausV * dt, dick)
	super(dt)
func deckt(von_: Vector3) -> bool: return super(von_) and blockN < 2
