class_name Alltag extends Node3D
# Wer im Studio wohnt, bleibt nicht stehen: jeder hat Lieblingsplaetze, geht dazwischen umher, trifft andere und redet mit ihnen. Kommt der Ninja nah, bleiben sie stehen und schauen auf.
# Gespraeche: texte/alltag.txt. Saetze zu Kleidung und letztem Lauf: texte/stimmen.txt, Anlass "kleid".
# [Platz, wohin der Blick geht, Gebiet, wer dort gern steht]
const PLAETZE := [
	[Vector3(-4.2, 0, 4.6), Vector3(-5.8, 0, 3.2), "", ["inkstone", "gate"]], [Vector3(3.6, 0, 8.), Vector3(2.4, 0, 6.6), "", ["inkstone", "moench"]], [Vector3(4.2, 0, 10.2), Vector3(4.6, 0, 9.), "", ["seller", "inkstone", "kind", "heron"]], [Vector3(-3.6, 0, 9.6), Vector3(-6., 0, 8.5), "", ["heron", "puppe"]],
	[Vector3(-15.6, 0, -4.6), Vector3(-15.6, 0, -7.9), "west", ["gate", "shade", "heron"]], [Vector3(-21., 0, -4.6), Vector3(-21., 0, -7.9), "west", ["gate", "shade", "seller"]], [Vector3(-18., 0, 2.2), Vector3(-19.8, 0, -1.2), "west", ["gate", "shade", "wolf"]], [Vector3(-24., 0, 4.4), Vector3(-27., 0, 4.), "west", ["shade"]],
	[Vector3(14.6, 0, -5.2), Vector3(14.6, 0, -7.6), "ost", ["heron"]], [Vector3(17.6, 0, -5.), Vector3(17.6, 0, -7.6), "ost", ["gate"]], [Vector3(20.6, 0, -5.2), Vector3(20.6, 0, -7.6), "ost", ["shade"]], [Vector3(22., 0, 5.6), Vector3(23., 0, 3.2), "ost", ["seller", "inkstone", "schirm"]], [Vector3(18.4, 0, 3.6), Vector3(18.4, 0, .6), "ost", ["inkstone", "moench"]],
	[Vector3(-3.6, 0, 17.4), Vector3(-7., 0, 19.), "garten", ["heron", "kind", "moench", "wolf"]], [Vector3(8.5, 0, 23.4), Vector3(8.5, 0, 20.4), "garten", ["heron", "puppe", "schirm", "inkstone"]], [Vector3(6.4, 0, 16.6), Vector3(7.4, 0, 14.6), "garten", ["seller", "kind", "schirm", "gate"]], [Vector3(-10.6, 0, 22.2), Vector3(-7., 0, 19.), "garten", ["wolf", "moench", "shade"]], [Vector3(0., 0, 14.2), Vector3(0., 0, 24.), "garten", ["gate", "kind", "puppe"]], [Vector3(12.6, 0, 16.), Vector3(15.4, 0, 18.6), "garten", ["gate", "puppe", "wolf"]],
	[Vector3(-7.4, 0, 35.6), Vector3(-9.5, 0, 34.6), "rand", ["seller", "schirm", "moench", "inkstone"]], [Vector3(2.6, 0, 32.6), Vector3(0., 0, 42.), "rand", ["heron", "shade", "kind", "wolf"]], [Vector3(9., 0, 37.8), Vector3(10., 0, 40.), "rand", ["inkstone", "seller"]]]
const TEMPO := {"inkstone": .95, "seller": 1.15, "heron": 1.35, "gate": 1.1, "shade": 1.5, "wolf": 1.7, "schirm": 1.1, "moench": .9, "kind": 1.8, "puppe": 1.2}
var sp: Spiel; var netz := AStarGrid2D.new(); var wer := {}; var heim := {}; var wart := {}; var ziel := {}; var gesehen := {}; var kreis_n := -1; var neuT := 9.; var spricht := {}; var tracht := ""
static var D: Array = []      # [a, b, Bedingungen, [[wer, Satz]...]]
static var gehoert := {}
static func lies() -> void:
	if not D.is_empty(): return
	for z: String in FileAccess.get_file_as_string("res://texte/alltag.txt").split("\n"):
		z = z.strip_edges(); if z == "" or z.begins_with("#"): continue
		if z.begins_with("= "): var t := z.substr(2).split("|"); D.append([t[0].strip_edges(), t[1].strip_edges(), Stimmen._zerlege(t[2] if t.size() > 2 else ""), []]); continue
		var p := z.find(":"); (D.back()[3] as Array).append([z.substr(0, p), z.substr(p + 1).strip_edges()])
