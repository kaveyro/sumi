class_name Meisterwaffe extends RefCounted
# Was die sechs Endmeister hinterlassen: je Klinge eine dritte Fassung mit eigenem Modell und eigener Regel. Raenge, Umbauten und Schlaege der Grundwaffe gelten weiter.
# ALLE ueberschreibt wie Formen.HALTUNG die Werte aus Werk.WAFFEN. tat = Kennung in Werk.TATEN, die sie freigibt
const ALLE := {
	"katana": {"tat": "regent", "von": "The Faceless Regent", "haltung": "Court Manners", "satz": "Every deflection hangs a mask on the blade, up to three. The next blow wears them all and no guard stops it.", "netz": "mw_regent", "tempo": 1.04, "schaden": .88, "fenster": 1.05, "bruch": 1.2, "weite": 1.04},
	"nodachi": {"tat": "glocke", "von": "The Drowned Bell", "haltung": "The Sunken Bell", "satz": "A hammer that rings. Half a heartbeat after a blow lands, its toll hits everyone around you. The last blow tolls twice.", "netz": "mw_glocke", "folge": ["h1", "h2", "spalt3"], "dash": "spalt", "tempo": .68, "schaden": 1.62, "weite": 1.16, "wucht": 2.3, "bruch": 2.6, "fenster": .75},
	"kodachi": {"tat": "weiss", "von": "The Pale Twin", "haltung": "The Pale Pair", "satz": "Somebody cuts along. Every cut lands again a moment later, from the other side.", "netz": "mw_weiss", "tempo": 1.24, "schaden": .5, "weite": .92, "fenster": .85},
	"kusarigama": {"tat": "spieler", "von": "The Puppeteer", "haltung": "Borrowed Strings", "satz": "Every hit ties a string, up to five foes. What cuts one of them cuts them all. The last blow pulls the strings together.", "netz": "mw_spieler", "tempo": .96, "schaden": .74, "weite": 1.5},
	"faecher": {"tat": "archivar", "von": "The Archivist", "haltung": "The Last Chapter", "satz": "Burning pages. Every stroke sets fire, and the last one makes whoever burns go up like a library.", "netz": "mw_archivar", "folge": ["h1", "h2", "h1", "h3"], "tempo": 1.14, "schaden": .58, "weite": 1., "wucht": .8},
	"pinsel": {"tat": "faehrmann", "von": "The Ferryman", "haltung": "The Long Oar", "satz": "Your strokes are water. Each one shoves, and the last sends a wave that carries foes along until something stops them.", "netz": "mw_faehrmann", "folge": ["h1", "h2", "h3"], "tempo": .84, "schaden": .98, "weite": 1.34, "wucht": 2., "bruch": 1.6}}
const TOLL := .5; const SEILE := 5; const WEIT := 4.2; const WASSER := Vector3(.3, .75, .95); const BRONZE := Vector3(.5, .85, .72)
static func frei(w: String) -> bool: return Werk.darf(w) and Werk.taten.has(ALLE[w]["tat"])
static func von(tat: String) -> String:
	for w: String in ALLE: if ALLE[w]["tat"] == tat: return w
	return ""

var sp: Spiel; var masken := 0; var maskenM: Array[MeshInstance3D] = []; var fest := false; var seile: Array[Dictionary] = []; var wellen: Array[Dictionary] = []; var sd := 0.; var klang := false; var zahl := 0; var teilt := false; static var _fq: BoxMesh
func _init(s: Spiel) -> void: sp = s
func hat(w: String) -> bool: return sp.ninja.form == 2 and sp.ninja.waffe == w and not sp.blutkunst.form
func raum() -> void:
	masken = 0; fest = false; wellen.clear(); klang = false; for x in seile: (x["m"] as Node).queue_free()
	seile.clear(); for m in maskenM: m.queue_free()
	maskenM.clear()
func neu() -> void: raum(); zahl = 0

# ---- Hieb: vor() rechnet den Schlag aus, getroffen() kommt je Gegner, hieb() danach einmal
func vor(n: Ninja) -> float:
	fest = false; klang = false; if not hat("katana") or masken == 0: return 1.
	var f := 1. + .75 * masken; fest = true; zahl += 1; var o := n.global_position + Vector3(0, 1.1, 0); sp.klang.spiel("iai", o, -3., 1.15); sp.klang.spiel("splitter", o, -6., 1.2); sp.druckwelle(n.global_position + n.ziel, 1.4 + .5 * masken, Vector3(1., .74, .3), .4, true); masken = 0; _haenge(); return f
