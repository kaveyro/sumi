class_name Koop
# Zu zweit: die zweite Person spielt den Schatten des Ninja. Beide sind volle Figuren mit eigener Parade, eigenem Konter, eigener Waffe und eigener Zweitwaffe.
# Der Rest des Spiels kennt nur sp.ninja. Solange der Schatten oder ein Gegner, der es auf ihn abgesehen hat, an der Reihe ist, steht dort der Schatten (als).
# Reihenfolge je Bild: Spiel, Ninja, seine Gegner (0) | Weiche hin (9), Schatten (10), dessen Gegner (11) | Weiche zurueck (19)
class Weiche extends Node:
	var f: Callable
	func _process(dt: float) -> void: f.call(dt)
const LEGENDE := 1.7; const HEBT := 1.9; const LEINE := 15.
var sp: Spiel; var an := false; var wartet := false; var geraet := -1; var haupt: Ninja; var b: Bruder
var konter: Konter; var umbau: Umbau; var schliff: Schliff; var meisterw: Meisterwaffe; var zweit: Zweit; var stick := true; var wacheAn := false; var form := false; var drin := false
var weichen: Array[Weiche] = []; var ziele := {}; var wahlT := 0.; var hebt := 0.; var hebtS := 0.; var alt := {}; var duo := {}; var duette := 0; var gehoben := 0; var gefallen := 0
func _init(s: Spiel) -> void: sp = s

# ---- Dazukommen und gehen
func schalte() -> void:
	if an: geh()
	else: wartet = not wartet and erlaubt()
func erlaubt() -> bool: return sp.lauf != null and sp.lauf.modus not in ["lehre", "erinnerung"]
func komm(g: int) -> void:
	wartet = false; if an: return
	geraet = g; haupt = sp.ninja; konter = Konter.new(sp); umbau = Umbau.new(sp); schliff = Schliff.new(sp); meisterw = Meisterwaffe.new(sp); zweit = Zweit.new(sp); stick = true; wacheAn = false; form = false; drin = false; ziele = {}
	b = Bruder.new(); b.sp = sp; b.process_priority = 10; an = true; sp.add_child(b)
	for x: Array in [[9, _hin], [19, _zurueck]]: var w := Weiche.new(); w.process_priority = x[0]; w.f = x[1]; w.process_mode = Node.PROCESS_MODE_PAUSABLE if x[0] == 9 else Node.PROCESS_MODE_ALWAYS; sp.add_child(w); weichen.append(w)
	Tasten.zweiter = g; Tasten.bau(); _auf(); sp.klang.spiel("zieh", b.global_position, -3.); sp.druckwelle(b.global_position, 1.6, Vector3.ONE * .9, .5, true)
func geh() -> void:
	wartet = false; if not an: return
	heim(); an = false; if netz: netz = false; ruft = false; offen.clear(); if OS.has_feature("web"): JavaScriptBridge.eval("MIT.trenne()")
	stab = Vector2.ZERO; for g: Variant in sp.gegner: if is_instance_valid(g): (g as Node).process_priority = 0
	for w in weichen: w.queue_free()
	weichen.clear(); zweit.neu(); b.raeum(); b.queue_free(); b = null; geraet = -1; Tasten.zweiter = -1; Tasten.bau(); ziele = {}; duo = {}
	if haupt.zustand == Ninja.TOT and not sp.vorbei: _erhebt(haupt, 1)
func _auf() -> void: var a := als(b); b.neu_anfang(); als(a); raum()
# Neuer Raum: er steht neben ihm, und wer gefallen war, steht wieder
func raum() -> void:
	if not an: return
	heim(); for n in beide(): if n.zustand == Ninja.TOT and not sp.vorbei: _erhebt(n, 1)
	b.position = sp.halte(haupt.position + (Vector3(-1.4, 0, .4) if sp.schauplatz == "werkstatt" else Vector3(1.5, 0, .5)), .5); b.yaw = haupt.yaw; b.v = Vector3.ZERO; b.schal.fuss = Vector3.INF; b.unverwundbar = 1.; hebt = 0.; ziele = {}; duo = {}; zweit.neu(); alt = {}
func neu() -> void: if an: heim(); _auf(); hebt = 0.; duette = 0; gehoben = 0; gefallen = 0

