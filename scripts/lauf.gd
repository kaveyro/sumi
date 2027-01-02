class_name Lauf extends Node3D
# Ein Lauf: vierzehn Raeume. Nach The Gatekeeper teilt sich der Weg: ins ertrunkene Dorf oder ueber den White Pass. Kampf -> Gabe waehlen -> Tor waehlen -> naechster Raum. Dazwischen Haendler, Schreine und Duelle.
# Andere Spielarten (modus): "tag" Tagesrolle mit festem Los, "bosse" alle Meister hintereinander, "rolle" ohne Ende, "werk" die Werkstatt zwischen den Laeufen.
enum {KAMPF, FERTIG, WAHL, TORE, WECHSEL, ENDE, TITEL, ORT, REDE}
const LAENGE := 14; const TOR1 := 8      # hier wartet The Gatekeeper, dahinter beginnt das zweite Gebiet
const MITTE := 5; const MITTE2 := 11      # The Heron und The Shade
const NETZ := {"mond": "garten", "rueckseite": "garten"}      # derselbe Hof in anderem Licht
const ERSATZ := {"gasse": "graeber", "steg": "garten", "schrein": "arena", "glocke": "burg", "werkstatt": "garten", "hang": "garten", "kloster": "arena", "eissee": "garten", "gipfel": "burg"}      # nur solange ein Modell fehlt
static func bau(n: String) -> String: var m: String = NETZ.get(n, n); return m if Modell.gibt(m) else ERSATZ[m]
static func laub(n: String) -> String: var m: String = RAEUME[n][0]; return m if Modell.gibt(m) else str(RAEUME[ERSATZ[n]][0])
const RAEUME := {"arena": ["laub", "Shrine of Arrows"], "hain": ["hain_laub", "Bamboo Grove"], "graeber": ["graeber_laub", "Silent Graves"], "garten": ["garten_laub", "Raked Garden"], "burg": ["burg_laub", "The Keep"], "mond": ["garten_laub", "Moonlit Garden"],
	"gasse": ["gasse_laub", "Flooded Lane"], "steg": ["steg_laub", "The Piers"], "schrein": ["schrein_laub", "Sunken Shrine"], "glocke": ["glocke_laub", "The Bell Hall"], "werkstatt": ["werkstatt_laub", "The Studio"], "rueckseite": ["garten_laub", "The Other Side"], "saal": ["saal_laub", "The Empty House"], "kulissen": ["kulissen_laub", "Behind the Screens"], "schnuerboden": ["schnuerboden_laub", "The Fly Loft"], "buehne": ["buehne_laub", "The Last Stage"], "regale": ["regale_laub", "The Stacks"], "lesesaal": ["lesesaal_laub", "The Reading Room"], "zettelkasten": ["zettelkasten_laub", "The Index"], "archiv": ["archiv_laub", "The Last Shelf"], "maskengang": ["maskengang_laub", "The Hall of Faces"], "innenhof": ["innenhof_laub", "The Inner Court"], "ankleide": ["ankleide_laub", "The Dressing Room"], "thronsaal": ["thronsaal_laub", "The Empty Throne"], "kai": ["kai_laub", "The Long Jetty"], "flotte": ["flotte_laub", "The Tied Fleet"], "wrack": ["wrack_laub", "The Wreck"], "faehre": ["faehre_laub", "The Crossing"],
	"hang": ["hang_laub", "The Long Drift"], "kloster": ["kloster_laub", "Mute Monastery"], "eissee": ["eissee_laub", "Mirror Lake"], "gipfel": ["gipfel_laub", "The Blank Summit"],
	"skizze": ["skizze_laub", "The First Sheet"], "linien": ["linien_laub", "Ruled Lines"], "zelt": ["zelt_laub", "The War Tent"], "pult": ["pult_laub", "The Desk"]}
const GEBIETE := [["The Courtyards", 1, 8, ["arena", "hain", "graeber", "garten"]], ["The Drowned Village", 9, 14, ["gasse", "steg", "schrein"]], ["The White Pass", 9, 14, ["hang", "kloster", "eissee"]], ["The Shadow Theatre", 9, 14, ["saal", "kulissen", "schnuerboden"]], ["The Unpainted", 15, 19, ["skizze", "linien"]], ["The Burning Library", 9, 14, ["regale", "lesesaal", "zettelkasten"]], ["The Court of Masks", 9, 14, ["maskengang", "innenhof", "ankleide"]], ["The Ink Sea", 9, 14, ["kai", "flotte", "wrack"]]]; const WEGGEBIET := [1, 2, 3, 5, 6, 7]
const WEGE := [DORF, SCHNEE, THEATER, BRAND, HOF, MEER]; const ENDEN := [GLOCKE, WEISS, SPIELER, ARCHIV, THRON, FAEHRE]; const MEISTERARTEN := [KRANICH, KOENIG, GLOCKE, WEISS, SPIELER, ARCHIV, THRON, FAEHRE]; const ENDMEISTER := ["glocke", "weiss", "spieler", "archivar", "regent", "faehrmann"]
# Art eines Raums = Nummer des Schriftzeichens am Tor
const KLINGE := 16; const WIND := 17; const LICHT := 18; const BLUT := 19; const HERZ := 20; const ONI := 21; const RAST := 22; const KOENIG := 23; const SIEGELART := 28; const KRANICH := 30
const HAENDLER := 32; const DUELL := 33; const FLUCH := 34; const GLOCKE := 35; const DORF := 36; const NADEL := 37; const MEISTER := 38; const PAAR := 39; const WERKSTATT := 40; const AUFBRUCH := 44; const SCHNEE := 48; const WEISS := 50; const FREMDER := 52; const RUECKSEITE := 53; const THEATER := 43; const SPIELER := 55; const BRAND := 64; const ARCHIV := 65; const HOF := 66; const THRON := 67; const MEER := 70; const FAEHRE := 71; const SHOGUN := 56; const UNGEMALT := 57; const MALER := 58; const TIEF := 19; const UMBAU := 900; const FUND := 901
const SCHULEN := [KLINGE, WIND, LICHT, BLUT, HERZ, NADEL]
const SCHILD := {KLINGE: ["BLADE", "reach, edge and steel"], WIND: ["WIND", "dash and shadow"], LICHT: ["SEAL", "ink and thunder"], BLUT: ["BLOOD", "wounds that pay"], HERZ: ["HEART", "patience and paper"], ONI: ["ONI", "a captain waits, two gifts"], RAST: ["REST", "heal and breathe"], KOENIG: ["THE KEEP", "the Gatekeeper waits"], KRANICH: ["THE HERON", "she waits on one leg"], SIEGELART: ["SEAL ART", ""],
	HAENDLER: ["INK SELLER", "spend your mon"], DUELL: ["DUEL", "one foe, a gift of double weight"], FLUCH: ["BLACK SHRINE", "power, at a price"], GLOCKE: ["THE BELL", "it tolls under water"], DORF: ["THE VILLAGE", "the road goes under"], SCHNEE: ["THE WHITE PASS", "the road goes up"], WEISS: ["THE SUMMIT", "nothing is painted here"], NADEL: ["THREAD", "knots and pins"], MEISTER: ["MASTER", ""], PAAR: ["PAIRED ART", ""], UMBAU: ["REFORGED", ""], FUND: ["BEHIND THE PAPER", ""], AUFBRUCH: ["THE ROAD", "begin a run"], FREMDER: ["SOMEONE", "waits, and not for a fight"], RUECKSEITE: ["THE OTHER SIDE", "behind the paper"], THEATER: ["THE THEATRE", "the road goes inside"], SPIELER: ["THE LAST STAGE", "someone holds the strings"], BRAND: ["THE LIBRARY", "the road goes through fire"], ARCHIV: ["THE LAST SHELF", "he keeps everything"], HOF: ["THE COURT", "the road goes behind a face"], THRON: ["THE THRONE", "nobody sits on it"], MEER: ["THE SEA", "the road runs out of land"], FAEHRE: ["THE CROSSING", "someone wants to be paid"], UNGEMALT: ["THE UNPAINTED", "the white past the last room"], WERKSTATT: ["THE STUDIO", "go home, this run is won"], SHOGUN: ["THE SHOGUN", "he has understood"], MALER: ["THE DESK", "someone is still painting"]}