func bricht() -> bool: return fest
func getroffen(n: Ninja, g: Samurai, schaden: float, letzt: bool) -> void:
	if n.form != 2 or sp.blutkunst.form: return
	var o := g.global_position
	match n.waffe:
		"nodachi":
			if klang: return
			klang = true; for i in 2 if letzt else 1: sp.nach(TOLL + .42 * i, _laeute.bind(n, schaden * (.42 if i == 0 else .3)))
		"kodachi":
			sp.nach(.26, func() -> void: if is_instance_valid(g) and g.lebt(): _zwilling(n, g, schaden * .5), g)
		"kusarigama":
			_binde(g); _teile(g, schaden * .4)
		"faecher":
			var brannte := g.brand > 0.; sp.wucht.zuende(g, 3.2)
			if letzt and brannte: zahl += 1; g.brand = .01; sp.platz._stoss(g, schaden * .8 + 1., o - n.global_position, .6); sp.klang.spiel("wumm", o, -2., 1.25); sp.druckwelle(o + Vector3(0, 1., 0), 2.6, Vector3(1., .45, .1), .4); sp.ruettel = minf(sp.ruettel + .25, .9); for x in sp.platz.nahe(o, 2.9, g): sp.wucht.zuende(x, 3.2); sp.platz._stoss(x, schaden * .35, x.global_position - o, .8)
		"pinsel": if g.rang == 0 and g.luft <= 0.: g.v += (o - n.global_position).normalized() * 3.
func hieb(n: Ninja, schaden: float, letzt: bool) -> void:
	if not letzt or n.form != 2 or sp.blutkunst.form: return
	if n.waffe == "pinsel": zahl += 1; wellen.append({"o": n.global_position + n.ziel * 1.2, "d": n.ziel, "t": 0., "s": schaden * .6, "g": []}); sp.klang.spiel("platsch", n.global_position, 0., .7); sp.klang.spiel("wirbel", n.global_position, -7., .6)
	if n.waffe == "kusarigama" and seile.size() > 1: _ziehe()
func parade(n: Ninja, _g: Samurai) -> void:
	if hat("katana") and masken < 3: masken += 1; _haenge(); sp.klang.spiel("ting", n.global_position, -4., .8 + .2 * masken)
	if hat("nodachi"): _laeute(n, 1.1)

# ---- The Sunken Bell: der Schlag klingt nach
func _laeute(n: Ninja, schaden: float) -> void:
	if sp.vorbei or n.zustand == Ninja.TOT: return
	var o := n.global_position; zahl += 1; sp.klang.spiel("gong", o, -5., 1.25); sp.druckwelle(o + Vector3(0, 1.3, 0) + n.ziel * .9, .7, BRONZE, .25); sp.druckwelle(o, WEIT, BRONZE, .6, true); for g in sp.platz.nahe(o, WEIT): sp.schliff._wanke(g, .8); sp.platz._stoss(g, schaden, g.global_position - o, 1.)
# ---- The Pale Pair: jemand schneidet mit
func _zwilling(n: Ninja, g: Samurai, schaden: float) -> void:
	var d := n.global_position - g.global_position; d.y = 0.; d = d.normalized() if d.length() > .1 else Vector3.FORWARD; zahl += 1; var h := Hieb.neu(sp, n, Basis(Vector3.UP, Ninja.winkel(d)) * Basis(Vector3.BACK, deg_to_rad(randf_range(-35., 35.))), 1.1, -95, 95, 1.9, .55, .24); h.wer = null; h.global_position = g.global_position - d * 1.1 + Vector3(0, 1.1, 0); h.faerbe(Vector3(1., .95, .95))
	sp.klang.spiel("schnitt2", g.global_position, -7., 1.35); sp.platz._stoss(g, schaden, d, .3)
# ---- Borrowed Strings
func _binde(g: Samurai) -> void:
	for x in seile: if x["g"] == g: x["t"] = 8.; return
	if seile.size() >= SEILE: return
	if _fq == null: _fq = BoxMesh.new(); _fq.size = Vector3.ONE; var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.albedo_color = Color(1., .86, .5); _fq.material = s
	var m := MeshInstance3D.new(); m.mesh = _fq; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visible = false; sp.add_child(m); seile.append({"g": g, "t": 8., "m": m}); sp.klang.spiel("zieh", g.global_position, -12., 1.7)
