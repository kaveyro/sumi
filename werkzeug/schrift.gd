extends SceneTree
# Macht aus Archivo Black die schmale, schraege Titelschrift des Browsers. Erst dies, dann schrift.py:
#   Godot_console --headless --path . -s werkzeug/schrift.gd && python werkzeug/schrift.py
const G := 1000
func _init() -> void:
	var f: FontFile = load("res://schrift/archivo-black.woff2"); var s := TextServerManager.get_primary_interface(); var r: RID = f.get_rids()[0]; var aus := {"hoch": f.get_ascent(G), "tief": f.get_descent(G), "z": {}, "paar": []}; var B := {}; var L := []
	for c in range(32, 127) + range(160, 256) + [0x2013, 0x2014, 0x2018, 0x2019, 0x201c, 0x201d, 0x2026, 0x2022]:
		if not f.has_char(c): continue
		var i := s.font_get_glyph_index(r, G, c, 0); var d := s.font_get_glyph_contours(r, G, i); var P := []; for p: Vector3 in d.get("points", PackedVector3Array()): P.append([p.x, p.y, int(p.z)])
		var b: float = f.get_string_size(char(c), HORIZONTAL_ALIGNMENT_LEFT, -1, G).x; aus["z"][str(c)] = {"b": b, "p": P, "e": Array(d.get("contours", PackedInt32Array()))}; B[c] = b; if c < 127: L.append(c)
	for a: int in L: for b: int in L: var k: float = f.get_string_size(char(a) + char(b), HORIZONTAL_ALIGNMENT_LEFT, -1, G).x - B[a] - B[b]; if absf(k) > 2.: aus["paar"].append([a, b, k])
	var w := FileAccess.open("res://web/zwischen/schrift.json", FileAccess.WRITE); w.store_string(JSON.stringify(aus)); print(aus["z"].size(), " Zeichen, ", aus["paar"].size(), " Paare"); quit()
