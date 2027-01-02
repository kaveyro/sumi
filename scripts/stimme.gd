class_name Stimme
# Stimmen ohne Worte. Meister rufen, wenn sie kommen, stossen Luft aus, wenn sie zuschlagen, und man hoert, wenn es wehtut. In Gespraechen werden Silben daraus.
# Die Toene rechnet werkzeug/stimme.py. Der Ninja selbst bleibt stumm
const ARTEN := ["tief", "glocke", "frau", "hauch", "alt", "maske", "mann", "kind"]; const WAS := ["a0", "a1", "w", "r", "t", "m0", "m1", "m2", "m3"]
# Wer im Gespraech wie klingt: [Stimme, Tonhoehe]
const LEUTE := {"inkstone": ["alt", 1.12], "seller": ["alt", 1.3], "heron": ["frau", .96], "gate": ["tief", 1.], "bell": ["glocke", 1.], "shade": ["hauch", 1.], "twin": ["hauch", 1.25], "puppeteer": ["maske", 1.2], "archivist": ["alt", .86], "regent": ["maske", .84], "shogun": ["tief", 1.14], "painter": ["alt", .96],
	"knife": ["mann", 1.2], "brush": ["frau", 1.08], "stamp": ["tief", 1.35], "cinnabar": ["frau", .82], "paper": ["hauch", 1.1], "needle": ["frau", 1.26], "wolf": ["tief", .92], "moench": ["tief", 1.08], "falter": ["maske", 1.45], "laeufer": ["mann", .94], "kind": ["kind", 1.], "ertrunken": ["glocke", 1.5], "ronin": ["mann", 1.05]}
static var zuletzt := {}; static var gesagt := 0; static var alle := 0.
static func wer(g: Samurai) -> Array:
	if g is Zwilling: return ["hauch", 1.25]
	if g is Puppenspieler: return ["maske", 1.2]
	if g is Shogun: return ["tief", 1.14]
	if g is Archivar: return ["alt", .86]
	if g is Regent: return ["maske", .84]
	if g is Maler: return ["alt", .96]
	if g is Schatten: return ["hauch", 1.]
	if g is Glocke: return ["glocke", 1.]
	if g is Waechter: return ["tief", 1.]
	if g is Hoefling: return ["maske", 1. + .25 * float(g.get_instance_id() % 5) / 5.]
	if g is Puppe or g is Wolf or g is Aschehund or g is Entwurf or g is Strohmann: return []
	if g is Taenzerin: return ["frau", 1.12]
	if g is Ertrunkener: return ["glocke", 1.4]
	if g is Moench or g is Traeger: return ["tief", 1.1]
	if g is Reiherin: return ["frau", .96]
	return ["mann", .9 + .35 * float(g.get_instance_id() % 7) / 7.]
# was: a = Schlag, sonst wie in WAS. Jeder holt zwischendurch Luft, und es ruft nie ein ganzer Haufen zugleich
static func laut(g: Samurai, was: String, wie := 1.) -> void:
	if int(Einst.w["stimmen"]) == 0 or not is_instance_valid(g) or g.sp == null or wie < 1. and randf() > wie: return
	var W := wer(g); if W.is_empty(): return
	var z := g.sp.uhr; var i := g.get_instance_id(); var wichtig := was in ["r", "t"]; if z < alle: zuletzt.clear(); alle = 0.
	if not wichtig and (z - float(zuletzt.get(i, -9.)) < (.9 if g.boss else 1.6) or z - alle < .22): return
	zuletzt[i] = z; alle = z; gesagt += 1; if zuletzt.size() > 40: zuletzt.clear()
	g.sp.klang.spiel("st_%s_%s" % [W[0], was if was != "a" else "a%d" % (randi() % 2)], g.global_position + Vector3(0, 1.6, 0), {"a": -9., "w": -8., "r": -4., "t": -5.}.get(was, -8.) - (0. if g.boss else 5.), W[1])
# Eine Silbe im Gespraech. hoch = am Ende einer Frage
static func silbe(sp: Spiel, k: String, b: int, hoch := 0., o := Vector3.ZERO, db := -12.) -> bool:
	if int(Einst.w["stimmen"]) == 0 or not LEUTE.has(k): return false
	var W: Array = LEUTE[k]; sp.klang.spiel("st_%s_m%d" % [W[0], b % 4], o, db, float(W[1]) * (.95 + .02 * (b % 6)) * (1. + hoch)); gesagt += 1; return true
static func satz(sp: Spiel, k: String, s: String, o: Vector3) -> void:
	for i in clampi(s.length() / 11, 1, 5): sp.nach(.02 + i * .17, func() -> void: silbe(sp, k, s.unicode_at(mini(i * 9, s.length() - 1)), .18 if s.ends_with("?") and i >= 3 else 0., o, -15.))
