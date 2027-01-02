class_name Ninja extends Koerper
enum {FREI, HIEB, SPRUNG, IAI, WEH, TOT, PARADE, FINAL, WACHE, WANK, TRINK, SZENE, WANDEL}
const LAUF := 5.3; const LEBEN := 5; const TINTE := 3.; const FENSTER := .2; const FLASCHEN := 3
var waffe := "katana"; var form := 0; var W: Dictionary = Werk.WAFFEN["katana"]; var links := MeshInstance3D.new(); var wachs := false; var rauschT := 0.; var ausDash := false; var sturm := false; var dashF := 1.; var linksB := Basis(); var strang := Strang.new()
var innen := 0.; var innenT := 0.; var wacheT := 9.; var fenster := FENSTER; var gelungen := false; var ladung := 0; var flaschen := FLASCHEN; var maxFlaschen := FLASCHEN; var getrunken := false; var geblockt_n := 0
var sp: Spiel; var zustand := FREI; var t := 0.; var v := Vector3.ZERO; var yaw := 0.; var phase := 0.; var lauf := 0.; var start := PackedFloat32Array(); var schlag := {}; var kombo := 0; var getroffen := false
var puffer := ""; var pufferT := 0.; var ziel := Vector3.FORWARD; var leben := LEBEN; var tinte := 1.; var unverwundbar := 0.; var sperre := 0.; var schal := Schal.new(); var haar := Schal.new(); var geister: Array[Dictionary] = []; var geistT := 0.; var fussp := 0; var nassT := 0.; var mische := 0.; var iaiVon := Vector3.ZERO; var iaiZu := Vector3.ZERO; var iaiG: Samurai; var iaiS := 0.; var hiebe := 0; var dashs := 0; var dashRuhe := 0.; var dashHit: Array = []; var maxLeben := LEBEN; var maxTinte := TINTE; var geladen := false; var tempo := 1.; var erlitten := 0
var paradeU := -9.; var luftig := false; var letzter := -9.; var pariertT := -1.; var parT := .26; var parArt := "hoch"; var paraden := 0; var opfer: Samurai; var fin := {}; var finI := 0; var finVon := Vector3.ZERO; var finO := Vector3.ZERO; var finGross := false; var finisher := 0; var finAb := false

func _ready() -> void: Posen.bereite(); bau("leib_ninja", "hut_kasa"); links.material_override = material(); links.visible = false; add_child(links); add_child(strang); add_child(geist); haar.haar = true; haar.laenge = [.92, .74]; add_child(haar); add_child(schal); stelle(Posen.ninja["ruhe"]); setze("glut", Vector3(.05, 1., .62)); farbe()
var geist := Gefolge.new()
var wandelArt := ""
var kostuem: Array = []      # in den Erinnerungen steckt er in einer fremden Gestalt: [Leib, Kopf, Waffe, Groesse, Akzent, Glut]
func farbe() -> void:
	schal.visible = kostuem.is_empty(); haar.visible = schal.visible and not haar.kahl; scale = Vector3.ONE * (1. if schal.visible else float(kostuem[3]))
	if not schal.visible: gewand(kostuem[0], kostuem[1]); setze("akzent", kostuem[4]); setze("tuch", 0.); geist.zeige("kein", Werk.schal); return
	if Tracht.daemon: scale = Vector3.ONE * 1.15; gewand("leib_daemon", "hut_daemon"); haar.kahl = true; haar.visible = false; for k: Koerper in [self]: k.setze("akzent", Vector3(.8, .015, .03)); k.setze("tuch", 0.); k.setze("glut", Vector3(1.5, .12, .05)); schal.set_instance_shader_parameter("akzent", Vector3(.8, .015, .03)); schal.set_instance_shader_parameter("tuch", 0.); geist.zeige("kein", Werk.schal)
	if Tracht.daemon: return
	setze("glut", Vector3(.05, 1., .62)); schwert.visible = true; Tracht.kleide(self, schal, haar, Tracht.jetzt()); geist.zeige(Tracht.an["geist"], Werk.schal)
func setze(n: String, w: Variant) -> void: super(n, w); if links.mesh != null: links.set_instance_shader_parameter(n, w)
# Waffe wechseln: Netz, zweite Klinge und alle Schlagwerte aus Werk.WAFFEN
func ruestung(w: String) -> void:
	waffe = w; form = 0 if sp == null else (int(sp.argumente["form"]) if sp.argumente.has("form") else (int(Uebung.w["form"]) if sp.uebung and sp.lauf != null and sp.lauf.ring != null else (0 if sp.lauf != null and sp.lauf.modus in ["tag", "woche"] else Werk.form(w)))); W = sp.umbau.werte(w) if sp != null else Werk.WAFFEN[w]; schwert.mesh = Modell.netz(_netz_n(), Modell.lade(_netz_n())); links.mesh = schwert.mesh if W["zwei"] else null; links.visible = W["zwei"]; if sp != null: sp.zweit.binde(self)
	farbe(); setze("glut", Vector3(.05, 1., .62) if kostuem.is_empty() else kostuem[5]); kombo = 0
func _netz_n() -> String: return W["netz"] if Modell.gibt(W["netz"]) else "katana"
func folge_() -> Array: return Formen.DAEMON if sp != null and sp.blutkunst.form else W["folge"]
func schluss() -> bool: return kombo == folge_().size()
func neu_anfang() -> void: kostuem = []; wandelArt = ""; zustand = FREI; maxLeben = LEBEN; maxTinte = TINTE; leben = LEBEN; tinte = 1.; geladen = false; visible = true; position = Vector3.ZERO; dashs = 0; v = Vector3.ZERO; yaw = 0; kombo = 0; schal.rot = 0; schal.fuss = Vector3.INF; setze("blut", 0.); unverwundbar = 1.; puffer = ""; opfer = null; paraden = 0; finisher = 0; innen = 0.; innenT = 0.; wacheT = 9.; gelungen = false; maxFlaschen = 1 if Woche.schwur(sp.lauf, "durst") else FLASCHEN; flaschen = maxFlaschen; geblockt_n = 0; wachs = false; rauschT = 0.; ausDash = false; ruestung(Werk.waffe if not sp.pruefung else sp.argumente.get("waffe", "katana"))
static func richt(w: float) -> Vector3: return Vector3(-sin(w), 0, -cos(w))
static func winkel(r: Vector3) -> float: return atan2(-r.x, -r.z)

