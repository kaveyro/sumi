class_name Lauf extends Node3D
# Ein Lauf: acht Raeume. Kampf -> Gabe waehlen -> Tor waehlen -> naechster Raum. Der letzte Raum ist die Burg.
enum {KAMPF, FERTIG, WAHL, TORE, WECHSEL, ENDE, TITEL}
const LAENGE := 8
const MITTE := 5      # hier wartet The Heron
const NETZ := {"mond": "garten"}      # derselbe Hof in anderem Licht
static func bau(n: String) -> String: return NETZ.get(n, n)
const RAEUME := {"arena": ["laub", "Shrine of Arrows"], "hain": ["hain_laub", "Bamboo Grove"], "graeber": ["graeber_laub", "Silent Graves"], "garten": ["garten_laub", "Raked Garden"], "burg": ["burg_laub", "The Keep"], "mond": ["garten_laub", "Moonlit Garden"]}
# Art eines Raums = Nummer des Schriftzeichens am Tor
const KLINGE := 16; const WIND := 17; const LICHT := 18; const BLUT := 19; const HERZ := 20; const ONI := 21; const RAST := 22; const KOENIG := 23; const SIEGELART := 28; const KRANICH := 30
const SCHILD := {KLINGE: ["BLADE", "reach, edge and steel"], WIND: ["WIND", "dash and shadow"], LICHT: ["SEAL", "ink and thunder"], BLUT: ["BLOOD", "wounds that pay"], ONI: ["ONI", "a captain waits, two gifts"], RAST: ["REST", "heal and breathe"], KOENIG: ["THE KEEP", "the Gatekeeper waits"], KRANICH: ["THE HERON", "she waits on one leg"], SIEGELART: ["SEAL ART", ""]}
const SPRUCH := {"arena": "They broke their bows here.", "hain": "Listen before you cut.", "graeber": "No one lies deep.", "garten": "Leave only red footprints.", "burg": "One gate left.", "mond": "Do not move first."}
# Wenige Gegner, dafuer Duelle. Zahl = so viele auf einmal, negativ = einer von Rang
const HAUPTMANN := -1; const GENERAL := -2; const REIHER := -3
const WELLEN := [[1, 1], [1, 2], [2, 1], [1, 2], [REIHER], [2, 2], [2, 3], [GENERAL]]
# Wer kommt, in dieser Reihenfolge: . Schwert, S Speer, B Bogen, D Torschild
const TRUPP := ["..", "S.S", "B.S", "DB.", "", "SBD.", "DSB.S", ""]
# Kennung: [Schule, Name, hoechste Stufe, Text]
const GABEN := {
	"bersten": [SIEGELART, "Bursting Seal", 3, "Your seal bursts sooner and harder, and tears at everyone close by.", 25],
	"bannen": [SIEGELART, "Binding Seal", 3, "Your seal holds a foe still before it bursts. Strike freely.", 31],
	"faden": [SIEGELART, "Linked Seal", 3, "Your seal leaps on to the next foe. If there is none, it bursts twice.", 14],
	"laenge": [KLINGE, "Long Edge", 3, "Your blade reaches 15% further."],
	"schaerfe": [KLINGE, "Whetstone", 3, "Your strikes deal 30% more damage."],
	"eile": [KLINGE, "Quick Hands", 3, "You strike 12% faster."],
	"sichel": [KLINGE, "Flying Crescent", 2, "Your third strike sends a crescent of ink flying ahead."],
	"konter": [KLINGE, "Answering Steel", 2, "Every deflection sends a ring of steel through those around you."],
	"schritt": [WIND, "Second Step", 1, "Dash twice before you need to catch your breath."],
	"windklinge": [WIND, "Cutting Wind", 2, "Dashing through foes cuts them."],
	"schatten": [WIND, "Left Behind", 2, "Your dash leaves a shadow that strikes a moment later."],
	"stille": [WIND, "Stillness", 1, "After a perfect dodge, your next strike deals triple damage."],
	"tinte": [LICHT, "Deep Inkwell", 2, "Carry one more stroke of ink."],
	"weite": [LICHT, "Long Fuse", 2, "Your seal dash reaches further and marks a wider path."],
	"ernte": [LICHT, "Harvest", 2, "Foes torn apart by a seal give ink back."],
	"donner": [LICHT, "Thunderclap", 2, "Bursting seals strike everyone nearby."],
	"durst": [BLUT, "Red Thirst", 2, "Every 5th kill closes a wound. At rank II, every 3rd."],
	"platzen": [BLUT, "Burst", 2, "Slain foes burst and wound those beside them."],
	"schal": [BLUT, "Soaked Scarf", 2, "With a chain of 6 or more, you deal 40% more damage."],
	"henker": [BLUT, "Executioner", 2, "Every fourth finisher closes a wound. At rank II, every third."],
	"glatt": [BLUT, "Slick Ground", 1, "Foes wading through blood move a third slower."],
	"herz": [HERZ, "Iron Heart", 3, "One more life, and one wound closes."],
	"atem": [HERZ, "Last Breath", 1, "Once per run, a killing blow leaves you standing."],
	"geduld": [HERZ, "Steady Hand", 1, "You have half again as long to deflect."],
	"kuerbis": [HERZ, "Deep Gourd", 2, "Carry one more drink."],
	"fels": [HERZ, "Stone Stance", 2, "Blocking causes a third less internal damage."],
	"narbe": [HERZ, "Old Scars", 1, "Being hit no longer breaks your chain."]}
