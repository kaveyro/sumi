class_name Bogen extends RefCounted
# Die siebte Waffe: halten spannt, loslassen schiesst. Wer genau im Aufblitzen loslaesst, schiesst golden; wer in einen Schlag hineinschiesst, wehrt ihn ab.
# Zustaende und Bewegung stehen in ninja.gd (SPANN und HIEB), hier liegen Zug, Sehne, Pfeile und was sie treffen
const STUFEN := [.42, .85]; const BLITZ := .2; const KRAFT := [.62, 1.45, 3.1]; const TEMPO := [32., 40., 50.]; const WEIT := 15.; const SCHMAL := .5
var sp: Spiel; var zug := 0.; var zugT := 0.; var stufe := 0; var gold := false; var pfeile: Array[Dictionary] = []; var steck: Array[Dictionary] = []; var trifft_ := false; var spannTest := false
var sehne: Array[MeshInstance3D] = []; var pfeilM := MeshInstance3D.new(); var linie := MeshInstance3D.new(); var spann := 0.; static var _hand := {}
func _init(s: Spiel) -> void: sp = s
func hat(k: String) -> bool: return sp.hat(k) > 0
func spannt() -> bool: return not sp.vorbei and (spannTest or Input.is_action_pressed("hieb"))
func neu() -> void:
	for x in pfeile: _weg(x)
	for x in steck: _weg(x)
	pfeile.clear(); steck.clear(); zug = 0.; stufe = 0; gold = false
func _weg(x: Dictionary) -> void: (x["m"] as Node).queue_free(); (x["s"] as Node).queue_free()
# Wie lange er zieht, bis Stufe i erreicht ist
func grenze(i: int) -> float: return float(STUFEN[i]) * (.66 if hat("u_flink") else 1.) * (.72 if sp.ninja.form == 1 else 1.)
func gehtempo() -> float: return 1. if hat("u_flink") else (.9 if sp.ninja.form == 1 else .4)

# ---- Spannen und loslassen. Der Dash-Schuss wartet nicht
func greif(n: Ninja) -> void:
	n._merke(); n.zustand = Ninja.SPANN; n.t = 0.; zug = 0.; zugT = 0.; stufe = 0; gold = false; n.ausDash = false; sp.klang.spiel("zieh", n.global_position, -15., 1.5)
func ziehe(n: Ninja, e: Vector3, dt: float) -> void:
	n.v = n.v.lerp(e * Ninja.LAUF * gehtempo(), 1. - exp(-dt * 12.)); n.ziel = sp.zielrichtung(n, e, WEIT); n.yaw = lerp_angle(n.yaw, Ninja.winkel(n.ziel), 1. - exp(-dt * 24.)); zugT += dt; zug += dt * n.tempo
	for i in 2: if stufe == i and zug >= grenze(i):
		stufe = i + 1; var o := n.global_position + Vector3(0, 1.25, 0) + n.ziel * .8; sp.klang.spiel("ting" if i == 1 else "blink", o, -7. if i == 1 else -15., 1.5 if i == 1 else 1.1); if i == 1: sp.funke(o, 1.5, Spiel.GOLD); sp.anzeige.gelernt("bogen")
	n._puffer_ohne_hieb(e); if n.zustand != Ninja.SPANN: return
	if zug >= .1 and not spannt(): los(n, e)
func los(n: Ninja, e: Vector3) -> void:
	gold = stufe == 2 and zug - grenze(1) < BLITZ * n.tempo; var F := (n.W["folge"] as Array).size(); n.kombo = F if stufe == 2 else n.kombo % F + 1
	n._schlage("b_schuss", "", e, Ninja.SPANN)
# Faktor auf den Schaden des Schusses
func kraft(s: Dictionary, n: Ninja) -> float:
	match str(s["pfeil"]):
		"schuss": return float(KRAFT[stufe]) * (1.3 if gold else 1.) * (1.5 if stufe < 2 and n.schluss() else 1.)
	return 1.

