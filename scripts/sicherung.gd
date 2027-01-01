class_name Sicherung
# Kopien des Profils: von selbst bei jedem Start und nach jedem Lauf, dazu von Hand als Datei, die man mitnehmen kann. Eine Kopie enthaelt Spielstand und Einstellungen in einer Datei.
const ENDE := ".sumi"; const HOECHSTENS := 12; const FRISCH := 5; const GROSS := 4 * 1024 * 1024
static var stand := Werk.DATEI; static var einst := Einst.DATEI; static var ordner := "user://sicherung"      # Prueffungen biegen das um
# Erst daneben schreiben, dann tauschen: ein Absturz mitten im Speichern kostet nie den Spielstand
static func schreibe(c: ConfigFile, ziel: String) -> bool:
	if c.save(ziel + ".neu") != OK: return false
	if DirAccess.rename_absolute(ziel + ".neu", ziel) == OK: return true
	return c.save(ziel) == OK
static func _text(p: String) -> String: return FileAccess.get_file_as_string(p) if FileAccess.file_exists(p) else ""
# Nur Zahlen, Texte, Listen und Woerterbuecher. Objekte oder Skripte in einer fremden Datei werden nie gelesen
static func pruefe(t: String) -> ConfigFile:
	if t.length() < 8 or t.length() > GROSS: return null
	for x: String in ["Object(", "Resource(", "ExtResource", "SubResource", "RID(", "Callable(", "Signal("]: if t.contains(x): return null
	var c := ConfigFile.new(); if c.parse(t) != OK: return null
	return c if c.has_section("werk") or c.has_section("rekord") else null
static func _jetzt() -> ConfigFile:
	var c := pruefe(_text(stand)); if c == null: return null
	var e := ConfigFile.new(); if e.load(einst) == OK: for k in e.get_section_keys("e"): c.set_value("e", k, e.get_value("e", k))
	c.set_value("kopie", "version", Auffrischung.version()); c.set_value("kopie", "tag", Time.get_datetime_string_from_system(false, true)); return c
# Neueste zuerst
static func liste() -> Array[String]:
	var r: Array[String] = []; if not DirAccess.dir_exists_absolute(ordner): return r
	for f in DirAccess.get_files_at(ordner): if f.ends_with(ENDE): r.append(ordner + "/" + f)
	r.sort(); r.reverse(); return r
static func _kern(c: ConfigFile) -> String:
	var d := ConfigFile.new(); d.parse(c.encode_to_text()); if d.has_section("kopie"): d.erase_section("kopie")
	return d.encode_to_text()
# Legt eine Kopie an, wenn sich seit der letzten etwas geaendert hat. Liefert den Pfad oder ""
static func merke(immer := false) -> String:
	var c := _jetzt(); if c == null: return ""
	var L := liste(); if not immer and not L.is_empty(): var a := pruefe(_text(L[0])); if a != null and _kern(a) == _kern(c): return ""
	DirAccess.make_dir_recursive_absolute(ordner); var p := ordner + "/" + _name() + ENDE
	while FileAccess.file_exists(p): OS.delay_msec(1); p = ordner + "/" + _name() + ENDE
	if not schreibe(c, p): return ""
	_duenne(); return p
static func _name() -> String: return "sumi_" + Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_") + "_%03d" % int(fmod(Time.get_unix_time_from_system(), 1.) * 1000.)
# Die letzten fuenf bleiben, davor je Tag eine, hoechstens zwoelf
static func _duenne() -> void:
	var L := liste(); var tage := {}; var n := 0
	for i in L.size():
		var tag := L[i].get_file().substr(5, 10); var bleibt := i < FRISCH or (not tage.has(tag) and n < HOECHSTENS); tage[tag] = true
		if bleibt: n += 1
		else: DirAccess.remove_absolute(L[i])
# Beim Start: ist der Spielstand kaputt, kommt die letzte heile Kopie zurueck. Liefert true, wenn das noetig war
static func start() -> bool:
	var t := _text(stand); if t == "" and not FileAccess.file_exists(stand): return false
	if pruefe(t) != null: merke(); return false
	DirAccess.rename_absolute(stand, stand + ".kaputt"); for p in liste(): if lies(_text(p), false): return true
	return false
# Spielt eine Kopie ein. Der bisherige Stand wird vorher selbst gesichert
static func lies(t: String, vorher := true) -> bool:
	var c := pruefe(t); if c == null: return false
	if vorher: merke()
	if c.has_section("e"):
		var e := ConfigFile.new(); for k in c.get_section_keys("e"): if Einst.VOR.has(k) and typeof(c.get_value("e", k)) == typeof(Einst.VOR[k]): e.set_value("e", k, c.get_value("e", k))
		schreibe(e, einst); c.erase_section("e")
	if c.has_section("kopie"): c.erase_section("kopie")
	return schreibe(c, stand)
static func text() -> String: var c := _jetzt(); return "" if c == null else c.encode_to_text()
# Als Datei zum Mitnehmen: unter Dokumente/Sumi, im Browser als Herunterladen
static func ausgabe(ziel := "") -> String:
	var t := text(); if t == "": return ""
	var n := _name() + ENDE; if OS.has_feature("web"): JavaScriptBridge.download_buffer(t.to_utf8_buffer(), n, "text/plain"); return n
	var d := ziel if ziel != "" else OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS) + "/Sumi"; DirAccess.make_dir_recursive_absolute(d); var c := ConfigFile.new(); c.parse(t); return d + "/" + n if schreibe(c, d + "/" + n) else ""
static func wann(p: String) -> String: var s := p.get_file().trim_prefix("sumi_"); return s.substr(0, 10) + ", " + s.substr(11, 5).replace("-", ":")
static func inhalt(p: String) -> String:
	var c := pruefe(_text(p)); if c == null: return "damaged"
	return "%d runs, %d deeds, %d pigment" % [int(c.get_value("rekord", "laeufe", 0)), (c.get_value("werk", "taten", []) as Array).size(), int(c.get_value("werk", "pigment", 0))]
