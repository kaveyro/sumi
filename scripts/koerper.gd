class_name Koerper extends Node3D
# Figur aus Netz, Skelett und Schwert. Die Haltung wird jedes Bild per IK aus einer Zahlenreihe geloest.
enum {BECKEN, BAUCH, BRUST, KOPF, ARMR, UNTERR, HANDR, ARML, UNTERL, HANDL, BEINR, SCHIENR, FUSSR, BEINL, SCHIENL, FUSSL, SCHOSSV, SCHOSSH, SCHOSSR, SCHOSSL, SODER, SODEL}
var skel := Skeleton3D.new(); var netz := MeshInstance3D.new(); var schwert := MeshInstance3D.new()
var daten: Dictionary; var name_: String; var J := PackedVector3Array(); var D: Array[Transform3D] = []
var ruheB := {}; var laengen := {}
var schwung := Vector3.ZERO; var schwungV := Vector3.ZERO; var alt := Vector3.ZERO; var altV := Vector3.ZERO
var p := PackedFloat32Array(); var griff := Vector3.ZERO; var klinge := Vector3.FORWARD
static var stoff: ShaderMaterial

static func material() -> ShaderMaterial:
	if stoff == null: stoff = ShaderMaterial.new(); stoff.shader = load("res://shader/tusche.gdshader"); stoff.set_shader_parameter("rausch", Bilder.hol("rausch"))
	return stoff

var griffweite := -.15      # wo die linke Hand am Schaft liegt, vor (+) oder hinter (-) der rechten
func bau(modell: String, kopf := "", waffe := "katana") -> void:
	name_ = modell + "+" + kopf if kopf != "" else modell; daten = Modell.misch(modell, kopf) if kopf != "" else Modell.lade(modell)
	var neu := skel.get_bone_count() == 0; if not neu: J.clear(); D.clear(); skel.clear_bones()      # eine Unterart baut auf dem Leib ihrer Oberart auf
	var kn: Array = daten["kopf"]["knochen"]; var ge: Dictionary = daten["kopf"]["gelenke"]
	for i in kn.size():
		var v: Array = ge[kn[i]]; var o := Vector3(v[0], v[1], v[2]); J.append(o); D.append(Transform3D(Basis(), o)); skel.add_bone(kn[i]); skel.set_bone_rest(i, Transform3D(Basis(), o)); skel.set_bone_pose_position(i, o)
	if neu: add_child(skel); skel.add_child(netz); add_child(schwert)
	netz.mesh = Modell.netz(name_, daten, true); netz.material_override = material(); netz.skin = skel.create_skin_from_rest_transforms(); netz.skeleton = NodePath("..")
	schwert.mesh = Modell.netz(waffe, Modell.lade(waffe)); schwert.material_override = material()
	for r: Array in [[ARMR, UNTERR, HANDR], [ARML, UNTERL, HANDL], [BEINR, SCHIENR, FUSSR], [BEINL, SCHIENL, FUSSL]]:
		var a := J[r[0]]; var m := J[r[1]]; var e := J[r[2]]; var d := (e - a).normalized(); var n := (m - a - d * d.dot(m - a)).cross(d).normalized()
		ruheB[r[0]] = _b(m - a, n).transposed(); ruheB[r[1]] = _b(e - m, n).transposed(); laengen[r[0]] = Vector2(a.distance_to(m), m.distance_to(e))
	for s: int in [HANDR, HANDL]: ruheB[s] = _b(Vector3(0, 0, -1), Vector3(0, 0, -1).cross((J[s] - J[s - 1]).normalized())).transposed()

# Anderer Leib, Kopf oder andere Waffe auf demselben Skelett
func tausche(modell: String, kopf: String, waffe: String) -> void:
	name_ = modell + "+" + kopf; daten = Modell.misch(modell, kopf); netz.mesh = Modell.netz(name_, daten, true); schwert.mesh = Modell.netz(waffe, Modell.lade(waffe))
static func _b(x: Vector3, n: Vector3) -> Basis:
	x = x.normalized(); n = (n - x * x.dot(n)).normalized(); return Basis(x, n, x.cross(n))
static func eb(w: float, n: float, r: float) -> Basis: return Basis(Vector3.UP, deg_to_rad(w)) * Basis(Vector3.RIGHT, -deg_to_rad(n)) * Basis(Vector3.BACK, -deg_to_rad(r))

