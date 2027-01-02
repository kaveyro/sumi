class_name Auffrischung extends Node
# Neue Fassung fuer Windows: fragt beim Start einmal bei den GitHub-Veroeffentlichungen nach, laedt auf Wunsch das Paket, prueft Groesse und SHA-256, tauscht Sumi.exe aus und startet neu. Gesendet wird nichts ausser der Anfrage selbst.
const QUELLE := "https://api.github.com/repos/kaveyro/sumi/releases/latest"; const PAKET := "Sumi-windows.zip"; const SEITE := "https://github.com/kaveyro/sumi/releases/latest"; const ALT := ".alt"
enum {RUHT, FRAGT, AKTUELL, NEU, LAEDT, BEREIT, FEHLER}
var sp: Spiel; var zustand := RUHT; var neu := ""; var netz := HTTPRequest.new(); var adresse := ""; var summe := ""; var groesse := 0; var grund := ""; var neues: Array[String] = []; var ordner := "user://auffrischung"; var programm := ""; var quelle := QUELLE; var startet := true
static func version() -> String: return str(ProjectSettings.get_setting("application/config/version", "0"))
# Nur die fertige Windows-Fassung kann sich selbst austauschen
static func moeglich() -> bool: return OS.get_name() == "Windows" and OS.has_feature("template") and not OS.has_feature("web")
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; add_child(netz); netz.use_threads = true; netz.timeout = 15.; netz.max_redirects = 6; netz.request_completed.connect(_kam); programm = OS.get_executable_path()
	var q := str(sp.argumente.get("quelle", "")); if q.begins_with("http://127.0.0.1:"): quelle = q      # nur fuer Prueffungen am eigenen Rechner
	if not moeglich(): return
	_raeume(); if Einst.w["auffrischen"] and (not sp.pruefung or q != ""): frage()
func _raeume() -> void: if FileAccess.file_exists(programm + ALT): DirAccess.remove_absolute(programm + ALT)
static func teile(v: String) -> Array: return Array(v.trim_prefix("v").split(".")).map(func(x: String) -> int: return x.to_int())
static func neuer(a: String, b: String) -> bool:
	var x := teile(a); var y := teile(b)
	for i in maxi(x.size(), y.size()): var p: int = x[i] if i < x.size() else 0; var q: int = y[i] if i < y.size() else 0; if p != q: return p > q
	return false
func frage() -> void:
	if zustand in [FRAGT, LAEDT, BEREIT]: return
	zustand = FRAGT; netz.download_file = ""; netz.timeout = 15.; if netz.request(quelle, ["User-Agent: Sumi", "Accept: application/vnd.github+json"]) != OK: _nein("no connection")
func _nein(s: String) -> void: zustand = FEHLER; grund = s
func _kam(erg: int, code: int, _kopf: PackedStringArray, leib: PackedByteArray) -> void:
	if zustand == FRAGT: _gelesen(leib.get_string_from_utf8() if erg == HTTPRequest.RESULT_SUCCESS and code == 200 else "")
	elif zustand == LAEDT:
		if erg != HTTPRequest.RESULT_SUCCESS or code != 200: _nein("the download stopped"); return
		_geladen.call_deferred()
# Was GitHub ueber die letzte Veroeffentlichung sagt
func _gelesen(t: String) -> void:
	var d: Variant = JSON.parse_string(t) if t != "" else null; if not d is Dictionary or not (d as Dictionary).has("tag_name"): _nein("no connection"); return
	neu = str(d["tag_name"]).trim_prefix("v"); adresse = ""
	if not neuer(neu, version()): zustand = AKTUELL; return
	for a: Variant in (d.get("assets", []) as Array):
		if a is Dictionary and a.get("name", "") == PAKET: adresse = str(a.get("browser_download_url", "")); groesse = int(a.get("size", 0)); summe = str(a.get("digest", "")).trim_prefix("sha256:").to_lower()
	var gut := adresse.begins_with("https://github.com/kaveyro/sumi/") or (quelle != QUELLE and adresse.begins_with("http://127.0.0.1:"))
	if not gut or summe.length() != 64: _nein("no package to install"); return
	neues = schlagzeilen(str(d.get("body", ""))); zustand = NEU; if quelle != QUELLE and sp.argumente.has("hole"): hole()
