class_name Strohmann extends Samurai
# Die Holzpuppe auf der Uebungsmatte: haelt alles aus, wehrt sich nicht und sagt, wie viel ein Hieb wert war
var ort_ := Vector3.ZERO; var letzter := 0.; var summe := 0.; var seit_ := 0.; var ruhe_ := 9.
func _gestalt() -> void:
	S_ = Posen.sam; ruhe = "ruhe"; wer = 20; helm = false; auf = true; rang = 0; punkte = 1; punkteMax = 1; lebenMax = 99999.; leben = lebenMax; titel = "STRAW MAN"; bau("samurai_puppe", "kopf_puppe", "wanderstab"); schwert.visible = false; setze("saat", saat); setze("da", 1.); setze("akzent", Vector3(.86, .66, .36)); setze("glut", Vector3(.5, .42, .3))
func _process(dt: float) -> void:
	t += dt; ruhe_ += dt; seit_ += dt; zustand = NAH; marke = false; warte = 99.; bann = 0.; hetze = 0.; haltung = lebenMax; leben = lebenMax; innen = 0.
	if siegel > 0: siegelT -= dt; if siegelT <= 0.: sp.sprengen(self)
	_zeichen(dt); global_position = ort_; rotation.y = yaw; folge(S_["ruhe"], dt, 1., Vector3.ZERO, false)
func deckt(_von: Vector3) -> bool: return false
func brich() -> void: haltung = lebenMax
func banne(_d: float) -> void: ruckeln(Vector3.RIGHT, .4)
func umgeworfen(d: Vector3, _kraft: float, _last: float, _schwer: bool) -> void: ruckeln(d, 1.2)
func abgeprallt(_d: Vector3, _kraft: float) -> void: pass
func stirb(_e: Basis, _h: float, d: Vector3, _w: float, _wart: float) -> void: ruckeln(d, 1.4)
func treffer(schaden: float, richtung: Vector3, hiebdir: Vector3, _ebene: Basis, hoehe: float, wucht: float) -> void:
	if ruhe_ > 2.2: summe = 0.; seit_ = 0.
	letzter = schaden; summe += schaden; ruhe_ = 0.; zitter = .14; ruckeln((hiebdir * .8 + richtung * .5).normalized(), .7 + .4 * wucht); var o := global_position + Vector3(0, hoehe, 0); sp.klang.spiel("holz" if sp.klang._s.has("holz") else "spalt", o, -7., 1.2); sp.funke(o, .5, Vector3(1., .86, .6))
# Schaden je Sekunde, sobald es mehr als ein Hieb war
func je_sekunde() -> float: return summe / seit_ if seit_ > .35 and ruhe_ < 2.2 else (summe / maxf(seit_ - ruhe_, .6))