func druecke(a: String) -> void:
	if sp.ninja != self and sp.koop.an: var war := sp.koop.als(self); druecke(a); sp.koop.als(war); return
	if sp.lauf.gedenken != null and sp.lauf.gedenken.druck(a): return
	sp.raetsel.druck(a)
	match a:
		"hieb": if zustand in [FREI, HIEB, PARADE, WACHE] and vollstrecke(): return
		"wache":
			if sp.lauf.ring != null: sp.lauf.ring.gedrueckt()
			# Volles Fenster nur fuer den, der nicht haemmert. Eine gelungene Parade macht es wieder frei
			var ab := sp.uhr - letzter; letzter = sp.uhr; fenster = FENSTER * float(W["fenster"]) * (1.3 + .2 * sp.hat("geduld") if sp.hat("geduld") > 0 else 1.) * float([1., 1.5, 2.2][int(Einst.w["hilf_fenster"])]) * (.67 if sp.hat("f_blind") > 0 else 1.) * (1. + .01 * Netsuke.wert(sp.lauf, "heron") + .01 * Koennen.w(sp.lauf, "ruhig")) * (.75 if Woche.schwur(sp.lauf, "stumpf") else 1.) if ab > .28 or gelungen else 0.; gelungen = false; wacheT = 0.
			if zustand in [FREI, HIEB, PARADE, WACHE, TRINK] or (zustand == SPRUNG and t > .15): _wache(); return
	puffer = a; pufferT = .3
func _wache() -> void:
	_merke(); zustand = WACHE; t = 0; puffer = ""; kombo = 0; var g := sp.drohend(self, 1.2); if g == null: g = sp.naechster(self, 5.5)
	if g != null:
		var d := g.global_position - global_position; d.y = 0; ziel = d.normalized(); yaw = winkel(ziel)
		if g.art.has("kipp"): parArt = "hoch" if float(g.art["kipp"]) > 45. else "quer"
	else: ziel = richt(yaw)
	sp.klang.spiel("hieb1", global_position, -17., 1.4)
# Was wird aus dem Schlag von g?  0 trifft, 1 geblockt (innerer Schaden), 2 pariert
func wehrt(g: Samurai) -> int:
	if sp.ninja != self and sp.koop.an: var war := sp.koop.als(self); var r_ := wehrt(g); sp.koop.als(war); return r_
	var d := g.global_position - global_position; d.y = 0; d = d.normalized()
	if sp.umbau.begegnet(self, g): return 2
	if zustand not in [WACHE, PARADE] or richt(yaw).dot(d) < -.1 or g.gefaehrlich(): return 0
	return 2 if wacheT <= fenster or sp.hof.haelt() else 1
func pariert(g: Samurai) -> void:
	if sp.ninja != self and sp.koop.an: var war := sp.koop.als(self); pariert(g); sp.koop.als(war); return
	var d := g.global_position - global_position; d.y = 0; ziel = d.normalized(); yaw = winkel(ziel); parArt = "hoch" if float(g.art["kipp"]) > 45. else "quer"
	_merke(); zustand = PARADE; t = 0; pariertT = 0.; gelungen = true; unverwundbar = .1; v = -ziel * 2.6; paraden += 1; paradeU = sp.uhr; sp.blutkunst.lade(.022); if Woche.hat(sp.lauf, "wache"): tinte = minf(tinte + 1., maxTinte)
	Waffenprobe.zaehl(sp, "parade"); Waffenprobe.blinke(self, "antwort"); sp.parade(self, g); sp.konter.pariert(g); Koennen.pariert(self); if sp.lauf.ring != null: sp.lauf.ring.pariert(wacheT, fenster)
func geblockt(g: Samurai) -> void:
	if sp.ninja != self and sp.koop.an: var war := sp.koop.als(self); geblockt(g); sp.koop.als(war); return
	var d := g.global_position - global_position; d.y = 0; ziel = d.normalized(); yaw = winkel(ziel); geblockt_n += 1; unverwundbar = .06; v = -ziel * 4.; ruckeln(-ziel, .7); innenT = 1.6; innen += (1.3 if g.helm else 1.) * maxf(.15, 1. - .3 * sp.hat("fels") - .01 * Koennen.w(sp.lauf, "weich")); sp.block_klang(self, g); sp.platz.block(g); if sp.lauf.ring != null: sp.lauf.ring.geblockt(wacheT, fenster)
	if innen >= leben: innen = leben * .6; _merke(); zustand = WANK; t = 0; v = -ziel * 6.; puffer = ""; sp.ninja_gebrochen()