# ---- Der Schuss selbst, gerufen aus spiel.ninja_trifft
func schuss(n: Ninja, s: Dictionary) -> void:
	var f := (1. + .3 * sp.hat("schaerfe")) * (1. + .4 * sp.hat("schal") if sp.kombo >= 6 else 1.) * (3. if n.geladen else 1.) * sp.macht(); var letzt := n.schluss() and not n.ausDash; if letzt: f *= 1. + .2 * sp.hat("wucht")
	var sd := float(s["schaden"]) * f; var art := str(s["pfeil"]); var d := n.ziel; var voll := art == "schuss" and stufe == 2; n.geladen = false; var o := n.global_position
	sp.klang.spiel("hieb1", o, -4. if voll else -9., 1.5 if voll else 1.9); sp.klang.spiel("stich", o, -9. if voll else -15., 1.3); sp.ruck -= d * (.5 if voll else .18)
	if voll: sp.ruettel = minf(sp.ruettel + .22, .8); sp.blut.stoss(o + Vector3(0, .12, 0), -d * 2., 1., false, .35); sp.druckwelle(o + Vector3(0, 1.1, 0) + d * .7, 1.1, Spiel.GOLD if gold else Umbau.STAHL, .25)
	match art:
		"schuss":
			var durch := 0 if n.form == 1 else (99 if voll else 1 if stufe == 1 or n.schluss() else 0); var w := [0.]; if n.form == 1: w = [-3.5, 3.5]
			elif voll and hat("u_gabel"): w = [0., -9., 9.]
			for i in w.size(): fliege(n, d.rotated(Vector3.UP, deg_to_rad(float(w[i]))), sd * (.6 if n.form == 0 and i > 0 else 1.), TEMPO[stufe], durch, letzt, voll)
		"dash": for i in 3: fliege(n, d.rotated(Vector3.UP, deg_to_rad((i - 1) * 9.)), sd * .5, TEMPO[1], 0, false, false)
		"faecher": for i in 5: fliege(n, d.rotated(Vector3.UP, deg_to_rad((i - 2) * 11.)), sd * .5, TEMPO[1], 1, false, false, {"banne": .8})
		"linie": fliege(n, d, sd, 62., 99, true, true, {"banne": 1.8, "welle": true})
		"regen": _regen(n, sd)
	if letzt and sp.hat("sichel") > 0: sp._sichel(o, d, 1.2 * sp.hat("sichel") * f)
	if sp.hat("p_takt") > 0 and sp.kombo >= 10 and not letzt: sp._sichel(o, d, .7 * f)
# Pfeil von der Koerpermitte aus: auch wer direkt vor ihm steht, wird getroffen
func fliege(n: Ninja, d: Vector3, schaden: float, v: float, durch: int, letzt: bool, voll: bool, mit := {}) -> void:
	var x := _pfeil(); var o := n.global_position * Vector3(1, 0, 1) + Vector3(0, 1.22, 0)
	x.merge({"o": o + d * .5, "vor": o - d * .2, "d": d.normalized(), "v": v, "t": 0., "sd": schaden, "durch": durch, "letzt": letzt, "voll": voll, "gold": gold and voll, "g": [], "nah": [], "weg": 0., "heim": false}); x.merge(mit, true); pfeile.append(x); _lege(x)
func _pfeil() -> Dictionary:
	var m := MeshInstance3D.new(); m.mesh = Modell.netz("pfeil", Modell.lade("pfeil")); m.material_override = Koerper.material(); sp.add_child(m); m.set_instance_shader_parameter("akzent", Werk.SCHALE[Werk.schal][1])
	var s := MeshInstance3D.new(); s.mesh = Samurai._kq; s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s.extra_cull_margin = 3.; sp.add_child(s); s.visible = Samurai._kq != null; return {"m": m, "s": s}
func _lege(x: Dictionary) -> void:
	var d: Vector3 = x["d"]; var o: Vector3 = x["o"]; var q := d.cross(Vector3.UP).normalized(); var gr := 1.5 if x["voll"] else 1.2; (x["m"] as Node3D).global_transform = Transform3D(Basis(q, d, q.cross(d)).scaled_local(Vector3.ONE * gr), o - d * .6 * gr)
	var y := d * minf(5.5 if x["voll"] else 2.8, .3 + float(x["weg"])); var st: MeshInstance3D = x["s"]; st.global_transform = Transform3D(Basis(q, y, q.cross(d)), o - y * .5); st.set_instance_shader_parameter("t", 1.); st.set_instance_shader_parameter("breite", .24 if x["voll"] else .13); st.set_instance_shader_parameter("ton", Spiel.GOLD if x["gold"] else Spiel.JADE if x["heim"] else Umbau.STAHL)
