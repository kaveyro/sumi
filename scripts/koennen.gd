class_name Koennen
# The Copybook: jeder Lauf bringt Uebung, Uebung hebt die Stufe, jede Stufe gibt einen Punkt fuer den Baum mit sieben Zweigen. Umlernen kostet nichts.
# Gilt auf dem Weg und auf der langen Rolle. Tagesrolle, Meisterprobe und Uebungsraum bleiben ohne, dort soll fuer alle dasselbe gelten
const HOECHST := 45
const ZWEIGE := [["STEEL", 16, Color(.92, .3, .22)], ["HAND", 33, Color(.96, .76, .3)], ["BODY", 20, Color(.95, .5, .6)], ["INK", 18, Color(.25, .82, .64)], ["WIND", 17, Color(.5, .74, .98)], ["SLEEVE", 68, Color(.72, .76, .84)], ["BLOOD", 19, Color(.86, .1, .12)]]
# Kennung: [Zweig, Zeile, Seite, Raenge, Wert je Rang, Name, Satz]. Zeile 0 ist frei, 1 braucht einen Punkt im Zweig, 2 drei, 3 fuenf, 4 sieben. In Zeile 4 stehen zwei Meisterschaften, von denen nur eine gilt
const BAUM := {
	"schaerfe": [0, 0, 0, 3, 3, "Sharp Edge", "Every cut deals %d%% more damage."], "gewicht": [0, 1, -1, 3, 8, "Heavy Wrist", "Your cuts push and stagger %d%% harder."], "letzter": [0, 1, 1, 2, 8, "Last Stroke", "The final cut of a chain deals %d%% more damage."], "lauf": [0, 2, 0, 1, 25, "Running Cut", "A cut out of a dash deals %d%% more damage."], "schwung": [0, 3, 0, 1, 15, "Still Falling", "For five seconds after a finisher you cut %d%% faster."],
	"ruhig": [1, 0, 0, 3, 4, "Steady Hand", "Your window to deflect is %d%% wider."], "hart": [1, 1, -1, 3, 8, "Hard Answer", "Every deflection breaks %d%% more of their stance."], "weich": [1, 1, 1, 2, 12, "Soft Guard", "Blocked blows leave %d%% less inner wound."], "antwort": [1, 2, 0, 1, 30, "The Reply", "Your next cut within two seconds of a perfect deflection deals %d%% more damage."], "fuenf": [1, 3, 0, 1, 1, "Five Bells", "Five perfect deflections without a wound give back %d health, once per room."],
	"papier": [2, 0, 0, 2, 1, "Thicker Paper", "You set out with %d more health."], "narbe": [2, 1, -1, 3, 10, "Old Scars", "After a wound nothing can touch you for %d%% longer."], "flasche": [2, 1, 1, 1, 1, "Second Gourd", "You carry %d more gourd."], "rast": [2, 2, 0, 1, 2, "A Good Night", "Beating a master gives back %d more health."], "nochnicht": [2, 3, 0, 1, 2, "Not Yet", "Once per run you get up again, with %d health."],
	"nass": [3, 0, 0, 3, 1, "Wet Brush", "You enter every room with %d third%s of an ink more."], "last": [3, 1, -1, 3, 7, "Heavy Seal", "Your talismans burst %d%% harder."], "tropfen": [3, 1, 1, 2, 15, "Steady Drip", "Deflections put %d%% more ink on your brush."], "brunnen": [3, 2, 0, 1, 1, "Deep Well", "You can hold %d more ink."], "rueck": [3, 3, 0, 1, 1, "Nothing Wasted", "A foe slain by a talisman gives back %d ink."],
	"fuss": [4, 0, 0, 3, 2, "Light Feet", "You move %d%% faster."], "atem": [4, 1, -1, 3, 12, "Long Breath", "You are ready to dash again %d%% sooner."], "schatten": [4, 1, 1, 2, 8, "Thin as Paper", "Nothing can touch you for %d%% longer while you dash."], "aermel": [4, 2, 0, 1, 15, "Deep Sleeve", "Foes drop %d%% more mon."], "luft": [4, 3, 0, 1, 1, "Step on Air", "You can dash %d more time before you need the ground."],
	"wurfarm": [5, 0, 0, 3, 8, "Throwing Arm", "What you throw or shoot deals %d%% more damage."], "griffbereit": [5, 1, -1, 3, 12, "Full Sleeves", "Needles and arrows return to your sleeve %d%% sooner."], "sehne": [5, 1, 1, 2, 12, "Loose Wrist", "You throw and draw %d%% faster."], "nadelkissen": [5, 2, 0, 1, 30, "Second Sting", "Bursting needles, returning stars and full draws deal %d%% more damage."], "tasche": [5, 3, 0, 1, 1, "Hidden Pocket", "You carry %d more needle, star or arrow."],
	"rotdurst": [6, 0, 0, 3, 8, "Thirst", "Blood fills the demon's bar %d%% faster."], "rotklinge": [6, 1, -1, 3, 7, "Red Edge", "A blade soaked in blood cuts %d%% harder."], "teich": [6, 1, 1, 2, 12, "Wide Pools", "Pools of blood grow %d%% larger."], "lange": [6, 2, 0, 1, 3, "Long Night", "The demon stays %d seconds longer."], "fest": [6, 3, 0, 1, 2, "The Feast", "A finisher as the demon gives back %d seconds."],
	"eisen": [0, 4, -1, 1, 50, "Two Strokes", "The last cut of a chain falls twice, the second time with %d%% of its force."], "richter": [0, 4, 1, 1, 15, "The Headsman", "Any cut finishes a foe with less than %d%% health. Masters are spared."], "spiegelh": [1, 4, -1, 1, 80, "Mirror Hand", "A perfect deflection deals %d%% of a cut to whoever struck."], "dritte": [1, 4, 1, 1, 3, "Third Bell", "Every third perfect deflection breaks %d times as much of their stance."], "zorn": [2, 4, -1, 1, 40, "Cornered", "With one health left you deal %d%% more damage."], "mahl": [2, 4, 1, 1, 5, "Red Meal", "Every %d finishers give back one health."], "echo": [3, 4, -1, 1, 35, "Second Copy", "A talisman costs no ink, %d%% of the time."], "quell": [3, 4, 1, 1, 1, "Open Well", "A finisher gives %d ink more."], "nachbild": [4, 4, -1, 1, 60, "Cutting Wind", "Dashing through a foe deals %d%% of a cut."], "sog": [4, 4, 1, 1, 30, "Slipstream", "For a second after a dash you deal %d%% more damage."], "gratis": [5, 4, -1, 1, 30, "Endless Sleeve", "A needle or an arrow costs nothing, %d%% of the time."], "fernweh": [5, 4, 1, 1, 35, "Far Shore", "What you throw deals %d%% more damage from a distance."], "hoerner": [6, 4, -1, 1, 25, "Longer Horns", "As the demon you deal %d%% more damage."], "ebbe": [6, 4, 1, 1, 2, "Red Tide", "The demon's last burst gives back %d health."]}
