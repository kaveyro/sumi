class_name Atelier extends Node3D
# The Studio: die Halle, im Westen die Waffenkammer, im Osten die Halle der Meister, davor Veranda und Garten, ganz im Sueden der Rand des Blattes mit Sonne, Riesenpinsel, Teeplatz und Siegelschneider. Grundriss siehe werkzeug/arena.py werkstatt()
const FLAECHE: Array[Rect2] = [Rect2(-9.7, -9.2, 19.4, 19.8), Rect2(-27.2, -8.6, 15.4, 19.2), Rect2(11.8, -8.6, 15.4, 19.2), Rect2(-13., -1.7, 26., 3.4), Rect2(-27.9, 8., 55.8, 2.5), Rect2(-18.7, 10., 37.4, 16.3), Rect2(-3.9, 25., 7.8, 5.), Rect2(-15.5, 28.1, 31., 14.3)]      # jede Kante braucht etwas, das man sieht: Wand, Mauer, Zaun, Gelaender oder den Papierwulst
const WAFFEN_Z := -7.9; const PUPPEN := [Vector3(-16., 0, .6), Vector3(-19.8, 0, -1.2), Vector3(-23.6, 0, .6)]
# [Schluessel der Siege, Name, Leib, Kopf, Waffe, Groesse, Ort, Akzent, Glut, Haltung aus Posen]
const MEISTER := [
	["reiher", "The Heron", "samurai_reiher", "kopf_reiher", "nodachi", 1.15, Vector3(14.6, 0, -7.6), Vector3(.86, .5, .62), Vector3(1., .5, .6), "reiher"], ["tor", "The Gatekeeper", "samurai_waechter", "kopf_waechter", "naginata", 1.3, Vector3(17.6, 0, -7.6), Vector3(.93, .6, .16), Vector3(1., .5, .1), "wae"],
	["schatten", "The Shade", "samurai_schatten", "kopf_schatten", "kodachi", 1.05, Vector3(20.6, 0, -7.6), Vector3(.78, .3, .7), Vector3(1., .4, .85), "sam"], ["glocke", "The Drowned Bell", "samurai_glocke", "kopf_glocke", "glockenhammer", 1.3, Vector3(23.6, 0, -7.6), Vector3(.34, .66, .7), Vector3(.55, .88, 1.), "glocke"],
	["weiss", "The Pale Twin", "samurai_zwilling", "kopf_zwilling", "kodachi", 1.08, Vector3(26.6, 0, -6.6), Vector3(.8, .03, .05), Vector3(1., .16, .12), "sam"], ["spieler", "The Puppeteer", "samurai_spieler", "kopf_spieler", "kreuz", 1.15, Vector3(26.6, 0, -3.), Vector3(.92, .66, .26), Vector3(1., .8, .36), "sam"],
	["shogun", "The Shogun", "samurai_shogun", "kopf_shogun", "nodachi", 1.22, Vector3(26.6, 0, .6), Vector3(1., .62, .12), Vector3(1., .7, .2), "reiher"], ["maler", "The Painter", "samurai_maler", "kopf_maler", "malpinsel", 1.1, Vector3(26.6, 0, 4.2), Vector3(.72, .03, .04), Vector3(1., .12, .08), "sam"],
	["archivar", "The Archivist", "samurai_archivar", "kopf_archivar", "papiermesser", 1.16, Vector3(26.5, 0, 8.2), Vector3(.95, .5, .16), Vector3(1., .64, .16), "reiher"], ["regent", "The Faceless Regent", "samurai_regent", "kopf_regent", "zepter", 1.18, Vector3(22.4, 0, 9.2), Vector3(.56, .3, .86), Vector3(.6, .76, 1.1), "reiher"], ["faehrmann", "The Ferryman", "samurai_faehrmann", "kopf_faehrmann", "ruder", 1.2, Vector3(18.3, 0, 9.2), Vector3(.95, .62, .2), Vector3(1., .66, .2), "glocke"]]
# Wo die Begleiter wohnen, wenn niemand sie braucht
const GARTEN := {"wolf": Vector3(-12.6, 0, 23.), "schirm": Vector3(5.4, 0, 19.4), "moench": Vector3(-12.9, 0, 15.), "kind": Vector3(1.9, 0, 22.9), "puppe": Vector3(12.3, 0, 23.1), "schatten": Vector3(10.4, 0, 15.2)}
# Was sich mit Pigment aufbauen laesst: [Name, Preis, Satz, Zeichen, Tafel, Modell, Ort des Modells]
const AUSBAU := {
	"koto": ["The Koto", 45, "the themes of the masters you have beaten", 25, Vector3(-6., 0, 9.3), "st_koto", Vector3(-6., 0, 8.5)],
	"lichter": ["Paper Lanterns", 50, "a string of light around the whole garden", 47, Vector3(2.7, 0, 14.6), "st_lichter", Vector3(0, -.13, 0)],
	"teich": ["The Koi Pond", 40, "water, lilies, and somebody who lives there", 35, Vector3(-1.9, 0, 19.2), "st_teich", Vector3(-7., -.0, 19.)],
	"baum": ["The Cherry Tree", 60, "the stump has been waiting for it", 41, Vector3(8.5, 0, 22.4), "st_baum", Vector3(8.5, -.1, 20.4)],
	"banner": ["Court Banners", 30, "so the Empty Court looks less empty", 33, Vector3(12.7, 0, 18.4), "st_banner", Vector3(15.4, -.1, 16.4)]}
