class_name Ereignis
# Begegnungen zwischen den Kaempfen: jemand oder etwas steht im Hof, und es gibt zwei oder drei Antworten. Manche wirken erst viel spaeter.
# Kennung: [Name, wer spricht (Stimmen.GAESTE), Figur [Leib, Kopf, Waffe, Akzent, Glut, Groesse] oder Ding, Gebiete, Worte beim ersten Mal, Worte danach]
const ALLE := {
	"wolf": ["The Wounded Wolf", "wolf", ["samurai_wolf", "kopf_wolf", "", Vector3(.5, .56, .66), Vector3(1., .75, .2), 1.], [0, 1, 2, 3, 5, 6],
		["Do not come closer. Or do. It makes little difference.", "The pass is four days behind me. I followed a smell of wet ink, and then there was a spear.", "Our kind does not ask. I am only telling you that I am bleeding."], ["You again. The ink keeps drawing me with this wound."]],
	"wette": ["The Silent Wager", "moench", ["samurai_moench", "kopf_moench", "", Vector3(.36, .5, .86), Vector3(.7, .85, 1.), 1.], [0, 1, 2, 3, 5, 6],
		["My student has never been hit. He mentions it at breakfast.", "Fight him. If he does not touch you, I will make one of your gifts twice what it was.", "If he does, I keep the gift. I collect them. I have very few hobbies."], ["He has been practicing. He has been unbearable.", "One of your gifts against my silence. As before."]],
	"tausch": ["The Card Cheat", "falter", ["samurai_tengu", "kopf_tengu", "", Vector3(.62, .4, .9), Vector3(.8, .4, 1.), 1.], [0, 1, 2, 3, 5, 6],
		["Pick a card. No, not from mine. From yours.", "I turn it over, and it is another card. Same weight, different hand. This is the only trick I know.", "I learned it from a man who was painted without a mouth. Very discreet teacher."], ["Ah, a returning customer. They usually return angry."]],
	"faehre": ["The Ferryman", "laeufer", ["samurai_laeufer", "kopf_laeufer", "", Vector3(.3, .6, .8), Vector3(.5, .9, 1.), 1.], [0, 1, 2],
		["There is no river here. I know. I was painted before the river was.", "I can still take you across. You will simply have to imagine the water, as I do.", "On the other side there is a shop, and a place to sit. I made sure of it."], ["Careful, the step is wet. It is not. But careful."]],
	"glocke": ["The Loose Bell", "", "seil", [0, 1, 2], [], []],
	"spiegel": ["The Bronze Mirror", "", "spiegel", [0, 2, 3, 5], [], []],
	"grab": ["The Swept Grave", "", "", [0, 1, 2], [], []],
	"kind": ["The Paper Child", "kind", ["samurai_alte", "kopf_papierne", "", Vector3(.84, .68, .42), Vector3(1., .9, .6), .66], [0, 1, 2, 3, 5, 6],
		["I am folded from a corner. The corner he spilled tea on.", "Do you want to play? I have something in one hand, and something else in the other hand.", "One of them is a wasp."], ["You came back! I have new things in my hands."]],
	"faden": ["The Thread Seller", "ertrunken", ["samurai_ertrunken", "kopf_ertrunken", "", Vector3(.28, .56, .66), Vector3(.6, .92, 1.), 1.], [0, 1, 3, 5],
		["I do not take mon. Mon sinks.", "I take a little blood. It is the only red I can get that does not run.", "In return I tie two of your gifts together. Or I tie you together. Both are a kind of sewing."], ["Still damp. Still open for business."]],
	"schirm": ["The Umbrella Maker", "ronin", ["samurai_ronin", "kopf_ronin", "", Vector3(.36, .5, .92), Vector3(.35, .65, 1.), 1.], [0, 1, 2],
		["I was a swordsman. Then it rained, and I saw that nobody had thought of this.", "Paper, oil, twelve ribs. It will turn one blow in each of the next three rooms.", "Or take the ribs. They used to be swords."], ["It opens the other way now. I have improved it."]]}
