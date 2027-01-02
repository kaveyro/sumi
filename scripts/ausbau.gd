class_name Ausbau
# Was sich ueber viele Laeufe hinweg ansammelt: die Kasse des Ink Sellers, die Raenge der Klingen, Spielarten fuer Aermel und Daemon, lose Blaetter mit neuen Gaben und die Stufen im Studio.
# Gilt auf dem Weg und auf der langen Rolle. Tagesrolle, Wochenrolle, Proben und Uebungsraum bleiben ohne, dort soll fuer alle dasselbe gelten
const RANGPREIS := [40, 80, 130, 200]
# Je Klinge vier Raenge, sie gelten alle zusammen: [Name, Satz]
const RANG := {
	"katana": [["Answer Cut", "After a deflection, your next strike sends a blade of ink ahead."], ["Even Breath", "Every finisher puts one more stroke of ink on your brush."], ["Third Bow", "Every third chain you finish shakes the stance of everyone near."], ["No Wasted Motion", "Three clean deflections, and your next strike hits three times as hard."]],
	"nodachi": [["Heavy Air", "The last strike pushes everyone near off balance."], ["Wide Grave", "Whoever you slay makes your next strike half again as hard."], ["The Plough", "The last strike tears a row of thorns out of the ground ahead."], ["Mountain's Patience", "Wait a second, and your next strike crushes the stance of all it hits."]],
	"kodachi": [["Quick Feet", "After a finisher you strike a quarter faster for four seconds."], ["Needlework", "The last cut of your chain leaves the foe Bleeding."], ["Between Two Beats", "Every deflection gives your dash back."], ["Storm of Two", "Every twelfth hit sends a blade of ink to either side."]],
	"kusarigama": [["Undertow", "The last blow drags in everyone near, not only those it hits."], ["Ringing Chain", "A deflection lashes the three nearest foes."], ["Dead Calm", "Foes caught by the last blow are Smudged."], ["Whirlpool", "After the last blow the weight circles you once more."]],
	"faecher": [["Tailwind", "Every shot you send home puts half a stroke of ink on your brush."], ["Updraft", "The last stroke sends a small blade of ink to either side."], ["Light Step", "After a deflection you strike a quarter faster for three seconds."], ["Typhoon", "Every third chain ends in a gust that throws foes over."]],
	"pinsel": [["Wet Edge", "The last stroke leaves the foe Bleeding."], ["Blot", "Whoever you slay leaves a deep pool behind."], ["Second Coat", "The last stroke sends a blade of ink ahead."], ["Signature", "The last stroke plants a seal, at most every six seconds."]]}
# Spielarten: [Name, Preis, Satz]. Immer nur eine auf einmal, die schlichte kostet nichts
const ART := {
	"nadel": {"": ["Plain", 0, "Three at a time. They stay in, and a cut sets them off."], "haken": ["Fish Hooks", 60, "Two at a time. When they burst, the foe is left Bleeding."], "streu": ["Open Fan", 90, "Five in a wide fan. They do not fly far."], "kupfer": ["Copper", 140, "One throw less. Bursting needles leap on to the two nearest foes."]},
	"stern": {"": ["Plain", 0, "Leaps from foe to foe and comes home."], "moewe": ["Long Wing", 60, "Does not leap. Flies far and straight through everyone, there and back."], "muehle": ["Millstone", 100, "Stays where it strikes and grinds for a second."], "paar": ["Twins", 140, "Two at once. Each leaps one time less."]},
	"bogen": {"": ["Plain", 0, "A full draw goes through everyone in a row."], "schnell": ["Quick String", 60, "Draws almost twice as fast. Two more arrows, softer hits."], "siegel": ["Paper Arrow", 100, "A full draw seals the first foe it strikes."], "regen": ["Long Rain", 150, "A full draw stops at the first foe, and arrows rain down around them."]},
	"daemon": {"": ["Plain", 0, "It is angry, and it has twelve seconds."], "hunger": ["The Hungry One", 80, "Wakes for eight seconds. Every foe it slays feeds it two more."], "stachel": ["Thornback", 120, "Two seconds less, but every strike tears up thorns."], "wort": ["The Last Word", 160, "Leaves with a burst all by itself, and any burst closes a wound."]}}
