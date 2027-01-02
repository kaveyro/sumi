class_name Erinnerung extends Node3D
# Memories: kurze Szenen aus dem Leben von The Painter. Wer einem Bewohner ein Lost Thing zurueckgebracht hat, kann hinter dem Wandschirm nachspielen, was daran haengt.
# Gespielt wird mit dem Koerper des Ninja in anderer Gestalt. Nichts davon zaehlt zu einem Lauf, sterben kann man nicht.
# [Name, Satz im Menue, was man dafuer gefunden haben muss, Schauplatz, Gestalt [Leib, Kopf, Waffe, Groesse, Akzent, Glut] oder "katze", Tempo, Bild auf dem Wandschirm, Aufgabe, Schlag-Wort]
const ALLE := {
	"kamm": ["Hold Still", "She had to sit for him. She was not good at it.", "kamm", "werkstatt", ["samurai_taenzerin", "kopf_taenzerin", "", 1.02, Vector3(.95, .24, .2), Vector3(1., .4, .3)], .62, "taenzerin", "Fetch the comb while he looks at the paper", "throw"],
	"napf": ["The Part That Walks Away", "Black, rude, slept on wet paper.", "napf", "werkstatt", "katze", .72, "katze", "Seven things are standing on seven tables", "paw"],
	"reiher": ["Forty Mornings", "Four o'clock, behind the house. Something white in the water.", "feder", "gasse", ["samurai_reiher", "kopf_reiher", "nodachi", 1.2, Vector3(.86, .5, .62), Vector3(1., .5, .6)], .4, "reiher", "Stand still. Strike when a fish is close", "strike"],
	"tuer": ["Nobody Passes", "A doorway, a stick, and one rule.", "kreisel", "werkstatt", ["samurai_alte", "kopf_papierne", "wanderstab", .68, Vector3(.84, .68, .42), Vector3(1., .9, .6)], .9, "papierne", "Nobody passes", "nobody passes"],
	"skizze": ["Somebody Brave", "He was twenty, and he had never hit anybody.", "skizze", "skizze", ["samurai_maler", "kopf_maler", "malpinsel", 1., Vector3(.72, .03, .04), Vector3(1., .12, .08)], 1., "maler", "Stay standing", "strike"],
	"garten": ["Around by the Garden", "The last one is not a thing. It is an evening.", "", "werkstatt", ["samurai_maler", "kopf_maler2", "", 1.08, Vector3(.5, .32, .24), Vector3(1., .6, .3)], .44, "maler2", "Go home", ""]}
const VOR := {
	"kamm": ["heron", ["He said, hold still. This is how it went.", "When he looks at the paper, you may move. When he looks at you, you are a picture.", "There is a comb on the table over there. You will know what to do with it."]],
	"napf": ["inkstone", ["She was black, and rude, and she walked across everything.", "He is trying to work. You are a cat.", "I do not think I have to explain it."]],
	"reiher": ["heron", ["Four in the morning. The river behind the house.", "He sat on the bank for forty mornings and thought he was watching me.", "Stand still. If you move, they know. When one is close enough, be quick."]],
	"tuer": ["gate", ["There was a boy before there was a gate.", "He had a stick, and a doorway, and one rule.", "Stand here. No. Wider. Now nobody passes."]],
	"skizze": ["shade", ["He was twenty. He had never hit anybody.", "He drew what he was afraid of. Then he drew himself in front of it.", "Badly. Then he did it again."]],
	"garten": ["inkstone", ["All ten are home. So there is one left, and it is not a thing.", "It is evening. He is tired. There is light in the house."]]}
