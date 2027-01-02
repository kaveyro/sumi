extends Node
# Backt Bilder aus den Modellen nach texturen/: gesicht_* fuer die Einblendungen, gabe_* fuer die Karten, menue fuer das Pausenmenue.
# bash tests/bild.sh 40 szene=gesichter [nur=gabe], danach einmal mit --headless --import oeffnen
const G := Vector2i(1800, 720)
# Name, Leib, Kopf, Kamera seitlich und hoch (Grad), Mitte ueber dem Kopfgelenk, Bildhoehe in Metern
const L := [["daemon", "leib_daemon", "hut_daemon", -20., -4., .19, .5], ["ninja", "leib_ninja", "hut_kasa", -24., -9., .15, .34], ["ninja_kapuze", "leib_ninja", "hut_kapuze", -24., -6., .15, .36], ["ninja_korb", "leib_ninja", "hut_korb", -24., -4., .13, .44], ["ninja_fuchs", "leib_ninja", "hut_fuchs", -24., -6., .17, .42], ["ninja_horn", "leib_ninja", "hut_horn", -24., -6., .19, .46], ["ninja_bluete", "leib_ninja", "hut_bluete", -24., -6., .17, .4], ["ninja_reiher", "leib_ninja", "hut_reiher", -24., -6., .17, .46], ["ninja_kabuto", "leib_ninja", "hut_kabuto", -24., -6., .19, .46], ["ninja_krone", "leib_ninja", "hut_krone", -24., -6., .17, .42], ["ninja_pilz", "leib_ninja", "hut_pilz", -24., -6., .17, .46], ["ninja_kerzen", "leib_ninja", "hut_kerzen", -24., -6., .18, .46], ["ninja_krabbe", "leib_ninja", "hut_krabbe", -24., -6., .18, .46], ["ninja_sonne", "leib_ninja", "hut_sonne", -24., -6., .18, .54], ["ninja_schiff", "leib_ninja", "hut_schiff", -24., -6., .19, .48], ["ninja_laterne", "leib_ninja", "hut_laterne", -24., -4., .13, .46], ["oni", "samurai_oni", "kopf_oni", 20., -4., .165, .36], ["ronin", "samurai_ronin", "kopf_ronin_angst", 22., 2., .155, .33], ["tengu", "samurai_tengu", "kopf_tengu", 24., 0., .15, .36], ["waechter", "samurai_waechter", "kopf_waechter", 22., -2., .15, .4], ["waechter2", "samurai_waechter", "kopf_waechter2", -24., -2., .15, .38], ["speer", "samurai_speer", "kopf_speer", 22., 0., .16, .4], ["bogen", "samurai_bogen", "kopf_bogen", -20., 0., .16, .38], ["schild", "samurai_schild", "kopf_schild", 20., 2., .16, .4], ["reiher", "samurai_reiher", "kopf_reiher", 30., 0., .15, .38], ["reiher2", "samurai_reiher", "kopf_reiher2", -16., 0., .15, .38],
	["ertrunken", "samurai_ertrunken", "kopf_ertrunken", 18., 0., .155, .36], ["moench", "samurai_moench", "kopf_moench", 20., 0., .16, .42], ["schatten", "samurai_schatten", "kopf_schatten", -24., -9., .15, .36], ["glocke", "samurai_glocke", "kopf_glocke", 24., -4., .15, .42], ["glocke2", "samurai_glocke", "kopf_glocke2", 14., -2., .15, .42], ["haendler", "samurai_haendler", "kopf_haendler", 22., 0., .16, .4],
	["laeufer", "samurai_laeufer", "kopf_laeufer", 22., -2., .17, .46], ["wolf", "samurai_wolf", "kopf_wolf", -24., -4., .16, .42], ["traeger", "samurai_traeger", "kopf_traeger", 22., -2., .14, .5], ["zwilling", "samurai_zwilling", "kopf_zwilling", -24., -9., .15, .36],
	["puppe", "samurai_puppe", "kopf_puppe", 22., 0., .16, .42], ["taenzerin", "samurai_taenzerin", "kopf_taenzerin", -20., 0., .16, .48], ["spieler", "samurai_spieler", "kopf_spieler", 20., 0., .1, .52], ["spieler2", "samurai_spieler", "kopf_spieler2", -18., 0., .14, .5],
	["shogun", "samurai_shogun", "kopf_shogun", 20., 0., .2, .56], ["shogun2", "samurai_shogun", "kopf_shogun2", -20., 0., .16, .4], ["maler", "samurai_maler", "kopf_maler", 22., 0., .12, .42], ["maler2", "samurai_maler", "kopf_maler2", -18., 0., .13, .4],
	["leser", "samurai_leser", "kopf_leser", 20., -2., .16, .5], ["hund", "samurai_hund", "kopf_hund", -22., -2., .15, .46], ["archivar", "samurai_archivar", "kopf_archivar", 16., 0., .2, .66], ["archivar2", "samurai_archivar", "kopf_archivar2", -16., 0., .2, .66],
	["hof_oni", "samurai_hoefling", "kopf_hof_oni", 20., -2., .16, .46], ["hof_noh", "samurai_hoefling", "kopf_hof_noh", -18., -2., .16, .44], ["hof_fuchs", "samurai_hoefling", "kopf_hof_fuchs", 22., -2., .17, .46], ["hof_leer", "samurai_hoefling", "kopf_hof_leer", -18., -2., .16, .44],
	["regent", "samurai_regent", "kopf_regent", 16., 0., .2, .6], ["regent2", "samurai_regent", "kopf_regent2", -16., 0., .2, .6], ["regent3", "samurai_regent", "kopf_regent3", 16., 0., .2, .6], ["regent4", "samurai_regent", "kopf_regent4", -16., 0., .2, .6],
	["tuschstein", "samurai_alte", "kopf_tuschstein", 22., 2., .16, .4], ["messer", "samurai_speer", "kopf_messer", 26., 2., .19, .44], ["pinselin", "samurai_reiher", "kopf_pinselin", 30., 0., .25, .6], ["stempel", "samurai_moench", "kopf_stempel", 20., -2., .225, .56], ["zinnober", "samurai_alte", "kopf_zinnober", -20., 2., .16, .42], ["papierne", "samurai_alte", "kopf_papierne", 18., 2., .19, .48], ["nadel", "samurai_bogen", "kopf_nadel", 16., 2., .17, .44]]