var L: Lauf; var sp: Spiel; var id := ""; var figur: Statist; var ort := Vector3.ZERO; var laeuft := false
func _init(l: Lauf) -> void: L = l; sp = l.sp
static func waehle(L_: Lauf) -> String:
	var g := L_.gebiet(); var K: Array = ALLE.keys().filter(func(k: String) -> bool: return g in ALLE[k][3] and not k in L_.begegnet and (not k in ["wette", "tausch"] or _eigene(L_).size() > 0)); if K.is_empty(): K = ["grab"]
	return K[L_.wurf.randi_range(0, K.size() - 1)]
# Gaben, die man verwetten oder tauschen kann
static func _eigene(L_: Lauf) -> Array: return L_.gaben.keys().filter(func(k: String) -> bool: return Lauf.GABEN[k][0] in Lauf.SCHULEN and k not in ["herz", "kuerbis", "tinte", "koecher"])
func beginne(k: String) -> void:
	id = k; L.begegnet.append(k); L._tore_auf(); var A: Array = ALLE[k]; ort = Vector3(0, 0, -1.); for o: Vector3 in [Vector3(0, 0, -1.2), Vector3(-2.4, 0, -.6), Vector3(2.4, 0, -.6), Vector3(0, 0, 1.6)]: ort = o; if L.frei(o, 1.1): break
	if A[2] is Array: figur = L._figur(A[2][0], A[2][1], A[2][2], ort, Vector3.INF); figur.setze("akzent", A[2][3]); figur.setze("glut", A[2][4]); figur.scale = Vector3.ONE * .96 * float(A[2][5]); figur.hoehe = 3.5 * float(A[2][5]); figur.yaw = 0.
	elif k == "grab": L._ding("schirm", ort + Vector3(1.1, 0, -.5), .4); L._ding("lampe", ort + Vector3(-.9, 0, -.5), 0.); L._ding("grab", ort + Vector3(0, 0, -.6), 0.)
	else: L._ding(A[2], ort - Vector3(0, 0, .5), 0.)
	if k == "schirm": L._ding("schirm", ort + Vector3(-1.5, 0, -.9), .3); L._ding("schirm", ort + Vector3(1.6, 0, -.7), 2.)
	if k == "wolf": sp.blut.lache(ort, 1.3)
	_orte()
	if figur != null and not Stimmen.stumm: sp.nach(.7, _rede, L)
func _rede() -> void:
	var A: Array = ALLE[id]; var z: Array = A[5] if Stimmen.kennt.has("er_" + id) else A[4]; if z.is_empty() or L.phase != Lauf.TORE: return
	if not Stimmen.kennt.has("er_" + id): Stimmen.kennt["er_" + id] = true; Stimmen.sichere()
	sp.anzeige.rede.auf(A[1], PackedStringArray(z))