const NACH := {
	"kamm": [["heron", ["It hit him on the ear.", "He drew that too. Later he put the drawing in the stove, because she was laughing in it, and he could not look at it.", "He kept the comb."]]],
	"napf": [["inkstone", ["One evening in autumn she went out through the garden, the way she always did.", "He sat down and drew her before it got dark. He got as far as the hips.", "He could draw everything about her except this."]]],
	"reiher": [["heron", ["He never saw one miss. He thought we were patient.", "We were hungry. But it is a nice thought, and he drew it very well."]]],
	"tuer": [["painter", ["Good evening. Would you let me through? Please."]], ["kind", ["Nobody passes."]], ["painter", ["I see. Then I will go around by the garden."]], ["gate", ["He had the word for it. It was on the back of the order the whole time."]]],
	"skizze": [["shade", ["He did not win. Look at the sheet. He is just still standing.", "First attempt at somebody brave. There was no second one. He thought it had not worked."]]],
	"garten": [["inkstone", ["He did this every evening, for six years. It was forty steps longer. I counted them.", "Then the boy grew up, and nobody stood in the door any more.", "He still went around by the garden."]]]}
static var gespielt := {}
static func offen(k: String) -> bool: return Fund.da(ALLE[k][2]) if ALLE[k][2] != "" else Fund.zahl() >= Fund.ALLE.size()
static func zahl() -> int: return ALLE.keys().filter(offen).size()
static func neue() -> int: return ALLE.keys().filter(func(k: String) -> bool: return offen(k) and not gespielt.has(k)).size()
static func braucht(k: String) -> String: return "needs all ten Lost Things" if ALLE[k][2] == "" else "needs " + str(Fund.ALLE[ALLE[k][2]][0]).left(1).to_lower() + str(Fund.ALLE[ALLE[k][2]][0]).substr(1)
static func lies(c: ConfigFile) -> void:
	gespielt = {}; if c == null: return
	for k: Variant in c.get_value("werk", "erinnerungen", []): if ALLE.has(k): gespielt[k] = true
const TUER := Vector3(0, 0, 10.4); const STUHL := Vector3(-5.2, 0, 1.2); const MALT := Vector3(1.6, 0, 1.); const KAMMTISCH := Vector3(6.6, 0, 5.4)
const TISCHE := [Vector3(-6.4, 0, -1.2), Vector3(-3.4, 0, -4.4), Vector3(3.4, 0, -4.2), Vector3(7., 0, -1.6), Vector3(7.2, 0, 5.2), Vector3(-5.2, 0, 5.4), Vector3(1.6, 0, 5.6)]
var id := ""; var sp: Spiel; var A: Array; var t := 0.; var n := 0; var soll := 1; var teil := 0; var aufgabe := ""; var feld := Control.new(); var laeuft := false; var schluss := false; var katze: Katze; var leer := 0.; var maler: Statist; var leute: Array[Dictionary] = []; var dinge: Array[Dictionary] = []; var fische: Array[Dictionary] = []; var schlugen := false; var spur := Vector3.INF; var schaut := false; var schautT := 3.; var durch := 0; var zaehler := 0; var pfote := 0.; var hat_kamm := false; var fleck := Vector3.INF; var feder := 0.
func _init(s: Spiel, k: String) -> void: sp = s; id = k; A = ALLE[k]
func tempo() -> float: return float(A[5])
func kampf() -> bool: return id == "skizze"
func _ready() -> void:
	feld.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); feld.mouse_filter = Control.MOUSE_FILTER_IGNORE; feld.draw.connect(_male); sp.anzeige.schilder.add_sibling(feld); tree_exiting.connect(feld.queue_free); var N_ := sp.ninja; aufgabe = A[7]
	if A[4] is Array: _gestalt(A[4])
	else: N_.visible = false; katze = Katze.new(sp); katze.an = N_; add_child(katze); katze.global_position = N_.position
	N_.flaschen = 0; N_.maxFlaschen = 0; if not kampf(): N_.tinte = 0.
	match id:
		"kamm":
			N_.position = STUHL; N_.yaw = Ninja.winkel(MALT - STUHL); _ding("fd_tisch", KAMMTISCH, 0.); _ding("fd_kamm", KAMMTISCH + Vector3(0, .62, 0), .5, 1.5); maler = _person("maler", MALT, STUHL); maler.art = "kniet"; _ding("fd_skizze", MALT + Vector3(-1.2, .04, .2), 1.4, 2.4); soll = 3
		"napf":
			var D := ["fd_napf", "fd_tusche", "fd_kreisel", "fd_lampe", "fd_buch", "fd_schluessel", "fd_maske"]; for i in 7: _ding("fd_tisch", TISCHE[i], i * 1.3); dinge.append({"m": _ding(D[i], TISCHE[i] + Vector3(0, .62, 0), i * .9, 1.5), "o": TISCHE[i], "weg": false})
			soll = 7; maler = _person("maler", Vector3(0, 0, -1.2), Vector3(0, 0, 4.)); maler.art = "kniet"; N_.position = Vector3(0, 0, 8.)
		"reiher": soll = 6; N_.position = sp.halte(Vector3(0, 0, .5), .6)
		"tuer": soll = 14; N_.position = TUER + Vector3(0, 0, .6); N_.yaw = PI
		"skizze": soll = 3; sp.gemalt.male(Vector3.ZERO, 5., 255.)
		"garten":
			N_.position = Vector3(0, 0, 17.); N_.yaw = 0.; var j := _person("papierne", TUER, Vector3(0, 0, 30.)); j.scale = Vector3.ONE * .66; j.hoehe = 2.5; leute.append({"f": j}); soll = 1
	sp.kamZiel = N_.position; sp.gemalt.an = true; sp.gemalt.leere(N_.position, 6.5); for v: ShaderMaterial in sp.verdeck: v.set_shader_parameter("gemalt_an", 1.)
	sp.nach(1., _vor, self)