# Akzent und Glut der Figuren des zweiten Gebiets
const NEU := {"daemon": [Vector3(.8, .015, .03), Vector3(1.5, .12, .05)], "ertrunken": [Vector3(.28, .56, .66), Vector3(.6, .92, 1.)], "moench": [Vector3(.36, .5, .86), Vector3(.7, .85, 1.)], "schatten": [Vector3(.78, .3, .7), Vector3(1., .4, .85)], "glocke": [Vector3(.34, .66, .7), Vector3(.55, .88, 1.)], "glocke2": [Vector3(.34, .66, .7), Vector3(.55, .88, 1.)], "haendler": [Vector3(.93, .6, .34), Vector3(1., .72, .3)],
	"laeufer": [Vector3(.3, .6, .8), Vector3(.5, .9, 1.)], "wolf": [Vector3(.5, .56, .66), Vector3(1., .75, .2)], "traeger": [Vector3(.4, .62, .78), Vector3(.45, .85, 1.)], "zwilling": [Vector3(.8, .03, .05), Vector3(1., .16, .12)],
	"puppe": [Vector3(.92, .62, .28), Vector3(1., .74, .3)], "taenzerin": [Vector3(.95, .24, .2), Vector3(1., .4, .3)], "spieler": [Vector3(.92, .66, .26), Vector3(1., .8, .36)], "spieler2": [Vector3(.92, .66, .26), Vector3(1., .8, .36)],
	"shogun": [Vector3(1., .62, .12), Vector3(1., .7, .2)], "shogun2": [Vector3(1., .62, .12), Vector3(1., .7, .2)], "maler": [Vector3(.72, .03, .04), Vector3(1., .12, .08)], "maler2": [Vector3(.72, .03, .04), Vector3(1., .12, .08)],
	"leser": [Vector3(.96, .5, .16), Vector3(1., .62, .14)], "hund": [Vector3(.9, .36, .1), Vector3(1., .5, .08)], "archivar": [Vector3(.95, .5, .16), Vector3(1., .64, .16)], "archivar2": [Vector3(.95, .5, .16), Vector3(1., .5, .1)],
	"hof_oni": [Vector3(.86, .1, .08), Vector3(1., .16, .07)], "hof_noh": [Vector3(.42, .46, .9), Vector3(.5, .68, 1.15)], "hof_fuchs": [Vector3(.96, .62, .14), Vector3(1., .62, .08)], "hof_leer": [Vector3(.42, .38, .5), Vector3(.5, .45, .6)],
	"regent": [Vector3(.56, .3, .86), Vector3(.5, .68, 1.15)], "regent2": [Vector3(.86, .1, .1), Vector3(1., .16, .07)], "regent3": [Vector3(.96, .62, .14), Vector3(1., .62, .08)], "regent4": [Vector3(.95, .7, .3), Vector3(1., .8, .4)],
	"tuschstein": [Vector3(.3, .42, .52), Vector3(.5, .85, 1.)], "messer": [Vector3(.42, .5, .58), Vector3(.75, .92, 1.)], "pinselin": [Vector3(.1, .72, .52), Vector3(.3, 1., .7)], "stempel": [Vector3(.88, .16, .1), Vector3(1., .5, .3)], "zinnober": [Vector3(.82, .02, .06), Vector3(1., .25, .2)], "papierne": [Vector3(.84, .68, .42), Vector3(1., .9, .6)], "nadel": [Vector3(.95, .64, .1), Vector3(1., .8, .25)]}