# Eigener Schlag vom Gegner abgelenkt: kurz aus dem Tritt
func abgelenkt(d: Vector3) -> void: _merke(); zustand = WACHE; t = -.02; wacheT = 9.; puffer = ""; kombo = 0; v = -d * 4.5; ruckeln(-d, .9); innen = minf(innen + .4, leben * .9); innenT = 1.2
# Offener Gegner in Reichweite: Finisher
func vollstrecke() -> bool:
	var g := sp.offener(self); if g == null: return false
	var d := g.global_position - global_position; d.y = 0; ziel = d.normalized() if d.length() > .05 else richt(yaw); var hinten := richt(g.yaw).dot(ziel) > .45
	sp.naechstesOpfer = g; fin = sp.waehle_finisher(hinten, g.helm); opfer = g; if W["zwei"]: dashs = 0
	if sp.hat("rausch") > 0 or Koennen.w(sp.lauf, "schwung") > 0: rauschT = 5.
	finI = 0; finVon = global_position; finO = g.global_position; finAb = false; _merke(); zustand = FINAL; t = 0; yaw = winkel(ziel); puffer = ""; kombo = 0; unverwundbar = 9.; finisher += 1; Waffenprobe.zaehl(sp, "finisher"); if g.boss and g.punkte == 1 or g is Maler and g.punkte == 2: Waffenprobe.zaehl(sp, "meister")
	sp.koop.binde(g, self); g.stell_dich(ziel, hinten, fin); finGross = sp.finisher_beginn(self, g); gross_ = finGross
	sp.koop.duett(self, g); return true
# Zu zweit: derselbe Finisher von der Gegenseite, siehe Koop.duett
var gross_ := false
func stimm_ein(n: Ninja) -> void:
	_merke(); fin = n.fin.duplicate(); fin["ablauf"] = []; opfer = n.opfer; finI = 0; finVon = global_position; finO = n.finO; finAb = false; ziel = -n.ziel; yaw = winkel(ziel); zustand = FINAL; t = 0.; puffer = ""; kombo = 0; unverwundbar = 9.; gross_ = false
func _final(dt: float, e: Vector3) -> void:
	if fin.has("weg"): var da := t < float(fin["weg"][0]) or t > float(fin["weg"][1]); visible = da
	var W: Array = fin["W"]; var q := Vector3(-ziel.z, 0, ziel.x); var o := finO + ziel * Finisher.spur(W, t, 1) + q * Finisher.spur(W, t, 2); var u := smoothstep(0., .1, t); o = finVon.lerp(o, u); var y := Finisher.spur(W, t, 3); o = sp.halte(o, .3); v = ((o - Vector3(position.x, 0, position.z)) / maxf(dt, .001)).limit_length(16.); position = o + Vector3(0, y + sp.meer.hoehe(o), 0); if v.length() > 11.: geistT -= dt; if geistT <= 0.: geistT = .02; _geist()
	var A: Array = fin["ablauf"]
	while finI < A.size() and t >= float(A[finI][0]): sp.finisher_schritt(self, A[finI][1], A[finI][2]); finAb = finAb or A[finI][1] == "schnitt"; finI += 1
	if finAb and t > float(fin["schnitt"]) + .26 and puffer != "": position.y = 0; unverwundbar = .35; _puffer(e)
	elif t > float(fin["ende"]): position.y = 0; unverwundbar = .35; _frei()

# Auftritt ohne Steuerung, siehe Szenen. o ist der Ort, auf den er schaut
var sz := {}; var szI := 0; var szO := Vector3.ZERO
func spiele(n: String, o: Vector3) -> void:
	if zustand in [TOT, FINAL]: return
	Szenen.bereite(); sz = Szenen.alle[n]; szI = 0; szO = o; _merke(); finVon = Vector3(position.x, 0, position.z); zustand = SZENE; t = 0.; puffer = ""; kombo = 0; v = Vector3.ZERO; unverwundbar = maxf(unverwundbar, float(sz["ende"]) + .2)
func _szene(dt: float) -> void:
	var W_: Array = sz["W"]; var t0: float = W_[0][0]; var o := Vector3(Finisher.spur(W_, t, 1), 0, Finisher.spur(W_, t, 2)); var y := Finisher.spur(W_, t, 3); if t < t0: o = finVon.lerp(o, smoothstep(0., t0, t)); y = 0.
	o = sp.halte(o, .35); v = ((o - Vector3(position.x, 0, position.z)) / maxf(dt, .001)).limit_length(12.); position = o + Vector3(0, y + sp.meer.hoehe(o), 0); rotation.x = 0.
	if sz.has("salto"): var S: Array = sz["salto"]; var w := clampf((t - float(S[0])) / (float(S[1]) - float(S[0])), 0., 1.); rotation.x = TAU * float(S[2]) * smoothstep(0., 1., w) if w < 1. else 0.
	var r := szO - position; r.y = 0.; if r.length() > .3: yaw = lerp_angle(yaw, winkel(r), 1. - exp(-dt * 14.))
	if y > .3: geistT -= dt; if geistT <= 0.: geistT = .05; _geist()
	for k: Array in sz.get("K", []): if t >= float(k[0]) and t - dt < float(k[0]): sp.klang.spiel(k[1], position, float(k[2]), float(k[3]))
	for k: Array in sz.get("R", []): if t >= float(k[0]) and t - dt < float(k[0]): sp.druckwelle(o, float(k[1]), Vector3.ONE * .12, .4, true); sp.ruettel = maxf(sp.ruettel, .35)
	for k: Array in sz.get("S", []): if t >= float(k[0]) and t - dt < float(k[0]): sp.blut.stoss(o + Vector3(0, .12, 0), Vector3.ZERO, float(k[1]) * 1.5, false, .35)
	if t >= float(sz["ende"]): position.y = 0.; rotation.x = 0.; unverwundbar = .4; _frei()

