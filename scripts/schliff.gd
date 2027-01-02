class_name Schliff extends RefCounted
# Was Raenge (Ausbau.RANG) und die neuen Gaben (x_...) im Kampf tun. Die Aufrufe stehen in spiel.gd gleich neben denen der Umbauten
var sp: Spiel; var antwort := false; var ketten := 0; var serie := 0; var wucht := false; var flink := 0.; var zaehler := 0; var stempel := 0.; var brecher := false; var seit := 0.; var dashN := 0; var glut := 0.; var abwehr := 0; var hieb_ := 0; var rest := true
func _init(s: Spiel) -> void: sp = s
func neu() -> void: antwort = false; ketten = 0; serie = 0; wucht = false; flink = 0.; zaehler = 0; stempel = 0.; brecher = false; seit = 0.; dashN = 0; glut = 0.; abwehr = 0; hieb_ = 0; rest = true
func raum() -> void: rest = true; flink = 0.; glut = 0.
func hat(k: String) -> int: return sp.hat(k)
# Rang n der Klinge in der Hand
func r(w: String, n: int) -> bool: return sp.ninja.waffe == w and Ausbau.r(w) >= n and Ausbau.gilt(sp.lauf)
func _tinte(w: float) -> void: sp.ninja.tinte = minf(sp.ninja.tinte + w, sp.ninja.maxTinte)
func _wanke(g: Samurai, w: float) -> void:
	if not is_instance_valid(g) or not g.lebt(): return
	g.haltung -= w; g.haltungT = 2.2; if g.haltung <= 0. and g.zustand not in [Samurai.PRALL, Samurai.OFFEN, Samurai.FINAL]: g.brich()
func tempo() -> float: return 1.25 if flink > 0. else 1.
func takt(dt: float) -> void:
	flink -= dt; stempel -= dt; glut -= dt; var n := sp.ninja; seit = 0. if n.zustand == Ninja.HIEB else seit + dt
	if not brecher and seit > 1. and r("nodachi", 4) and not sp.gegner.is_empty(): brecher = true; sp.klang.spiel("zieh", n.global_position, -11., .6); sp.druckwelle(n.global_position + Vector3(0, 1., 0), 1., Spiel.GOLD, .3)

# ---- Ein Hieb. vor() kommt vor dem Schaden, hieb() danach
func vor() -> float:
	var f := 1.
	if serie >= 3 and r("katana", 4): serie = 0; f *= 3.; sp.klang.spiel("iai", sp.ninja.global_position, -3., .9); sp.druckwelle(sp.ninja.global_position + Vector3(0, 1., 0), 1.6, Spiel.GOLD, .35)
	if wucht: wucht = false; f *= 1.5
	if glut > 0.: f *= 1. + .2 * hat("x_glut")
	if hat("x_gold") > 0: f *= 1. + minf(sp.lauf.mon * .001, .15 * hat("x_gold"))
	return f * (1. + .04 * mini(int(sp.lauf.folgen.get("mut", 0)), 10) if hat("x_mut") > 0 else 1.)
func hieb(n: Ninja, f: float, letzt: bool) -> void:
	var o := n.global_position; var d := n.ziel
	if antwort and r("katana", 1): antwort = false; sp._sichel(o, d, .9 * f, 1.15, .45)
	if not letzt: return
	ketten += 1; if hat("x_echo") > 0: for i in 4: sp._sichel(o, d.rotated(Vector3.UP, i * PI * .5), .6 * f, .9, .4)
	if ketten % 3 == 0 and r("katana", 3): _beben(o, 3.6, 2., Spiel.JADE)
	if r("nodachi", 1): _beben(o, 3.8, 1.2, Vector3(1., .72, .35))
	if r("nodachi", 3): for i in 3: sp.nach(.06 + .07 * i, func() -> void: if not sp.vorbei: sp.blutkunst.dornen(o + d * (2.2 + 1.3 * i), .75, 4, .55 * f))
	if r("kusarigama", 1): for g in sp.platz.nahe(o, 5.2): sp.umbau._zieh(g, true)
	if r("kusarigama", 4): sp.nach(.3, func() -> void: if not sp.vorbei: sp.rundhieb(n.global_position, 3.2, .6 * f))
	if r("faecher", 2): for w: float in [-.6, .6]: sp._sichel(o, d.rotated(Vector3.UP, w), .45 * f, .8, .4)
	if ketten % 3 == 0 and r("faecher", 4): sp.umbau.boe(n)
	if r("pinsel", 3): sp._sichel(o, d, .7 * f, 1.1, .45)