const LIEDER := {"boss": ["tor", "The Gatekeeper"], "reiher": ["reiher", "The Heron"], "glocke": ["glocke", "The Drowned Bell"], "zwilling": ["weiss", "The Pale Twin"], "spieler": ["spieler", "The Puppeteer"], "archivar": ["archivar", "The Archivist"], "regent": ["regent", "The Faceless Regent"], "faehrmann": ["faehrmann", "The Ferryman"], "shogun": ["shogun", "The Shogun"], "maler": ["maler", "The Painter"]}
const GEBIETE := {"west": ["The Armory", "Pick it up. The straw men do not mind."], "ost": ["The Hall of Masters", "Everyone you have beaten, standing still at last."], "garten": ["The Garden", "He painted it from memory. Most of it is right."], "rand": ["The Edge of the Page", "He stopped here. The sun was already dry."]}
# Neue Orte: [Name, Zeichen, Stelle]
const TEE := Vector3(-9.5, 0, 35.2); const SCHNEIDER := Vector3(10., 0, 40.1); const TAFELN := Vector3(7.4, 0, 14.9); const SONNE := Vector3(0, 0, 34.1); const GALERIE := Vector3(18.4, 0, 1.9); const QUELLE := Vector3(-9.2, 0, 38.1)
# Tageszeit: [Name, Licht, Schatten, Laub, Feuer]. Nach jedem Lauf rueckt sie weiter, wer die Sonne anfasst, dreht sie selbst
const LAUNEN := [["morning", Vector3(1.07, .99, .88), Vector3(.56, .46, .5), Vector3(1., .66, .36), Vector3(1., .55, .2)], ["noon", Vector3(1.1, 1.06, .98), Vector3(.5, .52, .6), Vector3(.74, .82, .4), Vector3(1., .6, .26)],
	["evening", Vector3(1.14, .74, .52), Vector3(.5, .24, .4), Vector3(1.05, .44, .22), Vector3(1., .46, .12)], ["night", Vector3(.56, .7, 1.04), Vector3(.13, .17, .42), Vector3(.5, .5, .86), Vector3(1., .6, .22)]]

# Was noch nicht gemalt ist, haengt hinter einem Seil und gehoert nicht zu den Flaechen
static var flaechen: Array[Rect2] = FLAECHE
static func messe() -> void:
	var w := Oeffnung.ist("west"); var o := Oeffnung.ist("ost"); var x0 := -27.9 if w else -9.5; var x1 := 27.9 if o else 9.5; var p0 := -13. if w else -9.3; var p1 := 13. if o else 9.3; flaechen = [FLAECHE[0]]; flaechen.append(Rect2(p0, -1.7, p1 - p0, 3.4)); flaechen.append(Rect2(x0, 8., x1 - x0, 2.5))
	if w: flaechen.append(FLAECHE[1])
	if o: flaechen.append(FLAECHE[2])
	if Oeffnung.ist("garten"): flaechen.append(FLAECHE[5])
	if Oeffnung.ist("rand"): flaechen.append(FLAECHE[6]); flaechen.append(FLAECHE[7])
static func zu(o: Vector3) -> bool: var g := gebiet(o); return g != "" and not Oeffnung.ist(g)
const SCHILD := {"west": Vector3(-9.5, 0, 0), "ost": Vector3(9.5, 0, 0), "garten": Vector3(0, 0, 10.5), "rand": Vector3(0, 0, 26.2)}
var seile := {}; var faellt := {}      # Bereich: Seilstuecke, und was gerade zu Boden geht
func _seil(k: String, a: Vector3, b: Vector3) -> void:
	var L := a.distance_to(b); var n := maxi(1, roundi(L / 2.6)); if not seile.has(k): seile[k] = []
	for i in n: var m := _netz("sperre", a.lerp(b, (i + .5) / n)); m.basis = Basis(Vector3.UP, atan2(-(b - a).z, (b - a).x)).scaled_local(Vector3(L / n / 2.6, 1., 1.)); m.set_instance_shader_parameter("da", 1.); m.set_instance_shader_parameter("akzent", ROT); (seile[k] as Array).append(m)
func _spanne() -> void:
	messe(); var da := func(k: String) -> bool: return not Oeffnung.ist(k) or k in Oeffnung.neu      # was neu ist, haengt noch einen Augenblick
	if da.call("west"): _seil("west", Vector3(-10.1, 0, 2.1), Vector3(-10.1, 0, -2.1)); _seil("west", Vector3(-10.1, 0, 10.8), Vector3(-10.1, 0, 7.9))
	if da.call("ost"): _seil("ost", Vector3(10.1, 0, 2.1), Vector3(10.1, 0, -2.1)); _seil("ost", Vector3(10.1, 0, 10.8), Vector3(10.1, 0, 7.9))
	if da.call("garten"): _seil("garten", Vector3(-18.9 if Oeffnung.ist("west") else -10.1, 0, 11.), Vector3(18.9 if Oeffnung.ist("ost") else 10.1, 0, 11.))
	if da.call("rand") and Oeffnung.ist("garten"): _seil("rand", Vector3(-4.3, 0, 26.7), Vector3(4.3, 0, 26.7))
	if Oeffnung.neu.is_empty(): return
	sp.nach(1.9, _zeige, self)
func _zeige() -> void:      # Seile fallen, und die Meldungen sagen, was dazugekommen ist
	for k in Oeffnung.neu:
		sp.anzeige.meldung(Oeffnung.ALLE[k][2], Oeffnung.ALLE[k][3], true)
		if seile.has(k): faellt[k] = 0.; var o: Vector3 = SCHILD[k]; sp.klang.spiel("bruch", o, -5., .8); sp.klang.spiel("gong", o, -7., 1.4)
	Oeffnung.neu.clear(); Werk.sichere()
func _falle(dt: float) -> void:
	for k: String in faellt.keys():
		var t: float = faellt[k] + dt; faellt[k] = t; var i := 0
		for m: MeshInstance3D in seile[k]: var u := clampf(t / .9 - .07 * i, 0., 1.); i += 1; m.position.y = -.5 * u * u; m.set_instance_shader_parameter("da", 1. - u)
		if t > 2.2:
			for m: MeshInstance3D in seile[k]: m.queue_free()
			seile.erase(k); faellt.erase(k)
# Der naechste begehbare Punkt: in irgendeiner der Flaechen, sonst auf ihrem Rand
static func halte(o: Vector3) -> Vector3:
	var best := o; var w := INF
	for r in flaechen:
		var q := Vector3(clampf(o.x, r.position.x, r.end.x), o.y, clampf(o.z, r.position.y, r.end.y)); var d := Vector2(q.x - o.x, q.z - o.z).length_squared(); if d <= 0.: return o
		if d < w: w = d; best = q
	return best
