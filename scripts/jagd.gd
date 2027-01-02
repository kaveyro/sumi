class_name Jagd extends RefCounted
# Der Jaeger: in seltenen Laeufen geht einem ein Meister nach, den man schon einmal besiegt hat. Drei Raeume lang, in jedem ist er frueher da.
# Kommt er, steht ein Ausgang offen: wer flieht, laesst die Gabe des Raums liegen, seine Wunden behaelt er aber. Wer ihn stellt, bekommt mehr, je frueher er faellt.
# Der Stand liegt in lauf.folgen["jagd"] und ueberlebt so auch das Fortsetzen
const WER := {4: ["schatten", "The Shade", "It was thrown away once. It remembers who was not."], 3: ["reiher", "The Heron", "She has left her garden. She has never done that before."], 6: ["weiss", "The Pale Twin", "It walks exactly where you walked, one room late."]}
const SELTEN := .2; const RAEUME := 3; const KOMMT := [15., 10., 5.]; const LOHN := [90, 60, 40]
var sp: Spiel; var L: Lauf; var g: Samurai; var t := 0.; var da := false; var fertig := false; var aus: Dictionary = {}; var steht := 0.; var schrittT := 0.; var her := Vector3.ZERO; var wohin := 0
static func stand(l: Lauf) -> Dictionary: return l.folgen.get("jagd", {})
static func laeuft(l: Lauf) -> bool: return not stand(l).is_empty() and not bool(stand(l)["aus"])
# Beim Betreten eines Raums: faengt eine Jagd an, geht sie weiter, oder bleibt alles ruhig?
static func raum(l: Lauf, a: int) -> bool:
	l.jagd = null; if l.modus != "" or l.tief or a not in Lauf.SCHULEN: return false
	var s := l.sp; var D := stand(l)
	if D.is_empty() and l.stufe in [2, 3, 6, 9, 10] and not l.sp.uebung:
		var K: Array = WER.keys().filter(func(w: int) -> bool: return int(Stimmen.gewonnen.get(WER[w][0], 0)) > 0); var will := int(s.argumente.get("jagd", "0"))
		if will == 0 and (s.pruefung or K.is_empty() or not Werk.taten.has("tor") or randf() > SELTEN * .4): return false
		D = {"wer": will if will > 0 else int(K.pick_random()), "leben": 1., "mal": 0, "aus": false}; l.folgen["jagd"] = D
	if not laeuft(l): return false
	if int(D["mal"]) >= RAEUME: D["aus"] = true; s.anzeige.meldung("The steps are gone", "It has lost your trail. Nothing won, nothing lost."); return false
	D["mal"] = int(D["mal"]) + 1; l.jagd = Jagd.new(); l.jagd._an(l); return true
func _an(l: Lauf) -> void:
	L = l; sp = l.sp; var D := stand(l); var m := int(D["mal"]); t = KOMMT[m - 1]; var w := randf_range(-1.1, 1.1); her = sp.halte(Vector3(sin(w) * 9., 0, -cos(w) * 9.), .8)
	if m == 1: sp.anzeige.meldung("Steps behind you", "%s is hunting you. Be gone before it arrives, or stand." % WER[int(D["wer"])][1])
	else: sp.anzeige.meldung("It is still coming", "And it is closer now.")
