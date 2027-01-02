class_name Samurai extends Koerper
const LEIBER := ["samurai_oni", "samurai_ronin", "samurai_tengu"]; const KOEPFE := ["kopf_oni", "kopf_ronin", "kopf_tengu"]
var wer := 0
enum {KOMMT, NAH, KREIS, AUS, SCHLAG, WEH, TOT, PRALL, OFFEN, FINAL, BLOCK, EIGEN}
var sp: Spiel; var zustand := KOMMT; var t := 0.; var v := Vector3.ZERO; var yaw := 0.; var phase := randf(); var leben := 2.; var art := {}; var start := PackedFloat32Array(); var marke := false; var warte := randf_range(.4, 1.6); var seit := 1. if randf() < .5 else -1.; var getan := false; var weh := 0; var ruhe := "ruhe"; var mische := 0.; var saat := randf() * 9.; var bl := 0.; var fussp := 0; var ausT := .55; var fern := randf_range(2.9, 4.1); var todgeweiht := false; var helm := false; var licht := MeshInstance3D.new(); var strahl := MeshInstance3D.new(); static var _kq: QuadMesh; static var _um: ShaderMaterial; var droh := 0.; var vorschau := false; var schlagart := "hoch"; var probe := ""; var ausfall := 0.; const AUSFALL := 1.3
# Innerer Schaden: frisst sich ins Leben, erholt sich aber, bis ein Siegel oder der dritte Hieb ihn echt macht. Deckt er das ganze Leben, bricht die Haltung
var innen := 0.
var haltung: float:
	get: return leben - innen
	set(w): innen = clampf(leben - w, 0., maxf(leben, 0.))
var haltungT := 0.; var siegel := 0; var siegelT := 0.; var zettel := MeshInstance3D.new(); static var _zq: QuadMesh; var strichH := MeshInstance3D.new(); var stern := MeshInstance3D.new(); var fin := {}; var finD := Vector3.FORWARD; var finH := false; var finO := Vector3.ZERO; var geblinkt := false; var angriffe := 0; static var _hq: QuadMesh; static var _sq: QuadMesh; const OFFEN_T := 2.6
const AKZENT := [Vector3(.98, .55, .2), Vector3(.36, .5, .92), Vector3(.62, .4, .9)]; const GLUT := [Vector3(1., .45, .05), Vector3(.35, .65, 1.), Vector3(.8, .4, 1.)]
# Angriffsketten je Gestalt: [Schlag, Ausholzeit]. stich und feger lassen sich nicht blocken und kommen erst ab Haerte 1
const KETTEN := [
	[[["hoch", .82], ["quer", .56]], [["quer", .66], ["hoch", .62]], [["hoch", .74], ["hoch", .6], ["quer", .6]], [["feger", 1.1]], [["quer", .62], ["feger", 1.05]], [["stich", 1.1]]],
	[[["quer", .58], ["hoch", .42]], [["quer", .54], ["quer", .36], ["hoch", .52]], [["hoch", .66]], [["stich", 1.05]]],
	[[["quer", .5], ["quer", .3], ["quer", .3], ["hoch", .56]], [["hoch", .78], ["quer", .34]], [["quer", .48], ["quer", .32]], [["stich", 1.]], [["quer", .5], ["stich", 1.]]]]
var rang := 0      # 0 Samurai, 1 Hauptmann, 2 General
var kette: Array = []; var kettenI := 0; var lebenMax := 5.; var punkte := 1; var serie := 0; var serieT := 0.; var blockN := 0; var blockMax := 3; var abgelenkt_ := false; var amEnde := false; var wut := false; var wild := 1.;
# Haken fuer Bosse und Krieger mit eigenen Angriffen, siehe waechter.gd, krieger.gd und reiher.gd
var satz := {}; var halt := 1.1; var wende := 1.; var sicht := 6.; var zaeh := .55; var boss := false; var bann := 0.; var hetze := 0.; var geerbt := false; var riss := 0.; var wisch := 0.; var falt := 0.; var tusch := 0; var tuschT := 0.; var wund := 0; var wundT := 0.; var festT := 0.; var nagelT := 0.; var zaehl := 0; var holte := false; var siegelF := 1.; var feuerfest := false; var brand := 0.; var brandT := 0.; var wuchtT := 0.
func gerade() -> bool: return schlagart in ["stich", "stoss"]
func _fein(q: PackedFloat32Array) -> PackedFloat32Array: return q
var kunst := ""; var spur := ""; var spurT := 0.; var bei := {}; var festWer := -1; var liegt := 0.; var waffenlos := 0.      # umgeworfen oder entwaffnet, siehe konter.gd
var fass: Fassung; var sattel := 0.      # neue Fassung eines Meisters, siehe fassung.gd
var S_ := {}; var eigen := false; var auf := true; var direkt := false; var luft := 0.; var dick := .38; var dreh_ := 0.; var tempo_ := 4.6; var spitze := .72; var titel := "ONI CAPTAIN"; var punkteMax := 1; var zeigt := false
func _aus_eigen(_dt: float, _ab: float, _r: Vector3) -> Vector3: return Vector3.ZERO
func _lenke(soll: Vector3, _ab: float, _r: Vector3) -> Vector3: return soll
func _schlag_eigen(_dt: float, _ab: float, _r: Vector3) -> Vector3: return Vector3.ZERO
func _szene(_dt: float) -> Vector3: return Vector3.ZERO
func _pose_eigen() -> PackedFloat32Array: return p
# Sekunden bis zum naechsten Treffer und ob er den Punkt o erreicht
func rest() -> float: return ausT - t + float(art["treffer"]) if zustand == AUS else (float(art["treffer"]) - t if zustand == SCHLAG and not getan else 9.)
func reicht(o: Vector3) -> bool: return global_position.distance_to(o) < float(art["radius"]) + .25 + weite()
func naehe() -> float: return 4.6 if kette[0][0] == "stich" else 2.95
func gefaehrlich() -> bool: return schlagart in ["stich", "feger"]
func weite() -> float: return float(art.get("ausfall", AUSFALL))

