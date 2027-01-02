class_name Umbau extends RefCounted
# Umbauten: Der Tuschstein schleift die Waffe selbst um, fuenf Moeglichkeiten je Waffe, hoechstens zwei je Lauf.
# The Heron und The Shade geben den Anlass. Zahlen der Waffe aendert werte(), alles andere haengt an Schlag, Parade und Treffer
const SPRUECHE := ["Hold it still. I am a stone, after all.", "Steel remembers. Let us make it forget.", "Every edge was once a mistake.", "This will spark. Try to look brave.", "A new edge for an old hand."]
const STAHL := Vector3(.75, .9, 1.); const FLUG := .34
var sp: Spiel; var ruhe := 0.; var bereit := false; var zieht := false; var spiegel := 0.; var mahl := 0.; var klinge := {}; var amboss := 0.; var nah_ := false; var mond := 0.; var tanz := 0; var blaetter: Array[Dictionary] = []
func _init(s: Spiel) -> void: sp = s
func hat(k: String) -> bool: return sp.hat(k) > 0
func anzahl() -> int: return sp.lauf.gaben.keys().filter(func(k: String) -> bool: return Lauf.GABEN[k][0] == Lauf.UMBAU).size()
func fuer(w: String) -> Array: return Lauf.GABEN.keys().filter(func(k: String) -> bool: return Lauf.GABEN[k][0] == Lauf.UMBAU and Lauf.GABEN[k][5] == w and sp.hat(k) == 0)
func neu() -> void:
	sp.linien.neu(); sp.bogen.neu(); ruhe = 0.; bereit = false; zieht = false; spiegel = 0.; mahl = 0.; amboss = 0.; tanz = 0; weg(); for b in blaetter: (b["m"] as Node).queue_free()
	blaetter.clear()
func weg() -> void:
	if not klinge.is_empty(): (klinge["m"] as Node).queue_free(); klinge = {}; sp.ninja.schwert.visible = true
# Schlagwerte der umgebauten Waffe
func werte(w: String) -> Dictionary:
	var W: Dictionary = Werk.WAFFEN[w].duplicate(true); if sp == null or sp.lauf == null: return W
	if sp.ninja.form == 1: W.merge(Formen.HALTUNG[w], true)
	var F: Array = W["folge"]; if w == "katana" and hat("u_vier"): W["folge"] = F + [F[-1]]
	if w == "nodachi" and hat("u_halb"): W["tempo"] *= 1.42; W["weite"] *= .8; W["schaden"] *= .84
	if w == "kodachi" and hat("u_haspel"): W["folge"] = F.slice(0, 2) + F.slice(0, 2) + F.slice(0, 2) + F.slice(0, 2) + [F[-1]]
	if w == "kodachi" and hat("u_kreuz"): W["fenster"] = 1.15
	return W
func tempo(n: Ninja) -> float: return 1. + .05 * (n.kombo - 1) if hat("u_haspel") and n.zustand == Ninja.HIEB else (1.34 if nah_ and n.zustand == Ninja.HIEB else 1.)
func dreh() -> float: return TAU * 2. * (1. - mahl / .62) if mahl > 0. else 0.

func takt(dt: float) -> void:
	var n := sp.ninja; spiegel -= dt; mahl -= dt; amboss -= dt; if n.zustand != Ninja.HIEB: mahl = 0.
	ruhe = ruhe + dt if n.zustand in [Ninja.FREI, Ninja.WACHE, Ninja.PARADE] else 0.
	var da := hat("u_scheide") and ruhe > 1.; if da and not bereit and not sp.gegner.is_empty(): sp.klang.spiel("zieh", n.global_position, -10., 1.4); sp.druckwelle(n.global_position + Vector3(0, 1., 0), .9, STAHL, .3)
	bereit = da
	if not klinge.is_empty(): _fliege(dt)
	if n.waffe == "faecher" and n.zustand == Ninja.HIEB and n.t < .26: faechle(n)
	_blaetter(dt); sp.linien.takt(dt); Formen.takt(sp, n)
	if kreist():
		mond -= dt; if mond <= 0.:
			for g in sp.platz.nahe(n.global_position, 2.6): mond = .62; sp.platz._stoss(g, .5 * sp.macht(), g.global_position - n.global_position, .5); sp.klang.spiel("hieb2", n.global_position, -9., .8)
func kreist() -> bool: var n := sp.ninja; return hat("u_mond") and n.waffe == "kusarigama" and n.zustand in [Ninja.FREI, Ninja.WACHE] and sp.lauf.phase == Lauf.KAMPF and not sp.gegner.is_empty()