func takt(dt: float) -> void:
	if fertig: return
	if not da:
		if L.phase != Lauf.KAMPF: return
		t -= dt; schrittT -= dt
		if t < 6. and schrittT <= 0.: schrittT = lerpf(.3, .85, clampf(t / 6., 0., 1.)); var o := her.lerp(her * 1.5, clampf(t / 6., 0., 1.)); sp.blut.fleck(o + Vector3(randf_range(-.4, .4), 0, 0), Vector2(.7, 1.), randi() % 4, randf() * TAU, .6, 0., false); sp.blut.stoss(o + Vector3(0, .2, 0), Vector3.ZERO, .9, false, .4); sp.klang.spiel("wumm", o, lerpf(-7., -17., clampf(t / 6., 0., 1.)), .7)
		if t <= 0. and sp.ninja.zustand not in [Ninja.FINAL, Ninja.IAI]: _kommt()
		return
	if not is_instance_valid(g) or g not in sp.gegner: _besiegt(); return
	var D := stand(L); D["leben"] = clampf(g.leben / g.lebenMax, .12, 1.)
	if L.phase != Lauf.KAMPF or aus.is_empty() or sp.ninja.zustand == Ninja.FINAL: return
	# Der Ausgang will eine halbe Sekunde, damit niemand im Kampf hineinstolpert
	steht = steht + dt if sp.ninja.global_position.distance_to(aus["o"]) < 1.35 else 0.
	if steht > .45: fertig = true; sp.ninja.unverwundbar = 2.; if int(D["mal"]) < RAEUME: sp.anzeige.meldung("You got away", "It keeps its wounds. You left a gift behind.")
	if fertig: L._durch(aus)
func _kommt() -> void:
	da = true; L.wellen.clear(); L.folge = ""; sp.zuSpawnen = 0; var D := stand(L); var W: Array = WER[int(D["wer"])]
	sp.naechsterRang = int(D["wer"]); sp._spawne(); g = sp.gegner.back(); g.set("szene", ""); g._los(); g.setze("da", 1.); g.luft = 0.; g.direkt = false; g.global_position = her * Vector3(1, 0, 1); g.yaw = Ninja.winkel(sp.ninja.global_position - g.global_position); g.warte = 1.6
	g.punkte = 1; g.punkteMax = 1; g.lebenMax = 30. + L.stufe * 4.; g.leben = g.lebenMax * float(D["leben"]); g.innen = 0.
	sp.klang.spiel("gong", her, 0., .7); sp.klang.spiel("einzug", her, -2., .8); sp.klang.ziel = 1.; sp.druckwelle(her * Vector3(1, 0, 1), 6., Vector3.ONE * .1, .8, true); sp.ruettel = minf(sp.ruettel + .4, .9); for i in 5: sp.blut.stoss(her + Vector3(randf_range(-.7, .7), randf_range(.3, 1.8), 0), Vector3.UP, 2.4, false, .6)
	Stimme.laut(g, "r"); sp.anzeige.boss(str(W[1]).to_upper(), W[2]); wohin = _ziel(); L._tor(wohin, 180. if her.x * her.x < 30. else 150. * -signf(her.x)); aus = L.tore.back()
func _ziel() -> int:
	match L.stufe + 1:
		Lauf.MITTE: return Lauf.KRANICH
		Lauf.TOR1: return Lauf.KOENIG
		Lauf.MITTE2: return Lauf.DUELL
		Lauf.LAENGE: return L.ende()
	return Lauf.SCHULEN[randi() % 5]
func _besiegt() -> void:
	fertig = true; var D := stand(L); var m := int(D["mal"]); D["aus"] = true; if sp.vorbei: return
	if aus in L.tore: (aus["k"] as Node3D).queue_free(); L.tore.erase(aus)
	var n := sp.ninja; var M: int = LOHN[m - 1]; L.mon += M; L.monGesamt += M; n.leben = mini(n.leben + 2, n.maxLeben); sp.klang.spiel("muenze", n.global_position, 0., .8); sp.klang.spiel("gong", n.global_position, -3., 1.2); sp.druckwelle(n.global_position * Vector3(1, 0, 1), 5., Spiel.GOLD, .8, true); sp.tat("gejagt")
	if m == 1: L.noch = maxi(L.noch, 2); L.doppelt = true; sp.tat("umgedreht")
	elif m == 2: L.doppelt = true
	sp.anzeige.meldung("The hunt is over", ["%d mon, two wounds closed. Two gifts here, and each counts twice.", "%d mon, two wounds closed. Your next gift counts twice.", "%d mon, two wounds closed."][m - 1] % M)