func _ready() -> void:
	Posen.bereite(); if S_.is_empty(): S_ = Posen.sam
	_gestalt(); stelle(S_[ruhe]); _licht_bau(); weg.connect(func() -> void: queue_free())
func _gestalt() -> void:
	helm = rang > 0 or randf() < clampf(.02 + sp.haerte() * .05, 0., .35); wer = 0 if helm else randi_range(1, 2); wer = festWer if festWer >= 0 else wer; var st := sp.lauf.st(); lebenMax = [13., 9.5, 8.][wer] + st * 1.05 + [0., 3., 34.][rang]; if rang == 1 and sp.lauf.art == Lauf.DUELL: lebenMax += 12.
	lebenMax *= zf(); leben = lebenMax; innen = 0.; punkte = 2 if rang > 0 else 1; punkteMax = punkte; blockMax = randi_range(1, 3); fern = randf_range(2.7, 3.5); bau(LEIBER[wer], KOEPFE[wer]); setze("saat", saat); setze("da", 0.); setze("akzent", AKZENT[wer]); setze("glut", GLUT[wer] if rang == 0 else Vector3(1., .5, .06)); ruhe = ["ruhe", "ruhe", "ruhe1", "ruhe2"].pick_random(); scale = Vector3.ONE * (randf_range(.98, 1.05) + [0., .1, .2][rang]);
# Schwur "Thick Ink" und die Tiefe der endlosen Rolle machen alle zaeher
func zf() -> float: return (.5 if Woche.hat(sp.lauf, "papier") else 1.) * (1.33 if Woche.schwur(sp.lauf, "zaeh") else 1.) * (1. + maxf(0., sp.lauf.stufe - 6.) * .03 if sp.lauf.modus == "rolle" else .6 if sp.lauf.paar != null and boss else 1.)
# Schwur "Named Men": goldene Glut, und nur ein Finisher beendet ihn
func benenne() -> void: setze("glut", Vector3(1., .5, .06)); scale *= 1.07
func lebt() -> bool: return zustand != EIGEN and zustand != TOT and zustand != FINAL and not todgeweiht

