class_name Einblendung extends Control
# Manga-Streifen beim Finisher. Gross (letzter Gegner im Raum): oben der Ninja, unten der Gegner. Sonst ein kleines Bild rechts, abwechselnd Gegner und Ninja.
# Laeuft in echter Zeit neben dem Finisher her und haelt ihn nicht auf. Beim Schnitt geht das Bild des Gegners mit entzwei.
const BILD := ["ninja", "oni", "ronin", "tengu", "waechter", "waechter2", "speer", "bogen", "schild", "reiher", "reiher2", "ertrunken", "moench", "schatten", "glocke", "glocke2", "haendler", "laeufer", "wolf", "traeger", "zwilling", "puppe", "taenzerin", "spieler", "spieler2", "shogun", "shogun2", "maler", "maler2", "leser", "hund", "archivar", "archivar2", "hof_oni", "hof_noh", "hof_fuchs", "hof_leer", "regent", "regent2", "regent3", "regent4", "daemon", "harpunier", "taucher", "faehrmann", "faehrmann2"]; const AUF := .07; const ZU := .1; const SCHNITT := .62; const SCHNITT_KLEIN := .42
const AUGE := [Vector2(-10, 20), Vector2(20, 25), Vector2(20, 30), Vector2(20, 15), Vector2(20, 10), Vector2(20, 10), Vector2(20, 10), Vector2(20, 10), Vector2(20, 10), Vector2(20, 10), Vector2(20, 10), Vector2(20, 10), Vector2(20, 10), Vector2(20, 10), Vector2(20, 10), Vector2(20, 10), Vector2(20, 10), Vector2(20, 5), Vector2(-20, 45), Vector2(20, 30), Vector2(-10, 65), Vector2(20, 20), Vector2(-20, 20), Vector2(20, -10), Vector2(-20, 15), Vector2(20, 10), Vector2(-20, 15), Vector2(20, 15), Vector2(-20, 20), Vector2(20, 15), Vector2(-20, 20), Vector2(20, 10), Vector2(-20, 10), Vector2(20, 10), Vector2(-20, 10), Vector2(20, 10), Vector2(-20, 10), Vector2(20, 10), Vector2(-20, 10), Vector2(20, 10), Vector2(-20, 10), Vector2(0, 14), Vector2(-20, 15), Vector2(20, 10), Vector2(-20, 15), Vector2(20, 10)]      # so weit rueckt das Bild, damit die Augen im Streifen liegen
var S: Array[Dictionary] = []; var nr := 0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 2: var c := ColorRect.new(); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.visible = false; c.material = Bilder.stoff("einblendung", 0, {"rausch": Bilder.hol("rausch"), "spritzer": Bilder.hol("spritzer")}); add_child(c); S.append({"c": c, "t": 9., "cut": -1., "ende": 0., "opfer": false, "sd": SCHNITT})
	for b: String in BILD + ["tuschstein", "messer", "pinselin", "stempel", "zinnober", "papierne", "nadel"]: if ResourceLoader.exists("res://texturen/gesicht_%s.png" % b): Bilder.hol("gesicht_" + b)      # fehlen nur beim ersten Backen
func sichtbar() -> bool: return S.any(func(s: Dictionary) -> bool: return s["c"].visible)
func leere() -> void: for s in S: s["c"].visible = false; s["t"] = 9.

# wer: 1 Oni, 2 Ronin, 3 Tengu, 4 und 5 Torwaechter mit und ohne Helm, 6 Speer, 7 Bogen, 8 Schild, 9 und 10 The Heron mit ganzer und halber Maske.  rechts: der Gegner steht im Bild rechts vom Ninja
func zeige(wer: int, gross: bool, rechts: bool) -> void:
	leere(); var W := get_viewport_rect().size.x; var H := get_viewport_rect().size.y; var r := 1. if rechts else -1.
	if gross: _an(0, 0, Vector2(W * .5, 112), Vector2(W * .5 + 120., 112), -.045 * r, 0., -r * W * .2, .57, 0., 1.15, r); _an(1, wer, Vector2(W * .5, H - 96), Vector2(W * .5 + 120., 104), -.045 * r, 0., r * W * .2, .53, .09, 1.6, r)
	else: nr += 1; var g := nr % 2 == 1; _an(0, wer if g else 0, Vector2(W - 440, 262), Vector2(350, 98), -.05, .3, 0., .46, 0., 1.3 if g else .62, r)