func takt(dt: float) -> void:
	for i in range(pfeile.size() - 1, -1, -1):
		if i >= pfeile.size(): continue      # ein Treffer kann den Raum beenden
		var x := pfeile[i]; var d: Vector3 = x["d"]; var vor: Vector3 = x["vor"]; var n := sp.ninja
		if x["heim"]: d = n.global_position + Vector3(0, 1.1, 0) - (x["o"] as Vector3); d.y = 0.; d = d.normalized() if d.length() > .05 else x["d"]; x["d"] = d
		var o: Vector3 = (x["o"] as Vector3) + d * float(x["v"]) * dt; x["o"] = o; x["vor"] = o; x["t"] += dt; x["weg"] += float(x["v"]) * dt; var fort := float(x["weg"]) > WEIT; var boden := fort
		sp.welt.bahn(vor, o, .35, 2 if x["voll"] else 1)
		var L := sp.gegner.filter(func(g: Variant) -> bool: return is_instance_valid(g) and (g as Samurai).lebt() and not g in (x["g"] as Array) and Spiel.streift(vor, o, (g as Samurai).global_position, SCHMAL + (g as Samurai).dick * .6) and ((g as Samurai).global_position - vor).dot(d) > -.35)
		L.sort_custom(func(a: Samurai, b: Samurai) -> bool: return (a.global_position - vor).dot(d) < (b.global_position - vor).dot(d))
		if x["voll"] and hat("u_pfeif") and not x["heim"]:
			for g in sp.platz.nahe(o, 2.6): if not g in (x["nah"] as Array) and not g in L: (x["nah"] as Array).append(g); _schreck(g, d)
		for g: Samurai in L:
			(x["g"] as Array).append(g); var weiter := treffe(g, x); if not weiter or (x["g"] as Array).size() > int(x["durch"]): fort = true; x["o"] = g.global_position * Vector3(1, 0, 1) + Vector3(0, 1.2, 0); boden = weiter and hat("u_heim"); if weiter and not boden and is_instance_valid(g) and g.lebt(): _haengt(g, x)
			if fort: break
		if pfeile.size() <= i or pfeile[i] != x: continue
		if x["heim"] and Vector2(o.x - n.global_position.x, o.z - n.global_position.z).length() < float(x["v"]) * dt + .5: _weg(x); pfeile.remove_at(i); sp.klang.spiel("einzug", o, -16., 1.6); continue
		if not fort and not x["heim"]:
			if sp.draussen(o, 1.): fort = true; boden = true
			for k: Array in sp.kreise: if Vector2(o.x - float(k[0]), o.z - float(k[1])).length() < float(k[2]) - .05: fort = true; boden = true; sp.klang.spiel("schritt2", o, -6., 1.6); break
		if fort: pfeile.remove_at(i); _stecke(x, boden)
		else: _lege(x)
	for i in range(steck.size() - 1, -1, -1):
		var x := steck[i]; x["t"] += dt; var bis := 9. if hat("u_heim") else 1.; (x["m"] as MeshInstance3D).set_instance_shader_parameter("da", 1. - smoothstep(bis, bis + .5, float(x["t"]))); if float(x["t"]) > bis + .5: _weg(x); steck.remove_at(i)
# Der Pfeil bleibt im Getroffenen stecken und geht mit ihm mit
func _haengt(g: Samurai, x: Dictionary) -> void:
	var d := ((x["d"] as Vector3) + Vector3(randf_range(-.15, .15), randf_range(-.3, .05), 0)).normalized(); var q := d.cross(Vector3.UP).normalized(); var m := (x["m"] as MeshInstance3D).duplicate() as MeshInstance3D; g.add_child(m); m.set_instance_shader_parameter("akzent", Werk.SCHALE[Werk.schal][1])
	m.global_transform = Transform3D(Basis(q, d, q.cross(d)).scaled_local(Vector3.ONE * 1.1), g.global_position * Vector3(1, 0, 1) + Vector3(randf_range(-.1, .1), randf_range(1., 1.4), 0) - d * .85); sp.nach(1.8, func() -> void: if is_instance_valid(m): m.queue_free())