func _process(dt: float) -> void:
	t += dt; var n := sp.ninja; var zu := n.global_position - global_position; zu.y = 0; var ab := zu.length(); var r := zu / maxf(ab, .01); var soll := Vector3.ZERO; var dreh := 7.; var q: PackedFloat32Array; var S := S_
	haltungT -= dt; serieT -= dt; if serieT <= 0.: serie = 0
	if haltungT <= 0. and zustand not in [PRALL, OFFEN, FINAL]: innen = maxf(0., innen - dt * (.35 + .9 * leben / lebenMax))      # wer verwundet ist, erholt sich langsamer
	if siegel > 0: siegelT -= dt; if siegelT <= 0. and zustand != FINAL: sp.sprengen(self)
	bann -= dt; hetze -= dt; liegt -= dt; spurT -= dt; if waffenlos > 0.: waffenlos -= dt; marke = false; warte = maxf(warte, .2); if waffenlos <= 0. and lebt(): sp.konter.nimmt_auf(self)
	_zeichen(dt)
	if todgeweiht: return
	match zustand:
		KOMMT:
			setze("da", clampf(t / .75, 0, 1)); if t > .85: zustand = NAH
		NAH, KREIS:
			warte -= dt
			if n.zustand == Ninja.TOT: soll = -r * .4 if ab < 4. else Vector3.ZERO
			elif marke:
				soll = r * tempo_
				if kette.is_empty(): _waehle_kette()
				if ab < naehe(): _hole_aus()
			else:
				var quer := Vector3(-r.z, 0, r.x) * seit; soll = r * clampf((ab - fern) * 1.6, -1.7, 3.6) + quer * (1.05 if ab < fern + 1.2 else .3)
				if randf() < dt * .25: seit = -seit
				if warte <= 0 and ab < sicht: warte = .25; marke = sp.will_angreifen(self)
			if waffenlos > 0.: var hin_ := sp.konter.wo(self) - global_position; hin_.y = 0.; soll = hin_.normalized() * tempo_ * .75; if hin_.length() < .7: sp.konter.nimmt_auf(self)
			soll = _lenke(soll, ab, r)
			for g in sp.gegner:
				if g != self and is_instance_valid(g): var d := global_position - g.global_position; d.y = 0; var l := d.length(); if l < 1.5 and l > .001: soll += d / l * (1.5 - l) * 3.2
			soll = soll.limit_length(tempo_); if sp.hat("glatt") > 0 and sp.blut.nass(global_position): soll *= .65
			if wisch > 0.: soll *= .6
		EIGEN: dreh = 0.; soll = _zorn(dt) if zornig else _szene(dt)
		AUS when eigen: soll = fass.aus(dt, ab, r) if fass != null and fass.macht(schlagart) else _aus_eigen(dt, ab, r); dreh = dreh_
		SCHLAG when eigen: soll = fass.schlag(dt, ab, r) if fass != null and fass.macht(schlagart) else _schlag_eigen(dt, ab, r); dreh = dreh_
		AUS:
			dreh = 6. if t < ausT * .8 else 0.; soll = r * (1.1 if kettenI == 0 else 2.6) if ab > 2.2 and t < ausT * .7 and not gerade() else Vector3.ZERO
			if t > ausT: zustand = SCHLAG; ausfall = clampf(ab - halt, .25, weite()); t = 0; start = p.duplicate(); getan = false; abgelenkt_ = false; if gerade(): var h := Hieb.neu(sp, self, Basis(Vector3.UP, yaw), 1.1, 0, 0, 1, .4, .35, ausfall + float(art["radius"]) + .2); h.wer = null; h.global_position = global_position + Vector3(0, 1.1, 0); sp.klang.spiel("stich", global_position, -3.)
			if zustand == SCHLAG and not gerade(): sp.klang.spiel("hieb%d" % (randi() % 3), global_position, -9., .8); Hieb.neu(sp, self, Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, deg_to_rad(float(art["kipp"]))), float(art.get("hoehe", 1.15)), float(art["w0"]), float(art["w1"]), float(art["radius"]), .5, .26)
		SCHLAG:
			dreh = 0; soll = Ninja.richt(yaw) * (ausfall / .1 if t < .1 else 0.)      # Ausfallschritt
			if t > float(art["treffer"]) and not getan:
				getan = true; sp.welt.faecher(global_position, yaw, -70., 70., float(art["radius"]) * .85); var w := absf(angle_difference(Ninja.winkel(r), yaw)); if ab < float(art["radius"]) + .25 and (w < deg_to_rad(float(art["winkel"])) or ab < .75): _trifft(n)      # wer in ihm steht, entgeht ihm nicht
				sp.koop.auch(self, float(art["radius"]) + .25, deg_to_rad(float(art["winkel"])))
			if getan and kettenI + 1 < kette.size() and t > .24: kettenI += 1; _hole_aus()
			elif getan and abgelenkt_ and t > .1 and kettenI + 1 >= kette.size(): zustand = PRALL; t = 0; start = p.duplicate(); mische = 0
			elif t > float(art["ende"]): _los()
		BLOCK:
			dreh = 10.; if t > .3: zustand = NAH; t = 0; start = p.duplicate(); mische = 1.
		WEH:
			soll = Vector3.ZERO; dreh = 0.; if t > .4: _los(); if ab < 3. and randf() < .75: marke = sp.will_angreifen(self)
		PRALL:
			dreh = 0.; if t > .34 and haltung <= 0.: zustand = OFFEN; t = 0; start = p.duplicate()
			elif t > .85: _los()
		OFFEN:
			dreh = 0.; if t > OFFEN_T * (2. if amEnde else 1.): leben = maxf(leben, lebenMax * .3); innen = leben * .4; amEnde = false; _los()
		FINAL:
			var nt := n.t if n.zustand == Ninja.FINAL and n.opfer == self else 9.; if nt > 5.: _los(); return
			t = nt; v = Vector3.ZERO; dreh = 0.; soll = Vector3.ZERO; global_position = sp.halte(finO + finD * Finisher.spur(fin.get("G", []), t, 1), .38); if fin.has("G"): luft = Finisher.spur(fin["G"], t, 2)
			yaw = lerp_angle(yaw, Ninja.winkel(finD if finH else -finD), 1. - exp(-dt * 24.))
		TOT: return
	if sp.meer.an and not boss and zustand in [NAH, KREIS] and not sp.meer._mit(self): soll *= sp.meer.bremse(global_position)
	v = v.lerp(soll, 1. - exp(-dt * (9. if zustand not in [WEH, PRALL, BLOCK] else 5.))) if zustand not in [SCHLAG, EIGEN] and not direkt else soll
	if ab < .85 and zustand in [NAH, KREIS, AUS] and n.zustand not in [Ninja.SPRUNG, Ninja.IAI, Ninja.FINAL, Ninja.TOT]: global_position -= (r if ab > .02 else Ninja.richt(yaw)) * minf(.85 - ab, 3.5 * dt)      # nie ineinander stehen
	var hin := global_position + v * dt; global_position = sp.halte(hin, dick) + Vector3(0, luft + sattel + .2 * sin(rotation.x) + .26 * absf(sin(rotation.z)) + sp.meer.hoehe(hin), 0); if zustand in [WEH, PRALL] and luft <= 0. and not boss and v.length() > Wucht.TEMPO and Vector2(hin.x - global_position.x, hin.z - global_position.z).length() > .01: sp.wucht.prallt(self, hin)
	if dreh > 0 and zustand != KOMMT: yaw = lerp_angle(yaw, Ninja.winkel(r), 1. - exp(-dt * dreh * wende))
	rotation.y = yaw; if liegt > 0. or rotation.x != 0. or rotation.z != 0.: _liege()
	var te := v.length(); var ri := (Basis(Vector3.UP, -yaw) * v).normalized() if te > .05 else Vector3.ZERO; var echt := Bewegung.an; kreis = echt
	var at := sin(sp.zeit * 2.1 + saat); var ru := Posen.h(S[ruhe], {"HY": S[ruhe][Posen.HY] + at * .02, "BN": S[ruhe][Posen.BN] + at * 2.8, "HX": sin(sp.zeit * .9 + saat) * .04, "HR": sin(sp.zeit * .9 + saat) * 3., "HW": S[ruhe][Posen.HW] + sin(sp.zeit * .6 + saat * 2.) * 7., "KS": S[ruhe][Posen.KS] + sin(sp.zeit * 1.4 + saat) * 5., "GH": S[ruhe][Posen.GH] + at * .02})
	var renn := smoothstep(1.9, 3.3, te) * smoothstep(.4, .85, -ri.z) if echt else 0.
	var sch := lerpf(Bewegung.GEH * Bewegung.kuerze(ri), Bewegung.RUNDE, renn) * .5 if echt else clampf(.42 + te * .16, .4, 1.05); phase = fposmod(phase + te * dt / (sch * 2.), 1.); var g_ := smoothstep(.15, 1.1, te); var ga := Posen.misch(ru, S["lauf"], smoothstep(2.2, 4., te)) if te > 2.2 else ru
	if echt:
		ga = Bewegung.geh(ru, phase, ri, g_) if g_ > 0. else ru
		if renn > 0.: ga = Bewegung.misch(ga, Bewegung.lauf(phase, S["lauf"]), renn); ga[Posen.ZH] = S["lauf"][Posen.ZH]
	elif g_ > 0.: ga = Koerper.gang(ga, phase, ri * g_, sch * .55, .13 * g_ + .02 * te, .5)
	if gestT > 0. or (sp.zeit > gestAb and zustand in [NAH, KREIS] and not marke and not boss and is_same(S, Posen.sam) and fass == null): ga = _geste(dt, ga, ab, S)
	match zustand:
		EIGEN: q = _pose_eigen()
		AUS when eigen: q = _pose_eigen()
		SCHLAG when eigen: q = _pose_eigen()
		AUS: q = Posen.misch(start, art["aus"], 1. - (1. - clampf(t / (ausT * .7), 0, 1)) ** 3) if not echt or satz.has(schlagart) or schlagart == "stich" else _tief(Bewegung.misch(start, Bewegung.sam("s_%s_aus" % _aufnahme(), t / ausT), smoothstep(0., .45, t / ausT)), t / ausT); if t > ausT * .7: q[Posen.HW] += sin(t * 90.) * 1.2; q[Posen.GH] += sin(t * 77.) * .006
		SCHLAG: q = Posen.ablauf(start, art["keys"], t) if not echt or satz.has(schlagart) or schlagart == "stich" else _tief(Bewegung.sam("s_" + _aufnahme(), t), 1. - smoothstep(.4, .75, t))
		BLOCK: q = Posen.misch(start, S["block2" if blockN % 2 == 0 else "block"], 1. - (1. - clampf(t / .06, 0, 1)) ** 2)
		WEH when echt and auf: q = Bewegung.misch(start, Bewegung.sam("s_weh%d" % weh, t, [1.25, 1.1, 2.4][weh]), smoothstep(0., .06, t))
		PRALL when echt and auf: q = Bewegung.misch(start, Bewegung.sam("s_prall", t, 1.2), smoothstep(0., .06, t))
		WEH: q = Posen.misch(start, S["weh%d" % weh], 1. - (1. - clampf(t / .09, 0, 1)) ** 2)
		PRALL: q = Posen.misch(start, S["prall"], 1. - (1. - clampf(t / .1, 0, 1)) ** 2)
		OFFEN: q = Bewegung.misch(start, S["offen"], smoothstep(0., .3, t)); q[Posen.BN] += sin(t * 9.) * 3.; q[Posen.HR] += sin(t * 3.1) * 5.; q[Posen.HX] += sin(t * 3.1) * .03; q[Posen.HY] += .12 * smoothstep(OFFEN_T - .5, OFFEN_T, t)
		FINAL: q = Posen.ablauf(start, fin["S"], t)
		_: mische = maxf(0., mische - dt / .28); var mi := mische * mische * (3. - 2. * mische); q = ga if mische <= 0. else (Bewegung.misch(ga, start, mi) if echt else Posen.misch(ga, start, mi))
	var hart := 2.5 if zustand == SCHLAG else (1.25 if zustand not in [WEH, PRALL, FINAL, BLOCK] else 1.9)
	if echt: hart = 4.2 if zustand == SCHLAG else (3. if zustand in [WEH, PRALL, BLOCK] else (1.9 if zustand == FINAL else (2. if zustand == AUS else 1.25 + .5 * g_ + 1.4 * renn)))
	if fass != null: q = fass.fein(q); fass.takt(dt)
	folge(_fein(q), dt, hart, v, zustand in [NAH, KREIS] and te > .25); _zittern(); if te > .6 and int(phase * 2.) != fussp: fussp = int(phase * 2.); sp.schritt(self, fussp, .4)