func _beben(o: Vector3, weit: float, w: float, ton: Vector3) -> void: sp.druckwelle(o, weit, ton, .45, true); sp.klang.spiel("wumm", o, -6., .9); for g in sp.platz.nahe(o, weit): _wanke(g, w)
func faktor(g: Samurai) -> float:
	var f := 1. + (.2 * hat("x_salz") if g.wund > 0 else 0.); if hat("x_kerbe") > 0: f *= 1. + .04 * hat("x_kerbe") * mini(int(g.get_meta("kerbe", 0)), 6)
	return f
func getroffen(g: Samurai, letzt: bool) -> void:
	var n := sp.ninja; hieb_ += 1; zaehler += 1; var o := n.global_position
	if hat("x_ader") > 0 and hieb_ % [99, 20, 12][hat("x_ader")] == 0: _tinte(1.); sp.klang.spiel("ting", o, -12., 1.5)
	if zaehler >= 12 and r("kodachi", 4): zaehler = 0; for w: float in [-PI * .5, PI * .5]: sp._sichel(o, n.ziel.rotated(Vector3.UP, w), .7 * sp.macht(), 1., .4)
	if not is_instance_valid(g) or not g.lebt(): return
	g.set_meta("kerbe", int(g.get_meta("kerbe", 0)) + 1)
	if brecher and r("nodachi", 4): _wanke(g, 3.); sp.nach(.01, func() -> void: brecher = false)
	if hat("x_gabel") > 0 and hieb_ % 8 == 0: _springt(g, 4.6, 1 + hat("x_gabel"), .8, Spiel.JADE)
	if hat("x_stich") > 0 and g.festT > 0.: _springt(g, 4., 1, .45 * hat("x_stich"), Platz.ton("needle"))
	if not letzt: return
	if r("kodachi", 2) or r("pinsel", 1): sp.platz.wund(g, 1)
	if r("kusarigama", 3): sp.platz.wisch(g, 3.)
	if stempel <= 0. and g.siegel == 0 and r("pinsel", 4): stempel = 6.; sp._siegle(g, 1, .55)
# Von einem auf die naechsten, an jeder Deckung vorbei
func _springt(g: Samurai, weit: float, zahl: int, s: float, ton: Vector3) -> void:
	var a := g.global_position + Vector3(0, 1.1, 0)
	for x: Samurai in sp.platz.nahe(g.global_position, weit, g).slice(0, zahl): var d := x.global_position - g.global_position; sp.platz._strich(a, x.global_position + Vector3(0, 1.1, 0), ton, .35); sp.nach(.05, func() -> void: sp.platz._stoss(x, s * sp.macht(), d, .4), x)

