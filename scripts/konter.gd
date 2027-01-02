class_name Konter extends RefCounted
# Nach einer perfekten Parade entscheidet die naechste Taste: Hieb wirft ihn um, Dash traegt dich hinter ihn, Siegel nimmt ihm die Waffe.
# Danach braucht es einen Atemzug, bis die naechste Antwort geht. Meister fallen nicht um, sie verlieren Haltung
const FENSTER := .55; const RUHE := 2.2; const WEIT := 4.4; const LIEGT := 1.45
const NAMEN := {"hieb": "Overthrow", "sprung": "Behind You", "iai": "Empty Hands"}
var sp: Spiel; var g: Samurai; var seit := -9.; var bis := -9.; var art := ""; var klingen: Array[Dictionary] = []; var ruecken := 0.; var zahl := {"hieb": 0, "sprung": 0, "iai": 0}
func _init(s: Spiel) -> void: sp = s
func neu() -> void: raum(); bis = -9.; zahl = {"hieb": 0, "sprung": 0, "iai": 0}
func raum() -> void:
	g = null; seit = -9.; art = ""; ruecken = 0.; for x in klingen: if is_instance_valid(x["m"]): (x["m"] as Node).queue_free()
	klingen.clear()
func pariert(x: Samurai) -> void:
	if sp.uhr < bis or not is_instance_valid(x) or not x.lebt() or x is Strohmann: return
	if x.global_position.distance_to(sp.ninja.global_position) > WEIT: return
	g = x; seit = sp.uhr; art = ""; sp.funke(sp.ninja.global_transform * (sp.ninja.griff + sp.ninja.klinge * .9), .8, Spiel.JADE); sp.klang.spiel("blink", sp.ninja.global_position, -13., 1.9)
	if not sp.pruefung and int(sp.anzeige.kann.get("konter", 0)) < 2: sp.lahm = maxf(sp.lahm, .9); sp.lahmF = .22; seit += .5      # die ersten Male bleibt Zeit zum Lesen
func frei() -> bool: return is_instance_valid(g) and g.lebt() and sp.uhr - seit < FENSTER and not sp.vorbei and sp.ninja.zustand != Ninja.TOT
func _los(a: String) -> void: art = a; seit = -9.; bis = sp.uhr + RUHE; zahl[a] = int(zahl[a]) + 1; sp.anzeige.gelernt("konter"); sp.anzeige.technik(NAMEN[a]); Waffenprobe.zaehl(sp, "konter")

# ---- Hieb: der naechste Schlag wirft ihn um
func hieb(n: Ninja) -> void:
	if not frei(): return
	_los("hieb"); var d := _hin(n); if d != Vector3.ZERO: n.yaw = Ninja.winkel(d)
func _hin(n: Ninja) -> Vector3: var d := g.global_position - n.global_position; d.y = 0.; return d.normalized() if d.length() > .05 else Vector3.ZERO
func trifft(n: Ninja) -> void:
	if art != "hieb": return
	art = ""; if not is_instance_valid(g) or not g.lebt() or g.global_position.distance_to(n.global_position) > WEIT: return
	var d := _hin(n); if d == Vector3.ZERO: d = n.ziel
	sp.klang.spiel("wumm", g.global_position, 0., .8); sp.ruettel = minf(sp.ruettel + .35, .9); sp.druckwelle(g.global_position, 1.7, Spiel.JADE, .4, true); wirf_um(g, d)
func wirf_um(x: Samurai, d: Vector3) -> void:
	if x.zustand in [Samurai.PRALL, Samurai.OFFEN, Samurai.FINAL, Samurai.EIGEN]: return
	x.haltungT = 2.6; x.haltung -= 2. if not x.boss else 3.
	if x.haltung <= 0.: x.v = d * 6.; x.brich(); return
	if fest(x): x.ruckeln(d, 1.); return
	_bricht_ab(x); x.weh = 2; x.t = .4 - LIEGT; x.v = d * 7.5; x.liegt = LIEGT; x.liegt_ = false; x.liegS = 0. if absf(d.x) > absf(d.z) else (1. if randf() < .5 else -1.); x.yaw = Ninja.winkel(-d)
# Wer fliegt, gross ist oder gerade mitten in etwas Eigenem steckt, faellt nicht
func fest(x: Samurai) -> bool: return x.boss or sp.beiname.fest(x) or x.luft > 0. or x.direkt or x.dick > .6
func _bricht_ab(x: Samurai) -> void: x.marke = false; x.kette = []; x.kettenI = 0; x.eigen = false; x.direkt = false; x.start = x.p.duplicate(); x.start[Posen.DR] = 0.; x.zustand = Samurai.WEH; x.mische = 0.; x.serie = 0