# Auf dem Ruecken oder auf der Seite, je nachdem, was man von oben besser sieht: schnell hinunter, langsam wieder hoch
func _liege() -> void:
	var u := clampf((Konter.LIEGT - liegt) / .2, 0., 1.); var w := 1.36 * u * u * smoothstep(0., .42, liegt) if zustand == WEH else maxf(0., maxf(rotation.x, absf(rotation.z)) - get_process_delta_time() * 7.); rotation.x = w if liegS == 0. else 0.; rotation.z = w * liegS
	if u < 1.: return
	if not liegt_: liegt_ = true; sp.klang.spiel("wumm", global_position, -5., 1.2); sp.blut.stoss(global_position + Vector3(0, .1, 0), Vector3.ZERO, 1.3, false, .3); sp.ruettel = minf(sp.ruettel + .15, .8)
	if liegt <= 0.: liegt_ = false
var liegt_ := false; var liegS := 0.
func _aufnahme() -> String: return "quer" if schlagart == "feger" else schlagart
# Der Feger ist der seitliche Hieb, nur tief in den Knien und mit gesenkter Klinge
func _tief(q: PackedFloat32Array, u: float) -> PackedFloat32Array:
	if schlagart == "feger": var k := clampf(u, 0., 1.); q[Posen.HY] -= .26 * k; q[Posen.GH] -= .34 * k; q[Posen.HN] += 14. * k; q[Posen.KS] -= 10. * k
	return q