func _gestalt(G: Array) -> void:
	var N_ := sp.ninja; N_.kostuem = G; N_.ruestung("katana" if G[2] != "malpinsel" else "pinsel"); N_.schwert.visible = G[2] != ""; if G[2] != "" and Modell.gibt(G[2]): N_.schwert.mesh = Modell.netz(G[2], Modell.lade(G[2]))
func _ding(m: String, o: Vector3, dreh: float, gr := 1.) -> MeshInstance3D:
	var k := MeshInstance3D.new(); k.mesh = Modell.netz(m, Modell.lade(m)); k.material_override = sp.arenaM.material_override; add_child(k); k.global_position = o; k.rotation.y = dreh; k.scale = Vector3.ONE * gr; return k
const LEUTE := {"maler": ["samurai_maler", "kopf_maler", 1.06, Vector3(.5, .32, .24), Vector3(1., .6, .3)], "papierne": ["samurai_alte", "kopf_papierne", .66, Vector3(.84, .68, .42), Vector3(1., .9, .6)], "haendler": ["samurai_haendler", "kopf_haendler", .96, Vector3(.93, .6, .34), Vector3(1., .72, .3)], "moench": ["samurai_moench", "kopf_moench", .98, Vector3(.36, .5, .86), Vector3(.7, .85, 1.)], "ronin": ["samurai_ronin", "kopf_ronin", .98, Vector3(.36, .5, .92), Vector3(.35, .65, 1.)], "taenzerin": ["samurai_taenzerin", "kopf_taenzerin", .98, Vector3(.95, .24, .2), Vector3(1., .4, .3)], "traeger": ["samurai_traeger", "kopf_traeger", 1., Vector3(.4, .62, .78), Vector3(.45, .85, 1.)]}
func _person(w: String, o: Vector3, blick: Vector3) -> Statist:
	var P: Array = LEUTE[w]; var f := Statist.new(); f.sp = sp; add_child(f); f.richte(P[0], P[1], ""); f.scale = Vector3.ONE * float(P[2]); f.hoehe = 3.5 * float(P[2]); f.setze("akzent", P[3]); f.setze("glut", P[4]); f.global_position = o; f.schaut = blick; f.yaw = Ninja.winkel(blick - o); f.stimme = "painter" if w.begins_with("maler") else "mann"; return f