# Der Pfeil bleibt schraeg im Boden stehen
func _stecke(x: Dictionary, boden: bool) -> void:
	if not boden and not hat("u_heim"): _weg(x); return
	var d: Vector3 = x["d"]; var o: Vector3 = x["o"]; var y := (d - Vector3(0, .9, 0)).normalized(); var q := y.cross(Vector3.UP).normalized(); (x["s"] as Node3D).visible = false; o = sp.halte(o, .2); (x["m"] as Node3D).global_transform = Transform3D(Basis(q, y, q.cross(y)).scaled_local(Vector3.ONE * 1.2), Vector3(o.x, .0, o.z) - y * 1.15); x["t"] = 0.; steck.append(x); sp.klang.spiel("schritt2", o, -11., 2.)
	while steck.size() > 8: _weg(steck.pop_front())
# Ein Treffer, so gerechnet wie ein Hieb in spiel.ninja_trifft. false = an der Deckung abgeprallt
func treffe(g: Samurai, x: Dictionary) -> bool:
	var n := sp.ninja; var d: Vector3 = x["d"]; var om := g.global_position - d * .4 + Vector3(0, 1.25, 0); var sd := float(x["sd"]); var letzt: bool = x["letzt"]
	if g.riss <= 0. and not sp.hof.bricht() and not x["voll"] and not x.has("banne") and g.deckt(g.global_position - d * 2.):
		sp.funke(om, 1.1); sp.klang.spiel("parade", om, -7., 1.3); sp.stopp = maxf(sp.stopp, .03); g.blockt(sd * float(n.W["bruch"]) / float(n.W["schaden"]), d, false); return false
	if x["voll"] and g.zustand in [Samurai.BLOCK, Samurai.NAH, Samurai.KREIS] and g.deckt(g.global_position - d * 2.): g.haltung -= 2.; g.haltungT = 2.2; sp.klang.spiel("bruch", om, -4., 1.3)
	trifft_ = true; var echt := g.innen * .5 if letzt else 0.; g.innen -= echt; var f := (1. + .6 * sp.hat("erster") if g.leben >= g.lebenMax else 1.) * sp.platz.hiebfaktor(g); var tot := false; var weit := g.global_position.distance_to(n.global_position); var wo := g.global_position
	sp.funke(om, 1.6 if x["voll"] else 1., Spiel.GOLD if x["gold"] else Umbau.STAHL); sp.klang.spiel("stich", om, 0. if x["voll"] else -4., .85 if x["voll"] else 1.2)
	g.treffer(sd * f + echt, d, d.cross(Vector3.UP), Basis(Vector3.UP, Ninja.winkel(d)) * Basis(Vector3.BACK, deg_to_rad(randf_range(-40., 40.))), [1.44, 1.16, 1.02, 1.28].pick_random(), float(n.W["wucht"]) * (1.7 if x["voll"] else .7) * (1. + .01 * Koennen.w(sp.lauf, "gewicht")))
	tot = not is_instance_valid(g) or not g.lebt(); trifft_ = false; sp.treffer_gezaehlt(1); if (x["g"] as Array).size() == 3: Waffenprobe.zaehl(sp, "gruppe")
	sp.stopp = maxf(sp.stopp, .1 if x["voll"] else .045); sp.ruettel = minf(sp.ruettel + (.3 if x["voll"] else .1) + (.15 if tot else 0.), .8); sp.ruck += d * (.35 if x["voll"] else .12); if tot: sp.klang.spiel("wumm", wo, -3.); sp.lahm = .14; sp.lahmF = .5
	if weit > 7.: Waffenprobe.zaehl(sp, "fern")
	if letzt and sp.hat("g_fuchs") > 0 and (x["g"] as Array).size() == 1: for i in 2: sp.nach(.17 + .13 * i, sp._nachhieb.bind(wo - d * 1.6, d, i, sd * .4))
	if letzt and sp.hat("m_klinge") > 0 and (x["g"] as Array).size() == 1: for i in 4: sp.nach(.09 + .075 * i, sp._nachhieb.bind(wo - d * 1.6, d, i, sd * .25))
	if x.has("welle"): sp.druckwelle(wo + Vector3(0, .1, 0), 2.4, Spiel.GOLD, .35, true)
	if tot: return true
	if sp.hat("doppel") > 0 and randf() < [0., .167, .333][sp.hat("doppel")]: sp.nach(.09, func() -> void: sp.trifft(g, sd * .6, d), g)
	if letzt and sp.hat("p_stahl") > 0 and g.siegel == 0: sp._siegle(g, 1, .55)
	sp.platz.hieb(n, g, letzt); if not is_instance_valid(g) or not g.lebt(): return true
	var nagel := 1.3 if x["voll"] and hat("u_nagel") else 0.
	if nagel > 0. and g.boss: g.haltung -= 1.5; g.haltungT = 2.2; if g.haltung <= 0. and g.zustand not in [Samurai.PRALL, Samurai.OFFEN, Samurai.FINAL]: g.brich()
	nagel = maxf(nagel, float(x.get("banne", 0.))); if nagel > 0. and not g.boss: g.banne(nagel); sp.druckwelle(wo + Vector3(0, .08, 0), 1., Spiel.JADE, .3, true)
	return true