var sp: Spiel; var phase := KAMPF; var stufe := 0; var art := 0; var gaben := {}; var route: Array[int] = []; var folge := ""; var wellen: Array[int] = []; var beutel: Array = []; var raum := "arena"; var warteT := 0.; var noch := 0; var tore: Array[Dictionary] = []; var sieg := false; var atemWeg := false; var neu_rekord := false; var zeit := 0.
var rekord := {"laeufe": 0, "siege": 0, "raum": 0, "tote": 0}; const DATEI := "user://sumi.cfg"

func _ready() -> void:
	var c := ConfigFile.new()
	if not sp.pruefung and c.load(DATEI) == OK: for k: String in rekord: rekord[k] = int(c.get_value("rekord", k, 0))
func neu() -> void:
	stufe = 0; gaben = {}; route.clear(); sieg = false; atemWeg = false; zeit = 0.; beutel = ["hain", "graeber", "garten"]; beutel.shuffle()
	if sp.uebung and sp.uebungRaum == MITTE: stufe = MITTE - 1; route.assign([0, KLINGE, WIND, RAST]); gaben = {"bersten": 1, "schaerfe": 1, "herz": 1}; sp.ninja.maxLeben += 1; sp.ninja.leben += 1; betrete(KRANICH); return
	if sp.uebung: stufe = LAENGE - 1; route.assign([0, KLINGE, WIND, LICHT, KRANICH, BLUT, RAST]); gaben = {"bersten": 1, "schaerfe": 1, "laenge": 1, "donner": 1, "herz": 1, "kuerbis": 1}; sp.ninja.maxLeben += 1; sp.ninja.leben += 1; sp.ninja.maxFlaschen += 1; sp.ninja.flaschen += 1; betrete(KOENIG); return
	betrete(0, sp.argumente.get("raum", "arena"))
func hat(id: String) -> int: return gaben.get(id, 0)
func haerte() -> float: return (stufe - 1) * .95 + sp.welle * .5 + (1.2 if art == ONI else 0.)

