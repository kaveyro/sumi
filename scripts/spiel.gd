class_name Spiel extends Node3D
const RAND := 9.7
var wuerfe: Array[Dictionary] = []; var muenzen: Array[Dictionary] = []; var muenzM := MultiMeshInstance3D.new(); 
var ninja: Ninja; var gegner: Array[Samurai] = []; var blut: Blut; var schnitt: Schnitt; var klang: Klang; var anzeige: Anzeige; var kam := Camera3D.new(); var blatt: ShaderMaterial; var kreise: Array = []; var strich: Hieb
var zeit := 0.; var kombo := 0; var komboT := 0.; var besteKombo := 0; var getoetet_n := 0; var welle := 0; var pause := 0.; var zuSpawnen := 0; var spawnT := 0.; var vorbei := false; var vorbeiT := 0.
var stopp := 0.; var lahm := 0.; var lahmF := 1.; var ruettel := 0.; var ruck := Vector3.ZERO; var zoom := 0.; var kamZiel := Vector3.ZERO; var umkehr := 0.; var gefahr := 0.
var umkehrTon := Vector3.ONE; var blueten: ShaderMaterial; var zettel := MultiMeshInstance3D.new(); var schrittmass := 1.; var iai_opfer: Array[Samurai] = []; var spaeter: Array = []; var unsterblich := false; var frei_wellen := true; var stick := false; var angriffT := 0.; var zeichenpool: Array[MeshInstance3D] = []; var zi := 0; var pruefung := false; var nassF := {}; var warnpool: Array[MeshInstance3D] = []
var arenaM := MeshInstance3D.new(); var laubM := MeshInstance3D.new(); var lauf: Lauf; var glut := Brand.new(self); var hof := Hof.new(self); var meer := Meer.new(self); var siegelpaar := Siegelpaar.new(self); var konter := Konter.new(self); var beiname := Beiname.new(self); var koop := Koop.new(self); var blutkunst := Blutkunst.new(self); var platz := Platz.new(self); var umbau := Umbau.new(self); var schliff := Schliff.new(self); var meisterw := Meisterwaffe.new(self); var zweit := Zweit.new(self); var linien := Linien.new(self); var begleiter := Begleiter.new(self); var raetsel := Raetsel.new(self); var film := Film.new(self); var frisch := Auffrischung.new(); var welt := Welt.new(self); var wucht := Wucht.new(self); var lichtP := PackedVector4Array(); var huelle: StaticBody3D; var sicheln: Array[Dictionary] = []; var weitblick := 0.; var uhr := 0.; var funken: Array[MeshInstance3D] = []; var fi := 0; var kamF := 0.; var kamSoll := 0.; var kamYaw := 0.; var kamMitte := Vector3.ZERO; var ruettelAlt := 0.; var titelbild := false; var titelK := 0.; var uebung := false; var uebungRaum := Lauf.LAENGE; var argumente := {}; var verdeck: Array = []

func _ready() -> void:
	process_mode = PROCESS_MODE_PAUSABLE
	for a in OS.get_cmdline_user_args(): var kv := a.split("="); argumente[kv[0]] = kv[1] if kv.size() > 1 else "1"
	pruefung = argumente.has("pruefung"); Tasten.bau()
	var u := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.WHITE; e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED; e.tonemap_mode = Environment.TONE_MAPPER_LINEAR; e.glow_enabled = true; e.glow_hdr_threshold = 1.02; e.glow_bloom = 0.; e.glow_intensity = .9; e.glow_strength = 1.05; e.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE; u.environment = e; add_child(u)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-47, -52, 0); l.shadow_enabled = true; l.directional_shadow_max_distance = 48.; l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; l.shadow_blur = 2.2; l.shadow_bias = .03; l.shadow_normal_bias = 1.; add_child(l)
	get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR; _fein(); get_window().size_changed.connect(_fein)
	klang = Klang.new(); add_child(klang); if pruefung and not OS.has_feature("movie"): AudioServer.set_bus_mute(0, true)      # Tests sind doppelt stumm, nur Filme behalten ihre Tonspur
	blut = Blut.new(); add_child(blut); schnitt = Schnitt.new(); schnitt.spiel = self; add_child(schnitt); add_child(welt); add_child(glut); add_child(hof); add_child(meer); add_child(blutkunst)
	var st: ShaderMaterial = Koerper.material().duplicate(); st.set_shader_parameter("karte_an", 1.); st.set_shader_parameter("karte", blut.karte.get_texture()); var lb: ShaderMaterial = Koerper.material().duplicate(); lb.set_shader_parameter("wind", 1.)
	arenaM.material_override = st; laubM.material_override = lb; add_child(arenaM); add_child(laubM)
	for n: String in Lauf.RAEUME: Modell.netz(Lauf.bau(n), Modell.lade(Lauf.bau(n))); Modell.netz(Lauf.laub(n), Modell.lade(Lauf.laub(n)))
	verdeck = [st, lb]; for v: ShaderMaterial in verdeck: v.set_shader_parameter("zeichen", Bilder.hol("zeichen"))
	kam.fov = 27.; kam.near = 2.; kam.far = 70.; add_child(kam); kam.make_current()
	var q := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2.ONE; q.mesh = qm; q.extra_cull_margin = 16384.; blatt = Bilder.stoff("papier", -100, {"rausch": Bilder.hol("rausch"), "papier": Bilder.hol("papier")}); q.material_override = blatt; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; kam.add_child(q); q.position.z = -5; if einfach: _lagebild(q, l)
	abgrund.sp = self; add_child(abgrund); ninja = Ninja.new(); ninja.sp = self; add_child(ninja); var gq := QuadMesh.new(); gq.material = Bilder.stoff("zeichen", 12, {"bild": Bilder.hol("zeichen"), "rausch": Bilder.hol("rausch")})
	for i in 8: var m := MeshInstance3D.new(); m.mesh = gq; m.visible = false; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); zeichenpool.append(m)
	var fq := QuadMesh.new(); fq.material = Bilder.stoff("glanz", 14); for i in 6: var m := MeshInstance3D.new(); m.mesh = fq; m.visible = false; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.set_meta("t", 9.); add_child(m); funken.append(m)
	var wq := QuadMesh.new(); wq.material = Bilder.stoff("siegel", 9, {"rausch": Bilder.hol("rausch"), "bild": Bilder.hol("zeichen")}); for i in 10: var m := MeshInstance3D.new(); m.mesh = wq; m.visible = false; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); wellen_.append(m)
	zettel.multimesh = MultiMesh.new(); zettel.multimesh.transform_format = MultiMesh.TRANSFORM_3D; var zq := QuadMesh.new(); zq.size = Vector2(.42, 1.); zq.subdivide_depth = 5; zq.material = Bilder.stoff("talisman", 1, {"bild": Bilder.hol("zeichen")}); zettel.multimesh.mesh = zq; zettel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(zettel)
	var bm := MultiMesh.new(); var bq := QuadMesh.new(); bq.size = Vector2.ONE * 2.; blueten = Bilder.stoff("bluete", 8); bq.material = blueten; bm.transform_format = MultiMesh.TRANSFORM_3D; bm.mesh = bq; bm.instance_count = 34; for i in 34: bm.set_instance_transform(i, Transform3D())
	var bi := MultiMeshInstance3D.new(); bi.multimesh = bm; bi.custom_aabb = AABB(Vector3(-40, -5, -40), Vector3(80, 20, 80)); bi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(bi)
	var mn := MultiMesh.new(); mn.transform_format = MultiMesh.TRANSFORM_3D; mn.mesh = Modell.netz("muenze", Modell.lade("muenze")) if Modell.gibt("muenze") else _ersatzmuenze(); mn.instance_count = 60; mn.visible_instance_count = 0; muenzM.multimesh = mn; muenzM.material_override = Koerper.material() if Modell.gibt("muenze") else null; muenzM.custom_aabb = AABB(Vector3(-40, -5, -40), Vector3(80, 20, 80)); add_child(muenzM)
	regen = _schwarm("regen", 420, Vector2(2, 2)); flocken = _schwarm("schnee", 420, Vector2.ONE); glimm = _schwarm("glimm", 70, Vector2.ONE)
	Finisher.bereite(); lauf = Lauf.new(); lauf.sp = self; add_child(lauf); anzeige = Anzeige.new(); anzeige.sp = self; add_child(anzeige); frisch.sp = self; add_child(frisch)
	if argumente.has("pergament"): RenderingServer.global_shader_parameter_set("farbe", 1.)
	if pruefung: get_window().mode = Window.MODE_WINDOWED; get_window().size = Vector2i(int(argumente.get("breite", "1920")), int(argumente.get("hoehe", "1080"))); var p: Node = (load("res://tests/pruefung.gd") as GDScript).new(); p.set("sp", self); add_child(p)
	elif not OS.has_feature("web"): Input.mouse_mode = Input.MOUSE_MODE_CONFINED
	if OS.has_feature("web"): JavaScriptBridge.eval("window.LAEUFT = true")
	Einst.lade(self); if argumente.has("alt"): Bewegung.an = false
	if pruefung and not argumente.has("titel"): neu()
	else: zum_titel()
	if lauf.gerettet: anzeige.meldung("Progress restored", "The save file was damaged. The last copy is back.")
	_aufwaermen()

# Alle Effekte einmal unter der Abdeckung zeichnen, damit im Kampf nichts nachgeladen wird
func _aufwaermen() -> void:
	var d := ColorRect.new(); d.color = Color(.93, .925, .91); d.mouse_filter = Control.MOUSE_FILTER_IGNORE; d.set_anchors_preset(Control.PRESET_FULL_RECT); var c := CanvasLayer.new(); c.layer = 20; c.add_child(d); add_child(c)
	var s := Samurai.new(); s.sp = self; add_child(s); s.global_position = Vector3(1.5, 0, 0); s.todgeweiht = true; s.setze("da", 1.); var w_ := Waechter.new(); w_.sp = self; add_child(w_); w_.global_position = Vector3(-1.5, 0, 0); w_.todgeweiht = true; w_.setze("da", 1.); w_.linie(Vector3.ZERO, Vector3.RIGHT); s.vorschau = true; var sl := MeshInstance3D.new(); sl.mesh = w_.schatten.mesh; w_.add_child(sl); w_.tausche("samurai_waechter", "kopf_waechter2", "naginata_kurz")
	for F: Array in Krieger.FIGUR + [["samurai_reiher", "kopf_reiher", "nodachi"], ["samurai_ertrunken", "kopf_ertrunken", "katana"], ["samurai_moench", "kopf_moench", "wanderstab"], ["samurai_schatten", "kopf_schatten", "kodachi"], ["samurai_glocke", "kopf_glocke", "glockenhammer"], ["samurai_haendler", "kopf_haendler", "kunai"], ["samurai_alte", "kopf_tuschstein", "kunai"], ["samurai_laeufer", "kopf_laeufer", "katana"], ["samurai_wolf", "kopf_wolf", "kralle"], ["samurai_traeger", "kopf_traeger", "hammer"], ["samurai_zwilling", "kopf_zwilling", "kodachi"], ["samurai_puppe", "kopf_puppe", "katana"], ["samurai_puppe", "kopf_reiher2", "nodachi"], ["samurai_puppe", "kopf_schatten", "kodachi"], ["samurai_taenzerin", "kopf_taenzerin", "faecher"], ["samurai_spieler", "kopf_spieler", "kreuz"], ["samurai_leser", "kopf_leser", "fackelstab"], ["samurai_hund", "kopf_hund", "kralle"], ["samurai_hoefling", "kopf_hof_oni", "keule"], ["samurai_hoefling", "kopf_hof_noh", "hofklinge"], ["samurai_hoefling", "kopf_hof_fuchs", "kodachi"], ["samurai_hoefling", "kopf_hof_leer", "kodachi"], ["samurai_harpunier", "kopf_harpunier", "harpune"], ["samurai_taucher", "kopf_taucher", "kodachi"]]: Modell.netz(F[0] + "+" + F[1], Modell.misch(F[0], F[1]), true); Modell.netz(F[2], Modell.lade(F[2]))
	for n: String in ["pfeil", "feder", "torschild", "brandseite", "fuchsfeuer", "harpune", "woge", "maske_oni", "maske_noh", "maske_fuchs"]: Modell.netz(n, Modell.lade(n))
	# Uebersetzt wird erst beim ersten Zeichnen: jeden Shader einmal klein vor die Kamera und unter die Abdeckung legen
	var vp := Node3D.new(); var vk := Control.new(); vk.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(vp); c.add_child(vk); c.move_child(vk, 0); var pn := 0
	for n in ResourceLoader.list_directory("res://shader"):
		if not n.ends_with(".gdshader") or n == "papier.gdshader": continue
		var pm := Bilder.stoff(n.get_basename()); pn += 1
		if pm.shader.get_mode() == Shader.MODE_CANVAS_ITEM: var r := ColorRect.new(); r.material = pm; r.size = Vector2(8, 8); r.position.x = pn * 9.; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; vk.add_child(r); continue
		var pq := QuadMesh.new(); pq.size = Vector2.ONE * .2; pq.material = pm; var e := MeshInstance3D.new(); e.mesh = pq; e.position = Vector3(pn * .1 - 1.5, 1., 0); e.custom_aabb = AABB(Vector3(-20, -5, -20), Vector3(40, 10, 40)); vp.add_child(e)
	var sq := MeshInstance3D.new(); var sm := QuadMesh.new(); sm.size = Vector2.ONE * .2; sm.material = Krieger.sehnenstoff(); sq.mesh = sm; sq.position = Vector3(1.8, 1., 0); vp.add_child(sq)
	await get_tree().process_frame
	lauf._tor(Lauf.KLINGE, 0.); schnitt.teile(s, Plane(Vector3.UP, 1.1), Vector3.RIGHT, 0., .4); ninja._geist(); Hieb.neu(self, ninja, Basis(), 1., -90, 90, 2., .8, .3); Hieb.neu(self, ninja, Basis(), 1., 0, 0, 1., .5, .3, 5.); zeichen(Vector3(0, 1, 0), 11); funke(Vector3(0, 1, 0), 1.); s.innen = 1.; s.siegel = 1; s.siegelT = 9.; druckwelle(Vector3(0, 1, 0), 2.); druckwelle(Vector3.ZERO, 2., GOLD, .5, true); s.stern.set_meta("t", 0.); s.strichH.set_meta("a", 1.); blut.spritz(Vector3(0, 1, 0), Vector3.RIGHT, 1.); anzeige.kombo_an(); kombo = 2; umkehr = .1; abgrund.probe(); anzeige.einbl.zeige(1, true, true); anzeige.wahl.auf(["laenge", "schritt", "platzen"] as Array[String])
	for i in 14:
		if i == 9: anzeige.einbl.schnitt()
		await get_tree().process_frame
	vp.queue_free(); vk.queue_free(); abgrund.zurueck(); w_.queue_free(); anzeige.einbl.leere(); anzeige.wahl.zu(); schnitt.leere(); blut.leere(); lauf._tore_weg(); kombo = 0; anzeige.kWeg = 0.; if titelbild: nach(.1, _titelblut)
	var t := create_tween().set_ignore_time_scale(); t.tween_property(d, "modulate:a", 0., .5); t.tween_callback(c.queue_free)

func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT and anzeige != null and not pruefung and not titelbild and not get_tree().paused: anzeige.menue(true)

# Linien entstehen im Bild, darum hoeher aufgeloest rechnen: 1.5-fach bei 1080 Zeilen, ab 1620 Zeilen einfach
func _fein() -> void:
	var f := float(argumente["fein"]) if argumente.has("fein") else (guete if einfach else Guete.faktor(self)); get_viewport().scaling_3d_scale = f
	if lageV != null: lageV.size = Vector2i((Vector2(get_window().size) * f).round())