func _vor() -> void:
	if Stimmen.stumm: laeuft = true; return
	sp.anzeige.rede.auf(VOR[id][0], PackedStringArray(VOR[id][1]), func() -> void: laeuft = true; t = 0.)
func _fertig() -> void:
	if schluss: return
	schluss = true; sp.klang.spiel("gong", sp.ninja.position, -6., 1.2); sp.nach(1.3, _rede_nach.bind(0), self)
func _rede_nach(i: int) -> void:
	var R: Array = NACH[id]; if i >= R.size() or Stimmen.stumm: _lohn(); return
	sp.anzeige.rede.auf(R[i][0], PackedStringArray(R[i][1]), _rede_nach.bind(i + 1))
func _lohn() -> void:
	sp.uebung = false; if not gespielt.has(id):
		gespielt[id] = true; Werk.pigment += 20; sp.tat("erinnert"); if gespielt.size() >= ALLE.size(): sp.tat("alleerinnert")
		Werk.sichere(); sp.anzeige.meldung(A[0], "The folding screen has one more picture. 20 pigment.", true)
	heim()
func heim() -> void: sp.ins_atelier()
# Was die Tasten tun. true = hier erledigt, der Ninja macht nichts
func druck(a: String) -> bool:
	if not laeuft or schluss: return true
	if a in ["iai", "trank"]: return not kampf()
	match id:
		"kamm":
			if a == "hieb" and hat_kamm and pfote <= 0.: pfote = .5; sp.ninja.gebaerde("wisch", MALT); _wirf()
			return true
		"napf":
			if a == "hieb" and pfote <= 0.: pfote = .32; katze.pfote = .32; _tatze()
			return true
		"garten": return true
		"reiher": return a != "hieb"
	return false
func _process(dt: float) -> void:
	feld.queue_redraw(); t += dt; pfote -= dt; feder -= dt; var N_ := sp.ninja; if sp.anzeige.redet(): return
	sp.gemalt.male(N_.position, 7.5 if id != "garten" else 6., 900. * dt); if not laeuft or schluss: return
	if not kampf(): N_.leben = N_.maxLeben
	match id:
		"kamm": _still(dt)
		"napf": _spuren()
		"reiher": _fluss(dt)
		"tuer": _tuer(dt)
		"skizze": _mut(dt)
		"garten": _heimweg()
# ---- Hold Still: er schaut auf, er schaut aufs Papier
func _still(dt: float) -> void:
	var N_ := sp.ninja; schautT -= dt
	if schautT <= 0.:
		schaut = not schaut; schautT = randf_range(1.3, 2.4) if schaut else randf_range(1.5, 3.4) * (1. - .12 * zaehler); maler.schaut = Vector3.INF if schaut else MALT + Vector3(-1.2, 0, .2); feder = .45
		sp.klang.spiel("zieh" if schaut else "blink", maler.global_position, -10., 1.3 if schaut else .9); if schaut: sp.zeichen(maler.global_position + Vector3(0, 2.5, 0), 26)
	if schaut and feder < 0. and N_.v.length() > .6:
		zaehler = maxi(0, zaehler - 1); maler.sage(["Hold still.", "You moved.", "No. Back. The same as before.", "I had your neck. Now I have nothing."].pick_random()); sp.klang.spiel("laut_tief", maler.global_position, -8., 1.2); sp.blut.stoss(N_.position + Vector3(0, .8, 0), Vector3.ZERO, 2., false, .6); N_.position = STUHL; N_.v = Vector3.ZERO; sp.ninja.schal.fuss = Vector3.INF; schaut = false; schautT = 2.2; maler.schaut = MALT + Vector3(-1.2, 0, .2); durch += 1; return
	if not hat_kamm and N_.position.distance_to(KAMMTISCH) < 1.5: hat_kamm = true; n = 1; zaehler = 1; (get_children().filter(func(x: Node) -> bool: return x is MeshInstance3D)[1] as Node3D).visible = false; N_.gebaerde("heb", KAMMTISCH); sp.klang.spiel("ting", KAMMTISCH, -4., 1.2); aufgabe = "Get close enough, and throw it at him"