const SPRUCH := {"arena": "They broke their bows here.", "hain": "Listen before you cut.", "graeber": "No one lies deep.", "garten": "Leave only red footprints.", "burg": "One gate left.", "mond": "Do not move first.", "gasse": "The river came in and stayed.", "steg": "No boat left in time.", "schrein": "They prayed until it reached their lips.", "glocke": "It has not stopped tolling.", "hang": "Watch the shadows, not the snow.", "kloster": "They swore not to speak. No one is left to break it.", "eissee": "The one below walks when you walk.", "gipfel": "Paper, all the way down.", "werkstatt": "The brush is still wet.", "rueckseite": "He tried his colours here.", "saal": "Every seat is taken. No one is breathing.", "kulissen": "Not every shadow here belongs to someone.", "schnuerboden": "Look up before you look ahead.", "buehne": "Somebody is holding all of this.", "regale": "Every shelf leans toward the fire.", "lesesaal": "Quiet, please. It is listening.", "zettelkasten": "You are filed under something.", "archiv": "What he cannot keep, he burns.", "maskengang": "Every face here is looking for someone.", "innenhof": "Bow, or be made to.", "ankleide": "The clothes are already moving.", "thronsaal": "It was never built for anyone.", "kai": "Count the planks. You will need them.", "flotte": "Nobody here ever cast off.", "wrack": "She sank on a dry day.", "faehre": "Everyone pays once.", "skizze": "It is only here because you are.", "linien": "He measured everything twice and drew it never.", "zelt": "One man down here read the picture to the end.", "pult": "There is a lamp. There is snow on the window."}
# Wenige Gegner, dafuer Duelle. Zahl = so viele auf einmal, negativ = einer von Rang
const HAUPTMANN := -1; const GENERAL := -2; const REIHER := -3; const SCHATTEN := -4; const TIEFE := -5; const LEERE := -6; const LAWINE := -7; const ZWEITE := -8; const FAEDEN := -9; const HERR := -10; const HAND := -11; const LESER := -12; const BUCH := -13; const KAMMER := -14; const REGENT := -15; const LOTSE := -16; const FERGE := -17
const WELLEN := [[1, 1], [1, 2], [2, 1], [1, 2], [REIHER], [2, 2], [2, 3], [GENERAL], [1, 2], [2, 2], [SCHATTEN], [2, 3], [3, 3], [TIEFE]]
# Wer kommt, in dieser Reihenfolge: . Schwert, S Speer, B Bogen, D Torschild, E Ertrunkener, M Moench
const TRUPP := ["..", "S.S", "B.S", "DB.", "", "SBD.", "DSB.S", "", "EE.", "EMES", "", "EMSEB", "DEMEB.", ""]
# Auf dem White Pass: L Schneelaeufer, W Wolf, A Lawinentraeger
# In der Library: Q Leser, G Aschehund
const TRUPP_Q := {9: "QGQ", 10: "GQGQ", 12: "QGGQG", 13: "GQGQQG"}
# Am Court of Masks: I Hoefling mit Maske, F leeres Gewand
const TRUPP_H := {9: "IFI", 10: "IFIF", 12: "IFIFI", 13: "IFIIFI"}
# An der Ink Sea: J Harpunier, N Taucher
const TRUPP_M := {9: "JNN", 10: "NJNJ", 12: "JNENJ", 13: "NJNJNJ"}
const TRUPP_P := {9: "PTP", 10: "PPTT", 12: "TPPTP", 13: "PTPTPP"}
const TRUPP_W := {9: "LWW", 10: "LLWW", 12: "WWALW", 13: "LALWWW"}
# Kennung: [Schule, Name, hoechste Stufe, Text]
const GABEN := {
	"bersten": [SIEGELART, "Bursting Seal", 3, "Your seal bursts sooner and harder, and tears at everyone close by.", 25],
	"bannen": [SIEGELART, "Binding Seal", 3, "Your seal holds a foe still before it bursts. Strike freely.", 31],
	"zehren": [SIEGELART, "Drinking Seal", 3, "Your seal drinks what it bursts: ink comes back, and the wound stays open.", 19],
	"faden": [SIEGELART, "Linked Seal", 3, "Your seal leaps on to the next foe. If there is none, it bursts twice.", 14],
	# Platzgaben: je Meister eine fuer Schlag, Parade, Dash und Siegel (Platz.WO)
	"wucht": [KLINGE, "Heavy Close", 3, "The last strike of your chain breaks any guard and leaves the foe Torn."],
	"konter": [KLINGE, "Answering Steel", 3, "Deflecting cuts everyone around you. The one you turned away is Torn."],
	"k_dash": [KLINGE, "Parting Cut", 3, "Your dash ends in a full turn of the blade. Foes it meets are Torn."],
	"k_siegel": [KLINGE, "Crossed Out", 3, "A bursting seal cuts a great cross through everyone near it."],
	"w_hieb": [WIND, "Long Stroke", 3, "Your strikes carry you to foes further away and leave them Smudged."],
	"w_parade": [WIND, "Behind You", 3, "Deflecting puts you behind your foe. Your next strikes hit harder."],
	"schatten": [WIND, "Left Behind", 3, "Your dash leaves a shadow that strikes a moment later and Smudges."],
	"w_siegel": [WIND, "Loose Wrist", 3, "Planting a seal gives your dash back. You run and strike faster for a while."],
	"l_hieb": [LICHT, "Initials", 3, "Every third strike on a foe leaves them Marked."],
	"l_parade": [LICHT, "Countersigned", 3, "Deflecting sets off every mark nearby and leaves a new one."],
	"l_dash": [LICHT, "Wet Signature", 3, "Everyone you dash past is Marked."],
	"l_siegel": [LICHT, "Carbon Copy", 3, "Your seal leaps to every Marked foe. Its burst marks those beside it."],
	"opfer": [BLUT, "Open Vein", 3, "Each open wound makes you hit harder. Two hits from death, strikes cause Bleeding."],
	"b_parade": [BLUT, "Clotting", 3, "Deflecting heals internal damage and leaves the foe Bleeding."],
	"b_dash": [BLUT, "Undercurrent", 3, "Foes you dash through are Bleeding. Over blood you dash further."],
	"b_siegel": [BLUT, "Paid in Red", 3, "Every 4th seal that bursts closes a wound. Each rank needs one less."],
	"h_hieb": [HERZ, "Layer by Layer", 3, "Every 20 strikes fold you a paper shield against one blow. Each rank needs fewer."],
	"geduld": [HERZ, "Steady Hand", 3, "You have half again as long to deflect. Those you turn away are Folded."],
	"h_dash": [HERZ, "Turned Page", 3, "You stay untouchable a little after every dash. Foes in your way are Folded."],
	"h_siegel": [HERZ, "Pressed Flat", 3, "A bursting seal holds its foe still and leaves everyone near it Folded."],
	"n_hieb": [NADEL, "Loose Threads", 3, "Every 5th strike ties the foe down: Pinned. Each rank needs one less."],
	"n_parade": [NADEL, "Quick Stitch", 3, "Every deflection pulls a cutting thread through the nearest foe. Each rank reaches one more."],
	"n_dash": [NADEL, "Dropped Pins", 3, "Your dash scatters caltrops. Whoever steps on them is Pinned."],
	"n_siegel": [NADEL, "Gathered Hem", 3, "A bursting seal drags everyone close together and Pins them."],
	"laenge": [KLINGE, "Long Edge", 3, "Your blade reaches 15% further."],
	"schaerfe": [KLINGE, "Whetstone", 3, "Your strikes deal 30% more damage."],
	"eile": [KLINGE, "Quick Hands", 3, "You strike 12% faster."],
	"sichel": [KLINGE, "Flying Crescent", 2, "Your third strike sends a crescent of ink flying ahead."],
	"schritt": [WIND, "Second Step", 1, "Dash twice before you need to catch your breath."],
	"windklinge": [WIND, "Cutting Wind", 2, "Dashing through foes cuts them."],
	"stille": [WIND, "Stillness", 1, "After a perfect dodge, your next strike deals triple damage."],
	"tinte": [LICHT, "Deep Inkwell", 2, "Carry one more stroke of ink."],
	"weite": [LICHT, "Long Fuse", 2, "Your seal dash reaches further and marks a wider path."],
	"ernte": [LICHT, "Harvest", 2, "Foes torn apart by a seal give ink back."],
	"donner": [LICHT, "Thunderclap", 2, "Bursting seals strike everyone nearby."],
	"durst": [BLUT, "Red Thirst", 2, "Every 5th kill closes a wound. At rank II, every 3rd."],
	"platzen": [BLUT, "Burst", 2, "Slain foes burst and wound those beside them."],
	"schal": [BLUT, "Soaked Scarf", 2, "With a chain of 6 or more, you deal 40% more damage."],
	"henker": [BLUT, "Executioner", 2, "Every fourth finisher closes a wound. At rank II, every third."],
	"t_tief": [BLUT, "Deep Dip", 2, "A blade soaked in blood stays wet for one more strike. Each rank adds another."],
	"t_dorn": [BLUT, "Red Reeds", 2, "Every pool you dash through sprouts thorns."],
	"t_flut": [BLUT, "High Tide", 2, "Pools grow a third larger and lose less when you dash through them."],
	"t_trank": [BLUT, "Second Drink", 1, "Every tenth pool your blade drinks closes a wound."],
	"z_mehr": [WIND, "Spare Steel", 2, "One more throw or arrow at your side."],
	"z_nadel": [KLINGE, "Loose Ends", 1, "Bursting needles also strike everyone close by."],
	"z_stern": [KLINGE, "Skipping Stone", 1, "Your star leaps three more times before it comes home."],
	"z_bogen": [KLINGE, "Split Shaft", 1, "A full draw looses three arrows instead of one."],
	"t_daemon": [BLUT, "Thin Skin", 2, "The ink demon wakes a quarter sooner and stays three seconds longer."],
	"glatt": [BLUT, "Slick Ground", 1, "Foes wading through blood move a third slower."],
	"herz": [HERZ, "Iron Heart", 3, "You can take one more hit before you fall, and one wound closes."],
	"atem": [HERZ, "Last Breath", 1, "Once per run, a killing blow leaves you standing."],
	"kuerbis": [HERZ, "Deep Gourd", 2, "Carry one more drink."],
	"fels": [HERZ, "Stone Stance", 2, "Blocking causes a third less internal damage."],
	"narbe": [HERZ, "Old Scars", 1, "Being hit no longer breaks your chain."],
	"doppel": [KLINGE, "Twin Cut", 2, "One strike in six cuts twice. At rank II, one in three."],
	"erster": [KLINGE, "First Blood", 2, "Your first strike on an unhurt foe deals 60% more damage."],
	"stoss": [WIND, "Running Cut", 2, "Striking out of a dash hits half again as hard."],
	"fluss": [WIND, "Slow Water", 2, "A perfect dodge holds the world still for longer and fills a stroke of ink."],
	"spur": [WIND, "Red Trail", 1, "On bloody ground you run a quarter faster."],
	"nachhall": [LICHT, "Echo", 2, "A burst seal bursts once more, a third as hard."],
	"tau": [LICHT, "Morning Ink", 1, "You enter every room with a full brush."],
	"spiegel": [LICHT, "Mirror Seal", 2, "One deflection in four plants a seal for free. At rank II, one in two."],
	"rausch": [BLUT, "Red Haze", 2, "After a finisher you strike 30% faster for five seconds."],
	"glueck": [HERZ, "Lucky Coin", 2, "Foes drop half again as many mon."],
	"zaeh": [HERZ, "Wax Coat", 1, "The first wound in every room is only ink."],
	"quelle": [HERZ, "Clear Spring", 1, "A drink also fills your brush."],
	"n_knoten": [NADEL, "Double Knot", 2, "Whoever you Pin stays Pinned a third longer."],
	"n_stramm": [NADEL, "Pulled Tight", 3, "Your blade deals 25% more to foes who are Pinned."],
	"n_saum": [NADEL, "Basting Stitch", 1, "A finisher leaves everyone close by Pinned."],
	# Neue Gaben auf losen Blaettern (Ausbau.PAKET), gewirkt wird in Schliff
	"x_atem": [WIND, "Second Wind", 1, "Slaying a foe gives your dash back."],
	"x_kerbe": [KLINGE, "Notch", 2, "Every hit on the same foe lands 4% harder than the last, up to six times."],
	"x_glut": [LICHT, "Afterglow", 2, "For four seconds after a seal bursts, your strikes deal 20% more damage."],
	"x_salz": [BLUT, "Salt", 2, "Your blade deals 20% more to foes who are Bleeding."],
	"x_schale": [HERZ, "Warm Bowl", 1, "Clear a room unhurt, and an old wound closes."],
	"x_sog": [WIND, "Wake", 2, "Your dash ends in a ring that shoves foes away and shakes their stance."],
	"x_ring": [KLINGE, "Curtain Call", 2, "A finisher ends in a full turn of the blade."],
	"x_heft": [NADEL, "Tight Weave", 2, "Whoever you deflect is Pinned for a moment."],
	"x_ader": [LICHT, "Blood Ink", 2, "Every 20th hit gives a stroke of ink. At rank II, every 12th."],
	"x_bitter": [HERZ, "Bitter Tea", 1, "While you drink and a moment longer, nothing can touch you."],
	"x_gabel": [WIND, "Forked Stroke", 2, "Every 8th hit leaps on to two more foes. At rank II, to three."],
	"x_ernte": [BLUT, "Red Harvest", 2, "Foes who die Bleeding leave a deep pool and feed the ink demon."],
	"x_mut": [HERZ, "Long Memory", 1, "Every room you clear unhurt adds 4% damage, up to ten times. One wound, and it is forgotten."],
	"x_kreisel": [KLINGE, "Whirl", 1, "Every fourth dash ends in a full turn of the blade."],
	"x_faeden": [NADEL, "Puppet Strings", 2, "A finisher drags everyone nearby towards you."],
	"x_echo": [KLINGE, "Echoing Steel", 1, "The last strike of your chain sends blades of ink in all four directions."],
	"x_rest": [HERZ, "Last Rites", 1, "Once per room, a deflection at one health closes a wound."],
	"x_gold": [HERZ, "Gilded", 2, "Every 10 mon you carry add 1% damage, up to 15%. At rank II, up to 30%."],
	"x_stich": [NADEL, "Thousand Stitches", 2, "Hits on a Pinned foe run on through a thread to the next one."],
	"x_brief": [LICHT, "Open Letter", 1, "Every fourth deflection plants a seal for free."],
	"p_stahl": [PAAR, "Signed Steel", 1, "The last strike of your chain plants a seal.", 28, [KLINGE, LICHT]],
	"p_sturm": [PAAR, "Crimson Gale", 1, "Dashing over blood sends a crescent ahead of you.", 17, [WIND, BLUT]],
	"p_donner": [PAAR, "Thunder Step", 1, "Your dash bursts where it began.", 14, [WIND, LICHT]],
	"p_takt": [PAAR, "Butcher's Rhythm", 1, "From a chain of ten, every strike sends a crescent.", 12, [KLINGE, BLUT]],
	"p_herz": [PAAR, "Paper Heart", 1, "When you are hit, everyone close by is sealed.", 20, [LICHT, HERZ]],
	"p_ruhe": [PAAR, "Unbroken", 1, "A deflection clears all your internal damage.", 24, [KLINGE, HERZ]],
	"p_blatt": [PAAR, "Clean Exit", 1, "Dashing out of a strike cuts everyone you leave behind.", 13, [KLINGE, WIND]],
	"p_keil": [PAAR, "Hammer and Nail", 1, "Your next strike on a foe you Pinned deals double damage.", 27, [KLINGE, NADEL]],
	"p_falter": [PAAR, "Paper Crane", 1, "A perfect dodge folds you a paper shield. It needs ten seconds to fold another.", 30, [WIND, HERZ]],
	"p_naht": [PAAR, "Running Stitch", 1, "Your dash pulls a thread through the nearest foe and leaves them Pinned.", 41, [WIND, NADEL]],
	"p_lack": [PAAR, "Sealing Wax", 1, "Seals leave everyone near Bleeding, and burst half again as hard on those who bleed.", 29, [LICHT, BLUT]],
	"p_stempel": [PAAR, "Pin and Stamp", 1, "Planting a seal leaves the foe Pinned, and it bursts half again as hard.", 43, [LICHT, NADEL]],
	"p_rache": [PAAR, "Scar Tissue", 1, "Finish a foe within six seconds of a wound, and it closes.", 26, [BLUT, HERZ]],
	"p_faden": [PAAR, "Red Thread", 1, "When a Bleeding foe dies, threads run from them through three others.", 15, [BLUT, NADEL]],
	"p_buch": [PAAR, "Bookbinding", 1, "Whoever strikes your guard is Pinned for a moment.", 31, [HERZ, NADEL]],
	"u_nass": [UMBAU, "Wet Ink", 1, "Your strokes stand twice as long, and more of them at once.", 10, "pinsel"],
	"u_enso": [UMBAU, "Enso", 1, "Your last stroke closes a circle around you.", 14, "pinsel"],
	"u_zug": [UMBAU, "Pull the Thread", 1, "Dash through a stroke of yours and it flies ahead of you.", 17, "pinsel"],
	"u_rot": [UMBAU, "Red Ink", 1, "Whoever touches your strokes starts Bleeding.", 15, "pinsel"],
	"u_punkt": [UMBAU, "Full Stop", 1, "A deflection bursts every stroke still standing.", 46, "pinsel"],
	# Nur hinter dem Papier zu finden, je geloestem Bildersatz eine (Raetsel)
	"g_still": [FUND, "Where Nothing Falls", 1, "The first blow that would wound you in every room, does not.", 30],
	"g_antwort": [FUND, "The Answer", 1, "Every third deflection tolls: everyone near loses their footing.", 35],
	"g_fuchs": [FUND, "The Other Half", 1, "A second fox repeats the last strike of your chain, twice.", 50],
	"g_lampe": [FUND, "One Lamp", 1, "A finisher throws a long shadow: everyone near freezes for a moment.", 43],
	"g_asche": [FUND, "The Last Warm Page", 1, "Fire no longer hurts you, and every finisher sets everyone near alight.", 65],
	"g_flut": [FUND, "High Tide", 1, "On every road, the first wound you take in each room brings a wave that throws everyone around you down.", 70],
	"g_larve": [FUND, "Somebody Else's Face", 1, "On every road, each fifth fallen foe leaves a mask behind, and masks hold half as long again.", 66],
	"g_rot": [FUND, "The Red", 1, "At one health you strike half again as hard, and a finisher closes a wound.", 19],
	# Umbauten der Waffe, ein Platz je Waffe steht als letzter Wert (Umbau)
	"u_scheide": [UMBAU, "Sheathed Edge", 1, "Hold back for a second, and your next strike cuts in a line across the field, twice as hard.", 16, "katana"],
	"u_spiegel": [UMBAU, "Mirror Polish", 1, "After a deflection, your next strike is the last of your chain.", 26, "katana"],
	"u_vier": [UMBAU, "Folded Twice", 1, "Your chain has a fourth strike and ends in two wide turns.", 3, "katana"],
	"u_stahl": [UMBAU, "Meeting Steel", 1, "Strike into a blow as it lands, and you deflect it.", 12, "katana"],
	"u_stoss": [UMBAU, "Long Point", 1, "Striking out of a dash becomes a long thrust through everyone ahead.", 27, "katana"],
	"u_wurf": [UMBAU, "Thrown Moon", 1, "Your last strike lets the blade fly. It circles out and comes back to your hand.", 41, "nodachi"],
	"u_beben": [UMBAU, "Falling Mountain", 1, "Your last strike shakes the ground and breaks the stance of everyone near.", 25, "nodachi"],
	"u_fels": [UMBAU, "Rooted", 1, "While you strike, blows cannot stop you. They only cost internal damage.", 31, "nodachi"],
	"u_muehle": [UMBAU, "Millstone", 1, "After your last strike the blade turns twice more around you.", 14, "nodachi"],
	"u_halb": [UMBAU, "Half the Length", 1, "A shorter blade: much faster, a little less reach and weight.", 7, "nodachi"],
	"u_schere": [UMBAU, "Scissors", 1, "Your last strike opens any foe below half their life for a finisher.", 13, "kodachi"],
	"u_wellen": [UMBAU, "Paper Birds", 1, "Every cut sends a small blade of ink ahead.", 30, "kodachi"],
	"u_haspel": [UMBAU, "Unwound", 1, "Your chain runs to nine cuts, each one faster than the last.", 8, "kodachi"],
	"u_kreuz": [UMBAU, "Crossed Blades", 1, "Longer to deflect, and every deflection answers with two cuts.", 47, "kodachi"],
	"u_ruecken": [UMBAU, "Two Shadows", 1, "Cuts in the back deal double damage and give your dash back.", 43, "kodachi"],
	"u_boe": [UMBAU, "Gust", 1, "Your last strike throws a gust ahead that hurls foes against walls and trees.", 17, "faecher"],
	"u_kehr": [UMBAU, "Coming Home", 1, "The thrown fan strikes everyone again on its way back, harder.", 41, "faecher"],
	"u_spiegelf": [UMBAU, "Paper Mirror", 1, "Whatever you fan back splits in three.", 26, "faecher"],
	"u_tanz": [UMBAU, "Dancer", 1, "After a deflection or a returned shot, your next three strikes hit twice as hard.", 14, "faecher"],
	"u_blatt": [UMBAU, "Falling Leaf", 1, "Dashing leaves a fan behind you that spins and cuts.", 30, "faecher"],
	"u_leine": [UMBAU, "The Leash", 1, "Every strike drags foes to you, not only the last.", 49, "kusarigama"],
	"u_mond": [UMBAU, "The Moon", 1, "While you walk or guard, the weight circles you and strikes whoever comes near.", 14, "kusarigama"],
	"u_haken": [UMBAU, "Hook and Tear", 1, "Foes you drag in are Torn and cannot raise their guard.", 16, "kusarigama"],
	"u_anker": [UMBAU, "Dead Weight", 1, "Hits with the far end of the chain crush a foe's stance.", 25, "kusarigama"],
	"u_ernte": [UMBAU, "Short Harvest", 1, "Up close you cut with the sickle: a third faster, half again as hard.", 47, "kusarigama"],
	"m_klinge": [MEISTER, "A Thousand Cuts", 1, "Four more cuts follow the last strike of your chain, all by themselves.", 16],
	"m_wind": [MEISTER, "Nowhere", 1, "One more dash, and every dash leaves a cutting shadow.", 17],
	"m_siegel": [MEISTER, "The Last Character", 1, "Your seals burst half again as hard and leave one stroke in the brush.", 18],
	"m_blut": [MEISTER, "Red Sea", 1, "Everyone you slay bursts, and every fourth closes a wound.", 19],
	"f_glas": [FLUCH, "Edge of Glass", 1, "You deal 60% more damage. You fall two hits sooner."],
	"f_duerre": [FLUCH, "Dry Season", 1, "Every second finisher closes a wound. You can no longer drink."],
	"f_gier": [FLUCH, "Greedy Ink", 1, "Foes drop three times the mon. They also draw faster."],
	"f_blind": [FLUCH, "Narrow Eye", 1, "Deflections do double internal damage. Your window is a third shorter."],
	"f_schwur": [FLUCH, "Borrowed Brush", 1, "Two gifts at once. Every wound costs one more."],
	"schliff": [HAENDLER, "Fresh Edge", 4, "Your strikes deal 12% more damage.", 16],
	"leben": [HAENDLER, "Paper Charm", 2, "You can take one more hit before you fall, for the whole run.", 20]}