# Browser: dort gibt es kein Normalenbild fuer die Konturen. Eine zweite Kamera zeichnet Normalen und Kennung der festen Dinge, ohne Licht und Schatten
var einfach := RenderingServer.get_current_rendering_method() == "gl_compatibility"; var guete := 1.; var lageV: SubViewport; var lageK := Camera3D.new()
var _zeit := 0; var _lang := 0.; var _zahl := 0; var _vorher := 0.; var _ruhe := 0
# Schafft der Rechner im Browser keine 45 Bilder, wird das Bild in Stufen groeber gerechnet. Bringt eine Stufe nichts (dann bremst der Prozessor), geht sie zurueck und es bleibt eine Weile dabei
func _guete_messen() -> void:
	var j := Time.get_ticks_usec(); var ms := (j - _zeit) / 1000.; _zeit = j; if ms > 250. or argumente.has("fein"): return
	_lang += ms; _zahl += 1; if _lang < 1500. or _zahl < 8: return
	var m := _lang / _zahl; _lang = 0.; _zahl = 0; _ruhe -= 1; var v := _vorher; _vorher = 0.
	if argumente.has("guete"): printerr("Guete %.2f  %.1f ms" % [guete, m])
	if v > 0. and m > v * .92: guete += .17; _ruhe = 40; _fein()
	elif m > 22. and guete > .55 and _ruhe <= 0: _vorher = m; guete -= .17; _fein()
func _lagebild(q: MeshInstance3D, l: DirectionalLight3D) -> void:
	lageV = SubViewport.new(); lageV.render_target_update_mode = SubViewport.UPDATE_ALWAYS; lageV.positional_shadow_atlas_size = 0; lageV.msaa_3d = Viewport.MSAA_DISABLED; lageV.gui_disable_input = true; add_child(lageV)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED; lageK.environment = e; lageK.cull_mask = 1 | 1 << 19; lageV.add_child(lageK); lageK.make_current(); lageK.near = kam.near; lageK.far = kam.far
	kam.cull_mask = 0x7ffff; q.layers = 2; l.layers = 2; blatt.set_shader_parameter("nr", lageV.get_texture()); _fein()
	RenderingServer.frame_pre_draw.connect(func() -> void: RenderingServer.camera_set_transform(lageK.get_camera_rid(), kam.get_camera_transform()); RenderingServer.camera_set_perspective(lageK.get_camera_rid(), kam.fov, kam.near, kam.far))

func _hindernisse() -> void:
	if huelle != null: huelle.queue_free()
	var b := StaticBody3D.new(); huelle = b; b.collision_layer = 1; add_child(b); var g := CollisionShape3D.new(); var w := BoxShape3D.new(); w.size = Vector3(80, 12, 80); g.shape = w; g.position.y = -5.97; b.add_child(g); if abgrund.offen: g.transform = Transform3D(Basis(Vector3.UP, atan2(-Abgrund.N.y, Abgrund.N.x)), Vector3(Abgrund.N.x, 0, Abgrund.N.y) * (Abgrund.D - 40.) + Vector3(0, -5.97, 0))
	for k: Array in kreise: var c := CollisionShape3D.new(); var z := CylinderShape3D.new(); z.radius = k[2]; z.height = 2.4; c.shape = z; c.position = Vector3(k[0], 1.2, k[1]); b.add_child(c)

# Titelbild: der Friedhof als Buehne, der Ninja wartet
# Ein anderes Profil wurde eingespielt: alles neu lesen und von vorn
func profil_neu() -> void:
	lauf.lies_ein(); Einst.lade(self); anzeige.menue(false); ninja.ruestung(Werk.waffe); ninja.farbe(); anzeige.wische(zum_titel)
func zum_titel() -> void:
	titelbild = true; uebung = false; lauf.modus = ""; neu(); lauf.phase = Lauf.TITEL; lauf._tore_weg(); raum(TITELRAUM); ninja.position = Vector3(1.1, 0, 0); ninja.yaw = 2.5; klang.ziel = 0.; anzeige.visible = false; anzeige.titelseite.auf(); titelK = 0.; nach(.1, _titelblut)
func _titelblut() -> void:
	for i in 7: blut.fleck(ninja.position + Vector3(randf_range(-3.2, 1.), 0, randf_range(-.6, 1.6)), Vector2.ONE * randf_range(1.2, 2.4), randi() % 8, randf() * TAU, .7, randf() * .4)
const TITELRAUM := "graeber"
func ins_atelier() -> void: anzeige.wische(func() -> void: uebung = false; lauf.modus = "werk"; neu())
# Wer noch nie gespielt hat, uebt zuerst. Alle anderen stehen im Studio
func anfang() -> void:
	if Stimmen.kennt.has("_geuebt") or Stimmen.tode + Stimmen.enden > 0: beginne(false, Lauf.LAENGE, "werk")
	else: beginne(true, 1, "lehre")
var uebungWeg := 0; var taeter := ""
func beginne(ueb: bool, wo := Lauf.LAENGE, modus := "", weg := 0) -> void:
	uebungRaum = wo; uebungWeg = weg; lauf.modus = modus
	anzeige.wische(func() -> void: titelbild = false; uebung = ueb; anzeige.titelseite.zu(); anzeige.visible = true; blatt.set_shader_parameter("sonne", Vector3.ZERO); neu())
# Ein angefangener Lauf geht weiter, mit allem, was er trug
func setze_fort(m: String) -> void:
	if not Werk.angefangen.has(m): return
	anzeige.wische(func() -> void: titelbild = false; uebung = false; anzeige.titelseite.zu(); anzeige.visible = true; blatt.set_shader_parameter("sonne", Vector3.ZERO); lauf.modus = m; lauf.wieder = Werk.angefangen[m]; Fortgang.kleide(m); neu())
func neu() -> void:
	koop.heim()
	for g in gegner: if is_instance_valid(g): g.queue_free()
	gegner.clear(); schnitt.leere(); blut.leere(); spaeter.clear(); iai_opfer.clear(); _wuerfe_weg(); kombo = 0; besteKombo = 0; getoetet_n = 0; zweit.tote = 0; taeter = ""; vorbei = false; gefahr = 0; stopp = 0; lahm = 0; platz.neu(); umbau.neu(); schliff.neu(); meisterw.neu(); begleiter.neu(); raetsel.neu(); film.leere(); blutkunst.neu(); ninja.neu_anfang(); koop.neu(); anzeige.neu(); klang.ziel = 0.; lauf.neu()

# Anderer Raum: Netze, Hindernisse, sauberes Blatt, Ninja am Eingang
func raum(name: String) -> void:
	koop.heim()
	klang.schauplatz(Lauf.NETZ.get(name, name)); schauplatz = name; var netz := Lauf.bau(name)
	fassung = ""; abgrund.zurueck(); blickT = 0.; blick = 0.; fahrtK = []; fernB = 0.; blut.boden = 1.
	arenaM.mesh = Modell.netz(netz, Modell.lade(netz)); var ln := Lauf.laub(name); laubM.mesh = Modell.netz(ln, Modell.lade(ln)); kreise = (Modell.lade(netz)["kopf"]["kreise"] as Array).filter(func(k: Array) -> bool: return Vector2(k[0], k[1]).length() - float(k[2]) < RAND + .6 or netz == "werkstatt"); welt.raum(netz, ln); _hindernisse(); _farben(name); blatt.set_shader_parameter("haus", 1. if netz == "werkstatt" else 0.); blatt.set_shader_parameter("dunstig", 0. if name == "werkstatt" else (.35 if name in Klang.DUNKEL else .6 if name in Brand.RAEUME else .7 if name in Hof.RAEUME else .45 if name in Meer.RAEUME else 1.)); blatt.set_shader_parameter("nacht", 1. if name in Klang.DUNKEL or name in Brand.RAEUME else 0.); glut.raum(); hof.leere(); meer.raum(name)
	blut.ort = Vector2(Atelier.PUPPEN[0].x, Atelier.PUPPEN[0].z) if schauplatz == "werkstatt" else Vector2.ZERO; verdeck[0].set_shader_parameter("karte_ort", blut.ort)
	schnitt.leere(); blut.leere(); spaeter.clear(); sicheln.clear(); _wuerfe_weg(); platz.raeume(); umbau.neu(); siegelpaar.raum(); konter.raum(); schliff.raum(); meisterw.raum(); begleiter.neu(); blutkunst.raum(); raetsel.raum(); nassF.clear(); welle = 0; zuSpawnen = 0; for m in zeichenpool: m.visible = false
	ninja.position = halte(Vector3(0, 0, 5.6) if lauf.stufe != 1 else Vector3.ZERO, .5); ninja.yaw = 0.; ninja.v = Vector3.ZERO; ninja.schal.fuss = Vector3.INF; ninja.unverwundbar = 1.; kamZiel = ninja.position; weitblick = 0.; gemalt.raum(name); for v: ShaderMaterial in verdeck: v.set_shader_parameter("gemalt_an", 1. if gemalt.an else 0.)
	koop.raum()
# Farbklang je Schauplatz: Licht, Schatten, Laub, Leuchten der Linien im Boden
const FARBEN := {
	"arena": [Vector3(1.04, .95, .8), Vector3(.34, .62, .72), Vector3(.98, .58, .16), Vector3(0., 1., .3)],
	"hain": [Vector3(.9, 1.02, .82), Vector3(.2, .6, .58), Vector3(.3, .74, .42), Vector3(0., 1., .3)],
	"graeber": [Vector3(.84, .88, 1.08), Vector3(.36, .36, .78), Vector3(.52, .42, .92), Vector3(.08, .4, 1.)],
	"garten": [Vector3(1.05, .91, .88), Vector3(.6, .42, .74), Vector3(1., .58, .74), Vector3(0., .95, .4)],
	"burg": [Vector3(1.06, .86, .68), Vector3(.5, .32, .56), Vector3(.8, .36, .5), Vector3(1., .36, .03)],
	"mond": [Vector3(.8, .84, 1.06), Vector3(.3, .3, .74), Vector3(.72, .56, 1.), Vector3(.62, .3, 1.)],
	"gasse": [Vector3(.8, .96, .98), Vector3(.16, .42, .56), Vector3(.24, .66, .6), Vector3(0., .7, .75)],
	"steg": [Vector3(.98, .9, .84), Vector3(.24, .4, .62), Vector3(.86, .5, .28), Vector3(.05, .6, .9)],
	"schrein": [Vector3(.82, .94, .9), Vector3(.14, .36, .46), Vector3(.8, .2, .2), Vector3(0., .9, .5)],
	"glocke": [Vector3(.78, .86, 1.04), Vector3(.14, .22, .5), Vector3(.2, .5, .72), Vector3(.05, .75, 1.)],
	"hang": [Vector3(1.06, 1.05, 1.02), Vector3(.5, .66, .9), Vector3(.62, .7, .82), Vector3(.1, .6, 1.)],
	"kloster": [Vector3(1.06, .99, .93), Vector3(.5, .52, .8), Vector3(.86, .3, .22), Vector3(1., .3, .06)],
	"eissee": [Vector3(.96, 1.04, 1.1), Vector3(.36, .6, .86), Vector3(.55, .66, .74), Vector3(0., .8, 1.)],
	"gipfel": [Vector3(1.08, 1.07, 1.05), Vector3(.72, .74, .82), Vector3(.5, .5, .54), Vector3(1., .06, .05)],
	"saal": [Vector3(1.06, .95, .84), Vector3(.42, .32, .5), Vector3(.9, .2, .16), Vector3(1., .4, .05)],
	"kulissen": [Vector3(.9, .97, 1.08), Vector3(.26, .3, .56), Vector3(.4, .6, .9), Vector3(.1, .55, 1.)],
	"schnuerboden": [Vector3(.98, 1.02, .9), Vector3(.26, .4, .42), Vector3(.5, .7, .5), Vector3(0., .9, .4)],
	"buehne": [Vector3(1.08, 1.0, .96), Vector3(.44, .28, .42), Vector3(.9, .1, .12), Vector3(1., .06, .06)],
	"regale": [Vector3(1.12, .86, .62), Vector3(.5, .22, .26), Vector3(1., .5, .16), Vector3(1., .36, .03)],
	"lesesaal": [Vector3(1.1, .9, .7), Vector3(.46, .26, .36), Vector3(1., .56, .2), Vector3(1., .5, .06)],
	"zettelkasten": [Vector3(1.06, .88, .72), Vector3(.36, .24, .42), Vector3(1., .6, .3), Vector3(1., .4, .1)],
	"archiv": [Vector3(1.14, .8, .56), Vector3(.5, .16, .2), Vector3(1., .42, .12), Vector3(1., .24, .02)],
	"maskengang": [Vector3(1.07, .96, .86), Vector3(.42, .3, .6), Vector3(.9, .24, .26), Vector3(1., .55, .08)],
	"innenhof": [Vector3(1.05, .98, .94), Vector3(.4, .42, .76), Vector3(.94, .3, .4), Vector3(.4, .5, 1.)],
	"ankleide": [Vector3(1.08, .92, .86), Vector3(.5, .28, .52), Vector3(.86, .24, .46), Vector3(1., .4, .3)],
	"thronsaal": [Vector3(1.06, .9, .8), Vector3(.34, .2, .52), Vector3(.84, .16, .24), Vector3(1., .6, .14)],
	"kai": [Vector3(1.04, .97, .9), Vector3(.2, .4, .62), Vector3(.3, .6, .52), Vector3(.2, .8, 1.)],
	"flotte": [Vector3(.86, .94, 1.1), Vector3(.18, .28, .62), Vector3(.28, .56, .6), Vector3(1., .6, .2)],
	"wrack": [Vector3(.88, .98, 1.02), Vector3(.18, .36, .5), Vector3(.4, .62, .4), Vector3(.2, .9, .8)],
	"faehre": [Vector3(1.1, .9, .74), Vector3(.34, .24, .56), Vector3(.86, .44, .3), Vector3(1., .62, .18)],
	"skizze": [Vector3(1.06, .99, .88), Vector3(.42, .5, .74), Vector3(.42, .7, .42), Vector3(0., .9, .4)],
	"linien": [Vector3(.98, 1.01, 1.08), Vector3(.4, .46, .8), Vector3(.46, .62, .92), Vector3(.1, .5, 1.)],
	"zelt": [Vector3(1.08, .95, .78), Vector3(.5, .36, .48), Vector3(.9, .52, .24), Vector3(1., .5, .05)],
	"pult": [Vector3(1.08, 1.02, .92), Vector3(.5, .44, .52), Vector3(.84, .74, .58), Vector3(1., .06, .05)],
	"rueckseite": [Vector3(.98, .9, .74), Vector3(.5, .4, .3), Vector3(.9, .5, .3), Vector3(1., .5, .1)],
	"werkstatt": [Vector3(1.08, .96, .8), Vector3(.62, .44, .42), Vector3(1., .62, .3), Vector3(.9, .3, .05)]}
var schauplatz := "arena"