static func gebiet(o: Vector3) -> String: return "rand" if o.z > 28. else "garten" if o.z > 11.6 else "west" if o.x < -11.6 else "ost" if o.x > 11.6 else ""
static func besiegt(k: String) -> bool: return int(Stimmen.gewonnen.get(k, 0)) > 0 or Werk.taten.has(k)

var sp: Spiel; var puppen: Array[Strohmann] = []; var koi: Array[MeshInstance3D] = []; var war := ""; var gesehen := {}; var blueten: MultiMeshInstance3D; var gebaut := {}; var bewohner := {}; var statuen := 0; var rosa: ShaderMaterial; var nass: ShaderMaterial; var zeit := 0.
func _init(s: Spiel) -> void: sp = s
# ---- Das Gemalte am Boden
var bild: ShaderMaterial; var blatt: ShaderMaterial; var malt := 0.; var schirm: ShaderMaterial
func _malgrund(art: int, o: Vector3, g: Vector2) -> ShaderMaterial:
	var q := PlaneMesh.new(); q.size = g; var s := Bilder.stoff("bodenbild", -2, {"rausch": Bilder.hol("rausch"), "zeichen": Bilder.hol("zeichen"), "art": art, "mass": g}); q.material = s; var i := MeshInstance3D.new(); i.mesh = q; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i); i.global_position = o; return s
func zeichne() -> void:
	var f := 0; for i in MEISTER_BITS.size(): if besiegt(MEISTER_BITS[i]): f |= 1 << i
	bild.set_shader_parameter("fertig", f); bild.set_shader_parameter("eigen", Werk.siegel); blatt.set_shader_parameter("berge", clampi(2 + Stimmen.enden, 2, 6))
const MEISTER_BITS := ["reiher", "tor", "schatten", "glocke", "weiss", "spieler", "shogun", "maler", "archivar", "regent", "faehrmann"]
func stimmung() -> void:
	var A: Array = LAUNEN[Werk.laune]; var M: Array = sp.verdeck.duplicate(); if nass != null: M.append(nass)
	if tuch != null: frisch()
	for v: ShaderMaterial in M: if v != nass: v.set_shader_parameter("licht_ton", A[1]); v.set_shader_parameter("schatten_ton", A[2]); v.set_shader_parameter("feuer", A[4])
	sp.arenaM.material_override.set_shader_parameter("laub_ton", A[3]); sp.laubM.material_override.set_shader_parameter("laub_ton", A[3]); sp.blatt.set_shader_parameter("nacht", 1. if Werk.laune == 3 else 0.); sp.blatt.set_shader_parameter("dunstig", 0.)
func wende() -> bool:
	Werk.laune = (Werk.laune + 1) % LAUNEN.size(); Werk.sichere(); stimmung(); sp.ninja.gebaerde("wisch", SONNE + Vector3(0, 0, 3.)); sp.klang.spiel("gong", SONNE, -5., [1.2, 1.35, 1., .8][Werk.laune]); sp.druckwelle(SONNE, 5., Vector3(.9, .1, .08), .9, true); sp.lauf.neue_orte(); return false
func baue() -> void:
	bild = _malgrund(0, Vector3(0, .05, 0), Vector2(12., 12.5)); blatt = _malgrund(1, Vector3(0, -.035, 37.), Vector2(36., 17.)); zeichne()
	schirm = (sp.laubM.material_override as ShaderMaterial).duplicate(); var su := _netz("st_schirm", Vector3(-10.2, -.06, 33.2)); su.rotation.y = .2; su.material_override = schirm; sp.verdeck.append(schirm)
	stimmung(); schirm.set_shader_parameter("laub_ton", Vector3(1.02, .1, .09)); schirm.set_shader_parameter("wind", .002)      # nur ein Hauch, aber erst Wind faerbt
	var i := 0; for w: String in Werk.WAFFEN: _waffe(w, Vector3(Lauf.WAFFENPLATZ[i].x, 1.27, WAFFEN_Z)); i += 1
	_waffe("bogen", Vector3(Lauf.WAFFENPLATZ[i].x, 1.27, WAFFEN_Z))
	for o: Vector3 in PUPPEN: var p := Strohmann.new(); p.sp = sp; p.ort_ = o; add_child(p); p.global_position = o; p.yaw = PI; p.zustand = Samurai.NAH; puppen.append(p)
	_netz("st_bilder", Vector3(18.4, 0, -.01)).material_override = sp.arenaM.material_override
	for M: Array in MEISTER:
		if M[0] in ["archivar", "regent", "faehrmann"]: var so: Vector3 = M[6]; _netz("st_sockel", so).material_override = sp.arenaM.material_override; sp.kreise.append([so.x, so.z, 1.05])      # die spaeten stehen auf der Veranda, ihre Sockel sind nicht im Hallenmodell
		if besiegt(M[0]): _statue(M)
	_stationen(); for k: String in Fund.ALLE: if Fund.da(k): stelle_hin(k)
	_wandschirm(); _leben(); _spanne()
	for k: String in AUSBAU:
		if Werk.studio.has(k): _errichte(k)
		_plan(k)
	_netz("st_kasse", KASSENPLATZ).material_override = sp.arenaM.material_override; sp.kreise.append([KASSENPLATZ.x, KASSENPLATZ.z, .62])
	for k: String in GARTEN:
		if Begleiter.stufe(k) <= 0: continue
		var F: Array = Begleiter.WER[k][3]; var f := Statist.new(); f.sp = sp; add_child(f); f.richte(F[0], F[1], F[2]); f.global_position = GARTEN[k]; f.setze("akzent", F[3]); f.setze("glut", F[4]); f.scale = Vector3.ONE * .96 * float(F[5]); f.hoehe = 3.5 * float(F[5]); f.stimme = Begleiter.stimme_(k); bewohner[k] = f