# Die Antworten: [Zeichen, Name, was geschieht, Taste, Aufruf, Preis]
func _wahl() -> Array:
	var n := sp.ninja
	match id:
		"wolf": return [[Lauf.HERZ, "Bind the Wound", "costs you a wound. It will not be forgotten.", "help", _w_hilf, 0], [Lauf.KLINGE, "Take the Claws", "a Blade gift. The wolf does not need them any more.", "take", _w_nimm, 0]]
		"wette": var k := _einsatz(); return [[Lauf.DUELL, "Accept the Wager", "stake %s: win without a hit and it grows, or lose it" % Lauf.GABEN[k][1], "fight", _w_wette.bind(k), 0], [32, "Bet Coin Instead", "win without a hit: 90 mon", "fight", _w_mon, 30], [Lauf.RAST, "Share His Rice", "one wound closes", "sit", func() -> bool: _heile(1); return _sagt("He is a little disappointed. So am I. Eat."), 0]]
		"tausch": var k := _einsatz(); return [[54, "Turn One Over", "%s becomes a gift of another school, same rank" % Lauf.GABEN[k][1], "turn", _w_tausch.bind(k), 0], [Lauf.FLUCH, "Turn Three Over", "three gifts change at once, each one rank higher", "turn", _w_alles, 45]]
		"faehre": return [[42, "Cross With Him", "the next gates: a shop, a rest, and whatever he likes", "cross", _w_faehre, 25], [Lauf.WIND, "Row Yourself", "a Wind gift, and blisters: one wound", "row", _w_rudern, 0]]
		"glocke": return [[35, "Ring It Once", "your next foes arrive already shaken", "ring", _w_einmal, 0], [Lauf.ONI, "Ring It Three Times", "someone answers. Beat them, and a gift counts twice.", "ring", _w_dreimal, 0]]
		"spiegel": return [[26, "Reach In", "a gift grows one rank. You fall one hit sooner.", "reach", _w_spiegel, 0], [25, "Break It", "two more needles for this run, and one wound", "break", _w_bruch, 0], [Lauf.LICHT, "Look Away", "a full brush, and a full gourd", "turn", func() -> bool: n.tinte = n.maxTinte; n.flaschen = n.maxFlaschen; return true, 0]]
		"grab": return [[Lauf.HERZ, "Sweep the Leaves", "two wounds close", "sweep", func() -> bool: _heile(2); return true, 0], [32, "Take the Offerings", "55 mon. The one below will want a word.", "take", _w_raub, 0], [20, "Leave a Name", "once, a killing blow leaves you standing" if L.hat("atem") == 0 else "you take one more hit before you fall", "write", _w_name, 40]]
		"kind": return [[0, "The Left Hand", "a gift, or a wasp", "choose", _w_hand.bind(0), 0], [1, "The Right Hand", "a wasp, or a gift", "choose", _w_hand.bind(1), 0], [20, "Tell a Story", "a story for 25 mon. It pays in buttons.", "tell", func() -> bool: Begleiter.hilf(sp, "kind"); _mon(25); return _sagt("And then what happened? No. Do not say. I will make it up."), 0]]
		"faden": return [[46, "Two Gifts, One Thread", "a paired art, for two wounds" if _paar() != "" else "a gift of double weight, for two wounds", "bleed", _w_naht, 0], [37, "A Handful of Needles", "two more needles for this run", "buy", func() -> bool: n.maxNadeln += 2; n.nadeln += 2; return _sagt("Mind the wet end."), 25], [Lauf.BLUT, "Be Sewn Up", "all your wounds close. You fall one hit sooner.", "lie down", _w_naehen, 0]]
		"schirm": return [[50, "Take the Umbrella", "turns one blow in each of the next three rooms", "take", func() -> bool: L.folgen["schirm"] = 3; Begleiter.hilf(sp, "schirm"); return _sagt("Do not run with it open. Everyone runs with it open."), 0], [Lauf.KLINGE, "Take the Ribs", "your strikes deal 12% more damage", "take", func() -> bool: L.gib("schliff"); return _sagt("They were happy as ribs. They will adjust."), 0]]
	return []
func _orte() -> void:
	var W := _wahl(); var n := W.size()
	for i in n: var w := (i - (n - 1) * .5) * .78; var x: Array = W[i]; L.ort(ort + Vector3(sin(w) * 3.1, 0, cos(w) * 2.5), x[0], x[1], x[2], x[3], _tu.bind(x[4]), x[5])
func _tu(f: Callable) -> bool:
	if f.call(): _fertig.call_deferred()
	return false
# Eine Antwort genuegt, die anderen verschwinden
func _fertig() -> void:
	for x in L.orte: (x["z"] as Node).queue_free(); sp.blut.stoss((x["o"] as Vector3) + Vector3(0, 1., 0), Vector3.ZERO, 1.6, false, .4)
	L.orte.clear(); L.nah = {}
func _sagt(s: String) -> bool:
	if is_instance_valid(figur): figur.sage(s)
	return true