const BRAUCHT := [0, 1, 3, 5, 7]
static var ep := 0; static var stand := {}; static var gewinn := 0; static var vorher := 1      # Uebung insgesamt, gelernte Raenge, was der letzte Lauf brachte
static var fuenf := 0; static var fuenf_da := true; static var auf_ := false; static var antwort := 0.; static var mahl := 0; static var dashU := -9.      # nur im Lauf
static func bis(st: int) -> int: var n := mini(st, 30) - 1; return 80 * n + 17 * n * (n - 1) / 2 + 420 * maxi(0, st - 30)      # Uebung, die man fuer diese Stufe braucht
static func stufe() -> int:
	var s := 1; while s < HOECHST and ep >= bis(s + 1): s += 1
	return s
static func anteil() -> float: var s := stufe(); return 1. if s >= HOECHST else float(ep - bis(s)) / (bis(s + 1) - bis(s))
static func rang(k: String) -> int: return int(stand.get(k, 0))
static func verteilt() -> int:
	var n := 0; for k: String in stand: n += int(stand[k])
	return n
static func punkte() -> int: return stufe() - verteilt()      # schon die erste Stufe bringt einen
static func im_zweig(z: int) -> int:
	var n := 0; for k: String in stand: if int(BAUM[k][0]) == z: n += int(stand[k])
	return n