# Licht der Lampen, Regen, schwebende Punkte: [Kennung im Shader, Feuer, Regen, Punktfarbe, Punktzahl, Auftrieb]
const ORTE := {"regale": [24, Vector3(1., .42, .07), 0., Vector3(1., .42, .05), 80, 1.3], "lesesaal": [25, Vector3(1., .5, .12), 0., Vector3(1., .5, .1), 56, .9], "zettelkasten": [26, Vector3(1., .48, .12), 0., Vector3(1., .55, .16), 60, 1.], "archiv": [27, Vector3(1., .38, .05), 0., Vector3(1., .34, .03), 90, 1.6],
	"maskengang": [28, Vector3(1., .56, .2), 0., Vector3(1., .66, .24), 34, .12], "innenhof": [29, Vector3(1., .58, .26), 0., Vector3(.7, .76, 1.), 30, .1], "ankleide": [30, Vector3(1., .54, .24), 0., Vector3(1., .5, .6), 34, .12], "thronsaal": [31, Vector3(1., .52, .16), 0., Vector3(1., .62, .16), 56, .3],
	"kai": [32, Vector3(1., .62, .26), 0., Vector3(.6, .9, 1.), 30, .2], "flotte": [33, Vector3(1., .56, .2), 0., Vector3(1., .74, .3), 44, .16], "wrack": [34, Vector3(1., .6, .24), .55, Vector3(.5, .9, .9), 20, .2], "faehre": [35, Vector3(1., .58, .2), 0., Vector3(1., .7, .26), 56, .3],
	"skizze": [20, Vector3(1., .6, .25), 0., Vector3(.1, .1, .1), 40, .25], "linien": [21, Vector3(1., .62, .3), 0., Vector3(.1, .3, .8), 34, .2], "zelt": [22, Vector3(1., .5, .12), 0., Vector3(1., .5, .1), 60, .8], "pult": [23, Vector3(1., .68, .34), 0., Vector3(.9, .06, .05), 46, .15],
	"saal": [16, Vector3(1., .55, .2), 0., Vector3(1., .6, .2), 40, .2], "kulissen": [17, Vector3(1., .74, .42), 0., Vector3(.5, .8, 1.), 34, .1], "schnuerboden": [18, Vector3(1., .6, .25), 0., Vector3(.8, 1., .7), 46, -.1], "buehne": [19, Vector3(1., .62, .36), 0., Vector3(1., .2, .15), 60, .5],
	"rueckseite": [15, Vector3(1., .6, .3), 0., Vector3(1., .6, .2), 50, .3], "arena": [1, Vector3(1., .45, .1), 0., Vector3(1., .5, .12), 16, .25], "hain": [2, Vector3(1., .52, .14), 0., Vector3(.55, 1., .12), 60, 0.], "graeber": [3, Vector3(.95, .5, .2), 1., Vector3(.12, .45, 1.), 26, .1], "garten": [4, Vector3(1., .42, .2), 0., Vector3(1., .42, .55), 22, .1], "burg": [5, Vector3(1., .36, .05), 0., Vector3(1., .3, .03), 70, 1.1], "mond": [4, Vector3(.7, .5, 1.), 0., Vector3(.8, .6, 1.), 60, .15],
	"gasse": [6, Vector3(1., .55, .2), 1., Vector3(.2, .8, .9), 26, .1], "steg": [7, Vector3(1., .5, .16), .6, Vector3(1., .55, .2), 22, .1], "schrein": [8, Vector3(1., .4, .12), .7, Vector3(.1, 1., .5), 40, .2], "glocke": [9, Vector3(1., .5, .16), .35, Vector3(.2, .8, 1.), 70, .5], "werkstatt": [10, Vector3(1., .55, .2), 0., Vector3(1., .6, .2), 30, .15],
	"hang": [11, Vector3(1., .6, .24), -.7, Vector3(.4, .7, 1.), 10, .05], "kloster": [12, Vector3(1., .46, .1), -.45, Vector3(1., .45, .1), 26, .4], "eissee": [13, Vector3(1., .62, .3), -.3, Vector3(.3, .8, 1.), 30, .05], "gipfel": [14, Vector3(1., .5, .2), -.16, Vector3(1., .1, .08), 8, .1]}
var regen: MultiMeshInstance3D; var flocken: MultiMeshInstance3D; var glimm: MultiMeshInstance3D
func _schwarm(n: String, zahl: int, g: Vector2) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); var q := QuadMesh.new(); q.size = g; q.material = Bilder.stoff(n, 7); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q; mm.instance_count = zahl; for i in zahl: mm.set_instance_transform(i, Transform3D())
	var k := MultiMeshInstance3D.new(); k.multimesh = mm; k.custom_aabb = AABB(Vector3(-40, -5, -40), Vector3(80, 20, 80)); k.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(k); return k
# Regen (ueber 0), Schnee (unter 0) oder keins von beiden
func wetter(rg: float) -> void:
	for v: ShaderMaterial in verdeck: v.set_shader_parameter("regen", maxf(rg, 0.))
	regen.visible = rg > 0.; flocken.visible = rg < 0.; flocken.multimesh.visible_instance_count = int(maxf(-rg, 0.) * 600.)
func _farben(name: String) -> void:
	var O: Array = ORTE[name]; var LI: Array = Modell.lade(Lauf.bau(name))["kopf"].get("lichter", []); var P := PackedVector4Array(); for l: Array in LI.slice(0, 16): P.append(Vector4(l[0], l[1], l[2], l[3]))
	var n_ := P.size(); P.resize(16); var rg: float = O[2] if not titelbild else 0.; for v: ShaderMaterial in verdeck: lichtP = P; v.set_shader_parameter("lichter", P); v.set_shader_parameter("licht_n", n_); v.set_shader_parameter("feuer", O[1]); v.set_shader_parameter("ort", O[0]); v.set_shader_parameter("regen", maxf(rg, 0.))
	regen.visible = rg > 0.; flocken.visible = rg < 0.; flocken.multimesh.visible_instance_count = int(maxf(-rg, 0.) * 600.); var gm := (glimm.multimesh.mesh as QuadMesh).material as ShaderMaterial; gm.set_shader_parameter("ton", O[3]); gm.set_shader_parameter("steig", O[5]); glimm.multimesh.visible_instance_count = mini(O[4], glimm.multimesh.instance_count)
	var F: Array = FARBEN[name]; for v: ShaderMaterial in verdeck: v.set_shader_parameter("licht_ton", F[0]); v.set_shader_parameter("schatten_ton", F[1]); v.set_shader_parameter("laub_ton", F[2]); v.set_shader_parameter("ader_ton", F[3])
	if blueten != null: blueten.set_shader_parameter("ton", (F[2] as Vector3).lerp(Vector3.ONE, .35)); (welt.spaene.multimesh.mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter("laub", F[2])
	# Talismane: Kraenze um die Hindernisse, dazu Streifen am Rand des Platzes
	var L: Array[Transform3D] = []; var r := RandomNumberGenerator.new(); r.seed = hash(name)
	for k: Array in kreise:
		var R_: float = k[2]; if R_ < .18 or R_ > 1.6 or L.size() > 60: continue
		var za := clampi(roundi(R_ * 7.), 2, 6); for i in za: var w := TAU * i / za + r.randf(); L.append(Transform3D(Basis(Vector3.UP, w).scaled(Vector3.ONE * r.randf_range(.5, .68)), Vector3(k[0], r.randf_range(1.25, 1.6), k[1]) + Vector3(sin(w), 0, cos(w)) * (R_ + .04)))
	for i in 22: var w := TAU * (i + r.randf_range(-.3, .3)) / 22.; L.append(Transform3D(Basis(Vector3.UP, w + PI + r.randf_range(-.5, .5)).scaled(Vector3.ONE * r.randf_range(.6, 1.05)), Vector3(sin(w), 0, cos(w)) * r.randf_range(10.4, 11.8) + Vector3(0, r.randf_range(1.6, 3.1), 0)))
	(zettel.multimesh.mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter("ton", F[3]); zettel.multimesh.instance_count = L.size(); for i in L.size(): zettel.multimesh.set_instance_transform(i, L[i])
# Zerschlagene Lampen gehen aus, Zettel fallen mit dem, woran sie klebten
func loesche(i: int) -> void:
	if i >= lichtP.size(): return
	lichtP[i].w = 0.; glut.aus(i); raetsel.lampe(); for v: ShaderMaterial in verdeck: v.set_shader_parameter("lichter", lichtP)
func zettel_ab(o: Vector3, r: float) -> void:
	var mm := zettel.multimesh; for i in mm.instance_count: var x := mm.get_instance_transform(i); if absf(Vector2(x.origin.x - o.x, x.origin.z - o.z).length() - r - .04) < .03 and x.origin.y < 1.65: mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .0001), Vector3(0, -40, 0)))
func hat(id: String) -> int: return lauf.hat(id)
func haerte() -> float: return lauf.haerte()
func reichweite() -> float: return (1. + .15 * hat("laenge")) * blutkunst.weit()
func _steht() -> bool: return lauf.phase in [Lauf.WAHL, Lauf.WECHSEL, Lauf.TITEL, Lauf.REDE] or anzeige.redet()
# Worte vor einem Duell, das Bild steht dabei still
func vor(wer: String) -> void: lauf.worte(wer, "vor", Callable(), true)

# Kreise und Rand des Platzes
func halte(o: Vector3, r: float) -> Vector3:
	for k: Array in kreise:
		var dx := o.x - float(k[0]); var dz := o.z - float(k[1]); var l := sqrt(dx * dx + dz * dz); var m := float(k[2]) + r
		if l < m and l > .001: o.x += dx / l * (m - l); o.z += dz / l * (m - l)
	if schauplatz == "werkstatt": return Atelier.halte(o)
	var h := Vector2(o.x, o.z); if h.length() > RAND: h = h.normalized() * RAND
	return abgrund.halte(Vector3(h.x, 0, h.y), r)

# Jenseits der Waende. Das Studio ist viel groesser als eine Arena und hat eigene Grenzen
func draussen(o: Vector3, r := 0.) -> bool:
	if schauplatz == "werkstatt": return Vector2(o.x, o.z).distance_to(Vector2(Atelier.halte(o).x, Atelier.halte(o).z)) > maxf(r, .05)
	return Vector2(o.x, o.z).length() > RAND + r
func eingabe() -> Vector3:
	if vorbei or get_tree().paused or _steht(): return Vector3.ZERO
	if koop.drin and koop.still(): return Vector3.ZERO
	var s := Tasten.suf; var e := Input.get_vector("links" + s, "rechts" + s, "vor" + s, "zurueck" + s); return Vector3(e.x, 0, e.y)

# Womit wird gerade gespielt? Danach richten sich Zielen und Tastennamen
var ps := false; var geraetNr := -1
func geraet(e: InputEvent) -> void:
	if koop.meins(e): return
	if Finger.an and e.device in [Finger.GERAET, InputEvent.DEVICE_ID_EMULATION]: stick = true; return
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf((e as InputEventJoypadMotion).axis_value) > .3):
		if stick and e.device == geraetNr: return
		stick = true; geraetNr = e.device; var n := Input.get_joy_name(e.device).to_lower()
		if OS.has_feature("web"): n = str(JavaScriptBridge.eval("PADS()[%d]?.id || ''" % e.device)).to_lower()      # Godot nennt im Browser jeden Controller gleich
		ps = n.contains("054c") or n.contains("ps3") or n.contains("ps4") or n.contains("ps5") or n.contains("dualshock") or n.contains("dualsense") or n.contains("playstation") or n.contains("sony")
	elif e is InputEventMouse or e is InputEventKey: stick = false
func _unhandled_input(e: InputEvent) -> void:
	if titelbild: anzeige.titelseite.ereignis(e); return
	if koop.ereignis(e): return
	if e.is_action_pressed("pause"): anzeige.menue(true); return
	if vorbei:
		var heim := lauf.heim(); if vorbeiT <= 1.4: return      # nach einem richtigen Lauf geht es zuerst ins Studio
		if e.is_action_pressed("hieb") or e.is_action_pressed("sprung"):
			if heim: ins_atelier()
			else: neu()
		elif e.is_action_pressed("iai") and not uebung:
			if heim: neu()
			else: ins_atelier()
		return
	if _steht(): anzeige.wahl.ereignis(e); return
	if e.is_action_pressed("iai") and lauf.benutze(): return
	for a: String in ["hieb", "sprung", "iai", "wache", "trank"]:
		if not e.is_action(a): continue
		var da := e.is_action_pressed(a); if e is InputEventJoypadMotion: var vor_: bool = abzug.get(a, false); abzug[a] = da; da = da and not vor_      # ein Abzug meldet sich bei jeder Bewegung
		if da: wacheAn = a == "wache" and not wacheAn; ninja.druecke(a)

# ---- Parade und Finisher
var wacheTest := false; var ohneTreffer := 0
func haelt() -> bool: return not vorbei and (wacheTest or Input.is_action_pressed("wache" + Tasten.suf) or (wacheAn and Einst.w["halten"]))
var wacheAn := false; var abzug := {}; var haut := 0.
# Wie viel Spielzeit je echter Sekunde vergeht, wenn nichts gebremst ist (Einstellungen, Hilfen)
func grundtempo() -> float: return (1.18 if Woche.hat(lauf, "eile") else 1.) * [1., .9, .8, .7][int(Einst.w["hilf_tempo"])] * (lauf.ring.tempo() if lauf.ring != null else 1.) if lauf.phase == Lauf.KAMPF else 1.
# Ruhige Hand: jeder soundsovielte Treffer kostet nichts, mit jeder Niederlage etwas oefter
func ruhige_hand() -> float: return minf(.2 + .04 * int(Einst.w["hilf_tode"]), .6) if Einst.w["hilf_haut"] else 0.
func faengt_ab() -> bool:
	haut += ruhige_hand(); if haut < .999: return false
	haut -= 1.; druckwelle(ninja.global_position + Vector3(0, 1.1, 0), 1.2, Vector3.ONE * .9, .4); klang.spiel("parade", ninja.global_position, -4., .7); return true
func naechster(n: Ninja, weit: float) -> Samurai:
	var best: Samurai = null; var l := weit
	for g in gegner: if is_instance_valid(g) and g.lebt() and g.zustand != Samurai.KOMMT: var d := g.global_position.distance_to(n.global_position) - (1.5 if g.zustand in [Samurai.AUS, Samurai.SCHLAG] else 0.); if d < l: l = d; best = g
	return best
func trinkt() -> void:
	schliff.trinkt(); for g in gegner: if is_instance_valid(g): g.warte = minf(g.warte, .15)      # wer trinkt, laedt zum Angriff ein
const JADE := Vector3(0., 1., .3); const GOLD := Vector3(1., .42, .02)      # lineare Werte
func funke(o: Vector3, gr: float, ton := Vector3.ONE) -> void: var m := funken[fi]; fi = (fi + 1) % funken.size(); m.set_meta("t", 0.); m.set_meta("g", gr); m.visible = true; m.global_position = o; m.set_instance_shader_parameter("ton", ton); m.set_instance_shader_parameter("zacken", 1. + randf() * 5.); m.set_instance_shader_parameter("t", 0.)
# Wer trifft den Ninja in den naechsten Augenblicken?
func drohend(n: Ninja, fenster: float) -> Samurai:
	var best: Samurai = null; var bald := fenster
	for g in gegner:
		if not is_instance_valid(g) or not g.lebt(): continue
		var rest := g.rest() if g.fass == null else g.fass.rest(); if rest < bald and (g.reicht(n.global_position) if g.fass == null else g.fass.reicht(n.global_position)): bald = rest; best = g
	return best
func offener(n: Ninja) -> Samurai:
	var best: Samurai = null; var note := 9.; var r := _zeigt(n, eingabe())
	for g in gegner:
		if not is_instance_valid(g) or not g.lebt() or not (g.zustand == Samurai.OFFEN or (g.zustand == Samurai.PRALL and g.haltung <= 0.)): continue
		var d := g.global_position - n.global_position; d.y = 0; var l := d.length(); var w := acos(clampf(d.normalized().dot(r), -1, 1)); if l < 3.5 and (w < 1.5 or l < 1.9) and l + w < note: note = l + w; best = g
	return best
func block_klang(n: Ninja, g: Samurai) -> void:
	var o := n.global_position + (g.global_position - n.global_position).limit_length(1.8) * .5 + Vector3(0, 1.3, 0); funke(o, 1.1); klang.spiel("parade", o, -10., .72); klang.spiel("wumm", o, -9.); stopp = maxf(stopp, .05); ruettel = minf(ruettel + .3, .8); blut.stoss(o, Vector3.ZERO, .9, false, .2)
