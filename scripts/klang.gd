class_name Klang extends Node
# Effekte mit Richtung, Musik in Schichten: Ort und Bordun, Koto und Trommeln, Shamisen und Weise. Der Torwaechter hat drei eigene Schichten, das Titelbild ein eigenes Stueck.
const LAUF := ["musik_grund", "musik_koto", "musik_kampf", "musik_riff", "musik_weise"]; const BOSS := ["boss_1", "boss_2", "boss_3"]; const REIHER := ["reiher_1", "reiher_2"]; var bossart := "boss"; var platte := ""; const DORF := ["dorf_grund", "dorf_kampf", "dorf_weise"]; const GLOCKE := ["glocke_1", "glocke_2"]; const BOSSE := {"boss": BOSS, "reiher": REIHER, "glocke": GLOCKE, "zwilling": ZWILLING, "spieler": SPIELER, "archivar": ["archivar_1", "archivar_2"], "regent": ["regent_1", "regent_2"], "faehrmann": ["faehrmann_1", "faehrmann_2"], "shogun": ["shogun_1", "shogun_2"], "maler": ["maler_1", "maler_2"]}; const LEER := ["ungemalt_grund", "ungemalt_kampf", "ungemalt_weise"]; var leer := 0.; const NASS := ["gasse", "steg", "schrein", "glocke"]; const PASS := ["pass_grund", "pass_kampf", "pass_weise"]; const THEATER := ["theater_grund", "theater_kampf", "theater_weise"]; const SPIELER := ["spieler_1", "spieler_2"]; const DUNKEL := ["saal", "kulissen", "schnuerboden", "buehne"]; var innen := 0.; const ZWILLING := ["zwilling_1", "zwilling_2"]; const BRAND := ["brand_grund", "brand_kampf", "brand_weise"]; var heiss := 0.; const HOF := ["hof_grund", "hof_kampf", "hof_weise"]; var hoefisch := 0.; const MEER := ["meer_grund", "meer_kampf", "meer_weise"]; var salzig := 0.; const KALT := ["hang", "kloster", "eissee", "gipfel"]; var tief := 0.; var hoch := 0.; const EFFEKTE := ["hieb0", "hieb1", "hieb2", "wirbel", "wumm", "schnitt0", "schnitt1", "schnitt2", "spalt", "platsch", "sprung", "schritt0", "schritt1", "schritt2", "schritt3", "ting", "leer", "weh", "zieh", "iai", "einzug", "gong", "welle", "parade", "bruch", "blink", "stich", "sieg", "tod", "glocke", "muenze", "nadel", "laut_stein", "laut_glas", "laut_papier", "laut_tief", "laut_atem", "laut_tropf", "laut_schnurr", "knack", "splitter", "brocken", "scherbe", "treff_schwer", "treff_kette", "treff_leicht", "treff_faecher", "treff_pinsel", "zuend", "zisch"]
const BODEN := {"holz": ["burg", "steg", "glocke", "werkstatt", "saal", "kulissen", "schnuerboden", "buehne", "regale", "lesesaal", "zettelkasten", "archiv", "atelier", "maskengang", "ankleide", "thronsaal", "kai", "flotte", "wrack", "faehre"], "schnee": ["hang", "kloster", "eissee", "gipfel"], "nass": ["gasse", "schrein"], "papier": ["skizze", "linien", "zelt", "pult"], "stein": ["graeber", "arena", "innenhof"]}
# Was beim Treffer ueber dem Schnitt liegt: [Klang, dB, Tempo]
const TREFFER := {"nodachi": ["treff_schwer", -5., 1.], "kusarigama": ["treff_kette", -7., 1.], "kodachi": ["treff_leicht", -5., 1.1], "faecher": ["treff_faecher", -4., 1.], "pinsel": ["treff_pinsel", -4., 1.], "fern": ["treff_leicht", -8., .9]}
func untergrund() -> String:
	for k: String in BODEN: if ort in BODEN[k]: return k
	return ""