func _process(dt: float) -> void:
	var e := sp.eingabe(); pufferT -= dt / maxf(Engine.time_scale, .05); unverwundbar -= dt; sperre -= dt; rauschT -= dt; tempo = float(W["tempo"]) * (float(schlag.get("tempo", 1.)) if zustand == HIEB else 1.) * (1. + .12 * sp.hat("eile")) * sp.blutkunst.eile() * (1. + .3 * sp.hat("rausch") + .01 * Koennen.w(sp.lauf, "schwung") if rauschT > 0. else 1.) * sp.umbau.tempo(self) * sp.schliff.tempo() * (1. + .1 * sp.hat("w_siegel") if sp.platz.wind > 0. else 1.); t += dt * (tempo if zustand == HIEB else 1.)
	if zustand != SPRUNG: dashRuhe -= dt; if dashRuhe <= 0.: dashs = 0
	if pufferT <= 0: puffer = ""
	var q := PackedFloat32Array(); var P := Posen.ninja
	match zustand:
		FREI:
			_puffer(e); v = v.lerp(e * LAUF * sp.blutkunst.eile() * (1. if sp.lauf.gedenken == null else sp.lauf.gedenken.tempo()) * (1. + .01 * Koennen.w(sp.lauf, "fuss")) * (1.25 if sp.hat("spur") > 0 and sp.blut.nass(global_position) else 1.) * (1.3 if sp.platz.wind > 0. else 1.) * sp.meer.bremse(global_position), 1. - exp(-dt * 11.))
			if sp.zweit.zielt() and sp.zweit.gilt(): yaw = lerp_angle(yaw, winkel(sp.zweit.ziel), 1. - exp(-dt * 26.))
			elif e.length() > .1: yaw = lerp_angle(yaw, winkel(e), 1. - exp(-dt * 14.))
		HIEB:
			var s := schlag; var u := (t - float(s["von"])) / (float(s["bis"]) - float(s["von"])); v = ziel * (float(s["schritt"]) * sp.schrittmass / (float(s["bis"]) - float(s["von"]))) if u > 0 and u < 1 else v * exp(-dt * 18.)
			yaw = lerp_angle(yaw, winkel(ziel), 1. - exp(-dt * 45.))
			if not getroffen and t >= float(s["treffer"]): getroffen = true; sp.ninja_trifft(self, s)
			if t > float(s["kette"]): _puffer(e); if zustand == HIEB and e.length() > .3 and t > float(s["kette"]) + .08: _frei()
			if zustand == HIEB and t > float(s["ende"]): _frei()
		WACHE:
			v = v.lerp(e * LAUF * .42, 1. - exp(-dt * 12.)); var g := sp.naechster(self, 5.5); if g != null: var d := g.global_position - global_position; d.y = 0; ziel = d.normalized()
			elif e.length() > .1: ziel = e.normalized()
			yaw = lerp_angle(yaw, winkel(ziel), 1. - exp(-dt * 26.)); var dr := sp.drohend(self, .7); if dr != null: parArt = "hoch" if float(dr.art["kipp"]) > 45. else "quer"
			_puffer(e); if zustand == WACHE and not sp.haelt() and t > .2: _frei()
		WANK:
			v *= exp(-dt * 6.); if t > 1.05: _frei()
		TRINK:
			v = v.lerp(e * LAUF * .3, 1. - exp(-dt * 10.)); if t > .5 and not getrunken: getrunken = true; flaschen -= 1; sp.anzeige.gelernt("trank"); leben = mini(leben + 2, maxLeben); sp.lauf.getrunken = true; if sp.hat("quelle") > 0: tinte = maxTinte
			if t > .5 and t - dt <= .5: setze("blut", .55 * (1. - float(leben) / maxLeben)); sp.klang.spiel("platsch", global_position, -8., 1.5); sp.klang.spiel("ting", global_position, -6., .8)
			if t > .8: _frei()
		SPRUNG:
			var u := t / .25; v = ziel * (15. * dashF * (1. - u * u * .8)); geistT -= dt
			if geistT <= 0: geistT = .028; _geist()
			sp.dash_schnitt(self)
			if t > .15: _puffer(e)
			if zustand == SPRUNG and t > .25: _frei()
		IAI:
			if t < .16:      # zielt bis zum Absprung mit, damit er auch einen Laufenden durchquert
				v *= exp(-dt * 20.); iaiVon = position; if is_instance_valid(iaiG) and iaiG.lebt(): iaiZu = sp.iai_ziel(self, iaiG)
				if iaiZu.distance_to(iaiVon) > .1: ziel = (iaiZu - iaiVon).normalized(); yaw = winkel(ziel)
			elif not getroffen:      # fester Weg statt Tempo mal Zeit: er kommt immer hinter dem Gegner an
				v = Vector3.ZERO; var u := clampf((t - .16) / .06, 0., 1.)
				while iaiS < u: position = iaiVon.lerp(iaiZu, iaiS); global_position = position; rotation.y = yaw; _geist(); iaiS += .18
				position = iaiVon.lerp(iaiZu, u); if u >= 1.: getroffen = true; sp.iai_schnitt(self, iaiVon, iaiZu, iaiG if is_instance_valid(iaiG) else null)      # das Ziel kann im selben Augenblick verschwunden sein
			else: v = Vector3.ZERO
			if t > .36: _puffer(e)
			if zustand == IAI and t > .62: _frei()
		WEH:
			v *= exp(-dt * 7.); if t > .2: _puffer(e)
			if zustand == WEH and t > .36: _frei()
		PARADE:
			v *= exp(-dt * 9.); yaw = lerp_angle(yaw, winkel(ziel), 1. - exp(-dt * 40.)); pariertT += dt
			if pariertT > .06: _puffer(e)
			if zustand == PARADE and t > .3: _merke(); t = 0.; zustand = WACHE if sp.haelt() else FREI; mische = 1.
		WANDEL when wandelArt == "flut":
			v *= exp(-dt * 14.); position.y = .9 * sin(PI * clampf((t - .1) / .24, 0., 1.)); if t >= .34 and t - dt < .34: sp.blutkunst.flute()
			if t > .8: position.y = 0.; wandelArt = ""; _frei()
		WANDEL:
			v *= exp(-dt * 14.); if t >= .62 and t - dt < .62: sp.blutkunst.bricht_aus()
			if t > Blutkunst.WANDEL: _frei()
		FINAL: _final(dt, e)
		SZENE: _szene(dt)
		TOT: v *= exp(-dt * 6.)
	wacheT += dt; innenT -= dt; if innenT <= 0.: innen = maxf(0., innen - dt * .55)      # innerer Schaden erholt sich von selbst
	if zustand not in [FINAL, SZENE] and not (zustand == IAI and t >= .16 and not getroffen): position = sp.halte(position + v * dt, .35)
	lauf = move_toward(lauf, clampf(v.length() / LAUF, 0, 1) if zustand in [FREI, SZENE] else 0., dt * 7.); rotation.y = yaw - sp.umbau.dreh()
	if zustand == HIEB and schlag.has("hoch"): luftig = true; position.y = float(schlag["hoch"]) * sin(PI * clampf((t - .08) / .36, 0., 1.)); geistT -= dt
	elif luftig and zustand not in [SZENE, FINAL]: luftig = false; position.y = 0.
	if sp.meer.an and zustand not in [FINAL, SZENE, TOT]: position.y = sp.meer.hoehe(global_position) + (position.y if luftig or zustand == WANDEL else 0.)
	if luftig and position.y > .2 and geistT <= 0.: geistT = .045; _geist()
	if zustand != SZENE: rotation.x = 0.
	elif rotation.x != 0.: position += Vector3(0, .95, 0) - basis * Vector3(0, .95, 0)
	# Haltung
	var schr := 1.75 if not Bewegung.an else Bewegung.RUNDE * .5; phase = fposmod(phase + v.length() * dt / (schr * 2.), 1.) if zustand in [FREI, WACHE, SZENE] else phase
	var at := sin(sp.zeit * 2.4); var ruhe := Posen.h(P["ruhe"], {"HY": -.17 + at * .018, "BN": 8. + at * 2.6, "GH": -.32 + at * .02, "HX": sin(sp.zeit * 1.1) * .025, "HR": sin(sp.zeit * 1.1) * 2.2, "KW": sin(sp.zeit * .7) * 7., "KS": -12. + sin(sp.zeit * 1.7) * 3.}); var gang_ := ruhe
	if lauf > .01 and Bewegung.an: gang_ = Bewegung.misch(ruhe, Bewegung.lauf(phase, P["lauf"]), smoothstep(0., .6, lauf))
	elif lauf > .01: gang_ = Posen.misch(ruhe, Koerper.gang(P["lauf"], phase, Vector3(0, 0, -1), schr * .62, .3, .42), smoothstep(0., .6, lauf))
	gang_ = _geste(dt, gang_); if sp.blutkunst.form: sp.blutkunst.haltung(self, gang_)
	match zustand:
		HIEB:
			q = _spiel(schlag["name"]) if Bewegung.an and not schlag.has("hand") else Posen.ablauf(start, schlag["keys"], t); var ka: float = schlag["kette"]; if t > ka + .1: var qq := q.duplicate(); qq[Posen.DR] = fposmod(qq[Posen.DR] + 90., 360.) - 90.; q = Posen.misch(qq, gang_, smoothstep(ka + .1, float(schlag["ende"]), t)) if not Bewegung.an else Bewegung.misch(qq, gang_, smoothstep(ka + .1, float(schlag["ende"]), t))
		SPRUNG: q = Posen.misch(start, P["sprung"], clampf(t / .05, 0, 1))
		IAI when Bewegung.an: q = _spiel("iai")
		WEH when Bewegung.an: q = _spiel("weh", .05)
		TOT when Bewegung.an: q = _spiel("tot", .1)
		IAI: q = Posen.misch(start, P["iai0"], clampf(t / .09, 0, 1)) if t < .17 else Posen.misch(P["iai0"], P["iai1"], clampf((t - .17) / .04, 0, 1)) if t < .52 else Posen.misch(P["iai1"], P["iai2"], smoothstep(.52, .62, t))
		WEH: q = Posen.misch(start, P["weh"], clampf(t / .06, 0, 1))
		WACHE:
			q = Posen.misch(start, P["par_" + parArt], clampf(t / .05, 0, 1)); var te := v.length(); if te > .3 and Bewegung.an: q = Bewegung.geh(q, phase, (Basis(Vector3.UP, -yaw) * v).normalized(), smoothstep(.2, 1.4, te))
		WANK: q = Posen.misch(start, P["wank"], 1. - (1. - clampf(t / .14, 0, 1)) ** 2); q[Posen.HR] += sin(t * 7.) * 6. * (1. - t); q[Posen.BN] += sin(t * 9.) * 3.
		TRINK: q = Posen.misch(start, P["trink"], smoothstep(0., .22, t)); q = Posen.misch(q, gang_, smoothstep(.6, .8, t))
		PARADE: q = Posen.misch(P["par_" + parArt], P["ab_" + parArt], 1. - (1. - clampf(t / .12, 0, 1)) ** 2)
		WANDEL when wandelArt == "flut": q = Posen.ablauf(start, Formen._keys("d_sturz"), t * 1.06)
		WANDEL: q = Posen.misch(start, P["wandel0"], 1. - (1. - clampf(t / .3, 0., 1.)) ** 3) if t < .6 else Posen.misch(P["wandel0"], P["wandel1"], 1. - (1. - clampf((t - .6) / .12, 0., 1.)) ** 3); q[Posen.KW] += sin(t * 90.) * (2.5 if t < .6 else 1.2); q[Posen.HR] += sin(t * 77.) * 1.2
		FINAL: q = Posen.ablauf(start, fin["N"], t)
		SZENE: q = Szenen.haltung(start, sz["N"], t, gang_)
		TOT: q = Posen.misch(start, P["tot"], ease(clampf(t / .7, 0, 1), .5))
		_: mische = maxf(0., mische - dt / .16); q = (Bewegung.misch(gang_, start, mische * mische) if Bewegung.an else Posen.misch(gang_, start, mische * mische)) if mische > 0 else gang_
	var echt := Bewegung.an and zustand in [HIEB, IAI, WEH, TOT]; kreis = Bewegung.an      # Aufnahmen bringen ihr Nachschwingen mit, die Federn folgen dichter
	if W["zwei"] and zustand not in [FINAL, TRINK, TOT, SZENE]: _zwei(q)
	q = sp.zweit.haltung(self, q, ruhe)
	folge(q, dt, (1. if not Bewegung.an else 1. + 2.2 * lauf) if zustand == FREI and not sp.zweit.zielt() else 4.2 if echt else (2.7 if zustand in [HIEB, IAI, PARADE, FINAL, WACHE, SZENE, WANDEL] or sp.zweit.zielt() else 1.7), v if zustand != FINAL else Vector3.ZERO, (zustand == FREI and lauf > .15 and not sp.zweit.zielt()) or echt); schwert.visible = not (zustand == IAI and t < .16) and (kostuem.is_empty() or kostuem[2] != "") and sp.umbau.klinge.is_empty() and not sp.zweit.spannt() and not (zustand == FINAL and (fin.has("bogen") or fin.has("daemon"))); if W["zwei"]: _links(dt)
	sp.zweit.halte(self); sp.blutkunst.halte(self)
	strang.folge(self, dt, sp.umbau.kreist())
	tuch(dt)
	setze("blitz", 1. if false else 0.); _schritte(); _geister(dt)