func _wirf() -> void:
	var N_ := sp.ninja; if N_.position.distance_to(MALT) > 4.2: maler.sage("I can hear you, you know."); sp.klang.spiel("leer", N_.position, -6.); return
	n = 3; hat_kamm = false; var k := _ding("fd_kamm", N_.position + Vector3(0, 1.2, 0), 0., 1.4); var von := k.position; sp.klang.spiel("nadel", von, -4.); var tw := create_tween(); tw.tween_method(func(u: float) -> void: k.position = von.lerp(MALT + Vector3(0, 1.3, 0), u) + Vector3(0, sin(u * PI) * .5, 0); k.rotation = Vector3(u * 14., u * 9., 0), 0., 1., .38)
	tw.tween_callback(func() -> void: sp.klang.spiel("parade", MALT, -4., 1.5); sp.funke(MALT + Vector3(0, 1.3, 0), 1.6, Spiel.GOLD); maler.sage("Ow!"); _fertig()); tw.tween_property(k, "position", MALT + Vector3(.9, .08, .6), .3)
# ---- The Part That Walks Away: sieben Dinge von sieben Tischen, dann hinaus in den Garten
func _tatze() -> void:
	sp.klang.spiel("nadel", katze.global_position, -14., 1.7)
	for d in dinge: if not d["weg"] and (d["o"] as Vector3).distance_to(sp.ninja.position) < 1.75: _stups(d); return
func _stups(d: Dictionary) -> void:
	d["weg"] = true; n += 1; var m: MeshInstance3D = d["m"]; var o: Vector3 = d["o"]; var r := o - sp.ninja.position; r.y = 0.; r = r.normalized(); var zu := o + r * 1.25; var von := m.position
	var tw := create_tween(); tw.tween_method(func(u: float) -> void: m.position = Vector3(lerpf(von.x, zu.x, u), .05 + von.y * (1. - u * u), lerpf(von.z, zu.z, u)); m.rotation = Vector3(r.z, 0, -r.x) * u * 2.4, 0., 1., .42)
	tw.tween_callback(_faellt.bind(zu, r, n))
	if n >= soll: teil = 1; aufgabe = "Go out"; soll = 1; n = 0
func _faellt(zu: Vector3, r: Vector3, nr: int) -> void:
	sp.klang.spiel("bruch", zu, -7., 1.2 + nr * .05); sp.blut.stoss(zu + Vector3(0, .2, 0), r, 2.2, false, .5); sp.blut.fleck(zu, Vector2(1.4, 1.2), randi() % 8, randf() * TAU, .8, 0., false)
	maler.sage(["Not that one.", "Please.", "I am working.", "That was the good one.", "Why?", "I saw that.", "... Good night, cat."][nr - 1])
func _spuren() -> void:      # Pfotenabdruecke, erst schwarz vom nassen Blatt, dann blasser
	var o := sp.ninja.position; if spur == Vector3.INF: spur = o
	if o.distance_to(spur) > .42: var r := (o - spur).normalized(); spur = o; zaehler += 1; sp.blut.fleck(o + r.rotated(Vector3.UP, PI / 2.) * (.09 if zaehler % 2 == 0 else -.09), Vector2(.22, .22), 2, Ninja.winkel(r), .85, 0., false)
	if teil == 1:
		if maler != null and o.z > 10.: maler.schaut = o
		n = 0; if o.z > 16.6: n = 1; _fertig()
		elif o.z > 11.: katze.setze_da(1. - .9 * smoothstep(13., 16.6, o.z))