var _s := {}; var _p: Array[AudioStreamPlayer] = []; var _r: Array[AudioStreamPlayer3D] = []; var _i := 0; var _j := 0; var musik := {}; var laut := {}; var hitze := 0.; var ziel := 0.; var titel := false; var boss := 0; var dumpf := 0.; var tiefpass := AudioEffectLowPassFilter.new(); var ort := ""; var _tp := 20000.
var mund := Mund.new()
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; AudioServer.set_bus_volume_db(0, -5.); var b := AudioEffectHardLimiter.new(); b.ceiling_db = -1.; AudioServer.add_bus_effect(0, b)
	for n: String in ["Musik", "Effekte", "Stimmen"]: if AudioServer.get_bus_index(n) < 0: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, n); AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	add_child(mund); tiefpass.cutoff_hz = 20000.; AudioServer.add_bus_effect(AudioServer.get_bus_index("Musik"), tiefpass)
	for n: String in EFFEKTE: _s[n] = load("res://klang/%s.wav" % n)
	for a: String in Stimme.ARTEN: for x: String in Stimme.WAS: var sn := "jp_%s_%s" % [a, x]; _s[sn] = load("res://klang/%s.wav" % sn)
	for k: String in BODEN: for i in 4: _s["schritt_%s%d" % [k, i]] = load("res://klang/schritt_%s%d.wav" % [k, i])
	for i in 14: var a := AudioStreamPlayer.new(); a.bus = "Effekte"; add_child(a); _p.append(a)
	for i in 28: var a := AudioStreamPlayer3D.new(); a.bus = "Effekte"; a.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED; a.attenuation_filter_cutoff_hz = 20500.; a.panning_strength = 1.6; a.max_db = 6.; add_child(a); _r.append(a)
	_buendel("lauf", LAUF); _buendel("boss", BOSS); _buendel("reiher", REIHER); _buendel("glocke", GLOCKE); _buendel("dorf", DORF); _buendel("zwilling", ZWILLING); _buendel("pass", PASS); _buendel("theater", THEATER); _buendel("spieler", SPIELER); _buendel("brand", BRAND); _buendel("archivar", BOSSE["archivar"]); _buendel("hof", HOF); _buendel("regent", BOSSE["regent"]); _buendel("meer", MEER); _buendel("faehrmann", BOSSE["faehrmann"]); _buendel("shogun", BOSSE["shogun"]); _buendel("maler", ["maler_1", "maler_2"]); _buendel("ungemalt", LEER); for n: String in ["musik_luft", "wind", "musik_titel"]: _spieler(n, _schleife(n)); laut[n] = 0.
	_spieler("ort", _schleife("ort_arena")); laut["ort"] = 0.; musik["musik_luft"].play(); musik["wind"].play()
func _schleife(n: String) -> AudioStream: var o: AudioStreamOggVorbis = load("res://klang/%s.ogg" % n); o.loop = true; return o      # werkzeug/ogg.py macht sie aus klang/roh
func _spieler(n: String, s: AudioStream) -> void: var a := AudioStreamPlayer.new(); a.stream = s; a.playback_type = AudioServer.PLAYBACK_TYPE_STREAM; a.bus = "Musik" if n != "wind" and n != "ort" else "Effekte"; a.volume_db = -60. if not s is AudioStreamSynchronized else 0.; add_child(a); musik[n] = a
# Schichten eines Stuecks laufen im selben Strom und bleiben auf den Schlag genau zusammen
func _buendel(n: String, L: Array) -> void:
	var y := AudioStreamSynchronized.new(); y.stream_count = L.size(); for i in L.size(): y.set_sync_stream(i, _schleife(L[i])); y.set_sync_stream_volume(i, -60.); laut[L[i]] = 0.
	_spieler(n, y); if n == "lauf": musik[n].play()
func spiel(n: String, o := Vector3.ZERO, db := 0., tempo := 1.) -> void:
	tempo *= 1. if n in ["sieg", "tod"] else randf_range(.98, 1.02) if n.begins_with("jp_") else randf_range(.93, 1.07)
	if o == Vector3.ZERO: var a := _p[_i]; _i = (_i + 1) % _p.size(); a.stream = _s[n]; a.bus = "Stimmen" if n.begins_with("jp_") else "Effekte"; a.volume_db = db; a.pitch_scale = tempo; a.play()
	else: var a := _r[_j]; _j = (_j + 1) % _r.size(); a.stream = _s[n]; a.bus = "Stimmen" if n.begins_with("jp_") else "Effekte"; a.volume_db = db + 3.; a.pitch_scale = tempo; a.global_position = o; a.play()
# Neuer Schauplatz: andere Geraeusche, kurz ausgeblendet
func schauplatz(n: String) -> void:
	if n == ort: return
	ort = n; var a: AudioStreamPlayer = musik["ort"]; a.stream = _schleife("ort_" + n); laut["ort"] = 0.; a.volume_db = -60.; a.play()