# ---- Was an den Stationen steht und sich mit dem Spielstand aendert. Alles Feste steckt im Raum selbst (werkzeug/arena.py _stationen)
var entwurf := {}; var farben := {}; var tuch: ShaderMaterial; var marke: MeshInstance3D; var rahmen := {}; var dampf: MultiMeshInstance3D
# The Folding Screen: sechs Felder, auf jedem erscheint, wer in der Erinnerung gespielt wird
func _wandschirm() -> void:
	var o := Lauf.WANDSCHIRM + Vector3(0, 0, -1.5); _netz("er_schirm", o); for x in [-1.7, 0., 1.7]: sp.kreise.append([o.x + x, o.z, .55])
	var i := -1
	for k: String in Erinnerung.ALLE:
		i += 1; if not Erinnerung.gespielt.has(k): continue
		var s := Sprite3D.new(); var b: String = Erinnerung.ALLE[k][6]; s.texture = load("res://texturen/gesicht_%s.png" % b) if b != "katze" else Bilder.hol("zeichen"); add_child(s); s.pixel_size = .82 / maxf(s.texture.get_width(), s.texture.get_height()); s.shaded = false; s.double_sided = false
		if b == "katze": s.region_enabled = true; s.region_rect = Rect2(0, 5 * 256, 256, 256); s.pixel_size = .5 / 256.; s.material_override = null
		s.global_position = o + Vector3((i - 2.5) * .74, 1.0, .045); s.rotation.y = .3 * (1. if i % 2 == 0 else -1.); s.modulate = Color(1, 1, 1) if Erinnerung.gespielt.has(k) else Color(1, 1, 1, .25)
func _farbig(n: String, o: Vector3, dreh: float, f: Vector3) -> MeshInstance3D:      # alles mit Wind 1 im Modell nimmt die Farbe an
	var s := (sp.laubM.material_override as ShaderMaterial).duplicate() as ShaderMaterial; var m := _netz(n, o); m.rotation.y = dreh; m.material_override = s; sp.verdeck.append(s); farben[s] = f; return m
func _stationen() -> void:
	_farbig("st_eid", Vector3(6.4, 0, -8.2), 1.05, ROT); _farbig("st_trommel", Vector3(12.9, -.1, 20.9), 0., ROT); _farbig("st_bogen", Vector3(0, -.1, 29.4), 0., ROT); tuch = _farbig("st_schal", Vector3(8.9, 0, 2.9), 0., ROT).material_override; marke = _farbig("st_marke", Lauf.ZURUECK + Vector3(0, 0, -1.25), 0., ROT)
	var w := _netz("st_quelle", Vector3(-9.5, -.06, 40.4)); var s := (sp.arenaM.material_override as ShaderMaterial).duplicate() as ShaderMaterial; s.set_shader_parameter("licht_ton", Vector3(.7, 1.02, 1.)); s.set_shader_parameter("schatten_ton", Vector3(.3, .6, .66)); w.material_override = s; frisch()
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var q := QuadMesh.new(); q.size = Vector2.ONE; var d := StandardMaterial3D.new(); d.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; d.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; d.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; d.billboard_keep_scale = true; d.vertex_color_use_as_albedo = true
	var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, .9)); g.set_color(1, Color(1, 1, 1, 0)); var gt := GradientTexture2D.new(); gt.gradient = g; gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(.5, .5); gt.fill_to = Vector2(1., .5); gt.width = 64; gt.height = 64; d.albedo_texture = gt; q.material = d; mm.mesh = q; mm.instance_count = 12; dampf = MultiMeshInstance3D.new(); dampf.multimesh = mm; dampf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(dampf)
const ROT := Vector3(1.02, .1, .09)
func frisch() -> void:      # Schalfarbe, angefangener Lauf und gefundene Bilder
	farben[tuch] = Werk.SCHALE[Werk.schal][1]; marke.visible = Werk.angefangen.has("")
	for s: ShaderMaterial in farben: s.set_shader_parameter("laub_ton", farben[s]); s.set_shader_parameter("wind", .002)
	for i in Bildrolle.ALLE.size():
		if rahmen.has(i) or not Werk.bilder.has(Bildrolle.ALLE[i][0]): continue
		var q := PlaneMesh.new(); q.size = Vector2(.66, .371); var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.albedo_texture = Bildrolle.textur(i); s.albedo_color = Color(.92, .9, .87); q.material = s; var m := MeshInstance3D.new(); m.mesh = q; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); m.global_position = bildplatz(i); rahmen[i] = m
static func bildplatz(i: int) -> Vector3: return Vector3(18.4 - 4.32 + .72 * (i % 13), .716, -.01 - .38 + .76 * (i / 13))
# Die heisse Quelle: wer zuhoert, erfaehrt, was noch fehlt
func lausche() -> bool:
	var n := sp.ninja; n.gebaerde("schoepf", Vector3(-9.5, 0, 40.4)); sp.klang.spiel("laut_tropf", QUELLE, -4., .8); n.leben = n.maxLeben; var H := winke(); rat = (rat + 1) % H.size(); sp.anzeige.meldung("The Hot Spring", H[rat], true); return false
var rat := -1
static func winke() -> Array[String]:
	var H: Array[String] = []; var wo := {}; var nx := Oeffnung.naechste(); if nx != "": H.append("%s %s." % [Oeffnung.ALLE[nx][2], Oeffnung.wie(nx)])
	for B: Array in Bildrolle.ALLE: if not Werk.bilder.has(B[0]): wo[B[3]] = int(wo.get(B[3], 0)) + 1
	for M: Array in MEISTER: if not besiegt(M[0]): H.append("%s has not met you yet, or not for long enough." % M[1]); break
	for g: String in wo: H.append("%d picture%s still hidden in %s. Break things there." % [wo[g], " is" if wo[g] == 1 else "s are", g])
	for k: String in Fund.ALLE: if int(Fund.stand.get(k, 0)) == 1: H.append("%s is waiting for what you carry in your sleeve." % Stimmen.LEUTE[Fund.ALLE[k][1]][0]); break
	for k: String in Fund.ALLE: if not Fund.stand.has(k): H.append("%s misses something. It lies in %s." % [Stimmen.LEUTE[Fund.ALLE[k][1]][0], Fund.ORTE[Fund.ALLE[k][2]]]); break
	for w: String in Werk.WAFFEN:
		if not Werk.darf(w): H.append("The %s is not yours yet. The Arms Book knows the price." % Werk.WAFFEN[w]["name"]); break
	for w: String in Werk.WAFFEN:
		if Werk.darf(w) and not Werk.form_frei(w): H.append("The %s has a second stance. It wants to be earned." % Werk.WAFFEN[w]["name"]); break
	for k: String in AUSBAU: if not Werk.studio.has(k): H.append("%s would look good here. %d pigment." % [AUSBAU[k][0], AUSBAU[k][1]]); break
	for k: String in GARTEN: if Begleiter.stufe(k) <= 0: H.append("Somebody out there would walk with you, if you let them live."); break
	if H.is_empty(): H.append("Nothing is missing. The water is just warm.")
	return H