const FLUECHE := ["f_glas", "f_duerre", "f_gier", "f_blind", "f_schwur"]
var sp: Spiel; var phase := KAMPF; var stufe := 0; var art := 0; var gaben := {}; var route: Array[int] = []; var folge := ""; var wellen: Array[int] = []; var beutel: Array = []; var raum := "arena"; var warteT := 0.; var noch := 0; var tore: Array[Dictionary] = []; var sieg := false; var atemWeg := false; var neu_rekord := false; var zeit := 0.
var rekord := {"laeufe": 0, "siege": 0, "raum": 0, "tote": 0}; const DATEI := Werk.DATEI
var modus := ""; var mon := 0; var monGesamt := 0; var lohn := 0; var orte: Array[Dictionary] = []; var wurf := RandomNumberGenerator.new(); var blicke := 0; var vorab := false; var doppelt := false; var bossOhne := true; var getrunken := false; var nah: Dictionary = {}; var extra: Array[Node3D] = []; var tagName := ""

var heil := 0      # Raeume ohne Kratzer, fuer die Wunschtafeln
var gehalten := false; var wieder := {}      # gehalten: dieser Lauf liegt auf der Platte, wieder: dieser wird gleich fortgesetzt
var gerettet := false; var erlittenVor := 0      # wer einen Raum mit hoechstens einem Treffer raeumt, heilt eine Wunde
func _ready() -> void:
	if not sp.pruefung: gerettet = Sicherung.start()
	lies_ein()
func lies_ein() -> void:
	var c := ConfigFile.new(); for k: String in rekord: rekord[k] = 0
	if not sp.pruefung and c.load(DATEI) == OK: for k: String in rekord: rekord[k] = int(c.get_value("rekord", k, 0))
	Werk.lade(sp.pruefung); Werk.laune = int(sp.argumente.get("laune", str(Werk.laune))); _lies_angefangen(); Stimmen.lade(sp.pruefung); if sp.argumente.has("stimmen"): Stimmen.stumm = false
func _lies_angefangen() -> void:
	gehalten = false; if Werk.fest: return
	var c := ConfigFile.new(); if c.load(DATEI) != OK: return
	var A: Variant = c.get_value("werk", "angefangen", {}); if A is Dictionary: for k: Variant in A: if Fortgang.stimmt(k, A[k], sp): Werk.angefangen[k] = A[k]
# Eigene Wuerfel fuer Tore und Gaben, damit die Tagesrolle fuer alle gleich faellt
func mische(a: Array) -> void: for i in range(a.size() - 1, 0, -1): var j := wurf.randi_range(0, i); var x: Variant = a[i]; a[i] = a[j]; a[j] = x
func ziel() -> int: return {"bosse": 3, "duo": 1, "rolle": 999, "werk": 0, "ring": 999}.get(modus, TIEF if tief else LAENGE)
# Hinter dem letzten Raum geht es weiter, aber erst mit einem ganzen Gesicht
var tief := false; var kniet := Vector3.ZERO
func geht_tiefer() -> bool: return stufe == LAENGE and modus == "" and not sp.uebung and not tief and Stimmen.ganz()
var weg := 0      # welcher Weg hinter dem Tor: 0 das Dorf, 1 der Pass
func gebiet() -> int: return 4 if tief else WEGGEBIET[clampi(weg, 0, 5)] if stufe > TOR1 and modus in ["", "tag", "woche"] else 0
func ende() -> int: return ENDEN[weg]
func duell() -> String: return ["The Shade", "The Landslide", "The Understudy", "The Last Reader", "The Chamberlain", "The Helmsman"][weg]
# Wie weit der Lauf ist, fuer Leben und Tempo der Gegner. Nach dem ersten Gebiet waechst es nur noch halb so schnell
func st() -> float:
	if modus == "duo": return 4.
	if modus == "bosse": return 3. + stufe
	var x := stufe * .8 if modus == "rolle" else float(stufe); return minf(x - 1., 7.) + maxf(0., x - 8.) * .5
var auftrag: Auftrag; var geloest := 0; var begegnet: Array[String] = []; var folgen := {}; var eigenEnde := Callable(); var erschuettert := false; var ereignis: Ereignis; var geheim := -1; var geheimT := 0.; var geheimweg := Vector3.INF; var hinten := false
var regeln: Array = []; var gedenken: Erinnerung; var gedenkt := ""; var lehre: Schule; var ring: Uebung; var paar: Paar; var jagd: Jagd; var mitlauf: Mitlauf; var fremdweg := -1; var ausgang := ""
func neu() -> void:
	gefunden_in = []; gehalten = false; heil = 0; stufe = 0; weg = 0; tief = false; gaben = {}; sp.ninja.ruestung(sp.ninja.waffe); route.clear(); sieg = false; atemWeg = false; zeit = 0.; mon = 0; monGesamt = 0; lohn = 0; blicke = 0; vorab = false; doppelt = false; getrunken = false; redeStufe = -9; traf = 0; begegnet = []; folgen = {}; geloest = 0; eigenEnde = Callable(); _auftrag_weg(); _orte_weg()
	if modus == "tag": var d := Time.get_date_dict_from_system(); tagName = "%04d-%02d-%02d" % [d["year"], d["month"], d["day"]]; wurf.seed = hash("sumi" + tagName)
	elif modus == "woche": tagName = Woche.jetzt(); regeln = Woche.regeln(); wurf.seed = hash("sumi" + tagName)
	elif sp.pruefung and sp.argumente.has("saat"): wurf.seed = int(sp.argumente["saat"])
	else: wurf.randomize()
	if mitlauf != null: mitlauf.queue_free(); mitlauf = null
	beutel = ["hain", "graeber", "garten"]; mische(beutel); _ohne_harke(); var n := sp.ninja; Netsuke.neu(self); ring = null; paar = null; jagd = null; fremdweg = -1; ausgang = ""
	if not wieder.is_empty():
		var w := wieder; wieder = {}; if lehre != null: lehre.queue_free(); lehre = null
		if modus == "tag": mitlauf = Mitlauf.new(self); mitlauf.wieder(); add_child(mitlauf)
		Fortgang.hole(self, w); return
	if gedenken != null: gedenken.queue_free(); gedenken = null
	if modus == "ring": ring = Uebung.new(sp); ring.bereite(self); return
	if lehre != null: lehre.queue_free(); lehre = null
	if modus == "lehre": raum = "arena"; stufe = 1; art = 0; route.append(0); wellen.clear(); folge = ""; sp.raum(raum); phase = KAMPF; sp.anzeige.hinweis = 0.; lehre = Schule.new(); lehre.sp = sp; add_child(lehre); sp.nach(.9, lehre.los, lehre); return
	if modus == "erinnerung": raum = Erinnerung.ALLE[gedenkt][3]; stufe = 1; art = 0; route.append(0); wellen.clear(); folge = ""; phase = KAMPF; sp.raum(raum); sp.anzeige.hinweis = 0.; gedenken = Erinnerung.new(sp, gedenkt); add_child(gedenken); return
	if modus == "werk": stufe = -1; betrete(WERKSTATT, "werkstatt"); return
	if modus in ["tag", "woche"]: n.ruestung(Werk.WAFFEN.keys()[wurf.randi_range(0, Werk.WAFFEN.size() - 1)])
	if modus == "tag": mitlauf = Mitlauf.new(self); add_child(mitlauf)
	if modus == "duo": paar = Paar.new(sp); paar.bereite(self); return
	if modus == "bosse": gaben = {"bersten": 1, "schaerfe": 1, "herz": 1}; n.maxLeben += 1; n.leben += 1; betrete(KRANICH); return
	if sp.uebung and sp.uebungRaum == MITTE: stufe = MITTE - 1; route.assign([0, KLINGE, WIND, RAST]); gaben = {"bersten": 1, "schaerfe": 1, "herz": 1}; n.maxLeben += 1; n.leben += 1; betrete(KRANICH); return
	if sp.uebung:
		stufe = sp.uebungRaum - 1; route.assign([0, KLINGE, WIND, LICHT, KRANICH, BLUT, RAST]); gaben = {"bersten": 1, "schaerfe": 1, "laenge": 1, "donner": 1, "herz": 1, "kuerbis": 1}; n.maxLeben += 1; n.maxFlaschen += 1
		weg = sp.uebungWeg; if stufe >= TOR1: route.append_array([KOENIG, WEGE[weg], KLINGE, DUELL, LICHT, RAST]); gaben.merge({"schaerfe": 2, "eile": 1, "m_klinge": 1, "geduld": 1}, true)
		n.leben = n.maxLeben; n.flaschen = n.maxFlaschen; betrete(KOENIG if stufe < TOR1 else ende()); return
	if modus == "woche": Woche.beginn(self)
	Koennen.beginn(self); Ausbau.beginn(self); if zaehlt() and Werk.tee != "" and not sp.titelbild: _tee()
	betrete(0, sp.argumente.get("raum", "arena")); vorab = Werk.hat.has("anfang") and not sp.pruefung; if vorab: phase = FERTIG; warteT = 1.1
# Schriftzeichen einer Gabe in Listen
static func bild(id: String) -> int: return GABEN[id][4] if GABEN[id][0] in [UMBAU, FUND] else GABEN[id][0]
func hat(id: String) -> int: return gaben.get(id, 0)
func verflucht() -> bool: return FLUECHE.any(func(k: String) -> bool: return hat(k) > 0)
# Die ersten zwei Raeume sind zum Ankommen, danach zieht es an
func haerte() -> float: return st() * 1.05 + sp.welle * .55 + clampf((stufe - 1) * .3, 0., .9) + (1.3 if art in [ONI, DUELL] else 0.)

# Was am roten Schirm bestellt wurde, gilt fuer genau einen Lauf
func _tee() -> void:
	var n := sp.ninja; match Werk.tee:
		"eisen": n.maxLeben += 1; n.leben += 1
		"kupfer": mon += 60
		"russ": n.maxTinte += 1.; n.tinte = n.maxTinte
		"kuerbis": n.maxFlaschen += 1; n.flaschen += 1
	sp.anzeige.meldung(Werk.TEE[Werk.tee][0], "Still warm."); Werk.tee = ""; Werk.sichere()
func auf(k: String) -> bool: return Oeffnung.auf_weg(k, modus)
func _ohne_harke() -> void: if not auf("harke"): beutel.erase("garten")
func betrete(a: int, name := "") -> void:
	if a in WEGE: weg = WEGE.find(a)
	if a in [UNGEMALT, SHOGUN, MALER] and not tief:      # der Lauf ist hier schon gewonnen, was jetzt kommt, steht nirgends
		tief = true; beutel = (GEBIETE[4][3] as Array).duplicate(); if a == UNGEMALT and zaehlt(): Stimmen.kam_an(stufe)
	if name == "": Fortgang.halte(self, a)
	erlittenVor = sp.ninja.erlitten; hinten = a == RUECKSEITE; if not hinten: stufe += 1; route.append(a)
	art = a; _tore_weg(); _orte_weg(); _auftrag_weg(); eigenEnde = Callable(); ereignis = null; geheim = -1; geheimweg = Vector3.INF; erschuettert = false; jagd = null; noch = 2 if a in [ONI, KRANICH] or _schatten(a) else 1; doppelt = a == DUELL and stufe != MITTE2; bossOhne = true
	if name == "":
		match a:
			KOENIG: name = "burg"
			KRANICH: name = "mond"
			GLOCKE: name = "glocke"
			WEISS: name = "gipfel"
			SPIELER: name = "buehne"
			ARCHIV: name = "archiv"
			THRON: name = "thronsaal"
			FAEHRE: name = "faehre"
			SHOGUN: name = "zelt"
			MALER: name = "pult"
			RUECKSEITE: name = "rueckseite"
			_:
				if a in WEGE: beutel = []
				if beutel.is_empty(): beutel = (GEBIETE[gebiet()][3] as Array).duplicate() if modus != "rolle" else GEBIETE[0][3] + GEBIETE[1][3] + GEBIETE[2][3] + GEBIETE[3][3] + GEBIETE[5][3] + GEBIETE[6][3] + GEBIETE[7][3]; mische(beutel); _ohne_harke(); if beutel[0] == raum: beutel.push_back(beutel.pop_front())
				name = beutel.pop_front()
	fremdweg = Mischung.wer(self, a); raum = name; sp.raum(name); _spatzen(a); wellen.clear(); var n := sp.ninja; n.tinte = n.maxTinte if hat("tau") > 0 else 0. if Woche.schwur(self, "leer") and modus not in ["werk", "ring"] else minf(n.tinte + Netsuke.wert(self, "inkstone") + Koennen.w(self, "nass") / 3., n.maxTinte); Koennen.raum()
	n.wachs = hat("zaeh") > 0; sp.beiname.raum(a)
	if a == RAST: phase = FERTIG; warteT = 1.3; n.leben = mini(n.leben + 3, n.maxLeben); n.flaschen = n.maxFlaschen; sp.klang.ziel = 0.
	elif a in [HAENDLER, FLUCH, WERKSTATT, FREMDER, RUECKSEITE]: phase = ORT; sp.klang.ziel = 0.; sp.nach(.2, {HAENDLER: _laden, FLUCH: _schrein, WERKSTATT: _werkstatt, FREMDER: _fremder, RUECKSEITE: _rueckseite}[a])
	else:
		folge = ""; var i := clampi(stufe, 1, LAENGE) - 1
		match a:
			KRANICH: wellen = [REIHER]
			KOENIG: wellen = [GENERAL]
			GLOCKE: wellen = [TIEFE]
			WEISS: wellen = [LEERE]
			SPIELER: wellen = [FAEDEN]
			ARCHIV: wellen = [BUCH]
			THRON: wellen = [REGENT]
			FAEHRE: wellen = [FERGE]
			SHOGUN: wellen = [HERR]
			MALER: wellen = [HAND]; if not sp.uebung: eigenEnde = _letzte_wahl
			ONI: wellen = [HAUPTMANN, 2]; folge = str(TRUPP[i]).right(2) if not _fremd() else (["WW", "LL", "LW"] if _pass() else ["PP", "TP", "TT"] if _theater() else ["GG", "QG", "QQ"] if _brand() else ["IF", "II", "FI"] if _hof() else ["JN", "JJ", "NN"])[wurf.randi_range(0, 2)]
			DUELL: wellen = [LAWINE if _pass() else ZWEITE if _theater() else LESER if _brand() else KAMMER if _hof() else LOTSE if _meer() else SCHATTEN if stufe >= 6 or modus == "rolle" else HAUPTMANN]
			_:
				if modus == "rolle": i = _rollenstufe()
				if tief: wellen.assign([2, 2] if stufe <= LAENGE + 1 else [2, 3]); folge = "UUUUU"
				else: wellen.assign(WELLEN[i]); folge = TRUPP[i] if not _fremd() else str(TRUPP_Q.get(i + 1, "GQGQG")) if _brand() else str(TRUPP_H.get(i + 1, "IFIFI")) if _hof() else str(TRUPP_M.get(i + 1, "JNJNJ")) if _meer() else str(TRUPP_P.get(i + 1, "PTPPT")) if _theater() else str(TRUPP_W.get(i + 1, "LWLWLW")); if folge != "" and Woche.schwur(self, "menge") and modus != "werk": wellen[-1] += 1
		Mischung.richte(self); if hat("g_still") > 0: n.wachs = true
		phase = KAMPF; sp.pause = 1.3; if int(folgen.get("schirm", 0)) > 0: folgen["schirm"] -= 1; n.wachs = true
		if folgen.has("glocke") and a not in MEISTERARTEN + [SHOGUN, MALER]: erschuettert = true; folgen.erase("glocke")
		if Jagd.raum(self, a): pass
		elif modus in ["", "tag", "woche", "rolle"] and not sp.uebung and (not sp.pruefung or Auftrag.zwang != "" or sp.argumente.has("auftrag")): _beigaben(a)
	var ft: Vector3 = Spiel.FARBEN[name][3]; var z: String = SPRUCH[name]; if a in [RAST, HAENDLER, FLUCH, FREMDER]: z = {FREMDER: "No blades drawn. For once.", RAST: "Quiet. Drink, and choose.", HAENDLER: "Ink, steel and bad advice.", FLUCH: "Something here is still hungry."}[a]
	if mitlauf != null: mitlauf.raum()
	if fremdweg >= 0: z = Mischung.WIE[fremdweg][0]
	sp.anzeige.raum(stufe, RAEUME[name][1], z, Color(ft.x, ft.y, ft.z).linear_to_srgb())