# ---- Dash: durch ihn hindurch in seinen Ruecken. Liefert den Weg oder nichts
func dash(n: Ninja) -> Vector3:
	if not frei(): return Vector3.ZERO
	var z := sp.iai_ziel(n, g) - n.global_position; z.y = 0.; if z.length() < .6: return Vector3.ZERO
	_los("sprung"); ruecken = 1.5; var mitten := g.zustand not in [Samurai.PRALL, Samurai.OFFEN, Samurai.FINAL, Samurai.EIGEN]
	if fest(g): sp.schliff._wanke(g, 1.5)
	elif mitten: _bricht_ab(g); g.weh = 0; g.t = -.5; g.v = Vector3.ZERO
	sp.platz.riss(g, 1.5); return z
# Liegt er oder steht man hinter ihm, trifft es haerter
func faktor(x: Samurai) -> float:
	var f := 1.35 if x.liegt > 0. else 1.
	if ruecken > 0. and x == g: ruecken = 0.; f *= 1.8; sp.klang.spiel("stich", x.global_position, -3., 1.1)
	return f

# ---- Siegel: die Waffe fliegt ihm aus der Hand und bleibt im Boden stecken. Ohne sie greift er nicht an, er geht sie holen
func siegel(_n: Ninja) -> Samurai:
	if not frei(): return null
	_los("iai"); return g
func gesetzt(x: Samurai, d: Vector3) -> void:
	if art != "iai" or x != g: return
	art = ""; entwaffne(x, d)
static func haelt(x: Samurai) -> bool: return (x.get_script() == Samurai or x.get_script() == Krieger) and x.schwert.visible
func entwaffne(x: Samurai, d: Vector3) -> void:
	if not is_instance_valid(x) or not x.lebt(): return
	sp.klang.spiel("parade", x.global_position, -1., 1.3); if x is Krieger and (x as Krieger).schildDa: (x as Krieger)._schild_weg(d)
	if fest(x) or not haelt(x): x.haltung -= 3.; x.haltungT = 2.6; if x.haltung <= 0. and x.zustand not in [Samurai.PRALL, Samurai.OFFEN, Samurai.FINAL, Samurai.EIGEN]: x.brich()
	if fest(x) or not haelt(x): return
	if x.zustand not in [Samurai.PRALL, Samurai.OFFEN, Samurai.FINAL, Samurai.EIGEN]: _bricht_ab(x); x.weh = 1; x.t = -.3
	var m := MeshInstance3D.new(); m.mesh = x.schwert.mesh; m.material_override = Koerper.material(); sp.add_child(m); m.scale = Vector3.ONE * x.scale.x; x.schwert.visible = false; x.waffenlos = 6. if x.rang == 0 else 3.5
	var a := x.global_position + Vector3(0, 1.3, 0); var b := x.global_position; for i in 8: b = sp.halte(x.global_position + d.rotated(Vector3.UP, randf_range(-1.1, 1.1)) * randf_range(2.6, 3.6), .5); if Vector2(b.x - a.x, b.z - a.z).length() > 1.8: break
	b.y = 0.; klingen.append({"m": m, "g": x, "a": a, "b": b, "t": 0., "w": randf() * TAU}); sp.klang.spiel("hieb2", a, -4., 1.5)
func wo(x: Samurai) -> Vector3:
	for k in klingen: if k["g"] == x: return k["b"]
	return x.global_position
func nimmt_auf(x: Samurai) -> void:
	x.waffenlos = 0.; x.schwert.visible = true; x.warte = randf_range(.5, 1.); sp.klang.spiel("zieh", x.global_position, -8., .9)
	for k: Dictionary in klingen.duplicate(): if k["g"] == x: (k["m"] as Node).queue_free(); klingen.erase(k)
func takt(dt: float) -> void:
	ruecken -= dt
	for k in klingen:
		if float(k["t"]) > .6: continue
		k["t"] = float(k["t"]) + dt; var u := clampf(float(k["t"]) / .55, 0., 1.); var m: MeshInstance3D = k["m"]; var a: Vector3 = k["a"]; var b: Vector3 = k["b"]; var o := a.lerp(b, u) + Vector3(0, 2.4 * u * (1. - u) * 2. + .55 * u, 0)
		var steckt := Basis(Vector3.UP, float(k["w"])) * Basis(Vector3.RIGHT, PI + .28); m.transform = Transform3D((steckt * Basis(Vector3.RIGHT, (1. - u) * 11.)).scaled(Vector3.ONE * m.scale.x), o)
		if u >= 1.: k["t"] = 1.; sp.klang.spiel("stich", b, -5., .8); sp.blut.stoss(b + Vector3(0, .1, 0), Vector3.ZERO, .7, false, .2)