func _heile(z: int) -> void: var n := sp.ninja; n.leben = mini(n.leben + z, n.maxLeben); sp.klang.spiel("ting", n.global_position, -3., .7); sp.druckwelle(n.global_position, 1.8, Spiel.JADE, .6, true)
func _wunde(z := 1) -> void: var n := sp.ninja; n.leben = maxi(1, n.leben - z); sp.blut.spritz(n.global_position + Vector3(0, 1.1, 0), Blut.zufall().normalized(), .7); sp.klang.spiel("schnitt1", n.global_position, -3.); sp.gefahr = .8
func _mon(z: int) -> void: L.mon += z; L.monGesamt += z; sp.klang.spiel("muenze", sp.ninja.global_position, -1., .9)
func _karten(a: int, doppelt := false) -> void: L.art = a; L.noch = 1; L.doppelt = doppelt; L._wahl()
func _einsatz() -> String: var K := _eigene(L); K.sort(); return K[hash(L.stufe * 7 + L.begegnet.size()) % K.size()]
func _kampf(wellen: Array[int], folge: String, danach: Callable) -> void:
	_fertig(); L._tore_weg(); L.wellen = wellen; L.folge = folge; L.eigenEnde = danach; L.phase = Lauf.KAMPF; sp.welle = 0; sp.pause = .7; sp.ninja.nadeln = sp.ninja.maxNadeln; sp.klang.ziel = .7
func _wieder_auf() -> void: L._tore_auf()

# ---- Was geschieht
func _w_hilf() -> bool: _wunde(); Begleiter.hilf(sp, "wolf"); L.folgen["wolf"] = true; return _sagt("You smell like paper. I will find you.")
func _w_nimm() -> bool:
	sp.blut.stoss(ort + Vector3(0, .8, 0), Vector3.ZERO, 2.4, true, .6); _sagt("Yes. That is how we would have done it."); _karten(Lauf.KLINGE); return true
func _duell(gewonnen: Callable, verloren: Callable) -> bool:
	var e := sp.ninja.erlitten; _kampf([1] as Array[int], ".", func() -> void:
		if sp.ninja.erlitten == e: sp.klang.spiel("gong", Vector3.ZERO, -4., 1.4); gewonnen.call(); sp.nach(2.2, func() -> void: Begleiter.hilf(sp, "moench"), L); _sagt("Not once. He will be quiet for a week. Thank you.")
		else: verloren.call(); _sagt("Ah. There. He saw it too. Now I must hear about it.")
		_wieder_auf()); return true
func _w_wette(k: String) -> bool: return _duell(func() -> void: L.hoch(k); L.hoch(k); sp.anzeige.meldung("The Silent Wager", "%s grows." % Lauf.GABEN[k][1]), func() -> void: L.verliere(k); sp.anzeige.meldung("The Silent Wager", "%s is gone." % Lauf.GABEN[k][1]))
func _w_mon() -> bool: return _duell(func() -> void: _mon(90), func() -> void: pass)
func _andere(k: String) -> String:
	var s: int = Lauf.GABEN[k][0]; var K: Array = Lauf.GABEN.keys().filter(func(x: String) -> bool: return Lauf.GABEN[x][0] in Lauf.SCHULEN and Lauf.GABEN[x][0] != s and L.hat(x) == 0 and L._offen(x) and L.ersetzt(x) == "" and x not in ["herz", "kuerbis", "tinte", "koecher"]); if K.is_empty(): return ""
	return K[L.wurf.randi_range(0, K.size() - 1)]
func _wende(k: String, mehr: int) -> String:
	var r := L.hat(k); L.verliere(k); var x := _andere(k); if x == "": L.gaben[k] = r; return k
	L.gib(x); for i in r - 1 + mehr: L.hoch(x)
	return x
func _w_tausch(k: String) -> bool: var x := _wende(k, 0); sp.anzeige.meldung(Lauf.GABEN[x][1], Lauf.GABEN[x][3]); return _sagt("And there it is. Please do not ask where the other one went.")
func _w_alles() -> bool:
	var K := _eigene(L); L.mische(K); var N_: Array[String] = []; for k: String in K.slice(0, 3): N_.append(str(Lauf.GABEN[_wende(k, 1)][1]))
	sp.anzeige.meldung("Turned Over", ", ".join(N_)); return _sagt("Three! My hands are shaking. Yours are not. How rude.")