func ninja_gebrochen() -> void: klang.spiel("bruch", ninja.global_position, -2., .8); stopp = .1; ruettel = 1.; gefahr = 1.; umkehr = .04; zeichen(ninja.global_position + Vector3(0, 2.5, 0), 25, .9, .8, false)
func parade(n: Ninja, g: Samurai, kraft := 2.2) -> void:
	var o := n.global_position + (g.global_position - n.global_position).limit_length(1.8) * .5 + Vector3(0, 1.45 if g.art["kipp"] > 45. else 1.2, 0); var d := (g.global_position - n.global_position).normalized(); g.abgeprallt(d, kraft * (1. + .01 * Koennen.w(lauf, "hart"))); druckwelle(n.global_position, 1.1, JADE, .28, true); var stark := g.haltung <= 0. or kraft > 3.; funke(o, 2. if stark else 1.6, JADE); blut.stoss(o, Vector3.ZERO, 1., false, .2); klang.spiel("parade", o, 1.)
	for i in 26: blut.tropfen(o, Blut.zufall() * 4.2 + Vector3.UP * 1.5 - d * 1.5, randf_range(.012, .035), false)
	stopp = maxf(stopp, .12 if stark else .07); ruettel = minf(ruettel + (.45 if stark else .3), .9); ruck -= d * .3; zoom = maxf(zoom, .8 if stark else .45); if stark: lahm = maxf(lahm, .24); lahmF = .4
	n.tinte = minf(n.tinte + (1. if kraft < 3. else 2.) * (1. + .01 * Koennen.w(lauf, "tropfen")), n.maxTinte); anzeige.ladung(); treffer_gezaehlt(1); anzeige.gelernt("parade")
	if hat("f_blind") > 0 and is_instance_valid(g) and g.lebt(): g.haltung -= kraft; if g.haltung <= 0. and g.zustand not in [Samurai.PRALL, Samurai.OFFEN]: g.brich()
	if hat("p_ruhe") > 0: n.innen = 0.
	if hat("spiegel") > 0 and randf() < .25 * hat("spiegel") and is_instance_valid(g) and g.lebt() and g.siegel == 0: _siegle(g, 1, .5)
	ohneTreffer += 1; if ohneTreffer >= 10: tat("parade10")
	if is_instance_valid(g): Koennen.konter(self, g, d, kraft)
	platz.parade(n, g); umbau.parade(n, g); schliff.parade(n, g); meisterw.parade(n, g)
	if hat("g_antwort") > 0 and n.paraden % 3 == 0:
		var mi := n.global_position; klang.spiel("gong", mi, -1., 1.2); druckwelle(mi, 5.5, GOLD, .6, true); for x in platz.nahe(mi, 5.5): x.haltung -= 2.2; x.haltungT = 2.4; begleiter._bricht(x)
	if hat("konter") > 0: var m := n.global_position; nach(.05, func() -> void: rundhieb(m, 2.6, .9 * hat("konter")))
func gebrochen(g: Samurai) -> void:
	Waffenprobe.zaehl(self, "bruch")
	klang.spiel("bruch", g.global_position, 0.); umkehr = maxf(umkehr, .045); lahm = maxf(lahm, .4); lahmF = .3; zoom = maxf(zoom, 1.); ruettel = minf(ruettel + .25, .9); var m := zeichen(g.global_position + Vector3(0, 2.4, 0), 25, Samurai.OFFEN_T, .7, false); m.set_meta("an", g); blut.stoss(g.global_position + Vector3(0, 1.3, 0), Vector3.ZERO, 1.3, false, .25)
var naechstesOpfer: Samurai
func waehle_finisher(hinten: bool, helm: bool) -> Dictionary:
	if argumente.has("finisher"): return Finisher.alle[argumente["finisher"]]
	if naechstesOpfer is Waechter: return Finisher.alle[["tor", "schaft", "stich"][naechstesOpfer.punkte - 1]]
	if naechstesOpfer is Maler and naechstesOpfer.punkte == 2: return Finisher.alle["m_maler"]
	if naechstesOpfer != null and naechstesOpfer.boss and naechstesOpfer.punkte == 1:
		for k: Array in [[Faehrmann, "faehrmann"], [Zwilling, "zwilling"], [Schatten, "schatten"], [Glocke, "glocke"], [Puppenspieler, "puppen"], [Archivar, "archivar"], [Regent, "regent"], [Shogun, "shogun"], [Reiherin, "reiher"]]: if is_instance_of(naechstesOpfer, k[0]): return Finisher.alle["m_" + k[1]]
	if naechstesOpfer != null and naechstesOpfer.punkte > 1: return Finisher.alle["stich" if not blutkunst.form else "d_biss"]      # der General steht danach wieder auf, also nichts, was ihn zerteilt
	if blutkunst.form: return Finisher.daemon()
	return Finisher.waehle(hinten, helm, ninja.waffe)
# Beim letzten Gegner eines Raums geht die Kamera auf Schulterhoehe
func finisher_beginn(n: Ninja, g: Samurai) -> bool:
	for m in zeichenpool: if m.has_meta("an") and m.get_meta("an") == g: m.visible = false
	var gross: bool = argumente.has("gross") or str(n.fin.get("name", "")).begins_with("m_") or (gegner.size() == 1 and zuSpawnen == 0 and lauf.wellen.is_empty() and frei_wellen); kamSoll = 1. if gross else .34; var w := wrapf(Ninja.winkel(n.ziel) + PI / 2., -PI, PI); if absf(w) > PI / 2.: w = wrapf(w + PI, -PI, PI)
	kamMitte = g.global_position; w = clampf(w, -.95, .95); kamYaw = w
	if gross:
		for x: float in [0., .3, -.3, .55, -.55, .8, -.8]: if _sicht(w + x): kamYaw = w + x; break
	klang.spiel("zieh", n.global_position, -3.); anzeige.gelernt("finisher"); film.beginne(n, g); anzeige.einbl.zeige(g.wer + 1, gross, n.ziel.dot(Basis(Vector3.UP, kamYaw if gross else 0.).x) >= 0.); return gross
# Steht auf dem Weg zur Kamera etwas im Bild?
func _sicht(w: float) -> bool:
	var d := Vector3(sin(w), 0, cos(w))
	for k: Array in kreise: var o := Vector3(k[0], 0, k[1]) - kamMitte; var u := o.dot(d); if u > .8 and u < 8.4 and (o - d * u).length() < float(k[2]) + .5 + .12 * u: return false
	return true
func finisher_schritt(n: Ninja, was: String, x: Array) -> void:
	var g := n.opfer; if not is_instance_valid(g): return
	var yaw := Ninja.winkel(n.ziel); var F := n.fin
	match was:
		"hieb":
			var b := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, deg_to_rad(float(x[1])))
			if x.size() > 4: var h := Hieb.neu(self, n, b, float(x[2]), float(x[3]), float(x[4]), float(x[5]), float(x[6]), .4); h.blutig()
			else: var h := Hieb.neu(self, n, b, float(x[2]), 0, 0, 1, .5, .5, float(x[3])); h.global_position = n.finO + Vector3(0, float(x[2]), 0) - n.ziel * float(x[3]) * .5; h.blutig()
			klang.spiel("hieb%d" % (randi() % 3), n.global_position, -3.)
		"blut": var r := n.ziel.rotated(Vector3.UP, -deg_to_rad(float(x[2]))); blut.spritz(g.teil_ort(x[1]), r, float(x[3])); klang.spiel("schnitt%d" % (randi() % 3), g.global_position, -2.); stopp = maxf(stopp, .045); ruettel = minf(ruettel + .2, .8); g.ruckeln(r, .35)
		"ring": druckwelle(n.global_position * Vector3(1, 0, 1), float(x[1]), Vector3.ONE * .12, .4, true); blut.stoss(n.global_position * Vector3(1, 0, 1) + Vector3(0, .2, 0), Vector3.ZERO, float(x[1]) * .9, true, .4); ruettel = minf(ruettel + .15 * float(x[1]), .95)
		"welle": druckwelle(g.global_position * Vector3(1, 0, 1), float(x[2]), GOLD, .6, true); ruettel = minf(ruettel + .12 * float(x[2]), .95)
		"halt": stopp = maxf(stopp, float(x[2]))
		"wolke": blut.stoss(g.teil_ort(x[2]), Vector3.UP, float(x[3]), false, .5)
		"dorn": blutkunst.dornen(g.global_position * Vector3(1, 0, 1), float(x[2]), int(x[3]), .6)
		"regen": for i in int(float(x[2]) * 22.): blut.tropfen(g.teil_ort("brust") + Blut.zufall() * .3, Vector3(randf_range(-3.4, 3.4), randf_range(1., 8.), randf_range(-3.4, 3.4)), randf_range(.03, .11), i % 4 != 0)
		"tropft": for i in 16: nach(.01 * i, func() -> void: if is_instance_valid(g): blut.tropfen(g.global_position + Vector3(randf_range(-.4, .4), 4., randf_range(-.4, .4)), Vector3(0, -9., 0), randf_range(.04, .09)))
		"pfeil": zweit.finale(n, g, x[1])
		"klang": klang.spiel(x[1], n.global_position, float(x[2]), float(x[3]))
		"schnitt" when g.punkte > 1:
			anzeige.einbl.schnitt(); treffer_gezaehlt(1); klang.spiel("schnitt1", g.global_position, 0.); klang.spiel("wumm", g.global_position, 1.); klang.spiel("gong", g.global_position, -4., .7); stopp = .2; ruettel = .95; umkehr = .08; lahm = .5; lahmF = .3; var om := g.teil_ort("brust"); for i in 3: if F["name"] != "m_maler": blut.spritz(om, (n.ziel + Blut.zufall() * .5).normalized(), 1.2)
			if F["name"] == "m_maler": blut.stoss(om, Vector3.UP, 4., false, .6)
			else: blut.lache(g.global_position, 1.6)
			g.steht_auf(n.ziel); nach(.8, Stimme.laut.bind(g, "r"), g)
		"schnitt":
			anzeige.einbl.schnitt(); g.vollstreckt(F); Stimme.laut(g, "t"); treffer_gezaehlt(1); klang.spiel("schnitt1", g.global_position, 0.); klang.spiel("wumm", g.global_position, 1.); stopp = .13 if not n.finGross else .2; ruettel = minf(ruettel + .5, .95); umkehr = .05; var fall: float = F["fall"]; lahm = .25 if not n.finGross else .55; lahmF = .4 if not n.finGross else .28
			var orte := []; for e: Array in F["E"]: orte.append(g.teil_ort(e[0]) + Vector3(0, float(e[1]), 0))
			nach(maxf(.03, fall - .03), func() -> void: if is_instance_valid(g): _vollendet(g, F, orte, n.ziel), g)
func _vollendet(g: Samurai, F: Dictionary, orte: Array, d: Vector3) -> void:
	var r := d.rotated(Vector3.UP, -deg_to_rad(float(F["stoss"][0]))); for o: Vector3 in orte: blut.spritz(o, (r + Blut.zufall() * .35).normalized(), 1.25); blut.stoss(o, Vector3.UP, 2.2, true, .4)
	if ninja.finGross: nach(.05, func() -> void: blut.steht = .5)
	blut.lache(g.global_position, 2.2); var o := g.global_position; getoetet(g); Woche.finisher(lauf); hof.finisher(); blutkunst.lade(.12); blutkunst.labt(); zweit.fuelle(); ninja.tinte = minf(ninja.tinte + 1., ninja.maxTinte); Koennen.finisher(ninja); ruettel = minf(ruettel + .3, .95); klang.spiel("platsch", o, -2.)
	if hat("g_lampe") > 0:
		druckwelle(o, 6., GOLD, .6, true)
		for x in platz.nahe(o, 6.5):
			if x.boss: x.haltung -= 1.5; x.haltungT = 2.
			else: x.banne(1.6)
	if hat("g_asche") > 0:
		druckwelle(o, 4., Vector3(1., .5, .1), .5, true); klang.spiel("zuend", o, -2.)
		for x in platz.nahe(o, 4.2): wucht.zuende(x)
	if hat("g_rot") > 0 and ninja.leben == 1: ninja.leben = mini(2, ninja.maxLeben); klang.spiel("ting", o, -5., .7)
	if hat("f_duerre") > 0 and ninja.finisher % 2 == 0 and ninja.leben > 0: ninja.leben = mini(ninja.leben + 1, ninja.maxLeben); klang.spiel("ting", o, -6., .8)
	if hat("henker") > 0 and ninja.finisher % (5 - hat("henker")) == 0 and ninja.leben > 0: ninja.leben = mini(ninja.leben + 1, ninja.maxLeben); klang.spiel("ting", o, -6., .8)
	platz.vollendet(o); schliff.finisher(o)
	for x in gegner: if is_instance_valid(x): x.fuerchte(o)

func _zeigt(n: Ninja, e: Vector3) -> Vector3:
	var r := e.normalized() if e.length() > .25 else Ninja.richt(n.yaw)
	if not stick and not pruefung: var m := get_viewport().get_mouse_position(); var a := kam.project_ray_origin(m); var d := kam.project_ray_normal(m); var z := a + d * ((.9 - a.y) / d.y) - n.global_position; z.y = 0; if z.length() > .2: r = z.normalized()
	return r
# Zielrichtung: Maus oder Stick, dazu sanftes Einrasten auf den naechsten Gegner
# Wohin der Mauszeiger zeigt, vom Ninja aus
func zeiger(n: Ninja) -> Vector3:
	var m := get_viewport().get_mouse_position(); var a := kam.project_ray_origin(m); var d := kam.project_ray_normal(m); var z := a + d * ((.9 - a.y) / d.y) - n.global_position; z.y = 0; return z.normalized() if z.length() > .2 else Vector3.ZERO
func zielrichtung(n: Ninja, e: Vector3, weit := 3.6) -> Vector3:
	var r := e.normalized() if e.length() > .25 else Ninja.richt(n.yaw); var eng := 1.15 if e.length() > .25 else 3.2
	if not stick and not pruefung:
		var m := get_viewport().get_mouse_position(); var a := kam.project_ray_origin(m); var d := kam.project_ray_normal(m); var z := a + d * ((.9 - a.y) / d.y) - n.global_position; z.y = 0; if z.length() > .2: r = z.normalized(); eng = .75
	var best := r; var note := 9.; schrittmass = 1.; var nahe := weit < 4.; var zug := hat("w_hieb") if nahe else 0; weit += .9 * zug
	for g in gegner:
		if not is_instance_valid(g) or not g.lebt(): continue
		var d := g.global_position - n.global_position; d.y = 0; var l := d.length(); var w := acos(clampf(d.normalized().dot(r), -1, 1))
		if l < weit and w < (eng if nahe or l > 1.8 else maxf(eng, 1.9)) and w * 1.3 + l * .3 < note: note = w * 1.3 + l * .3; best = d.normalized(); schrittmass = clampf((l - 1.25) / 1.1, -.1, 1.7 + .75 * zug); if zug > 0 or (nahe and n.schlag.has("gerade")): schrittmass = minf(schrittmass, maxf(0., l - .9) / float(n.schlag.get("schritt", 1.2)))      # der lange Schritt endet vor ihm, nicht hinter ihm
	return best