func tuch(dt: float) -> void:
	geist.visible = visible and zustand != TOT; geist.folge(global_position, yaw, v, dt, (skel.global_transform * D[KOPF]).origin)
	var hk := skel.global_transform * D[KOPF]; schal.visible = visible and kostuem.is_empty(); schal.folge(hk * Transform3D(Basis(), Vector3(0, -.01, 0)), clampf(sp.kombo / 22., 0, 1), dt); haar.visible = visible and not haar.kahl and kostuem.is_empty(); haar.folge(hk * Transform3D(Basis(), Vector3(0, .1, .0)), 0., dt)

# Steht niemand mehr im Weg, hat der Ninja Zeit fuer sich. Jede Bewegung bricht die Geste sofort ab
var geste := ""; var gesteT := 0.; var stehtT := 0.; var naechste := 3.5
var blick_ := Vector3.ZERO
# Eine Geste auf Wunsch, mit Blick auf einen Ort. Wer losgeht, bricht sie ab
func gebaerde(g: String, hin: Vector3) -> void: geste = g; gesteT = 0.; stehtT = 0.; naechste = 6.; blick_ = hin - global_position; blick_.y = 0.; v = Vector3.ZERO; lauf = 0.
func schlag_ab() -> void: geste = ""; stehtT = -1.; naechste = -.55
func _geste(dt: float, q: PackedFloat32Array) -> PackedFloat32Array:
	if zustand != FREI or lauf > .01 or sp.titelbild or sp.vorbei: geste = ""; stehtT = minf(stehtT, 0.); naechste = naechste if naechste < 0. else 3.5; return q
	stehtT += dt
	if geste == "":
		if stehtT < naechste: return q
		if naechste > 0. and sp.gegner.any(func(g: Variant) -> bool: return is_instance_valid(g) and g.global_position.distance_to(global_position) < 11.): stehtT = 0.; return q
		geste = "ab" if naechste < 0. else "sitz" if stehtT > 15. else ["hut", "nacken", "schulter"].pick_random(); gesteT = 0.; blick_ = Vector3.ZERO; geste = sp.argumente.get("geste", geste); naechste = stehtT + 6. if naechste > 0. else 4.
	var vor := gesteT; gesteT += dt; var G: Array = Posen.gesten[geste]
	if geste == "ab" and vor < .24 and gesteT >= .24: sp.klang.spiel("blink", global_position, -14., .7); if sp.lauf.modus != "werk": sp.blut.spritz(global_transform * (griff + klinge * .9), richt(yaw).rotated(Vector3.UP, -1.2), .35)
	if blick_ != Vector3.ZERO and gesteT < float(G[0]) * .8: yaw = lerp_angle(yaw, winkel(blick_), 1. - exp(-dt * 7.))
	if geste == "koto": for k in 7: if vor < .9 + .4 * k and gesteT >= .9 + .4 * k: sp.klang.spiel("ting", global_position, -19., [1., 1.2, 1.5, 1.35, 1.2, 1.5, 2.][k])
	if geste == "futter":
		for s: float in Posen.STREU: if vor < s and gesteT >= s and is_instance_valid(sp.lauf.atelier): sp.lauf.atelier.streue(global_transform * D[HANDL].origin)
	if gesteT > float(G[0]): geste = ""; return q
	return Posen.misch(q, Posen.ablauf(q, G[1], gesteT), 1. - smoothstep(float(G[0]) - .4, float(G[0]), gesteT))