# Whistling Arrow: wer ihn vorbeipfeifen hoert, verliert die Haltung
func _schreck(g: Samurai, d: Vector3) -> void:
	g.haltung -= 1.6; g.haltungT = 2.2; g.ruckeln(d, .6); sp.klang.spiel("laut_glas", g.global_position, -9., 2.); if g.haltung <= 0. and g.zustand not in [Samurai.PRALL, Samurai.OFFEN, Samurai.FINAL] and g.lebt(): g.brich()
# Pfeile von oben auf alle vor ihm, sonst auf den Platz vor ihm
func _regen(n: Ninja, sd: float) -> void:
	var o := n.global_position; var d := n.ziel; var Z := sp.platz.nahe(o, 9.).filter(func(g: Samurai) -> bool: var r := g.global_position - o; r.y = 0.; return r.length() < 1. or d.dot(r.normalized()) > .2)
	for i in 7:
		var wo: Vector3 = (Z[i % Z.size()] as Samurai).global_position + Vector3(randf_range(-.5, .5), 0, randf_range(-.5, .5)) if not Z.is_empty() else o + d * randf_range(3., 6.5) + d.cross(Vector3.UP) * randf_range(-2., 2.)
		sp.nach(.32 + .07 * i, _einschlag.bind(wo * Vector3(1, 0, 1), sd * .42))
func _einschlag(o: Vector3, sd: float) -> void:
	if sp.vorbei: return
	for g in sp.platz.nahe(o, 7.): if g.global_position.distance_to(o) < 1.7: o = g.global_position * Vector3(1, 0, 1); break      # er faellt dorthin, wo der Gegner inzwischen steht
	var x := _pfeil(); x.merge({"o": o + Vector3(0, .6, 0), "d": Vector3(.2, 0, -1.).normalized(), "voll": false}); _stecke(x, true); sp.druckwelle(o + Vector3(0, .08, 0), 1.3, Umbau.STAHL, .3, true); sp.klang.spiel("stich", o, -6., 1.3); sp.platz._strich(o + Vector3(.02, 0, .9), o, Umbau.STAHL, .3)
	for g in sp.platz.nahe(o, 1.3): g.riss = maxf(g.riss, .05); sp.trifft(g, sd / 1.6, g.global_position - sp.ninja.global_position, .6)
# Borrowed Arrows: nach einer Parade kommen die Pfeile aus dem Boden zurueck, durch alle, die dazwischen stehen
func parade() -> void:
	if not hat("u_heim"): return
	for x: Dictionary in steck:
		(x["s"] as Node3D).visible = true; (x["m"] as MeshInstance3D).set_instance_shader_parameter("da", 1.); var o := ((x["m"] as Node3D).global_position) * Vector3(1, 0, 1) + Vector3(0, 1.1, 0)
		x.merge({"o": o, "vor": o, "d": Vector3.FORWARD, "v": 30., "t": 0., "sd": 1.15 * sp.macht(), "durch": 99, "letzt": false, "voll": false, "gold": false, "g": [], "nah": [], "weg": -60., "heim": true}, true); pfeile.append(x)
	steck.clear()
# In den Schlag hineingeschossen. Nur wer wirklich gezogen hat, sonst waere Haemmern die beste Abwehr
func begegnet(n: Ninja, g: Samurai) -> bool:
	if n.waffe != "bogen" or n.zustand != Ninja.HIEB or not n.schlag.has("pfeil") or n.t > .19 * float(n.W["fenster"]) or zugT < .2 or g.gefaehrlich(): return false
	var d := g.global_position - n.global_position; d.y = 0.; return d.length() < .05 or Ninja.richt(n.yaw).dot(d.normalized()) > .1