func ninja_trifft(n: Ninja, s: Dictionary) -> void:
	var yaw := Ninja.winkel(n.ziel); var eb := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, deg_to_rad(float(s["kipp"]))); var z := 0; var tote := 0; var fe: Array = s.get("feld", [s["w0"], s["w1"]]); var w0 := minf(fe[0], fe[1]) - 10.; var w1 := maxf(fe[0], fe[1]) + 10.; var sinn := 1. if float(s["w1"]) > float(s["w0"]) else -1.; var f := (1. + .3 * hat("schaerfe")) * (1. + .4 * hat("schal") if kombo >= 6 else 1.) * (3. if n.geladen else 1.) * macht(); var letzt := n.schluss() and not n.ausDash; if letzt: f *= 1. + .2 * hat("wucht")
	f *= zweit.hieb(); f *= schliff.vor(); f *= meisterw.vor(n); f *= blutkunst.hieb(n, f, letzt); meisterw.hieb(n, f * float(s["schaden"]), letzt); umbau.hieb(n, f, letzt, float(s["schaden"])); schliff.hieb(n, f, letzt); welt.faecher(n.global_position, yaw, w0, w1, float(s["radius"]) * reichweite(), 2 if letzt else 1, sinn)
	if letzt and hat("sichel") > 0: _sichel(n.global_position, n.ziel, 1.2 * hat("sichel") * f)
	if hat("p_takt") > 0 and kombo >= 10 and not letzt: _sichel(n.global_position, n.ziel, .7 * f)
	if letzt and Koennen.w(lauf, "eisen") > 0: nach(.14, _nachhieb.bind(n.global_position, n.ziel, 0, .01 * Koennen.w(lauf, "eisen") * f * float(s["schaden"]) / 1.6))
	if letzt and hat("g_fuchs") > 0: for i in 2: nach(.17 + .13 * i, _nachhieb.bind(n.global_position, n.ziel, i, .8 * f))
	if letzt and hat("m_klinge") > 0: for i in 4: nach(.09 + .075 * i, _nachhieb.bind(n.global_position, n.ziel, i, .55 * f))
	konter.trifft(n)
	for g: Samurai in gegner.duplicate():
		if not is_instance_valid(g) or not g.lebt(): continue
		var d := g.global_position - n.global_position; d.y = 0; var l := d.length(); if l > float(s["radius"]) * reichweite() + .35: continue
		var w := rad_to_deg(angle_difference(yaw, Ninja.winkel(d))); if l > .7 and w1 - w0 < 340. and (w < w0 or w > w1): continue
		var r := d.normalized(); var hd := Basis(Vector3.UP, Ninja.winkel(d)) * Vector3(-sinn, 0, 0); var h: float = [1.44, 1.16, 1.02, 1.28, .66].pick_random(); var kb := Basis(Vector3.UP, Ninja.winkel(d)) * Basis(Vector3.BACK, deg_to_rad(float(s["kipp"]) + randf_range(-16, 16)))
		if randf() < .16: kb = Basis(Vector3.UP, Ninja.winkel(d) + randf_range(-.5, .5)) * Basis(Vector3.BACK, deg_to_rad(randf_range(68, 100))); h = 1.2
		if g.riss <= 0. and not hof.bricht() and not meisterw.bricht() and g.deckt(n.global_position) and not s.has("technik") and not (letzt and (hat("wucht") > 0 or n.waffe == "kusarigama")):      # die Kette greift um die Deckung herum
			var om := n.global_position.lerp(g.global_position, .6) + Vector3(0, 1.25, 0); funke(om, .9); klang.spiel("parade", om, -9., .85); stopp = maxf(stopp, .04); ruettel = minf(ruettel + .15, .7); if g.blockt(float(s["schaden"]) * f * float(n.W["bruch"]) / float(n.W["schaden"]), r): funke(om, 1.9); klang.spiel("parade", om, -1., 1.1); stopp = .09; n.abgelenkt(r); return
			n.v = -r * 1.5; continue
		var echt_ := g.innen * .5 if letzt else 0.; g.innen -= echt_; var erst := 1. + .6 * hat("erster") if g.leben >= g.lebenMax else 1.; erst *= platz.hiebfaktor(g) * umbau.faktor(n, g) * schliff.faktor(g) * konter.faktor(g)      # der dritte Hieb macht die Haelfte des inneren Schadens echt
		g.treffer(float(s["schaden"]) * f * erst + echt_, r, hd, kb, h, float(s["wucht"]) * (1.35 if letzt and g.rang == 0 else 1.)); z += 1; tote += 1 if not g.lebt() else 0
		if hat("doppel") > 0 and randf() < [0., .167, .333][hat("doppel")]: var sd := float(s["schaden"]) * f; nach(.09, func() -> void: if is_instance_valid(g) and g.lebt(): klang.spiel("schnitt2", g.global_position, -4., 1.2); trifft(g, sd * .6, r), g)
		if letzt and hat("p_stahl") > 0 and g.lebt() and g.siegel == 0: _siegle(g, 1, .55)
		platz.hieb(n, g, letzt); umbau.getroffen(g, letzt); schliff.getroffen(g, letzt); meisterw.getroffen(n, g, float(s["schaden"]) * f, letzt); blutkunst.getroffen(g); blutkunst.lade(.007); Koennen.hieb(self, g, r); zweit.klinge(g); if l > 2.7: Waffenprobe.zaehl(self, "fern")
	if z == 0: return
	n.geladen = false; if z >= 3: Waffenprobe.zaehl(self, "gruppe")
	if n.ausDash: Waffenprobe.zaehl(self, "dash")
	if is_instance_valid(strich): strich.blutig()
	treffer_gezaehlt(z); stopp = maxf(stopp, minf((.08 if tote == 0 else .13) + .012 * z + (.05 if letzt else 0.) + (.03 if n.waffe == "nodachi" else 0.), .22)); ruettel = minf(ruettel + (.0 if tote == 0 else .3) + .09 * tote, .75); ruck += (n.ziel + Basis(Vector3.UP, yaw) * Vector3(-sinn, 0, 0) * .7) * (.24 if tote == 0 else .5); zoom = maxf(zoom, .5 + .3 * tote)
	if tote > 0: klang.spiel("wumm", n.global_position, -1. + minf(tote, 3)); lahm = .16; lahmF = .45
	if tote >= 3: lahm = .5; lahmF = .3

# Alles, was jeden Schlag staerker macht
func macht() -> float: return (2. if Woche.hat(lauf, "glas") else .67 if Woche.hat(lauf, "flut") else 1.) * (1. + .12 * hat("schliff")) * (1.6 if hat("f_glas") > 0 else 1.) * (1.5 if hat("g_rot") > 0 and ninja.leben == 1 else 1.) * platz.opfer() * hof.macht() * blutkunst.macht() * (1. + .01 * Netsuke.wert(lauf, "shade") if ninja.leben <= 2 else 1.)
func tat(n: String) -> void:
	if uebung or not Werk.tat(n) or anzeige == null: return
	anzeige.meldung(Werk.TATEN[n][0], Werk.TATEN[n][1], true); var mw := Meisterwaffe.von(n); if mw != "": anzeige.meldung(Meisterwaffe.ALLE[mw]["haltung"], "Left behind by %s. You find it in The Arms Book, next to the %s." % [Meisterwaffe.ALLE[mw]["von"], Werk.WAFFEN[mw]["name"]], true)
func _nachhieb(o: Vector3, d: Vector3, i: int, schaden: float) -> void:
	var w := randf_range(-60, 60) + (0. if i % 2 == 0 else 180.); var h := Hieb.neu(self, ninja, Basis(Vector3.UP, Ninja.winkel(d)) * Basis(Vector3.BACK, deg_to_rad(w)), 1., -80, 80, 2.6, .5, .24); h.wer = null; h.global_position = o + d * (.7 + .25 * i) + Vector3(0, 1.05, 0); klang.spiel("hieb%d" % (i % 3), o, -8., 1.35)
	for g: Samurai in gegner.duplicate(): if is_instance_valid(g) and g.lebt(): var r := g.global_position - o; r.y = 0.; if r.length() < 3.8 and r.normalized().dot(d) > .35: h.blutig(); trifft(g, schaden, r, .6)
func _siegle(g: Samurai, k: int, zuend: float) -> void: g.siegel = k; g.siegelT = zuend; g.siegelF = 1.; g.geerbt = true; zeichen(g.global_position + Vector3(0, 2.4, 0), 28, .5, .5, false).set_meta("an", g)
func treffer_gezaehlt(n: int) -> void:
	if kombo + n >= 30: tat("kette")
	kombo += n; komboT = 3.; besteKombo = maxi(besteKombo, kombo); anzeige.kombo_an()

func getoetet(g: Samurai) -> void:
	for m in zeichenpool: if m.has_meta("an") and m.get_meta("an") == g: m.visible = false
	if lauf.auftrag != null: lauf.auftrag.gefallen(g)
	Waffenprobe.zaehl(self, "tote"); getoetet_n += 1; if hat("g_larve") > 0 and not g is Hoefling and getoetet_n % 5 == 0: hof.wirf(g.global_position + Vector3(0, 1.5, 0), Hof.ARTEN.pick_random(), (g.global_position - ninja.global_position).normalized())
	blutkunst.getoetet(g); platz.getoetet(g); schliff.getoetet(g); beiname.getoetet(g); gegner.erase(g); _praege(g)
	if hat("m_blut") > 0 and getoetet_n % 4 == 0 and ninja.leben > 0: ninja.leben = mini(ninja.leben + 1, ninja.maxLeben)
	for x in gegner: x.erschrick(g.global_position)
	if Woche.schwur(lauf, "atem") and not g.boss and not gegner.is_empty(): var oa := g.global_position; nach(.45, func() -> void: ring(oa, 5.2, 7.); klang.spiel("gong", oa, -12., 1.5))
	klang.spiel("spalt", g.global_position, -1.); zeichen(g.global_position + Vector3(randf_range(-.4, .4), 2.45, 0), [11, 12, 12, 13].pick_random(), .5, .55, false)
	var o := g.global_position; if hat("durst") > 0 and getoetet_n % (7 - 2 * hat("durst")) == 0 and ninja.leben > 0: ninja.leben = mini(ninja.leben + 1, ninja.maxLeben); klang.spiel("ting", o, -6., .8)
	if hat("platzen") + hat("m_blut") > 0: nach(.09, func() -> void: _platzen(o))
	if gegner.is_empty() and zuSpawnen == 0 and iai_opfer.is_empty(): _welle_ende()
func _welle_ende() -> void:
	ninja.schlag_ab()
	if lauf.ring != null: return
	if not frei_wellen or lauf.phase != Lauf.KAMPF or vorbei or lauf.modus in ["lehre", "erinnerung"]: return
	if lauf.wellen.is_empty(): lahm = 1.1; lahmF = .22; zoom = 1.3; umkehr = maxf(umkehr, .06); klang.spiel("gong", Vector3.ZERO, -5.); lauf.raum_fertig()
	else: lahm = .35; lahmF = .35; zoom = .7; pause = 1.

# ---- Siegel
var wellen_: Array[MeshInstance3D] = []; var wi := 0
func druckwelle(o: Vector3, gr: float, ton := JADE, dauer := .5, boden := false) -> void:
	var m := wellen_[wi]; wi = (wi + 1) % wellen_.size(); m.set_meta("t", 0.); m.set_meta("d", dauer); m.set_meta("g", gr); m.set_meta("b", boden); m.visible = true; m.global_position = Vector3(o.x, .1, o.z) if boden else o
	for x: Array in [["t", 0.], ["am_boden", 1. if boden else 0.], ["saat", randf()], ["ton", ton]]: m.set_instance_shader_parameter(x[0], x[1])
# Wem heftet der Ninja sein Siegel an?  Blickrichtung zaehlt, Angeschlagene zuerst
func siegelziel(n: Ninja, e: Vector3) -> Samurai:
	var best: Samurai = null; var note := 99.; var r := _zeigt(n, e)
	for g in gegner:
		if not is_instance_valid(g) or not g.lebt() or g.zustand == Samurai.KOMMT: continue
		var d := g.global_position - n.global_position; d.y = 0; var l := d.length(); if l > 6. * (1. + .25 * hat("weite")): continue
		var x := l * .4 + acos(clampf(d.normalized().dot(r), -1, 1)) * 1.6 - g.innen * .15 - (1.6 if g.spurT > .2 and g.spur != lauf.siegelart() and g.spur != "" else 0.); if x < note: note = x; best = g
	return best
# Siegel geht hoch: innerer Schaden wird echt, dazu Schaden je Ladung
func sprengen(g: Samurai) -> void:
	var k := g.siegel; g.siegel = 0; if not is_instance_valid(g) or not g.lebt(): return
	var o := g.global_position + Vector3(0, 1.15, 0); var d := (g.global_position - ninja.global_position); d.y = 0; d = d.normalized() if d.length() > .1 else Vector3.FORWARD; var kunst := g.kunst if g.kunst != "" else lauf.siegelart(); var eigen_ := g.kunst; g.kunst = ""; var st := hat(kunst) - 1
	var s: float = (1.4 + 1.6 * k) * {"": 1., "bersten": 1.45 + .3 * st, "bannen": 1. + .2 * st, "zehren": .9 + .2 * st, "faden": (1. if not g.geerbt else .8) + .15 * st}[kunst] * (1.5 if hat("m_siegel") > 0 else 1.) * g.siegelF * platz.sprengfaktor(g) * (1. + .01 * Koennen.w(lauf, "last")) + g.innen; g.siegelF = 1.; var geerbt := g.geerbt; g.innen = 0.; g.bann = 0.; schliff.gesprengt()
	if hat("nachhall") > 0: var sn := s * .33 * hat("nachhall"); nach(.34, func() -> void: if is_instance_valid(g) and g.lebt(): druckwelle(g.global_position + Vector3(0, 1.1, 0), 1.2, JADE, .3); klang.spiel("wumm", g.global_position, -3., 1.3); trifft(g, sn / 1.6, d, .6), g)
	if kunst == "bersten": druckwelle(g.global_position, 2.7 + .4 * st, JADE, .45, true); for x: Samurai in gegner.duplicate(): if x != g and is_instance_valid(x) and x.global_position.distance_to(g.global_position) < 2.7 + .4 * st: trifft(x, .7 * k * (1. + .3 * st), x.global_position - g.global_position, 1.3)
	if kunst == "faden" and not g.geerbt: _faden(g, k, st)
	g.geerbt = false; welt.rund(g.global_position, 1.1 + .2 * k + (1.2 if kunst == "bersten" else 0.), 2)
	druckwelle(o, .95 + .15 * k, JADE, .36); druckwelle(g.global_position, 1.25 + .2 * k, JADE, .5, true); funke(o, 2.2, JADE); klang.spiel("wumm", o, 2.); klang.spiel("iai", o, -3., .75); klang.spiel("bruch", o, -5., .7)
	stopp = maxf(stopp, .08 + .03 * k); ruettel = minf(ruettel + .4 + .15 * k, 1.); zoom = maxf(zoom, .8); umkehr = .035; umkehrTon = Vector3(.5, .86, .74); lahm = maxf(lahm, .16 + .06 * k); lahmF = .35; treffer_gezaehlt(k); for i in 3 + k: blut.spritz(o, (Blut.zufall() + Vector3.UP * .4).normalized(), .7)
	blut.fleck(g.global_position, Vector2(3.2, 3.), 4 + randi() % 4, randf() * TAU, .5, 0., false)
	if g.rang == 0 and g.zustand in [Samurai.AUS, Samurai.SCHLAG]: g.zustand = Samurai.NAH; g.marke = false
	var tot := getoetet_n; g.treffer(s, d, d.cross(Vector3.UP), Basis(Vector3.UP, Ninja.winkel(d)) * Basis(Vector3.BACK, deg_to_rad(randf_range(-50, 50))), randf_range(.95, 1.35), 1.7)
	if getoetet_n > tot: ninja.tinte = minf(ninja.tinte + hat("ernte") + Koennen.w(lauf, "rueck"), ninja.maxTinte)
	if hat("donner") > 0: for x: Samurai in gegner.duplicate(): if is_instance_valid(x) and x != g and x.global_position.distance_to(o) < 3.2: trifft(x, 1.1 * hat("donner"), x.global_position - o, 1.3)
	platz.gesprengt(g, geerbt); if not geerbt: blutkunst.siegel(g)
	if kunst == "zehren": platz.wund(g, 1 + int(st > 0)); ninja.tinte = minf(ninja.tinte + (.5 + .25 * st if not geerbt else .2), ninja.maxTinte); platz._strich(o, ninja.global_position + Vector3(0, 1.1, 0), Vector3(.9, .03, .06), .45)
	siegelpaar.gezuendet(g, eigen_, k, o)