# ---- Abwehr, Finisher, Dash
func parade(n: Ninja, g: Samurai) -> void:
	antwort = true; serie += 1; abwehr += 1; if serie == 3 and r("katana", 4): sp.klang.spiel("ting", n.global_position, -3., .7); sp.druckwelle(n.global_position + Vector3(0, 1.1, 0), 1.3, Spiel.GOLD, .4)
	if r("kodachi", 3): n.dashs = 0
	if r("faecher", 3): flink = 3.
	if r("kusarigama", 2): for x: Samurai in sp.platz.nahe(n.global_position, 5.5).slice(0, 3): sp.platz._strich(n.global_position + Vector3(0, 1.1, 0), x.global_position + Vector3(0, 1.1, 0), Umbau.STAHL, .35); sp.nach(.05, func() -> void: sp.platz._stoss(x, .6 * sp.macht(), x.global_position - n.global_position, .5), x)
	if hat("x_rest") > 0 and rest and n.leben == 1: rest = false; sp.platz._heile(n.global_position)
	if not is_instance_valid(g) or not g.lebt(): return
	if hat("x_heft") > 0: sp.platz.stecke(g, .35 + .3 * hat("x_heft"))
	if hat("x_brief") > 0 and abwehr % 4 == 0 and g.siegel == 0: sp._siegle(g, 1, .5)
func finisher(o: Vector3) -> void:
	if r("katana", 2): _tinte(1.)
	if r("kodachi", 1): flink = 4.
	if hat("x_ring") > 0: sp.nach(.12, func() -> void: if not sp.vorbei: sp.rundhieb(o, 3., .8 * hat("x_ring") * sp.macht()))
	if hat("x_faeden") > 0:
		for g in sp.platz.nahe(o, 5. + 1.5 * hat("x_faeden")):
			var d := sp.ninja.global_position - g.global_position; d.y = 0.; var l := d.length(); if g.boss or g.luft > 0. or l < 1.8: continue
			g.v = d / l * (l - 1.4) * (6. if g.rang == 0 else 3.); sp.platz._strich(g.global_position + Vector3(0, 1.1, 0), sp.ninja.global_position + Vector3(0, 1.1, 0), Platz.ton("needle"), .35)
func dash(n: Ninja) -> void:
	dashN += 1; var w := hat("x_sog"); var rund := hat("x_kreisel") > 0 and dashN % 4 == 0; if w == 0 and not rund: return
	sp.nach(.22, func() -> void:
		if sp.vorbei: return
		var p := n.global_position; if rund: sp.rundhieb(p, 2.5, 1. * sp.macht())
		if w == 0: return
		sp.druckwelle(p, 2.4, Umbau.STAHL, .3, true)
		for g in sp.platz.nahe(p, 2.4): var d := sp.platz._hin(p, g.global_position); _wanke(g, .8 * w); if is_instance_valid(g) and not g.boss and g.lebt(): g.v = d * 7.)
func trinkt() -> void: if hat("x_bitter") > 0: sp.ninja.unverwundbar = maxf(sp.ninja.unverwundbar, 2.5); sp.druckwelle(sp.ninja.global_position + Vector3(0, 1.1, 0), 1.3, Platz.ton("paper"), .6)
func verletzt() -> void: serie = 0; if sp.lauf.folgen.has("mut"): sp.lauf.folgen["mut"] = 0
func gesprengt() -> void: if hat("x_glut") > 0: glut = 4.
func geworfen() -> void: if r("faecher", 1): _tinte(.5)
func getoetet(g: Samurai) -> void:
	var o := g.global_position; if r("nodachi", 2): wucht = true
	if hat("x_atem") > 0: sp.ninja.dashs = 0
	if r("pinsel", 2): sp.blut.lache(o, 1.3); sp.blutkunst.lache(o, 1.4)
	if hat("x_ernte") > 0 and g.wund > 0: sp.blut.lache(o, 1.2); sp.blutkunst.lache(o, .9 + .3 * hat("x_ernte")); sp.blutkunst.lade(.04 * hat("x_ernte"))
# Der Raum ist leer: wer heil geblieben ist, hat etwas davon
func raum_fertig() -> void:
	var n := sp.ninja; if n.erlitten != sp.lauf.erlittenVor: return
	if hat("x_schale") > 0: sp.platz._heile(n.global_position)
	if hat("x_mut") > 0: sp.lauf.folgen["mut"] = mini(int(sp.lauf.folgen.get("mut", 0)) + 1, 10)