func beginne(s: Spiel, leute: Dictionary, freunde: Dictionary) -> void:
	sp = s; lies(); _messe(); wer = {}; for k: String in leute: wer[k] = leute[k]; heim[k] = Lauf.WOHNT[k]
	for k: String in freunde: if k != Werk.begleiter and k != "schatten": wer[k] = freunde[k]; heim[k] = Atelier.GARTEN[k]
	for k: String in wer:
		wart[k] = randf_range(3., 16.); if k == "inkstone": wart[k] = 26.; continue
		if randf() < .55: var P := _platz(k); if not P.is_empty(): var f: Statist = wer[k]; f.global_position = _frei(P[0]); f.schaut = P[1]; f.yaw = Ninja.winkel((P[1] as Vector3) - f.global_position); ziel[k] = P
# Das Wegenetz: Zellen von einem halben Meter, frei ist, was zu einer Flaeche gehoert und in keinem Kreis liegt
func _messe() -> void:
	kreis_n = sp.kreise.size(); netz.region = Rect2i(-58, -22, 116, 112); netz.cell_size = Vector2(.5, .5); netz.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; netz.update(); netz.fill_solid_region(netz.region, true)
	for r in Atelier.flaechen: var a := Vector2i(ceili((r.position.x + .25) * 2.), ceili((r.position.y + .25) * 2.)); var b := Vector2i(floori((r.end.x - .25) * 2.), floori((r.end.y - .25) * 2.)); netz.fill_solid_region(Rect2i(a, b - a + Vector2i.ONE), false)
	for k: Array in sp.kreise:
		var r := float(k[2]) + .42; var m := Vector2(k[0], k[1])
		for x in range(floori((m.x - r) * 2.), ceili((m.x + r) * 2.) + 1):
			for y in range(floori((m.y - r) * 2.), ceili((m.y + r) * 2.) + 1): var c := Vector2i(x, y); if netz.region.has_point(c) and m.distance_to(Vector2(c) * .5) < r: netz.set_point_solid(c)
func _zelle(o: Vector3) -> Vector2i:
	var c := Vector2i(roundi(o.x * 2.), roundi(o.z * 2.)); var best := c; var w := INF
	for x in range(-4, 5):
		for y in range(-4, 5): var q := c + Vector2i(x, y); if netz.region.has_point(q) and not netz.is_point_solid(q) and x * x + y * y < w: w = x * x + y * y; best = q
	return best
func _frei(o: Vector3) -> Vector3: var c := _zelle(o); return Vector3(c.x * .5, 0, c.y * .5)
func weg(von: Vector3, zu: Vector3) -> PackedVector3Array:
	var r := PackedVector3Array(); for p in netz.get_point_path(_zelle(von), _zelle(zu)): r.append(Vector3(p.x, 0, p.y))
	var i := 1      # gerade Strecken glaetten: was man sieht, geht man direkt
	while i < r.size() - 1:
		if _sieht(r[i - 1], r[i + 1]): r.remove_at(i)
		else: i += 1
	return r
func _sieht(a: Vector3, b: Vector3) -> bool:
	var n := ceili(a.distance_to(b) / .25); for i in n + 1: var o := a.lerp(b, float(i) / n); if netz.is_point_solid(Vector2i(roundi(o.x * 2.), roundi(o.z * 2.))): return false
	return true
func _platz(k: String) -> Array:
	var besetzt := ziel.values(); var P := PLAETZE.filter(func(p: Array) -> bool: return k in p[3] and (p[2] == "" or Oeffnung.ist(p[2])) and not besetzt.has(p)); return P.pick_random() if not P.is_empty() else []
func _los(k: String, o: Vector3, blick: Vector3) -> void:
	var f: Statist = wer[k]; f.geh_hin(weg(f.global_position, o), blick, TEMPO.get(k, 1.1))
func nah(f: Statist) -> float: return Vector2(f.global_position.x - sp.ninja.global_position.x, f.global_position.z - sp.ninja.global_position.z).length()
# Jemand wurde angesprochen: ein laufendes Gespraech ist damit vorbei
func halt(k: String) -> void:
	if not spricht.is_empty() and k in [spricht["a"], spricht["b"]]: _schluss()
	wart[k] = 12.; var f: Statist = wer[k]; f.pfad.clear(); f.schaut = Vector3.INF
func _schluss() -> void:
	for k: String in [spricht["a"], spricht["b"]]: wart[k] = randf_range(3., 9.); (wer[k] as Statist).partner = null
	spricht = {}; neuT = randf_range(10., 20.)