static func offen(k: String) -> bool: return im_zweig(BAUM[k][0]) >= int(BRAUCHT[BAUM[k][1]])
# Zwei Meisterschaften stehen nebeneinander, gelernt wird nur eine. Leer, wenn die andere nicht gewaehlt ist
static func andere(k: String) -> String:
	if int(BAUM[k][1]) != 4: return ""
	for j: String in stand: if j != k and int(BAUM[j][1]) == 4 and BAUM[j][0] == BAUM[k][0]: return j
	return ""
static func lernbar(k: String) -> bool: return punkte() > 0 and andere(k) == "" and rang(k) < int(BAUM[k][3]) and offen(k)
static func lerne(k: String) -> bool:
	if not lernbar(k): return false
	stand[k] = rang(k) + 1; Werk.sichere(); return true
static func vergiss() -> void: stand = {}; Werk.sichere()
static func satz(k: String, r: int) -> String: var s: String = BAUM[k][6]; var w := r * int(BAUM[k][4]); return s % [w, "" if w == 1 else "s"] if s.count("%s") > 0 else s % w
# Was ein Lauf bringt: Raeume, Gegner, Paraden, Finisher und besiegte Meister. Auch ein kurzer Lauf zaehlt
static func verdient(L: Lauf) -> int:
	if L.sp.uebung or L.modus in ["werk", "lehre", "ring", "erinnerung"]: return 0
	var r := L.stufe if L.sieg else L.stufe - 1; var x := 10 * r + 2 * L.sp.getoetet_n + L.sp.ninja.paraden + 3 * L.sp.ninja.finisher
	for a in L.route.slice(0, r): x += {Lauf.KRANICH: 30, Lauf.KOENIG: 45, Lauf.GLOCKE: 70, Lauf.WEISS: 70, Lauf.SPIELER: 70, Lauf.ARCHIV: 70, Lauf.THRON: 75, Lauf.FAEHRE: 75, Lauf.SHOGUN: 90, Lauf.MALER: 140}.get(a, 0)
	return maxi(5, roundi(x * (1. + .05 * Woche.zahl(L))))
static func gib(L: Lauf) -> void: vorher = stufe(); gewinn = verdient(L); ep = mini(ep + gewinn, bis(HOECHST))

# ---- Wirkung. 0, wo der Baum nicht gilt
static func w(L: Lauf, k: String) -> int: return rang(k) * int(BAUM[k][4]) if stand.has(k) and L != null and L.modus in ["", "rolle", "werk"] and not L.sp.uebung else 0
static func beginn(L: Lauf) -> void:
	fuenf = 0; fuenf_da = true; auf_ = false; antwort = 0.; mahl = 0; dashU = -9.; var n := L.sp.ninja; if L.modus == "werk": return
	var x := w(L, "papier"); n.maxLeben += x; n.leben += x; x = w(L, "flasche"); n.maxFlaschen += x; n.flaschen += x; n.maxTinte += w(L, "brunnen")
static func raum() -> void: fuenf = 0; fuenf_da = true
static func schaden(n: Ninja) -> float:
	var L := n.sp.lauf; var f := 1. + .01 * w(L, "schaerfe") + (.01 * w(L, "letzter") if n.schluss() else 0.) + (.01 * w(L, "lauf") if n.ausDash else 0.); if antwort > n.sp.uhr: f += .01 * w(L, "antwort"); antwort = 0.
	if n.leben == 1: f += .01 * w(L, "zorn")
	if n.sp.uhr - dashU < 1.2: f += .01 * w(L, "sog")
	return f
