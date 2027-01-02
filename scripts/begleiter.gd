class_name Begleiter extends RefCounted
# Wem man unterwegs half, der kommt, wenn man ruft: einmal je Raum, einer je Lauf. Jede weitere Hilfe macht das Band enger (bis III), und mit ihm den Schaden.
# Kennung: [Name, was geschieht, Zeichen, Figur [Leib, Kopf, Waffe, Akzent, Glut, Groesse], wie man ihn gewinnt, was er beim Kommen sagt]
const WER := {
	"wolf": ["The Wolf", "Leaps at your strongest foe three times and holds them down.", 33, ["samurai_wolf", "kopf_wolf", "kralle", Vector3(.5, .56, .66), Vector3(1., .75, .2), 1.], "Bind the wound of a wolf you meet on the road.", ["I smelled ink.", "Hold still. Not you.", "You called. I was close."]],
	"schirm": ["The Umbrella Maker", "Opens an umbrella over you. For six seconds nothing flies through it, and it turns two blows.", 50, ["samurai_ronin", "kopf_ronin", "", Vector3(.36, .5, .92), Vector3(.35, .65, 1.), 1.], "Accept an umbrella from the man who makes them.", ["Stay under. It is new.", "Twelve ribs. Mind the drip."]],
	"moench": ["The Silent Monk", "Rings once. Every foe loses their footing, and lesser ones forget what they were doing.", 35, ["samurai_moench", "kopf_moench", "wanderstab", Vector3(.36, .5, .86), Vector3(.7, .85, 1.), 1.], "Win the wager of the monk and his student without a scratch.", ["...", "Listen."]],
	"kind": ["The Paper Child", "Throws paper darts at everyone and hands you an ink.", 41, ["samurai_alte", "kopf_papierne", "", Vector3(.84, .68, .42), Vector3(1., .9, .6), .66], "Tell the paper child a story.", ["Is this the story? Am I in it?", "Wasps! I brought wasps!"]],
	"puppe": ["A Puppet Without Strings", "Dances. Everyone turns to watch it, and their backs to you. Then it bursts.", 45, ["samurai_puppe", "kopf_puppe", "", Vector3(.85, .08, .1), Vector3(1., .8, .5), 1.], "Defeat The Puppeteer.", ["Look at me. Look at me. Look at me.", "I do this one by myself now."]],
	"schatten": ["The Shade", "Fights beside you for a few breaths: six cuts, each through somebody else.", 31, ["samurai_schatten", "kopf_schatten", "kodachi", Vector3(.78, .3, .7), Vector3(1., .4, .85), 1.02], "Defeat The Shade twice.", ["Left is mine.", "I know how you move. I was you.", "Do not get used to it."]]}
static func stimme_(k: String) -> String: return "shade" if k == "schatten" else k
static func stufe(k: String) -> int:
	var s := int(Werk.freunde.get(k, 0)); if k == "puppe" and int(Stimmen.gewonnen.get("spieler", 0)) > 0: s = maxi(s, mini(3, int(Stimmen.gewonnen["spieler"])))
	if k == "schatten" and int(Stimmen.gewonnen.get("schatten", 0)) > 1: s = maxi(s, mini(3, int(Stimmen.gewonnen["schatten"]) - 1))
	return maxi(s, 1) if Werk.fest and not Werk.freunde.has("keiner") else s
static func zeile(k: String) -> String: return WER[k][1] + ("  Help again to deepen the bond." if stufe(k) < 3 else "") if stufe(k) > 0 else "Not a friend yet. " + str(WER[k][4])
static func waehle(k: String) -> bool:
	if stufe(k) < 1: return false
	Werk.begleiter = "" if Werk.begleiter == k else k; Werk.sichere(); return true
# Geholfen: das Band waechst, und wer noch allein geht, hat jetzt jemanden
static func hilf(sp: Spiel, k: String) -> void:
	var neu_ := stufe(k) == 0 or Werk.fest; Werk.freunde[k] = mini(3, int(Werk.freunde.get(k, 0)) + 1); if Werk.begleiter == "": Werk.begleiter = k
	Werk.sichere(); sp.anzeige.meldung(WER[k][0], ("Once per room, call and they will come." if neu_ and Werk.begleiter == k else "Will walk with you. Choose at the low door in the studio.") if neu_ else "Your bond is now %s." % Lauf.roem(stufe(k))); sp.tat("freund"); if WER.keys().all(func(x: String) -> bool: return int(Werk.freunde.get(x, 0)) > 0 or (x in ["puppe", "schatten"] and stufe(x) > 0)): sp.tat("freunde")

