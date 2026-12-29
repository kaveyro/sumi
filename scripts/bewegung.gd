class_name Bewegung
# Aufgenommene Bewegungen (Universal Animation Library 1 und 2, Quaternius, CC0), umgerechnet in unsere Haltungen von werkzeug/bewegung.mjs
static var an := true      # im Menue umschaltbar, aus = die von Hand gebauten Haltungen
static var _kopf := {}; static var _w := PackedFloat32Array()
const KREIS := [3, 4, 5, 6, 7, 8, 9, 10, 11, 14, 15, 16, 24, 25, 29, 30]      # Winkel: laufen im Kreis, der kurze Weg zaehlt
# Zeitplan je Bewegung: [Zeit im Spiel, Aufnahme, Zeit in der Aufnahme]. Der Treffer der Aufnahme liegt auf dem Treffer im Spiel.
const PLAN := {
	"h1": [[0., "hieb1", .09], [.13, "hieb1", .25], [.33, "hieb1", .433], [.6, "hieb1r", .22]],
	"h2": [[0., "hieb2", .12], [.12, "hieb2", .267], [.36, "hieb2", .5], [.6, "hieb2r", .2]],
	"h3": [[0., "hieb3", .24], [.245, "hieb3", .65], [.55, "hieb3", .95], [.85, "hieb3", 1.35]],
	"iai": [[0., "iai", .02], [.16, "iai", .22], [.21, "iai", .333], [.55, "iai", .7], [.86, "iai", 1.28]],
	"weh": [[0., "brust", .0], [.08, "brust", .05], [.36, "brust", .333]],
	"tot": [[0., "sturz", .03], [.8, "sturz", .833]],
	# Samurai: Ausholen laeuft ueber 0..1 der Warnzeit und haelt am Ende fast still, danach der Schlag in Sekunden
	"s_quer_aus": [[0., "quer", .06], [.62, "quer", .3], [1., "quer", .355]], "s_quer": [[0., "quer", .355], [.07, "quer", .487], [.17, "quer", .59], [.75, "quer", .74]],
	"s_hoch_aus": [[0., "hoch", .12], [.62, "hoch", .37], [1., "hoch", .44]], "s_hoch": [[0., "hoch", .44], [.07, "hoch", .525], [.14, "hoch", .6], [.4, "hoch", 1.02], [.75, "hoch", 1.42]],
	"s_weh0": [[0., "wank", .04], [.16, "wank", .2], [.4, "wank", .5]], "s_weh1": [[0., "sturz", .02], [.13, "sturz", .09], [.4, "sturz", .03]], "s_weh2": [[0., "brust", .0], [.1, "brust", .06], [.4, "brust", .333]],
	"s_prall": [[0., "wank", .05], [.12, "wank", .2], [.34, "wank", .36], [.75, "wank", .82]]}
# Der gemalte Hieb folgt dem Weg der Klinge in der Aufnahme
const BOGEN := {"s_quer": {"kipp": 4., "w0": -140., "w1": 99., "hoehe": .98}, "s_hoch": {"kipp": 100., "w0": -140., "w1": 30., "hoehe": 1.05}, "h1": {"kipp": -30., "w0": -118., "w1": 88., "hoehe": 1.02}, "h2": {"kipp": 17., "w0": 100., "w1": -108., "hoehe": .95}, "h3": {"kipp": 14., "w0": -300., "w1": 50., "hoehe": 1.}}

static func _lade() -> void:
	var f := FileAccess.open("res://modelle/bewegung.bin", FileAccess.READ); _kopf = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8()); _w = f.get_buffer(f.get_length() - f.get_position()).to_float32_array()
static func bild(name: String, t: float) -> PackedFloat32Array:
	if _kopf.is_empty(): _lade()
	var k: Dictionary = _kopf[name]; var x := clampf(t * 60., 0., float(k["bilder"]) - 1.001); var i := int(x); var o := (int(k["ab"]) + i) * Posen.N; return Posen.misch(_w.slice(o, o + Posen.N), _w.slice(o + Posen.N, o + 2 * Posen.N), x - i)
