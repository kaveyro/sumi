class_name Fortgang
# Ein angefangener Lauf: festgehalten beim Betreten jedes Raums und wenn sich die Tore oeffnen. Je Art des Laufs (Weg, Tagesrolle, endlose Rolle, Meister) gibt es einen Platz in Werk.angefangen.
# Der Raum selbst beginnt beim Fortsetzen von vorn, ein geschaffter Kampf bleibt geschafft. Stirbt oder siegt der Ninja, ist der Platz wieder leer.
const ARTEN := {"": "", "tag": "Daily Scroll", "woche": "Weekly Scroll", "rolle": "The Long Scroll", "bosse": "Trial of Masters"}
const LAUF := ["stufe", "art", "gaben", "route", "beutel", "raum", "weg", "tief", "mon", "monGesamt", "blicke", "getrunken", "redeStufe", "traf", "begegnet", "folgen", "geloest", "zeit", "tagName", "heil", "regeln"]
const SPAETER := {"regeln": []}      # kam erst mit einer neueren Fassung dazu: aeltere Laeufe bekommen die Vorgabe, statt verloren zu gehen
# Gaben, die es nicht mehr gibt (Wurfnadeln, bis 4.1): ein alter Lauf geht ohne sie weiter
const FORT := ["k_nadel", "w_nadel", "l_nadel", "b_nadel", "h_nadel", "splitter", "koecher", "durchstich", "gift", "rueckkehr", "nagel", "u_gabel", "u_nagel", "u_pfeif", "u_flink", "u_heim"]
const NINJA := ["waffe", "leben", "maxLeben", "tinte", "maxTinte", "flaschen", "maxFlaschen", "innen", "paraden", "finisher", "erlitten", "geblockt_n", "hiebe"]
static func _alle(o: Object, K: Array) -> Dictionary:
	var d := {}; for k: String in K: var v: Variant = o.get(k); d[k] = Array(v as Array, TYPE_NIL, &"", null) if v is Array else (v as Dictionary).duplicate(true) if v is Dictionary else v
	return d
static func _setze(o: Object, K: Array, d: Dictionary) -> void:
	for k: String in K:
		if d[k] is Array: (o.get(k) as Array).assign(d[k])
		else: o.set(k, (d[k] as Dictionary).duplicate(true) if d[k] is Dictionary else d[k])
static func geht(L: Lauf) -> bool: return ARTEN.has(L.modus) and not L.sp.uebung and not L.sp.titelbild and L.stufe > 0
# hin = Art des Raums, der gerade betreten wird, -1 = die Tore stehen offen
static func halte(L: Lauf, hin: int) -> void:
	if not geht(L): return
	var sp := L.sp; var T := []; if hin < 0: for t in L.tore: var o: Vector3 = t["o"]; T.append([int(t["art"]), rad_to_deg(atan2(o.x, -o.z))])
	Werk.angefangen[L.modus] = {"wann": Time.get_unix_time_from_system(), "hin": hin, "tore": T, "lauf": _alle(L, LAUF), "ninja": _alle(sp.ninja, NINJA), "wurf": [L.wurf.seed, L.wurf.state], "tote": sp.getoetet_n, "kette": sp.besteKombo, "raetsel": [Array(sp.raetsel.gelaufen, TYPE_NIL, &"", null), sp.raetsel.offen], "netsuke": [Netsuke.haengt, Netsuke.auf_, Netsuke.doppelt, Netsuke.blicke],
		"werk": [Werk.waffe, Werk.form(Werk.waffe), Werk.schwur.keys(), Werk.begleiter], "zweit": Werk.zweit}
	L.gehalten = true; Werk.sichere()
static func ende(L: Lauf) -> void: if L.gehalten: L.gehalten = false; Werk.angefangen.erase(L.modus)
# Der juengste angefangene Lauf, "-" = keiner
static func juengster() -> String:
	var r := "-"; for k: String in Werk.angefangen: if r == "-" or float(Werk.angefangen[k]["wann"]) > float(Werk.angefangen[r]["wann"]): r = k
	return r
static func raum(m: String) -> int: var d: Dictionary = Werk.angefangen[m]; return int(d["lauf"]["stufe"]) + int(int(d["hin"]) >= 0 and int(d["hin"]) != Lauf.RUECKSEITE)
static func zeile(m: String) -> String:
	var d: Dictionary = Werk.angefangen[m]; var n := 0; for k: String in d["lauf"]["gaben"]: n += int(d["lauf"]["gaben"][k])
	return "room %d, %s, %d of %d life, %d gift%s" % [raum(m), str(Werk.WAFFEN[d["ninja"]["waffe"]]["name"]), d["ninja"]["leben"], d["ninja"]["maxLeben"], n, "" if n == 1 else "s"]
# Vor dem Neubeginn: was er trug und schwor
static func kleide(m: String) -> void:
	var d: Dictionary = Werk.angefangen[m]; var W: Array = d["werk"]; Werk.waffe = W[0]; var z := str(d.get("zweit", "")); if Zweit.ARTEN.has(z) and Werk.darf(z): Werk.zweit = z
	if int(W[1]) == 1: Werk.formen[W[0]] = true
	else: Werk.formen.erase(W[0])
	Werk.schwur = {}; for x: String in W[2]: Werk.schwur[x] = true
	Werk.begleiter = W[3]; Netsuke.haengt = d["netsuke"][0]