# Ganze Figuren des Ninja: Name, Groesse, Haltung [Name, Schluesselbild], Oeffnung, seitlich, hoch, Rollen, Mitte, Bildhoehe, Licht seitlich, Fahrt der Figur (m/s, zieht Schal und Haar)
const K := Vector2i(1260, 900)
const F := [["gabe_klinge", K, ["h1", 1], 34., -32., -12., 8., Vector3(0, 1.02, 0), 1.75, 60., Vector3(0, 0, -5)],
	["gabe_wind", K, ["sprung", -1], 44., -58., -6., -8., Vector3(.0, .82, .1), 1.75, 50., Vector3(0, 0, -11)],
	["gabe_licht", K, ["iai1", -1], 38., 62., -8., -6., Vector3(0, .86, 0), 1.75, -55., Vector3(0, 0, -9)],
	["gabe_blut", K, ["h3", 1], 40., -20., -20., 6., Vector3(.22, 1.12, 0), 2.15, 60., Vector3(0, 2, -4)],
	["gabe_herz", K, ["ruhe", -1], 22., -16., -8., 0., Vector3(0, 1.36, 0), .95, 55., Vector3(-3, 0, 1)],
	["menue", Vector2i(1500, 2160), ["ruhe", -1], 24., -22., -12., -4., Vector3(0, 1.33, 0), 1.04, 58., Vector3(-3.4, 0, .6)]]
func _ready() -> void:
	var nur: String = get_parent().sp.argumente.get("nur", "")
	for x: Array in L: if "gesicht_".begins_with(nur) or x[0] in nur.split(","): await _backe("gesicht_" + x[0], G, func(v: SubViewport) -> Camera3D: return _kopf(v, x), 2.6)
	for x: Array in F: if nur == "" or (x[0] as String).begins_with(nur): await _backe(x[0], x[1], func(v: SubViewport) -> Camera3D: return _figur(v, x), 2.2 if x[0] != "menue" else 2.6)
	get_tree().quit()
func _licht(v: SubViewport, seite: float, hoch: float) -> void: var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(hoch, 180. + seite, 0); v.add_child(l)
func _kamera(v: SubViewport, z: Vector3, seite: float, hoch: float, hoehe: float, oeffnung: float, rolle := 0.) -> Camera3D:
	var c := Camera3D.new(); c.fov = oeffnung; c.near = .2; c.far = 20.; v.add_child(c); var r := Vector3(0, 0, -1).rotated(Vector3.RIGHT, deg_to_rad(hoch)).rotated(Vector3.UP, deg_to_rad(seite)); c.position = z + r * (hoehe * .5 / tan(deg_to_rad(oeffnung * .5))); c.look_at(z); c.rotate_object_local(Vector3.BACK, deg_to_rad(rolle)); c.make_current(); return c