# ---- Forty Mornings: Ruhig stehen, bis einer nah genug ist
func _fisch() -> void:
	var w := randf() * TAU; var q := randf_range(-.5, .5); var r := Vector3(cos(w), 0, sin(w)); var k := Node3D.new(); add_child(k); var m := MeshInstance3D.new(); m.mesh = Modell.netz("st_koi", Modell.lade("st_koi")); m.material_override = Koerper.material(); k.add_child(m); var s := MeshInstance3D.new(); s.mesh = Modell.netz("st_koi_schwanz", Modell.lade("st_koi_schwanz")); s.material_override = Koerper.material(); k.add_child(s); s.position = Vector3(0, 0, -.16)
	for x: MeshInstance3D in [m, s]: x.set_instance_shader_parameter("akzent", [Vector3(1., .42, .12), Vector3(.95, .1, .08), Vector3(.95, .9, .82)][randi() % 3])
	k.scale = Vector3.ONE * 1.3; k.position = sp.ninja.position - r * 7. + Vector3(r.z, 0, -r.x) * q; k.position.y = .06; fische.append({"k": k, "r": r, "v": 1.9 + .22 * n + randf() * .5, "scheu": false, "t": 0.})
func _platsch(o: Vector3) -> void: sp.druckwelle(Vector3(o.x, .05, o.z), .9, Vector3(.9, .95, 1.), .4, true); sp.klang.spiel("platsch", o, -9., randf_range(.9, 1.2))
func _fluss(dt: float) -> void:
	var N_ := sp.ninja; schautT -= dt; if schautT <= 0. and fische.size() < 3: schautT = randf_range(1.6, 3.); _fisch()
	var regt := N_.v.length() > .8; var schlag := N_.zustand == Ninja.HIEB; var neu_ := schlag and not schlugen; schlugen = schlag; if regt: leer = 0.
	else: leer += dt
	for i in range(fische.size() - 1, -1, -1):
		var f := fische[i]; var k: Node3D = f["k"]; f["t"] = float(f["t"]) + dt; var d := k.position.distance_to(N_.position); var v: float = f["v"]
		if not f["scheu"] and (regt and d < 4.5): f["scheu"] = true; f["r"] = (k.position - N_.position).normalized(); _platsch(k.position)
		if neu_ and not f["scheu"]:
			if d < 2.1: n += 1; _platsch(k.position); sp.klang.spiel("hieb2", k.position, -9., 1.5); sp.blut.stoss(k.position + Vector3(0, .3, 0), f["r"], 3., true, .6); sp.funke(k.position + Vector3(0, .5, 0), 1.8, Spiel.GOLD); k.queue_free(); fische.remove_at(i); sp.stopp = .06; neu_ = false; continue
			f["scheu"] = true; f["r"] = (k.position - N_.position).normalized(); _platsch(k.position)
		if f["scheu"]: v = 7.
		k.position += (f["r"] as Vector3) * v * dt; k.rotation.y = Ninja.winkel(-(f["r"] as Vector3)) + .18 * sin(float(f["t"]) * v * 3.); (k.get_child(1) as Node3D).rotation.y = .5 * sin(float(f["t"]) * v * 4.)
		if d > 8.5 and float(f["t"]) > 1.5: k.queue_free(); fische.remove_at(i)
	if n >= soll: _fertig()
# ---- Nobody Passes: vierzehn wollen hinein, am Ende einer, der fragt
func _gast() -> void:
	var w: String = ["haendler", "moench", "ronin", "taenzerin", "traeger"].pick_random(); var o := Vector3(randf_range(-9., 9.), 0, 17.4); var f := _person(w, o, TUER); var schnell := 1.5 + .13 * zaehler + randf() * .6; f.geh_hin(PackedVector3Array([Vector3(o.x * .45, 0, 14.2), TUER + Vector3(clampf(o.x * .12, -.8, .8), 0, -1.)]), TUER, schnell); leute.append({"f": f, "zu": true, "t": 0., "halt": randf() < .3 and zaehler > 3}); zaehler += 1
