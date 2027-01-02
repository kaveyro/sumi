class_name Deutsch
# Deutsche Fassung. Uebersetzt wird erst beim Zeichnen: jeder Zeichenaufruf fragt t(), das Spiel selbst rechnet weiter mit den englischen Saetzen. Was fehlt, bleibt englisch stehen.
# texte/de_worte.txt: englisch, Tabulator, deutsch. Stehen Platzhalter darin (%s, %d), gilt die Zeile auch fuer fertig eingesetzte Saetze, und was eingesetzt wurde, wird wieder uebersetzt.
# texte/de_stimmen.txt und de_alltag.txt liegen Zeile fuer Zeile neben dem Original
static var an := false; static var merk := false; static var fehlt := {}
static var _w := {}; static var _gross := {}; static var _klein := {}; static var _muster: Array[Array] = []; static var _schon := {}; static var _da := false; static var _platz: RegEx; static var _zahl: RegEx
static func schalte(ja: bool) -> void: an = ja; _schon.clear(); if ja: lade()
static func gross(s: String) -> String: return s.replace("ß", "SS").to_upper()
static func lade() -> void:
	if _da: return
	_da = true; _platz = RegEx.create_from_string("%[-+0-9.]*[sdf]"); _zahl = RegEx.create_from_string("[A-Za-z]{2}|^[AIa-z]$")
	for z: String in FileAccess.get_file_as_string("res://texte/de_worte.txt").split("\n", false):
		var t := z.split("\t"); if t.size() == 2: _nimm(t[0].c_unescape(), t[1].c_unescape())
	for D: Array in [["stimmen", false], ["alltag", true]]:
		var A := FileAccess.get_file_as_string("res://texte/%s.txt" % D[0]).split("\n"); var B := FileAccess.get_file_as_string("res://texte/de_%s.txt" % D[0]).split("\n")
		for i in mini(A.size(), B.size()):
			var a := A[i].strip_edges(); var b := B[i].strip_edges(); if a == "" or a[0] in ["#", "=", "+"]: continue
			if D[1]: a = a.substr(a.find(":") + 1).strip_edges(); b = b.substr(b.find(":") + 1).strip_edges()
			elif a[0] == "[": a = a.get_slice("] ", 1); b = b.get_slice("] ", 1)
			_w[a] = b
	_muster.sort_custom(func(x: Array, y: Array) -> bool: return int(x[3]) > int(y[3]))      # lange Muster zuerst, sonst schnappt "%s %s" alles weg
static func _nimm(a: String, b: String) -> void:
	if not _platz.search(a): _w[a] = b.replace("%%", "%"); _w[a.replace("%%", "%")] = b.replace("%%", "%"); _gross[a.to_upper()] = gross(b); _klein[a.to_lower()] = b; return
	_w[a] = b; for gr: bool in [false, true]:
		var s := "^"; var i := 0; var fest := 0
		for m in _platz.search_all(a): var st := a.substr(i, m.get_start() - i); fest += st.strip_edges().length(); s += _flucht(st.to_upper() if gr else st) + ("(.*?)" if m.get_string().ends_with("s") else "([-+0-9.]+)"); i = m.get_end()
		var re := a.substr(i); fest += re.strip_edges().length(); if fest < 2: return
		s += _flucht(re.to_upper() if gr else re) + "$"; var teile := PackedStringArray(); i = 0
		for m in _platz.search_all(b): teile.append(b.substr(i, m.get_start() - i).replace("%%", "%")); i = m.get_end()
		teile.append(b.substr(i).replace("%%", "%")); if gr: for k in teile.size(): teile[k] = gross(teile[k])
		_muster.append([RegEx.create_from_string(s), teile, gr, fest])
static func _flucht(s: String) -> String:
	s = s.replace("%%", "%"); var r := ""; for c in s: r += "\\" + c if c in "\\^$.|?*+()[]{}" else c
	return r
static func t(s: String) -> String:
	if not an or s == "": return s
	if _schon.has(s): return _schon[s]
	if _schon.size() > 6000: _schon.clear()
	var r := _suche(s); _schon[s] = r; if r != s: _schon[r] = r      # Uebersetztes bleibt, wie es ist
	return r
static func _passt(s: String, tief: int) -> String:
	for m in _muster:
		var x := (m[0] as RegEx).search(s); if x == null: continue
		var T: PackedStringArray = m[1]; var r := T[0]; for j in T.size() - 1: r += _suche(x.get_string(j + 1), tief + 1) + T[j + 1]
		return r
	return ""
static func _suche(s: String, tief := 0) -> String:
	if _w.has(s): return _w[s]
	if not _zahl.search(s): return s
	if _gross.has(s): return _gross[s]
	var k := s.strip_edges(); if k != s and k != "": var i := s.find(k); var u := _suche(k, tief); return s.substr(0, i) + u + s.substr(i + k.length())
	if tief < 4:
		var e := k.rfind(". ")      # ein bekannter Satz vorn, dahinter noch einer
		while e > 0:
			if _w.has(k.left(e + 1)): return str(_w[k.left(e + 1)]) + " " + _suche(k.substr(e + 1).strip_edges(), tief)
			e = k.rfind(". ", e - 1)
		var g := _passt(s, tief); if g != "": return g
	for rang: String in [" I", " II", " III", " IV", " V"]: if k.ends_with(rang): var ohne := k.trim_suffix(rang); var wort := _suche(ohne, tief); if wort != ohne: return wort + rang
	# Zusammengesetztes: an Luecken, dann an Satzenden trennen
	if tief < 4:
		var p := k.rfind(". ")      # mehrere Saetze hintereinander: der laengste bekannte Anfang zuerst
		while p > 0:
			var kopf := k.left(p + 1); var d: String = _w.get(kopf, ""); if d == "": d = _passt(kopf, tief)
			if d != "": return d + " " + _suche(k.substr(p + 1).strip_edges(), tief)
			p = k.rfind(". ", p - 1)
		for fuge: String in ["  ", ". ", ": ", ", "]:
			if not k.contains(fuge): continue
			var S := k.split(fuge); var da := false; for j in S.size():
				var n := _suche(S[j], tief + 1); da = da or n != S[j]; S[j] = n
			if da: return fuge.join(S)
	if k.length() > 1 and k[0] != k[0].to_lower(): var n := k[0].to_lower() + k.substr(1); if _w.has(n): var w: String = _w[n]; return w[0].to_upper() + w.substr(1)
	if k.length() > 2 and k[-1] in ".,!?:": var v := k.left(-1); var q := _suche(v, 9); if q != v: return q + k[-1]
	if k.length() > 4 and _klein.has(k.to_lower()): return _klein[k.to_lower()]
	if merk: fehlt[s] = true
	return s