func _netz(n: String, o: Vector3) -> MeshInstance3D: var m := MeshInstance3D.new(); m.mesh = Modell.netz(n, Modell.lade(n)); m.material_override = Koerper.material(); add_child(m); m.global_position = o; return m
func _waffe(w: String, o: Vector3) -> void:
	var da := Werk.darf(w); var n: String = Waffenwahl._daten(w)["netz"]; var m := _netz(n, o); var a := m.mesh.get_aabb(); var g := clampf(1.9 / maxf(a.size.z, .1), 1., 1.7); m.basis = Basis(Vector3.UP, PI / 2.) * Basis(Vector3.BACK, PI / 2.) * Basis().scaled(Vector3.ONE * g); m.global_position = o - m.basis * (a.position + a.size * .5)
	m.set_instance_shader_parameter("da", 1.); if not da: m.set_instance_shader_parameter("tot", .8); m.set_instance_shader_parameter("akzent", Vector3.ONE * .3)
func _statue(M: Array) -> void:
	var f := Statist.new(); f.sp = sp; add_child(f); f.richte(M[2], M[3], M[4]); var S: Dictionary = {"reiher": Posen.reiher, "wae": Posen.wae, "sam": Posen.sam, "glocke": Posen.glocke}[M[9]]; var q: PackedFloat32Array = S["steht"] if M[9] == "wae" else S["ruhe2"] if M[9] == "sam" else S["ruhe"]
	f.set_process(false); f.scale = Vector3.ONE * float(M[5]); f.global_position = (M[6] as Vector3) + Vector3(0, .5, 0); f.rotation.y = Ninja.winkel(Vector3(19. - f.global_position.x, 0, 4.5 - f.global_position.z) if f.global_position.x > 25. and f.global_position.z < 6. else Vector3.BACK); f.stelle(q); f.setze("akzent", M[7]); f.setze("glut", M[8]); statuen += 1
func _errichte(k: String) -> void:
	var A: Array = AUSBAU[k]; gebaut[k] = _netz(A[5], A[6]); (gebaut[k] as MeshInstance3D).material_override = sp.arenaM.material_override
	if k == "teich": nass = (sp.arenaM.material_override as ShaderMaterial).duplicate(); nass.set_shader_parameter("licht_ton", Vector3(.62, .96, 1.02)); nass.set_shader_parameter("schatten_ton", Vector3(.16, .42, .56)); (gebaut[k] as MeshInstance3D).material_override = nass
	if k == "teich": for i in 5: var f := _netz("st_koi", Vector3.ZERO); f.scale = Vector3.ONE * (.95 + .14 * i); koi.append(f); var w0 := i * 1.26; var r0 := .5 + .09 * i; f.position = TEICH + Vector3(cos(w0) * 3.4 * r0, 0, sin(w0) * 2.5 * r0); var sw := _netz("st_koi_schwanz", Vector3.ZERO); sw.reparent(f, false); f.set_instance_shader_parameter("akzent", [Vector3(3.2, .95, .2), Vector3(3., .4, .25), Vector3(.12, .12, .16), Vector3(3.1, 1.8, .35), Vector3(3.3, .7, .15)][i]); sw.position = Vector3(0, 0, -.16); for x: Array in [["kurs", -w0 if i % 2 == 0 else PI - w0], ["tempo", .4], ["maul", 0.], ["schlag", i * 1.7]]: f.set_meta(x[0], x[1])
	if k == "baum":      # eigenes Laub in Rosa, das trotzdem durchscheint, wenn man darunter steht
		rosa = (sp.laubM.material_override as ShaderMaterial).duplicate(); rosa.set_shader_parameter("laub_ton", Vector3(1.12, .7, .8)); (gebaut[k] as MeshInstance3D).material_override = rosa; sp.verdeck.append(rosa)
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var q := QuadMesh.new(); q.size = Vector2(.1, .07); var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.albedo_color = Color(1., .86, .88); s.cull_mode = BaseMaterial3D.CULL_DISABLED; q.material = s; mm.mesh = q; mm.instance_count = 34
		blueten = MultiMeshInstance3D.new(); blueten.multimesh = mm; blueten.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(blueten)
	for i in Ausbau.stufe(k): _stufe(k, i + 1)
const KASSENPLATZ := Vector3(5.3, 0, -5.05)
# Wo der naechste Entwurf steht: erst der Ausbau selbst, dann seine zweite und dritte Stufe. Koto und Teich haben an ihrem Platz schon etwas zu tun
static func tafel(k: String) -> Vector3: return AUSBAU[k][4] if not Werk.studio.has(k) else ({"koto": Vector3(-4.1, 0, 8.25), "teich": Vector3(-1.9, 0, 21.5)}.get(k, AUSBAU[k][4]) as Vector3)
func _plan(k: String) -> void:
	if entwurf.has(k): (entwurf[k] as Node).queue_free(); entwurf.erase(k)
	if Werk.studio.has(k) and Ausbau.stufe(k) >= 2: return
	entwurf[k] = _netz("st_plan", tafel(k) + Vector3(0, 0, -.95)); (entwurf[k] as MeshInstance3D).material_override = sp.arenaM.material_override