func _tuer(dt: float) -> void:
	var N_ := sp.ninja; schautT -= dt; if teil == 0 and schautT <= 0. and zaehler < soll + durch and leute.size() < 3: schautT = maxf(1.1, 3.2 - .14 * zaehler); _gast()
	var schlag := N_.zustand == Ninja.HIEB; var neu_ := schlag and not schlugen; schlugen = schlag
	for i in range(leute.size() - 1, -1, -1):
		var x := leute[i]; var f: Statist = x["f"]; x["t"] = float(x["t"]) + dt; var d := f.global_position - N_.position; d.y = 0.
		if x["zu"]:
			if x["halt"] and f.global_position.z < 14.: f.wartet = true; x["halt"] = false; f.sage(["Look, a bird.", "Is that your mother calling?", "I only want to see the door."].pick_random()); sp.nach(1.1, func() -> void: f.wartet = false; f.tempo = 4., f)
			if neu_ and d.length() < 2.3 and absf(angle_difference(N_.yaw, Ninja.winkel(d))) < 1.3:
				x["zu"] = false; n += 1; sp.stopp = .05; sp.klang.spiel("parade", f.global_position, -5., .8 + .03 * n); sp.funke(f.global_position + Vector3(0, .9, 0), 1.5); sp.blut.stoss(f.global_position + Vector3(0, .6, 0), d.normalized(), 2.6, false, .6)
				f.wartet = false; f.sage(["Ow. Good evening.", "Another time, then.", "Very strict here.", "I shall write a letter.", "My knee.", "Understood."].pick_random()); f.geh_hin(PackedVector3Array([f.global_position + d.normalized() * 1.2, Vector3(signf(f.global_position.x + .01) * 9., 0, 17.4)]), Vector3(0, 0, 40.), 2.6)
			elif f.global_position.z < TUER.z - .3:
				x["zu"] = false; durch += 1; sp.klang.spiel("leer", TUER, -4.); N_.gebaerde("wisch", TUER); f.sage("Thank you, thank you."); f.geh_hin(PackedVector3Array([Vector3(0, 0, 4.)]), Vector3.ZERO, 2.4)
		elif f.pfad.is_empty() or float(x["t"]) > 16.: f.queue_free(); leute.remove_at(i)
	if teil == 0 and n >= soll: teil = 1; aufgabe = "Nobody passes"; maler = _person("maler", Vector3(0, 0, 17.4), TUER); maler.geh_hin(PackedVector3Array([TUER + Vector3(0, 0, 3.)]), TUER, 1.5)
	if teil == 1 and maler.pfad.is_empty() and maler.global_position.z < 15. and N_.zustand == Ninja.FREI: _fertig()
# ---- Somebody Brave: er faellt, er zeichnet sich neu
func _mut(dt: float) -> void:
	var N_ := sp.ninja; schautT -= dt
	if N_.leben <= 2 or N_.zustand == Ninja.TOT:
		for g in sp.gegner: if is_instance_valid(g): sp.blut.stoss(g.global_position + Vector3(0, .8, 0), Vector3.ZERO, 3., false, .8); g.queue_free()
		sp.gegner.clear(); N_.leben = N_.maxLeben; N_.zustand = Ninja.FREI; N_.unverwundbar = 1.5; teil = 0; schautT = 1.6; durch += 1; sp.gemalt.leere(N_.position, 3.); sp.anzeige.meldung("Again", "He crumples the sheet and takes another.", false); sp.klang.spiel("bruch", N_.position, -4., 1.6); return
	sp.gegner = sp.gegner.filter(func(g: Variant) -> bool: return is_instance_valid(g)) as Array[Samurai]
	if schautT > 0. or not sp.gegner.is_empty() or N_.zustand == Ninja.FINAL: return
	if teil == 1: n += 1; teil = 0; schautT = 1.4; N_.leben = mini(N_.leben + 2, N_.maxLeben); sp.klang.spiel("ting", N_.position, -4., 1. + .1 * n); return
	if n >= soll: _fertig(); return
	teil = 1; sp.welle = 1
	if n == 2: sp.naechsterRang = 1; sp._spawne()
	else: for i in n + 1: sp.naechsterRang = 0; sp._spawne()