func _los() -> void: zustand = NAH; t = 0; start = p.duplicate(); mische = 1.; warte = randf_range(.3, 1.) * wild; marke = false; kette = []; kettenI = 0
# Der Tengu in den ersten vier Raeumen: keine Viererreihe, und seine schnellen Folgehiebe kommen einen Hauch spaeter
func frueh() -> bool: return wer == 2 and sp.lauf.stufe <= 4 and sp.lauf.modus in ["", "tag", "woche"] and not boss
func _waehle_kette() -> void:
	kettenI = 0; if probe != "": kette = [[probe, .6]]; return
	var K: Array = (KETTEN[wer] as Array).filter(func(k: Array) -> bool: return sp.haerte() >= .9 or not k.any(func(x: Array) -> bool: return x[0] in ["stich", "feger"])); if frueh(): K = K.filter(func(k: Array) -> bool: return k.size() < 4)
	kette = K.pick_random()
	if wild < 1. and kette.size() < 3: kette = kette + [["quer", .5]] if kette[-1][0] != "quer" else kette + [["hoch", .5]]
func _hole_aus(schnell := 1.) -> void:
	if kette.is_empty(): _waehle_kette()
	if kettenI == 0: Stimme.laut(self, "a", .7 if boss else .28)
	zustand = AUS; t = 0; geblinkt = false; getan = false; angriffe += 1; start = p.duplicate(); mische = 0; schlagart = kette[kettenI][0]
	art = satz[schlagart] if satz.has(schlagart) else (Posen.wae if eigen else Posen.sam)[schlagart]; if Bewegung.an and not satz.has(schlagart) and schlagart in ["hoch", "quer"]: art = art.merged(Bewegung.BOGEN["s_" + schlagart], true)
	ausT = float(kette[kettenI][1]) * (1.14 if frueh() and kettenI > 0 else 1.) * randf_range(.95, 1.08) * maxf(.78, 1.055 - sp.haerte() * .03) * (.86 if Woche.schwur(sp.lauf, "schnell") else 1.) * (.9 if sp.hat("f_gier") > 0 else 1.) * (.88 if hetze > 0. else 1.) * schnell * (.92 if wild < 1. else 1.) * (1.15 if wisch > 0. else 1.); sp.warnung(self, ausT); stern.set_instance_shader_parameter("ton", Spiel.GOLD if gefaehrlich() else BLAU)
# Mein Schlag kommt an: pariert, geblockt oder getroffen
func _trifft(n: Ninja) -> void:
	if sp.koop.netz and sp.koop.wartet_noch(self, n): return
	match n.wehrt(self):
		1: n.geblockt(self)
		2: n.pariert(self)
		_ when falt > 0. and n.unverwundbar <= 0. and n.zustand != Ninja.TOT: falt = 0.; n.geblockt(self); n.unverwundbar = .5      # gefaltet: der Schlag kostet nur inneren Schaden
		_: n.treffer(global_position, 2 if gefaehrlich() else 1)

# Wer nicht gerade angreift oder taumelt, hebt gegen Schlaege von vorn die Klinge
func deckt(von: Vector3) -> bool:
	if bann > 0. or liegt > 0. or waffenlos > 0. or not (zustand in [NAH, KREIS, BLOCK] or (zustand == WEH and serie >= 2 + int(rang == 0))): return false
	var r := von - global_position; r.y = 0; return Ninja.richt(yaw).dot(r.normalized()) > -.2
# Geblockt kostet nur Haltung. Nach ein paar Schlaegen lenkt er ab und schlaegt sofort zurueck: true = Konter
func blockt(schaden: float, d: Vector3, kontert := true) -> bool:
	haltung -= zaeh * schaden; haltungT = 1.6; start = p.duplicate(); zustand = BLOCK; t = 0; mische = 0; v = d * 2.6; ruckeln(d, .4); zitter = .08; marke = false; serie = 0; blockN += 1
	if haltung <= 0.: brich(); return false
	if not kontert or blockN < blockMax or sp.lauf.stufe == 1 and sp.welle < 2 and not helm: return false
	blockN = 0; blockMax = randi_range(1, 3); _gegenschlag()
	marke = true; _hole_aus(.85); return true
func _gegenschlag() -> void:
	kette = []; _waehle_kette(); if kette[0][0] == "stich": kette = [["quer", .5]]