func _stufe(k: String, i: int) -> void:
	var n := "st_%s_%d" % [k, i + 1]; gebaut[n] = _netz(n, AUSBAU[k][6]); (gebaut[n] as MeshInstance3D).material_override = sp.arenaM.material_override
	if k == "teich" and i == 2 and koi.size() > 4: koi[4].scale *= 1.25; koi[4].set_instance_shader_parameter("akzent", Vector3(4.2, 2.5, .3))
func erweitere(k: String) -> bool:
	if not Ausbau.kaufe_stufe(k): return false
	_stufe(k, Ausbau.stufe(k)); _plan(k); _feiere(k, "Painted further."); return false
func _feiere(k: String, was: String) -> void:
	var o: Vector3 = AUSBAU[k][6]; if k == "lichter": o = Vector3(0, 0, 16.)
	sp.klang.spiel("gong", o, -3., 1.1); sp.blut.stoss(o + Vector3(0, 1.2, 0), Vector3.ZERO, 4., false, .7); sp.druckwelle(Vector3(o.x, 0, o.z), 4., Spiel.JADE, .8, true); sp.anzeige.meldung(AUSBAU[k][0], was, true); sp.lauf.neue_orte()
func kaufe(k: String) -> bool:
	if Werk.studio.has(k): return false
	Werk.pigment -= int(AUSBAU[k][1]); Werk.studio[k] = true; Werk.sichere(); _errichte(k); _plan(k); _feiere(k, "Painted back in."); return false
# Die Lieder besiegter Meister, der Reihe nach, am Ende wieder Stille
func lied() -> bool:
	var L: Array = [""] + LIEDER.keys().filter(func(x: String) -> bool: return besiegt(LIEDER[x][0])); var i := (L.find(sp.klang.platte) + 1) % L.size(); sp.klang.platte = L[i]
	if L.size() == 1: sp.anzeige.meldung("The Koto", "It knows no songs yet. Beat a master, and it learns theirs.")
	else: sp.anzeige.meldung("The Koto", "Only the wind." if L[i] == "" else "The theme of %s." % LIEDER[L[i]][1])
	sp.ninja.gebaerde("koto", AUSBAU["koto"][6]); sp.lauf.neue_orte(); return false
# ---- Der Teich. Jeder Koi hat seinen eigenen Ort und Kurs und lenkt von da, wo er gerade ist. So springt keiner, auch wenn zweimal gefuettert wird
const WELLE := Vector3(.3, .62, .74); const TEICH := Vector3(-7., -.33, 19.); const FUTTER := Vector3(-4.9, -.27, 19.1); var brocken: Array[Dictionary] = []; static var _kugel: SphereMesh
# ---- Lost Things: was zurueckgebracht ist, steht auf einem Tischchen neben dem, dem es gehoert
var tischchen := {}
func stelle_hin(k: String, neu := false) -> void:
	if tischchen.has(k): return
	var F: Array = Fund.ALLE[k]; var o: Vector3 = F[4]; var t := _netz("fd_tisch", o); t.rotation.y = F[5]; var d := _netz(Fund.netz(k), o + Vector3(0, .345, 0)); d.rotation.y = F[5]; for m: MeshInstance3D in [t, d]: m.set_instance_shader_parameter("akzent", Fund.farbe(k)); m.set_instance_shader_parameter("glut", Vector3(1., .74, .3))
	tischchen[k] = d; sp.kreise.append([o.x, o.z, .42]); if neu: sp.druckwelle(o, 1.8, Spiel.GOLD, .8, true); sp.blut.stoss(o + Vector3(0, .6, 0), Vector3.ZERO, 1.6, false, .5); sp.klang.spiel("gong", o, -8., 1.5)
# ---- Kleines Leben: Spatzen im Garten, abends Gluehwuermchen
var spatzen: Voegel; var glueh: MultiMeshInstance3D
func _leben() -> void:
	spatzen = Voegel.new(sp, [Vector3(2.6, 0, 16.4), Vector3(3.2, 0, 16.9), Vector3(2.1, 0, 17.2), Vector3(-12.6, 0, 18.6), Vector3(-13.3, 0, 19.2), Vector3(-12.4, 0, 19.6), Vector3(4.6, 0, 24.4), Vector3(5.2, 0, 24.)] as Array[Vector3], true); add_child(spatzen)
	var q := QuadMesh.new(); q.size = Vector2(.3, .3); var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; s.vertex_color_use_as_albedo = true; s.albedo_texture = (((dampf.multimesh.mesh as QuadMesh).material) as StandardMaterial3D).albedo_texture; q.material = s
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = q; mm.instance_count = 36; glueh = MultiMeshInstance3D.new(); glueh.multimesh = mm; glueh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(glueh)
func _gluehe() -> void:
	glueh.visible = Werk.laune >= 2; if not glueh.visible: return
	for i in glueh.multimesh.instance_count:
		var a := i * 2.4; var o := Vector3(-16. + 32. * fposmod(i * .618, 1.) + sin(zeit * .31 + a) * 1.4, .7 + .5 * sin(zeit * .5 + a * 1.7), 12.6 + 13. * fposmod(i * .387, 1.) + cos(zeit * .27 + a * 1.3) * 1.3); var h := pow(maxf(0., sin(zeit * .9 + a * 3.1)), 2.); glueh.multimesh.set_instance_transform(i, Transform3D(Basis(), o)); glueh.multimesh.set_instance_color(i, Color(1., .92, .38, h))
func fuettere() -> bool:
	if sp.ninja.geste != "futter": sp.ninja.gebaerde("futter", TEICH)
	return false
# Eine Handvoll: fliegt aus der Hand in flachem Bogen aufs Wasser
func streue(hand: Vector3) -> void:
	if _kugel == null: _kugel = SphereMesh.new(); _kugel.radius = .05; _kugel.height = .08; _kugel.radial_segments = 8; _kugel.rings = 4; var st := StandardMaterial3D.new(); st.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; st.albedo_color = Color(.93, .62, .2); _kugel.material = st
	sp.klang.spiel("blink", hand, -16., 1.5)
	for i in 6:
		var w := randf() * TAU; var r := sqrt(randf()); var ziel := FUTTER + Vector3(cos(w) * 1.1 * r, 0, sin(w) * 1.3 * r); var T := randf_range(.5, .8); var v := (ziel - hand) / T; v.y = (ziel.y - hand.y) / T + 4.5 * T
		var m := MeshInstance3D.new(); m.mesh = _kugel; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); m.global_position = hand; brocken.append({"m": m, "v": v, "ziel": ziel, "T": T, "t": 0., "s": randf() * TAU})