func betrete(a: int, name := "") -> void:
	stufe += 1; art = a; route.append(a); _tore_weg(); noch = 2 if a in [ONI, KRANICH] else 1
	if name == "":
		if stufe >= LAENGE: name = "burg"
		elif a == KRANICH: name = "mond"
		else:
			if beutel.is_empty(): beutel = ["arena", "hain", "graeber", "garten"]; beutel.shuffle(); if beutel[0] == raum: beutel.push_back(beutel.pop_front())
			name = beutel.pop_front()
	raum = name; sp.raum(name); wellen.clear()
	if a == RAST: phase = FERTIG; warteT = 1.3; sp.ninja.leben = mini(sp.ninja.leben + 3, sp.ninja.maxLeben); sp.ninja.flaschen = sp.ninja.maxFlaschen; sp.klang.ziel = 0.
	else:
		wellen.assign(WELLEN[mini(stufe, LAENGE) - 1]); folge = TRUPP[mini(stufe, LAENGE) - 1]; if a == ONI: wellen = [HAUPTMANN, 2]; folge = folge.right(2)
		phase = KAMPF; sp.pause = 1.3
	var ft: Vector3 = Spiel.FARBEN[name][3]; sp.anzeige.raum(stufe, RAEUME[name][1], SPRUCH[name] if a != RAST else "Quiet. Drink, and choose.", Color(ft.x, ft.y, ft.z).linear_to_srgb())

func naechste_welle() -> void:
	sp.welle += 1; var w: int = wellen.pop_front(); sp.naechsterRang = maxi(0, -w); sp.zuSpawnen = maxi(1, w); sp.spawnT = .3; sp.klang.spiel("welle"); sp.klang.ziel = clampf(.5 + stufe * .07 + sp.welle * .08, 0, 1)
func raum_fertig() -> void:
	phase = FERTIG; warteT = 2.; sp.klang.ziel = .2
	if stufe < LAENGE: sp.ninja.leben = mini(sp.ninja.leben + 1, sp.ninja.maxLeben); sp.ninja.flaschen = mini(sp.ninja.flaschen + 1, sp.ninja.maxFlaschen)

func siegelart() -> String:
	for k: String in ["bersten", "bannen", "faden"]: if hat(k) > 0: return k
	return ""
func ziehe(a: int) -> Array[String]:
	var r: Array[String] = []; var pool: Array = GABEN.keys().filter(func(k: String) -> bool: return hat(k) < int(GABEN[k][2]) and (GABEN[k][0] != SIEGELART or hat(k) > 0)); pool.shuffle(); var gesehen := {}
	var schule := HERZ if a == RAST else a
	for k: String in pool:
		var g: int = GABEN[k][0]; if r.size() >= 3: break
		if g == SIEGELART: g = LICHT      # die gewaehlte Siegelart waechst mit den Siegelgaben
		if schule in [KLINGE, WIND, LICHT, BLUT, HERZ]:
			if g == schule: r.append(k)
		elif g != HERZ and not gesehen.has(g): r.append(k); gesehen[g] = true
	for k: String in pool: if r.size() < 3 and not k in r: r.append(k)
	return r
func nimm(id: String) -> void:
	gaben[id] = hat(id) + 1; var n := sp.ninja; sp.klang.spiel("ting", n.global_position, -2., .6); sp.klang.spiel("platsch", n.global_position, -6.)
	if id == "herz": n.maxLeben += 1; n.leben += 1
	if id == "kuerbis": n.maxFlaschen += 1; n.flaschen += 1
	if id == "tinte": n.maxTinte += 1.; n.tinte += 1.
	noch -= 1; if noch > 0: _wahl()
	else: _tore_auf()
func _wahl() -> void:
	var k := ziehe(art); if siegelart() == "": k.assign(["bersten", "bannen", "faden"])      # nach dem ersten Raum: welches Siegel traegt er?
	if k.is_empty(): _tore_auf(); return
	phase = WAHL; sp.anzeige.wahl.auf(k)

# ---- Tore
func _tore_auf() -> void:
	phase = TORE; var n := stufe + 1; var a: Array = [KLINGE, WIND, LICHT, BLUT]; a.shuffle(); a = a.slice(0, 2)
	if n >= LAENGE: a = [KOENIG]
	elif n == MITTE: a = [KRANICH]
	elif n in [4, 7]: a[randi() % 2] = RAST
	elif n in [3, 6] and randf() < .6: a[randi() % 2] = ONI
	for i in a.size(): _tor(a[i], 0. if a.size() == 1 else (-38.9 if i == 0 else 38.9))
	sp.klang.spiel("gong", Vector3.ZERO, -9., 1.3)