# ---- Around by the Garden: kein Kampf, nur der laengere Weg
const WEG := [Vector3(-11., 0, 15.), Vector3(-15.6, 0, 9.4), Vector3(-5.2, 0, 8.8), Vector3(1.6, 0, 3.2)]
const WEGSATZ := ["The pond is frozen at the edge.", "Somebody left a top on the step.", "There is a light on. There is always a light on.", ""]
func _heimweg() -> void:
	var N_ := sp.ninja; var j: Statist = leute[0]["f"]
	if teil == 0:
		if N_.position.z < 13.2: teil = 1; aufgabe = "Go around by the garden"; soll = WEG.size(); n = 0; _am_tor(j)
		return
	j.schaut = N_.position if N_.position.distance_to(j.global_position) < 7. else Vector3(0, 0, 30.); if N_.position.distance_to(TUER) < 2. and n < 2 and N_.position.z > TUER.z: N_.position = TUER + (N_.position - TUER).normalized() * 2.
	if n < WEG.size() and N_.position.distance_to(WEG[n]) < 1.8:
		if WEGSATZ[n] != "": sp.anzeige.zeile(WEGSATZ[n])
		n += 1; sp.klang.spiel("ting", N_.position, -12., .8 + .08 * n); if n >= WEG.size(): _fertig()
func _am_tor(j: Statist) -> void:
	if Stimmen.stumm: return
	sp.anzeige.rede.auf("kind", PackedStringArray(["Who goes there?"]), func() -> void: sp.anzeige.rede.auf("painter", PackedStringArray(["Only me."]), func() -> void: sp.anzeige.rede.auf("kind", PackedStringArray(["Nobody passes."]), func() -> void: sp.anzeige.rede.auf("painter", PackedStringArray(["I understand. It is a good door."])))))
# ---- Anzeige: oben eine ruhige Tafel mit Name und Aufgabe, unten die Tasten
func _male() -> void:
	if sp.anzeige.redet() or sp.anzeige.m.visible or not laeuft or schluss: return
	var laut := Bilder.schrift("laut"); var wort := Bilder.schrift("wort"); var W := feld.size.x; var a := clampf(t * 2., 0., 1.); var hell := Color(.96, .955, .945, a); var s: String = str(A[0]).to_upper(); var b := maxf(laut.get_string_size(Deutsch.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x, wort.get_string_size(Deutsch.t(aufgabe), HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x) + 64.
	var hoch := 84. + (28. if soll > 1 else 0.); Bilder.kasten(feld, Rect2(W * .5 - b * .5, 34., b, hoch), Color(.03, .03, .03, .92 * a), 3., Color(.8, .02, .04, a), 0.); feld.draw_string(laut, Vector2(W * .5 - b * .5, 68.), Deutsch.t(s), HORIZONTAL_ALIGNMENT_CENTER, b, 30, hell); feld.draw_string(wort, Vector2(W * .5 - b * .5, 101.), Deutsch.t(aufgabe), HORIZONTAL_ALIGNMENT_CENTER, b, 25, Color(.8, .79, .77, a))
	if soll > 1: for i in soll: Bilder.raute(feld, Vector2(W * .5 + (i - (soll - 1) * .5) * 25., 126.), 8.5, i < n, Color(.0, .75, .5, a), hell)
	var T := [sp.anzeige._t("laufen", "move")]; if A[8] != "" and (id != "kamm" or hat_kamm): T.append(sp.anzeige._t("hieb", A[8]))
	if kampf(): T.append(sp.anzeige._t("wache", "deflect")); T.append(sp.anzeige._t("sprung", "dash"))
	sp.anzeige.tasten(feld, T, Vector2(W * .5, feld.size.y - 62.), a); sp.anzeige.tasten(feld, [sp.anzeige._t("rolle", "leave")], Vector2(W - 150., feld.size.y - 50.), a * .9)