func treffer(schaden: float, richtung: Vector3, hiebdir: Vector3, ebene: Basis, hoehe: float, wucht: float) -> void:
	if zustand in [FINAL, EIGEN]: return
	leben -= schaden; haltung -= .35 * schaden; haltungT = 2.2; if hetze > 0.: schaden *= .75
	var wk := "fern" if sp.zweit.trifft_ else sp.ninja.waffe; if Klang.TREFFER.has(wk) and (sp.ninja.zustand == Ninja.HIEB or sp.zweit.trifft_): var kl: Array = Klang.TREFFER[wk]; sp.klang.spiel(kl[0], global_position + Vector3(0, hoehe, 0), kl[1], kl[2])
	serie += 1; serieT = 1.2; var o := global_position + Vector3(0, hoehe, 0); var d := (hiebdir * .8 + richtung * .5).normalized()
	if leben <= .01:
		if not helm and not boss: stirb(ebene, hoehe, d, wucht, 0.); return      # kein Hieb ueberspringt die Abschnitte eines Meisters
		leben = .02; amEnde = true; innen = leben      # Helmtraeger fallen nur durch einen Finisher
	sp.blut.spritz(o, d, .75); bl = minf(bl + (.16 if rang == 0 else .035), .5 if rang == 0 else .3); zitter = .16; setze("blut", bl); sp.klang.spiel("schnitt%d" % (randi() % 3), o, -3.)
	Stimme.laut(self, "w", .3 if boss else .2); if zustand == OFFEN: ruckeln(d, .5); return
	if haltung <= 0.: brich(); v = richtung * 6.; ruckeln(d, .8); return
	if zustand == AUS or (zustand == SCHLAG and not getan) or (rang > 0 and zustand == SCHLAG): ruckeln(d, .35); return      # ein begonnener Angriff laesst sich nicht unterbrechen
	if (bann > 0. or liegt > .1) and zustand == WEH: ruckeln(d, .8 * wucht); return      # gebannt bleibt gebannt
	if not bei.is_empty() and sp.beiname.fest(self): ruckeln(d, .5); return
	marke = false; start = p.duplicate(); zustand = WEH; t = 0; weh = randi() % 3; v = richtung * 6. * wucht; ruckeln(d, .8 * wucht); yaw = lerp_angle(yaw, Ninja.winkel(-richtung), .7); mische = 0

# Das Bannsiegel haelt ihn fest: er erstarrt mitten in der Bewegung
func banne(d: float) -> void:
	if zustand not in [NAH, KREIS, AUS, SCHLAG, BLOCK, WEH] or luft > 0.: return
	bann = d; marke = false; kette = []; kettenI = 0; eigen = false; direkt = false; start = p.duplicate(); start[Posen.DR] = 0.; zustand = WEH; t = -d; weh = 2; mische = 0; v = Vector3.ZERO
# Klinge abgelenkt: die Haltung leidet, eine Kette laeuft trotzdem weiter. Erst nach dem letzten Schlag taumelt er
func abgeprallt(d: Vector3, kraft: float) -> void:
	haltung -= kraft; haltungT = 2.6; abgelenkt_ = true; ruckeln(d, .7); zitter = .14
	if haltung <= 0.: v = d * 4.6; brich()
# Von einem Baum erwischt oder gegen eine Wand geflogen: er taumelt, auch mitten im Angriff. Hauptleute nur, wenn es schwer ist, Meister nie
func umgeworfen(d: Vector3, kraft: float, last: float, schwer: bool) -> void:
	haltung -= last; haltungT = 2.6; ruckeln(d, .8); if zustand in [PRALL, OFFEN, FINAL, EIGEN]: return
	if haltung <= 0.: v = d * kraft; brich(); return
	if boss or luft > 0. or (rang > 0 and not schwer) or eigen: return
	marke = false; kette = []; kettenI = 0; start = p.duplicate(); zustand = PRALL; t = 0; mische = 0; v = d * kraft
# Der letzte Abschnitt eines Meisters: kein neues Gesicht, nur noch Wut. Ein Atemzug auf den Knien, dann bricht es aus ihm heraus
var zornig := false; var zornT := -1.
func _zorn(_dt: float) -> Vector3:
	var n := sp.ninja; var o := global_position; o.y = 0.; n.unverwundbar = maxf(n.unverwundbar, .3); yaw = lerp_angle(yaw, Ninja.winkel(n.global_position - o), 1. - exp(-_dt * 6.)); var ab := func(x: float) -> bool: return t >= x and zornT < x
	if ab.call(.1): sp.blicke(Vector3(o.x, 0, o.z + .3), 1.6, -26., 10.)
	if ab.call(.95):
		var k := global_position + Vector3(0, 1.5, 0); sp.stopp = .1; sp.umkehr = .08; sp.umkehrTon = Vector3(1., .5, .4); sp.ruettel = .95; sp.klang.spiel("bruch", k, 2., .7); sp.klang.spiel("einzug", k, 2., .6); sp.klang.spiel("gong", k, 0., .6); sp.druckwelle(o, 5.5, Vector3(1., .12, .08), .8, true); sp.funke(k, 3.4, Vector3(1., .2, .1)); sp.blut.spritz(k, Vector3.UP, .8); bl = .5; setze("blut", bl)
		sp.ring(o, 7., 8.); sp.anzeige.meldung("Last Stroke", "%s has nothing left to lose." % titel.capitalize())
	zornT = t; if t > 1.6: zornig = false; zornT = -1.; _los(); warte = .3
	return finD * 2. * exp(-t * 4.)
# Die erste Vollstreckung uebersteht der General: er kommt wilder zurueck
func steht_auf(d: Vector3) -> void:
	luft = 0.; punkte -= 1; zustand = WEH; t = -1.1; weh = 2; start = p.duplicate(); mische = 0; v = d * 9.; leben = lebenMax * (.65 if rang == 1 else .78); innen = 0.; amEnde = false; wild = .6; wut = true; setze("glut", Vector3(1., .14, .06)); sp.druckwelle(global_position * Vector3(1, 0, 1), 3.4, Vector3(1., .2, .1), .6, true); sp.klang.spiel("einzug", global_position, 0., .8); serie = 0; blockN = 0; marke = false; kette = []; bl = .3; setze("blut", bl)