# Das verbundene Siegel springt weiter: ein Faden zum Naechsten, der dort noch einmal hochgeht. Steht keiner da, trifft es denselben ein zweites Mal
func _faden(g: Samurai, k: int, st: int) -> void:
	var L := gegner.filter(func(x: Samurai) -> bool: return is_instance_valid(x) and x != g and x.lebt() and x.siegel == 0 and x.zustand != Samurai.KOMMT and x.global_position.distance_to(g.global_position) < 7.5); L.sort_custom(func(a: Samurai, b: Samurai) -> bool: return a.global_position.distance_to(g.global_position) < b.global_position.distance_to(g.global_position)); var o := g.global_position
	if L.is_empty():
		var wer: WeakRef = weakref(g); nach(.42, func() -> void:
			var h: Samurai = wer.get_ref(); if h != null and h.lebt() and h.siegel == 0: h.siegel = k; h.kunst = "faden"; h.siegelT = .01; h.geerbt = true)
		return
	for x: Samurai in L.slice(0, 1 + st):
		var d := x.global_position - o; d.y = 0.; var l := maxf(d.length(), .1); var h := Hieb.neu(self, ninja, Basis(Vector3.UP, Ninja.winkel(d)), 1.1, 0, 0, 1, .3, .5, l); h.wer = null; h.faerbe(JADE); h.global_position = o + Vector3(0, 1.1, 0); siegelpaar.setze(x, "faden"); x.siegel = k; x.siegelT = .4; x.geerbt = true; zeichen(x.global_position + Vector3(0, 2.4, 0), 14, .5, .5, false).set_meta("an", x)
# ---- Papierpfeile des Begleiters: wenig Schaden, viel innerer Schaden, holen Schuetzen aus dem Zug
func flug(o: Vector3, r: Vector3, mit: Dictionary) -> void:
	var m := MeshInstance3D.new(); var na := "kunai" if Modell.gibt("kunai") else "pfeil"; m.mesh = Modell.netz(na, Modell.lade(na)); m.material_override = Koerper.material(); add_child(m); m.set_instance_shader_parameter("akzent", Werk.SCHALE[Werk.schal][1])
	var s := MeshInstance3D.new(); s.mesh = Samurai._kq; s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s.extra_cull_margin = 3.; add_child(s); s.visible = Samurai._kq != null; var x := {"m": m, "s": s, "o": o, "d": r, "t": 0., "g": [], "fest": -1., "vor": o}; x.merge(mit, true); wuerfe.append(x)
func _wuerfe_weg() -> void:
	for x in wuerfe: (x["m"] as Node).queue_free(); (x["s"] as Node).queue_free()
	for x in ringe: (x["m"] as Node).queue_free()
	ringe.clear(); wuerfe.clear(); muenzen.clear(); muenzM.visible = false
# Kommt die Strecke a-b am Punkt z vorbei? Geschosse pruefen so ihren ganzen Weg, das erste Stueck ab der Hand: sonst fliegen sie durch alles hindurch, was direkt davor steht
static func streift(a: Vector3, b: Vector3, z: Vector3, r: float) -> bool:
	var p := Vector2(a.x, a.z); var s := Vector2(b.x, b.z) - p; var q := Vector2(z.x, z.z) - p; var u := clampf(q.dot(s) / maxf(s.length_squared(), .0001), 0., 1.); return (q - s * u).length() < r
func _wuerfe_lauf(dt: float) -> void:
	for i in range(wuerfe.size() - 1, -1, -1):
		var x := wuerfe[i]; var d: Vector3 = x["d"]; x["t"] += dt; var o: Vector3 = x["o"]; var fort := false; var m: MeshInstance3D = x["m"]
		if float(x["fest"]) >= 0.: x["fest"] += dt; m.set_instance_shader_parameter("da", 1. - smoothstep(.9, 1.4, x["fest"])); if x["fest"] > 1.4: m.queue_free(); (x["s"] as Node).queue_free(); wuerfe.remove_at(i); 
		if float(x["fest"]) >= 0.: continue
		var vor: Vector3 = x["vor"]; o += d * 25. * dt; x["o"] = o; if lauf.auftrag != null: lauf.auftrag.bahn(vor, o, .3)
		x["vor"] = o; var q := d.cross(Vector3.UP).normalized(); m.global_transform = Transform3D(Basis(q, d, q.cross(d)).rotated(d, float(x["t"]) * 20.).scaled_local(Vector3.ONE * 1.5), o)
		var st: MeshInstance3D = x["s"]; var y := d * minf(2.4, float(x["t"]) * 25.); st.global_transform = Transform3D(Basis(q, y, q.cross(d)), o - y * .5); st.set_instance_shader_parameter("t", 1.); st.set_instance_shader_parameter("breite", .13); st.set_instance_shader_parameter("ton", Vector3(.7, .85, 1.))
		for g: Samurai in gegner.duplicate():
			if not is_instance_valid(g) or not g.lebt() or g in x["g"] or not streift(vor, o, g.global_position, .55 + g.dick * .6) or (g.global_position - vor).dot(d) < -.35: continue
			(x["g"] as Array).append(g); _wurf_trifft(g, d); fort = true; break
		if float(x["t"]) > .8: fort = true
		if fort: m.queue_free(); st.queue_free(); wuerfe.remove_at(i); continue
		for k: Array in kreise: if Vector2(o.x - float(k[0]), o.z - float(k[1])).length() < float(k[2]): x["fest"] = 0.; st.visible = false; klang.spiel("schritt2", o, -5., 1.8); break
func _wurf_trifft(g: Samurai, d: Vector3) -> void:
	var o := g.global_position + Vector3(0, 1.2, 0); var hinten := Ninja.richt(g.yaw).dot(d) > .3; var gi := 1.3; funke(o - d * .4, 1., Vector3(.7, .85, 1.)); stopp = maxf(stopp, .03)
	if g.riss <= 0. and not hof.bricht() and g.deckt(g.global_position - d):
		klang.spiel("parade", o, -8., 1.5); g.haltung -= gi * .5; g.haltungT = 1.8
		if g.haltung <= 0.: g.brich()
	else:
		klang.spiel("stich", o, -3., 1.4); treffer_gezaehlt(1); var zog := g is Krieger and (g as Krieger).typ == Krieger.BOGEN and g.zustand == Samurai.AUS and g.rang == 0; g.innen = minf(g.innen + gi, g.leben); g.treffer(.8 * macht() * (1.5 if hinten else 1.), d, d.cross(Vector3.UP), Basis(Vector3.UP, Ninja.winkel(d)), 1.2, .5)
		if is_instance_valid(g) and g.lebt(): if zog: g.eigen = false; g.marke = false; g.kette = []; g.start = g.p.duplicate(); g.start[Posen.DR] = 0.; g.zustand = Samurai.WEH; g.t = -.2; g.weh = 0
# ---- Mon: springt aus Gefallenen und rollt zum Ninja. Gezaehlt wird sofort
func _praege(g: Samurai) -> void:
	if uebung or lauf.modus in ["werk", "bosse", "duo"]: return
	var z := roundi((3. + randf() * 2. + {1: 10., 2: 30., 3: 24., 4: 22., 5: 40.}.get(g.rang, 0.)) * (1. + .5 * hat("glueck")) * (3. if hat("f_gier") > 0 else 1.) * (2. if Woche.hat(lauf, "eile") else 1.) * (1. + .01 * Koennen.w(lauf, "aermel"))); lauf.mon += z; lauf.monGesamt += z; if lauf.mon >= 150: tat("reich")
	for i in mini(z, 14): var w := randf() * TAU; muenzen.append({"o": g.global_position + Vector3(0, 1.1, 0), "v": Vector3(cos(w), 0, sin(w)) * randf_range(1., 3.4) + Vector3(0, randf_range(3., 5.5), 0), "t": -randf() * .25, "w": randf() * TAU})
static func _ersatzmuenze() -> Mesh: var z := CylinderMesh.new(); z.top_radius = .09; z.bottom_radius = .09; z.height = .025; z.radial_segments = 10; z.rings = 1; var m := StandardMaterial3D.new(); m.albedo_color = Color(.9, .6, .15); z.material = m; return z
func _muenzen_lauf(dt: float) -> void:
	if muenzen.is_empty(): muenzM.visible = false; return
	muenzM.visible = true; var mm := muenzM.multimesh; var zu := ninja.global_position + Vector3(0, .9, 0)
	for i in range(muenzen.size() - 1, -1, -1):
		var x := muenzen[i]; x["t"] += dt; var v: Vector3 = x["v"]; var o: Vector3 = x["o"]
		if x["t"] < .55:
			v.y -= 15. * dt
			if o.y < .12 and v.y < 0.: v = Vector3(v.x * .6, -v.y * .45, v.z * .6)
		else: v = v.lerp((zu - o).normalized() * (6. + 26. * (float(x["t"]) - .55)), 1. - exp(-dt * 9.))
		x["v"] = v; x["o"] = o + v * dt; if x["t"] > .55 and (x["o"] as Vector3).distance_to(zu) < .6 or x["t"] > 3.: klang.spiel("muenze", o, -14.); muenzen.remove_at(i)
	mm.visible_instance_count = mini(muenzen.size(), mm.instance_count); for i in mm.visible_instance_count: var x := muenzen[i]; mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, float(x["w"]) + float(x["t"]) * 9.) * Basis(Vector3.RIGHT, 1.1), x["o"]))
# ---- Goldene Ringe laufen ueber den Boden: nur der Dash traegt hindurch
var fassung := ""      # welcher Meister gerade in neuer Fassung da ist
var ringe: Array[Dictionary] = []; static var _rq: PlaneMesh
func ring(o: Vector3, tempo: float, weit: float, ton := GOLD, echo := false) -> void:
	if _rq == null: _rq = PlaneMesh.new(); _rq.size = Vector2.ONE * 2.; _rq.material = Bilder.stoff("ring", 2, {"rausch": Bilder.hol("rausch")})
	var m := MeshInstance3D.new(); m.mesh = _rq; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); o.y = .09; m.global_transform = Transform3D(Basis().scaled(Vector3(weit, 1, weit)), o); m.set_instance_shader_parameter("weit", weit); m.set_instance_shader_parameter("ton", ton); m.set_instance_shader_parameter("saat", randf()); ringe.append({"m": m, "o": o, "r": .3, "v": tempo, "w": weit, "da": false, "echo": echo})
func _ringe_lauf(dt: float) -> void:
	for i in range(ringe.size() - 1, -1, -1):
		var x := ringe[i]; x["r"] += float(x["v"]) * dt; var u: float = x["r"] / x["w"]; var m: MeshInstance3D = x["m"]; m.set_instance_shader_parameter("r", minf(u, 1.)); m.set_instance_shader_parameter("weg", smoothstep(.8, 1., u) if x["v"] > 0. and not x["echo"] else 0.)
		if u >= 1. and x["echo"] and not vorbei: x["echo"] = false; x["v"] = -float(x["v"]) * .9; x["da"] = false; x["da2"] = false; klang.spiel("glocke", x["o"], -4., 1.2); continue      # das Echo laeuft zurueck
		if u >= 1. or vorbei or x["r"] < .25: m.queue_free(); ringe.remove_at(i); continue
		for n in koop.beide():
			var da := "da" if n == koop.eins() else "da2"
			var d := n.global_position - (x["o"] as Vector3); d.y = 0.; if x.get(da, false) or absf(d.length() - float(x["r"])) > .28 or n.zustand in [Ninja.FINAL, Ninja.TOT]: continue
			var war := koop.als(n)
			if n.zustand == Ninja.SPRUNG: x[da] = true; knapp()
			elif n.unverwundbar <= 0.: x[da] = true; n.treffer(x["o"], 1)
			koop.als(war)
# Wie bald erreicht ein Ring den Ninja?
func ring_rest() -> float:
	var w := 9.; for x in ringe: var d := (ninja.global_position - (x["o"] as Vector3)) * Vector3(1, 0, 1); var r := (d.length() - float(x["r"])) * signf(x["v"]); if r > -.1 and not x["da"]: w = minf(w, r / absf(x["v"]))
	return w
# Wasser, das aus dem Boden schlaegt
func fontaene(o: Vector3, gr := 1.) -> void:
	if klang.ort in Klang.KALT:
		for i in 3: blut.schnee(o + Vector3(0, .4 + .6 * i, 0) * gr, Vector3.UP, (2. - .4 * i) * gr, .5 + .1 * i)
		klang.spiel("laut_atem", o, 0., .8); return
	for i in 3: blut.stoss(o + Vector3(0, .5 + .7 * i, 0) * gr, Vector3.UP, (1.7 - .3 * i) * gr, false, .4 + .08 * i)
	for i in 34: var w := randf() * TAU; blut.tropfen(o + Vector3(cos(w), .2, sin(w)) * .4 * gr, Vector3(cos(w) * randf_range(.5, 2.4), randf_range(4., 8.), sin(w) * randf_range(.5, 2.4)) * gr, randf_range(.02, .06), false)
	klang.spiel("platsch", o, -2., .7)
# ---- Gaben
func trifft(g: Samurai, schaden: float, d: Vector3, wucht := 1.) -> void:
	if not is_instance_valid(g) or not g.lebt(): return
	d.y = 0.; d = d.normalized() if d.length() > .01 else Vector3.FORWARD; if g.riss <= 0. and not hof.bricht() and g.deckt(g.global_position - d): funke(g.global_position - d * .5 + Vector3(0, 1.2, 0), .8); klang.spiel("parade", g.global_position, -12., .9); g.blockt(schaden * 1.4, d, false); return
	treffer_gezaehlt(1); stopp = maxf(stopp, .035); ruettel = minf(ruettel + .12, .7)
	g.treffer(schaden * 1.6, d, d.cross(Vector3.UP), Basis(Vector3.UP, Ninja.winkel(d)) * Basis(Vector3.BACK, deg_to_rad(randf_range(-32, 32))), randf_range(.85, 1.4), wucht)
func rundhieb(o: Vector3, radius: float, schaden: float) -> Array[Samurai]:
	var wen: Array[Samurai] = []; var h := Hieb.neu(self, ninja, Basis(Vector3.UP, randf() * TAU), 1., -170, 170, radius, .8, .36); h.wer = null; h.global_position = o + Vector3(0, 1, 0); klang.spiel("wirbel", o, -7., 1.15); welt.rund(o, radius)
	for g: Samurai in gegner.duplicate(): if is_instance_valid(g) and g.global_position.distance_to(o) < radius + .3: h.blutig(); wen.append(g); trifft(g, schaden, g.global_position - o, 1.2)
	return wen
func _sichel(o: Vector3, d: Vector3, schaden: float, gr := 1., lang := .5) -> void:
	var h := Hieb.neu(self, ninja, Basis(Vector3.UP, Ninja.winkel(d)), .95, -62, 62, 1.7 * gr, .75 * gr, lang + .12); h.wer = null; h.flug = d * 13.; h.global_position = o + Vector3(0, .95, 0); sicheln.append({"h": h, "o": o, "d": d, "t": 0., "s": schaden, "g": [], "gr": gr, "lang": lang})