func _setze(n: String, soll: float, tempo: float) -> float: laut[n] = move_toward(laut[n], soll, tempo); return linear_to_db(maxf(laut[n], .0005))
# Jedes weitere Gebiet hat drei eigene Schichten, die nur dort laufen
func _gebiet(n: String, L: Array, da: float, g: float, k: float, v: float) -> void:
	var z: AudioStreamPlayer = musik[n]; if da > 0. and not z.playing: z.play()
	var y: AudioStreamSynchronized = z.stream; var l := [.24 + .24 * g, k * .42, smoothstep(.35, 1., k) * .34]; var su := 0.; for i in 3: y.set_sync_stream_volume(i, _setze(L[i], l[i] * da, v)); su += laut[L[i]]
	if da <= 0. and su <= 0. and z.playing: z.stop()
func _process(dt: float) -> void:
	if platte != "" and boss == 0 and not titel: boss = 3; bossart = platte      # das Koto im Studio
	dt = minf(dt / maxf(Engine.time_scale, .01), .1); hitze = move_toward(hitze, ziel, dt * .5); var g := clampf(hitze * 2., 0, 1); var k := clampf(hitze * 2. - 1., 0, 1); var an := 0. if titel or boss > 0 else 1.; var v := dt * .6
	tief = move_toward(tief, 1. if ort in NASS else 0., dt * .5); hoch = move_toward(hoch, 1. if ort in KALT else 0., dt * .5); _gebiet("dorf", DORF, tief * an, g, k, v); _gebiet("pass", PASS, hoch * an, g, k, v); innen = move_toward(innen, 1. if ort in DUNKEL else 0., dt * .5); _gebiet("theater", THEATER, innen * an, g, k, v); heiss = move_toward(heiss, 1. if ort in Brand.RAEUME else 0., dt * .5); _gebiet("brand", BRAND, heiss * an, g, k, v); hoefisch = move_toward(hoefisch, 1. if ort in Hof.RAEUME else 0., dt * .5); _gebiet("hof", HOF, hoefisch * an, g, k, v); salzig = move_toward(salzig, 1. if ort in Meer.RAEUME else 0., dt * .5); _gebiet("meer", MEER, salzig * an, g, k, v); leer = move_toward(leer, 1. if ort in Gemalt.RAEUME else 0., dt * .5); _gebiet("ungemalt", LEER, leer * an, g, k, v)
	var y: AudioStreamSynchronized = musik["lauf"].stream; var L := [g * .46, .13 + .27 * g, k * .3, smoothstep(.1, .7, k) * .26, smoothstep(.35, 1., k) * .3]; for i in 5: y.set_sync_stream_volume(i, _setze(LAUF[i], L[i] * an * (1. - maxf(maxf(tief, hoch), maxf(maxf(innen, heiss), maxf(leer, maxf(hoefisch, salzig))))), v))
	var z: AudioStreamPlayer
	for a: String in BOSSE:
		var B: Array = BOSSE[a]; var st := boss if a == bossart else 0; z = musik[a]; if st > 0 and not z.playing: z.play()
		y = z.stream; var su := 0.; for i in B.size(): y.set_sync_stream_volume(i, _setze(B[i], [.5, .46, .5][i] if st > i else 0., dt * (.9 if st > 0 else .35))); su += laut[B[i]]
		if st == 0 and z.playing and su <= 0.: z.stop()
	z = musik["musik_titel"]; if titel and not z.playing: z.play()
	z.volume_db = _setze("musik_titel", .62 if titel else 0., dt * (.3 if titel else .8)); if not titel and z.playing and laut["musik_titel"] <= 0.: z.stop()
	musik["musik_luft"].volume_db = _setze("musik_luft", (.34 - .2 * k) * an, v); musik["wind"].volume_db = _setze("wind", .2, v); musik["ort"].volume_db = _setze("ort", (.55 - .3 * g) * (1. if boss == 0 else .3) * (0. if titel else 1.), v)
	# In Pause und Zeitlupe ruecken die Instrumente hinter Papier
	var tp := 750. if dumpf > .5 else 20000.; _tp = exp(lerpf(log(_tp), log(tp), 1. - exp(-dt * (9. if tp < _tp else 3.)))); tiefpass.cutoff_hz = _tp