# ---- Beginn und Treffer eines Hiebs
func vor_hieb(n: Ninja, aus_dash: bool) -> void:
	zieht = bereit and not aus_dash; bereit = false
	if spiegel > 0. and not aus_dash: n.kombo = (n.W["folge"] as Array).size() - 1; spiegel = 0.
	if not klinge.is_empty(): _fange()
	nah_ = hat("u_ernte") and not sp.platz.nahe(n.global_position, 2.2).is_empty()
func staerke(aus_dash: bool) -> float:
	if tanz > 0: tanz -= 1; return 2.
	return 2. if zieht else (1.6 if aus_dash and hat("u_stoss") else 1.)
func hieb(n: Ninja, f: float, letzt: bool, schaden: float) -> void:
	var o := n.global_position
	if zieht: zieht = false; _linie(n, 5.2, schaden * f)
	elif n.ausDash and hat("u_stoss"): _linie(n, 4.8, schaden * f)
	if n.waffe == "pinsel": sp.linien.male(n, n.schlag, letzt, schaden * f)
	Formen.hieb(sp, n, f, letzt)
	if hat("u_wellen"): sp._sichel(o, n.ziel, .28 * f, .62, .3)
	if not letzt: return
	if hat("u_wurf"): _wirf(n, 1.3 * f)
	if n.waffe == "faecher":
		if n.form == 0: _wirf(n, .7 * f)
		if hat("u_boe"): boe(n)
	if hat("u_beben"):
		sp.druckwelle(o, 5.6, Vector3(1., .72, .35), .5, true); sp.klang.spiel("wumm", o, 1., .7); sp.ruettel = minf(sp.ruettel + .4, 1.)
		for g in sp.platz.nahe(o, 5.6): g.haltung -= 2.2; g.haltungT = 2.2; sp.platz._stoss(g, .8 * f, g.global_position - o, 1.2); if is_instance_valid(g) and g.lebt() and g.haltung <= 0. and g.zustand not in [Samurai.PRALL, Samurai.OFFEN]: g.brich()
	if hat("u_muehle"):
		mahl = .62; for i in 2: sp.nach(.3 + .28 * i, func() -> void: if not sp.vorbei and n.zustand == Ninja.HIEB: sp.rundhieb(n.global_position, 3.4, .75 * f))
# Windstoss nach vorn, der umwirft
func boe(n: Ninja) -> void:
	var o := n.global_position
	var d := n.ziel; sp.klang.spiel("wirbel", o, -2., .6); for i in 3: sp.blut.stoss(o + d * (1.2 + 1.3 * i) + Vector3(0, .8, 0), d * 7., 1.6, false, .5)
	sp.nach(.2, func() -> void:      # erst Hieb und Faecher, dann der Wind, sonst nimmt ihm der Treffer den Schwung
		for g in sp.platz.nahe(o, 5.4):
			var r := g.global_position - o; r.y = 0.; if r.length() > .1 and d.dot(r.normalized()) > .55 and not g.boss: g.haltung -= 1.; g.umgeworfen(r.normalized(), 15., 1., false))
# Gerader Schnitt weit nach vorn. Wen der Hieb selbst schon erreicht, trifft er nicht doppelt
func _linie(n: Ninja, weit: float, s: float) -> void:
	var o := n.global_position; var d := n.ziel; var h := Hieb.neu(sp, n, Basis(Vector3.UP, Ninja.winkel(d)), 1.05, 0, 0, 1, .45, .42, weit); h.wer = null; h.faerbe(STAHL); h.global_position = o + Vector3(0, 1.05, 0); sp.klang.spiel("iai", o, -4., 1.1)
	sp.welt.bahn(o, o + d * weit, .5, 2)
	for g in sp.platz.nahe(o, weit + .4):
		var r := g.global_position - o; r.y = 0.; var u := r.dot(d); if u > 0. and (r - d * u).length() < .95 and r.length() > float(n.schlag.get("radius", 2.3)) * sp.reichweite() + .35: h.blutig(); sp.trifft(g, s / 1.6, d, 1.2)
# Was jeder einzelne Treffer noch ausmacht
func faktor(n: Ninja, g: Samurai) -> float:
	if hat("u_ruecken"):
		var r := n.global_position - g.global_position; r.y = 0.
		if r.length() > .05 and Ninja.richt(g.yaw).dot(r.normalized()) < -.25: n.dashs = 0; sp.klang.spiel("stich", g.global_position, -5., 1.2); return 2.
	if n.waffe == "kusarigama":      # das Gewicht am Ende der Kette trifft am haertesten
		var l := n.global_position.distance_to(g.global_position); return (1.5 if nah_ else .85) if l < 2.2 else (1.3 if l > 2.9 else 1.) * Formen.faktor(n, g)
	return Formen.faktor(n, g)