# Zwei Klingen: die linke Hand spiegelt die rechte, so schneiden beide ueber Kreuz und stehen in der Wache als X
func _zwei(q: PackedFloat32Array) -> void:
	var P := Posen; var w := deg_to_rad(q[P.GW] - (q[P.HW] + q[P.BW]) * .0); var c := Vector3(sin(w) * q[P.GR], q[P.GH], -cos(w) * q[P.GR]); c = eb(q[P.HW], q[P.HN], q[P.HR]).slerp(eb(q[P.BW], q[P.BN], q[P.BR]), .7).inverse() * c
	q[P.ZH] = 0.; q[P.LX] = clampf(c.x, -.62, .3) - .06; q[P.LY] = clampf(c.y, -.6, .5); q[P.LZ] = clampf(-c.z, -.35, .6)
func _links(dt: float) -> void:
	links.visible = schwert.visible; var dr := Basis(Vector3.UP, deg_to_rad(p[Posen.DR])); var l := dr.inverse() * klinge; var y := dr * Vector3(-l.x, l.y, l.z); if zustand in [FINAL, TRINK, SZENE]: y = D[HANDL].basis * Vector3(0, 0, 1)
	var z := dr * Vector3(0, .3, 1); var x := y.cross(z).normalized(); var B := Basis(x, y, x.cross(y)); linksB = linksB.orthonormalized().slerp(B.orthonormalized(), 1. - exp(-dt * 40.)); links.transform = Transform3D(linksB, D[HANDL].origin)