func _glied(o: int, m: int, a: Vector3, ziel: Vector3, pol: Vector3) -> Vector3:
	var l: Vector2 = laengen[o]; var v := ziel - a; var s := clampf(v.length(), absf(l.x - l.y) + .02, (l.x + l.y) * .998); var d := v.normalized()
	var x := (l.x * l.x - l.y * l.y + s * s) / (2 * s); var h := sqrt(maxf(l.x * l.x - x * x, 0.)); var pp := pol - d * d.dot(pol); pp = pp.normalized() if pp.length() > .001 else Vector3.UP
	var mi := a + d * x + pp * h; var e := a + d * s; var n := pp.cross(d)
	D[o] = Transform3D(_b(mi - a, n) * (ruheB[o] as Basis), a); D[m] = Transform3D(_b(e - mi, n) * (ruheB[m] as Basis), mi); return e

func stelle(q: PackedFloat32Array, dt := 0.) -> void:
	p = q; var P := Posen
	var hh := J[BECKEN] + Vector3(q[P.HX], q[P.HY], -q[P.HZ]); var bh := eb(q[P.HW], q[P.HN], q[P.HR]); var bc := bh * eb(q[P.BW], q[P.BN], q[P.BR]); var bs := bh.slerp(bc, .5)
	var pb := hh + bh * (J[BAUCH] - J[BECKEN]); var pc := pb + bs * (J[BRUST] - J[BAUCH]); var pk := pc + bc * (J[KOPF] - J[BRUST])
	D[BECKEN] = Transform3D(bh, hh); D[BAUCH] = Transform3D(bs, pb); D[BRUST] = Transform3D(bc, pc); D[KOPF] = Transform3D(eb(q[P.KW], q[P.KN], 0), pk)
	# Arme und Klinge
	var g := pc + Basis(Vector3.UP, deg_to_rad(q[P.GW])) * Vector3(0, 0, -q[P.GR]) + Vector3(0, q[P.GH], 0); var bl := Basis(Vector3.UP, deg_to_rad(q[P.KL])); var ks := deg_to_rad(q[P.KS]); var kd := bl * Vector3(0, sin(ks), -cos(ks))
	var sr := pc + bc * (J[ARMR] - J[BRUST]); var ziel := g + (sr - g).normalized() * .06; var hr := _glied(ARMR, UNTERR, sr, ziel, bc * Vector3(.6, -1, .4)); g += hr - ziel
	D[HANDR] = Transform3D(_b(kd, kd.cross((hr - D[UNTERR].origin).normalized() + Vector3(.001, 0, 0))) * (ruheB[HANDR] as Basis), hr)
	var sl := pc + bc * (J[ARML] - J[BRUST]); var frei := pc + bc * Vector3(q[P.LX], q[P.LY], -q[P.LZ]); var zh := clampf(q[P.ZH], 0, 1); var gl := g + kd * griffweite; ziel = frei.lerp(gl + (sl - gl).normalized() * .06, zh)
	var hl := _glied(ARML, UNTERL, sl, ziel, bc * Vector3(-.6, -1, .4)); var ga := (bc * Vector3(0, .3, -1)).lerp(kd, zh).normalized(); D[HANDL] = Transform3D(_b(ga, ga.cross((hl - D[UNTERL].origin).normalized() + Vector3(.001, 0, 0))) * (ruheB[HANDL] as Basis), hl)
	# Beine
	var vor := bh * Vector3(0, 0, -1); vor.y = 0; var vm := 0.; var hm := 0.; var sm := [0., 0.]
	for s in 2:
		var o := BEINR if s == 0 else BEINL; var f := P.FRX if s == 0 else P.FLX; var sg := 1. if s == 0 else -1.; var hp := hh + bh * (J[o] - J[BECKEN]); var bf := Basis(Vector3.UP, deg_to_rad(q[f + 3]))
		var an := Vector3(q[f], J[o + 2].y + q[f + 1], -q[f + 2]); var e := _glied(o, o + 1, hp, an, bf * Vector3(sg * .12, .15, -1) + vor * .6); D[o + 2] = Transform3D(bf * Basis(Vector3.RIGHT, -deg_to_rad(q[f + 4])), e)
		var t := bh.inverse() * (D[o + 1].origin - hp); vm = maxf(vm, atan2(-t.z, -t.y)); hm = maxf(hm, atan2(t.z, -t.y)); sm[s] = maxf(0., atan2(t.x * sg, -t.y))
	if dt > 0.:
		var v := (global_position - alt) / dt if alt != Vector3.ZERO else Vector3.ZERO; alt = global_position; var a := ((v - altV) / dt).limit_length(60.); altV = v; a = global_basis.inverse() * a
		var n := ceili(dt / .009); var d := dt / n
		for i in n: schwungV += (-a * .11 - schwung * 160. - schwungV * 9.) * d; schwung += schwungV * d
		schwung = schwung.limit_length(.9)
	var sv := clampf(-schwung.z * 1.6, -.3, .7); var sx := clampf(schwung.x * 1.6, -.6, .6); vm = clampf(vm * .85 + maxf(sv, -.1), 0., 1.7); hm = clampf(hm * .75 - minf(sv, .1), 0., 1.5); var vs := hh - bh * J[BECKEN]
	D[SCHOSSV] = Transform3D(bh * Basis(Vector3.RIGHT, vm), vs + bh * J[SCHOSSV]); D[SCHOSSH] = Transform3D(bh * Basis(Vector3.RIGHT, -hm), vs + bh * J[SCHOSSH])
	D[SCHOSSR] = Transform3D(bh * Basis(Vector3.BACK, clampf(sm[0] * .8 + maxf(sx, 0.), 0., 1.2)), vs + bh * J[SCHOSSR]); D[SCHOSSL] = Transform3D(bh * Basis(Vector3.BACK, -clampf(sm[1] * .8 + maxf(-sx, 0.), 0., 1.2)), vs + bh * J[SCHOSSL])
	D[SODER] = Transform3D(bc.slerp(D[ARMR].basis.orthonormalized(), .42), sr); D[SODEL] = Transform3D(bc.slerp(D[ARML].basis.orthonormalized(), .42), sl)
	var dr := Transform3D(Basis(Vector3.UP, deg_to_rad(q[P.DR])), Vector3.ZERO); griff = dr * g; klinge = dr.basis * kd
	for i in D.size(): D[i] = dr * D[i]; skel.set_bone_pose_position(i, D[i].origin); skel.set_bone_pose_rotation(i, D[i].basis.get_rotation_quaternion())
	var e0 := -(bl * Vector3.RIGHT).cross(kd); e0 = e0.rotated(kd, deg_to_rad(q[P.KO])); var y := klinge; var zz := dr.basis * e0; schwert.transform = Transform3D(Basis(y.cross(zz), y, zz), griff)