func _process(dt: float) -> void:
	if sp == null or sp.lauf.modus != "werk": return
	if kreis_n != sp.kreise.size(): _messe()
	var zu := sp.anzeige.rede.offen or sp.anzeige.gesicht.offen; if zu: return
	for k: String in wer:
		var f: Statist = wer[k]; if not is_instance_valid(f): continue
		if k == Werk.begleiter: f.pfad.clear(); continue
		var n := nah(f); f.wartet = n < 1.9 and spricht.is_empty(); if n < .8 and sp.ninja.zustand == Ninja.FREI: var d := sp.ninja.position - f.global_position; d.y = 0.; sp.ninja.position = sp.halte(sp.ninja.position + d.normalized() * minf(.8 - n, 4. * dt), .4)
		if n < 3.4: _bemerkt(k, f)
		if not f.pfad.is_empty() or n < 1.9 or (not spricht.is_empty() and k in [spricht["a"], spricht["b"]]): continue
		if ziel.has(k) and n > 3.4: f.schaut = ziel[k][1]
		elif n <= 3.4: f.schaut = Vector3.INF
		wart[k] = float(wart[k]) - dt; if wart[k] > 0.: continue
		wart[k] = randf_range(14., 34.); ziel.erase(k); var P := _platz(k) if randf() < .8 else []
		if P.is_empty(): _los(k, heim[k], Vector3.ZERO); ziel[k] = [heim[k], Vector3.ZERO]
		else: ziel[k] = P; _los(k, P[0], P[1])
	for x in sp.lauf.orte: if x.has("wer") and wer.has(x["wer"]): x["o"] = (wer[x["wer"]] as Statist).global_position + Vector3(0, 0, 1.15)
	_reden(dt)
# Wer den Ninja in neuen Sachen oder nach einem Lauf zum ersten Mal sieht, sagt etwas dazu
func _bemerkt(k: String, f: Statist) -> void:
	var t := str(Tracht.an) + Werk.schal; if t != tracht: tracht = t; gesehen = {}
	if gesehen.has(k) or f.redeT > 0. or not spricht.is_empty() or Stimmen.stumm: return
	gesehen[k] = true; if not Stimmen.LEUTE.has(k): return
	var s := Stimmen.satz(k, "kleid", Stimmen.fakten(sp, false)); if s != "": f.sage(s); f.schaut = Vector3.INF
func _reden(dt: float) -> void:
	if spricht.is_empty():
		neuT -= dt; if neuT > 0.: return
		neuT = 4.; var F := Stimmen.fakten(sp, false); var M := D.filter(func(d: Array) -> bool: return wer.has(d[0]) and wer.has(d[1]) and d[0] != Werk.begleiter and d[1] != Werk.begleiter and Stimmen._gilt(d[2], F)); if M.is_empty(): return
		M.shuffle(); M.sort_custom(func(a: Array, b: Array) -> bool: return int(gehoert.get(a[3][0][1], 0)) < int(gehoert.get(b[3][0][1], 0))); var x: Array = M[0]; gehoert[x[3][0][1]] = int(gehoert.get(x[3][0][1], 0)) + 1; beginne_rede(x); return
	var a: Statist = wer[spricht["a"]]; var b: Statist = wer[spricht["b"]]; spricht["t"] = float(spricht["t"]) + dt
	if not a.pfad.is_empty():
		if spricht["t"] > 40.: _schluss()
		return
	a.schaut = b.global_position; b.schaut = a.global_position; var i: int = spricht["i"]; var Z: Array = spricht["z"]
	if i < 0:
		if minf(nah(a), nah(b)) < 13. or spricht["t"] > 30.: spricht["i"] = 0; spricht["wann"] = spricht["t"]
		return
	if float(spricht["t"]) < float(spricht["wann"]) or sp.klang.mund.nebenbei.playing and float(spricht["t"]) < float(spricht["wann"]) + 8.: return
	if i >= Z.size(): _schluss(); return
	var f: Statist = wer[Z[i][0]]; for g: Statist in [a, b]: if g != f: g.redeT = minf(g.redeT, .25)
	f.sage(Z[i][1]); if nah(f) < 11. and not Mund.an(): var L := Stimmen.LEUTE if Stimmen.LEUTE.has(Z[i][0]) else Stimmen.GAESTE; var S: Array = L.get(Z[i][0], L.values()[0]); sp.klang.spiel(S[3], f.global_position, -12., S[4])
	spricht["i"] = i + 1; spricht["wann"] = float(spricht["t"]) + clampf(1.5 + str(Z[i][1]).length() * .05, 2.4, 5.2)
func beginne_rede(x: Array) -> void:
	var a: Statist = wer[x[0]]; var b: Statist = wer[x[1]]; b.pfad.clear(); var d := a.global_position - b.global_position; d.y = 0.; var best := Vector3.INF
	for i in 8: var o := b.global_position + d.normalized().rotated(Vector3.UP, [0., .6, -.6, 1.2, -1.2, 2., -2., PI][i]) * 1.9; var z := _frei(o); if z.distance_to(o) < .6: best = z; break
	if best == Vector3.INF: return
	spricht = {"a": x[0], "b": x[1], "z": x[3], "i": -1, "t": 0., "wann": 0.}; ziel.erase(x[0]); _los(x[0], best, b.global_position); a.partner = b; b.partner = a