func _frei() -> void:
	if zustand == HIEB and kombo >= 2: Waffenprobe.blinke(self, "pause")
	_merke(); zustand = FREI; t = 0; mische = 1.; kombo = kombo if puffer == "hieb" else kombo; sperre = .35
func _merke() -> void:
	start = p.duplicate(); start[Posen.DR] = fposmod(start[Posen.DR] + 90., 360.) - 90.
	if Bewegung.an: Bewegung.nahe(start, Posen.ninja["ruhe"])
# Aufnahme, zu Beginn aus der letzten Haltung heraus
func _spiel(was: String, ein := .06) -> PackedFloat32Array: return Bewegung.misch(start, Bewegung.hol(was, t), smoothstep(0., ein, t))

func _puffer(e: Vector3) -> void:
	if puffer == "": return
	var a := puffer; puffer = ""; var war := zustand
	match a:
		"hieb":
			if vollstrecke(): return
			if not (war == HIEB or (war == FREI and sperre > 0.)): kombo = 0
			sp.konter.hieb(self)
			var F := folge_(); ausDash = war == SPRUNG; var tk := Waffenprobe.waehle(self, war); sp.umbau.vor_hieb(self, ausDash);
			kombo = kombo % F.size() + 1 if tk == "" else F.size(); var hn: String = tk if tk != "" else F[kombo - 1] if not ausDash else str(W.get("dash", "h2")); if tk != "": sp.anzeige.technik(Waffenprobe._nr)
			_schlage(hn, tk, e, war)
		"sprung":
			var weg_ := sp.konter.dash(self); if weg_ != Vector3.ZERO: e = weg_; dashs = mini(dashs, 0)
			if dashs >= 1 + int(Woche.hat(sp.lauf, "glocken")) + sp.hat("schritt") + sp.hat("m_wind") + Koennen.w(sp.lauf, "luft"): puffer = a; return      # erst Luft holen
			dashs += 1; dashRuhe = .22 * (1. - .01 * Koennen.w(sp.lauf, "atem")); dashHit.clear(); sturm = false; dashF = sp.platz.dash_tempo(self) if weg_ == Vector3.ZERO else weg_.length() / 2.75; sp.dash_beginn(self)
			_merke(); zustand = SPRUNG; t = 0; ziel = e.normalized() if e.length() > .2 else richt(yaw); yaw = winkel(ziel); sp.raetsel.dash(ziel); unverwundbar = .26 * (1. + .01 * Koennen.w(sp.lauf, "schatten")) + sp.platz.dash_schutz(); geistT = 0; kombo = 0; sp.klang.spiel("sprung", global_position, -5.); for i in 9: sp.blut.tropfen(global_position + Vector3(0, .1, 0), -ziel * randf_range(1, 5) + Blut.zufall() * 1.2 + Vector3.UP * 1.5, randf_range(.03, .08), false)
			sp.blut.fleck(global_position, Vector2(1.5, .9), 4 + randi() % 4, atan2(-ziel.z, -ziel.x), .42, 0., false)
		"wache": _wache()
		"trank":
			if flaschen < 1 or leben >= maxLeben: sp.klang.spiel("leer", global_position, -10.); return
			_merke(); zustand = TRINK; t = 0; getrunken = false; kombo = 0; sp.trinkt()
		"iai":
			var g := sp.siegelziel(self, e); if tinte >= 1.: var kg := sp.konter.siegel(self); g = kg if kg != null else g
			if tinte < 1. or g == null: sp.klang.spiel("leer", global_position, -10.); return
			ladung = floori(tinte + .01); tinte -= ladung; if randf() < .01 * Koennen.w(sp.lauf, "echo"): tinte += ladung
			if sp.hat("m_siegel") > 0 and ladung > 1: tinte += 1.
			_merke(); zustand = IAI; t = 0; getroffen = false; ziel = g.global_position - global_position; ziel.y = 0; ziel = ziel.normalized(); iaiG = g; iaiS = 0.; iaiZu = sp.iai_ziel(self, g); yaw = winkel(ziel); unverwundbar = .6; iaiVon = global_position; sp.anzeige.gelernt("siegel"); sp.iai_beginn(self); kombo = 0