# ---- Wer ist gerade dran?
func beide() -> Array[Ninja]:
	var R: Array[Ninja] = [eins()]; if an: R.append(b)
	return R
func eins() -> Ninja: return haupt if an else sp.ninja
func partner(n: Ninja) -> Ninja: return null if not an else b if n == haupt else haupt
func heim() -> void: als(haupt)
# Gibt zurueck, wer vorher dran war
func als(n: Ninja) -> Ninja:
	var vor := sp.ninja; if not an or n == vor or n != haupt and n != b: return vor
	sp.ninja = n; drin = n == b
	var k := sp.konter; sp.konter = konter; konter = k; var u := sp.umbau; sp.umbau = umbau; umbau = u; var s := sp.schliff; sp.schliff = schliff; schliff = s; var mw := sp.meisterw; sp.meisterw = meisterw; meisterw = mw; var z := sp.zweit; sp.zweit = zweit; zweit = z
	var t := sp.stick; sp.stick = stick; stick = t; var w := sp.wacheAn; sp.wacheAn = wacheAn; wacheAn = w
	if drin: form = sp.blutkunst.form; sp.blutkunst.form = false
	else: sp.blutkunst.form = form
	Tasten.suf = "_2" if drin else ""; return vor
func _hin(dt: float) -> void: als(b); sp.konter.takt(dt); sp.umbau.takt(dt); sp.schliff.takt(dt); sp.meisterw.takt(dt); sp.zweit.takt(dt)
func _zurueck(_dt: float) -> void: heim()

# ---- Eingaben der zweiten Person
func ereignis(e: InputEvent) -> bool:
	if not an or not meins(e): return false
	if sp.vorbei or sp._steht() or sp.titelbild or still(): return true
	for a: String in ["hieb", "sprung", "iai", "wache", "trank"]:
		if not e.is_action(a + "_2"): continue
		var da := e.is_action_pressed(a + "_2"); var k := a + "_2"; if e is InputEventJoypadMotion: var vor: bool = sp.abzug.get(k, false); sp.abzug[k] = da; da = da and not vor
		if da: var war := als(b); sp.wacheAn = a == "wache" and not sp.wacheAn; b.druecke(a); als(war)
	return true
func meins(e: InputEvent) -> bool: return an and e.device == geraet and (e is InputEventJoypadButton or e is InputEventJoypadMotion)
# In Auftritten und Szenen bewegt sich auch der Schatten nicht
func still() -> bool: return an and haupt.zustand == Ninja.SZENE
# Wartet das Menue auf einen zweiten Controller, meldet sich der erste Knopf
func horcht(e: InputEvent) -> bool:
	if not wartet or not e is InputEventJoypadButton or not e.is_pressed(): return false
	if sp.stick and e.device == sp.geraetNr: return false
	komm(e.device); return true

# ---- Gegner suchen sich ihr Ziel
func binde(g: Samurai, n: Ninja) -> void: if an: ziele[g.get_instance_id()] = n; g.process_priority = 11 if n == b else 0
func ziel(g: Samurai) -> Ninja: return ziele.get(g.get_instance_id(), haupt) if an else sp.ninja
func _waehle(g: Samurai) -> void:
	var z := ziel(g); var p := partner(z); if p.zustand == Ninja.TOT: return
	if z.zustand != Ninja.TOT:
		if g.marke or g.zustand not in [Samurai.NAH, Samurai.KREIS, Samurai.BLOCK]: return
		var dz := z.global_position.distance_to(g.global_position); var dp := p.global_position.distance_to(g.global_position)
		if g.boss and randf() > .06 or not g.boss and dp > dz - 1.3: return      # ein Meister wechselt selten, dann aber ueberraschend
	binde(g, p)
# Ein Schlag trifft jeden, der in seiner Bahn steht, auch wenn er dem anderen galt
func auch(g: Samurai, weit: float, winkel: float) -> void:
	if not an: return
	var p := partner(sp.ninja); if p.zustand in [Ninja.TOT, Ninja.FINAL]: return
	var d := p.global_position - g.global_position; d.y = 0.; if d.length() < weit and absf(angle_difference(Ninja.winkel(d), g.yaw)) < winkel: var a := als(p); g._trifft(p); als(a)