func _pass() -> bool: return raum in GEBIETE[2][3]
func _brand() -> bool: return raum in GEBIETE[5][3]
func _hof() -> bool: return raum in GEBIETE[6][3]
func _meer() -> bool: return raum in GEBIETE[7][3]
func _fremd() -> bool: return _pass() or _theater() or _brand() or _hof() or _meer()
func _theater() -> bool: return raum in GEBIETE[3][3]
# In der endlosen Rolle: ein Kampf, der zur Tiefe passt, nie einer mit Meister
func _rollenstufe() -> int: var L := [0, 1, 2, 3, 5, 6, 8, 9, 11, 12]; return L[clampi(stufe / 2 + wurf.randi_range(-1, 1), 0, L.size() - 1)]

var benannt := false      # Schwur: der Erste dieser Welle traegt einen Namen
func naechste_welle() -> void:
	sp.welle += 1; benannt = Woche.schwur(self, "helme") and modus not in ["werk", "ring"]; var w: int = wellen.pop_front(); sp.naechsterRang = maxi(0, -w); sp.zuSpawnen = maxi(1, w); sp.spawnT = .3; sp.klang.spiel("welle"); sp.klang.ziel = clampf(.5 + st() * .07 + sp.welle * .08, 0, 1); if auftrag != null: auftrag.welle()
# Raumziel und Geheimnis: ab dem dritten Raum, nur wo gewoehnlich gekaempft wird
func _beigaben(a: int) -> void:
	if sp.argumente.has("auftrag"): Auftrag.zwang = sp.argumente["auftrag"]
	if stufe >= 3 and a in SCHULEN and not tief and auf("ziele") and (wurf.randf() < .42 or Auftrag.zwang != ""): auftrag = Auftrag.new(); auftrag.beginne(self, Auftrag.waehle(self))
	if stufe >= 2 and a in SCHULEN + WEGE + [UNGEMALT] and (wurf.randf() < (.9 if tief else .38) or Auftrag.zwang != ""): verstecke()
func _auftrag_weg() -> void: if auftrag != null: auftrag.queue_free(); auftrag = null
# Irgendetwas Zerbrechliches glitzert, dahinter steckt ein Bild oder ein Weg hinter das Papier
func verstecke() -> void:
	var K: Array[int] = []
	for weit: float in [9.2, 10.4, 11.6]:
		for i in sp.welt.dinge.size(): var o: Vector3 = sp.welt.zustand[i]["o"]; if sp.welt.dinge[i]["art"] in ["holz", "ton", "stein", "papier", "stab", "bambus", "kiefer"] and o.length() < weit and o.length() > 2.5 and o.z < 7.5: K.append(i)
		if not K.is_empty(): break
	geheim = K[wurf.randi_range(0, K.size() - 1)] if not K.is_empty() else -1; geheimT = 2.
func glitzert(dt: float) -> void:
	geheimT -= dt; if geheimT > 0.: return
	geheimT = 1.5; var o: Vector3 = sp.welt.zustand[geheim]["o"]; sp.funke(o + Vector3(randf_range(-.3, .3), minf(float(sp.welt.dinge[geheim]["h"]), 1.5) * randf_range(.5, 1.), randf_range(.1, .4)), 1.15, Spiel.GOLD * 1.3)
func gefunden(o: Vector3) -> void:
	geheim = -1; var F := Bildrolle.fehlt(gebiet()); sp.klang.spiel("ting", o, 0., .6); sp.klang.spiel("einzug", o, -6., 1.3); sp.druckwelle(o, 2.4, Spiel.GOLD, .7, true)
	if F.is_empty() or wurf.randf() < .4:
		geheimweg = o; sp.anzeige.meldung("A Tear in the Paper", "Something lies behind it. Finish this first."); if phase == TORE: _hintertor()
	else:
		var i: int = F[wurf.randi_range(0, F.size() - 1)]; Werk.bilder[Bildrolle.ALLE[i][0]] = true; Werk.sichere(); mon += 15; monGesamt += 15; sp.anzeige.bildfund(i); if Werk.bilder.size() >= 8: sp.tat("rollen")
func geheimtor() -> void: _tor(RUECKSEITE, 158.); _halte_tore()
func _hintertor() -> void: _tor(RUECKSEITE, rad_to_deg(atan2(geheimweg.x, -geheimweg.z))); geheimweg = Vector3.INF; _halte_tore()
# In Laeden, Schreinen und bei Begegnungen zaehlt der Stand vom Eingang, sonst fehlte beim Fortsetzen, wer dort steht
func _halte_tore() -> void: if art not in [HAENDLER, FLUCH, FREMDER, RUECKSEITE] and not hinten: Fortgang.halte(self, -1)
func _fremder() -> void: ereignis = Ereignis.new(self); ereignis.beginne(sp.argumente.get("wer", Ereignis.waehle(self)))
# Bei Begegnungen haengt das Schild unter dem Ninja, damit man sieht, wer oben spricht
func unten() -> bool: return art in [FREMDER, RUECKSEITE] and not orte.is_empty()
func _orte_leer() -> void:
	for x in orte: (x["z"] as Node).queue_free()
	orte.clear(); nah = {}
# Hinter einem geloesten Satz: seine Bilder, aufgehaengt, und davor die eine Gabe
func _geheimraum(g: int) -> void:
	sp.raetsel.offen = -1; _tore_auf(); var R: Array = Raetsel.ALLE[g]; var B := Raetsel.bilder(g); sp.anzeige.raum(stufe, R[2], "He hung these where only you would look.", Color(.95, .72, .3))
	for i in B.size():
		var w := deg_to_rad(lerpf(-44., 44., i / maxf(1., B.size() - 1.))); var o := Vector3(sin(w) * 5.6, 0, 2.7 - cos(w) * 4.2); var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(3.1, 1.75); m.mesh = q; var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.albedo_texture = Bildrolle.textur(B[i]); s.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = s; add_child(m); m.global_position = o + Vector3(0, 1.75, 0); m.rotation = Vector3(-.42, -w * .8, 0); extra.append(m)
		var r := MeshInstance3D.new(); var k := BoxMesh.new(); k.size = Vector3(3.3, 1.95, .05); r.mesh = k; var t := StandardMaterial3D.new(); t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; t.albedo_color = Color(.03, .03, .03); r.material_override = t; m.add_child(r); r.position = Vector3(0, 0, -.05)
	var id: String = R[1]; var G: Array = GABEN[id]; if hat(id) > 0: ort(Vector3(0, 0, 2.6), 32, "His Small Change", "90 mon. You already carry the rest.", "take", func() -> bool: mon += 90; monGesamt += 90; sp.klang.spiel("muenze", Vector3.ZERO, 0., .8); _orte_leer.call_deferred(); return false); return
	ort(Vector3(0, 0, 2.6), G[4], G[1], G[3], "take", func() -> bool: gib(id); sp.klang.spiel("ting", sp.ninja.global_position, 0., .6); sp.druckwelle(sp.ninja.global_position, 2.6, Spiel.GOLD, .8, true); sp.anzeige.meldung(G[1], G[3], true); _orte_leer.call_deferred(); return false, 0, {"ton": Spiel.GOLD * 1.2})
# Hinter dem Papier: eine Kiste, drei Dinge, eines davon darf mit
func _rueckseite() -> void:
	if sp.raetsel.offen >= 0: _geheimraum(sp.raetsel.offen); return
	_tore_auf(); sp.tat("rueckseite"); _ding("kiste", Vector3(0, 0, -1.2), 0.); _ding("rolle", Vector3(-2.5, 0, -1.6), .3); _ding("rolle", Vector3(2.5, 0, -1.6), -.3); var eins := func(f: Callable) -> bool: f.call(); _orte_leer.call_deferred(); return false
	var a: int = SCHULEN[wurf.randi_range(0, 4)]
	ort(Vector3(-2.3, 0, .6), a, "A Spare Stroke", "one gift, and it counts twice", "take", eins.bind(func() -> void: art = a; noch = 1; doppelt = true; _wahl()))
	ort(Vector3(0, 0, 1.2), 32, "His Small Change", "70 mon, still warm", "take", eins.bind(func() -> void: mon += 70; monGesamt += 70; sp.klang.spiel("muenze", Vector3.ZERO, 0., .8)))
	ort(Vector3(2.3, 0, .6), HERZ, "Unspilled Red", "you can take one more hit before you fall", "drink", eins.bind(func() -> void: gib("leben")))
# Einen Rang dazu, ohne Folgen fuer Tore und Karten
func hoch(k: String) -> void: if hat(k) > 0 and _nochmal(k): gib(k)
func verliere(k: String) -> void: gaben.erase(k); sp.ninja.ruestung(sp.ninja.waffe); sp.klang.spiel("laut_papier", sp.ninja.global_position, 0., .7)
# Der Wolf, dem man half, ist im letzten Kampf da
func _wolf() -> void:
	if not folgen.has("wolf") or art not in ENDEN or sp.gegner.is_empty() or not is_instance_valid(sp.gegner[0]): return
	var g := sp.gegner[0]; if not g.boss or not g.lebt() or g.punkte > 1 or g.leben > g.lebenMax * .6 or g.luft > 0. or g.zustand in [Samurai.OFFEN, Samurai.PRALL]: return
	folgen.erase("wolf"); var o := sp.halte(g.global_position + (g.global_position - sp.ninja.global_position).normalized() * 1.9, .5); var w := _figur("samurai_wolf", "kopf_wolf", "kralle", o, g.global_position); w.setze("akzent", Vector3(.5, .56, .66)); w.setze("glut", Vector3(1., .75, .2)); w.yaw = Ninja.winkel(g.global_position - o); w.stimme = "wolf"; w.sage("I said I would find you.")
	sp.blut.stoss(o + Vector3(0, 1, 0), Vector3.ZERO, 2.6, false, .5); sp.klang.spiel("sprung", o, 0., .7); sp.klang.spiel("schnitt1", o, 0.); for i in 3: Hieb.neu(sp, w, Basis(Vector3.UP, w.yaw) * Basis(Vector3.BACK, -.7 + .5 * i), 1.1, -70, 70, 2.6, .5, .3)
	g.leben = maxf(1., g.leben - g.lebenMax * .2); g.brich(); sp.lahm = .7; sp.lahmF = .25; sp.ruettel = .8; sp.nach(3.4, _geht.bind(w), w)
func raum_fertig() -> void:
	if eigenEnde.is_valid(): var c := eigenEnde; eigenEnde = Callable(); sp.klang.ziel = .2; c.call(); return
	if auftrag != null: auftrag.schluss()
	sp.schliff.raum_fertig()
	Mischung.geschafft(self)
	phase = FERTIG; warteT = 2.; sp.klang.ziel = .2; sp.tat("erste"); nachher = gegner_im_duell(); var nr := Netsuke.wachse(self)
	if nr > 0: sp.anzeige.meldung("%s %s" % [Netsuke.WERT[Netsuke.haengt][0], roem(nr)], Netsuke.text(Netsuke.haengt, nr)); sp.klang.spiel("gong", sp.ninja.global_position, -8., 1.5)
	if zaehlt(): Stimmen.schlug(nachher)
	if art in MEISTERARTEN + [SHOGUN]: _meister_besiegt()
	if modus == "rolle" and stufe >= 20: sp.tat("weit")
	if sp.ninja.erlitten == erlittenVor and sp.getoetet_n > 0: Waffenprobe.zaehl(sp, "rein")
	if Woche.hat(self, "menge"): sp.ninja.leben = mini(sp.ninja.leben + 2, sp.ninja.maxLeben)
	heil += int(sp.ninja.erlitten == erlittenVor)
	if stufe < ziel() or geht_tiefer(): var n := sp.ninja; n.leben = mini(n.leben + (0 if Woche.schwur(self, "rastlos") else 3 + Koennen.w(self, "rast") if art == KOENIG else Koennen.w(self, "rast") + int(n.erlitten <= erlittenVor + 1 or n.leben == 1) if art == KRANICH else int(n.erlitten <= erlittenVor + 1 or n.leben == 1)), n.maxLeben); if hat("f_duerre") == 0: n.flaschen = n.maxFlaschen if art == KOENIG else mini(n.flaschen + (1 if stufe % 3 != 1 or art in MEISTERARTEN + [ONI, DUELL] else 0), n.maxFlaschen)