func _teile(g: Samurai, schaden: float) -> void:
	if teilt: return
	teilt = true; for x: Dictionary in seile.duplicate(): if is_instance_valid(x["g"]) and x["g"] != g and (x["g"] as Samurai).lebt(): zahl += 1; var h: Samurai = x["g"]; sp.platz._stoss(h, schaden, h.global_position - g.global_position, .2)
	teilt = false
func _ziehe() -> void:
	var L: Array[Samurai] = []; for x in seile: if is_instance_valid(x["g"]) and (x["g"] as Samurai).lebt(): L.append(x["g"])
	if L.size() < 2: return
	var m := Vector3.ZERO; for g in L: m += g.global_position / L.size()
	zahl += 1; sp.klang.spiel("zieh", m, -3., .8); sp.druckwelle(m + Vector3(0, .8, 0), 2., Vector3(1., .8, .36), .35); for g in L:
		var d := m - g.global_position; d.y = 0.; if g.rang == 0 and g.luft <= 0.: g.v = d * 4.2
		sp.schliff._wanke(g, 1.)
# ---- Masken schweben hinter der Schulter
func _haenge() -> void:
	while maskenM.size() > masken: maskenM.pop_back().queue_free()
	while maskenM.size() < masken: var m := MeshInstance3D.new(); m.mesh = Hof.netz(Hof.ARTEN[maskenM.size()]); m.material_override = Koerper.material(); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sp.add_child(m); m.scale = Vector3.ONE * .9; maskenM.append(m)

func takt(dt: float) -> void:
	var n := sp.ninja; for i in maskenM.size(): var w := sp.zeit * 1.6 + i * TAU / 3.; maskenM[i].global_position = n.global_position + Vector3(cos(w) * .85, 1.75 + .08 * sin(sp.zeit * 3. + i), sin(w) * .85); maskenM[i].rotation.y = -w + PI * .5
	if not maskenM.is_empty() and not hat("katana"): masken = 0; _haenge()
	for i in range(seile.size() - 1, -1, -1):
		var x := seile[i]; x["t"] -= dt; if float(x["t"]) <= 0. or not is_instance_valid(x["g"]) or not (x["g"] as Samurai).lebt(): (x["m"] as Node).queue_free(); seile.remove_at(i)
	for i in seile.size():      # jeder haengt am naechsten in der Reihe
		var m: MeshInstance3D = seile[i]["m"]; m.visible = i > 0; if i == 0: continue
		var a := (seile[i - 1]["g"] as Samurai).global_position + Vector3(0, 1.2, 0); var e := (seile[i]["g"] as Samurai).global_position + Vector3(0, 1.2, 0); var l := a.distance_to(e); if l < .05: m.visible = false; continue
		m.global_transform = Transform3D(Basis.looking_at((e - a) / l, Vector3.UP if absf((e - a).normalized().y) < .95 else Vector3.RIGHT).scaled_local(Vector3(.028, .028, l)), (a + e) * .5)
	for i in range(wellen.size() - 1, -1, -1): if _rolle(wellen[i], dt): wellen.remove_at(i)
# ---- The Long Oar: die Welle nimmt jeden mit
func _rolle(x: Dictionary, dt: float) -> bool:
	x["t"] += dt; var d: Vector3 = x["d"]; var q := d.cross(Vector3.UP); x["o"] += d * 10.5 * dt; var o: Vector3 = x["o"]; x["f"] = float(x.get("f", 0.)) - dt
	if float(x["f"]) <= 0.: x["f"] = .045; sp.welt.faecher(o - d * 1.1, Ninja.winkel(d), -52., 52., 1.5, 1); for k: float in [-1.1, -.4, .4, 1.1]: sp.druckwelle(o + q * k - d * absf(k) * .35 + Vector3(0, .25, 0), .75, WASSER, .3, true)
	for g in sp.platz.nahe(o, 2.4):
		var r := g.global_position - o; r.y = 0.; if absf(r.dot(d)) > .95 or absf(r.dot(q)) > 1.7 or g.luft > 1.: continue
		if not (x["g"] as Array).has(g): (x["g"] as Array).append(g); sp.schliff._wanke(g, 1.); sp.platz._stoss(g, x["s"], d, .8)
		if g.lebt() and g.rang == 0: g.v = d * 10.
	return float(x["t"]) > .62