func _ort(w0: float) -> Vector3:
	for i in 60:
		var w := deg_to_rad(w0 + (i / 2) * 3. * (1. if i % 2 == 0 else -1.)); var o := Vector3(sin(w), 0, -cos(w)) * 8.5; var gut := true
		for k: Array in sp.kreise: if Vector2(o.x - float(k[0]), o.z - float(k[1])).length() < float(k[2]) + 1.25: gut = false; break
		for t in tore: if (t["o"] as Vector3).distance_to(o) < 4.: gut = false
		if gut: return o
	return Vector3(sin(deg_to_rad(w0)), 0, -cos(deg_to_rad(w0))) * 8.
func _tor(a: int, w0: float) -> void:
	var o := _ort(w0); var k := Node3D.new(); add_child(k); k.global_position = o; k.rotation.y = atan2(-o.x, -o.z); var m := MeshInstance3D.new(); m.mesh = Modell.netz("tor", Modell.lade("tor")); m.material_override = Koerper.material(); k.add_child(m)
	var z := MeshInstance3D.new(); z.mesh = sp.zeichenpool[0].mesh; z.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; k.add_child(z); z.set_instance_shader_parameter("nr", float(a)); tore.append({"o": o, "k": k, "m": m, "z": z, "art": a, "t": 0.})
	sp.blut.fleck(o, Vector2(2.6, 2.2), randi() % 4, randf() * TAU, .4, 0., false); sp.blut.stoss(o + Vector3(0, 1.4, 0), Vector3.ZERO, 3.2, false, .6)
func _tore_weg() -> void:
	for t in tore: (t["k"] as Node3D).queue_free()
	tore.clear()

func _process(dt: float) -> void:
	var e := dt / maxf(Engine.time_scale, .001); if phase == KAMPF: zeit += dt
	match phase:
		FERTIG:
			warteT -= e
			if warteT <= 0.:
				if stufe >= LAENGE or (sp.uebung and stufe >= sp.uebungRaum): _siegen()
				else: _wahl()
		TORE:
			for t in tore:
				if sp.ninja.global_position.distance_to(t["o"]) < 1.15 and t["t"] > .5: _durch(t); break
	var kb := sp.kam.global_basis
	for t in tore:
		t["t"] += e; var u: float = clampf(t["t"] / .7, 0, 1); (t["m"] as MeshInstance3D).set_instance_shader_parameter("da", u); var z: MeshInstance3D = t["z"]; var nah := 1. - smoothstep(1.5, 4., sp.ninja.global_position.distance_to(t["o"])); var s := (1.25 + .3 * nah) * (1. + .9 * exp(-float(t["t"]) * 9.))
		z.global_transform = Transform3D(kb.scaled_local(Vector3(s, s, s)), (t["o"] as Vector3) + Vector3(0, 1.25 + .05 * sin(sp.zeit * 2.), 0)); z.set_instance_shader_parameter("weg", 1. - u)
func _durch(t: Dictionary) -> void:
	phase = WECHSEL; sp.klang.spiel("sprung", t["o"], -3., .7); var a: int = t["art"]; sp.anzeige.wische(func() -> void: betrete(a))

# ---- Ende
func tot() -> void: phase = ENDE; _tore_weg(); _merke()
func _siegen() -> void: phase = ENDE; sieg = true; sp.vorbei = true; sp.vorbeiT = 0.; sp.klang.spiel("sieg", Vector3.ZERO, -1.); sp.klang.ziel = 0.; sp.anzeige.ende(); _merke()
func _merke() -> void:
	neu_rekord = false; if sp.uebung: return
	neu_rekord = sp.getoetet_n > rekord["tote"] and rekord["laeufe"] > 0
	rekord["laeufe"] += 1; rekord["siege"] += 1 if sieg else 0; rekord["raum"] = maxi(rekord["raum"], stufe); rekord["tote"] = maxi(rekord["tote"], sp.getoetet_n)
	if sp.pruefung: return
	var c := ConfigFile.new(); for k: String in rekord: c.set_value("rekord", k, rekord[k])
	c.save(DATEI)
static func roem(n: int) -> String: return ["", "I", "II", "III", "IV"][clampi(n, 0, 4)]