func _teich(dt: float) -> void:
	for i in range(brocken.size() - 1, -1, -1):
		var b := brocken[i]; var m: MeshInstance3D = b["m"]; var vor: float = b["t"]; b["t"] = vor + dt; var t: float = b["t"]; var T: float = b["T"]
		if t < T: var v: Vector3 = b["v"]; v.y -= 9. * dt; b["v"] = v; m.global_position += v * dt; continue
		if vor < T: sp.druckwelle(b["ziel"], .2, WELLE, .45, true); if i % 3 == 0: sp.klang.spiel("platsch", b["ziel"], -20., 2.2)
		m.global_position = (b["ziel"] as Vector3) + Vector3(0, .015 * sin(zeit * 3. + float(b["s"])) - .3 * smoothstep(12., 15., t), 0)
		if t > 15.: m.queue_free(); brocken.remove_at(i)      # was keiner frisst, sinkt
	for i in koi.size():
		var f := koi[i]; var o := f.position; var kurs: float = f.get_meta("kurs"); var ab := Vector2((o.x - TEICH.x) / 3.4, (o.z - TEICH.z) / 2.5); var dreh := 1. if i % 2 == 0 else -1.; var wahl := -1; var nah := INF
		for k in brocken.size():
			var d := Vector2(o.x, o.z).distance_to(Vector2(brocken[k]["ziel"].x, brocken[k]["ziel"].z)); if d < nah and float(brocken[k]["t"]) > .25 and float(brocken[k]["t"]) < 12.: nah = d; wahl = k
		var w := ab.angle() + dreh * .6; var r := .5 + .09 * i; var ziel := Vector3(TEICH.x + cos(w) * 3.4 * r, 0, TEICH.z + sin(w) * 2.5 * r); if wahl >= 0: ziel = brocken[wahl]["ziel"]
		var weg := Vector2(ziel.x - o.x, ziel.z - o.z)
		for g in koi: if g != f: var q := Vector2(o.x - g.position.x, o.z - g.position.z); if q.length() < .5: weg += q.normalized() * (.5 - q.length()) * (1.2 if wahl < 0 else .5)
		var fehlt := angle_difference(kurs, atan2(weg.x, weg.y)); kurs += clampf(fehlt * 3., -1., 1.) * dt * (1.5 if wahl < 0 else 4.2); var soll := (.42 + .05 * i) if wahl < 0 else clampf(nah * 1.6, .35, 1.9) * (.25 + .75 * maxf(0., cos(fehlt)))
		var tempo: float = lerpf(f.get_meta("tempo"), soll, 1. - exp(-dt * 3.)); var maul := maxf(0., float(f.get_meta("maul")) - dt); var vorn := Vector3(sin(kurs), 0, cos(kurs)); o += vorn * tempo * dt
		if wahl >= 0 and float(brocken[wahl]["t"]) > float(brocken[wahl]["T"]) and Vector2(o.x + vorn.x * .3 - ziel.x, o.z + vorn.z * .3 - ziel.z).length() < .2:      # geschnappt
			(brocken[wahl]["m"] as Node).queue_free(); brocken.remove_at(wahl); maul = .35; gefressen += 1; sp.druckwelle(ziel, .3, WELLE, .5, true); sp.klang.spiel("platsch", ziel, -15., randf_range(1.5, 1.9))
		var schlag: float = float(f.get_meta("schlag")) + dt * (3. + tempo * 9.); var a := .22 + .22 * minf(tempo, 1.6)
		f.position = Vector3(o.x, TEICH.y + .05 * sin(maul / .35 * PI), o.z); f.rotation = Vector3(-.5 * sin(maul / .35 * PI), kurs + .09 * sin(schlag), 0); (f.get_child(0) as Node3D).rotation.y = a * 1.6 * sin(schlag - 1.1)
		for x: Array in [["kurs", kurs], ["tempo", tempo], ["maul", maul], ["schlag", schlag]]: f.set_meta(x[0], x[1])