# ---- Der Bogen in der Hand: links der Bogen, rechts die Sehne. Im Finisher haengt er auf dem Ruecken und die kurze Klinge arbeitet
func binde(n: Ninja) -> void:
	if not sehne.is_empty(): return
	for i in 2: var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(.011, 1., .011); b.material = Krieger.sehnenstoff(); m.mesh = b; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(m); sehne.append(m)
	pfeilM.mesh = Modell.netz("pfeil", Modell.lade("pfeil")); pfeilM.material_override = Koerper.material(); n.add_child(pfeilM); linie.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; linie.extra_cull_margin = 9.; linie.visible = false; sp.add_child(linie)
func klinge(n: Ninja) -> bool: return n.zustand == Ninja.IAI or (n.zustand == Ninja.FINAL and not n.fin.has("bogen"))
func halte(n: Ninja) -> void:
	var da := n.waffe == "bogen" and n.visible and n.kostuem.is_empty(); var ruecken := da and klinge(n); for m in sehne: m.visible = da and not ruecken
	pfeilM.visible = false; linie.visible = false; if not da: return
	n.links.visible = true; if ruecken: n.links.transform = n.D[Koerper.BRUST] * Transform3D(Basis(Vector3.BACK, .62) * Basis(Vector3.UP, PI), Vector3(.02, -.06, .2)); return
	var vor := Vector3(0, 0, -1); var l: Vector3 = n.D[Koerper.HANDL].origin; var r: Vector3 = n.D[Koerper.HANDR].origin; var zieh := n.zustand == Ninja.SPANN or (n.zustand == Ninja.FINAL and n.t < float(n.fin["schnitt"]) and l.distance_to(r) > .35) or (n.zustand == Ninja.HIEB and not n.getroffen and n.schlag.has("pfeil"))
	var wehr := n.zustand in [Ninja.WACHE, Ninja.PARADE, Ninja.WANK]; spann = move_toward(spann, 1. if zieh else 0., .2 if zieh else .4); var z := vor.lerp((l - r).normalized() if zieh else vor, spann).normalized(); var oben := Vector3(-1., .5, 0.) if wehr else Vector3(-.5, 1., .25).lerp(Vector3(.16, 1., 0), spann); var x := oben.cross(z).normalized(); n.links.transform = Transform3D(Basis(x, z.cross(x).normalized(), z), l)
	var legt := zieh and l.distance_to(r) > .2; var mitte := r if legt else n.links.transform * Vector3(0, .13, -.21)
	for i in 2: var e := n.links.transform * Vector3(0, .97 if i == 0 else -.71, -.21); var d := mitte - e; var q := d.cross(z); q = q.normalized() if q.length() > .01 else Vector3.RIGHT; sehne[i].transform = Transform3D(Basis(q, d, q.cross(d.normalized())), (e + mitte) * .5)
	if not legt: return
	pfeilM.visible = true; var px := z.cross(Vector3.UP).normalized(); pfeilM.transform = Transform3D(Basis(px, z, px.cross(z)), r - z * .03); pfeilM.set_instance_shader_parameter("akzent", Werk.SCHALE[Werk.schal][1]); pfeilM.set_instance_shader_parameter("blitz", 0.)
	if n.zustand != Ninja.SPANN or Samurai._kq == null: return
	# Ziellinie auf dem Boden: waechst mit dem Zug, wird golden, wenn er voll ist
	var u := clampf(zug / grenze(1), 0., 1.); var weit := 2. + 9. * u; var d_ := n.ziel; var q_ := d_.cross(Vector3.UP).normalized(); linie.mesh = Samurai._kq; linie.visible = true; linie.global_transform = Transform3D(Basis(q_, d_ * weit, Vector3.UP), n.global_position * Vector3(1, 0, 1) + Vector3(0, .12, 0) + d_ * (.9 + weit * .5)); linie.set_instance_shader_parameter("t", 1.); linie.set_instance_shader_parameter("breite", .045 if stufe < 2 else .1); linie.set_instance_shader_parameter("ton", Spiel.GOLD if stufe == 2 and zug - grenze(1) < BLITZ * n.tempo else Vector3(1., .95, .85) if stufe == 2 else Umbau.STAHL * (.4 + .6 * u))