# Die fetten Zeilen der Veroeffentlichung, hoechstens vier
static func schlagzeilen(t: String) -> Array[String]:
	var L: Array[String] = []
	for z in t.split("\n"): var s := z.strip_edges(); if L.size() < 4 and s.length() > 4 and s.length() < 64 and s.begins_with("**") and s.ends_with("**") and s.count("**") == 2 and s != "**Fixed**": L.append(s.substr(2, s.length() - 4))
	return L
func brich_ab() -> void:
	if zustand != LAEDT: return
	netz.cancel_request(); netz.download_file = ""; DirAccess.remove_absolute(ordner + "/" + PAKET); zustand = NEU
func hole() -> void:
	if zustand != NEU: return
	zustand = LAEDT; Sicherung.merke(); DirAccess.make_dir_recursive_absolute(ordner); netz.download_file = ordner + "/" + PAKET; netz.timeout = 0.; if netz.request(adresse, ["User-Agent: Sumi"]) != OK: _nein("no connection")
func anteil() -> float: return clampf(netz.get_downloaded_bytes() / float(maxi(groesse, 1)), 0., 1.) if zustand == LAEDT else 0.
func _geladen() -> void:
	var p := ordner + "/" + PAKET; var f := FileAccess.open(p, FileAccess.READ); var l := f.get_length() if f != null else 0; f = null
	if l != groesse or FileAccess.get_sha256(p) != summe: DirAccess.remove_absolute(p); _nein("the package was damaged, nothing was changed"); return
	var z := ZIPReader.new(); if z.open(p) != OK or not z.file_exists("Sumi.exe"): _nein("the package was damaged, nothing was changed"); return
	var b := z.read_file("Sumi.exe"); z.close(); DirAccess.remove_absolute(p); if b.size() < 1000000 or b[0] != 77 or b[1] != 90: _nein("the package was damaged, nothing was changed"); return
	var n := FileAccess.open(programm + ".neu", FileAccess.WRITE); if n == null: _nein("this folder cannot be written to"); return
	n.store_buffer(b); var ok := n.get_error() == OK; n.close(); if not ok: DirAccess.remove_absolute(programm + ".neu"); _nein("the disk is full"); return
	_tausche()
# Ein laufendes Programm laesst sich unter Windows umbenennen, aber nicht ueberschreiben
func _tausche() -> void:
	_raeume(); if DirAccess.rename_absolute(programm, programm + ALT) != OK: DirAccess.remove_absolute(programm + ".neu"); _nein("Sumi.exe is locked, please try again"); return
	if DirAccess.rename_absolute(programm + ".neu", programm) != OK: DirAccess.rename_absolute(programm + ALT, programm); _nein("Sumi.exe is locked, please try again"); return
	zustand = BEREIT; if startet: OS.create_process(programm, OS.get_cmdline_args() if quelle == QUELLE else PackedStringArray(["--headless", "--audio-driver", "Dummy", "--quit-after", "400"])); get_tree().quit()
func satz() -> String:
	match zustand:
		FRAGT: return "looking ..."
		AKTUELL: return "up to date"
		NEU: return "%s is ready" % neu
		LAEDT: return "loading %d%%" % roundi(anteil() * 100.)
		BEREIT: return "starting again"
		FEHLER: return grund
	return version()
# Der eine Knopf: nachsehen, laden oder die Seite oeffnen
func druecke() -> void:
	if not moeglich() and quelle == QUELLE: OS.shell_open(SEITE); return
	if zustand == NEU: hole()
	elif zustand == FEHLER and adresse != "": OS.shell_open(SEITE)
	else: frage()