func _platzen(o: Vector3) -> void:
	var st_ := hat("platzen") + hat("m_blut"); var weit := 1.5 + .6 * st_; var da := false
	for g: Samurai in gegner.duplicate(): if is_instance_valid(g) and g.global_position.distance_to(o) < weit: da = true; trifft(g, .8 * st_, g.global_position - o)
	if da: for i in 5: var w := TAU * i / 5. + randf(); blut.spritz(o + Vector3(0, .8, 0), Vector3(cos(w), .1, sin(w)), .45)
func dash_beginn(n: Ninja) -> void:
	umbau.lege_blatt(n); schliff.dash(n)
	var o := n.global_position; platz.dash_beginn(n); blutkunst.dash_beginn(n)
	if hat("p_donner") > 0: nach(.1, func() -> void: druckwelle(o, 2.3, JADE, .4, true); welt.rund(o, 2., 2); klang.spiel("wumm", o, -4., 1.2); for g: Samurai in gegner.duplicate(): if is_instance_valid(g) and g.global_position.distance_to(o) < 2.4: trifft(g, 1.1, g.global_position - o, 1.4))
func dash_schnitt(n: Ninja) -> void:
	platz.dash_bahn(n); linien.dash(n); hof.dash(n); blutkunst.dash(n); Koennen.dash(n)
	if hat("p_sturm") > 0 and not n.sturm and blut.nass(n.global_position): n.sturm = true; _sichel(n.global_position, n.ziel, 1.5); klang.spiel("wirbel", n.global_position, -4., 1.1)
	if hat("windklinge") == 0: return
	welt.rund(n.global_position, .7)
	for g: Samurai in gegner.duplicate(): if is_instance_valid(g) and not g in n.dashHit and g.global_position.distance_to(n.global_position) < 1.25: n.dashHit.append(g); klang.spiel("schnitt1", g.global_position, -4.); trifft(g, float(hat("windklinge")), n.ziel)
# Letzter Atem: einmal je Lauf
var rettet := 1      # mit so viel Leben steht er wieder
func rette() -> bool:
	var nagel := Netsuke.wert(lauf, "gate") if not Netsuke.auf_ else 0; var noch := Koennen.w(lauf, "nochnicht") if not Koennen.auf_ else 0; rettet = 1; if (hat("atem") == 0 or lauf.atemWeg) and nagel == 0 and noch == 0: return false
	if hat("atem") > 0 and not lauf.atemWeg: lauf.atemWeg = true
	elif nagel > 0: Netsuke.auf_ = true; rettet = nagel; klang.spiel("gong", ninja.global_position, -3., .8)
	else: Koennen.auf_ = true; rettet = noch; klang.spiel("gong", ninja.global_position, -3., .8)
	lahm = 1.; lahmF = .2; umkehr = .12; zoom = 1.6; klang.spiel("einzug", ninja.global_position, 1.)
	for g in gegner: if is_instance_valid(g) and g.lebt() and g.global_position.distance_to(ninja.global_position) < 5.: var d := (g.global_position - ninja.global_position).normalized(); g.zustand = Samurai.WEH; g.t = -.6; g.marke = false; g.start = g.p.duplicate(); g.v = d * 11.; g.ruckeln(d, 1.); if g is Archivar or g is Regent: g.call("_weg")
	nach(.01, func() -> void: ninja.unverwundbar = 1.8); return true

func iai_beginn(n: Ninja) -> void:
	klang.spiel("zieh", n.global_position); lahm = .1; lahmF = .55; zoom = .7; druckwelle(n.global_position, 1.2, JADE, .3, true)
# Wohin der Siegelsprung traegt: hinter den Gegner. Steht dort etwas, dann schraeg hinter ihn
func iai_ziel(n: Ninja, g: Samurai) -> Vector3:
	var o := g.global_position; o.y = 0.; var d := o - n.global_position; d.y = 0.; d = d.normalized() if d.length() > .05 else Ninja.richt(n.yaw); var L := 1.55 + g.dick + .6 * hat("weite")
	for w: float in [0., .3, -.3, .6, -.6, .9, -.9]:
		for l: float in [L, L * .8]: var z := o + d.rotated(Vector3.UP, w) * l; if halte(z, .35).distance_to(z) < .12: return z
	return halte(o + d * L, .35)
func iai_schnitt(n: Ninja, a: Vector3, b: Vector3, opfer: Samurai) -> void:
	if is_instance_valid(opfer) and opfer.lebt():      # an der Mauer ist hinter ihm kein Platz: dann tauschen beide die Seite
		var hin := (b - a).normalized(); var og := opfer.global_position; og.y = 0.; if (b - og).dot(hin) < .9 + opfer.dick * .5: opfer.global_position = halte(b - hin * (1.1 + opfer.dick), opfer.dick)
		opfer.warte = maxf(opfer.warte, .7); opfer.ruckeln(hin, .6)
	klang.spiel("sprung", b, 0., .8); klang.spiel("zieh", b, -2., 1.3); var d := b - a; var L := maxf(d.length(), .1); d /= L; var h := Hieb.neu(self, n, Basis(Vector3.UP, Ninja.winkel(d)), 1.05, 0, 0, 1, .4, .45, L + 1.); h.faerbe(JADE); h.global_position = a + Vector3(0, 1.05, 0) - d * .5
	for g: Samurai in gegner.duplicate():
		if not is_instance_valid(g) or not g.lebt(): continue
		var r := g.global_position - a; r.y = 0; var u := clampf(r.dot(d), 0, L); if g == opfer or (r - d * u).length() < 1.1 * (1. + .4 * hat("weite")): Waffenprobe.zaehl(self, "siegel"); siegelpaar.setze(g, lauf.siegelart()); g.siegel = n.ladung; g.siegelF = 1.; g.geerbt = false; g.siegelT = _zuender(g, n.ladung); zeichen(g.global_position + Vector3(0, 2.4, 0), 28, .55, .6, false).set_meta("an", g); funke(g.global_position + Vector3(0, 1.2, 0), 1.2, JADE)
	welt.bahn(a, b, .9, 2); ruettel = maxf(ruettel, .3); platz.siegel_gesetzt(n, opfer); lauf.siegelDran += 1; if is_instance_valid(opfer): konter.gesetzt(opfer, d)
# Wie lange das Siegel brennt. Das Bannsiegel haelt den Gegner so lange fest
func _zuender(g: Samurai, k: int) -> float:
	match lauf.siegelart():
		"bersten": return .42
		"bannen": var d := (.95 if g.boss else 1.35) + .2 * k + .3 * (hat("bannen") - 1); g.banne(d); return d
	return .55
func knapp() -> void:
	if lahm > .1: return
	lahm = .4 + .3 * hat("fluss"); lahmF = .25; zoom = .8; ninja.geladen = hat("stille") > 0; ninja.tinte = minf(ninja.tinte + .5 + .5 * hat("fluss"), ninja.maxTinte); klang.spiel("ting", ninja.global_position, -2., .7); platz.knapp()

func ninja_verletzt() -> void:
	ohneTreffer = 0; platz.verletzt(); schliff.verletzt(); if hat("p_herz") > 0: for g in gegner: if is_instance_valid(g) and g.lebt() and g.siegel == 0 and g.global_position.distance_to(ninja.global_position) < 4.: _siegle(g, 1, .6)
	stopp = .13; ruettel = 1.; gefahr = 1.; kombo = kombo if hat("narbe") > 0 else 0; klang.spiel("weh"); umkehr = .035
func ninja_tot(_r: Vector3) -> void: vorbei = true; vorbeiT = 0; lahm = 2.2; lahmF = .2; zoom = 1.8; klang.ziel = 0; klang.spiel("gong", Vector3.ZERO, -3., .8); nach(.12, func() -> void: klang.spiel("tod", Vector3.ZERO, -3.)); blut.lache(ninja.global_position, 2.6); anzeige.ende(); lauf.tot()

func will_angreifen(g: Samurai) -> bool:
	if not beiname.darf(g): return false
	if angriffT > 0 or g.waffenlos > 0. or vorbei or ninja.zustand == Ninja.FINAL: return false
	if lauf.paar != null: return lauf.paar.darf(g)
	if lauf.jagd != null and lauf.jagd.da and g == lauf.jagd.g: angriffT = .5; return true      # der Jaeger fragt niemanden, die anderen warten auf ihn
	var n := 0; for x in gegner: if is_instance_valid(x) and x != g and x.marke: n += 1
	if n >= (1 if haerte() < 3.95 else 2) + int(Woche.schwur(lauf, "meute")) + int(koop.an): return false
	angriffT = maxf(.3, .77 - haerte() * .0575) * (.7 if Woche.schwur(lauf, "meute") else 1.); return true
func warnung(g: Samurai, d: float) -> void:
	if g.gefaehrlich(): klang.spiel("bruch", g.global_position, -8., 1.5); klang.spiel("ting", g.global_position, -3., .6); var w := zeichen(g.global_position, 27, d + .1, 1.05 if g.boss else .9, false); w.set_meta("an", g); w.set_meta("y", 4.1 if g is Waechter else (3.3 if g.boss else 2.75)); w.set_instance_shader_parameter("innen", GOLD * 1.25); return      # 危: nicht blocken
	if g.kettenI > 0: return
	klang.spiel("ting", g.global_position, -9.)

func zeichen(o: Vector3, nr: int, dauer := .6, gr := .72, fleck := true) -> MeshInstance3D:
	var m := zeichenpool[zi]; zi = (zi + 1) % zeichenpool.size()
	if not is_instance_valid(m): m = MeshInstance3D.new(); m.mesh = zeichenpool[zi].mesh; add_child(m); zeichenpool[(zi + zeichenpool.size() - 1) % zeichenpool.size()] = m
	m.set_meta("an", null); m.set_meta("y", 2.4); m.set_instance_shader_parameter("innen", {25: JADE * 1.3, 26: JADE * 1.3, 28: JADE * 1.3}.get(nr, Vector3.ONE * .95))
	m.set_meta("t", 0.); m.set_meta("d", dauer); m.set_meta("g", gr); m.visible = true; m.global_transform = Transform3D(kam.global_basis, o); m.set_instance_shader_parameter("nr", float(nr)); m.set_instance_shader_parameter("weg", 0.); if fleck: blut.stoss(o, Vector3.ZERO, 1.9 * gr, false, dauer * 1.25, true)
	return m
func schritt(k: Koerper, s: int, lautst: float) -> void:
	var ug := klang.untergrund(); klang.spiel("schritt%s%d" % ["" if ug == "" else "_" + ug, randi() % 4], k.global_position, -18. + 5. * lautst); var id := k.get_instance_id(); var o := k.global_transform * Vector3(.12 if s == 0 else -.12, 0, -.05)
	if blut.nass(o): nassF[id] = 9
	elif nassF.get(id, 0) > 0: nassF[id] -= 1; var y := k.rotation.y; blut.fleck(o, Vector2(.27, .115), -1, -y - PI / 2., .25 + .07 * (9 - nassF[id]), .3)
# an = woran der Aufruf haengt: ist es bis dahin weg, entfaellt er
func nach(d: float, f: Callable, an: Object = null) -> void:
	if d <= 0: f.call()
	else: spaeter.append([d, f, weakref(an) if an != null else null, koop.drin])

var gemalt := Gemalt.new(self); var naechsterRang := 0; var abgrund := Abgrund.new(); var blickO := Vector3.ZERO; var blickT := 0.; var blick := 0.; var weiter := 0.
# Kamera schaut eine Weile woanders hin
var fernB := 0.; var blickN := -51.; var blickW := 14.2
func blicke(o: Vector3, dauer: float, neigung := -51., abstand := 14.2) -> void: blickO = o; blickT = dauer; blickN = neigung; blickW = abstand
# Kamerafahrt zum Auftritt eines Meisters, dazu spielt der Ninja seinen Teil
var fahrtK := []; var fahrtT := 0.; var fahrtO := Vector3.ZERO
func auftritt(wer: String, g: Samurai) -> void: nach(1.1, Stimme.laut.bind(g, "r"), g); fahre(wer, g.global_position * Vector3(1, 0, 1)); ninja.spiele(wer, fahrtO)
func fahre(wer: String, o: Vector3) -> void: fahrtK = Szenen.FAHRT[wer]; fahrtT = 0.; fahrtO = o
func _fahrt(dt: float) -> void:
	if fahrtK.is_empty(): return
	fahrtT += dt; var ende: float = fahrtK[-1][0]; if fahrtT > ende + .8 or vorbei: fahrtK = []; return
	var A: Array = fahrtK[0]; var B: Array = A; var u := 0.
	for x: Array in fahrtK:
		B = x; if fahrtT < float(x[0]): break
		A = x
	if A != B: u = smoothstep(float(A[0]), float(B[0]), fahrtT)
	var b := Basis(Vector3.UP, lerpf(A[4], B[4], u)) * Basis(Vector3.RIGHT, deg_to_rad(lerpf(A[2], B[2], u))); var o := fahrtO + (A[1] as Vector3).lerp(B[1], u) + b.z * lerpf(A[3], B[3], u) * 1.55; var g := smoothstep(0., .35, fahrtT) * (1. - smoothstep(ende - .1, ende + .8, fahrtT))
	var s2 := ruettel * ruettel * .05 * float(Einst.w["wackeln"]); kam.global_transform = Transform3D(kam.global_basis.orthonormalized().slerp(b, g), kam.global_position.lerp(o + b.x * sin(fahrtT * 71.) * s2 + b.y * sin(fahrtT * 83.) * s2, g))
func _spawne() -> void:
	var wer: String = argumente.get("typ", ""); if wer == "" and naechsterRang == 0 and frei_wellen and lauf.folge != "": wer = lauf.folge[0]; lauf.folge = lauf.folge.substr(1)
	elif wer == "" and naechsterRang == 0 and frei_wellen and lauf._theater(): wer = "P"
	elif wer == "" and naechsterRang == 0 and frei_wellen and lauf._brand(): wer = "G"
	elif wer == "" and naechsterRang == 0 and frei_wellen and lauf._hof(): wer = "I"
	elif wer == "" and naechsterRang == 0 and frei_wellen and lauf._meer(): wer = "N"
	elif wer == "" and naechsterRang == 0 and frei_wellen and lauf._pass(): wer = "W"      # Schwur der Menge: auch der Zusaetzliche gehoert auf den Pass
	if argumente.get("typ", "") == "": wer = beiname.typ(wer)
	var g: Samurai
	match naechsterRang:
		0: g = Krieger.new() if wer in ["S", "B", "D"] else (Ertrunkener.new() if wer == "E" else (Moench.new() if wer == "M" else (Laeufer.new() if wer == "L" else (Wolf.new() if wer == "W" else (Traeger.new() if wer == "A" else (Puppe.new() if wer == "P" else (Taenzerin.new() if wer == "T" else (Entwurf.new() if wer == "U" else (Leser.new() if wer == "Q" else (Aschehund.new() if wer == "G" else (Harpunier.new() if wer == "J" else Taucher.new() if wer == "N" else Hoefling.new() if wer in ["I", "F"] else Samurai.new())))))))))))
		2: g = Waechter.new()
		3: g = Reiherin.new()
		4: g = Schatten.new()
		5: g = Glocke.new()
		6: g = Zwilling.new()
		7: g = Traeger.new(); (g as Traeger).meister = true
		8: g = Taenzerin.new(); (g as Taenzerin).meister = true
		9: g = Puppenspieler.new()
		10: g = Shogun.new()
		11: g = Maler.new()
		12: g = Leser.new(); (g as Leser).meister = true
		13: g = Archivar.new()
		14: g = Hoefling.new(); (g as Hoefling).meister = true
		15: g = Regent.new()
		16: g = Harpunier.new(); (g as Harpunier).meister = true
		17: g = Faehrmann.new()
		_: g = Samurai.new()
	if naechsterRang == 0 and wer in ["S", "B", "D"]: (g as Krieger).typ = "SBD".find(wer)
	if wer == "F" and naechsterRang == 0: (g as Hoefling).maske = ""
	elif argumente.has("maske") and g is Hoefling: (g as Hoefling).maske = argumente["maske"]
	if beiname.kommt and naechsterRang == 0 and wer == "": g.festWer = int(Beiname.rache["wer"])
	g.sp = self; g.rang = naechsterRang; naechsterRang = 0; var o := Vector3.ZERO
	for i in 24:
		var w := randf() * TAU; o = halte(Vector3(cos(w), 0, sin(w)) * randf_range(4.5, 8.6), .8); if o.distance_to(ninja.global_position) > 4.2 and o.distance_to(ninja.global_position) < 9.: break
	add_child(g); if koop.an: var mehr := 1.5 if g.rang > 0 or g.boss else 1.3; g.leben *= mehr; g.lebenMax *= mehr
	if g is Waechter or g is Reiherin: gegner.append(g); fassung = Fassung.art(g); fassung = fassung if Fassung.wann(self, fassung) else ""; if fassung != "": Fassung.neu(g, fassung)
	if g is Waechter or g is Reiherin: g.call("auftritt"); return
	if lauf.erschuettert and not g.boss: g.leben *= .62; g.innen = g.leben * .25; g.haltungT = 4.
	o = blutkunst.entsteige(o) if g.rang == 0 and not welle < 2 else o; g.global_position = o; g.yaw = Ninja.winkel(ninja.global_position - o); gegner.append(g); if lauf.benannt and g.rang == 0 and not g is Puppe: lauf.benannt = false; g.helm = true; g.benenne()
	beiname.spawne(g)
	blut.fleck(o, Vector2(1.7, 1.5), randi() % 4, randf() * TAU, .45, 0., false); blut.stoss(o + Vector3(0, .9, 0), Vector3.ZERO, 2.2, false, .5)