func _meister_besiegt() -> void:
	sp.tat({KRANICH: "reiher", KOENIG: "tor", GLOCKE: "glocke", WEISS: "weiss", SPIELER: "spieler", ARCHIV: "archivar", THRON: "regent", FAEHRE: "faehrmann", SHOGUN: "shogun", MALER: "maler"}[art]); if Werk.taten.has("glocke") and Werk.taten.has("weiss"): sp.tat("beide")
	if Werk.taten.has("beide") and Werk.taten.has("spieler"): sp.tat("dreiwege")
	if Werk.taten.has("dreiwege") and Werk.taten.has("archivar"): sp.tat("vierwege")
	if Werk.taten.has("vierwege") and Werk.taten.has("regent"): sp.tat("fuenfwege")
	if Werk.taten.has("fuenfwege") and Werk.taten.has("faehrmann"): sp.tat("sechswege")
	if not Werk.taten.has(sp.ninja.waffe): sp.tat(sp.ninja.waffe)
	if bossOhne: sp.tat("rein")
	if verflucht(): sp.tat("fluch")
	if Ausbau.gilt(self) and Ausbau.stufe("baum") > 0 and sp.ninja.leben > 0: sp.ninja.leben = mini(sp.ninja.leben + 1, sp.ninja.maxLeben)
	if art == KOENIG and not sp.uebung:
		if not getrunken: sp.tat("trocken")
		if Woche.zahl(self) >= 3: sp.tat("schwur")
		if Woche.zahl(self) >= 6: sp.tat("alle")

func siegelart() -> String:
	var S := siegelarten(); return S[siegelDran % S.size()] if not S.is_empty() else ""
# In der Reihenfolge, in der er sie bekam. Traegt er zwei, wechseln sie sich ab
func siegelarten() -> Array: return gaben.keys().filter(func(k: String) -> bool: return GABEN[k][0] == SIEGELART and int(gaben[k]) > 0)
var siegelDran := 0; var zweitwahl := false
func _zweites_siegel() -> bool: return art == LICHT and stufe >= 4 and siegelarten().size() == 1 and not folgen.has("zweitsiegel") and not vorab
# Zaehlt, wie viele Raenge aus einer Schule er traegt
func traegt(schule: int) -> int:
	var z := 0; for k: String in gaben: if GABEN[k][0] == schule or (schule == LICHT and GABEN[k][0] == SIEGELART): z += int(gaben[k])
	return z
func _offen(k: String) -> bool:
	var G: Array = GABEN[k]; if hat(k) >= int(G[2]): return false
	match int(G[0]):
		SIEGELART: return hat(k) > 0
		PAAR: return Werk.hat.has("paare") and (G[5] as Array).all(func(x: int) -> bool: return traegt(x) > 0)
		MEISTER, FLUCH, HAENDLER, UMBAU, FUND: return false
	if k in ["z_nadel", "z_stern", "z_bogen"]: return k == "z_" + Werk.zweit
	return Ausbau.frei(self, k) and (k != "kuerbis" or hat("f_duerre") == 0)
# Liegt auf dem Platz dieser Gabe schon eine andere?  Dann tauscht sie, der Rang bleibt
func ersetzt(k: String) -> String:
	if not Platz.WO.has(k) or hat(k) > 0: return ""
	return sp.platz.auf(Platz.WO[k])
# The Heron und The Shade: die letzte Wahl gilt der Waffe
func _schatten(a: int) -> bool: return a == DUELL and stufe == MITTE2 and modus in ["", "tag", "woche"]
func umbau_dran() -> bool: return noch == 1 and (art == KRANICH or _schatten(art)) and sp.umbau.anzahl() < 2
func ziehe(a: int) -> Array[String]:
	if umbau_dran(): var u: Array[String] = []; var U := sp.umbau.fuer(sp.ninja.waffe); mische(U); u.assign(U.slice(0, 2 if Woche.schwur(self, "blind") else 3)); return u
	var r: Array[String] = []; var pool: Array = GABEN.keys().filter(_offen); mische(pool); var gesehen := {}; var zahl := 2 if Woche.schwur(self, "blind") else 3
	if a == KOENIG and stufe == TOR1: pool = GABEN.keys().filter(func(k: String) -> bool: return GABEN[k][0] == MEISTER and hat(k) == 0); mische(pool); r.assign(pool.slice(0, zahl)); return r
	if a == FLUCH: pool = FLUECHE.filter(func(k: String) -> bool: return hat(k) == 0); mische(pool); r.assign(pool.slice(0, zahl)); return r
	for k: String in pool: if GABEN[k][0] == PAAR and wurf.randf() < .4: r.append(k); break      # eine Paar-Gabe draengt sich vor, sobald beide Schulen da sind
	var schule := HERZ if a == RAST else a; var tausch := pool.filter(func(k: String) -> bool: return ersetzt(k) != ""); pool = pool.filter(func(k: String) -> bool: return ersetzt(k) == "")
	if schule in SCHULEN:      # ein Meister reicht zuerst, was einen leeren Platz fuellt oder dort waechst, dazu etwas Begleitendes
		var eigen := func(k: String) -> bool: return GABEN[k][0] == schule or (schule == LICHT and GABEN[k][0] == SIEGELART)
		var P := pool.filter(func(k: String) -> bool: return eigen.call(k) and Platz.WO.has(k)); var R := pool.filter(func(k: String) -> bool: return eigen.call(k) and not Platz.WO.has(k)); tausch = tausch.filter(eigen)
		for k: String in P.slice(0, 2): if r.size() < zahl: r.append(k)
		if not tausch.is_empty() and r.size() < zahl and wurf.randf() < .4: r.append(tausch.pop_front())
		for k: String in R + P + tausch: if r.size() < zahl and not k in r: r.append(k)
	for k: String in pool:
		var g: int = GABEN[k][0]; if r.size() >= zahl: break
		if k in r or g == PAAR or schule in SCHULEN: continue
		if g == SIEGELART: g = LICHT      # die gewaehlte Siegelart waechst mit den Siegelgaben
		if not gesehen.has(g): r.append(k); gesehen[g] = true
	for k: String in pool: if r.size() < zahl and not k in r: r.append(k)
	return r
# Gabe ohne weitere Folgen eintragen, auch beim Haendler
func gib(id: String) -> void:
	var alt := ersetzt(id); if alt != "": gaben[id] = clampi(hat(alt), 1, int(GABEN[id][2])) - 1; gaben.erase(alt)
	gaben[id] = hat(id) + 1; var n := sp.ninja; if GABEN[id][0] == UMBAU: n.ruestung(n.waffe)
	sp.klang.spiel("ting", n.global_position, -2., .6); sp.klang.spiel("platsch", n.global_position, -6.)
	match id:
		"herz", "leben": n.maxLeben += 1; n.leben += 1
		"kuerbis": n.maxFlaschen += 1; n.flaschen += 1
		"tinte": n.maxTinte += 1.; n.tinte += 1.
		"f_glas": n.maxLeben = maxi(2, n.maxLeben - 2); n.leben = mini(n.leben, n.maxLeben)
		"f_duerre": n.maxFlaschen = 0; n.flaschen = 0
	sp.druckwelle(n.global_position, 1.8, Vector3(.9, .02, .05) if GABEN[id][0] == FLUCH else Spiel.JADE, .6, true)
func nimm(id: String) -> void:
	Statistik.nahm(self, id); gib(id); var nz := Netsuke.zaehlt_doppelt(self, LICHT if GABEN[id][0] == SIEGELART else int(GABEN[id][0])); if (doppelt or nz) and _nochmal(id): gib(id)
	sp.anzeige.meldung(str(GABEN[id][1]) + ("" if int(GABEN[id][2]) < 2 else " " + roem(hat(id))), ("{%s}  shows your gifts and the road" if sp.stick else "%s  shows your gifts and the road") % sp.anzeige._t("rolle", "")[0])
	if vorab: vorab = false; phase = KAMPF; sp.pause = 1.; return
	if id == "f_schwur": noch = 3; doppelt = false; art = 0
	noch -= 1; if noch > 0: _wahl()
	elif not tore.is_empty(): phase = TORE
	else: _tore_auf()
func _nochmal(id: String) -> bool: return hat(id) < int(GABEN[id][2])
func _wahl() -> void:
	var k := ziehe(art); if siegelart() == "" and not vorab and art != FLUCH: k.assign(["bersten", "bannen", "faden"]); siegelDran = 0      # nach dem ersten Raum: welches Siegel traegt er?
	zweitwahl = _zweites_siegel(); if zweitwahl: folgen["zweitsiegel"] = true; k.assign(Siegelpaar.ARTEN.filter(func(x: String) -> bool: return hat(x) == 0)); sp.anzeige.meldung("A second seal", "They take turns. The second one sets off what the first has left behind.")
	if k.is_empty(): _tore_auf(); return
	if GABEN[k[0]][0] == UMBAU: phase = WAHL; sp.anzeige.wahl.auf(k, "inkstone", Umbau.SPRUECHE[wurf.randi_range(0, Umbau.SPRUECHE.size() - 1)]); return
	var m := _meister(k); if m == "": phase = WAHL; sp.anzeige.wahl.auf(k); return
	var f := Stimmen.fakten(sp, true); var x := Stimmen.gespraech(m, "gabe", f) if not Stimmen.stumm and (stufe - redeStufe >= 2 or int(f["treffen_" + m]) == 0) else {}; if not x.is_empty() or not Stimmen.stumm: Stimmen.traf(m)
	if x.is_empty(): phase = WAHL; sp.anzeige.wahl.auf(k, m, Stimmen.satz(m, "gabe", f)); return
	redeStufe = stufe; phase = REDE; Stimmen.merke(x); sp.anzeige.rede.auf(x["wer"], x["zeilen"], func() -> void: phase = WAHL; sp.anzeige.wahl.auf(k, m))
# Welcher Meister reicht diese Karten? Nur wenn sie aus einer Schule kommen
func _meister(k: Array[String]) -> String:
	if art == FLUCH or GABEN[k[0]][0] == MEISTER: return ""
	if GABEN[k[0]][0] == SIEGELART and siegelart() == "": return "stamp"
	return {KLINGE: "knife", WIND: "brush", LICHT: "stamp", BLUT: "cinnabar", HERZ: "paper", RAST: "paper", NADEL: "needle"}.get(art, "")
# Zweiter Blick: einmal je Gebiet neu ziehen
func _strecke() -> int: return 2 if tief else 1 if gebiet() > 0 else 0
func darf_neu() -> bool: return ((Werk.hat.has("blick") and blicke <= _strecke()) or Netsuke.blicke > 0 or int(folgen.get("glanz", 0)) > 0) and siegelart() != "" and art != FLUCH and not zweitwahl
func neu_ziehen() -> void:
	if not darf_neu(): return
	if Werk.hat.has("blick") and blicke <= _strecke(): blicke = _strecke() + 1
	elif Netsuke.blicke > 0: Netsuke.blicke -= 1
	else: folgen["glanz"] = int(folgen["glanz"]) - 1
	var k := ziehe(art); sp.klang.spiel("wirbel", Vector3.ZERO, -8., 1.3); sp.anzeige.wahl.auf(k, sp.anzeige.wahl.meister)

# ---- Worte
var redeStufe := -9; var traf := 0; var nachher := ""
func zaehlt() -> bool: return modus == "" and not sp.uebung      # nur der richtige Weg treibt die Geschichte voran
func heim() -> bool: return zaehlt()
func gegner_im_duell() -> String: return ("schatten" if not _fremd() else "") if art == DUELL and stufe >= 6 and modus == "" else str({KRANICH: "reiher", KOENIG: "tor", GLOCKE: "glocke", WEISS: "weiss", SPIELER: "spieler", ARCHIV: "archivar", THRON: "regent", FAEHRE: "faehrmann", SHOGUN: "shogun", MALER: "maler"}.get(art, ""))
# Spricht jemand, oeffnet sich das Gespraech und es kommt true zurueck. Mitten im Kampf reden Duellgegner nur, solange sie Neues zu sagen haben oder jedes dritte Mal
func worte(wer: String, anlass: String, danach := Callable(), halt := false) -> bool:
	if Stimmen.stumm or not zaehlt(): return false
	var f := Stimmen.fakten(sp, true); var x := Stimmen.gespraech(wer, anlass, f); var z := PackedStringArray()
	if not x.is_empty(): z = x["zeilen"]; Stimmen.merke(x)
	elif randf() < .35: var s := Stimmen.satz(wer, anlass, f); if s != "": z = PackedStringArray([s])
	if z.is_empty(): return false
	sp.anzeige.rede.auf(wer, z, danach, halt); return true
# The Shade steht ab und zu am Rand des Hofs, wenn der Kampf vorbei ist
func _begegnung() -> void:
	if Stimmen.stumm or not zaehlt() or traf >= 2 or not stufe in [3, 4, 6, 9, 10] or art in [HAENDLER, FLUCH, RAST]: return
	var x := Stimmen.gespraech("shade", "begegnung", Stimmen.fakten(sp, true)); if Stimmen.tode == 0 or (x.is_empty() and wurf_s.randf() > .25) or wurf_s.randf() > .6: return
	for o: Vector3 in [Vector3(-7.4, 0, 1.2), Vector3(7.4, 0, 1.2), Vector3(-6.6, 0, 3.8), Vector3(6.6, 0, 3.8)]:
		if not frei(o, .9): continue
		traf += 1; var g := _wohnt("shade", o); sp.blut.stoss(o + Vector3(0, 1., 0), Vector3.ZERO, 2.4, false, .6); sp.klang.spiel("einzug", o, -6., .8)
		ort(o * .86, DUELL, "The Shade", "watching you", "listen", _shade.bind(g), 0, {"ton": Vector3(1.1, .35, .9)}); return
var wurf_s := RandomNumberGenerator.new()      # eigener Wuerfel, sonst verschoebe sich das Los der Tagesrolle
func _shade(g: Statist) -> bool:
	var f := Stimmen.fakten(sp, true); var x := Stimmen.gespraech("shade", "begegnung", f); var z: PackedStringArray = PackedStringArray([Stimmen.satz("shade", "begegnung", f)]) if x.is_empty() else x["zeilen"]; if not x.is_empty(): Stimmen.merke(x)
	Stimmen.traf("shade"); sp.anzeige.rede.auf("shade", z, _geht.bind(g)); return true
func _geht(g: Statist) -> void:
	if not is_instance_valid(g): return
	var o := g.global_position; sp.blut.stoss(o + Vector3(0, 1.1, 0), Vector3.ZERO, 3., false, .7); sp.klang.spiel("sprung", o, -2., .8); extra.erase(g); g.queue_free()

# ---- Tore
# Das dritte Tor fuehrt zu etwas Besonderem: Haendler und Rast sind in jedem Gebiet sicher, dazwischen Duell, Oni oder Schrein
func _besonders(n: int) -> int:
	if n in [4, 10]: return HAENDLER
	if n in [7, 13]: return RAST
	if wurf.randf() < .5 and n != MITTE2 and auf("fremde"): return FREMDER
	var a := [ONI, DUELL] if auf("duelle") else [ONI]; if Werk.hat.has("fluch") and not verflucht(): a.append(FLUCH)
	return a[wurf.randi_range(0, a.size() - 1)]
