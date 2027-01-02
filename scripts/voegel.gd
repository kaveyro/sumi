class_name Voegel extends Node3D
# Spatzen: picken, huepfen, und fliegen auf, sobald jemand naeher kommt oder Stahl klirrt. Im Studio kommen sie nach einer Weile zurueck
enum {PICKT, HUEPFT, FLIEGT, WEG, LANDET}
static var wurf := RandomNumberGenerator.new()      # eigener Wuerfel, das Los der Tagesrolle bleibt unberuehrt
var sp: Spiel; var plaetze: Array[Vector3] = []; var kehrt := false; var V_: Array[Dictionary] = []
func _init(s: Spiel, P: Array[Vector3], wieder: bool) -> void: sp = s; plaetze = P; kehrt = wieder
func _ready() -> void:
	for o in plaetze:
		var k := Node3D.new(); add_child(k); k.global_position = o; k.scale = Vector3.ONE * wurf.randf_range(1.05, 1.3); k.rotation.y = wurf.randf() * TAU; var F: Array[MeshInstance3D] = []
		for n: String in ["vg_leib", "vg_fluegel", "vg_fluegel"]: var m := MeshInstance3D.new(); m.mesh = Modell.netz(n, Modell.lade(n)); m.material_override = Koerper.material(); k.add_child(m); F.append(m)
		F[1].position = Vector3(.045, .125, -.02); F[2].position = Vector3(-.045, .125, -.02); V_.append({"k": k, "F": F, "z": PICKT, "t": wurf.randf() * 2., "d": wurf.randf_range(.6, 2.4), "o": o, "v": Vector3.ZERO, "nach": o, "s": wurf.randf() * 9.})
func scheuche(o: Vector3, weit: float) -> void:
	for x in V_: if x["z"] in [PICKT, HUEPFT, LANDET] and (x["k"] as Node3D).global_position.distance_to(o) < weit: _auf(x, o)
func fliegen() -> int: return V_.filter(func(x: Dictionary) -> bool: return x["z"] in [FLIEGT, WEG]).size()
func _auf(x: Dictionary, vor: Vector3) -> void:
	var k: Node3D = x["k"]; var d := k.global_position - vor; d.y = 0.; d = (d.normalized() if d.length() > .01 else Vector3.BACK).rotated(Vector3.UP, wurf.randf_range(-.7, .7)); x["v"] = d * wurf.randf_range(3.6, 5.) + Vector3.UP * wurf.randf_range(2.4, 3.6); x["z"] = FLIEGT; x["t"] = -wurf.randf() * .18; sp.klang.spiel("laut_papier", k.global_position, -17., wurf.randf_range(2., 2.6))
func _process(dt: float) -> void:
	var n := sp.ninja.global_position; var hieb := sp.ninja.zustand not in [Ninja.FREI, Ninja.WACHE]; if sp.titelbild: n = Vector3.INF
	for x in V_:
		var k: Node3D = x["k"]; var F: Array = x["F"]; x["t"] += dt; var t: float = x["t"]; var schlag := 0.
		match x["z"]:
			PICKT:
				var b := maxf(0., sin(t * 7. + float(x["s"]))) * (1. if sin(t * 1.3 + float(x["s"])) > -.2 else 0.); k.rotation.x = -.55 * b
				if k.global_position.distance_to(n) < (5.5 if hieb else 2.7) or (sp.lauf.phase == Lauf.KAMPF and sp.gegner.any(func(g: Variant) -> bool: return is_instance_valid(g) and g.global_position.distance_to(k.global_position) < 2.4)): _auf(x, n if k.global_position.distance_to(n) < 6. else Vector3.ZERO)
				elif t > float(x["d"]): x["z"] = HUEPFT; x["t"] = 0.; var w := wurf.randf() * TAU; var z := (x["o"] as Vector3) + Vector3(cos(w), 0, sin(w)) * wurf.randf() * .9; x["von"] = k.global_position; x["nach"] = z; k.rotation = Vector3(0, Ninja.winkel(z - k.global_position), 0)
			HUEPFT:
				var u := clampf(t / .22, 0., 1.); k.global_position = (x["von"] as Vector3).lerp(x["nach"], u) + Vector3(0, .14 * sin(u * PI), 0); if u >= 1.: x["z"] = PICKT; x["t"] = 0.; x["d"] = wurf.randf_range(.5, 3.)
			FLIEGT:
				if t < 0.: continue
				var v: Vector3 = x["v"]; v += Vector3(v.x * .5, 1.2, v.z * .5) * dt; x["v"] = v; k.global_position += v * dt; k.rotation = Vector3(.35, Ninja.winkel(v), .25 * sin(t * 5. + float(x["s"]))); schlag = sin(t * 46. + float(x["s"])); if t > 2.2: k.visible = false; x["z"] = WEG; x["t"] = 0.; x["d"] = wurf.randf_range(12., 26.)
			WEG:
				if kehrt and t > float(x["d"]) and (x["o"] as Vector3).distance_to(n) > 5.5: x["z"] = LANDET; x["t"] = 0.; k.visible = true; var w := wurf.randf() * TAU; x["von"] = (x["o"] as Vector3) + Vector3(cos(w) * 7., 5.5, sin(w) * 7.)
			LANDET:
				var u := clampf(t / 1.9, 0., 1.); var vor := k.global_position; k.global_position = (x["von"] as Vector3).lerp(x["o"], 1. - pow(1. - u, 2.)) ; var d := k.global_position - vor; if d.length() > .001: k.rotation = Vector3(.2 * (1. - u), Ninja.winkel(d), 0)
				schlag = sin(t * 40.); if u >= 1.: x["z"] = PICKT; x["t"] = 0.; k.rotation.x = 0.
		var auf: bool = x["z"] in [FLIEGT, LANDET]; F[0].rotation.x = 0.
		F[1].rotation = Vector3(0, 0, schlag * 1.1 + .15) if auf else Vector3(0, -1.35, -.9); F[2].rotation = Vector3(0, 0, PI - schlag * 1.1 - .15) if auf else Vector3(0, PI + 1.35, .9)