func _kopf(v: SubViewport, x: Array) -> Camera3D:
	_licht(v, -48. * signf(float(x[3])), -34.); var k := Koerper.new(); v.add_child(k); k.bau(x[1], x[2]); k.setze("da", 1.); if (x[2] as String).begins_with("kopf_waechter"): k.setze("akzent", Waechter.ZIER); k.setze("glut", Waechter.AUGEN)
	var i := ["speer", "bogen", "schild"].find(x[0]); if i >= 0: k.setze("akzent", Krieger.FARBE[i]); k.setze("glut", Krieger.AUGE[i])
	if (x[0] as String).begins_with("reiher"): k.setze("akzent", Reiherin.TON); k.setze("glut", Reiherin.AUGEN_)
	if NEU.has(x[0]): k.setze("akzent", NEU[x[0]][0]); k.setze("glut", NEU[x[0]][1])
	var q: PackedFloat32Array = (Posen.ninja if (x[0] as String).begins_with("ninja") else Posen.sam)["ruhe"].duplicate(); q[Posen.KN] = 0.; q[Posen.KW] = 0.; k.stelle(q); k.schwert.visible = false
	return _kamera(v, k.D[Koerper.KOPF].origin + Vector3(0, x[5], 0), x[3], x[4], x[6], 14.)
func _figur(v: SubViewport, x: Array) -> Camera3D:
	_licht(v, x[9], -36.); var k := Koerper.new(); v.add_child(k); k.bau("leib_ninja", "hut_kasa"); k.setze("da", 1.); var p: Array = x[2]; var q: PackedFloat32Array = (Posen.ninja[p[0]] if p[1] < 0 else Posen.ninja[p[0]]["keys"][p[1]][1]).duplicate(); k.stelle(q)
	seed(4); var hk := k.skel.global_transform * k.D[Koerper.KOPF]; var schal := Schal.new(); var haar := Schal.new(); haar.haar = true; haar.laenge = [.92, .74]; v.add_child(haar); v.add_child(schal)
	for i in 90: var o := Transform3D(Basis(), (x[10] as Vector3) * (i - 89) / 60.); schal.folge(o * hk * Transform3D(Basis(), Vector3(0, -.01, 0)), 0., 1. / 60.); haar.folge(o * hk * Transform3D(Basis(), Vector3(0, .1, .0)), 0., 1. / 60.)
	return _kamera(v, x[7], x[4], x[5], x[8], x[3], x[6])
func _backe(name_: String, g: Vector2i, bau: Callable, fett: float) -> void:
	var V: Array[SubViewport] = []
	for i in 2:
		var v := SubViewport.new(); v.size = g; v.own_world_3d = true; v.transparent_bg = i == 1; v.msaa_3d = Viewport.MSAA_4X; v.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR; v.scaling_3d_scale = 1.5; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v); V.append(v)
		var u := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR if i == 0 else Environment.BG_CLEAR_COLOR; e.background_color = Color.WHITE; e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED; u.environment = e; v.add_child(u); var c: Camera3D = bau.call(v)
		if i == 0: var b := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2.ONE; b.mesh = m; b.extra_cull_margin = 16384.; b.material_override = Bilder.stoff("papier", -100, {"rausch": Bilder.hol("rausch"), "papier": Bilder.hol("papier"), "fett": fett * 720. / g.y, "gefahr": -.5833}); c.add_child(b); b.position.z = -1
	# Bild und Deckkraft zusammen, die Kontur liegt ausserhalb der Figur
	var a := SubViewport.new(); a.size = g; a.transparent_bg = true; a.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(a); var t := ColorRect.new(); t.size = g; a.add_child(t); var sh := Shader.new()
	sh.code = "shader_type canvas_item; render_mode blend_disabled; uniform sampler2D a : filter_linear; uniform sampler2D b : filter_linear; uniform vec2 g;\nvoid fragment() { float d = texture(b, UV).a; for (int i = 0; i < 16; i++) { float w = float(i) * 0.3927; d = max(d, max(texture(b, UV + vec2(cos(w), sin(w)) * 3.4 / g).a, texture(b, UV + vec2(cos(w), sin(w)) * 1.8 / g).a)); } COLOR = vec4(texture(a, UV).rgb, d); }"
	var mt := ShaderMaterial.new(); mt.shader = sh; mt.set_shader_parameter("a", V[0].get_texture()); mt.set_shader_parameter("b", V[1].get_texture()); mt.set_shader_parameter("g", Vector2(g)); t.material = mt
	for i in 6: await get_tree().process_frame
	await RenderingServer.frame_post_draw; var im := a.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); im.save_png("res://texturen/%s.png" % name_); print("gebacken ", name_); for v in V: v.queue_free()
	a.queue_free()