# Wechselt Leib und Kopf, das Skelett bleibt
func gewand(leib: String, kopf: String) -> void:
	var n := leib + "+" + kopf; if n == name_: return
	name_ = n; daten = Modell.misch(leib, kopf); netz.mesh = Modell.netz(n, daten, true)
func setze(n: String, w: Variant) -> void: netz.set_instance_shader_parameter(n, w); schwert.set_instance_shader_parameter(n, w)

# Gang: phase 0..1, tempo in Metern je Sekunde, richtung im Raum der Figur
static func gang(q: PackedFloat32Array, phase: float, richtung: Vector3, schritt: float, hub: float, stand := .5) -> PackedFloat32Array:
	var r := q.duplicate(); var P := Posen
	for s in 2:
		var f := P.FRX if s == 0 else P.FLX; var t := fposmod(phase + .5 * s, 1.); var x: float; var y := 0.; var n := 0.
		if t < stand: x = .5 - t / stand; n = maxf(0., -x - .15) * 90.
		else: var u := (t - stand) / (1 - stand); x = -.5 + (u * u * (3 - 2 * u)); y = sin(u * PI) * hub; n = 40. * cos(u * PI * .5) ** 2 - 18. * sin(u * PI) * u
		r[f] += richtung.x * x * schritt; r[f + 2] += -richtung.z * x * schritt; r[f + 1] += y; r[f + 4] += n
	r[P.HY] += absf(sin(phase * TAU)) * hub * .3 - .03; r[P.HW] += sin(phase * TAU) * 13. * schritt; r[P.HR] += cos(phase * TAU) * 5. * schritt; r[P.HX] += cos(phase * TAU) * .025 * schritt; r[P.BW] -= sin(phase * TAU) * 22. * schritt; r[P.BR] -= cos(phase * TAU) * 6. * schritt; r[P.LZ] += sin(phase * TAU) * .16 * schritt; r[P.GH] += absf(cos(phase * TAU)) * .03; return r

