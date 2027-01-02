class_name Stimme
# Kurze Rufe im Kampf, auf Japanisch. Meister rufen, wenn sie kommen und wenn sie zuschlagen, und man hoert, wenn es wehtut. Ganze Saetze spricht scripts/mund.gd.
# Die Aufnahmen macht werkzeug/japanisch.py (klang/jp_*.wav, kuenstlich entworfene Stimmen). Der Ninja selbst bleibt stumm
const ARTEN := ["gate", "heron", "bell", "shade", "twin", "puppeteer", "archivist", "regent", "shogun", "painter", "mann", "raufer", "frau", "ertrunken", "moench"]; const WAS := ["a0", "a1", "a2", "w0", "w1", "r", "t"]
static var zuletzt := {}; static var gesagt := 0; static var alle := 0.
# [Stimme, Tonhoehe]
static func wer(g: Samurai) -> Array:
	var v := float(absi(hash(g.get_instance_id())) % 7) / 7.
	if g is Zwilling: return ["twin", 1.]
	if g is Puppenspieler: return ["puppeteer", 1.]
	if g is Shogun: return ["shogun", 1.]
	if g is Archivar: return ["archivist", 1.]
	if g is Regent: return ["regent", 1.]
	if g is Maler: return ["painter", 1.]
	if g is Schatten: return ["shade", 1.]
	if g is Faehrmann: return ["bell", .84]      # eigene Stimme: RUFE["ferry"] in werkzeug/japanisch.py, noch nicht aufgenommen
	if g is Glocke: return ["bell", 1.]
	if g is Waechter: return ["gate", 1.]
	if g is Hoefling: return ["raufer", 1.06 + .1 * v]
	if g is Puppe or g is Wolf or g is Aschehund or g is Entwurf or g is Strohmann: return []
	if g is Taenzerin: return ["frau", .97 + .07 * v]
	if g is Ertrunkener: return ["ertrunken", .94 + .1 * v]
	if g is Moench or g is Traeger: return ["moench", .95 + .1 * v]
	if g is Reiherin: return ["heron", 1.]
	return ["mann" if g.get_instance_id() % 2 == 0 else "raufer", .93 + .13 * v]
# was: a = Schlag, w = getroffen, r = Auftritt, t = Fall. Jeder holt zwischendurch Luft, und es ruft nie ein ganzer Haufen zugleich
static func laut(g: Samurai, was: String, wie := 1.) -> void:
	if int(Einst.w["stimmen"]) == 0 or not is_instance_valid(g) or g.sp == null or wie < 1. and randf() > wie: return
	var W := wer(g); if W.is_empty(): return
	var z := g.sp.uhr; var i := g.get_instance_id(); var wichtig := was in ["r", "t"]; if z < alle: zuletzt.clear(); alle = 0.
	if not wichtig and (z - float(zuletzt.get(i, -9.)) < (1.3 if g.boss else 2.) or z - alle < .35): return
	zuletzt[i] = z; alle = z; gesagt += 1; if zuletzt.size() > 40: zuletzt.clear()
	var n: String = {"a": "a%d" % (0 if randf() < .6 else randi_range(1, 2)), "w": "w%d" % int(randf() > .65)}.get(was, was)      # meist nur ein Schrei, ab und zu ein Wort
	g.sp.klang.spiel("jp_%s_%s" % [W[0], n], g.global_position + Vector3(0, 1.6, 0), {"a": -7., "w": -7., "r": -2., "t": -3.}.get(was, -7.) - (0. if g.boss else 4.), W[1])
