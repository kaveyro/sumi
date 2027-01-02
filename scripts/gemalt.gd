class_name Gemalt
# The Unpainted: Das Blatt ist leer, erst wo jemand geht, entsteht der Ort. Eine kleine Karte merkt sich, was schon gemalt ist, der Shader tusche liest sie fuer Boden und Dinge
const RAEUME := ["skizze", "linien", "zelt", "pult"]; const N := 96; const MASS := 36.
var sp: Spiel; var an := false; var karte := PackedByteArray(); var bild: Image; var tex: ImageTexture; var t := 0.; var neu_ := false; var voll := -1.
func _init(s: Spiel) -> void: sp = s
func raum(name: String) -> void:
	an = name in RAEUME; if not an: return
	karte.resize(N * N); karte.fill(0); t = 0.; voll = -1.; _bereite()
	male(Vector3(0, 0, 5.6), 3.4, 255.); _zeige()
# Erinnerungen: auch ein gewoehnlicher Raum faengt leer an
func _bereite() -> void:
	if tex == null: bild = Image.create(N, N, false, Image.FORMAT_R8); tex = ImageTexture.create_from_image(bild)
	for v: ShaderMaterial in sp.verdeck: v.set_shader_parameter("gemalt", tex)
func leere(o: Vector3, r: float) -> void: an = true; _bereite(); karte.resize(N * N); karte.fill(0); t = 0.; voll = -1.; male(o, r, 255.); _zeige()
# stark = wie viel in diesem Schritt dazukommt, 255 auf einmal
func male(o: Vector3, r: float, stark: float) -> void:
	if not an: return
	var f := N / MASS; var x := (o.x / MASS + .5) * N; var z := (o.z / MASS + .5) * N; var q := r * f
	for j in range(maxi(0, int(z - q)), mini(N, int(z + q) + 2)):
		for i in range(maxi(0, int(x - q)), mini(N, int(x + q) + 2)):
			var d := 1. - Vector2(i + .5 - x, j + .5 - z).length() / q; if d <= 0.: continue
			var k := j * N + i; var w := mini(255, karte[k] + int(stark * minf(1., d * 2.2))); if w != karte[k]: karte[k] = w; neu_ = true
# Der Radiergummi: alles zwischen zwei Ringen wird wieder leer
func radiere(o: Vector3, r0: float, r1: float) -> void:
	if not an: return
	for j in N: for i in N: var l := Vector2((i + .5) / N - .5, (j + .5) / N - .5) * MASS - Vector2(o.x, o.z); var d := l.length(); if d >= r0 and d <= r1: karte[j * N + i] = 0
	neu_ = true; _zeige()
func anteil() -> float:
	var z := 0; for w in karte: z += 1 if w > 120 else 0
	return float(z) / maxi(1, karte.size())
func _zeige() -> void: bild.set_data(N, N, false, Image.FORMAT_R8, karte); tex.update(bild); neu_ = false
func takt(dt: float) -> void:
	if not an: return
	t += dt; if t < .05: return
	t = 0.; male(sp.ninja.global_position, 2.7, 52.); for g in sp.gegner: if is_instance_valid(g) and g.zustand not in [Samurai.KOMMT, Samurai.TOT]: male(g.global_position, 2.1 if g.boss else 1.3, 30.)
	if voll >= 0.: voll += .55; male(Vector3.ZERO, voll, 120.)      # am Schluss laeuft die Farbe von der Mitte bis zum Rand
	if neu_: _zeige()