func _tore_auf() -> void:
	phase = TORE; var n := stufe + 1; var a: Array = SCHULEN.duplicate(); mische(a); var nt := Netsuke.tor(self, n); if nt > 0: a.erase(nt); a.push_front(nt)
	a = a.slice(0, 2); if nt > 0: mische(a)
	elif modus in ["", "tag", "woche"] and n in [4, 7, 10, 13] and wurf.randf() < .35 and auf("fremde"): a[wurf.randi_range(0, 1)] = FREMDER
	if modus == "bosse": a = [[KRANICH, KOENIG, GLOCKE][mini(stufe, 2)]]
	elif modus == "rolle":
		if n % 6 == 0: a = [MEISTERARTEN[(n / 6 - 1) % MEISTERARTEN.size()]]
		else: a.append([HAENDLER, RAST, ONI, DUELL, FLUCH if not verflucht() else ONI, FREMDER][wurf.randi_range(0, 5)])
	elif tief and n > LAENGE + 2: a = [HAENDLER, RAST] if n == LAENGE + 3 else [SHOGUN] if n == TIEF - 1 else [MALER]
	elif tief: pass
	elif n == LAENGE + 1: a = [UNGEMALT, WERKSTATT]
	elif n == LAENGE: a = [ende()]
	elif n == TOR1: a = [KOENIG]
	elif n == TOR1 + 1: a = WEGE.filter(func(x: int) -> bool: return x == DORF or auf("schnee" if x == SCHNEE else "theater" if x == THEATER else "brand" if x == BRAND else "meer" if x == MEER else "hof")); _drei(a); _wege_zu()
	elif n == MITTE: a = [KRANICH]
	elif n == MITTE2: a = [DUELL]
	elif folgen.has("faehre"): folgen.erase("faehre"); a = [HAENDLER, a[0], RAST]
	elif n >= 3: a.insert(1, _besonders(n))
	if Woche.schwur(self, "enge") and modus in ["", "tag", "woche", "rolle"] and a.size() > 1 and n not in [TOR1 + 1, LAENGE + 1]: a.remove_at(wurf.randi_range(0, a.size() - 1))
	for i in a.size(): _tor(a[i], [[0.], [-38.9, 38.9], [-38.9, 0., 38.9]][a.size() - 1][i])
	if geheimweg != Vector3.INF: _hintertor()
	sp.klang.spiel("gong", Vector3.ZERO, -9., 1.3); _halte_tore(); if not hinten and art != FREMDER: _begegnung()
	_fund()
# Drei Tore reichen. Die uebrigen Wege bleiben diesmal zu, zuerst die noch nicht zu Ende gegangen ist
func _drei(a: Array) -> void:
	if a.size() < 4: return
	var w := RandomNumberGenerator.new(); var P := a.duplicate(); if modus in ["tag", "woche"]: w.seed = hash(tagName + "wege")
	elif sp.pruefung: w.seed = hash(str(sp.argumente.get("saat", "")) + "wege")
	else: w.randomize(); P = P.filter(func(x: int) -> bool: return int(Stimmen.gewonnen.get(ENDMEISTER[WEGE.find(x)], 0)) > 0); P = P if not P.is_empty() else a.duplicate()
	if sp.argumente.has("weg"): P.erase(WEGE[int(sp.argumente["weg"])])
	while a.size() > 3:
		if P.is_empty(): P = a.duplicate(); if sp.argumente.has("weg"): P.erase(WEGE[int(sp.argumente["weg"])])
		var x: int = P[w.randi_range(0, P.size() - 1)]; P.erase(x); a.erase(x)
func _wege_zu() -> void:      # welcher Weg noch nicht gemalt ist, und was ihn oeffnet
	for k: String in ["schnee", "theater", "brand", "hof", "meer"]: if not auf(k): sp.anzeige.meldung(Oeffnung.ALLE[k][2], "Not painted yet, " + Oeffnung.wie(k) + ".", false)
func _ort(w0: float) -> Vector3:
	for i in 120:
		var w := deg_to_rad(w0 + (i / 2) * 3. * (1. if i % 2 == 0 else -1.)); var o := Vector3(sin(w), 0, -cos(w)) * 8.5; if frei(o, 1.25) and not tore.any(func(t: Dictionary) -> bool: return (t["o"] as Vector3).distance_to(o) < 4.): return o
	return Vector3(sin(deg_to_rad(w0)), 0, -cos(deg_to_rad(w0))) * 8.
func frei(o: Vector3, r: float) -> bool: return sp.halte(o, r).distance_to(o) < .02 or (o.length() > Spiel.RAND - 1.5 and sp.halte(o, r * .8).distance_to(o) < .02)
func _tor(a: int, w0: float) -> void:
	var o := _ort(w0); var k := Node3D.new(); add_child(k); k.global_position = o; k.rotation.y = atan2(-o.x, -o.z); var m := MeshInstance3D.new(); var tn := "tor_pinsel" if a == AUFBRUCH and Modell.gibt("tor_pinsel") else "tor"; m.mesh = Modell.netz(tn, Modell.lade(tn)); m.material_override = Koerper.material(); k.add_child(m)
	var z := MeshInstance3D.new(); z.mesh = sp.zeichenpool[0].mesh; z.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; k.add_child(z); z.visible = a != AUFBRUCH; z.set_instance_shader_parameter("nr", float(a)); tore.append({"o": o, "k": k, "m": m, "z": z, "art": a, "t": 0.})
	sp.blut.fleck(o, Vector2(2.6, 2.2), randi() % 4, randf() * TAU, .4, 0., false); sp.blut.stoss(o + Vector3(0, 1.4, 0), Vector3.ZERO, 3.2, false, .6)
func _tore_weg() -> void:
	for t in tore: (t["k"] as Node3D).queue_free()
	tore.clear()

func _process(dt: float) -> void:
	var e := dt / maxf(Engine.time_scale, .001); if phase == KAMPF: zeit += dt
	if modus == "woche": Woche.takt(self)
	match phase:
		FERTIG:
			warteT -= e
			if warteT <= 0. and not sp.anzeige.manga.holt():
				var wer: String = {"reiher": "heron", "tor": "gate", "glocke": "bell", "weiss": "twin", "spieler": "puppeteer", "archivar": "archivist", "regent": "regent", "faehrmann": "ferry", "schatten": "shade", "shogun": "shogun"}.get(nachher, ""); nachher = ""; if wer != "" and worte(wer, "nach", func() -> void: phase = FERTIG): phase = REDE; return
				if geht_tiefer(): _wahl()
				elif stufe >= ziel() or (sp.uebung and stufe >= sp.uebungRaum): _siegen()
				else: _wahl()
		KAMPF: _wolf()
		TORE, ORT:
			for t in tore:
				if sp.ninja.global_position.distance_to(t["o"]) < 1.15 and t["t"] > .5: _durch(t); break
	var kb := sp.kam.global_basis
	for t in tore:
		t["t"] += e; var u: float = clampf(t["t"] / .7, 0, 1); (t["m"] as MeshInstance3D).set_instance_shader_parameter("da", u); var z: MeshInstance3D = t["z"]; var nah := 1. - smoothstep(1.5, 4., sp.ninja.global_position.distance_to(t["o"])); var s := (1.25 + .3 * nah) * (1. + .9 * exp(-float(t["t"]) * 9.))
		z.global_transform = Transform3D(kb.scaled_local(Vector3(s, s, s)), (t["o"] as Vector3) + Vector3(0, 1.25 + .05 * sin(sp.zeit * 2.), 0)); z.set_instance_shader_parameter("weg", 1. - u)
	_orte_lauf(e)
func _durch(t: Dictionary) -> void:
	phase = WECHSEL; sp.klang.spiel("sprung", t["o"], -3., .7); var a: int = t["art"]; sp.anzeige.wische(_hinein.bind(a))
func _hinein(a: int) -> void:
	if a == AUFBRUCH: sp.uebung = false; modus = ""; sp.neu()
	elif a == WERKSTATT: _siegen()
	else: betrete(a)

# ---- Orte: Stellen, an denen man etwas nehmen, kaufen oder aufschlagen kann. Taste wie beim Siegel
# tu gibt true zurueck, wenn die Stelle danach verschwindet. preis in Mon, bei pigment in Pigment
func ort(o: Vector3, nr: int, titel: String, zeile: String, taste: String, tu: Callable, preis := 0, mehr := {}) -> void:
	if modus == "werk" and Atelier.zu(o): return
	var sperre_: String = mehr.get("sperre", ""); if sperre_ != "" and not Oeffnung.ist(sperre_): zeile = Oeffnung.wie(sperre_); taste = "not yet"; tu = _noch_nicht; mehr["ton"] = Vector3.ONE * .45
	o = sp.halte(o, .7); o.y = 0.; var z := MeshInstance3D.new(); z.mesh = sp.zeichenpool[0].mesh; z.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(z); z.set_instance_shader_parameter("nr", float(nr)); z.set_instance_shader_parameter("weg", 1.)
	z.visible = modus != "werk"      # im Studio zeichnet die Anzeige kleine Siegel
	if mehr.has("ton"): z.set_instance_shader_parameter("innen", mehr["ton"])
	orte.append({"o": o, "z": z, "titel": titel, "zeile": zeile, "taste": taste, "tu": tu, "preis": preis, "schild": mehr.get("preis", preis), "nr": nr, "ton": mehr.get("ton", Vector3.ONE), "t": 0., "nah": 0., "pigment": mehr.get("pigment", false)}); if not mehr.has("still"): sp.blut.fleck(o, Vector2(1.9, 1.7), randi() % 4, randf() * TAU, .4, 0., false)
func _noch_nicht() -> bool: sp.klang.spiel("leer", Vector3.ZERO, -4.); return false
func _orte_weg() -> void:
	for x in orte: (x["z"] as Node).queue_free()
	for x in extra: if is_instance_valid(x): x.queue_free()
	orte.clear(); extra.clear(); nah = {}
func _orte_lauf(e: float) -> void:
	nah = {}; if orte.is_empty(): return
	var best := 1.7; var N_ := sp.ninja.global_position; var kb := sp.kam.global_basis
	if phase in [TORE, ORT]: for x in orte: var l := N_.distance_to(x["o"]); if l < best: best = l; nah = x
	for x in orte:
		x["t"] += e; x["nah"] = move_toward(x["nah"], 1. if is_same(x, nah) else 0., e * 7.); var u := clampf(float(x["t"]) / .5, 0., 1.); var s := (.85 + .3 * float(x["nah"])) * (1. + .8 * exp(-float(x["t"]) * 9.)); var z: MeshInstance3D = x["z"]; z.global_transform = Transform3D(kb.scaled_local(Vector3(s, s, s)), (x["o"] as Vector3) + Vector3(0, 1.05 + .05 * sin(sp.zeit * 2. + (x["o"] as Vector3).x), 0)); z.set_instance_shader_parameter("weg", 1. - u)
# Taste an der naechsten Stelle: true = verbraucht, dann schlaegt kein Siegel
func benutze() -> bool:
	if nah.is_empty(): return false
	var x := nah; var preis: int = x["preis"]
	if (Werk.pigment if x["pigment"] else mon) < preis: sp.klang.spiel("leer", x["o"], -6.); x["fehlt"] = 1.; return true
	if not x["pigment"]: mon -= preis
	if preis > 0: sp.klang.spiel("muenze", x["o"], 0., .9)
	if (x["tu"] as Callable).call() and orte.has(x): (x["z"] as Node).queue_free(); orte.erase(x); nah = {}; sp.blut.stoss((x["o"] as Vector3) + Vector3(0, 1., 0), Vector3.ZERO, 1.8, false, .4)
	return true
# Spatzen in den offenen Raeumen. Sie fliegen auf, wenn es losgeht
func _spatzen(a: int) -> void:
	if raum not in ["arena", "hain", "graeber", "garten", "steg", "hang", "kloster", "rueckseite"] or a in [KRANICH, KOENIG]: return
	var P: Array[Vector3] = []; for s in wurf_s.randi_range(1, 2):
		var w := wurf_s.randf() * TAU; var o := Vector3(sin(w), 0, cos(w)) * wurf_s.randf_range(4., 7.5); for i in wurf_s.randi_range(2, 4): var q := o + Vector3(wurf_s.randf_range(-1., 1.), 0, wurf_s.randf_range(-1., 1.)); if frei(q, .3): P.append(q)
	if not P.is_empty(): voegel = Voegel.new(sp, P, false); add_child(voegel); extra.append(voegel)
var voegel: Voegel
func _figur(leib: String, kopf: String, waffe: String, o: Vector3, blick := Vector3.INF) -> Statist:
	var f := Statist.new(); f.sp = sp; add_child(f); f.richte(leib, kopf, waffe); f.global_position = o; f.schaut = blick; extra.append(f); return f
func _ding(n: String, o: Vector3, yaw: float) -> void:
	if not Modell.gibt(n): return
	var m := MeshInstance3D.new(); m.mesh = Modell.netz(n, Modell.lade(n)); m.material_override = Koerper.material(); add_child(m); m.global_position = o; m.rotation.y = yaw; extra.append(m)

# ---- Der Haendler: The Ink Seller
const SPRUECHE := ["Mon first. Then we are friends.", "I sold a brush to the painter once. He never paid.", "Everything here was found. Mostly.", "You have no face. That is good for business.", "The Gatekeeper buys nothing. Suspicious man.", "Red ink? No. Nobody sells the red.", "Come back alive. I give no credit to the dead.", "Below the village it still tolls. Do not answer it."]
func _laden() -> void:
	_tore_auf(); var P := Vector3(-6.2, 0, -.4)
	for o: Vector3 in [P, Vector3(6.2, 0, -.4), Vector3(-5.6, 0, 2.6), Vector3(5.6, 0, 2.6), Vector3(0, 0, -4.2)]: if frei(o, 1.5): P = o; break
	var hin := (Vector3(0, 0, .8) - P).normalized(); _ding("stand", P - hin * .7, atan2(hin.x, hin.z) + PI); var f := _figur("samurai_haendler", "kopf_haendler", "", P + hin * .35); f.stimme = "seller"; f.sage(SPRUECHE.pick_random())
	_auslage(P, hin, f, false)
