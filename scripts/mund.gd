class_name Mund extends Node
# Spricht ganze Saetze auf Japanisch. Die Aufnahmen macht werkzeug/japanisch.py mit kuenstlich entworfenen Stimmen: sprache/HASH.oga, HASH = md5("wer|englischer Satz"), zwoelf Zeichen.
# Am Rechner liegen sie im Paket, im Browser stecken sie in Buendeln (web/stimmen.py), und eines kommt erst, wenn jemand daraus spricht. Zwei Muender: das Gespraech, und wer nebenbei redet.
var gespraech := AudioStreamPlayer.new(); var nebenbei := AudioStreamPlayer3D.new(); var figur: Statist; var will := {"g": "", "n": ""}; var gesprochen := 0
var _lager := {}; var _reihe: Array[String] = []; var _adresse := ""; var _karte := {}; var _pakete := {}; var _paketFolge: Array[int] = []
func _ready() -> void:
	for a: Node in [gespraech, nebenbei]: a.set("bus", "Stimmen"); a.set("playback_type", AudioServer.PLAYBACK_TYPE_STREAM); add_child(a)
	nebenbei.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED; nebenbei.attenuation_filter_cutoff_hz = 20500.; nebenbei.panning_strength = 1.2; nebenbei.max_db = 6.
	if OS.has_feature("web"): _adresse = str(JavaScriptBridge.eval("new URL('sprache/', location.href).href", true)); _lade("karte.json", func(b: PackedByteArray) -> void: var d: Variant = JSON.parse_string(b.get_string_from_utf8()); _karte = d if d is Dictionary else {}; for k: String in _reihe.duplicate(): _paket(k))
static func kennung(wer: String, s: String) -> String: return (wer + "|" + s).md5_text().left(12)
static func pfad(wer: String, s: String) -> String: return "res://sprache/%s.oga" % kennung(wer, s)
static func an() -> bool: return int(Einst.w["stimmen"]) > 0
# Schon einmal holen, damit es gleich losgehen kann
func hol(k: String) -> void:
	if _lager.has(k): return
	_lager[k] = null; _reihe.append(k); if _reihe.size() > 48: _lager.erase(_reihe.pop_front())
	if _adresse == "": _da(k, FileAccess.get_file_as_bytes("res://sprache/%s.oga" % k)); return
	if not _karte.is_empty(): _paket(k)      # sonst kommt sie mit der Karte
func _lade(was: String, dann: Callable) -> void:
	var h := HTTPRequest.new(); add_child(h); h.request_completed.connect(func(_r: int, c: int, _kopf: PackedStringArray, b: PackedByteArray) -> void: dann.call(b if c == 200 else PackedByteArray()); h.queue_free())
	if h.request(_adresse + was) != OK: h.queue_free(); dann.call(PackedByteArray())
func _paket(k: String) -> void:
	if not _karte.has(k): _da(k, PackedByteArray()); return
	var x: Array = _karte[k]; var p := int(x[0])
	if _pakete.has(p):
		if not (_pakete[p] as PackedByteArray).is_empty(): _da(k, (_pakete[p] as PackedByteArray).slice(int(x[1]), int(x[1]) + int(x[2])))
		return
	_pakete[p] = PackedByteArray(); _paketFolge.append(p); if _paketFolge.size() > 12: _pakete.erase(_paketFolge.pop_front())
	_lade("%02d.bin" % p, func(b: PackedByteArray) -> void:
		if b.is_empty(): _pakete.erase(p); _paketFolge.erase(p)
		else: _pakete[p] = b
		for w: String in _reihe.duplicate():
			if _lager.get(w) != null or not _karte.has(w) or int(_karte[w][0]) != p: continue
			if b.is_empty(): _da(w, b)
			else: _paket(w))
func _da(k: String, b: PackedByteArray) -> void:
	var s: AudioStreamOggVorbis = null
	if b.size() > 200 and b.slice(0, 4).get_string_from_ascii() == "OggS": s = AudioStreamOggVorbis.load_from_buffer(b)
	if s == null: _lager.erase(k); _reihe.erase(k); return
	_lager[k] = s; for m: String in will: if will[m] == k: _los(m, s)
func _los(m: String, s: AudioStream) -> void:
	will[m] = ""; gesprochen += 1
	if m == "g": gespraech.stream = s; gespraech.play()
	elif is_instance_valid(figur): nebenbei.stream = s; _wo(); nebenbei.play()
func _sag(m: String, wer: String, s: String) -> void:
	if not an(): return
	var k := kennung(wer, s); will[m] = k; if _lager.get(k) != null: _los(m, _lager[k])
	else: hol(k)
# Eine Zeile im Gespraech. Was vorher gesagt wurde, bricht ab
func sprich(wer: String, s: String) -> void: still(); _sag("g", wer, s)
func sage(f: Statist, wer: String, s: String) -> void: nebenbei.stop(); figur = f; _sag("n", wer, s)
func still() -> void: will = {"g": "", "n": ""}; gespraech.stop(); nebenbei.stop()
func redet() -> bool: return gespraech.playing or nebenbei.playing
func _wo() -> void: nebenbei.global_position = figur.global_position + Vector3(0, 1.6, 0); nebenbei.volume_db = 1. - 26. * smoothstep(5., 17., figur.global_position.distance_to(figur.sp.ninja.global_position))
func _process(_dt: float) -> void:
	if not nebenbei.playing: return
	if not is_instance_valid(figur): nebenbei.stop(); return
	_wo(); if figur.redeT > .25: figur.redeT = maxf(figur.redeT, .5)      # die Sprechblase bleibt, bis er fertig ist