func _process(dt: float) -> void:
	if einfach and not pruefung and not Guete.von_hand(self): _guete_messen()
	Guete.takt(self)
	var echt := dt / maxf(Engine.time_scale, .001); zeit += dt; uhr += echt; angriffT -= dt
	if not pruefung or true:
		stopp -= echt; lahm -= echt; klang.titel = titelbild; klang.dumpf = 1. if lahm > .25 or vorbei else 0.; klang.boss = 0
		for g in gegner: if is_instance_valid(g) and g.boss and not vorbei: klang.boss = clampi(g.punkteMax + 1 - g.punkte, 1, 3); klang.bossart = "boss" if g is Waechter else (g as Reiherin).musik_
		Engine.time_scale = .02 if stopp > 0 else (lahmF if lahm > 0 else (move_toward(maxf(Engine.time_scale, .2), grundtempo(), echt * 5.) if lahm > -.25 else grundtempo()))
	for i in range(spaeter.size() - 1, -1, -1):
		if i >= spaeter.size(): continue
		spaeter[i][0] -= dt; if spaeter[i][0] <= 0: var x: Array = spaeter[i]; spaeter.remove_at(i); if x[2] == null or (x[2] as WeakRef).get_ref() != null: var war_ := koop.als(koop.b if x[3] and koop.an else ninja); (x[1] as Callable).call(); koop.als(war_)
	if lauf.geheim >= 0 and not vorbei: lauf.glitzert(dt)
	if lauf.ring != null and not vorbei: lauf.ring.takt(dt)
	if lauf.paar != null and not vorbei: lauf.paar.takt(dt)
	if lauf.jagd != null and not vorbei: lauf.jagd.takt(dt)
	if lauf.mitlauf != null and not vorbei: lauf.mitlauf.takt(dt)
	if kombo > 0 and not vorbei: komboT -= dt; if komboT <= 0: kombo = 0
	if vorbei: vorbeiT += echt
	elif frei_wellen and lauf.phase == Lauf.KAMPF and lauf.modus not in ["lehre", "ring", "erinnerung", "duo"]:
		if pause > 0 and gegner.is_empty() and zuSpawnen == 0:
			pause -= dt
			if pause <= 0 and (lauf.auftrag == null or not lauf.auftrag.allein()): lauf.naechste_welle()
		if zuSpawnen > 0:
			spawnT -= dt; if spawnT <= 0 and gegner.size() < 11: spawnT = .28; zuSpawnen -= 1; _spawne()
	if Input.is_action_just_pressed("daemon") and not vorbei and not titelbild and not _steht(): blutkunst.ruf()
	if Input.is_action_just_pressed("ruf") and not vorbei and not titelbild and not _steht(): begleiter.ruf()
	film.takt(); begleiter.takt(dt); raetsel.takt(dt); platz.takt(dt); umbau.takt(dt); schliff.takt(dt); meisterw.takt(dt); siegelpaar.takt(dt); konter.takt(dt); beiname.takt(dt); koop.takt(dt); zweit.takt(dt); wucht.takt(dt); glut.takt(dt); hof.takt(dt); meer.takt(dt); blutkunst.takt(dt); _wuerfe_lauf(dt); _ringe_lauf(dt); _muenzen_lauf(echt)
	for i in range(sicheln.size() - 1, -1, -1):
		var c := sicheln[i]; c["t"] += dt; var vor: Vector3 = c["o"]; c["o"] += (c["d"] as Vector3) * 13. * dt; welt.bahn(vor, c["o"], .9 * float(c["gr"]))
		for g: Samurai in gegner.duplicate(): if is_instance_valid(g) and not g in c["g"] and streift(vor + (c["d"] as Vector3) * .3, (c["o"] as Vector3) + (c["d"] as Vector3) * 1.1, g.global_position, 1.3 * float(c["gr"])): c["g"].append(g); (c["h"] as Hieb).blutig(); trifft(g, c["s"], c["d"]); if c.has("blut"): blutkunst.wirke(g)
		if c["t"] > float(c["lang"]): sicheln.remove_at(i)
	# Zeichen
	for m in zeichenpool:
		if is_instance_valid(m) and m.visible: var t: float = m.get_meta("t") + echt; var an: Variant = m.get_meta("an") if m.has_meta("an") else null; m.global_position = (an as Node3D).global_position + Vector3(0, m.get_meta("y"), 0) if is_instance_valid(an) else m.global_position; m.set_meta("t", t); var d: float = m.get_meta("d"); var s: float = m.get_meta("g") * (1. + 1.3 * exp(-t * 26.)); m.global_transform = Transform3D(kam.global_basis.scaled_local(Vector3(s, s, s)), m.global_position); m.set_instance_shader_parameter("weg", smoothstep(d * .55, d, t)); if t > d: m.visible = false
	for m in funken: if m.visible: var t: float = m.get_meta("t") + echt / .22; m.set_meta("t", t); var s: float = m.get_meta("g"); m.global_transform = Transform3D(kam.global_basis.scaled_local(Vector3(s, s, s)), m.global_position); m.set_instance_shader_parameter("t", .12 + .88 * t); if t >= 1.: m.visible = false
	for m in wellen_: if m.visible: var t: float = m.get_meta("t") + echt / float(m.get_meta("d")); m.set_meta("t", t); var gr: float = m.get_meta("g") * 2.; var kb: Basis = Basis(Vector3.RIGHT, -PI / 2.) if m.get_meta("b") else kam.global_basis; m.global_transform = Transform3D(kb.scaled_local(Vector3(gr, gr, gr)), m.global_position); m.set_instance_shader_parameter("t", t); if t >= 1.: m.visible = false
	# Kamera
	if stick and not pruefung and ruettel > ruettelAlt + .08: var kr := clampf(ruettel, 0., 1.) * float(Einst.w["wackeln"]) * .1; for pad in Input.get_connected_joypads(): Input.start_joy_vibration(pad, kr * .6, kr if ruettel > .6 else 0., .1 + .16 * kr)      # der Controller spuert jeden Einschlag
	ruettelAlt = ruettel; ruettel = maxf(0, ruettel - echt * 2.4); ruck = ruck.lerp(Vector3.ZERO, 1. - exp(-echt * 11.)); zoom = maxf(0., lerpf(zoom, 0., 1. - exp(-echt * (3.2 if lahm <= 0 else .9)))); umkehr -= echt; gefahr = maxf(0. if ninja.leben > 1 else .55, gefahr - echt * 1.3)
	var zi_ := koop.mitte(ninja.global_position + ninja.v * .16); var zwei_ := zi_; var mi := Vector3.ZERO; var n := 0; for g in gegner: if is_instance_valid(g) and g.global_position.distance_to(ninja.global_position) < 8. + 8. * weiter: mi += g.global_position - ninja.global_position; n += 1
	fernB = lerpf(fernB, clampf(absf(mi.z) + .5 * absf(mi.x) - 3.5, 0., 9.) * 1.1 * weiter, 1. - exp(-echt * 7.)); if n > 0: zi_ += (mi / n * (.34 + .18 * weiter)).limit_length(2.2 + 5. * weiter)      # im Duell beide im Bild halten
	if koop.an: zi_ = zwei_.lerp(zi_, .4); fernK = lerpf(fernK, koop.fern(), 1. - exp(-echt * 4.))
	else: fernK = 0.
	var laden := lauf.phase == Lauf.TORE and not lauf.orte.is_empty(); weitblick = lerpf(weitblick, .7 if laden else 1. if lauf.phase == Lauf.TORE else (.45 if lauf.phase == Lauf.ORT else 0.), 1. - exp(-echt * 2.6)); if lauf.phase == Lauf.TORE: zi_ = _torblick(zi_, laden)
	blickT -= echt; blick = move_toward(blick, 1. if blickT > 0. else 0., echt * 1.7); if blick > 0.: zi_ = zi_.lerp(blickO, blick * blick * (3. - 2. * blick))      # Auftritt und Szenen
	weiter = lerpf(weiter, 1. if gegner.any(func(x: Variant) -> bool: return is_instance_valid(x) and x.boss) else 0., 1. - exp(-echt * 1.5))
	kamZiel = kamZiel.lerp((Vector3(clampf(zi_.x, -6.8, 6.8), 0, clampf(zi_.z, -6. - 3. * blick, 7.)) if schauplatz != "werkstatt" else Vector3(clampf(zi_.x, -22.5, 22.5), 0, clampf(zi_.z, -6.2, 40.))), 1. - exp(-echt * (14. if ninja.zustand == Ninja.IAI else 5.))); var s2 := ruettel * ruettel * .055 * float(Einst.w["wackeln"]); var rt := zeit * 1. + Time.get_ticks_msec() * .001; var b := Basis(Vector3.RIGHT, deg_to_rad(-51)); var ver := b.x * sin(rt * 71.) * s2 + b.y * sin(rt * 83. + 1.) * s2
	var fn := koop.finaler(); var fz := fn.zustand == Ninja.FINAL and fn.t < float(fn.fin["ende"]) - .1; kamF = move_toward(kamF, kamSoll if fz else 0., echt * (4.6 if fz else 2.4) * maxf(kamSoll, .3)); var kf := kamF * kamF * (3. - 2. * kamF) if kamSoll > .5 else kamF
	var bs := blick * blick * (3. - 2. * blick); b = Basis(Vector3.UP, kamYaw * kf) * Basis(Vector3.RIGHT, deg_to_rad(lerpf(lerpf(-51., blickN, bs), -13., kf))); var mitte := kamZiel.lerp((kamMitte + Vector3(fn.global_position.x, 0, fn.global_position.z)) * .5, kf)
	kam.global_transform = Transform3D(b * Basis(Vector3.BACK, sin(rt * 57.) * s2 * .06), mitte + Vector3(0, lerpf(.75, 1.05 + .85 * weiter, kf), 0) + b.z * lerpf(lerpf(14.2 - zoom * 1.2 + 6.5 * weitblick + 2.6 * weiter + maxf(fernB, fernK), blickW, bs), 8.2 + 2.6 * weiter, kf) + ver + ruck * (1. - .6 * kf))
	_fahrt(echt); if titelbild: _titelkamera(echt)
	RenderingServer.global_shader_parameter_set("spielerort", ninja.global_position + Vector3(0, .95, 0))
	gemalt.takt(echt)
	for v: ShaderMaterial in verdeck: v.set_shader_parameter("spieler", ninja.global_position + Vector3(0, .95, 0))
	var hp := 1024. / 1080. * 2. * 14.2 * tan(deg_to_rad(13.5)); blatt.set_shader_parameter("schub", Vector2(kam.global_position.x, kam.global_position.z * sin(deg_to_rad(51))) / hp * Vector2(1, -1) * Vector2(1, -1) * 1.); if umkehr <= 0.: umkehrTon = Vector3.ONE
	blatt.set_shader_parameter("umkehr", 1. if umkehr > 0 and Einst.w["blitze"] else 0.); blatt.set_shader_parameter("umkehrTon", umkehrTon); blatt.set_shader_parameter("gefahr", gefahr); blatt.set_shader_parameter("fokus", clampf((zoom - .95) * 1.8, 0., 1.) if ninja.leben > 0 else 0.); blatt.set_shader_parameter("takt", float(int(zeit * 9.) % 7))
# Offene Tore: den ganzen Hof zeigen. Gibt es hier etwas zu kaufen oder zu nehmen, folgt das Bild dem Ninja und den Waren. Er selbst bleibt immer im Bild
func _torblick(z: Vector3, laden: bool) -> Vector3:
	var n := ninja.global_position; if not laden: return Vector3(z.x * .45, 0, maxf(z.z * .45 - 3.9, n.z - 4.))
	var m := Vector3.ZERO; for x in lauf.orte: m += x["o"]
	m /= lauf.orte.size(); var nah := 1. - smoothstep(3.5, 8., m.distance_to(n)); return n.lerp(m, .4 + .1 * nah) + Vector3(0, 0, -.9 if lauf.unten() else .3)
var fernK := 0.
# Tief stehende Kamera, die langsam um den Ninja pendelt, dahinter die rote Sonne
func _titelkamera(echt: float) -> void:
	titelK += echt; var K: PackedStringArray = str(argumente.get("tk", "1.75,-0.1,1.12,7.6,1.6")).split(","); var w := deg_to_rad(9. * sin(titelK * .11)) + float(K[4]) * 0.; var z := ninja.position + Vector3(float(K[1]) - float(K[0]), float(K[2]), 0); var b := Basis(Vector3.UP, w) * Basis(Vector3.RIGHT, deg_to_rad(float(K[4])))
	kam.global_transform = Transform3D(b, z + b.z * (float(K[3]) - .6 * smoothstep(0., 9., titelK))); var so := kam.unproject_position(ninja.position + Vector3(1.4, 2.3, -14)) / Vector2(get_window().get_visible_rect().size); blatt.set_shader_parameter("sonne", Vector3(so.x, so.y, .35 * smoothstep(0., 1.6, titelK)))
# Letzte Phase des Torwaechters: das Licht kippt in die Glut
func daemmerung() -> void:
	var F: Array = FARBEN[schauplatz]; var Z := [Vector3(.98, .74, .96), Vector3(.24, .12, .5), Vector3(.96, .5, .9), Vector3(1.2, .3, 1.3)] if schauplatz == "mond" else [Vector3(.96, .56, .42), Vector3(.3, .16, .38), Vector3(1., .34, .1), Vector3(1.6, .5, .03)]; var N_ := ["licht_ton", "schatten_ton", "laub_ton", "ader_ton"]
	create_tween().tween_method(func(u: float) -> void: for v: ShaderMaterial in verdeck: for i in 4: v.set_shader_parameter(N_[i], (F[i] as Vector3).lerp(Z[i], u)), 0., 1., 1.2)
