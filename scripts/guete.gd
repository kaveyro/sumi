class_name Guete
# Wie fein das Bild gerechnet wird. Einstellung "bild": 0 von selbst, 1 fein, 2 mittel, 3 grob. Von selbst heisst: gemessen wird, was die Grafikkarte wirklich braucht, und danach geht es eine Stufe hinunter oder wieder hinauf.
# Nur wenn sie bremst, hilft ein groeberes Bild. Haengt es am Prozessor, bleibt alles, wie es ist. Im Browser misst Spiel._guete_messen auf seine Art
# Je Stufe: [Faktor der Aufloesung, Kantenglaettung, Schattenkarte, Weichheit der Schatten]
const STUFEN := [[1., Viewport.MSAA_4X, 8192, 2], [.84, Viewport.MSAA_2X, 4096, 1], [.66, Viewport.MSAA_2X, 2048, 0], [.5, Viewport.MSAA_DISABLED, 2048, 0]]
const NAMEN := ["by itself", "fine", "medium", "rough"]
static var stufe := 0; static var _n := 0; static var _sum := 0.; static var _gpu := 0.; static var _zeit := 0; static var _ruhe := 0; static var _deckel := 0; static var _hoch := -99; static var _fenster := 0
static func von_hand(sp: Spiel) -> bool: return int(Einst.w["bild"]) > 0 or sp.argumente.has("bild")
static func faktor(sp: Spiel) -> float:
	var voll := clampf(1620. / maxf(sp.get_window().size.y, 1.), 1., 1.5); return voll * float(STUFEN[stufe][0])
static func setze(sp: Spiel) -> void:      # nach jeder Aenderung der Einstellung und beim Start
	if sp.einfach: sp.guete = [sp.guete, 1., .8, .58][int(sp.argumente.get("bild", Einst.w["bild"]))]
	elif von_hand(sp): stufe = [0, 0, 1, 3][int(sp.argumente.get("bild", Einst.w["bild"]))]
	elif sp.pruefung: stufe = 0
	else: stufe = clampi(int(Einst.w["bildstufe"]), 0, 3); _deckel = 0
	wende_an(sp); RenderingServer.viewport_set_measure_render_time(sp.get_viewport().get_viewport_rid(), not sp.einfach and (not von_hand(sp) or sp.argumente.has("messen")))
static func wende_an(sp: Spiel) -> void:
	_n = 0; _sum = 0.; _gpu = 0.; sp._fein(); if sp.einfach or DisplayServer.get_name() == "headless": return
	var S: Array = STUFEN[stufe]; var v := sp.get_viewport(); v.msaa_3d = S[1]; v.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if v.scaling_3d_scale < 1. else Viewport.SCALING_3D_MODE_BILINEAR
	RenderingServer.directional_shadow_atlas_set_size(S[2], true); RenderingServer.directional_soft_shadow_filter_set_quality(S[3] as RenderingServer.ShadowQuality)
# Ein Bild weiter. Alle anderthalb Sekunden wird entschieden
static func takt(sp: Spiel) -> void:
	if sp.pruefung or von_hand(sp) or sp.einfach: return
	var j := Time.get_ticks_usec(); var ms := (j - _zeit) / 1000.; _zeit = j; if ms > 250. or sp.get_tree().paused: return
	_n += 1; _sum += ms; _gpu += RenderingServer.viewport_get_measured_render_time_gpu(sp.get_viewport().get_viewport_rid()); if _sum < 1500. or _n < 8: return
	var neu := entscheide(stufe, _sum / _n, _gpu / _n); _n = 0; _sum = 0.; _gpu = 0.
	if neu != stufe: stufe = neu; wende_an(sp); Einst.w["bildstufe"] = stufe; if not Einst.fest: Einst.setze(sp, "bildstufe", stufe)
# Reine Rechnung, damit sie sich pruefen laesst: Stufe, Millisekunden je Bild, davon auf der Grafikkarte
static func entscheide(st: int, ms: float, gpu: float) -> int:
	_fenster += 1; _ruhe -= 1
	if ms > 19.5 and gpu > 12. and st < 3:
		if _fenster - _hoch < 14: _deckel = st + 1      # eben erst hinauf und gleich zu viel: dabei bleibt es
		_ruhe = 6; return st + 1
	if gpu > .05 and gpu < 5.2 and ms < 18. and st > _deckel and _ruhe <= 0: _ruhe = 8; _hoch = _fenster; return st - 1
	return st