func brich() -> void: innen = leben; marke = false; kette = []; start = p.duplicate(); zustand = PRALL; t = 0; mische = 0; Stimme.laut(self, "w"); sp.gebrochen(self)
func stell_dich(d: Vector3, hinten: bool, f: Dictionary) -> void: zustand = FINAL; t = 0; start = p.duplicate(); Bewegung.nahe(start, f["S"][0][1]); fin = f; finD = d; finH = hinten; finO = global_position; marke = false; v = Vector3.ZERO
# Ebenen haengen am Koerper, nicht am Boden: er kann knien oder gebeugt stehen
func vollstreckt(f: Dictionary) -> void:
	zustand = TOT; _licht_aus(); setze("blut", .55); var X := ebenen(self, f, finD); sp.schnitt.teile(self, X[0], X[2], f["fall"], .5, X[1])
# [erste Ebene, weitere Ebenen, Stoss]
static func ebenen(k: Koerper, f: Dictionary, d: Vector3) -> Array:
	var B := Basis(Vector3.UP, Ninja.winkel(d)); var T := k.global_transform.affine_inverse(); var E: Array[Plane] = []
	for x: Array in f["E"]: var nw := B * Basis(Vector3.UP, deg_to_rad(float(x[3]))) * Basis(Vector3.BACK, deg_to_rad(float(x[2]))) * Vector3.UP; var o := k.D[Finisher.TEILE[x[0]]].origin + Vector3(0, float(x[1]), 0); E.append(Plane((T.basis * nw).normalized(), o))
	var s := B * (Basis(Vector3.UP, -deg_to_rad(float(f["stoss"][0]))) * Vector3(0, 0, -1)) * float(f["stoss"][1]); var e0 := E[0]; E.remove_at(0); return [e0, E, s]
func teil_ort(n: String) -> Vector3: return global_transform * D[Finisher.TEILE[n]].origin

# Wer angreift, leuchtet: Umriss um die Figur, Licht laeuft die Klinge hinauf. Blau = parieren, gold = ausweichen
const BLAU := Vector3(.03, .42, 1.)
func _klinge_von() -> Vector3: return griff + klinge * .1
func _klinge_bis() -> Vector3: return griff + klinge * (spitze * 1.3)
func _drohe(dt: float) -> void:
	var an := vorschau or ((zustand == AUS or (zustand == SCHLAG and not getan)) and not todgeweiht); droh = move_toward(droh, 1. if an else 0., dt * 9.); var fest := bann > 0. and not todgeweiht and zustand == WEH; var m: Material = _um if droh > .01 or fest else null
	if netz.material_overlay != m: netz.material_overlay = m; schwert.material_overlay = m
	var gold := gefaehrlich(); var ton := Spiel.GOLD * 1.5 if gold else BLAU * 1.35; var u := clampf(t / maxf(ausT, .1), 0., 1.) if zustand == AUS else 1.
	if m != null: setze("droh", droh * ((1.25 if gold else 1.15) + .7 * smoothstep(.8, 1., u))); setze("droh_ton", ton); if fest: setze("droh", 1.1); setze("droh_ton", Spiel.JADE * 1.3)
	licht.visible = an and zustand != SCHLAG; strahl.visible = vorschau or (licht.visible and gerade()); if not licht.visible: return
	_stab(licht, global_transform * _klinge_von(), global_transform * _klinge_bis(), .19 * scale.x, u, Spiel.GOLD if gold else BLAU)
	if strahl.visible: var d := Ninja.richt(yaw); var o := global_position + Vector3(0, 1.05 * scale.x, 0); _stab(strahl, o + d * .7, o + d * (weite() + (2.4 if art.is_empty() else float(art["radius"]))), .1, u, Spiel.GOLD if gold else BLAU)
func _stab(m: MeshInstance3D, a: Vector3, b: Vector3, br: float, u: float, ton: Vector3) -> void:
	var y := b - a; var x := y.cross(Vector3.UP); x = x.normalized() if x.length() > .01 else Vector3.RIGHT; m.global_transform = Transform3D(Basis(x, y, x.cross(y).normalized()), (a + b) * .5); m.set_instance_shader_parameter("t", u); m.set_instance_shader_parameter("breite", br); m.set_instance_shader_parameter("ton", ton)