class Gestalt extends Statist:
	var pose := PackedFloat32Array(); var fest := false; var wirbel := 0.
	func _process(dt: float) -> void:
		if pose.is_empty(): super(dt); return
		redeT -= dt; wirbel += dt; rotation.y = yaw; folge(pose, dt, 3.4, Vector3.ZERO, false)

var sp: Spiel; var bereit := true; var f: Gestalt; var wer := ""; var t := 0.; var altT := 0.; var g: Samurai; var von := Vector3.ZERO; var zu := Vector3.ZERO; var mal := 0; var getroffen: Array = []; var da := 0.; var voll := 1.; var schild := 0; var oft := {}; var schirmM: MeshInstance3D
func _init(s: Spiel) -> void: sp = s
func gilt() -> bool: return Werk.begleiter != "" and stufe(Werk.begleiter) > 0 and sp.lauf != null and sp.lauf.modus not in ["tag", "woche", "lehre", "werk", "erinnerung"]
func neu() -> void: weg(false); bereit = true; voll = 1.
func weg(staub := true) -> void:
	if is_instance_valid(f):
		if staub: sp.blut.stoss(f.global_position + Vector3(0, 1.1, 0), Vector3.ZERO, 2.8, false, .6); sp.klang.spiel("sprung", f.global_position, -5., .8)
		f.queue_free()
	if is_instance_valid(schirmM): schirmM.queue_free()
	f = null; wer = ""; schirmM = null
func _kraft() -> float: return (1.3 + .13 * sp.lauf.stufe) * (.75 + .25 * stufe(wer)) * sp.macht()
func _feinde(weit := 12.) -> Array[Samurai]: return sp.platz.nahe(sp.ninja.global_position, weit)
func ruf() -> bool:
	if not gilt() or not bereit or sp.lauf.phase != Lauf.KAMPF or sp.vorbei or _feinde(16.).is_empty():
		if gilt() and not bereit: sp.klang.spiel("leer", sp.ninja.global_position, -10.)
		return false
	return _komm()
func _komm() -> bool:
	var n := sp.ninja; wer = Werk.begleiter; bereit = false; voll = 0.; t = 0.; altT = 0.; mal = 0; oft = {}; g = null; getroffen = []; var W: Array = WER[wer]; var F: Array = W[3]; f = Gestalt.new(); f.sp = sp; sp.add_child(f); f.richte(F[0], F[1], F[2]); f.setze("akzent", F[3]); f.setze("glut", F[4]); f.scale = Vector3.ONE * .98 * float(F[5]); f.hoehe = 3.5 * float(F[5])
	var d := n.ziel if n.ziel.length() > .5 else Ninja.richt(n.yaw); var q := Vector3(-d.z, 0, d.x); var o := sp.halte(n.global_position + q * 1.5 - d * .3, .4); if wer == "puppe": o = sp.halte(n.global_position + d * 2.2, .5)
	f.global_position = o; f.yaw = Ninja.winkel(d); von = o; zu = o; sp.blut.stoss(o + Vector3(0, 1., 0), Vector3.ZERO, 2.8, false, .6); sp.druckwelle(o, 2., F[4], .45, true); sp.klang.spiel("einzug", o, -5., 1.3); sp.zeichen(o + Vector3(0, 2.4, 0), W[2]); f.stimme = stimme_(wer); f.sage((W[5] as Array).pick_random()); sp.anzeige.gelernt("ruf"); n.unverwundbar = maxf(n.unverwundbar, .25)
	match wer:
		"schirm": schild = 2; n.wachs = true; if Modell.gibt("schirm"): schirmM = MeshInstance3D.new(); schirmM.mesh = Modell.netz("schirm", Modell.lade("schirm")); schirmM.material_override = Koerper.material(); sp.add_child(schirmM)
		"kind": n.tinte = minf(n.tinte + 1., n.maxTinte); sp.klang.spiel("muenze", o, -6., 1.5)
	Stimmen.treffen["ruf"] = int(Stimmen.treffen.get("ruf", 0)) + 1; return true
func _bei(x: float) -> bool: return altT < x and t >= x
func takt(dt: float) -> void:
	if bereit: voll = 1.
	if wer == "" or not is_instance_valid(f): return
	altT = t; t += dt
	match wer:
		"wolf": _wolf()
		"schatten": _schatten()
		"puppe": _puppe()
		"moench": _moench()
		"kind": _kind(dt)
		"schirm": _schirm(dt)