func _an(i: int, wer: int, mitte: Vector2, halb: Vector2, neig: float, schraeg: float, x: float, mass: float, warte: float, dauer: float, r: float) -> void:
	var s := S[i]; var c: ColorRect = s["c"]; var m := c.material as ShaderMaterial; c.size = (halb + Vector2(110, 110 + absf(neig) * halb.x)) * 2.; c.position = mitte - c.size * .5; s["t"] = -warte; s["ende"] = dauer; s["cut"] = -1.; s["opfer"] = wer > 0; s["sd"] = SCHNITT if halb.x > 400. else SCHNITT_KLEIN; s["r"] = r; s["ort"] = Vector2(x, neig * x) + AUGE[wer] * mass * Vector2(r, 1.); s["weit"] = 26. if halb.x > 400. else 14.
	var bn: String = BILD[wer] if wer > 0 else Tracht.bild(); if ResourceLoader.exists("res://texturen/gesicht_%s.png" % bn): m.set_shader_parameter("gesicht", Bilder.hol("gesicht_" + bn))
	for p: Array in [["mass", c.size], ["halb", halb], ["neig", neig], ["schraeg", schraeg], ["dunkel", 0. if wer > 0 else 1.], ["spiegel", r], ["bild", Vector2(1800, 720) * mass], ["kipp", -.42 * r], ["cut", 0.], ["weg", 0.], ["auf", 0.]]: m.set_shader_parameter(p[0], p[1])
# Der Daemon bricht hervor: ein Streifen quer ueber die ganze Seite
func form() -> void: leere(); var W := get_viewport_rect().size.x; var H := get_viewport_rect().size.y; _an(1, BILD.find("daemon"), Vector2(W * .5, H * .76), Vector2(W * .5 + 120., 150), -.05, 0., W * .1, .62, 0., .95, 1.)
func schnitt() -> void:
	for s in S:
		if float(s["t"]) > 5.: continue
		if s["opfer"]: s["cut"] = 0.; s["t"] = maxf(s["t"], AUF)
		else: s["ende"] = minf(s["ende"], maxf(float(s["t"]) + .3, .5))
func lauf(dt: float) -> void:
	dt = minf(dt, .05)      # im Bild, in dem die Zeitlupe umspringt, ist die umgerechnete Zeit viel zu gross
	for s in S:
		if float(s["t"]) > 5.: continue
		var t := float(s["t"]) + dt; s["t"] = t; var m := (s["c"] as ColorRect).material as ShaderMaterial; var cut := float(s["cut"]); s["c"].visible = t > 0.
		if cut >= 0.: cut += dt; s["cut"] = cut; m.set_shader_parameter("cut", clampf(cut / float(s["sd"]), .001, 1.)); m.set_shader_parameter("weg", smoothstep(.45, 1., cut / float(s["sd"])))
		var zu := smoothstep(float(s["ende"]) - ZU, s["ende"], t) if cut < 0. else 0.; m.set_shader_parameter("auf", (1. - (1. - clampf(t / AUF, 0., 1.)) ** 3) * (1. - zu)); m.set_shader_parameter("t", maxf(t, 0.))
		var ein := exp(-maxf(t, 0.) * 16.); m.set_shader_parameter("ort", (s["ort"] as Vector2) + Vector2((-1. if s["opfer"] else 1.) * float(s["r"]) * (float(s["weit"]) * t * 1.6 - 340. * ein), 0.))
		if t >= float(s["ende"]) or cut >= float(s["sd"]): s["t"] = 9.; s["c"].visible = false