const DAEMON := {"name": "The Ink Demon", "zeile": "What comes out when the horned bar is full. Choose what it is like.", "netz": "hut_daemon", "rat": [["It Drinks", "Blood on the ground and every blow you land fill its bar."], ["It Takes the Wounds", "While it is awake, blows cost it time, not you health."], ["It Goes Loudly", "Call it again while it is awake and it bursts, harder the earlier."]]}
# Welche Gabe auf welchem Blatt steht. Die Blaetter selbst sind in Werk.WERKE
const PAKET := {"x_atem": "blatt1", "x_kerbe": "blatt1", "x_glut": "blatt1", "x_salz": "blatt1", "x_schale": "blatt1", "x_sog": "blatt2", "x_ring": "blatt2", "x_heft": "blatt2", "x_ader": "blatt2", "x_bitter": "blatt2", "x_gabel": "blatt3", "x_ernte": "blatt3", "x_mut": "blatt3", "x_kreisel": "blatt3", "x_faeden": "blatt3", "x_echo": "blatt4", "x_rest": "blatt4", "x_gold": "blatt4", "x_stich": "blatt4", "x_brief": "blatt4"}
# Die Kasse: [so viel muss darin sein, Name, Satz]
const KASSE := [[60, "A Stool by the Stand", "Everything the Ink Seller lays out costs a tenth less."], [160, "Shake the Cloth", "Once per stand you can have other wares laid out, for 15 mon."], [320, "The Wide Cloth", "There is always one more gift on the stand."], [560, "Under the Counter", "One gift on the stand counts double."], [900, "Something for the Road", "You set out with 30 mon."], [1400, "The Good Drawer", "The Ink Seller also sells a reforging for your blade."]]
# Studio: Stufe zwei und drei, [Preis, Satz]
const STUDIO := {
	"koto": [[80, "a painted screen behind it. The demon's bar starts a quarter full"], [150, "flowers and light beside it. The demon's bar starts half full"]], "lichter": [[70, "round lanterns on every post. Once per run, draw other cards"], [140, "strings across the whole garden. Twice per run, draw other cards"]],
	"teich": [[70, "stone lanterns around the water. You set out with 25 mon"], [140, "lotus, and a golden carp. You set out with 50 mon"]], "baum": [[100, "a rope for the spirit in the tree. Beating a master closes one more wound"], [200, "lanterns in the branches. You set out with one more health"]], "banner": [[60, "more colours for the court. Runs bring a tenth more pigment"], [120, "fire bowls beside them. Runs bring a fifth more pigment"]]}
static var rang := {}; static var arten := {}; static var gewaehlt := {}; static var kasse := 0; static var einlage := 0; static var stufen := {}; static var neu := 0      # eben erreichte Stufe der Kasse, gemeldet wird sie im Studio

static func lies(c: ConfigFile) -> void:
	rang = {}; arten = {}; gewaehlt = {}; kasse = 0; einlage = 0; stufen = {}; neu = 0; if c == null: return
	kasse = maxi(0, int(c.get_value("ausbau", "kasse", 0))); var R: Dictionary = c.get_value("ausbau", "rang", {}); for w: String in R: if RANG.has(w): rang[w] = clampi(int(R[w]), 0, 4)
	for k: String in c.get_value("ausbau", "arten", []): var T := k.split("/"); if T.size() == 2 and ART.has(T[0]) and (ART[T[0]] as Dictionary).has(T[1]): arten[k] = true
	var G: Dictionary = c.get_value("ausbau", "gewaehlt", {}); for a: String in G: if ART.has(a) and hat_art(a, str(G[a])): gewaehlt[a] = str(G[a])
	var S: Dictionary = c.get_value("ausbau", "stufen", {}); for k: String in S: if STUDIO.has(k): stufen[k] = clampi(int(S[k]), 0, 2)