func _gibt(x: Variant) -> bool: return is_instance_valid(x) and (x as Samurai).lebt() and (x as Samurai).zustand != Samurai.KOMMT      # Variant: der Gegner kann schon freigegeben sein
# Sprung auf Sprung, immer auf den Staerksten
func _wolf() -> void:
	const T := .62; var P := Posen.wolf; var i := int(t / T); var u := fposmod(t, T) / T
	if i != mal or altT == 0.:
		if i >= 3: weg(); return
		mal = i; var L := _feinde(); if L.is_empty(): weg(); return
		g = L[0]; for x in L: if x.rang > g.rang or (x.rang == g.rang and x.leben > g.leben): g = x
		von = f.global_position; von.y = 0.; var r := g.global_position - von; r.y = 0.; f.yaw = Ninja.winkel(r) if r.length() > .1 else f.yaw; getroffen.clear(); sp.klang.spiel("laut_atem", von, -3., 1.5)
	var keys: Array = P["satz"]["keys"]; if u < .35: f.pose = P["satz"]["aus"]; return
	var v := (u - .35) / .3; if _gibt(g): zu = g.global_position - Ninja.richt(f.yaw) * .75; zu.y = 0.
	if v < 1.: f.pose = keys[0][1]; f.global_position = von.lerp(zu, v) + Vector3(0, 4. * .9 * v * (1. - v), 0)
	else:
		f.pose = keys[2][1]; f.global_position = zu
		if getroffen.is_empty():
			getroffen.append(1); for k in 2: var h := Hieb.neu(sp, f, Basis(Vector3.UP, f.yaw) * Basis(Vector3.BACK, -.6 + 1.2 * k), 1.1, -70, 70, 2.3, .5, .28); h.blutig()
			sp.klang.spiel("schnitt1", zu, -1.); if _gibt(g): sp.trifft(g, 1.25 * _kraft() / 1.6, Ninja.richt(f.yaw), 1.); if _gibt(g): g.haltung -= 1.; if not g.boss: g.banne(1.5)
# Quer durch alle, hin und her
func _schatten() -> void:
	const T := .4; var i := int(t / T); var u := fposmod(t, T) / T
	if i != mal or altT == 0.:
		if i >= 6: weg(); return
		mal = i; var L := _feinde(); if L.is_empty(): weg(); return
		g = L[0]; for x in L: if int(oft.get(x, 0)) < int(oft.get(g, 0)): g = x
		von = f.global_position; von.y = 0.; var r := g.global_position - von; r.y = 0.; r = r.normalized() if r.length() > .2 else Ninja.richt(f.yaw); f.yaw = Ninja.winkel(r); zu = sp.halte(g.global_position + r * 1.9, .4); zu.y = 0.; getroffen.clear()
	if u < .4: f.pose = Posen.ninja["iai0"]; return
	f.pose = Posen.ninja["iai1"]; f.global_position = von.lerp(zu, clampf((u - .4) / .18, 0., 1.))
	if u > .5 and getroffen.is_empty():
		getroffen.append(1); var d := zu - von; d.y = 0.; var h := Hieb.neu(sp, f, Basis(Vector3.UP, f.yaw), 1.05, 0, 0, 1, .5, .4, maxf(1., d.length())); h.wer = null; h.global_position = von + Vector3(0, 1.05, 0); h.faerbe(Vector3(.7, .2, .55)); sp.klang.spiel("iai", von, -6., 1.3)
		for x in _feinde(16.): if Spiel.streift(von, zu, x.global_position, 1.): oft[x] = int(oft.get(x, 0)) + 1; sp.trifft(x, .95 * _kraft() / 1.6, d, .6)
# Alle sehen hin, und damit vom Ninja weg
func _puppe() -> void:
	var o := f.global_position; f.yaw += .16; var w := t * 7.; f.pose = Posen.h(Posen.sam["ruhe"], {"HY": .02 + absf(sin(w)) * .1, "ZH": 0, "GW": -90. + sin(w) * 20., "GR": .6, "GH": .2 + sin(w) * .15, "LX": -.6, "LY": .2 - sin(w) * .2, "LZ": .0, "FLX": -.1, "FRX": .1, "FRY": maxf(0., sin(w)) * .4, "FLY": maxf(0., -sin(w)) * .4, "HN": 0, "KW": sin(w) * 20.})
	if int(t / .5) != int(altT / .5): sp.druckwelle(o, 1.6, Vector3(1., .5, .3), .4); sp.klang.spiel("ting", o, -9., 1. + .1 * (int(t * 2.) % 5))
	if t > 4.:
		for x in sp.platz.nahe(o, 3.6): sp.trifft(x, 2.2 * _kraft() / 1.6, x.global_position - o, 1.6); if _gibt(x) and not x.boss: x.umgeworfen((x.global_position - o).normalized(), 9., 2., false)
		sp.druckwelle(o, 3.6, Vector3(1., .5, .3), .5, true); sp.klang.spiel("wumm", o, 0., 1.2); sp.klang.spiel("bruch", o, -3., 1.3); sp.ruettel = minf(sp.ruettel + .5, 1.); weg(); return
	for x in _feinde(13.):
		if x.boss: x.warte = maxf(x.warte, .25); continue
		x.warte = maxf(x.warte, .5); if x.zustand in [Samurai.NAH, Samurai.KREIS]: var r := o - x.global_position; x.yaw = Ninja.winkel(r)