func _licht_aus() -> void: droh = 0.; licht.visible = false; strahl.visible = false; netz.material_overlay = null; schwert.material_overlay = null
# Strich der Haltung ueber dem Kopf, Aufblitzen der Klinge im Augenblick der Parade
func _zeichen(dt: float) -> void:
	_drohe(dt); var kb := sp.kam.global_basis; var zeig := (innen > .05 or leben < lebenMax - .05) and lebt() and rang == 0 and zustand not in [OFFEN, KOMMT]; strichH.visible = zeig or float(strichH.get_meta("a")) > .02
	if strichH.visible: var a := lerpf(strichH.get_meta("a"), 1. if zeig else 0., 1. - exp(-dt * 14.)); strichH.set_meta("a", a); strichH.global_transform = Transform3D(kb.scaled_local(Vector3(.95, .12, 1)), global_position + Vector3(0, 2.02, 0)); strichH.set_instance_shader_parameter("da", step_(a)); strichH.set_instance_shader_parameter("wert", leben / lebenMax); strichH.set_instance_shader_parameter("innen", innen / lebenMax)
	zettel.visible = siegel > 0 and not todgeweiht; if zettel.visible: var gl := 1. - clampf(siegelT / .55, 0., 1.); zettel.global_transform = Transform3D(kb.scaled_local(Vector3.ONE * (.5 + .12 * gl)), global_transform * D[BRUST].origin + kb.z * .45 + Vector3(0, .12, 0)); zettel.set_instance_shader_parameter("glut", gl)
	if zustand == AUS and not geblinkt and t > ausT - .15: geblinkt = true; stern.set_meta("t", 0.); sp.klang.spiel("blink", global_position, -13.)
	var s: float = stern.get_meta("t"); stern.visible = s < 1. and not todgeweiht
	if stern.visible: s += dt / .2; stern.set_meta("t", s); stern.global_transform = Transform3D(kb.scaled_local(Vector3(1.5, 1.5, 1)), global_transform * (griff + klinge * spitze)); stern.set_instance_shader_parameter("t", s)
static func step_(a: float) -> float: return 1. if a > .5 else a * 2.

func stirb(ebene: Basis, hoehe: float, d: Vector3, wucht: float, wart: float) -> void:
	zustand = TOT; marke = false; _licht_aus(); setze("blut", maxf(bl, .4)); var nw := ebene * Vector3.UP; var o := global_position + Vector3(0, hoehe, 0); var T := global_transform.affine_inverse(); var nl := (T.basis * nw).normalized()
	sp.schnitt.teile(self, Plane(nl, T * o), d * randf_range(3.8, 6.4) * wucht, wart, .4); sp.getoetet(self)
	sp.nach(wart, func() -> void: sp.blut.spritz(o, d, 1.15 * wucht))

func _licht_bau() -> void:
	if _kq == null: _kq = QuadMesh.new(); _kq.size = Vector2.ONE; _kq.material = Bilder.stoff("klinge", 12); _um = Bilder.stoff("umriss", 1)
	licht.mesh = _kq; strahl.mesh = _kq; licht.extra_cull_margin = 2.; strahl.extra_cull_margin = 2.; strahl.set_instance_shader_parameter("strahl", 1.)
	if _hq == null: _hq = QuadMesh.new(); _hq.material = Bilder.stoff("haltung", 11, {"rausch": Bilder.hol("rausch")}); _sq = QuadMesh.new(); _sq.material = Bilder.stoff("glanz", 13)
	if _zq == null: _zq = QuadMesh.new(); _zq.size = Vector2(.42, 1.); _zq.material = Bilder.stoff("talisman", 12, {"bild": Bilder.hol("zeichen"), "weht": 0.})
	zettel.mesh = _zq; strichH.mesh = _hq; strichH.set_meta("a", 0.); stern.mesh = _sq; stern.set_meta("t", 2.); for m: MeshInstance3D in [strichH, stern, zettel, licht, strahl]: m.visible = false; m.top_level = true; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
# Wer gerade nicht angreift, droht, winkt oder legt die Klinge auf die Schulter. Die Beine laufen weiter, und sobald es ernst wird, ist die Geste vorbei
var gest := ""; var gestT := 0.; var gestD := 1.; var gestAb := randf_range(3., 9.)
func _geste(dt: float, ga: PackedFloat32Array, ab: float, S: Dictionary) -> PackedFloat32Array:
	if gestT <= 0.:
		if gestAb < sp.zeit - 12.: gestAb = sp.zeit + randf_range(1., 6.); return ga
		gestAb = sp.zeit + randf_range(5., 11.); if ab < 2.4: return ga
		gest = ["g_zeig", "g_schulter", "g_wink"].pick_random(); gest = sp.argumente.get("gest", gest); gestD = randf_range(1.1, 1.9); gestT = gestD
	if marke or zustand not in [NAH, KREIS] or not S.has(gest): gestT = 0.; return ga
	gestT -= dt; var u := smoothstep(0., .28, gestD - gestT) * smoothstep(0., .3, gestT); var z := (S[gest] as PackedFloat32Array).duplicate()
	if gest == "g_wink": z[Posen.LY] += .1 * sin(gestT * 13.); z[Posen.KN] += 5. * sin(gestT * 13.)
	elif gest == "g_zeig": z[Posen.KS] += 5. * sin(gestT * 5.)
	elif gest == "g_angst": z[Posen.GW] += 2.5 * sin(gestT * 61.); z[Posen.KS] += 3. * sin(gestT * 53.); z[Posen.HR] += 1.5 * sin(gestT * 47.)
	return Posen.oben(ga, z, u)
# Nach einem Finisher weichen alle zurueck
func fuerchte(von: Vector3) -> void:
	var r := global_position - von; r.y = 0; if r.length() < 7. and zustand in [NAH, KREIS]: marke = false; kette = []; warte = maxf(warte, randf_range(.7, 1.4)); v += r.normalized() * 3.; ruckeln(r.normalized(), .3); gest = "g_angst"; gestD = randf_range(.9, 1.5); gestT = gestD; gestAb = sp.zeit + randf_range(5., 10.)
# Wer neben einem Toten steht, zuckt zusammen
func erschrick(von: Vector3) -> void:
	var r := global_position - von; r.y = 0; if r.length() < 4.5 and zustand in [NAH, KREIS]: ruckeln(r.normalized(), .22); v += r.normalized() * 1.6