static func schreib(c: ConfigFile) -> void: for x: Array in [["kasse", kasse], ["rang", rang], ["arten", arten.keys()], ["gewaehlt", gewaehlt], ["stufen", stufen]]: c.set_value("ausbau", x[0], x[1])

static func gilt(L: Lauf) -> bool: return L != null and L.modus in ["", "rolle", "werk"] and not L.sp.uebung
# ---- Raenge
static func r(w: String) -> int: return int(rang.get(w, 0))
static func rangpreis(w: String) -> int: return 0 if r(w) >= 4 else int(RANGPREIS[r(w)])
static func kaufe_rang(w: String) -> bool:
	if not RANG.has(w) or not Werk.darf(w) or r(w) >= 4 or Werk.pigment < rangpreis(w): return false
	Werk.pigment -= rangpreis(w); rang[w] = r(w) + 1; Werk.sichere(); return true
# ---- Spielarten
static func hat_art(a: String, k: String) -> bool: return k == "" or arten.has(a + "/" + k)
static func art(a: String) -> String: return str(gewaehlt.get(a, ""))
static func spielart(L: Lauf, a: String) -> String: return art(a) if gilt(L) else ""
static func kaufe_art(a: String, k: String) -> bool:
	var p := int(ART[a][k][1]); if hat_art(a, k) or not Werk.darf(a) or Werk.pigment < p: return false
	Werk.pigment -= p; arten[a + "/" + k] = true; gewaehlt[a] = k; Werk.sichere(); return true
static func waehle_art(a: String, k: String) -> bool:
	if not hat_art(a, k): return false
	gewaehlt[a] = k; Werk.sichere(); return true
# ---- Neue Gaben: erst auf dem Blatt, dann auf dem Weg
static func frei(L: Lauf, id: String) -> bool: return not PAKET.has(id) or (Werk.hat.has(PAKET[id]) and gilt(L))
# ---- Die Kasse
static func kassenstufe() -> int:
	var n := 0; for x: Array in KASSE: n += int(kasse >= int(x[0]))
	return n
static func laden(L: Lauf) -> int: return kassenstufe() if gilt(L) else 0
# Am Ende eines Laufs: nach einem Sieg alles, sonst die Haelfte
static func zahle_ein(L: Lauf) -> int:
	einlage = 0; if not gilt(L) or L.modus == "werk": return 0
	var vor := kassenstufe(); einlage = L.mon if L.sieg else L.mon / 2; kasse += einlage
	if kassenstufe() > vor: neu = kassenstufe()
	return einlage
# ---- Studio. 0 = nur der Ausbau selbst
static func stufe(k: String) -> int: return int(stufen.get(k, 0)) if Werk.studio.has(k) else 0
static func stufenpreis(k: String) -> int: return 0 if stufe(k) >= 2 else int(STUDIO[k][stufe(k)][0])
static func kaufe_stufe(k: String) -> bool:
	if not Werk.studio.has(k) or stufe(k) >= 2 or Werk.pigment < stufenpreis(k): return false
	Werk.pigment -= stufenpreis(k); stufen[k] = stufe(k) + 1; Werk.sichere(); return true
static func lohn() -> float: return 1. + .1 * stufe("banner")
# Was es mit auf den Weg gibt
static func beginn(L: Lauf) -> void:
	if not gilt(L) or L.modus == "werk": return
	var n := L.sp.ninja; L.mon += 25 * stufe("teich") + (30 if kassenstufe() >= 5 else 0); if stufe("baum") >= 2: n.maxLeben += 1; n.leben += 1
	L.folgen["glanz"] = stufe("lichter"); if stufe("koto") > 0: L.sp.blutkunst.wut = .25 * stufe("koto")