# ---- Haltungen
static func haende(q: PackedFloat32Array, wehr: bool) -> void:
	var P := Posen; q[P.ZH] = 0.
	if wehr: q[P.LX] = -.06; q[P.LY] = .1; q[P.LZ] = .52; q[P.GW] = clampf(q[P.GW], -40., 40.)
	else: q[P.LX] = -.34; q[P.LY] = -.26; q[P.LZ] = .28
static func zughaltung(u: float) -> PackedFloat32Array: baue(); return Posen.misch(_hand["leer"], _hand["voll"], 1. - pow(1. - u, 2.2))
static func keys(n: String) -> Array: baue(); return _hand[n]
static func baue() -> void:
	if not _hand.is_empty(): return
	Posen.bereite(); var h := Posen.h; var a: PackedFloat32Array = h.call(Posen.bogen["pfeil"]["aus"], {"HY": -.2, "FLX": -.14, "FLZ": .4, "FRX": .18, "FRZ": -.38}); var leer: PackedFloat32Array = h.call(a, {"GW": -18, "GR": .62, "GH": .14}); var ab: PackedFloat32Array = h.call(a, {"GW": -106, "GR": .52, "GH": .12, "BW": -24}); var r: PackedFloat32Array = h.call(a, {"HY": -.17, "HW": -44, "GW": -70, "GR": .4, "GH": -.2, "LX": -.5, "LY": -.1, "LZ": .24})
	_hand["voll"] = a; _hand["leer"] = leer; _hand["b_schuss"] = [[.03, ab, .6], [.16, h.call(ab, {"GR": .54, "HN": -3}), 1.], [.44, r, 1.2]]
	var t := h.call(a, {"HY": -.38, "FLZ": .62, "FRZ": -.52, "HN": 12}) as PackedFloat32Array; _hand["b_dash"] = [[.06, t, .6], [.12, h.call(t, {"GW": -106, "GR": .52}), 1.6], [.3, h.call(t, {"GW": -110, "GR": .54}), .8], [.5, r, 1.]]
	var u: PackedFloat32Array = Posen.bogen["regen"]["aus"]; _hand["b_regen"] = [[.16, u, .7], [.22, h.call(u, {"GH": -.14, "GR": .44}), 1.6], [.6, h.call(u, {"GH": -.2, "GR": .4}), .8], [.9, r, 1.]]
	var f0 := h.call(a, {"HY": .04, "HN": -14, "FLY": .34, "FRY": .46, "FLZ": .24, "FRZ": .42}) as PackedFloat32Array; _hand["b_zurueck"] = [[.07, h.call(a, {"HY": -.58, "HN": 16}), .6], [.18, f0, .8], [.24, h.call(f0, {"GW": -106, "GR": .52}), 1.7], [.38, h.call(ab, {"HY": -.44, "FLZ": .55}), 1.], [.78, r, .9]]
	_hand["b_linie"] = [[.05, leer, .5], [.2, h.call(a, {"HY": -.34, "FLZ": .56, "FRZ": -.5}), .8], [.25, h.call(ab, {"HY": -.34, "FLZ": .56, "FRZ": -.5}), 1.8], [.55, h.call(ab, {"HY": -.3}), .9], [.82, r, 1.]]
# Schuss im Finisher: nur das Bild, den Rest macht der Ablauf
func finale(n: Ninja, g: Samurai, teil: String) -> void:
	var z: Vector3 = g.teil_ort(teil); var o := n.global_position + Vector3(0, 1.25, 0); var d := z - o; var x := _pfeil(); x.merge({"o": z, "d": Vector3(d.x, 0, d.z).normalized(), "voll": true, "gold": false, "heim": false, "weg": Vector2(d.x, d.z).length() - 1., "t": 0.}); _lege(x); (x["m"] as Node).queue_free(); var s: MeshInstance3D = x["s"]; sp.nach(.07, func() -> void: if is_instance_valid(s): s.queue_free())
	sp.blut.spritz(z, x["d"], 1.1); sp.blut.stoss(z, Vector3.UP, 1.6, true, .4); g.ruckeln(x["d"], .7); sp.klang.spiel("stich", o, 1., .9); sp.klang.spiel("hieb1", o, -4., 1.6); sp.stopp = maxf(sp.stopp, .05); sp.ruettel = minf(sp.ruettel + .25, .9)