# Ein Schlag auf die Glocke
func _moench() -> void:
	f.pose = Posen.sam["hoch"]["aus"] if t < .55 else (Posen.sam["hoch"]["keys"][1][1] if t < 1.2 else Posen.sam["ruhe"])
	if _bei(.6):
		var o := f.global_position; sp.klang.spiel("gong", o, 3., .8); sp.klang.spiel("wumm", o, 0., .7); sp.ruettel = .7; sp.stopp = .08; for i in 3: sp.nach(.01 + .12 * i, func() -> void: sp.druckwelle(o, 4. + 2.5 * i, Vector3(.5, .7, 1.), .6, true))
		for x in _feinde(13.): x.haltung -= 2.5 + .8 * stufe(wer); x.haltungT = 2.6; sp.trifft(x, .5 * _kraft() / 1.6, x.global_position - o, .6); if _gibt(x): _bricht(x)
	if t > 1.7: weg()
func _bricht(x: Samurai) -> void:
	if x.haltung <= 0. and x.zustand not in [Samurai.PRALL, Samurai.OFFEN, Samurai.EIGEN, Samurai.FINAL]: x.brich()
	elif not x.boss: x.banne(1.6)
# Rennt im Kreis und wirft
func _kind(dt: float) -> void:
	var w := t * 3.2; var n := sp.ninja.global_position; var o := f.global_position; var hin := sp.halte(n + Vector3(cos(w), 0, sin(w)) * 2., .4); hin.y = absf(sin(t * 11.)) * .25; var d := hin - o; f.global_position = o.lerp(hin, 1. - exp(-dt * 7.)); d.y = 0.; if d.length() > .05: f.yaw = lerp_angle(f.yaw, Ninja.winkel(d), .2)
	f.pose = Posen.ninja["wurf0"] if fposmod(t, .24) < .12 else Posen.ninja["wurf1"]
	if int(t / .24) != int(altT / .24) and t < 2.5:
		var L := _feinde(11.); if not L.is_empty(): var x := L[mal % L.size()]; mal += 1; var r := x.global_position - f.global_position; r.y = 0.; if r.length() > .3: r = r.normalized(); sp.flug(f.global_position * Vector3(1, 0, 1) + Vector3(0, 1.05, 0) + r * .5, r, {"vor": f.global_position}); sp.klang.spiel("nadel", o, -6., 1.3)
	if t > 2.8: weg()
# Haelt den Schirm ueber den Ninja
func _schirm(dt: float) -> void:
	var n := sp.ninja; var o := n.global_position; var q := Ninja.richt(n.yaw + PI * .5); f.global_position = f.global_position.lerp(sp.halte(o + q * 1. + Vector3(0, 0, -.2), .3), 1. - exp(-dt * 9.)); f.global_position.y = 0.; f.yaw = lerp_angle(f.yaw, n.yaw, 1. - exp(-dt * 8.))
	f.pose = Posen.h(Posen.sam["ruhe"], {"HY": -.06, "ZH": 0, "GW": -10, "GR": .4, "GH": .5, "KL": 0, "KS": 80, "LX": -.1, "LY": .45, "LZ": .3}); Formen.fange(sp, o, 2.3)
	if is_instance_valid(schirmM): schirmM.global_transform = Transform3D(Basis(Vector3.UP, t * 1.4).scaled(Vector3.ONE * .82 * minf(1., t * 5.) * (1. if t < 5.7 else maxf(.01, (6. - t) / .3))), o + Vector3(0, 1.35, 0))
	if not n.wachs and schild > 1: schild -= 1; sp.nach(.3, func() -> void: if wer == "schirm": n.wachs = true)
	if t > 6.: weg()