func _w_faehre() -> bool: L.folgen["faehre"] = true; L._tore_weg(); L._tore_auf(); return _sagt("Sit in the middle. Do not look at the bottom, there is none.")
func _w_rudern() -> bool: _wunde(); _sagt("You are going in circles. It is a good circle."); _karten(Lauf.WIND); return true
func _w_einmal() -> bool: L.folgen["glocke"] = true; sp.klang.spiel("gong", ort, 1., .8); sp.ruettel = .5; sp.druckwelle(ort, 5., Spiel.JADE, .8, true); return true
func _w_dreimal() -> bool:
	for i in 3: sp.nach(.01 + .45 * i, func() -> void: sp.klang.spiel("gong", ort, 2., .7); sp.ruettel = .6; sp.druckwelle(ort, 5., Spiel.GOLD, .7, true), L)
	_kampf([Lauf.HAUPTMANN] as Array[int], "", func() -> void: _wieder_auf(); _karten([Lauf.KLINGE, Lauf.WIND, Lauf.LICHT, Lauf.BLUT, Lauf.HERZ][L.wurf.randi_range(0, 4)], true)); return true
func _w_spiegel() -> bool:
	var n := sp.ninja; n.maxLeben = maxi(2, n.maxLeben - 1); n.leben = mini(n.leben, n.maxLeben); var K := L.gaben.keys().filter(func(k: String) -> bool: return Lauf.GABEN[k][0] in Lauf.SCHULEN + [Lauf.SIEGELART] and L._nochmal(k)); sp.klang.spiel("einzug", ort, -2.)
	if K.is_empty(): _karten(Lauf.LICHT); return true
	var k: String = K[L.wurf.randi_range(0, K.size() - 1)]; L.hoch(k); sp.anzeige.meldung(str(Lauf.GABEN[k][1]) + " " + Lauf.roem(L.hat(k)), "The one in the mirror wears a face."); return true
func _w_bruch() -> bool: _wunde(); sp.ninja.maxNadeln += 2; sp.ninja.nadeln += 2; sp.klang.spiel("bruch", ort, 1., 1.2); sp.ruettel = .6; sp.funke(ort + Vector3(0, 1.1, 0), 2.4); return true
func _w_raub() -> bool: _mon(55); _kampf([Lauf.HAUPTMANN] as Array[int], "", _wieder_auf); return true
func _w_name() -> bool: L.gib("atem" if L.hat("atem") == 0 else "leben"); return true
func _w_hand(h: int) -> bool:
	if L.wurf.randi_range(0, 1) == h: _sagt("You found it! Nobody finds it. I will have to hide better."); _karten([Lauf.KLINGE, Lauf.WIND, Lauf.LICHT, Lauf.BLUT, Lauf.HERZ][L.wurf.randi_range(0, 4)], true)
	else: _wunde(); _sagt("That was the wasp. His name is Ichi. He is sorry.")
	return true
func _paar() -> String: var K := Lauf.GABEN.keys().filter(func(k: String) -> bool: return Lauf.GABEN[k][0] == Lauf.PAAR and L.hat(k) == 0 and (Lauf.GABEN[k][5] as Array).all(func(x: int) -> bool: return L.traegt(x) > 0)); return "" if K.is_empty() else K[hash(L.stufe * 11 + K.size()) % K.size()]
func _w_naht() -> bool:
	var p := _paar(); _wunde(2); _sagt("Hold still. It only hurts where the needle is.")
	if p != "": L.gib(p); sp.anzeige.meldung(Lauf.GABEN[p][1], Lauf.GABEN[p][3])
	else: _karten(Lauf.BLUT, true)
	return true
func _w_naehen() -> bool: var n := sp.ninja; n.maxLeben = maxi(2, n.maxLeben - 1); n.leben = n.maxLeben; n.innen = 0.; _heile(0); return _sagt("There. A little shorter than before. Everyone is, after.")