# Was auf dem Tuch liegt. Die Kasse im Studio (Ausbau.KASSE) macht es mehr und billiger
func _auslage(P: Vector3, hin: Vector3, f: Statist, zweites: bool) -> void:
	var ks := Ausbau.laden(self); var waren: Array[Dictionary] = []; var pool: Array = GABEN.keys().filter(func(k: String) -> bool: return _offen(k) and GABEN[k][0] != SIEGELART); mische(pool); pool = pool.slice(0, (3 if Werk.hat.has("laden") else 2) + int(ks >= 3)); var zwei := ""
	if ks >= 4: for k: String in pool: if hat(k) + 2 <= int(GABEN[k][2]) and ersetzt(k) == "": zwei = k; break
	for k: String in pool: waren.append({"id": k, "preis": roundi((42 + 14 * hat(k) + (18 if GABEN[k][0] == PAAR else 0)) * (1.6 if k == zwei else 1.))})
	waren.append({"id": "schliff", "preis": 45 + 15 * hat("schliff")}); if Werk.hat.has("laden") and hat("leben") < 2: waren.append({"id": "leben", "preis": 65})
	if ks >= 6 and sp.umbau.anzahl() < 2: waren.append({"id": "umbau", "preis": 110})
	waren.append({"id": "", "preis": 22}); if ks >= 2 and not zweites: waren.append({"id": "tuch", "preis": 15})
	for w in waren: w["preis"] = Woche.preis(self, w["preis"]) if ks < 1 else roundi(Woche.preis(self, w["preis"]) * .9)
	var n_ := waren.size(); var weit := 3.1 if n_ < 7 else 3.5; var eng := minf(.62, 3.6 / (n_ - 1))
	for i in n_:
		var o := P + hin.rotated(Vector3.UP, (i - (n_ - 1) * .5) * eng) * weit; var id: String = waren[i]["id"]; var p: int = waren[i]["preis"]
		match id:
			"": ort(o, HERZ, "Rice and Water", "closes two wounds, fills your gourds", "buy", _speise.bind(f), p)
			"tuch": ort(o, HAENDLER, "Shake the Cloth", "everything off, and other wares on", "shake", _schuettle.bind(P, hin, f), p)
			"umbau": ort(o, UMBAU, "A Reforging", "the Inkstone taught him. Do not tell it how much he takes", "buy", _schmiede, p)
			_: var G: Array = GABEN[id]; ort(o, G[4] if G.size() > 4 else G[0], G[1], G[3] + ("  (two ranks at once)" if id == zwei else "" if ersetzt(id) == "" else "  (replaces %s)" % GABEN[ersetzt(id)][1]), "buy", _kauf.bind(id, f, 2 if id == zwei else 1), p)
func _schuettle(P: Vector3, hin: Vector3, f: Statist) -> bool:
	for x in orte: (x["z"] as Node).queue_free()
	orte.clear(); nah = {}; sp.klang.spiel("wirbel", P, -5., 1.2); f.sage("Fine. But I am not folding it again."); _auslage(P, hin, f, true); return true
func _schmiede() -> bool:
	var u: Array[String] = []; var U := sp.umbau.fuer(sp.ninja.waffe); mische(U); u.assign(U.slice(0, 3)); noch = 1; doppelt = false; phase = WAHL; sp.klang.spiel("gong", sp.ninja.global_position, -5., 1.2); sp.anzeige.wahl.auf(u, "inkstone", Umbau.SPRUECHE[wurf.randi_range(0, Umbau.SPRUECHE.size() - 1)]); return true
func _speise(f: Statist) -> bool: var n := sp.ninja; n.leben = mini(n.leben + 2, n.maxLeben); n.flaschen = n.maxFlaschen; f.sage("Slowly. It was expensive to steal."); return true
func _kauf(id: String, f: Statist, mal := 1) -> bool:
	for i in mal: gib(id)
	f.sage(["Good eye. Well. Good mask.", "No returns.", "He would have painted you smarter.", "A pleasure, faceless one."].pick_random()); return true

# ---- Der schwarze Schrein
func _schrein() -> void:
	_tore_auf(); var o := Vector3(0, 0, -1.2); _ding("schrein_schwarz", o - Vector3(0, 0, 1.4), 0.)
	ort(o, FLUCH, "The Black Shrine", "kneel, and take a curse with its power", "kneel", _knie.bind(o), 0, {"ton": Vector3(1.1, .03, .05)})
func _knie(o: Vector3) -> bool: noch = 1; sp.klang.spiel("gong", o, -2., .6); _wahl(); return true

# ---- The Studio: hier faengt jeder Weg an
# Wer hier wohnt: Kennung -> [Platz, Blickziel der Stelle, ab wann]. Die Einwohner kommen mit der Geschichte dazu
const WOHNT := {"inkstone": Vector3(-2.9, 0, -4.9), "seller": Vector3(3.1, 0, -4.9), "heron": Vector3(-7.9, 0, -3.9), "gate": Vector3(7.7, 0, -4.1), "shade": Vector3(-8.8, 0, 2.6)}
var leute := {}
func _da(wer: String) -> bool:
	match wer:
		"heron": return int(Stimmen.gewonnen.get("reiher", 0)) >= 1
		"gate": return int(Stimmen.gewonnen.get("tor", 0)) >= 3
		"shade": return int(Stimmen.gewonnen.get("schatten", 0)) >= 2 and Stimmen.enden >= 1
	return true
func _wohnt(wer: String, o: Vector3) -> Statist: var f := Statist.new(); f.sp = sp; add_child(f); f.werde(wer); f.global_position = o; f.yaw = Ninja.winkel(-o); extra.append(f); return f
func _werkstatt() -> void:
	Oeffnung.pruefe(); atelier = Atelier.new(sp); add_child(atelier); extra.append(atelier); atelier.baue(); _tor(AUFBRUCH, 0.); leute = {}; for w: String in WOHNT: if _da(w): leute[w] = _wohnt(w, WOHNT[w])
	halbe = null; if Fund.da("napf"): _katze(KATZE)
	elif Modell.gibt("katze"): _ding("katze", KATZE, -.7); halbe = extra.back()
	_ding("kordel", KORDEL, .25); _ding("heftpult", PULT + Vector3(.1, 0, -.95), 0.); sp.kreise.append([PULT.x + .1, PULT.z - .95, .75]); _werkorte()
	if Koennen.gewinn > 0: var g := Koennen.gewinn; var st := Koennen.stufe(); Koennen.gewinn = 0; sp.nach(1.2, func() -> void: sp.anzeige.meldung("Level %d" % st if st > Koennen.vorher else "Practice", "+%d practice. %s" % [g, "A new point for the Copybook." if st > Koennen.vorher else "Every line counts."], true), atelier)
	if Ausbau.neu > 0: var ks := Ausbau.neu; Ausbau.neu = 0; sp.nach(1.4, func() -> void: sp.anzeige.meldung(Ausbau.KASSE[ks - 1][1], Ausbau.KASSE[ks - 1][2], true), atelier)
	alltag = null; if not sp.pruefung or sp.argumente.has("alltag"): alltag = Alltag.new(); add_child(alltag); extra.append(alltag); alltag.beginne(sp, leute, atelier.bewohner); _werkorte()
	if Stimmen.stumm: return
	if not Stimmen.kommt and not Stimmen.strich_offen(): _gruss(); return
	sp.ninja.position = sp.halte(Vector3(-1.9, 0, -3.1), .5); sp.ninja.yaw = Ninja.winkel((WOHNT["inkstone"] as Vector3) - sp.ninja.position); sp.kamZiel = sp.ninja.position; sp.koop.raum(); sp.anzeige.bT = 9.; sp.nach(.75, _ankunft)
var atelier: Atelier; var alltag: Alltag
func _gruss() -> void: var w: String = leute.keys().pick_random(); (leute[w] as Statist).sage(Stimmen.satz(w, "studio", Stimmen.fakten(sp, false)))
# Nach Tod oder Ende: The Inkstone hat dich neu gezeichnet. Steht ein Strich offen, folgt er gleich danach
func _ankunft() -> void:
	if phase != ORT or modus != "werk": return
	Stimmen.kommt = false; Werk.laune = (Werk.laune + 1) % Atelier.LAUNEN.size(); atelier.stimmung(); var f := Stimmen.fakten(sp, false); var x := Stimmen.gespraech("inkstone", "ankunft", f); var danach := _strich if Stimmen.strich_offen() else _werkorte
	if x.is_empty():
		Stimmen.sichere(); if Stimmen.strich_offen(): _strich()
		else: (leute["inkstone"] as Statist).sage(Stimmen.satz("inkstone", "ankunft", f))
		return
	Stimmen.merke(x); sp.anzeige.rede.auf("inkstone", x["zeilen"], danach)
func _strich() -> void:
	var x := Stimmen.gespraech("inkstone", "strich", Stimmen.fakten(sp, false)); var malen := func() -> void: sp.anzeige.gesicht.auf(_gemalt)
	if x.is_empty(): malen.call()
	else: Stimmen.merke(x); sp.anzeige.rede.auf("inkstone", x["zeilen"], malen)
func _gemalt() -> void:
	sp.klang.spiel("gong", Vector3.ZERO, -5., 1.2); _werkorte(); var x := Stimmen.gespraech("inkstone", "gemalt", Stimmen.fakten(sp, false)); var weiter := _strich if Stimmen.strich_offen() else _werkorte      # zwei Striche verdient: gleich der naechste
	if x.is_empty(): weiter.call()
	else: Stimmen.merke(x); sp.anzeige.rede.auf("inkstone", x["zeilen"], weiter)
var halbe: Node3D; var katze: Katze
func _katze(o: Vector3) -> void: katze = Katze.new(sp); add_child(katze); katze.global_position = o; extra.append(katze)
# Jemand bekommt zurueck, was ihm gehoert: erst die Geschichte, dann steht es da
func _bringe(wer: String, k: String) -> void:
	Fund.stand[k] = 2; Werk.pigment += Fund.LOHN; Werk.sichere(); sp.ninja.gebaerde("gib", (leute[wer] as Statist).global_position); (leute[wer] as Statist).redeT = 0.; sp.klang.spiel("ting", (leute[wer] as Statist).global_position, -4., .8); Stimmen.lies(); var L := Stimmen.G.filter(func(x: Dictionary) -> bool: return x["id"] == "fund_" + k); Stimmen.merke(L[0]); sp.anzeige.rede.auf(wer, L[0]["zeilen"], _gebracht.bind(k))
func _gebracht(k: String) -> void:
	if phase != ORT or modus != "werk" or not is_instance_valid(atelier): return
	atelier.stelle_hin(k, true); sp.anzeige.meldung(Fund.ALLE[k][0], "Back where it belongs.  +%d pigment" % Fund.LOHN, true); sp.tat("fund"); if Fund.zahl() >= Fund.ALLE.size(): sp.tat("allefunde")
	if k == "napf" and not is_instance_valid(katze):      # fertig gemalt
		if is_instance_valid(halbe): extra.erase(halbe); halbe.queue_free()
		sp.blut.stoss(KATZE + Vector3(0, .5, 0), Vector3.ZERO, 3., false, .6); sp.druckwelle(KATZE, 2.4, Spiel.JADE, .8, true); sp.klang.spiel("laut_schnurr", KATZE, 2.); _katze(KATZE); katze.treu = 20.; katze.dauer = 1.5
	_werkorte()
# Unterwegs: in einem leeren Raum liegt etwas, das jemandem fehlt. Hoechstens eins je Gebiet und Lauf
var gefunden_in := []
func _fund() -> void:
	var g := gebiet(); var da := Fund.fehlt(g); if da.is_empty() or g in gefunden_in or hinten or stufe < 2 or modus not in ["", "tag", "woche"] or sp.uebung or art in [HAENDLER, FLUCH, FREMDER, RUECKSEITE, RAST] or not orte.is_empty() or geheimweg != Vector3.INF: return
	if not Fund.sicher and (sp.pruefung or wurf_s.randf() > .36): return
	for i in 60:
		var w := wurf_s.randf() * TAU; var o := Vector3(sin(w), 0, cos(w)) * wurf_s.randf_range(3.5, 7.); if not frei(o, 1.) or o.distance_to(sp.ninja.global_position) < 2.5 or tore.any(func(x: Dictionary) -> bool: return (x["o"] as Vector3).distance_to(o) < 3.2): continue
		gefunden_in.append(g); var k: String = da[wurf_s.randi() % da.size()]; _ding(Fund.netz(k), o + Vector3(0, .02, 0), wurf_s.randf_range(-.5, .5)); var m: MeshInstance3D = extra.back(); m.scale = Vector3.ONE * 1.25; m.set_instance_shader_parameter("akzent", Fund.farbe(k)); ort(o, Stimmen.LEUTE[Fund.ALLE[k][1]][5], Fund.ALLE[k][0], Fund.ALLE[k][3], "pick up", _hebe.bind(k, m), 0, {"still": true, "ton": Spiel.GOLD * 1.1}); sp.druckwelle(o, 1.6, Spiel.GOLD, .9, true); sp.klang.spiel("ting", o, -6., .7); return
func _hebe(k: String, m: MeshInstance3D) -> bool:
	Fund.stand[k] = 1; Werk.sichere(); sp.ninja.gebaerde("heb", m.global_position); sp.klang.spiel("ting", m.global_position, -3., .9); sp.nach(.42, func() -> void: m.visible = false; sp.funke(m.global_position + Vector3(0, .3, 0), 1.2, Spiel.GOLD), m); sp.anzeige.meldung(Fund.ALLE[k][0], "%s is missing this. Take it home to the Studio." % Stimmen.LEUTE[Fund.ALLE[k][1]][0], true); return true
func _sprich(wer: String) -> bool:
	if alltag != null: alltag.halt(wer)
	var fk := Fund.traegt(wer); if fk != "": _bringe(wer, fk); return false
	var f := Stimmen.fakten(sp, false); var x := Stimmen.gespraech(wer, "studio", f); Stimmen.traf(wer); var g: Statist = leute[wer]
	if x.is_empty(): g.sage(Stimmen.satz(wer, "studio", f)); return false
	Stimmen.merke(x); g.redeT = 0.; sp.anzeige.rede.auf(wer, x["zeilen"], _werkorte); return false
func neue_orte() -> void: if modus == "werk": _werkorte.call_deferred()
# Wer mitgeht, wartet an der niedrigen Tuer
var gast: Statist; var gastWer := ""
func _gast(k: String) -> void:
	gastWer = k; gast = atelier.bewohner.get(k) if is_instance_valid(atelier) else null
const ZURUECK := Vector3(-5.6, 0, -7.); const TUER := Vector3(-16.2, 0, 17.4); const KORDEL := Vector3(2.1, 0, -6.6); const KATZE := Vector3(4.6, 0, 9.3)
func _streichle() -> bool:
	var o := katze.global_position if is_instance_valid(katze) else KATZE; if is_instance_valid(katze): katze.gestreichelt()
	sp.ninja.gebaerde("streichel", o); sp.klang.spiel("laut_schnurr", o, 2.); sp.zeichen(o + Vector3(0, 1.1, 0), 20); Stimmen.treffen["katze"] = int(Stimmen.treffen.get("katze", 0)) + 1; Stimmen.sichere(); return false
func _nimm_waffe(w: String, o: Vector3) -> bool:
	if not Werk.darf(w) and not Werk.kaufe(w): sp.klang.spiel("leer", o, -4.); sp.anzeige.meldung("Locked", "Unlock the %s first." % Werk.braucht(w) if Werk.WERKE.has(Werk.WERKE[w][3]) else "The Painter still holds it. Bring him to his knees."); return false
	if sp.ninja.waffe == w:      # schon in der Hand: andere Haltung
		if not Werk.form_frei(w) and not Meisterwaffe.frei(w): sp.klang.spiel("leer", o, -4.); sp.anzeige.meldung("One stance", "Win a boss duel with it to learn the second."); return false
		var f := Werk.form(w); f = (1 if Werk.form_frei(w) else 2) if f == 0 else 2 if f == 1 and Meisterwaffe.frei(w) else 0; Werk.stelle(w, f)
		sp.anzeige.meldung(Formen.wie(w, f)["haltung"] if f > 0 else "First Stance", Formen.wie(w, f)["satz"] if f > 0 else Werk.WAFFEN[w]["zeile"])
	Werk.waffe = w; Werk.sichere(); sp.ninja.ruestung(w); sp.klang.spiel("zieh", o); sp.funke(o + Vector3(0, 1.2, 0), 1.6, Spiel.JADE); _werkorte.call_deferred(); return false