signal weg
func zerlegt() -> void: visible = false; weg.emit()

# Nachschwingen: jeder Kanal der Haltung haengt an einer eigenen Feder. Rumpf, Kopf und freie Hand kommen spaeter an und schwingen ueber.
const TAKT := [20., 20., 20., 17., 15., 13., 14., 13., 12., 11., 11., 24., 24., 22., 26., 24., 30., 22., 12., 11., 12., 30., 34., 30., 26., 30., 30., 34., 30., 26., 30., 999.]
const DAEMPF := [.72, .62, .72, .6, .55, .5, .52, .5, .5, .5, .5, .74, .8, .66, .74, .66, .9, 1., .5, .45, .5, .95, 1., .95, .9, .9, .95, 1., .95, .9, .9, 1.]
var kreis := false; var fx := PackedFloat32Array(); var fv := PackedFloat32Array(); var zitter := 0.; var fussalt: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var laufV := Vector3.ZERO; var neig := Vector2.ZERO; var laufA := Vector3.ZERO

func folge(q: PackedFloat32Array, dt: float, hart: float, v: Vector3, geht: bool) -> void:
	var P := Posen
	if fx.size() != P.N: fx = q.duplicate(); fv.resize(P.N); fv.fill(0.)
	if dt <= 0.: return
	# In Beschleunigung und Kurven legt sich der Koerper hinein
	laufA = laufA.lerp((v - laufV) / dt, 1. - exp(-dt * 14.)); laufV = v; var a := (global_basis.orthonormalized().inverse() * laufA).limit_length(45.); neig = neig.lerp(Vector2(a.x, -a.z) * .55, 1. - exp(-dt * 12.))
	var z := q.duplicate(); z[P.HR] += neig.x; z[P.HN] += neig.y; z[P.KN] -= neig.y * .3
	if absf(z[P.DR] - fx[P.DR]) > 200.: fx[P.DR] = z[P.DR]
	if kreis: Bewegung.nahe(z, fx)
	var n := ceili(dt / .0085); var d := dt / n
	for i in P.N:
		if i == P.DR: fx[i] = z[i]; continue
		var w := minf(float(TAKT[i]) * hart, 95.); var c := 2. * float(DAEMPF[i]) * w; var ww := w * w; var x := fx[i]; var y := fv[i]; var s := z[i]
		for k in n: y += ((s - x) * ww - y * c) * d; x += y * d
		fx[i] = x; fv[i] = y
	var e := fx.duplicate()
	# Ein Fuss, der seinen Platz wechselt, hebt ab statt zu rutschen
	for s in 2:
		var f := P.FRX if s == 0 else P.FLX; var o := global_transform * Vector3(e[f], 0, -e[f + 2]); var t := (o - fussalt[s]).length() / dt; fussalt[s] = o
		if not geht: e[f + 1] = maxf(0., e[f + 1]) + clampf((t - 1.2) * .035, 0., .17)
		else: e[f + 1] = maxf(-.01, e[f + 1])
	stelle(e, dt)

# Ruck durch einen Treffer: dr in Weltrichtung
func ruckeln(r: Vector3, kraft: float) -> void:
	if fv.size() != Posen.N: return
	var l := global_basis.orthonormalized().inverse() * r; var P := Posen; fv[P.HN] += -l.z * 420. * kraft; fv[P.HR] += l.x * 420. * kraft; fv[P.BN] += -l.z * 640. * kraft; fv[P.BR] += l.x * 640. * kraft; fv[P.BW] += randf_range(-1, 1) * 520. * kraft; fv[P.KN] += -l.z * 900. * kraft; fv[P.KW] += randf_range(-1, 1) * 700. * kraft; fv[P.LX] += randf_range(-3, 1) * kraft; fv[P.LY] += 3.5 * kraft; fv[P.HY] -= 1.2 * kraft
func _zittern() -> void:
	zitter = maxf(0., zitter - 1. / 60.); skel.position = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * .055 * minf(zitter * 9., 1.); schwert.position += skel.position