static func hole(L: Lauf, d: Dictionary) -> void:
	var sp := L.sp; _setze(L, LAUF, d["lauf"]); sp.ninja.ruestung(d["ninja"]["waffe"]); _setze(sp.ninja, NINJA, d["ninja"]); L.wurf.seed = d["wurf"][0]; L.wurf.state = d["wurf"][1]; sp.getoetet_n = d["tote"]; sp.besteKombo = d["kette"]
	sp.raetsel.gelaufen.assign(d["raetsel"][0]); sp.raetsel.offen = d["raetsel"][1]; var N_: Array = d["netsuke"]; Netsuke.auf_ = N_[1]; Netsuke.doppelt = N_[2]; Netsuke.blicke = N_[3]; L.gehalten = true
	if int(d["hin"]) >= 0: L.betrete(d["hin"]); return
	L._tore_weg(); L.erlittenVor = sp.ninja.erlitten; L.hinten = false; L.noch = 0; L.wellen.clear(); L.geheim = -1; L.geheimweg = Vector3.INF; L.erschuettert = false; sp.raum(L.raum); L.phase = Lauf.TORE; sp.klang.ziel = .2
	for t: Array in d["tore"]: L._tor(t[0], t[1])
	var ft: Vector3 = Spiel.FARBEN[L.raum][3]; sp.anzeige.raum(L.stufe, Lauf.RAEUME[L.raum][1], "Where were we.", Color(ft.x, ft.y, ft.z).linear_to_srgb())
# Aus einer Datei kommt nur zurueck, was in jeder Einzelheit stimmt
static func _gleich(d: Variant, K: Array, o: Object) -> bool:
	if not d is Dictionary or not (d as Dictionary).has_all(K): return false
	for k: String in K: if typeof(d[k]) != typeof(o.get(k)): return false
	return true
static func _zahlen(a: Variant, n := -1) -> bool: return a is Array and (n < 0 or (a as Array).size() == n) and (a as Array).all(func(x: Variant) -> bool: return x is int)
static func stimmt(m: Variant, x: Variant, sp: Spiel) -> bool:
	if not m is String or not ARTEN.has(m) or not x is Dictionary: return false
	var d: Dictionary = x; if d.get("lauf") is Dictionary: (d["lauf"] as Dictionary).merge(SPAETER.duplicate(true)); if d["lauf"].get("gaben") is Dictionary: for k: String in FORT: (d["lauf"]["gaben"] as Dictionary).erase(k)
	if not d.has_all(["wann", "hin", "tore", "lauf", "ninja", "wurf", "tote", "kette", "raetsel", "netsuke", "werk"]) or not _gleich(d["lauf"], LAUF, sp.lauf) or not _gleich(d["ninja"], NINJA, sp.ninja): return false
	if not (d["wann"] is float and d["hin"] is int and d["tote"] is int and d["kette"] is int and _zahlen(d["wurf"], 2) and d["tore"] is Array): return false
	var l: Dictionary = d["lauf"]; var n: Dictionary = d["ninja"]; for k: Variant in l["gaben"]: if not Lauf.GABEN.has(k) or not l["gaben"][k] is int: return false
	if int(l["stufe"]) < 1 or int(l["weg"]) not in [0, 1, 2, 3, 4, 5] or not Lauf.RAEUME.has(l["raum"]) or not _zahlen(l["route"]) or not (l["beutel"] as Array).all(func(r: Variant) -> bool: return Lauf.RAEUME.has(r)) or not (l["begegnet"] as Array).all(func(r: Variant) -> bool: return Ereignis.ALLE.has(r)): return false
	if int(d["hin"]) >= 0 and not Lauf.SCHILD.has(d["hin"]) or int(d["hin"]) < 0 and (d["tore"] as Array).is_empty(): return false
	if m == "woche" and l["tagName"] != Woche.jetzt() or not (l["regeln"] as Array).all(func(r: Variant) -> bool: return Woche.REGELN.has(r)): return false
	if m == "tag" and l["tagName"] != Time.get_date_string_from_system(): return false      # die Tagesrolle von gestern ist vorbei
	for t: Variant in d["tore"]: if not t is Array or (t as Array).size() != 2 or not t[0] is int or not t[1] is float or not Lauf.SCHILD.has(t[0]): return false
	if str(n["waffe"]) == "bogen" and d["werk"] is Array and not (d["werk"] as Array).is_empty(): n["waffe"] = "katana"; d["werk"][0] = "katana"      # bis 4.3 war der Bogen eine ganze Waffe
	if not Werk.WAFFEN.has(n["waffe"]) or int(n["leben"]) < 1 or int(n["maxLeben"]) < int(n["leben"]) or int(n["flaschen"]) < 0: return false
	var r: Variant = d["raetsel"]; var e: Variant = d["netsuke"]; var w: Variant = d["werk"]; if not r is Array or (r as Array).size() != 2 or not _zahlen(r[0]) or not r[1] is int or int(r[1]) >= Raetsel.ALLE.size(): return false
	if not e is Array or (e as Array).size() != 4 or not (e[0] is String and e[1] is bool and e[2] is bool and e[3] is int) or e[0] != "" and not Netsuke.WERT.has(e[0]): return false
	return w is Array and (w as Array).size() == 4 and w[0] is String and Werk.darf(w[0]) and w[1] is int and w[2] is Array and (w[2] as Array).all(func(s: Variant) -> bool: return Werk.SCHWUERE.has(s)) and w[3] is String and (w[3] == "" or Begleiter.WER.has(w[3]))
