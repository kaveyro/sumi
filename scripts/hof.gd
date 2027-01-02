class_name Hof extends Node3D
# The Court of Masks. Ein Hoefling kaempft so, wie seine Maske es will. Zerbricht seine Haltung, faellt sie ihm vom Gesicht, und wer sie zuerst aufhebt, traegt sie: der Ninja oder ein leeres Gewand.
const RAEUME := ["maskengang", "innenhof", "ankleide", "thronsaal"]; const ARTEN := ["oni", "noh", "fuchs"]; const DAUER := 10.; const LIEGT := 13.; const GREIFT := 1.05
const TON := {"oni": Vector3(1., .16, .07), "noh": Vector3(.5, .68, 1.15), "fuchs": Vector3(1., .62, .08), "": Vector3(.5, .45, .6)}
const STOFF := {"oni": Vector3(.86, .1, .08), "noh": Vector3(.42, .46, .9), "fuchs": Vector3(.96, .62, .14), "": Vector3(.42, .38, .5)}
const NAME := {"oni": ["The Red Mask", "Your cuts go through any guard, and much deeper."], "noh": ["The White Mask", "Every guard is a perfect deflection."], "fuchs": ["The Fox Mask", "Your dash cuts everyone it passes."]}
static var _r: PlaneMesh
var sp: Spiel; var liegen: Array[Dictionary] = []; var traegt := ""; var rest := 0.; var dauer := DAUER; var auf := MeshInstance3D.new(); var kreis := MeshInstance3D.new(); var getragen := 0; var verloren := 0
func _init(s: Spiel) -> void: sp = s
func _ready() -> void:
	if _r == null: _r = PlaneMesh.new(); _r.size = Vector2.ONE * 2.; _r.material = Bilder.stoff("maskenring", 0)
	auf.visible = false; auf.material_override = Koerper.material(); add_child(auf); kreis.mesh = _r; kreis.visible = false; kreis.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(kreis)
static func drin(s: Spiel) -> bool: return s.schauplatz in RAEUME
static func netz(a: String) -> ArrayMesh: return Modell.netz("maske_" + a, Modell.lade("maske_" + a))
static func faerbe(m: MeshInstance3D, a: String) -> void: m.set_instance_shader_parameter("akzent", STOFF[a] if a != "noh" else Vector3(.9, .1, .12)); m.set_instance_shader_parameter("glut", TON[a])
func leere() -> void:
	for x in liegen: _weg(x)
	liegen.clear(); ab()
func _weg(x: Dictionary) -> void: (x["m"] as Node).queue_free(); (x["r"] as Node).queue_free()
# Eine Maske fliegt von o aus davon und bleibt liegen
func wirf(o: Vector3, a: String, d: Vector3) -> void:
	if a == "" or not is_inside_tree(): return
	var m := MeshInstance3D.new(); m.mesh = netz(a); m.material_override = Koerper.material(); add_child(m); faerbe(m, a); m.global_position = o
	var r := MeshInstance3D.new(); r.mesh = _r; r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.visible = false; add_child(r); r.set_instance_shader_parameter("ton", TON[a]); r.set_instance_shader_parameter("still", 1.)
	d.y = 0.; var ziel := sp.halte(Vector3(o.x, 0, o.z) + d * 2.4, .7); ziel.y = 0.; liegen.append({"a": a, "m": m, "r": r, "von": o, "zu": ziel, "t": 0., "w": randf() * TAU}); sp.klang.spiel("knack", o, -2., 1.5); sp.klang.spiel("ting", o, -5., .9); sp.funke(o, 1.7, TON[a])
func naechste(o: Vector3) -> Dictionary:
	var b := {}; var w := 99.
	for x in liegen: if float(x["t"]) > .55: var l := o.distance_to(x["zu"]); if l < w: w = l; b = x
	return b
func nimm(x: Dictionary) -> void: _weg(x); liegen.erase(x)
# Der Ninja setzt sie auf. Wer am Hof dient, verbeugt sich erst einmal
func setze_auf(a: String) -> void:
	var n := sp.ninja; traegt = a; dauer = DAUER * (1.5 if sp.hat("g_larve") > 0 else 1.); rest = dauer; getragen += 1; auf.mesh = netz(a); faerbe(auf, a); kreis.set_instance_shader_parameter("ton", TON[a]); kreis.set_instance_shader_parameter("still", 0.)
	var k := n.global_position + Vector3(0, 1.5, 0); sp.funke(k, 3., TON[a]); sp.druckwelle(n.global_position, 3.2, TON[a], .5, true); sp.klang.spiel("einzug", k, -2., 1.3); sp.klang.spiel("gong", k, -5., 1.4); sp.stopp = maxf(sp.stopp, .07); sp.zoom = maxf(sp.zoom, .7); sp.anzeige.gelernt("maske"); sp.anzeige.meldung(NAME[a][0], NAME[a][1])
	for g in sp.gegner: if is_instance_valid(g) and g is Hoefling and g.global_position.distance_to(n.global_position) < 7.: g.banne(1.15)