# Wer ist dem Geschoss am naechsten?
func nah(o: Vector3) -> Ninja:
	if not an: return sp.ninja
	var best := sp.ninja; var l := 99.; for n in beide(): var d := n.global_position.distance_to(o); if n.zustand != Ninja.TOT and d < l: l = d; best = n
	return best

# ---- Fallen und aufhelfen. Erst wenn beide liegen, ist der Lauf vorbei
func faellt(n: Ninja) -> bool:
	if not an or partner(n).zustand == Ninja.TOT: return false
	gefallen += 1; hebt = 0.; sp.lahm = .7; sp.lahmF = .3; sp.ruettel = 1.; sp.klang.spiel("gong", n.global_position, -6., 1.2); sp.blut.lache(n.global_position, 1.6)
	sp.anzeige.meldung("Your shadow is down" if n == b else "The ninja is down", "Stand close to bring them back."); return true
func _erhebt(n: Ninja, l: int) -> void: n.leben = mini(l, n.maxLeben); n.innen = 0.; n.setze("blut", 0.); n._merke(); n.zustand = Ninja.FREI; n.t = 0.; n.mische = 1.; n.unverwundbar = 1.6; n.puffer = ""

# ---- Gemeinsamer Finisher: steht der andere nah genug, springt er von der Gegenseite mit hinein
func duett(n: Ninja, g: Samurai) -> void:
	if not an: return
	var p := partner(n); if p.zustand not in [Ninja.FREI, Ninja.HIEB, Ninja.WACHE, Ninja.PARADE, Ninja.SPRUNG] or p.global_position.distance_to(g.global_position) > 4.6 or n.fin.has("daemon") or n.fin.has("bogen"): return
	p.stimm_ein(n); duo = {"n": n, "g": g, "t": float(n.fin["schnitt"])}; duette += 1
func _duett() -> void:
	if duo.is_empty(): return
	var n: Ninja = duo["n"]; if not is_instance_valid(n) or n.zustand != Ninja.FINAL: duo = {}; return
	if n.t < float(duo["t"]): return
	var o := n.finO; duo = {}; sp.druckwelle(o, 4.2, Spiel.GOLD, .6, true); sp.klang.spiel("gong", o, -5., 1.5); sp.ruettel = 1.; for p in beide(): p.tinte = minf(p.tinte + 1., p.maxTinte)
	for g: Samurai in sp.platz.nahe(o, 4.2): if g.lebt() and not g.boss and g.zustand != Samurai.FINAL: var d := g.global_position - o; d.y = 0.; g.umgeworfen(d.normalized(), 6., 1., true)
	sp.tat("zuzweit")

# ---- Jedes Bild, im Namen des Ninja
func takt(dt: float) -> void:
	if not an: return
	_duett(); _teile(); _offene(dt); wahlT -= dt
	if wahlT <= 0.: wahlT = .2; for g: Variant in sp.gegner: if is_instance_valid(g): _waehle(g)
	if sp.vorbei: return
	var l := haupt.global_position.distance_to(b.global_position); if l > LEINE and b.zustand == Ninja.FREI: b.position = sp.halte(haupt.position + Vector3(1.2, 0, .6), .5); b.schal.fuss = Vector3.INF; sp.blut.stoss(b.position + Vector3(0, 1., 0), Vector3.ZERO, 1.4, false, .4)
	var liegt: Ninja = haupt if haupt.zustand == Ninja.TOT else b if b.zustand == Ninja.TOT else null; if liegt == null: hebt = 0.; return
	if sp.lauf.phase != Lauf.KAMPF: _erhebt(liegt, 1); return
	var p := partner(liegt)
	if l < LEGENDE and p.zustand in [Ninja.FREI, Ninja.WACHE]:
		hebt += dt; hebtS -= dt; if hebtS <= 0.: hebtS = .45; sp.druckwelle(liegt.global_position, 1.1, Spiel.JADE, .45, true); sp.klang.spiel("ting", liegt.global_position, -14., .8 + hebt * .4)
	else: hebt = maxf(0., hebt - dt * .6)
	if hebt >= HEBT: hebt = 0.; gehoben += 1; _erhebt(liegt, maxi(1, floori(liegt.maxLeben * .5))); sp.klang.spiel("ting", liegt.global_position, 0., .7); sp.druckwelle(liegt.global_position, 2.2, Spiel.JADE, .6, true)