# Der Hieb selbst: hn heisst die Bewegung, tk die Technik, falls es eine ist
func _schlage(hn: String, tk: String, e: Vector3, war: int) -> void:
	_merke()
	if tk != "" and tk.ends_with("1"): unverwundbar = maxf(unverwundbar, .34)
	tempo /= float(schlag.get("tempo", 1.)) if war == HIEB else 1.; schlag = Formen.hol(hn); tempo *= float(schlag.get("tempo", 1.))
	for x: String in ["radius", "breite", "gerade"]: if schlag.has(x): schlag[x] = float(schlag[x]) * float(W["weite"])
	schlag["schaden"] = float(schlag["schaden"]) * float(W["schaden"]); schlag["wucht"] = float(schlag["wucht"]) * float(W["wucht"]); if ausDash: schlag["schritt"] = 2.1; schlag["schaden"] = float(schlag["schaden"]) * 1.4 * (1. + .5 * sp.hat("stoss")); schlag["wucht"] = float(schlag["wucht"]) * 1.4
	if waffe == "kusarigama" and not ausDash and tk == "": schlag["schritt"] = float(schlag["schritt"]) * .22      # die Kette geht hin, nicht der Ninja
	schlag["schaden"] = float(schlag["schaden"]) * sp.umbau.staerke(ausDash) * Koennen.schaden(self); schlag["wucht"] = float(schlag["wucht"]) * (1. + .01 * Koennen.w(sp.lauf, "gewicht")); if ausDash and sp.hat("u_stoss") > 0: schlag["schritt"] = 2.9
	zustand = HIEB; t = 0; getroffen = false; hiebe += 1; ziel = sp.zielrichtung(self, e); sp.raetsel.hieb(ziel)
	var b := Basis(Vector3.UP, winkel(ziel)) * Basis(Vector3.BACK, deg_to_rad(float(schlag["kipp"])))
	sp.klang.spiel("wirbel" if schluss() or ausDash else "hieb%d" % (randi() % 3), global_position, -4., {"katana": 1., "nodachi": .76, "kodachi": 1.25, "kusarigama": .9, "faecher": 1.45, "pinsel": .7}[waffe]); var rw := sp.reichweite(); sp.nach((float(schlag["treffer"]) - .035) / tempo, func() -> void:
		if zustand == HIEB: sp.strich = Hieb.neu(sp, self, b, float(schlag["hoehe"]), float(schlag["w0"]), float(schlag["w1"]), float(schlag["radius"]) * rw, float(schlag["breite"]) * .6, .38 if schluss() else .28, float(schlag.get("gerade", 0.)) * rw); if ausDash: sp.strich.faerbe(Vector3(.75, .9, 1.))
		if zustand == HIEB and schlag.has("krallen"): sp.blutkunst.krallen(self, schlag, rw))

func treffer(von: Vector3, schaden := 1) -> bool:
	if sp.ninja != self and sp.koop.an: var war := sp.koop.als(self); var r_ := treffer(von, schaden); sp.koop.als(war); return r_
	if zustand == TOT or sp.unsterblich: return false
	if unverwundbar > 0:
		if zustand == SPRUNG: sp.knapp()
		return false
	if sp.umbau.steht(self, schaden): return false
	if sp.blutkunst.faengt(schaden): return true
	if schaden > 0 and sp.hat("g_flut") > 0: sp.meer.ringsum()
	sp.taeter = Chronik.taeter(sp, von); var wars := Chronik.wer(sp, von); if sp.glut != null and sp.uhr - sp.glut.traf < .05 or sp.uhr - sp.meer.traf < .05: wars = null
	if sp.lauf.ring != null: sp.lauf.ring.getroffen(schaden > 1); schaden = schaden if int(Uebung.w["wund"]) == 1 else 0
	sp.lauf.bossOhne = false; schaden += int(Woche.schwur(sp.lauf, "gnadenlos")) + sp.hat("f_schwur"); schaden += clampi(floori(innen), 0, maxi(0, leben - schaden - 1))
	if not wachs and schaden > 0 and sp.ruhige_hand() > 0. and sp.faengt_ab(): schaden = 0
	if wachs: wachs = false; schaden = 0; sp.druckwelle(global_position + Vector3(0, 1.1, 0), 1.1, Vector3(1., .8, .5), .4)
	Statistik.traf(sp, schaden); innen = 0.; leben -= schaden; erlitten += 1; if leben <= 0 and sp.rette(): leben = mini(sp.rettet, maxLeben)
	var r := (global_position - von); r.y = 0; r = r.normalized(); _merke(); v = r * 7.; t = 0; unverwundbar = .7 * (1. + .01 * Koennen.w(sp.lauf, "narbe")); Koennen.fuenf = 0; sp.blut.spritz(global_position + Vector3(0, 1.15, 0), r, .7); setze("blut", .55 * (1. - float(leben) / maxLeben)); sp.ninja_verletzt(); if leben > 0: sp.beiname.verletzt(von)
	if leben <= 0:
		leben = 0; zustand = TOT
		if not sp.koop.faellt(self): sp.beiname.besiegt_von(wars); sp.ninja_tot(r)
	else: zustand = WEH; yaw = winkel(-r)
	return true

func _schritte() -> void:
	if zustand != FREI or lauf < .4: return
	var f := int(phase * 2.)
	if f != fussp: fussp = f; sp.schritt(self, f, 1.)
func _geist() -> void:
	var g: Dictionary
	if geister.size() < 9:
		var s := Skeleton3D.new(); for i in J.size(): s.add_bone(str(i)); s.set_bone_rest(i, Transform3D(Basis(), J[i]))
		var n := MeshInstance3D.new(); n.mesh = netz.mesh; n.skin = s.create_skin_from_rest_transforms(); n.material_override = Bilder.stoff("schemen", 1, {"rausch": Bilder.hol("rausch")}); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s.add_child(n); n.skeleton = NodePath(".."); sp.add_child(s); g = {"s": s, "n": n, "r": 0.}
	else: g = geister.pop_front()
	geister.append(g); g["r"] = .8; g["s"].global_transform = global_transform; g["s"].visible = true
	for i in D.size(): g["s"].set_bone_pose_position(i, D[i].origin); g["s"].set_bone_pose_rotation(i, D[i].basis.get_rotation_quaternion())
func _geister(dt: float) -> void:
	for g in geister: g["r"] = maxf(0., g["r"] - dt * 2.6); g["n"].set_instance_shader_parameter("rest", g["r"]); g["s"].visible = g["r"] > 0.