# Die Kette zieht heran, wen sie trifft. Meister bleiben stehen
func _zieh(g: Samurai, letzt: bool) -> void:
	var n := sp.ninja; var r := n.global_position - g.global_position; r.y = 0.; var l := r.length()
	if hat("u_anker") and l > 2.9: g.haltung -= 1.5; g.haltungT = 2.4; if g.haltung <= 0. and g.zustand not in [Samurai.PRALL, Samurai.OFFEN]: g.brich()
	if not (letzt or hat("u_leine")) or (n.form == 1 and not hat("u_leine")) or g.boss or g.luft > 0. or l < 1.5: return
	g.v = r / l * (l - 1.25) * (6. if g.rang == 0 else 3.); sp.platz._strich(g.global_position + Vector3(0, 1., 0), n.global_position + Vector3(0, 1., 0), STAHL, .3); sp.klang.spiel("laut_glas", g.global_position, -8., 1.6)
	if hat("u_haken"): sp.platz.riss(g, 4.)
func getroffen(g: Samurai, letzt: bool) -> void:
	if sp.ninja.waffe == "kusarigama" and is_instance_valid(g) and g.lebt(): _zieh(g, letzt)
	if not (letzt and hat("u_schere")) or not is_instance_valid(g) or not g.lebt() or g.zustand in [Samurai.PRALL, Samurai.OFFEN]: return
	if g.rang > 0: g.haltung -= 2.
	elif g.leben < g.lebenMax * .5: g.haltung = 0.
	if g.haltung <= 0.: g.brich()

# ---- Abwehr
# In den Schlag hineinschlagen wehrt ihn ab, als haette man die Klinge gehoben
func begegnet(n: Ninja, g: Samurai) -> bool:
	if sp.bogen.begegnet(n, g): return true
	if not hat("u_stahl") or n.zustand != Ninja.HIEB or g.gefaehrlich() or n.t > .13: return false
	var d := g.global_position - n.global_position; d.y = 0.; return d.length() < .05 or Ninja.richt(n.yaw).dot(d.normalized()) > .2
# Wer mit der Nodachi ausholt, steht: der Schlag kostet nur inneren Schaden
func steht(n: Ninja, schaden: int) -> bool:
	if not hat("u_fels") or n.zustand != Ninja.HIEB or n.innen + 1.6 * schaden >= n.leben: return false
	n.innen += 1.6 * schaden; n.innenT = 1.8; n.unverwundbar = .35; n.zitter = .12; sp.funke(n.global_position + Vector3(0, 1.2, 0), 1.3); sp.klang.spiel("parade", n.global_position, -7., .6); sp.ruettel = minf(sp.ruettel + .3, .8); return true
func parade(n: Ninja, g: Samurai) -> void:
	sp.linien.punkt(); sp.bogen.parade(); if hat("u_tanz"): _tanze(n)
	if hat("u_spiegel"): spiegel = 1.6
	if hat("u_kreuz"): for i in 2: sp.nach(.07 + .1 * i, func() -> void:
		if not is_instance_valid(g) or not g.lebt() or sp.vorbei or g.global_position.distance_to(n.global_position) > 4.: return
		var d := sp.platz._hin(n.global_position, g.global_position); var h := Hieb.neu(sp, n, Basis(Vector3.UP, Ninja.winkel(d)) * Basis(Vector3.BACK, deg_to_rad(48. if i == 0 else 132.)), 1.1, -75, 75, 2.3, .5, .24); h.blutig(); sp.klang.spiel("hieb%d" % i, n.global_position, -5., 1.4); sp.platz._stoss(g, 1.1 * sp.macht(), d, .4), g)

# ---- Geworfene Nodachi: hinaus, wenden, zurueck in die Hand
func _wirf(n: Ninja, s: float) -> void:
	weg(); var m := MeshInstance3D.new(); m.mesh = n.schwert.mesh; m.material_override = Koerper.material(); sp.add_child(m); m.set_instance_shader_parameter("akzent", Werk.SCHALE[Werk.schal][1]); if n.waffe == "faecher": n.schwert.visible = false
	klinge = {"m": m, "o": n.global_position, "d": n.ziel, "t": 0., "s": s, "g": [], "hin": true, "k": 0.}; sp.klang.spiel("wirbel", n.global_position, -1., .7)