# Was der Ninja unterwegs bekommt, bekommt auch der Schatten: Herzen, Tusche, Flaschen und Heilung ausserhalb des Kampfes
func _teile() -> void:
	var j := {"ml": haupt.maxLeben, "mt": haupt.maxTinte, "mf": haupt.maxFlaschen, "l": haupt.leben, "f": haupt.flaschen}
	if not alt.is_empty() and haupt.zustand != Ninja.TOT:
		b.maxLeben = maxi(1, b.maxLeben + haupt.maxLeben - int(alt["ml"])); b.maxTinte = maxf(1., b.maxTinte + haupt.maxTinte - float(alt["mt"])); b.maxFlaschen = maxi(0, b.maxFlaschen + haupt.maxFlaschen - int(alt["mf"]))
		var mehr := haupt.leben - int(alt["l"]); var ruhig := sp.lauf.phase != Lauf.KAMPF and haupt.zustand != Ninja.TRINK and b.zustand != Ninja.TOT
		if ruhig and mehr > 0: b.leben = b.maxLeben if haupt.leben == haupt.maxLeben else b.leben + mehr
		if ruhig and haupt.flaschen > int(alt["f"]): b.flaschen = b.maxFlaschen if haupt.flaschen == haupt.maxFlaschen else b.flaschen + haupt.flaschen - int(alt["f"])
		b.leben = clampi(b.leben, 0 if b.zustand == Ninja.TOT else 1, b.maxLeben); b.flaschen = mini(b.flaschen, b.maxFlaschen); b.tinte = minf(b.tinte, b.maxTinte)
	alt = j

# ---- Bild
func mitte(z: Vector3) -> Vector3: return z if not an else (haupt.global_position if b.zustand == Ninja.TOT and sp.vorbei else (haupt.global_position + b.global_position) * .5) + (haupt.v + b.v) * .06
func fern() -> float: return 0. if not an else clampf((haupt.global_position - b.global_position).length() - 4.5, 0., 12.) * .85
func finaler() -> Ninja: return b if an and b.zustand == Ninja.FINAL and b.gross_ and haupt.zustand != Ninja.FINAL else eins()
# ---- Was der Schatten traegt
static func schalfarbe() -> Vector3: return (Werk.SCHALE.get(str(Einst.w["koop_schal"]), [0, Vector3(.95, .95, .92)]) as Array)[1]
static func waffe() -> String: var w := str(Einst.w["koop_waffe"]); return w if w != "" and Werk.WAFFEN.has(w) and hat(w) else Werk.waffe
static func hat(w: String) -> bool: return Werk.darf(w)

# ---- Ueber das Netz: die zweite Person sitzt an einem anderen Rechner, sieht das Bild von hier und schickt Stick und Knoepfe (web/quelle/mit.js).
# Ihre Knoepfe kommen als Controller FERN an. Was sie sieht, ist schon einen Augenblick alt, deshalb warten Schlaege gegen sie so lange, wie ihre Antwort braucht
const FERN := 17; const KNOEPFE := [0, 1, 2, 3, 9, 10, 104, 105, 4, 6, 7, 8, 11, 12, 13, 14, 5]; const SEITE := "https://sumi-b2h.pages.dev"
var ruft := false; var netz := false; var stand := 0; var rtt := 0.; var stab := Vector2.ZERO; var _zahl := PackedInt32Array(); var _halt := 0; var offen: Array[Dictionary] = []
func lade_ein() -> void:
	if not OS.has_feature("web"): OS.shell_open(SEITE); return
	if an and not netz: geh()
	if netz: JavaScriptBridge.eval("MIT.trenne()")
	else: ruft = true; JavaScriptBridge.eval("MIT.lade()")