static func hol(was: String, t: float) -> PackedFloat32Array:
	var P: Array = PLAN[was]; var a: Array = P[0]; t = maxf(t, 0.)
	for b: Array in P:
		if t < float(b[0]):
			var u := (t - float(a[0])) / (float(b[0]) - float(a[0])); if a[1] == b[1]: return bild(a[1], lerpf(a[2], b[2], u))
			return misch(bild(a[1], a[2]), bild(b[1], float(b[2]) * u), smoothstep(0., .4, u))      # Uebergang in die naechste Aufnahme
		a = b
	return bild(a[1], a[2])
# Lauf: ein Umlauf sind zwei Schritte ueber RUNDE Meter, bei phase 0 setzt der rechte Fuss auf. Der Schwertarm bleibt hinten, damit die Klinge nicht vor dem Gesicht pendelt.
const RUNDE := 4.85
static func lauf(phase: float, arm: PackedFloat32Array) -> PackedFloat32Array:
	var P := Posen; var q := bild("lauf", fposmod(phase + .54, 1.) * .9333); var dreh := q[P.HW] + q[P.BW]; q[P.HN] += 9.
	q[P.GW] = arm[P.GW] + dreh * .8; q[P.GR] = arm[P.GR]; q[P.GH] = arm[P.GH] + sin(phase * TAU * 2.) * .025; q[P.KL] = arm[P.KL] + dreh * .5; q[P.KS] = arm[P.KS] + sin(phase * TAU * 2. + .9) * 5.; q[P.KO] = arm[P.KO]; return q
# Schlag, Treffer und Abprall der Samurai. mehr > 1 uebertreibt den Ausschlag. Die Aufnahme wandert zur Seite, das macht im Spiel der Koerper selbst: Fuesse und Becken ruecken zurueck.
static func sam(was: String, t: float, mehr := 1.) -> PackedFloat32Array:
	var P := Posen; var q := hol(was, t)
	if mehr != 1.: var a: Array = PLAN[was][-1]; q = misch(bild(a[1], a[2]), q, mehr)
	var s := q[P.HX] * .75; q[P.HX] -= s; q[P.FLX] -= s; q[P.FRX] -= s; return q
# Gehen der Samurai in jede Richtung: die Fuesse folgen der Aufnahme, der Oberkoerper bleibt in seiner Deckung q. Seitwaerts werden die Schritte kuerzer.
const GEH := 1.26
static func geh(q: PackedFloat32Array, phase: float, ri: Vector3, stark: float) -> PackedFloat32Array:
	var P := Posen; var g := bild("geh", fposmod(phase + .54, 1.) * 1.3333); var r := q.duplicate(); var weit := kuerze(ri) * stark; var vor := clampf(-ri.z, 0., 1.)
	for f: int in [P.FLX, P.FRX]: r[f] += ri.x * g[f + 2] * weit; r[f + 2] -= ri.z * g[f + 2] * weit; r[f + 1] += maxf(0., g[f + 1]) * stark; r[f + 4] += g[f + 4] * stark * (vor if vor > 0. else .35)
	r[P.HY] += (g[P.HY] + .05) * stark; r[P.HX] += g[P.HX] * stark; r[P.HR] += g[P.HR] * stark; r[P.HW] += g[P.HW] * stark * vor; r[P.BW] += g[P.BW] * stark * vor * .7; r[P.BR] += g[P.BR] * stark; r[P.GH] += (g[P.HY] + .05) * .5 * stark; return r
static func kuerze(ri: Vector3) -> float: return lerpf(.62, 1., absf(ri.z))
static func misch(a: PackedFloat32Array, b: PackedFloat32Array, t: float) -> PackedFloat32Array:
	var p := Posen.misch(a, b, t)
	for i: int in KREIS: p[i] = a[i] + wrapf(b[i] - a[i], -180., 180.) * t
	return p
static func nahe(q: PackedFloat32Array, z: PackedFloat32Array) -> void:
	for i: int in KREIS: q[i] = z[i] + wrapf(q[i] - z[i], -180., 180.)
