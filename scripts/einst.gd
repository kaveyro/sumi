class_name Einst
# Einstellungen des Spielers, bleiben ueber Neustarts erhalten. In Testlaeufen wird nichts gelesen oder geschrieben.
const DATEI := "user://einstellungen.cfg"; const VOR := {"sprache": "", "bild": 0, "bildstufe": 0, "musik": 8, "effekte": 8, "stimmen": 7, "wackeln": 10, "blitze": true, "seite": true, "voll": true, "pergament": false, "bewegung": true, "knoepfe": 0, "tasten": {}, "schrift": 0, "halten": false, "hilf_fenster": 0, "hilf_tempo": 0, "hilf_haut": false, "hilf_tode": 0, "auffrischen": true, "gesehen": "", "koop_schal": "schnee", "koop_waffe": ""}
static var w := VOR.duplicate(); static var fest := false
static func lade(sp: Spiel) -> void:
	fest = sp.pruefung; var c := ConfigFile.new()
	if not fest and c.load(DATEI) == OK: for k: String in VOR: w[k] = c.get_value("e", k, VOR[k])
	if not fest and not c.has_section_key("e", "schrift") and Finger.klein(): w["schrift"] = 2
	if not fest and not c.has_section_key("e", "bildstufe") and sp.einfach and Finger.hand(): sp.guete = .66
	abgleich(); Tasten.bau()
	anwenden(sp, not fest); Guete.setze(sp)
	# Noch nichts gewaehlt: die Sprache des Rechners
	Deutsch.merk = sp.argumente.has("sprache"); Deutsch.schalte(sp.argumente.get("sprache", "") == "de" if fest else OS.get_locale_language() == "de" if w["sprache"] == "" else w["sprache"] == "de")
# Im Browser schaltet auch die Seite selbst (F11, Startknopf, Esc): nachsehen, was gerade gilt
static func abgleich() -> void: if OS.has_feature("web"): w["voll"] = str(JavaScriptBridge.eval("document.fullscreenElement ? 'ja' : 'nein'")) == "ja"
static func setze(sp: Spiel, k: String, v: Variant) -> void:
	w[k] = v; if k != "bildstufe": anwenden(sp, k == "voll")
	if k == "bild": Guete.setze(sp)
	if k == "sprache": Deutsch.schalte(v == "de")
	if fest: return
	var c := ConfigFile.new(); for x: String in w: c.set_value("e", x, w[x])
	Sicherung.schreibe(c, DATEI)
static func anwenden(sp: Spiel, fenster: bool) -> void:
	for x: Array in [["Musik", "musik"], ["Effekte", "effekte"], ["Stimmen", "stimmen"]]: var i := AudioServer.get_bus_index(x[0]); if i > 0: AudioServer.set_bus_volume_db(i, linear_to_db(pow(int(w[x[1]]) / 8., 1.6) + .0001)); AudioServer.set_bus_mute(i, int(w[x[1]]) == 0)
	Bilder.gross = [1., 1.2, 1.4][int(sp.argumente.get("schrift", w["schrift"]))]; Bewegung.an = w["bewegung"]; if not sp.argumente.has("pergament"): RenderingServer.global_shader_parameter_set("farbe", 1. if w["pergament"] else 0.)
	if OS.has_feature("web"):      # Vollbild gehoert der Seite, siehe web/quelle/start.js
		if fenster and sp.anzeige != null: JavaScriptBridge.eval("window.vollbild(%s)" % ("true" if w["voll"] else "false"))
		return
	if fenster and DisplayServer.get_name() != "headless": sp.get_window().mode = Window.MODE_FULLSCREEN if w["voll"] else Window.MODE_WINDOWED
