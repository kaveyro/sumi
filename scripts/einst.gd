class_name Einst
# Einstellungen des Spielers, bleiben ueber Neustarts erhalten. In Testlaeufen wird nichts gelesen oder geschrieben.
const DATEI := "user://einstellungen.cfg"; const VOR := {"musik": 8, "effekte": 8, "wackeln": 10, "blitze": true, "voll": true, "pergament": false, "bewegung": true}
static var w := VOR.duplicate(); static var fest := false
static func lade(sp: Spiel) -> void:
	fest = sp.pruefung; var c := ConfigFile.new()
	if not fest and c.load(DATEI) == OK: for k: String in VOR: w[k] = c.get_value("e", k, VOR[k])
	anwenden(sp, not fest)
static func setze(sp: Spiel, k: String, v: Variant) -> void:
	w[k] = v; anwenden(sp, k == "voll"); if fest: return
	var c := ConfigFile.new(); for x: String in w: c.set_value("e", x, w[x])
	c.save(DATEI)
static func anwenden(sp: Spiel, fenster: bool) -> void:
	for x: Array in [["Musik", "musik"], ["Effekte", "effekte"]]: var i := AudioServer.get_bus_index(x[0]); if i > 0: AudioServer.set_bus_volume_db(i, linear_to_db(pow(int(w[x[1]]) / 8., 1.6) + .0001)); AudioServer.set_bus_mute(i, int(w[x[1]]) == 0)
	Bewegung.an = w["bewegung"]; if not sp.argumente.has("pergament"): RenderingServer.global_shader_parameter_set("farbe", 1. if w["pergament"] else 0.)
	if fenster and DisplayServer.get_name() != "headless": sp.get_window().mode = Window.MODE_FULLSCREEN if w["voll"] else Window.MODE_WINDOWED