func netz_wort() -> String: return "in the browser version" if not OS.has_feature("web") and not netz else "playing, %d ms" % roundi(rtt * 1000.) if netz else "waiting for your friend" if stand == 1 else "invite a friend"
func horch_netz() -> void: if ruft: nimm(str(JavaScriptBridge.eval("MIT.lies()")))
func verzug() -> float: return clampf(rtt + .07, .07, .26) if netz else 0.
# s: Stand|Umlaufzeit|4 Achsen|2 Abzuege|gehaltene Knoepfe|wie oft jeder Knopf gedrueckt wurde
func nimm(s: String) -> void:
	var T := s.split("|"); stand = int(T[0])
	if stand != 2 or T.size() < 10:
		if netz and stand != 2: netz = false; ruft = stand == 1; _los(); geh(); offen.clear(); sp.anzeige.meldung("Your friend is gone", "The road goes on alone.")
		return
	if not netz:
		if not erlaubt(): return
		_zahl = PackedInt32Array(); _halt = 0; komm(FERN); netz = true; if sp.anzeige.m.visible and sp.anzeige.m.seite_ == "koop": sp.anzeige.menue(false)
		sp.anzeige.meldung("Your friend is here", "They play the shadow.")
	rtt = float(T[1]); for i in 2: _schiebe(i, float(T[2 + i]))
	stab = Vector2(float(T[4]), float(T[5])); var h := int(T[8]); var z := T[9].split(","); var erst := _zahl.is_empty(); if erst: _zahl.resize(17)
	for i in mini(17, z.size()):
		var da := int(z[i]) != _zahl[i] and not erst; _zahl[i] = int(z[i]); var haelt := (h >> i) & 1 == 1; var hielt := (_halt >> i) & 1 == 1
		if da and hielt: _knopf(i, false)
		if da: _knopf(i, true); hielt = true
		if hielt and not haelt: _knopf(i, false)
	_halt = h
func _los() -> void:
	for i in 17: if (_halt >> i) & 1 == 1: _knopf(i, false)
	_halt = 0
func _schiebe(a: int, w: float) -> void: var e := InputEventJoypadMotion.new(); e.device = FERN; e.axis = a as JoyAxis; e.axis_value = w if absf(w) > .12 else 0.; Input.parse_input_event(e)
func _knopf(i: int, ja: bool) -> void:
	var c: int = KNOEPFE[i]; if c >= 100: var m := InputEventJoypadMotion.new(); m.device = FERN; m.axis = (c - 100) as JoyAxis; m.axis_value = 1. if ja else 0.; Input.parse_input_event(m); return
	var b := InputEventJoypadButton.new(); b.device = FERN; b.button_index = c as JoyButton; b.pressed = ja; b.pressure = 1. if ja else 0.; Input.parse_input_event(b)
# Ein Schlag gegen die ferne Person: erst kurz warten. Wer bis dahin deckt oder springt, hat es rechtzeitig getan
func wartet_noch(g: Samurai, n: Ninja) -> bool:
	if not netz or faellig or n != b or n.zustand in [Ninja.TOT, Ninja.FINAL] or n.unverwundbar > 0. or g.gefaehrlich() and n.zustand == Ninja.SPRUNG: return false
	if n.wehrt(g) == 2: return false
	offen.append({"g": g, "t": verzug(), "w": n.wacheT, "art": g.art, "wie": g.schlagart}); return true
func _offene(dt: float) -> void:
	for i in range(offen.size() - 1, -1, -1):
		var x := offen[i]; x["t"] -= dt; var g: Variant = x["g"]; if not is_instance_valid(g) or not (g as Samurai).lebt() or b.zustand in [Ninja.TOT, Ninja.FINAL]: offen.remove_at(i); continue
		var s := g as Samurai; var frisch: bool = b.zustand in [Ninja.WACHE, Ninja.PARADE] and b.wacheT < verzug() + .05 and b.fenster > 0. and x["wie"] not in ["stich", "feger"]
		if b.zustand == Ninja.SPRUNG: offen.remove_at(i); var a := als(b); sp.knapp(); als(a)
		elif frisch: offen.remove_at(i); var art: Dictionary = s.art; s.art = x["art"]; b.pariert(s); s.art = art
		elif float(x["t"]) <= 0.: offen.remove_at(i); var art: Dictionary = s.art; s.art = x["art"]; faellig = true; s._trifft(b); faellig = false; s.art = art
var faellig := false