func _waffenwahl(w: String) -> bool: sp.anzeige.waffen.auf(w); return false
func _oeffne(seite: String, o: Vector3) -> bool:
	if seite == "schwuere" and not Werk.taten.has("tor"): sp.klang.spiel("leer", o, -4.)
	elif seite == "koennen": sp.anzeige.heft.auf()
	elif seite == "chronik": sp.anzeige.chronik.auf()
	elif seite == "schale": sp.anzeige.kleider.auf()
	else: sp.anzeige.menue(true, seite)
	return false
func _werkorte() -> void:
	for x in orte: (x["z"] as Node).queue_free()
	orte.clear(); nah = {}; var i := 0
	var hn: String = Formen.wie(sp.ninja.waffe, Werk.form(sp.ninja.waffe)).get("haltung", ""); var frei_ := 0; for w: String in Werk.WAFFEN: frei_ += int(Werk.darf(w))
	ort(WAFFENBUCH, Werk.WAFFEN[sp.ninja.waffe]["zeichen"], "The Arms Book", "%s in your hand, %d of %d weapons free" % [Werk.WAFFEN[sp.ninja.waffe]["name"] + ("" if hn == "" else ", " + hn), frei_, Werk.WAFFEN.size()], "choose a weapon", _waffenwahl.bind(""), 0, {"still": true})
	for x: Array in [[WERKSTATT, "The Grinding Stone", "turn pigment into new possibilities", "werke"], [41, "The Oath Scroll", "make the road harder, and richer" if Werk.taten.has("tor") else "defeat the Gatekeeper to swear an oath", "schwuere"], [WIND, "The Clothes Chest", "%d of %d pieces, for body, head and neck" % [Tracht.zahl().x, Tracht.zahl().y], "schale"], [24, "The Wall of Deeds", "%d of %d done" % [Werk.taten.size(), Werk.TATEN.size()], "taten"], [12, "The Empty Court", "choose a foe and practice, nothing counts", "ring"], [41, "The Logbook", "your last runs, and what you found on the way", "chronik"]]:
		ort(WERKPLATZ[i], x[0], x[1], x[2], "open", _oeffne.bind(x[3], WERKPLATZ[i]), 0, {"still": true, "sperre": "truhe" if x[3] == "schale" else ""}); i += 1
	for k: String in Atelier.SCHILD:      # am Seil steht, was dahinter noch fehlt
		if not Oeffnung.ist(k) and (k != "rand" or Oeffnung.ist("garten")): ort(Atelier.SCHILD[k], 41, Oeffnung.ALLE[k][2], "", "", _noch_nicht, 0, {"still": true, "sperre": k})
	var f := Stimmen.fakten(sp, false)
	for wer: String in leute:      # wer Neues zu sagen hat, leuchtet
		var neu_ := Fund.traegt(wer) != "" or not Stimmen.gespraech(wer, "studio", f).is_empty(); var p: Vector3 = (leute[wer] as Statist).global_position; ort(p + Vector3(0, 0, 1.15) if alltag != null else p - p.normalized() * 1.25, Stimmen.LEUTE[wer][5], Stimmen.LEUTE[wer][0], "you are carrying something of theirs" if Fund.traegt(wer) != "" else "has something to say" if neu_ else "listening", "talk", _sprich.bind(wer), 0, {"still": true, "ton": Spiel.GOLD * 1.1 if neu_ else Vector3.ONE * .6}); orte.back()["wer"] = wer
	var bg := Werk.begleiter if Werk.begleiter != "" and Begleiter.stufe(Werk.begleiter) > 0 else ""; ort(TUER, 19, "The Low Door", "nobody walks with you" if bg == "" else "%s walks with you" % Begleiter.WER[bg][0], "open", _oeffne.bind("freunde", TUER), 0, {"still": true, "ton": Spiel.JADE * 1.1 if bg != "" else Vector3.ONE * .95}); _gast(bg)
	if Werk.angefangen.has(""): ort(ZURUECK, 46, "Where You Left Off", Fortgang.zeile(""), "continue", func() -> bool: sp.setze_fort(""); return false, 0, {"still": true, "ton": Spiel.GOLD * 1.1})
	var nh := Netsuke.haengt; ort(KORDEL, 51, "The Cord Box", "nothing hangs from your belt" if nh == "" else "%s %s hangs from your belt" % [Netsuke.WERT[nh][0], roem(Netsuke.stufe(nh))], "open", _oeffne.bind("netsuke", KORDEL), 0, {"still": true, "sperre": "kordel", "ton": Spiel.JADE * 1.1 if nh != "" else Vector3.ONE * .95})
	var kp := Koennen.punkte(); ort(PULT, 46, "The Copybook", "level %d, %d point%s to spend" % [Koennen.stufe(), kp, "" if kp == 1 else "s"] if kp > 0 else "level %d, practice makes the line" % Koennen.stufe(), "practice", _oeffne.bind("koennen", PULT), 0, {"still": true, "ton": Spiel.GOLD * 1.1 if kp > 0 else Vector3.ONE * .95})
	if Erinnerung.zahl() > 0: var nn := Erinnerung.neue(); ort(WANDSCHIRM, 57, "The Folding Screen", "%d of %d memories open%s" % [Erinnerung.zahl(), Erinnerung.ALLE.size(), ", %d not played yet" % nn if nn > 0 else ""], "remember", _oeffne.bind("erinnerungen", WANDSCHIRM), 0, {"still": true, "ton": Spiel.GOLD * 1.1 if nn > 0 else Vector3.ONE * .95})
	else: ort(WANDSCHIRM, 57, "The Folding Screen", "six empty panels. Bring somebody a Lost Thing", "", func() -> bool: return false, 0, {"still": true, "ton": Vector3.ONE * .6})
	ort(KASSE, HAENDLER, "The Till", "%d mon inside. Every run adds to it" % Ausbau.kasse if Ausbau.kassenstufe() >= Ausbau.KASSE.size() else "%d mon inside, something new at %d" % [Ausbau.kasse, Ausbau.KASSE[Ausbau.kassenstufe()][0]], "open", _oeffne.bind("kasse", KASSE), 0, {"still": true})
	ort(SPIEGEL, 26, "The Mirror", "look under the mask", "look", func() -> bool: sp.anzeige.gesicht.auf(Callable(), true); return false, 0, {"still": true})
	if is_instance_valid(atelier): atelier.orte(self)
	if is_instance_valid(katze): ort(katze.global_position, 20, "The Cat", "finished, and not grateful", "pet", _streichle, 0, {"still": true, "ton": Vector3.ONE * .7})
	elif Modell.gibt("katze"): ort(KATZE + Vector3(0, 0, .5), 20, "Half a Cat", "the rest was never painted", "pet", _streichle, 0, {"still": true, "ton": Vector3.ONE * .7})
const KASSE := Vector3(5.3, 0, -4.); const WANDSCHIRM := Vector3(-22.4, 0, 5.9); const WAFFENBUCH := Vector3(-14.4, 0, -3.1); const SPIEGEL := Vector3(7.7, 0, 8.6); const PULT := Vector3(2.4, 0, 7.4)
const WAFFENPLATZ := [Vector3(-14.2, 0, -5.9), Vector3(-16.25, 0, -5.9), Vector3(-18.3, 0, -5.9), Vector3(-20.35, 0, -5.9), Vector3(-22.4, 0, -5.9), Vector3(-24.45, 0, -5.9), Vector3(-26.5, 0, -5.9)]
const WERKPLATZ := [Vector3(-5.6, 0, 3.4), Vector3(6.1, 0, -6.8), Vector3(7.3, 0, 2.9), Vector3(16.1, 0, 4.6), Vector3(15.4, 0, 18.6), Vector3(23., 0, 3.8)]


# ---- Der letzte Tisch: The Painter legt den Pinsel weg, und jemand muss entscheiden
const AUSGAENGE := {"vollendet": [59, "The Last Stroke", "sign it, and it is finished", "Finished the scroll"], "offen": [57, "Leave It Open", "put the brush down beside his", "Left the scroll open"], "weiter": [17, "Take the Brush", "and the chair, and the lamp", "Took the brush"]}
func _letzte_wahl() -> void:
	sp.tat("maler"); _meister_besiegt_tief(); phase = REDE; sp.klang.ziel = 0.; sp.gemalt.voll = 1.; sp.nach(1.1, _zum_tisch, self)
func _zum_tisch() -> void:
	if sp.anzeige.manga.holt(): sp.nach(.2, _zum_tisch, self)
	else: sp.anzeige.wische(_am_tisch)
func _meister_besiegt_tief() -> void:
	if zaehlt(): Stimmen.schlug("maler")
	if bossOhne: sp.tat("rein")
func _am_tisch() -> void:
	var n := sp.ninja; n.position = sp.halte(Vector3(0, 0, .9), .5); n.yaw = PI; n.v = Vector3.ZERO; sp.kamZiel = n.position; sp.blut.leere(); var f := _wohnt("painter", Vector3(0, 0, -4.6)); f.schaut = Vector3.INF
	sp.nach(1., func() -> void: if not worte("painter", "nach", _drei_wege): _drei_wege(), self)
func _drei_wege() -> void:
	phase = ORT; var i := 0
	for k: String in AUSGAENGE:
		var A: Array = AUSGAENGE[k]; var zu_ := k == "weiter" and Stimmen.vertraut() < 6; var o: Vector3 = [Vector3(-3.7, 0, -1.7), Vector3(0, 0, -2.4), Vector3(3.7, 0, -1.7)][i]; i += 1
		ort(o, A[0], A[1], A[2] if not zu_ else "%d of 6 tools trust your hand. Listen to them on the road." % Stimmen.vertraut(), "choose" if not zu_ else "not yet", _beschliesse.bind(k, zu_), 0, {"ton": Vector3(1.1, .1, .08) if k == "weiter" and not zu_ else (Vector3.ONE * .45 if zu_ else Vector3.ONE * .95)})
func _beschliesse(k: String, zu_: bool) -> bool:
	if zu_: sp.klang.spiel("leer", Vector3.ZERO, -4.); return false
	phase = REDE; ausgang = AUSGAENGE[k][3]; Stimmen.schlug(k); sp.tat(k); if ["vollendet", "offen", "weiter"].all(func(x: String) -> bool: return Werk.taten.has(x)): sp.tat("drei")
	_orte_leer.call_deferred(); sp.anzeige.ausklang.auf(k, _siegen); return false

# ---- Ende
func tot() -> void: phase = ENDE; _tore_weg(); _merke(); if zaehlt(): Stimmen.verlor(gegner_im_duell() if sp.gegner.any(func(g: Variant) -> bool: return is_instance_valid(g) and g.boss) else "", stufe)
func _siegen() -> void: phase = ENDE; sieg = true; sp.vorbei = true; sp.vorbeiT = 0.; sp.klang.spiel("sieg", Vector3.ZERO, -1.); sp.klang.ziel = 0.; sp.anzeige.ende(); _merke(); if zaehlt() and not tief: Stimmen.kam_an(stufe)
# Was der Lauf an Pigment bringt: Raeume und besiegte Meister, mehr mit Schwueren
func _lohn() -> int:
	if sp.uebung or modus == "werk": return 0
	if modus == "duo": return 3 if not sieg else 12 + (40 if Paar.zeit(Paar.wahl) <= 0. else 0)
	var r := stufe if sieg else stufe - 1; var x := r * 1.5; for a in route.slice(0, r): x += {KRANICH: 6., KOENIG: 14., GLOCKE: 24., WEISS: 26., SPIELER: 28., ARCHIV: 29., THRON: 30., FAEHRE: 31., SHOGUN: 30., MALER: 60.}.get(a, 0.)
	return maxi(1, roundi(x * (1. if modus == "woche" else Werk.faktor()) * (Ausbau.lohn() if Ausbau.gilt(self) else 1.)))
func _merke() -> void:
	neu_rekord = false; lohn = _lohn(); Ausbau.zahle_ein(self); if sp.uebung: return
	Fortgang.ende(self); if zaehlt(): Werk.erinnere(gaben); Aushang.zaehle(self)
	Chronik.merke(self); Statistik.ende(self)
	Koennen.gib(self); Oeffnung.pruefe(); if Koennen.stufe() >= 10: sp.tat("stufe10")
	if Koennen.stufe() >= 30: sp.tat("stufe30")
	Werk.pigment += lohn; Werk.summe["tote"] += sp.getoetet_n; Werk.summe["paraden"] += sp.ninja.paraden; Werk.summe["finisher"] += sp.ninja.finisher
	if Einst.w["hilf_haut"] and not sieg: Einst.setze(sp, "hilf_tode", int(Einst.w["hilf_tode"]) + 1)
	if int(Werk.summe["tote"]) >= 100: sp.tat("hundert")
	if int(Werk.summe["tote"]) >= 1000: sp.tat("tausend")
	Mischung.merke(self); if mitlauf != null: mitlauf.ende()
	match modus:
		"tag": if Werk.beste["tag"] != tagName or stufe > int(Werk.beste["tagRaum"]): neu_rekord = Werk.beste["tag"] == tagName; Werk.beste["tag"] = tagName; Werk.beste["tagRaum"] = stufe
		"woche": Woche.ende(self)
		"rolle": neu_rekord = stufe > int(Werk.beste["rolle"]) and int(Werk.beste["rolle"]) > 0; Werk.beste["rolle"] = maxi(Werk.beste["rolle"], stufe)
		"duo": if sieg:
			var D: Dictionary = Werk.beste["duo"]; var dk: String = Paar.ALLE[Paar.wahl]["k"]; neu_rekord = D.has(dk) and float(D[dk]) > zeit; D[dk] = minf(float(D.get(dk, 99999.)), zeit); sp.tat("duo1"); if D.size() >= Paar.ALLE.size(): sp.tat("duo5")
		"bosse": if sieg: neu_rekord = float(Werk.beste["bosse"]) > zeit; Werk.beste["bosse"] = zeit if float(Werk.beste["bosse"]) <= 0. else minf(Werk.beste["bosse"], zeit)
	if sieg and modus in ["tag", "bosse"]: sp.tat(modus)
	if sieg and modus == "":
		Werk.beste["schwur"] = maxi(int(Werk.beste["schwur"]), Werk.schwur.size())
		for s: int in Werk.LEITER: if Werk.schwur.size() >= s: sp.tat(Werk.LEITER[s])
	Werk.sichere(); if modus not in ["", "tag", "woche"]: return
	neu_rekord = neu_rekord or sp.getoetet_n > rekord["tote"] and rekord["laeufe"] > 0
	rekord["laeufe"] += 1; rekord["siege"] += 1 if sieg else 0; rekord["raum"] = maxi(rekord["raum"], stufe); rekord["tote"] = maxi(rekord["tote"], sp.getoetet_n)
	if sp.pruefung: return
	var c := ConfigFile.new(); c.load(DATEI); for k: String in rekord: c.set_value("rekord", k, rekord[k])
	Sicherung.schreibe(c, DATEI); Sicherung.merke()
static func roem(n: int) -> String: return ["", "I", "II", "III", "IV"][clampi(n, 0, 4)]