var gefressen := 0
func orte(L: Lauf) -> void:
	frisch(); L.ort(GALERIE, 20, "The Picture Table", "%d of %d pictures found" % [Werk.bilder.size(), Bildrolle.ALLE.size()], "look", func() -> bool: sp.anzeige.chronik.auf(1); return false, 0, {"still": true}); L.ort(QUELLE, 35, "The Hot Spring", "the water knows what is still missing", "listen", lausche, 0, {"still": true})
	var of := Aushang.offen(); L.ort(TAFELN, 41, "The Wish Rack", "%d wish%s came true, take your reward" % [of, "" if of == 1 else "es"] if of > 0 else "three wishes hang here, each pays in pigment", "read", L._oeffne.bind("aushang", TAFELN), 0, {"still": true, "ton": Spiel.GOLD * 1.1 if of > 0 else Vector3.ONE})
	L.ort(TEE, 36, "The Red Umbrella", "tea for the road" if Werk.tee == "" else "%s is waiting for your next run" % Werk.TEE[Werk.tee][0], "sit down", L._oeffne.bind("tee", TEE), 0, {"still": true}); L.ort(SCHNEIDER, 28, "The Seal Cutter", "your mark under the great circle: %s" % str(Werk.SIEGEL[Werk.siegel]), "choose a stone", L._oeffne.bind("siegel", SCHNEIDER), 0, {"still": true})
	L.ort(SONNE, 46, "The Painted Sun", "it is %s" % LAUNEN[Werk.laune][0], "turn the day", wende, 0, {"still": true})
	for M: Array in MEISTER:
		var o: Vector3 = M[6]; var v := Vector3(-1.5, 0, 1.7) if M[0] == "weiss" else Vector3(-1.9, 0, -1.4) if M[0] == "maler" else Vector3(-.7, 0, 2.2) if M[0] == "glocke" else Vector3(0, 0, 2.3) if o.x < 25. and o.z < 6. else Vector3(-2.3, 0, 0)
		if besiegt(M[0]): var n := int(Stimmen.gewonnen.get(M[0], 0)); L.ort(o + v, 33, M[1], "beaten %s" % ("once" if n <= 1 else "twice" if n == 2 else "%d times" % n), "fight again", _nochmal.bind(M[1]), 0, {"still": true, "ton": Vector3.ONE * .8})
		else: L.ort(o + v, 30, "Empty Plinth", "somebody will stand here once you have beaten them", "wait", func() -> bool: sp.klang.spiel("leer", o, -6.); return false, 0, {"still": true, "ton": Vector3.ONE * .35})
	for k: String in AUSBAU:
		var A: Array = AUSBAU[k]
		if not Werk.studio.has(k): L.ort(A[4], A[3], A[0], A[2], "paint it back", kaufe.bind(k), int(A[1]), {"still": true, "pigment": true, "ton": Vector3.ONE * .45})
		elif k == "koto": L.ort(A[4], A[3], A[0], "silent" if sp.klang.platte == "" else "the theme of %s" % LIEDER[sp.klang.platte][1], "play", lied, 0, {"still": true, "ton": Spiel.JADE * 1.1 if sp.klang.platte != "" else Vector3.ONE * .95})
		elif k == "teich": L.ort(A[4], A[3], A[0], "they remember faces. You have none.", "feed them", fuettere, 0, {"still": true})
		if Werk.studio.has(k) and Ausbau.stufe(k) < 2: L.ort(tafel(k), A[3], A[0], Ausbau.STUDIO[k][Ausbau.stufe(k)][1], "paint more", erweitere.bind(k), Ausbau.stufenpreis(k), {"still": true, "pigment": true, "ton": Vector3.ONE * .45})
	for k: String in bewohner: var mit := Werk.begleiter == k; var p: Vector3 = (bewohner[k] as Statist).global_position; L.ort(p + Vector3(0, 0, 1.3), Begleiter.WER[k][2], Begleiter.WER[k][0], "walks with you" if mit else Begleiter.WER[k][1], "stay here" if mit else "come along", _geh_mit.bind(k), 0, {"still": true, "ton": Spiel.JADE * 1.1 if mit else Vector3.ONE * .8}); L.orte.back()["wer"] = k
func _geh_mit(k: String) -> bool:
	if Werk.begleiter == k: Werk.begleiter = ""; Werk.sichere()
	else: Begleiter.waehle(k); (bewohner[k] as Statist).sage((Begleiter.WER[k][5] as Array).pick_random())
	sp.klang.spiel("zieh", GARTEN[k], -6.); sp.lauf.neue_orte(); return false
func _nochmal(name_: String) -> bool:
	for i in Uebung.GEGNER.size(): if Uebung.GEGNER[i][0] == name_: Uebung.w["gegner"] = i
	Uebung.w["waffe"] = Werk.waffe; Uebung.w["form"] = Werk.form(Werk.waffe); Uebung.w["wund"] = 1; sp.beginne(true, 99, "ring"); return false
func _process(dt: float) -> void:
	if malt < 1.:      # der Kreis malt sich, sobald das Bild frei ist
		malt = minf(1., malt + dt / 2.4 * (0. if zeit < .35 else 1.)); bild.set_shader_parameter("malt", 1. - pow(1. - malt, 1.6) if malt < 1. else 1.)
	zeit += dt; var n := sp.ninja.global_position; var da := sp.lauf.phase == Lauf.ORT and sp.lauf.modus == "werk" and not sp.titelbild
	for p in puppen:      # nur wer in Reichweite steht, gilt als Gegner, damit das Studio sonst friedlich bleibt
		var nah := da and p.global_position.distance_to(n) < 6.5; if nah and not p in sp.gegner: sp.gegner.append(p)
		elif not nah and p in sp.gegner: sp.gegner.erase(p)
	var g := gebiet(n); if g != war:
		war = g; if da and g != "" and not gesehen.has(g): gesehen[g] = true; sp.anzeige.raum(0, GEBIETE[g][0], GEBIETE[g][1], Color(.5, .85, .7))
	_teich(dt); _gluehe(); if not faellt.is_empty(): _falle(dt)
	if is_instance_valid(sp.lauf.katze): for x in sp.lauf.orte: if x["titel"] == "The Cat": x["o"] = sp.lauf.katze.global_position; break
	if dampf != null:
		for i in dampf.multimesh.instance_count:
			var k := fposmod(zeit * .16 + i * .083, 1.); var w := i * 2.4; var gr := .7 + 1.5 * k; dampf.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * gr), Vector3(-9.5 + cos(w) * 1.1 + .5 * k + .15 * sin(zeit + i), .2 + 1.9 * k, 40.4 + sin(w) * .7))); dampf.multimesh.set_instance_color(i, Color(1, 1, 1, .3 * sin(k * PI)))
	if blueten != null:
		for i in blueten.multimesh.instance_count:
			var k := fposmod(zeit * (.09 + .002 * (i % 7)) + i * .137, 1.); var w := i * 2.4; var a := 1.2 + 2.6 * fposmod(i * .618, 1.); var o := Vector3(8.5 + cos(w) * a + 1.6 * k + .3 * sin(zeit * 1.3 + i), 3.6 * (1. - k) + .0, 20.4 + sin(w) * a * .8 + .25 * cos(zeit * 1.1 + i)); blueten.multimesh.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(zeit * 1.7 + i, i, zeit * 1.1 + i * 2.)), o))
func _exit_tree() -> void:
	if rosa != null: sp.verdeck.erase(rosa)
	sp.verdeck.erase(schirm); for s: ShaderMaterial in farben: sp.verdeck.erase(s)
	sp.klang.platte = ""; sp.gegner.assign(sp.gegner.filter(func(g: Variant) -> bool: return is_instance_valid(g) and not g in puppen))