# Die Meisterschaften am Ort des Geschehens
static func hieb(sp: Spiel, g: Samurai, r: Vector3) -> void:
	var x := w(sp.lauf, "richter"); if x == 0 or g.boss or not g.lebt() or g.leben > g.lebenMax * .01 * x: return
	sp.nach(.07, func() -> void: if is_instance_valid(g) and g.lebt() and not g.amEnde: sp.klang.spiel("iai", g.global_position, -5., 1.3); sp.treffer_gezaehlt(1); g.treffer(g.leben + 1., r, r.cross(Vector3.UP), Basis(Vector3.UP, Ninja.winkel(r)) * Basis(Vector3.BACK, .15), 1.44, 1.5), g)
static func konter(sp: Spiel, g: Samurai, d: Vector3, kraft: float) -> void:
	if w(sp.lauf, "dritte") > 0 and sp.ninja.paraden % 3 == 0 and g.lebt():
		g.haltung -= kraft * (w(sp.lauf, "dritte") - 1); sp.klang.spiel("gong", g.global_position, -6., 1.5); if g.haltung <= 0. and g.zustand not in [Samurai.PRALL, Samurai.OFFEN]: g.brich()
	var x := w(sp.lauf, "spiegelh"); if x > 0: sp.nach(.07, func() -> void: if is_instance_valid(g) and g.lebt(): sp.trifft(g, .00625 * x * sp.macht(), d, .4), g)
static func dash(n: Ninja) -> void:
	dashU = n.sp.uhr; var x := w(n.sp.lauf, "nachbild"); if x == 0: return
	for g: Samurai in n.sp.gegner.duplicate(): if is_instance_valid(g) and not g in n.dashHit and g.lebt() and g.global_position.distance_to(n.global_position) < 1.3: n.dashHit.append(g); n.sp.klang.spiel("schnitt1", g.global_position, -4.); n.sp.trifft(g, .00625 * x * n.sp.macht(), n.ziel)
static func finisher(n: Ninja) -> void:
	var L := n.sp.lauf; n.tinte = minf(n.tinte + w(L, "quell"), n.maxTinte); var x := w(L, "mahl"); if x == 0: return
	mahl += 1; if mahl >= x and n.leben > 0 and n.leben < n.maxLeben: mahl = 0; n.leben += 1; n.sp.klang.spiel("ting", n.global_position, -4., .8); n.sp.blut.stoss(n.global_position + Vector3(0, 1.1, 0), Vector3.UP, 1.6, true, .4)
# Nach einer genauen Parade
static func pariert(n: Ninja) -> void:
	var L := n.sp.lauf; if w(L, "antwort") > 0: antwort = n.sp.uhr + 2.
	if w(L, "fuenf") == 0 or not fuenf_da: return
	fuenf += 1; if fuenf < 5 or n.leben >= n.maxLeben: return
	fuenf_da = false; n.leben += 1; n.sp.klang.spiel("gong", n.global_position, -6., 1.6); n.sp.druckwelle(n.global_position, 1.6, Spiel.JADE, .6, true)

static func lies(c: ConfigFile) -> void:
	ep = 0; stand = {}; gewinn = 0; vorher = 1; if c == null: return
	if not c.has_section_key("koennen", "ep"):      # wer schon gespielt hat, faengt nicht bei null an, hoechstens aber auf Stufe acht
		ep = mini(int(Werk.summe["tote"]) * 2 + int(Werk.summe["paraden"]) + int(Werk.summe["finisher"]) * 3, bis(8)); return
	ep = clampi(int(c.get_value("koennen", "ep", 0)), 0, bis(HOECHST)); var s: Dictionary = c.get_value("koennen", "stand", {})
	for k: String in s: if BAUM.has(k): stand[k] = clampi(int(s[k]), 1, int(BAUM[k][3]))
	if punkte() < 0: stand = {}
static func schreib(c: ConfigFile) -> void: c.set_value("koennen", "ep", ep); c.set_value("koennen", "stand", stand)