func _fange() -> void: sp.klang.spiel("zieh", sp.ninja.global_position, -7., .8); weg()
func _fliege(dt: float) -> void:
	var x := klinge; var n := sp.ninja; x["t"] += dt; x["k"] -= dt; var o: Vector3 = x["o"]; var vor := o
	if x["hin"]:
		o += (x["d"] as Vector3) * 21. * (1. - .55 * float(x["t"]) / FLUG) * dt; if float(x["t"]) > FLUG or o.length() > Spiel.RAND: x["hin"] = false; if n.waffe != "faecher" or hat("u_kehr"): x["g"] = []
	else:
		var z := n.global_position - o; z.y = 0.; if z.length() < .9 or float(x["t"]) > 2.: _fange(); return
		o += z.normalized() * minf(z.length(), 20. * dt)
	x["o"] = o; var m: MeshInstance3D = x["m"]; m.global_transform = Transform3D(Basis(Vector3.UP, float(x["t"]) * -26.) * Basis(Vector3.RIGHT, PI * .5).scaled_local(Vector3.ONE * 1.35), o + Vector3(0, 1., 0)) if n.waffe != "faecher" else Transform3D((Basis(Vector3.UP, float(x["t"]) * -30.) * Basis(Vector3.BACK, PI * .5)).scaled_local(Vector3.ONE * 1.15), o + Vector3(0, 1., 0))
	if float(x["k"]) <= 0.: x["k"] = .07; var h := Hieb.neu(sp, n, Basis(Vector3.UP, randf() * TAU), 1., -150, 150, 1.5, .5, .2); h.wer = null; h.global_position = o + Vector3(0, 1, 0)
	sp.welt.bahn(vor, o, .9)
	for g: Samurai in sp.gegner.duplicate(): if is_instance_valid(g) and g.lebt() and not g in (x["g"] as Array) and Spiel.streift(vor, o, g.global_position, 1.25): (x["g"] as Array).append(g); sp.trifft(g, float(x["s"]) / 1.6 * (1.6 if not x["hin"] and hat("u_kehr") else 1.), o - vor, 1.)

# ---- Kriegsfaecher: der Hieb selbst weht zurueck, was fliegt
func faechle(n: Ninja) -> void:
	var o := n.global_position; var w := 3.1 * sp.reichweite()
	for g: Samurai in sp.gegner:
		if not is_instance_valid(g) or not g is Krieger: continue
		var K := g as Krieger; for x in K.geschosse.duplicate():
			if x["zurueck"]: continue
			var r: Vector3 = (x["o"] as Vector3) - o; r.y = 0.; if r.length() > w or (r.length() > .6 and n.ziel.dot(r.normalized()) < -.1): continue
			x["zurueck"] = true; x["t"] = 0.; x["v"] = 27.; var wo: Vector3 = x["o"]; sp.funke(wo, 1.5, STAHL); sp.klang.spiel("parade", wo, -3., 1.5); sp.stopp = maxf(sp.stopp, .03); sp.ninja.tinte = minf(sp.ninja.tinte + .25, sp.ninja.maxTinte); Waffenprobe.zaehl(sp, "pfeile"); sp.anzeige.gelernt("pfeil")
			if hat("u_tanz"): _tanze(n)
			if hat("u_spiegelf"): for i in 2: var d := n.ziel.rotated(Vector3.UP, .42 if i == 0 else -.42); var ab := o + Vector3(0, wo.y, 0) + d * .6; sp.platz._strich(ab, ab + d * 7., STAHL, .3); for h in sp.platz.nahe(o, 7.5): var z := h.global_position - o; z.y = 0.; var u := z.dot(d); if h != g and u > 0. and u < 7.5 and (z - d * u).length() < 1.1: sp.trifft(h, 1.5 * sp.macht(), d, .8)
func _tanze(n: Ninja) -> void:
	if tanz == 0: sp.druckwelle(n.global_position + Vector3(0, 1., 0), 1., STAHL, .3); sp.klang.spiel("zieh", n.global_position, -9., 1.7)
	tanz = 3
# Falling Leaf: wo der Dash beginnt, dreht sich ein Faecher weiter
func lege_blatt(n: Ninja) -> void:
	if not hat("u_blatt") or blaetter.size() > 2: return
	var m := MeshInstance3D.new(); m.mesh = Modell.netz("faecher", Modell.lade("faecher")); m.material_override = Koerper.material(); sp.add_child(m); m.set_instance_shader_parameter("akzent", Werk.SCHALE[Werk.schal][1]); blaetter.append({"m": m, "o": n.global_position, "t": 0., "k": 0.})
func _blaetter(dt: float) -> void:
	for i in range(blaetter.size() - 1, -1, -1):
		var b := blaetter[i]; b["t"] += dt; b["k"] -= dt; var o: Vector3 = b["o"]; var u := float(b["t"]) / 1.5
		if u >= 1.: (b["m"] as Node).queue_free(); blaetter.remove_at(i); continue
		(b["m"] as Node3D).global_transform = Transform3D((Basis(Vector3.UP, float(b["t"]) * 24.) * Basis(Vector3.BACK, PI * .5)).scaled_local(Vector3.ONE * 1.2 * (1. - u ** 6)), o + Vector3(0, .9 - .5 * u, 0))
		if float(b["k"]) <= 0.: b["k"] = .32; for g in sp.platz.nahe(o, 1.9): sp.platz._stoss(g, .6 * sp.macht(), g.global_position - o, .4)