func ab() -> void:
	if traegt != "" and is_inside_tree(): sp.funke(sp.ninja.global_position + Vector3(0, 1.6, 0), 1.4, TON[traegt]); sp.klang.spiel("knack", sp.ninja.global_position, -4., 1.7)
	traegt = ""; rest = 0.; auf.visible = false; kreis.visible = false
# Die rote Maske macht jeden Hieb staerker und geht durch jede Deckung, die weisse macht aus jeder Deckung eine Parade
func macht() -> float: return 1.6 if traegt == "oni" else 1.
func bricht() -> bool: return traegt == "oni" or sp.blutkunst.form or sp.blutkunst.durch
func haelt() -> bool: return traegt == "noh"
func finisher() -> void: if traegt != "": rest = minf(rest + 2.5, dauer)
func dash(n: Ninja) -> void:
	if traegt != "fuchs": return
	for g: Samurai in sp.gegner.duplicate(): if is_instance_valid(g) and not g in n.dashHit and g.lebt() and g.global_position.distance_to(n.global_position) < 1.35: n.dashHit.append(g); sp.klang.spiel("schnitt1", g.global_position, -3.); sp.funke(g.global_position + Vector3(0, 1.1, 0), 1.6, TON["fuchs"]); sp.trifft(g, 2.6 * sp.macht(), n.ziel)
func takt(dt: float) -> void:
	var n := sp.ninja
	for x: Dictionary in liegen.duplicate():
		x["t"] += dt; var t: float = x["t"]; var m: MeshInstance3D = x["m"]; var r: MeshInstance3D = x["r"]; var u := clampf(t / .5, 0., 1.); var o := (x["von"] as Vector3).lerp(x["zu"], u); o.y = lerpf((x["von"] as Vector3).y, .55, u) + 1.3 * sin(u * PI)
		var w: float = x["w"] + t * (9. if u < 1. else 1.4); var gr := 1.9 * (1. if t < LIEGT - .4 else maxf(.01, (LIEGT - t) / .4)); if u >= 1.: o.y += .08 * sin(t * 3.); w = x["w"] + 4.5 + .55 * sin(t * 1.4) - float(x["w"])
		m.global_transform = Transform3D((Basis(Vector3.UP, w if u < 1. else PI + .5 * sin(t * 1.4)) * Basis(Vector3.RIGHT, (1. - u) * 7. + .5)).scaled(Vector3.ONE * gr), o); m.visible = t < LIEGT - 3. or fmod(t, .3) < .2
		r.visible = u >= 1.; r.global_transform = Transform3D(Basis().scaled(Vector3.ONE * (.95 + .05 * sin(t * 5.))), (x["zu"] as Vector3) + Vector3(0, .085, 0))
		if u >= 1. and n.zustand not in [Ninja.TOT, Ninja.FINAL, Ninja.SZENE] and Vector2(n.global_position.x - o.x, n.global_position.z - o.z).length() < GREIFT: var a: String = x["a"]; nimm(x); setze_auf(a); continue
		if t > LIEGT: sp.blut.stoss(o, Vector3.ZERO, .8, false, .3); sp.klang.spiel("knack", o, -9., 1.9); nimm(x)
	if traegt == "": return
	if sp.lauf.phase == Lauf.KAMPF and sp.fahrtK.is_empty() and n.zustand != Ninja.FINAL: rest -= dt
	elif sp.lauf.phase != Lauf.KAMPF: rest -= dt * 3.
	if rest <= 0. or n.zustand == Ninja.TOT: ab(); return
	auf.visible = n.visible and (rest > 2.5 or fmod(rest, .24) < .16); var h := n.skel.global_transform * n.D[Koerper.KOPF]; auf.global_transform = h * Transform3D(Basis().scaled(Vector3.ONE * 1.32), Vector3(0, .0, -.015))
	kreis.visible = n.visible; kreis.global_transform = Transform3D(Basis().scaled(Vector3.ONE * .95), n.global_position * Vector3(1, 0, 1) + Vector3(0, .09, 0)); kreis.set_instance_shader_parameter("t", clampf(rest / dauer, 0., 1.))
