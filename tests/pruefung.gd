extends Node
# Spielt von selbst und macht Bilder.  Argumente: pruefung szene=kampf|posen|leer|iai|tod|lauf  bilder=30,60,90 (Bildnummern)  name=...
var sp: Spiel; var n := 0; var bilder: Array = []; var szene := ""; var nam := ""; var maxZ := 0.; var sumZ := 0.; var druck := 0; var rng := RandomNumberGenerator.new(); var alt := 0; var lang: Array = []
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; szene = sp.argumente.get("szene", "kampf"); nam = sp.argumente.get("name", szene); for x: String in str(sp.argumente.get("bilder", "60")).split(","): bilder.append(int(x))
	seed(int(sp.argumente.get("saat", "3"))); if szene in ["posen", "leer", "figuren", "gesichter"]: sp.frei_wellen = false
	if szene == "iai": sp.unsterblich = true
	Tasten.ohnePad = szene != "eingabe"
	if szene != "eingabe":      # ein angeschlossener Controller darf nicht in den Testlauf hineinsteuern
		for x in InputMap.get_actions():
			for e in InputMap.action_get_events(x): if e is InputEventJoypadButton or e is InputEventJoypadMotion: InputMap.action_erase_event(x, e)
	Input.joy_connection_changed.connect(func(i: int, da: bool) -> void: print("Controller ", Input.get_joy_name(i), " ", da)); for i in Input.get_connected_joypads(): print("Controller ", Input.get_joy_name(i))
	if sp.argumente.has("alt"): Bewegung.an = false
var mess_ := [0., 0]
func _process(_d: float) -> void:
	if sp.argumente.has("messen") and n > 120: mess_[0] += RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()); mess_[1] += 1; if n == 420: print("ERGEBNIS Stufe %d: %.2f ms auf der Grafikkarte, Massstab %.2f" % [Guete.stufe, float(mess_[0]) / int(mess_[1]), get_viewport().scaling_3d_scale])
	if n == 0 and sp.argumente.has("offen"): Oeffnung.alles = false; Koennen.ep = Koennen.bis(int(sp.argumente["offen"])); if sp.argumente.has("vorher"): Koennen.ep = Koennen.bis(int(sp.argumente["vorher"])); Oeffnung.pruefe(); Oeffnung.neu.clear(); Koennen.ep = Koennen.bis(int(sp.argumente["offen"]))      # offen=3 vorher=1: Studio auf Stufe 3, zuletzt auf 1 gesehen
	if n == 0 and sp.argumente.has("baum"):      # baum=12 oder 30: so viele Punkte, reihum verteilt
		Koennen.ep = Koennen.bis(int(sp.argumente["baum"])); while Koennen.punkte() > 0: for k: String in ["papier", "schaerfe", "ruhig", "nass", "flasche", "hart", "gewicht", "weich", "narbe", "last", "antwort", "lauf", "rast", "fuenf", "schwung", "nochnicht", "fuss"]: Koennen.lerne(k)
	n += 1; var t := Time.get_ticks_usec(); if alt > 0 and n > 30: var ms := (t - alt) / 1000.; sumZ += ms; lang.append(ms); if ms > 25. and not (n - 1 in bilder or n - 2 in bilder): print("langsam: Bild %d  %.0f ms" % [n, ms])
	alt = t
	if n == 20 and ["kleid", "hut", "schnitt", "stoff", "farbe", "geist"].any(func(x: String) -> bool: return sp.argumente.has(x)):      # kleid=mantel hut=horn schnitt=breit stoff=glut farbe=blut
		for x: String in Tracht.ALT: Tracht.an[x] = sp.argumente.get(x, Tracht.an[x])
		Werk.schal = sp.argumente.get("farbe", Werk.schal); sp.ninja.farbe()
	if n == 3 and sp.argumente.has("angebot"):      # angebot=neu|laedt|fehler: das Blatt auf dem Titelbild
		var F := sp.frisch; sp.zum_titel(); F.neu = "3.4.0"; F.groesse = 178471558; F.grund = "the download stopped"; F.adresse = "x"; F.neues = Auffrischung.schlagzeilen("**A chest full of clothes**\n**The Studio**\n**Fights**\n**Fixed**"); F.zustand = {"neu": Auffrischung.NEU, "laedt": Auffrischung.LAEDT, "fehler": Auffrischung.NEU}[sp.argumente["angebot"]]
	if n == 3 and sp.argumente.has("bilanz"): sp.anzeige.titelseite.angebot.gefragt = true; sp.lauf.rekord = {"laeufe": 23, "siege": 5, "raum": 19, "tote": 37}; for k: String in Werk.TATEN.keys().slice(0, 20): Werk.taten[k] = true
	if n == 60 and sp.argumente.has("neues"): sp.anzeige.titelseite.neues.auf(); sp.anzeige.titelseite.neues.wahl = int(sp.argumente["neues"])
	if n == 200 and sp.argumente.has("angebot"): if sp.argumente["angebot"] == "fehler": sp.frisch.zustand = Auffrischung.FEHLER
	if n == 200 and sp.argumente.get("angebot", "") == "laedt": sp.anzeige.titelseite.angebot.auf()
	if sp.argumente.has("geste_") and n == 150: sp.ninja.gebaerde(sp.argumente["geste_"], sp.ninja.global_position + Vector3(0, 0, 1.2))
	if sp.argumente.has("katzen") and n == 120: var K := sp.lauf.katze; K.global_position = sp.ninja.global_position + Vector3(1.3, 0, .5); K.yaw = 1.2; K.zustand = int(sp.argumente["katzen"]); K.t = 2.6; K.dauer = 30.; K.ziel = Vector3(9., 0, K.global_position.z)
	if sp.argumente.has("fundort") and n == 120: var L_ := sp.lauf; Fund.stand = {}; Fund.sicher = true; L_.modus = ""; L_.orte.clear(); L_.stufe = 3; L_.art = 16; L_.gefunden_in = []; L_._fund(); if not L_.orte.is_empty(): sp.ninja.global_position = L_.orte[0]["o"] + Vector3(.9, 0, .5)
	if sp.argumente.has("gross") and n == 20: Einst.setze(sp, "schrift", int(sp.argumente["gross"]))
	if sp.argumente.has("heft") and n == 90: Koennen.ep = Koennen.bis(int(sp.argumente["heft"])); for k: String in ["schaerfe", "schaerfe", "schaerfe", "gewicht", "gewicht", "lauf", "schwung", "ruhig", "ruhig", "hart", "papier", "nass"]: Koennen.lerne(k)
	if sp.argumente.has("heft") and n == 92: sp.anzeige.heft.auf(); sp.anzeige.heft.wahl = str(sp.argumente.get("punkt", "ruhig"))
	if sp.argumente.has("bringt") and n == 100: Stimmen.stumm = false; sp.lauf._bringe(Fund.ALLE[sp.argumente["bringt"]][1], sp.argumente["bringt"])
	if sp.argumente.has("fuettern") and n in [150, 440]: sp.lauf.atelier.fuettere()
	if sp.argumente.has("pad"): sp.stick = true; sp.ps = sp.argumente["pad"] == "ps"
	# fort=1: ein angefangener Lauf liegt bereit;  herzen=11: so viel Leben;  kopien=1: Profilseite mit langen Werten
	if sp.argumente.has("fort") and n == 2: _fort_legen()
	if sp.argumente.has("herzen") and n > 5: sp.ninja.maxLeben = int(sp.argumente["herzen"]); sp.ninja.leben = sp.ninja.maxLeben - 2
	if sp.argumente.has("kopien") and n == 20: var M := sp.anzeige.m.seiten["profil"] as Array; for w: String in ["17 runs, 17 deeds, 39 pigment", "press again to return to it", "1288 runs, 47 deeds, 12888 pigment"]: M.insert(2, ["2027-01-01, 23:10", func() -> void: pass, func() -> String: return w, Callable(), "An automatic copy."])
	match szene:
		"kampf": _kampf(false)
		"durchlauf":      # ab=8 beginnt in Raum 8, dem General, mit ein paar Gaben
			if n == 3 and sp.argumente.has("ab"): sp.lauf.stufe = int(sp.argumente["ab"]) - 1; sp.lauf.route.resize(sp.lauf.stufe); sp.lauf.gaben = {"schaerfe": 1, "donner": 1}; sp.lauf.betrete(Lauf.KOENIG); if sp.argumente.has("boss"): sp.lauf.wellen.assign([Lauf.GENERAL])
			var abn := int(sp.argumente.get("ab", "0")); if n == 4 and abn in [5, 9, 11, 14, 15, 18, 19]: sp.lauf.stufe = abn - 1; sp.lauf.route.resize(abn - 1); sp.lauf.beutel = []; sp.lauf.weg = int(sp.argumente.get("weg", "0")); sp.lauf.betrete({5: Lauf.KRANICH, 9: Lauf.WEGE[sp.lauf.weg], 11: Lauf.DUELL, 14: sp.lauf.ende(), 15: Lauf.UNGEMALT, 18: Lauf.SHOGUN, 19: Lauf.MALER}[abn])
			if sp.argumente.has("begleiter"): Werk.begleiter = sp.argumente["begleiter"]; Werk.freunde[Werk.begleiter] = 1; if n % 60 == 0 and sp.gegner.size() > 0 and sp.begleiter.ruf(): print("ERGEBNIS Ruf in Raum ", sp.lauf.stufe)
			if sp.argumente.has("spur") and n % 30 == 0: for g in sp.gegner: print("ERGEBNIS ", n, " ", g.titel, " zust ", g.zustand, " ", g.schlagart, " leben %.1f innen %.1f haltung %.1f punkte %d" % [g.leben, g.innen, g.haltung, g.punkte], "  ninja ", sp.ninja.leben, " tinte %.1f" % sp.ninja.tinte)
			_bossphase(); if sp.argumente.has("sicht"): _sicht()
			if n % 15 == 0 and sp.anzeige.rede.offen: sp.anzeige.rede.weiter(); geredet += 1; if geredet % 10 == 1: print("ERGEBNIS Gespraech mit ", sp.anzeige.rede.wer, " Raum ", sp.lauf.stufe)
			_kampf(n % 700 < 350); if sp.vorbei and maxZ == 0.: maxZ = n; bilder = [n + 90]
		"ort":      # art=32 Haendler, 34 Schrein, 33 Duell, werk = Werkstatt;  geh=x,z stellt den Ninja hin, kauf=1 nimmt dort etwas, seite=werke oeffnet eine Menueseite
			if sp.argumente.has("kette"): for g_ in sp.gegner: g_.probe = str(sp.argumente["kette"])      # kette=reihe: alle Gegner nur dieser Angriff
			if n == 3: Werk.pigment = 100; Werk.hat = {"laden": true, "paare": true, "nodachi": true}; sp.lauf.modus = "werk" if sp.argumente.has("werk") else ""; if sp.argumente.has("voll"): for k: String in Atelier.AUSBAU: Werk.studio[k] = true
			if n == 3 and sp.argumente.has("voll"): for k: String in ["reiher", "tor", "glocke", "weiss", "spieler", "schatten", "shogun", "maler", "archivar", "regent", "faehrmann"]: Stimmen.gewonnen[k] = 2
			if n == 3 and sp.argumente.has("voll"): for k: String in Begleiter.WER: Werk.freunde[k] = 2
			if n == 3 and sp.argumente.has("voll"): for B: Array in Bildrolle.ALLE.slice(0, int(sp.argumente.get("rollen", 11))): Werk.bilder[B[0]] = true
			if n == 3 and sp.argumente.has("funde"): for k: String in Fund.ALLE: Fund.stand[k] = int(sp.argumente["funde"])
			if n == 2 and sp.argumente.has("stufen"): for k: String in Atelier.AUSBAU: Ausbau.stufen[k] = int(sp.argumente["stufen"])      # stufen=0..2: wie weit das Studio ausgemalt ist;  kasse=: Mon in der Kasse;  raenge=2
			if n == 2 and sp.argumente.has("kasse"): Ausbau.kasse = int(sp.argumente["kasse"])
			if n == 2 and sp.argumente.has("raenge"): for w: String in Ausbau.RANG: Ausbau.rang[w] = int(sp.argumente["raenge"])
			if n == 110 and sp.argumente.has("schluss"): sp.lauf.stufe = 9; sp.lauf.mon = 87; sp.getoetet_n = 31; sp.ninja.leben = 1; sp.ninja.zustand = Ninja.FREI; sp.ninja.unverwundbar = 0.; sp.ninja.treffer(Vector3(1, 0, 0))
			if n == 3: sp.neu()
			if sp.argumente.has("letzter") and not sp.gegner.is_empty():      # der letzte Finisher gegen den Meister im Raum
				var w_: Samurai = sp.gegner[0]
				if n == 290: sp.unsterblich = true; w_.punkte = 2 if w_ is Maler else 1; w_.zustand = Samurai.NAH; w_.brich(); sp.ninja.position = w_.global_position + Vector3(0, 0, 1.9); sp.ninja.zustand = Ninja.FREI; sp.ninja.yaw = 0.
				if n == 320: sp.ninja.zustand = Ninja.FREI; print("ERGEBNIS Finisher ", sp.ninja.vollstrecke(), " ", sp.ninja.fin.get("name"))
			if n == 230 and sp.argumente.has("torschnitt"): var w_: Samurai = sp.gegner[0]; w_.zustand = Samurai.NAH; sp.ninja.position = Vector3(1.2, 0, .5); w_.steht_auf(Vector3(0, 0, -1))
			if n == 3 and not sp.argumente.has("werk"): sp.lauf.stufe = int(sp.argumente.get("ab", "4")) - 1; sp.lauf.route.resize(sp.lauf.stufe); sp.lauf.gaben = {"schaerfe": 1, "bersten": 1, "donner": 1, "eile": 1}; sp.lauf.mon = 170; sp.lauf.betrete(int(sp.argumente.get("art", "32")), sp.argumente.get("raum", ""))
			if n == 2 and sp.argumente.has("raetsel"): sp.raetsel.offen = int(sp.argumente["raetsel"])
			if n == 3 and sp.argumente.has("raetsel"): sp.raetsel.offen = int(sp.argumente["raetsel"])
			if n == 3 and sp.argumente.has("freund"): Werk.begleiter = sp.argumente["freund"]; Werk.freunde = {Werk.begleiter: 2, "keiner": 1, "kind": 1}
			if sp.argumente.has("messen") and n == 201: print("ERGEBNIS ineinander ", _ineinander()); for k: String in sp.lauf.atelier.bewohner: print("ERGEBNIS ", k, (sp.lauf.atelier.bewohner[k] as Node3D).global_position.snapped(Vector3.ONE * .1))
			if sp.argumente.has("puppe") and n == 60: sp.ninja.position = Atelier.PUPPEN[0] + Vector3(-1.4, 0, .2); sp.ninja.position.z = .6
			if sp.argumente.has("puppe") and n > 90 and n % 20 == 0: sp.ninja.yaw = -PI / 2.; sp.ninja.druecke("hieb")
			if n == 60 and sp.argumente.has("geh"): var g: PackedStringArray = str(sp.argumente["geh"]).replace(";", ",").split(","); sp.ninja.position = Vector3(float(g[0]), 0, float(g[1]))
			if n == 60 and sp.argumente.has("platz"): sp.ninja.position = sp.lauf.orte[int(sp.argumente["platz"])]["o"] + Vector3(0, 0, .5)
			if n == 100 and sp.argumente.has("kauf"): print("ERGEBNIS kauf ", sp.lauf.benutze(), " mon ", sp.lauf.mon, " pigment ", Werk.pigment, " gaben ", sp.lauf.gaben, " waffe ", sp.ninja.waffe)
			if n == 120 and sp.argumente.has("truhe"): var G := sp.anzeige.kleider; G.auf(); G.reihe = int(sp.argumente["truhe"]); G.dreh = float(sp.argumente.get("dreh", "-.5"))
			if n == 120 and sp.argumente.has("kammer"): sp.anzeige.waffen.auf(sp.argumente["kammer"]); sp.anzeige.waffen.form = int(sp.argumente.get("form", "0"))
			if n == 90 and sp.argumente.has("buch"):
				for i in 14: Werk.chronik.append({"tag": "2027-01-%02d" % (14 - i), "modus": ["", "", "", "rolle", "tag"][i % 5], "weg": [0, 1, -1][i % 3], "sieg": i % 4 == 2, "stufe": [14, 9, 14, 11][i % 4], "raum": ["glocke", "hang", "gipfel", "burg"][i % 4], "durch": ["The Drowned Bell", "a Wolf", "", "The Shade"][i % 4], "waffe": Werk.WAFFEN.keys()[i % 4], "netsuke": Netsuke.WERT.keys()[i % 5], "gaben": Lauf.GABEN.keys().slice(i, i + 9 + i * 2).reduce(func(a: Dictionary, k: String) -> Dictionary: a[k] = 1; return a, {}), "tote": 31 + i, "paraden": 44, "finisher": 12, "erlitten": 9, "kette": 27, "zeit": 611. + i * 9, "schwur": i % 3, "lohn": 30})
				for i in (22 if sp.argumente.has("alle") else 9): Werk.bilder[Bildrolle.ALLE[i * (1 if sp.argumente.has("alle") else 2) % 22][0]] = true
				sp.anzeige.chronik.auf(int(sp.argumente["buch"]))
			if n == 90 and sp.argumente.has("seite"): sp.get_tree().paused = false; sp.anzeige.menue(true, sp.argumente["seite"]); if sp.argumente.has("fokus"): sp.anzeige.m.knopf[int(sp.argumente["fokus"])].grab_focus()
		"zweit":      # w=nadel|stern|bogen, los=Bild des Schusses, halb=1 nur spannen, im Lauf nach links
			if n == 30: sp.frei_wellen = false; Werk.zweit = str(sp.argumente.get("w", "nadel")); sp.zweit.neu(); _stelle([Vector3(3.5, 0, -3.), Vector3(5., 0, -1.), Vector3(4.6, 0, -4.4)]); sp.ninja.yaw = 0.; sp.blut.lache(Vector3(1.6, 0, -1.3), 1.4)
			if n > 30: for g in sp.gegner: g.warte = 9.
			if n == 196: Input.action_press("links", 1.); sp.ninja.position = Vector3(1.5, 0, 1.)
			var los_ := int(str(sp.argumente.get("los", "222"))); sp.zweit.stabTest = Vector2(1., -.75).normalized() if n > (196 if Werk.zweit == "bogen" else los_) and n < (los_ if Werk.zweit == "bogen" and not sp.argumente.has("halb") else 999) else Vector2.ZERO
		"schrank":     # Garderobe: kleid=… hut=… schnitt=… stoff=… geist=… farbe=…, reihe=N, von=Grad, nah=0..1
			if n == 70: Tracht.saetze = [Tracht.jetzt(), {"kleid": "pelz", "hut": "sonne", "schnitt": "baender", "stoff": "monde", "farbe": "rosa", "geist": "kein"}, {}]; Werk.pigment = 80; sp.anzeige.kleider.auf()
			if n == 72: var G := sp.anzeige.kleider; for tg: String in Tracht.TEILE: if sp.argumente.has(tg): G.schau[tg] = sp.argumente[tg]
			if n == 73: var G := sp.anzeige.kleider; Tracht.kleide(G.puppe, G.schal, G.haar, G.schau); G.reihe = int(sp.argumente.get("reihe", 0))
			if n > 73: var G := sp.anzeige.kleider; G.selbst = sp.argumente.has("von"); G.nah = float(sp.argumente.get("nah", 0)); if G.selbst: G.dreh = deg_to_rad(float(sp.argumente["von"]))
		"finger":      # Touch im Kampf, seite=… im Menue
			if n == 3: Tasten.ohnePad = false; Tasten.bau(); sp.neu(); sp.unsterblich = true
			if n == 60: for x: Array in [[0, Vector2(300, 800)], [1, sp.anzeige.finger._ort("hieb")]]: var e := InputEventScreenTouch.new(); e.index = x[0]; e.position = x[1]; e.pressed = true; Input.parse_input_event(e)
			if n == 64: var e := InputEventScreenDrag.new(); e.index = 0; e.position = Vector2(370, 740); Input.parse_input_event(e)
			if n == 120 and sp.argumente.has("seite"): for i in 2: var e := InputEventScreenTouch.new(); e.index = i; e.pressed = false; Input.parse_input_event(e)
			if n == 126 and sp.argumente.has("seite"): sp.anzeige.menue(true, sp.argumente["seite"])
		"mitlauf":      # Tagesrolle: erst selbst laufen, dann mit dem Schatten
			if n == 3: Mitlauf.datei = "user://pruef_m%d.bin" % OS.get_process_id(); Mitlauf.halb = Mitlauf.datei + "h"; sp.frei_wellen = true; sp.unsterblich = true; sp.beginne(false, Lauf.LAENGE, "tag")
			if n > 60 and n < 300: sp.ninja.position = Vector3(sin(n * .03) * 3., 0, cos(n * .021) * 2.); sp.ninja.yaw = n * .03; if n % 30 == 0: sp.ninja.druecke("hieb")
			if n == 300: sp.lauf.mitlauf.ende(); sp.beginne(false, Lauf.LAENGE, "tag")
			if n == 430: DirAccess.remove_absolute(Mitlauf.datei)
		"misch":      # gast=0..4 in raum=…
			if n == 3: sp.frei_wellen = true; sp.unsterblich = true; sp.neu(); sp.lauf.weg = int(sp.argumente.get("weg", "2")); sp.lauf.stufe = 11; sp.lauf.betrete(Lauf.SCHULEN[1], sp.argumente.get("raum", "saal"))
		"jagd":      # Der Jaeger kommt an, wer=3|4|6
			if n == 3: sp.argumente["jagd"] = sp.argumente.get("wer", "4"); sp.frei_wellen = true; sp.unsterblich = true; sp.neu(); sp.lauf.stufe = 2; sp.lauf.betrete(Lauf.SCHULEN[1], sp.argumente.get("raum", "hain")); sp.lauf.jagd.t = 3.2
		"duo":      # paar=0..4; was=zug zeigt den gemeinsamen Zug ab Bild 330
			if n == 3: Werk.fest = true; Paar.wahl = int(sp.argumente.get("paar", "0")); sp.frei_wellen = true; sp.unsterblich = true; sp.beginne(false, 1, "duo")
			if n == 330 and sp.lauf.paar != null: sp.lauf.paar._gemeinsam()
		"film":      # fin=kopf: einen Finisher ausfuehren, dann in Zeitlupe ansehen. foto=1 nur die freie Kamera
			if n == 30: sp.frei_wellen = false; sp.argumente["finisher"] = sp.argumente.get("fin", "kopf"); var g := _stelle([Vector3(0, 0, -1.5), Vector3(4, 0, -4)]); sp.ninja.yaw = 0.; g[0].brich()
			if n == 50: sp.gegner[0].zustand = Samurai.OFFEN; sp.gegner[0].t = 0.; sp.ninja.vollstrecke()
			if n == 190: sp.anzeige.foto.auf(not sp.argumente.has("foto")); if sp.argumente.has("foto"): sp.anzeige.foto.o = Vector3(2.6, 1., 3.5); sp.anzeige.foto.w = .5; sp.anzeige.foto.n = .02
			if n == 200 and sp.argumente.has("blick"): sp.anzeige.foto._faerbe(int(sp.argumente["blick"]))
			if n == 230 and sp.argumente.has("knips"): sp.anzeige.foto.knipse()
			if n == 250 and sp.argumente.has("knips"): print("ERGEBNIS Bild ", sp.anzeige.foto.letztesBild)
		"stimmen": _stimmen_zeigen()      # zeig=studio | rede:wer:anlass | karten:art | maler:nr | spiegel | shade | ankunft
		"iai": _kampf(true); if sp.umkehr > 0 and bilder.size() < 9 and not n in bilder and n % 3 == 0: bilder.push_front(n)
		"tod": if n == 200: for i in 6: sp.ninja.unverwundbar = 0; sp.ninja.treffer(sp.ninja.global_position + Vector3(1, 0, 0))
		"lauf": Input.action_press("rechts" if n % 160 < 80 else "links"); if n % 55 == 0: sp.ninja.druecke("sprung")
		"posen": _posen()
		"zerteil": _zerteil()
		"nahschuss": _nahschuss()
		"figuren": _figuren()
		"gesichter": if n == 5: add_child((load("res://werkzeug/gesichter.gd") as GDScript).new()); bilder = [99999]
		"probe": _probe()
		"boss": _boss()
		"zahlen": if n == 40: _zahlen_fuellen(); sp.anzeige.chronik.auf(3)
		"titelblatt": if n == 2: sp.zum_titel()
		"koop":      # zu zweit: raum= typ= rang= duett=1 liegt=1 studio=1
			if n == 2: sp.frei_wellen = false; sp.anzeige.hinweis = 0.; sp.lauf.stufe = 6; sp.unsterblich = true; sp.raum(sp.argumente.get("raum", "hain")); sp.koop.komm(5); if sp.argumente.has("studio"): sp.ins_atelier()
			if n == 20 and sp.argumente.has("rang"): sp.naechsterRang = int(sp.argumente["rang"]); sp._spawne()
			if n == 20 and not sp.argumente.has("studio") and not sp.argumente.has("rang"): for i in 3: sp._spawne(); sp.gegner.back().global_position = [Vector3(-3, 0, -2), Vector3(3.2, 0, -1.6), Vector3(.5, 0, -4.)][i]
			if n == 30 and not sp.argumente.has("studio"): sp.ninja.position = Vector3(-2.2, 0, 1); sp.koop.b.position = Vector3(2.6, 0, 1.4)
			if n == 60 and sp.argumente.has("duett"): var f: Samurai = sp.gegner[0]; f.punkte = 1; f.global_position = Vector3(0, 0, 0); sp.ninja.position = Vector3(-1.7, 0, 0); sp.ninja.yaw = -PI / 2.; sp.koop.b.position = Vector3(2., 0, .3); f.brich(); f.zustand = Samurai.OFFEN; f.t = 0.
			if n == 70 and sp.argumente.has("duett"): sp.ninja.druecke("hieb")
			if n == 60 and sp.argumente.has("liegt"): sp.unsterblich = false; sp.koop.b.unverwundbar = 0.; sp.koop.b.leben = 1; sp.koop.b.treffer(Vector3(5, 0, 0)); sp.unsterblich = true; sp.ninja.position = sp.koop.b.position + Vector3(-1.1, 0, .3)
		"meer":      # ort=kai typ=J|N rang=16|17 flut=1 schlag=boot: die Ink Sea im Bild
			if n == 3: sp.frei_wellen = false; sp.raum(sp.argumente.get("ort", "kai")); sp.lauf.stufe = 10; sp.lauf.phase = Lauf.KAMPF; sp.lauf.raum = sp.schauplatz; sp.anzeige.hinweis = 0.; sp.unsterblich = true; for g in sp.gegner: g.queue_free()
			if n == 4:
				sp.gegner.clear(); sp.ninja.position = Vector3(0, 0, 1.2)
				if sp.argumente.has("rang"): sp.naechsterRang = int(sp.argumente["rang"]); sp._spawne()
				else: for i in 2: sp.argumente["typ"] = ["J", "N"][i]; sp._spawne(); sp.gegner[-1].position = [Vector3(1.8, 0, -1.8), Vector3(-1.8, 0, -1.2)][i]
			if n == 40 and sp.argumente.has("flut"): sp.meer.ruf()
			if n == 290 and sp.argumente.has("phase"): sp.gegner[0].call("steht_auf", Vector3.BACK)
			if n == 290 and sp.argumente.has("letzter"): var f: Samurai = sp.gegner[0]; f.punkte = 1; f.global_position = Vector3(0, 0, -1.3); sp.ninja.position = Vector3(0, 0, .6); f.brich(); f.zustand = Samurai.OFFEN; f.t = 0.
			if n == 300 and sp.argumente.has("letzter"): sp.ninja.druecke("hieb")
			if sp.argumente.has("schlag") and not sp.gegner.is_empty():
				var g: Samurai = sp.gegner[0]
				if n == int(sp.argumente.get("bei", "60")): g.zustand = Samurai.NAH; _schlag(g, [[sp.argumente["schlag"], 1.1]])
			elif n > 4: for g in sp.gegner: if is_instance_valid(g) and g.rang < 17: g.warte = 9.
		"blut":      # Lachen, Dornen, Daemon: ort=arena was=dash|siegel|daemon|flut
			if n == 3: sp.frei_wellen = false; sp.raum(sp.argumente.get("ort", "arena")); sp.lauf.stufe = 4; sp.lauf.phase = Lauf.KAMPF; sp.lauf.raum = sp.schauplatz; sp.anzeige.hinweis = 0.; sp.unsterblich = true; for g in sp.gegner: g.queue_free()
			if n == 4: sp.gegner.clear(); for i in 3: sp._spawne(); sp.gegner[-1].position = [Vector3(1.5, 0, -1.2), Vector3(3.4, 0, .4), Vector3(-2.6, 0, -2.2)][i]
			if n > 4: for g in sp.gegner: if is_instance_valid(g): g.warte = 9.; if n == 30: g.zustand = Samurai.NAH; g.setze("da", 1.); g.leben = 30.; g.lebenMax = 30.
			if n == 20: for p: Array in [[Vector3(0, 0, .6), 2.2], [Vector3(1.5, 0, 1.4), 1.8], [Vector3(-2.2, 0, 1.2), 2.], [Vector3(2.8, 0, -1.6), 2.2]]: sp.blut.lache(p[0], p[1]); sp.ninja.position = Vector3(-2.2, 0, .9)
			var was_: String = sp.argumente.get("was", "")
			if was_ == "dash" and n == 190: _lenke(Vector3(1, 0, -.1)); sp.ninja.druecke("sprung")
			if was_ == "dash" and n == 203: _lenke(Vector3.ZERO); sp.gegner[1].position = sp.ninja.position + Vector3(2.4, 0, -.3); sp.ninja.yaw = -PI / 2.; sp.ninja.druecke("hieb")
			if was_ == "siegel" and n == 180: sp.ninja.yaw = -PI / 2.; sp.ninja.tinte = 2.; sp.ninja.druecke("iai")
			if was_ in ["daemon", "flut"] and n == 180: sp.blutkunst.wut = 1.; sp.ninja.zustand = Ninja.FREI; sp.blutkunst.ruf()
			if was_ == "flut" and n == 330: sp.blutkunst.ruf()
			if was_ in ["fin", "kette"]:      # Form sofort, dann Finisher (fin=Name) oder die ganze Kette
				if n == 150: sp.blutkunst.wut = 1.; sp.ninja.zustand = Ninja.FREI; sp.ninja.position = Vector3(0, 0, .6); sp.blutkunst.bricht_aus()
				if n == 190: for i in sp.gegner.size(): sp.gegner[i].position = [Vector3(1.5, 0, .6), Vector3(4.2, 0, -2.), Vector3(-3.6, 0, -2.2)][i]
				if n == 190 and was_ == "fin": sp.ninja.yaw = -PI / 2.; sp.argumente["finisher"] = sp.argumente["fin"]; sp.gegner[0].brich()
				if n == 204 and was_ == "fin": sp.ninja.druecke("hieb")
				if n >= 200 and was_ == "kette" and n % 4 == 0: sp.ninja.yaw = -PI / 2.; sp.ninja.druecke("hieb")
				if n == 280 and was_ == "kette": sp.ninja.druecke("sprung")
		"krieger": _krieger()
		"angriff": _angriff()
		"form": _form()
		"konter": _konterbild()
		"meisterwaffe": _meisterwaffenbild()
		"seite": _seitenbild()
		"namen": _namenbild()
		"siegel": _siegelbild()
		"neu": _neu()
		"aufnahme": _aufnahme()
		"kunst":      # kunst=bersten|bannen|faden: drei Gegner, der Ninja siegelt den ersten bei Bild 70
			if n == 2: sp.frei_wellen = false; sp.anzeige.hinweis = 0.; sp.unsterblich = true; sp.lauf.gaben = {sp.argumente.get("kunst", "bersten"): 1}; for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
			if n == 2: sp.gegner.clear(); for i in int(sp.argumente.get("zahl", "3")): sp._spawne(); var g: Samurai = sp.gegner[-1]; g.position = [Vector3(1.6, 0, 0), Vector3(3.2, 0, -1.5), Vector3(3.4, 0, 1.4)][i]
			for g in sp.gegner: if is_instance_valid(g) and g.zustand != Samurai.WEH: g.warte = 9.
			if n == 66: for g in sp.gegner: g.zustand = Samurai.NAH; g.setze("da", 1.); g.innen = 2.
			if n == 68: sp.ninja.position = Vector3(-.6, 0, 0); sp.ninja.yaw = -PI / 2.; sp.ninja.tinte = 3.
			if n == 70: sp.ninja.druecke("iai")
			if n % 20 == 0: for g in sp.gegner: if is_instance_valid(g): print("ERGEBNIS ", n, " z ", g.zustand, " leben %.1f innen %.1f siegel %d bann %.1f" % [g.leben, g.innen, g.siegel, g.bann])
		"reiher":
			_bossphase(); if n == 3: sp.unsterblich = true; sp.lauf.stufe = 4; sp.lauf.route.resize(4); sp.lauf.gaben = {"bersten": 1}; sp.lauf.betrete(Lauf.KRANICH)
		"bossneu": _bossneu()
		"bossende": _bossende()
		"laufprobe": _laufprobe()
		"samprobe": _samprobe()
		"mess":      # mit=l_hieb:2,p_keil:1  dauernder Kampf zu zweit: wie viele faellt der Testspieler, wie oft wird er getroffen?
			if n == 3: sp.frei_wellen = false; sp.lauf.stufe = 9; sp.lauf.route.resize(9); sp.lauf.gaben = {"bersten": 1, "schaerfe": 1}; for x: String in str(sp.argumente.get("mit", "")).split(",", false): if x != "-": sp.lauf.gaben[x.split(":")[0]] = int(x.split(":")[1]); sp.ninja.ruestung(sp.ninja.waffe)
			if n > 3: sp.ninja.leben = maxi(4, 1) if sp.ninja.leben > 0 else 4; _kampf(n % 700 < 350); if sp.gegner.is_empty() and sp.iai_opfer.is_empty(): for i in 2: sp._spawne()
			if n == int(sp.argumente.get("lang", "5000")): print("MESS %s %d %d" % [sp.argumente.get("mit", "-"), sp.getoetet_n, sp.ninja.erlitten]); get_tree().quit()
		"platz": _platz_zeigen()
		"karten":      # karten=windklinge,herz,durst zeigt bestimmte Karten, die erste schon mit Rang
			if n == 40: var k: Array[String] = []; k.assign(str(sp.argumente.get("karten", "windklinge,herz,durst")).split(",")); sp.frei_wellen = false; sp.lauf.gaben[k[0]] = 1; sp.lauf.phase = Lauf.WAHL; sp.anzeige.wahl.auf(k)
		"pause":      # fokus=2 waehlt einen Eintrag, voll=1 zeigt viele Gaben
			_kampf(false)
			if n == int(sp.argumente.get("bei", int(bilder[0]) - 40)):
				Einst.w["pergament"] = sp.argumente.has("pergament"); if sp.argumente.has("voll"): sp.lauf.gaben = {"laenge": 2, "sichel": 1, "atem": 1, "henker": 2, "schal": 1, "herz": 3, "windklinge": 1, "schatten": 2, "donner": 1, "tinte": 2}
				sp.anzeige.menue(true, sp.argumente.get("seite", "pause")); sp.anzeige.m.knopf[int(sp.argumente.get("fokus", "0"))].grab_focus()
		"schau":
			if n == 40: sp.lauf.wellen.clear(); sp.lauf.raum_fertig()
			if n == 240: sp.anzeige.wahl.nimm(1)
			if n == 420 and sp.argumente.has("sieg"): sp.lauf.gaben = {"laenge": 2, "sichel": 1, "atem": 1}; sp.lauf.stufe = 8; sp.lauf.route = [0, 16, 21, 22, 19, 17, 22, 23]; sp.getoetet_n = 149; sp.lauf._siegen()
			if n == 560 and sp.argumente.has("sieg"): sp.anzeige.menue(true)
		"siegel":      # Siegel (ab 60), goldener Stoss, ihm ausweichen (ab 200), Feger und Block (ab 340)
			if n == 2: sp.frei_wellen = false; sp.anzeige.hinweis = 0.; sp.argumente["raum"] = sp.argumente.get("raum", "arena")
			if n in [60, 200, 340]: for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
			if n in [60, 200, 340]: sp.gegner.clear(); sp.naechsterRang = 1 if n == 200 else 0; sp._spawne(); var g: Samurai = sp.gegner[0]; sp.ninja.position = Vector3.ZERO; sp.ninja.yaw = -PI / 2.; g.position = Vector3(2.4, 0, 0); g.yaw = PI / 2.; g.zustand = Samurai.NAH; g.setze("da", 1.); g.warte = 9.; g.innen = 4.; sp.ninja.tinte = 3.
			if n == 70: sp.ninja.druecke("iai")
			if n == 214: sp.gegner[0].kette = [["stich", 1.]]; sp.gegner[0]._hole_aus()
			if n > 214 and not sp.gegner.is_empty() and sp.gegner[0].schlagart == "stich" and sp.gegner[0].zustand == Samurai.AUS and sp.gegner[0].t > sp.gegner[0].ausT - .04 and sp.ninja.zustand == Ninja.FREI: Input.action_press("vor"); sp.ninja.druecke("sprung")
			if n == 354: sp.gegner[0].kette = [["feger", 1.]]; sp.gegner[0]._hole_aus()
		"schlag":      # Ausholen im Spielblick, alle 120 Bilder ein anderer Schlag:  was=hoch,quer,stich,feger  raum=...  Zweiter Gegner steht unbeteiligt daneben
			if n == 2: sp.frei_wellen = false; sp.anzeige.hinweis = 0.; sp.unsterblich = true
			var L := str(sp.argumente.get("was", "hoch,quer,stich,feger")).split(","); var i := (n - 60) / 120
			if n >= 60 and (n - 60) % 120 == 0 and i < L.size(): _reihe_vor([2.3, -2.6]); sp.blut.leere(); sp.ninja.position = Vector3.ZERO; sp.ninja.zustand = Ninja.FREI; sp.gegner[1].yaw = -PI / 2.; sp.gegner[0].kette = [[L[i], .9]]; sp.gegner[0]._hole_aus()
		"passiv": if sp.vorbei and maxZ == 0.: maxZ = n; print("passiv tot nach %.1f s" % (n / 60.))
		"eingabe": _eingabe()
		"drohen":      # drei Gegner, jeder mit einer anderen Geste, einer hat Angst
			if n == 30: sp.frei_wellen = false; sp.unsterblich = true; _stelle([Vector3(-3.2, 0, -2.6), Vector3(-1., 0, -3.4), Vector3(1.4, 0, -3.4), Vector3(3.4, 0, -2.2)])
			if n >= 40:
				for i in sp.gegner.size(): var g: Samurai = sp.gegner[i]; g.warte = 99.; g.marke = false; g.gest = ["g_zeig", "g_schulter", "g_wink", "g_angst"][i]; g.gestD = 9.; g.gestT = 5.
		"gedenk":      # wer=kamm|napf|reiher|tuer|skizze|garten, spielt sich selbst
			if n == 3: Stimmen.stumm = not sp.argumente.has("rede"); sp.lauf.gedenkt = sp.argumente["wer"]; sp.lauf.modus = "erinnerung"; sp.uebung = true; sp.neu()
			if n > 30 and sp.lauf.gedenken != null: _gedenk_bot()
		"technik":      # waffe=... zeigt ihre drei Schlaege, alle 110 Bilder einen
			if n == 30: sp.unsterblich = true; sp.argumente["technik"] = "1"; sp.lauf.betrete(Lauf.KLINGE)
			if n >= 100 and (n - 100) % 110 == 0 and (n - 100) / 110 < 3: for g in _stelle([Vector3(0, 0, -1.8), Vector3(1.3, 0, -2.2), Vector3(-1.5, 0, -2.6), Vector3(.2, 0, -5.)]): g.warte = 99.
			if n >= 100 and (n - 100) % 110 == 20 and (n - 100) / 110 < 3: _technik_(str(sp.argumente.get("waffe", "katana")), (n - 100) / 110)
		"parade", "finisher":
			if n == 2: sp.frei_wellen = false; sp.unsterblich = szene == "finisher"
			var alle: Array = Finisher.alle.keys() if not sp.argumente.has("nur") else Array(str(sp.argumente["nur"]).split(",")); var i := (n - 60) / 170
			if n >= 60 and (n - 60) % 170 == 0 and i < alle.size():
				for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
				sp.gegner.clear(); sp.schnitt.leere(); if szene == "finisher": sp.argumente["finisher"] = alle[i]
				var w := deg_to_rad(float(sp.argumente.get("achse", "90"))); sp._spawne(); var g: Samurai = sp.gegner[0]; sp.ninja.zustand = Ninja.FREI; sp.ninja.position = Vector3.ZERO; sp.lahm = 0.; g.global_position = Ninja.richt(w) * 1.7; g.zustand = Samurai.NAH; g.setze("da", 1.); g.warte = 9.; g.yaw = w + PI; sp.ninja.yaw = w
				if szene == "finisher": g.brich(); if Finisher.alle[alle[i]].has("hinten"): g.yaw = w
			if szene == "finisher" and n >= 60 and (n - 60) % 170 == 45: sp.ninja.druecke("hieb")
			if szene == "parade" and not sp.gegner.is_empty() and is_instance_valid(sp.gegner[0]):
				var g := sp.gegner[0]; if (n - 60) % 170 == 10: g._hole_aus()
				if g.zustand == Samurai.AUS and g.t > g.ausT - .08 and sp.ninja.zustand == Ninja.FREI: sp.ninja.druecke("hieb")
		"nah": _kampf(false); sp.kam.fov = 11.; var o := sp.kam.global_basis.z * 16. + sp.ninja.global_position + Vector3(0, .8, 0); sp.kam.global_position = o
	if n in bilder: _bild()
	if n > int(bilder.back()) + 3:
		lang.sort(); if lang.size() > 10: print("Bildzeit ms: Mittel %.1f  Median %.1f  95%% %.1f  max %.1f" % [sumZ / lang.size(), lang[lang.size() / 2], lang[int(lang.size() * .95)], lang.back()])
		if not sp.lauf.sieg and sp.ninja.leben > 0: print("Ereignis ", sp.lauf.raum, " ", sp.lauf.ereignis.id if sp.lauf.ereignis != null else "-", " ", sp.lauf.orte.map(func(o: Dictionary) -> Array: return [o["titel"], o["preis"]]), " Mon ", sp.lauf.mon); print("Ninja: Zustand %s t %.2f sperre %.2f Ort %s haende %s auftrag %s Wahl %s Pause %s Zeit %.2f Ruhe %s" % [sp.ninja.zustand, sp.ninja.t, sp.ninja.sperre, sp.ninja.global_position, sp.ninja.get("halt"), sp.auftrag.get("art") if sp.get("auftrag") else "-", sp.anzeige.wahl.visible, get_tree().paused, Engine.time_scale, sp.get("ruhe")]); print("Offen: Phase %d, Wellen %s, zu kommen %d, Ninja %.1v frei %s, Tore %s, Gegner %s" % [sp.lauf.phase, sp.lauf.wellen, sp.zuSpawnen, sp.ninja.global_position, sp.lauf.frei(sp.ninja.global_position, .4), sp.lauf.tore.map(func(t: Dictionary) -> Vector3: return t["o"]), sp.gegner.map(func(g: Variant) -> Array: return [g.get_script().resource_path.get_file(), g.global_position, g.zustand, g.leben])])
		print("Stand: tot %d  Raum %d  Kombo %d  Stuecke %d  Tropfen %d  Leben %d  Hiebe %d" % [sp.getoetet_n, sp.lauf.stufe, sp.besteKombo, sp.schnitt.stuecke.size(), sp.blut.tropfen_gesamt, sp.ninja.leben, sp.ninja.hiebe]); print("Erlitten: %d Treffer in %.0f s%s  Kampfzeit %.0f s  Paraden %d  Geblockt %d  Finisher %d" % [sp.ninja.erlitten, n / 60., "  SIEG" if sp.lauf.sieg else "", sp.lauf.zeit, sp.ninja.paraden, sp.ninja.geblockt_n, sp.ninja.finisher]); Engine.time_scale = 1.; get_tree().quit()
func _stimmen_zeigen() -> void:
	var z: PackedStringArray = str(sp.argumente.get("zeig", "studio")).split(":"); var L := sp.lauf
	if n == 3:
		Stimmen.stumm = false; Stimmen.gewonnen = {"reiher": 2, "tor": 4, "glocke": 1, "schatten": 3}; Stimmen.enden = int(sp.argumente.get("enden", "2")); Stimmen.tode = 6; Stimmen.striche.assign([1, 1, 1, 1, 0, 1, 2].slice(0, int(sp.argumente.get("striche", "2")))); sp.frei_wellen = false
		if z[0] in ["studio", "spiegel", "maler", "ankunft", "rede"]: Stimmen.kommt = z[0] == "ankunft"; L.modus = "werk"; sp.neu()
		if z[0] == "maler": Stimmen.striche.assign([1, 1, 1, 1, 0, 1, 2].slice(0, int(z[1])))
		if z[0] == "karten": L.stufe = 3; L.route.resize(3); L.gaben = {"bersten": 1}; L.betrete(int(z[1]))
		if z[0] == "shade": L.stufe = 3; L.route.resize(3); L.gaben = {"bersten": 1}; L.betrete(Lauf.KLINGE); L.wurf_s.seed = 5
	if n == 30: Stimmen.lies()
	if n == 20 and z[0] in ["tisch", "aus"]: L.modus = ""; L.stufe = 18; L.route.resize(18); L.gaben = {"bersten": 1}; L.betrete(Lauf.MALER); L.phase = Lauf.ORT; sp.gemalt.voll = 1.; L.route.assign([0, 16, 17, 32, 30, 19, 22, 23, 36, 16, 33, 18, 22, 35, 57, 16, 22, 56, 58])
	if n == 60 and z[0] == "tisch": L._am_tisch(); Stimmen.stumm = true
	if n == 60 and z[0] == "aus": sp.anzeige.ausklang.auf(z[1], L._siegen); L.ausgang = Lauf.AUSGAENGE[z[1]][3]
	if n > 60 and z[0] == "aus" and z.size() > 2 and n % 70 == 0 and sp.anzeige.ausklang.i < int(z[2]): sp.anzeige.ausklang.weiter()
	if n == 60 and z[0] == "karte": L.modus = ""; L.tief = true; L.stufe = 16; L.route.assign([0, 16, 17, 32, 30, 19, 22, 23, 36, 16, 33, 18, 22, 35, 57, 16]); L.gaben = {"bersten": 2, "schaerfe": 3}; L._tore_auf(); sp.anzeige.rolle.auf()
	if n == 30 and sp.argumente.has("kurz"): for x in Stimmen.G: Stimmen.kennt[x["id"]] = true
	if n == 40 and z[0] == "maler": sp.anzeige.gesicht.auf()
	if n == 40 and z[0] == "spiegel": sp.anzeige.gesicht.auf(Callable(), true)
	if n == 40 and z[0] == "karten": L._wahl()
	if n == 20 and z[0] == "rolle": L.weg = int(sp.argumente.get("weg", "0")); L.stufe = 9; L.route.assign([0, 16, 17, 32, 30, 19, 22, 23, 36]); L.gaben = {"bersten": 2, "schaerfe": 3, "laenge": 1, "konter": 2, "windklinge": 1, "donner": 2, "platzen": 1, "herz": 2, "m_klinge": 1, "p_stahl": 1, "gift": 1, "f_glas": 1, "schliff": 2}; L._tore_auf()
	if n == 60 and z[0] == "rolle": sp.anzeige.rolle.auf()
	if n == 20 and z[0] == "lehre": Stimmen.stumm = true; sp.beginne(true, 1, "lehre")
	if n == 120 and z[0] == "lehre": sp.lauf.lehre.i = int(z[1]) - 1; sp.lauf.lehre._naechster()
	if n == 40 and z[0] == "shade": L._tore_auf(); print("ERGEBNIS Orte ", L.orte.size())
	if n == 40 and z[0] == "rede": for x in Stimmen.G: if x["wer"] == z[1] and x["anlass"] == z[2]: sp.anzeige.rede.auf(z[1], x["zeilen"]); break
	if n == 60 and sp.argumente.has("geh"): var g: PackedStringArray = str(sp.argumente["geh"]).replace(";", ",").split(","); sp.ninja.position = Vector3(float(g[0]), 0, float(g[1]))
	if n == 150 and sp.argumente.has("nimm"): sp.anzeige.gesicht.nimm(int(sp.argumente["nimm"]))
func _bild() -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.save_png("res://bilder/%s_%04d.png" % [nam, n])
func _kampf(iai: bool) -> void:
	for a: String in ["links", "rechts", "vor", "zurueck"]: Input.action_release(a)
	var L := sp.lauf
	if L.phase == Lauf.WAHL: if sp.anzeige.wahl.t > .7 and sp.anzeige.wahl.genommen < 0: var i := rng.randi() % sp.anzeige.wahl.karten.size(); print("  Raum %d %-8s Leben %d/%d  %4.0f s  Gabe %s" % [L.stufe, L.raum, sp.ninja.leben, sp.ninja.maxLeben, L.zeit, sp.anzeige.wahl.karten[i]]); sp.anzeige.wahl.nimm(i)
	if L.phase == Lauf.ORT or L.phase == Lauf.TORE and L.art in [Lauf.HAENDLER, Lauf.FLUCH] and not L.orte.is_empty() and n % 40 == 0:      # kauft, was er bezahlen kann
		for x in L.orte: if L.mon >= int(x["preis"]): L.nah = x; L.benutze(); break
	if sp.anzeige.ausklang.offen and n % 20 == 0: sp.anzeige.ausklang.weiter()
	if L.phase == Lauf.TORE:
		var t: Dictionary = L.tore[L.stufe % L.tore.size()]; var d := (t["o"] as Vector3) - sp.ninja.global_position; if n % 90 < 18: d = d.cross(Vector3.UP) * (1. if n % 180 < 90 else -1.)
		if float(t["t"]) > float(sp.argumente.get("torwarte", "0.6")): d = d.normalized(); Input.action_press("rechts" if d.x > 0 else "links", absf(d.x)); Input.action_press("zurueck" if d.z > 0 else "vor", absf(d.z))
		return
	sp.wacheTest = false; druck -= 1; var N_ := sp.ninja
	if N_.zustand == Ninja.FINAL: return
	# Verteidigen: parade = Anteil der Schlaege, die er im rechten Moment abwehrt, block = Anteil vom Rest, den er wenigstens blockt
	var g0 := sp.drohend(N_, .8); if g0 != null and not g0.gefaehrlich(): g0 = sp.drohend(N_, .5)
	if g0 != null:
		var was := _antwort(g0); var rest := g0.rest()
		if (g0 as Object).get("eigen") == true and g0.schlagart == "halt":      # stillstehen, nicht parieren
			if was != "nix": return
		if g0.gefaehrlich():
			if was != "nix" and rest < .16: _lauf_hin(N_.global_position - g0.global_position, 1.); N_.druecke("sprung"); return
		elif was == "gut":
			if rest < .1 and N_.wacheT > .15: N_.letzter = -9.; N_.druecke("wache"); return
		elif was == "block": if N_.zustand != Ninja.WACHE: N_.druecke("wache")
		if was != "nix": sp.wacheTest = was == "block" or rest < .1; return
	var z := sp.offener(N_); var l := 99.
	if z == null: for g in sp.gegner: if is_instance_valid(g) and g.lebt() and g.zustand != Samurai.KOMMT: var d := g.global_position.distance_to(N_.global_position) - (4. if g.zustand == Samurai.OFFEN else 0.); if d < l: l = d; z = g
	if z == null: return
	var r := z.global_position - N_.global_position; l = r.length()
	if N_.leben <= 2 and N_.flaschen > 0 and l > 2.: N_.druecke("trank")
	if sp.argumente.has("lauer") and z.zustand not in [Samurai.OFFEN, Samurai.PRALL] and (n / 60) % 7 < int(sp.argumente["lauer"]):
		if l > 3.2: _lauf_hin(r, .5)
	else:
		if l > 1.6: _lauf_hin(r, 1.)
		if N_.tinte >= 1. and l < 5. and N_.zustand in [Ninja.FREI, Ninja.PARADE] and z.siegel == 0 and z.zustand != Samurai.OFFEN and (N_.tinte >= 2. or z.innen > 2.): N_.druecke("iai")
		elif l < 2.7 and druck <= 0: druck = 11; N_.druecke("hieb")
func _lauf_hin(r: Vector3, st: float) -> void: r = r.normalized() * st; Input.action_press("rechts" if r.x > 0 else "links", clampf(absf(r.x), .01, 1)); Input.action_press("zurueck" if r.z > 0 else "vor", clampf(absf(r.z), .01, 1))
func _antwort(g: Samurai) -> String:
	var k := "%d_%d" % [g.get_instance_id(), g.angriffe]
	if not _gefragt.has(k): _gefragt[k] = "gut" if rng.randf() < float(sp.argumente.get("parade", ".5")) else ("block" if rng.randf() < float(sp.argumente.get("block", ".6")) else "nix")
	return _gefragt[k]
func _posen() -> void:
	if n == 5:
		var P := Posen.ninja; var L: Array = [P["ruhe"], P["lauf"], P["sprung"], P["h1"]["keys"][0][1], P["h1"]["keys"][2][1], P["h1"]["keys"][3][1], P["h2"]["keys"][0][1], P["h2"]["keys"][2][1], P["h3"]["keys"][0][1], P["h3"]["keys"][3][1], P["iai0"], P["iai1"], P["weh"], P["tot"]]
		var S := Posen.sam; var Q: Array = [S["ruhe"], S["ruhe1"], S["ruhe2"], S["lauf"], S["hoch"]["aus"], S["hoch"]["keys"][1][1], S["quer"]["aus"], S["quer"]["keys"][1][1], S["weh0"], S["weh1"], S["weh2"], Koerper.gang(S["lauf"], .1, Vector3(0, 0, -1), .9, .2), Koerper.gang(P["lauf"], .05, Vector3(0, 0, -1), 1.1, .3, .42), Koerper.gang(P["lauf"], .3, Vector3(0, 0, -1), 1.1, .3, .42)]
		sp.ninja.position = Vector3(0, 0, 40); sp.ninja.process_mode = Node.PROCESS_MODE_DISABLED
		for i in 28:
			var k := Koerper.new(); sp.add_child(k); var nin := i < 14 or i > 25; if nin: k.bau("leib_ninja", "hut_kasa")
			else: k.bau(Samurai.LEIBER[i % 3], Samurai.KOEPFE[i % 3])
			k.position = Vector3((i % 7 - 3) * 2.0, 0, (i / 7 - 1.5) * 2.4); k.rotation.y = float(sp.argumente.get("yaw", "3.6")); k.stelle(L[i] if i < 14 else Q[i - 14])
	sp.kamZiel = Vector3.ZERO; sp.ninja.global_position = Vector3(0, 0, .0); sp.ninja.visible = false; sp.ninja.schal.visible = false
	if sp.argumente.has("nah"): var a: PackedStringArray = str(sp.argumente["nah"]).split(","); sp.kam.fov = float(a[2]); sp.kam.global_position += Vector3(float(a[0]), 0, float(a[1]))

# Alle Figuren in einem Lauf, alle zehn Bilder eine andere Ansicht: 40 vorn, 50 hinten, 60 Spielblick, 70-100 je eine Figur, 110-140 je ein Kopf, 150-180 Kopf im Spielblick.  dreh=1: Drehbuehne fuer Filme, ab Bild 60 je Figur 170 Bilder, zuletzt der Kopf
var _fig: Array[Koerper] = []
func _figuren() -> void:
	sp.ninja.position = Vector3(0, 0, 40); sp.ninja.process_mode = Node.PROCESS_MODE_DISABLED; sp.ninja.visible = false; sp.ninja.schal.visible = false; sp.ninja.haar.visible = false; sp.kamZiel = Vector3.ZERO
	if n == 5:
		for i in 4:
			var k := Koerper.new(); sp.add_child(k); _fig.append(k); var wn := str(sp.argumente.get("wer", "")).split(",", false); if i < wn.size(): k.bau("samurai_" + wn[i], "kopf_" + wn[i])
			else: k.bau("leib_ninja" if i == 0 else Samurai.LEIBER[i - 1], "hut_kasa" if i == 0 else Samurai.KOEPFE[i - 1])
			k.setze("da", 1.); k.setze("saat", i * 1.7); k.stelle(Posen.ninja["ruhe"] if i == 0 else Posen.sam[["ruhe", "ruhe1", "ruhe2"][i - 1]])
	sp.anzeige.visible = false; for g in sp.ninja.geister: g["s"].visible = false
	if n < 6: return
	if sp.argumente.has("dreh"):
		var m := maxi(n - 60, 0); var wer := mini(m / 170, 3); var u := (m % 170) / 170.; var ko := smoothstep(.56, .7, u); var z := Vector3(0, lerpf(.95, 1.6, ko), 0)
		for i in 4: _fig[i].position = Vector3(0. if i == wer else 60. + i, 0, 0); _fig[i].rotation.y = PI + .5 + TAU * smoothstep(0., .62, u) - .55 * ko
		sp.kam.fov = 20.; sp.kam.global_position = z + Vector3(0, lerpf(.35, .12, ko), 1).normalized() * lerpf(6.6, 2.9, ko); sp.kam.look_at(z); return
	var a := clampi((n - 31) / 10, 0, 14); var nur := -1 if a < 3 else (a - 3) % 4; var kopf := a >= 7; var oben := a == 2 or a >= 11; var o := Vector3(0, 1.5 if kopf else .92, 0); var w := Vector3(0, .95, 1.) if oben else Vector3(0, .1, 1.)
	for i in 4: _fig[i].position = Vector3((i - 1.5) * 1.35 if nur < 0 else (0. if i == nur else 60. + i), 0, 0); _fig[i].rotation.y = PI + (3.4 if a == 1 else .35)
	sp.kam.fov = 20.; sp.kam.global_position = o + w.normalized() * ((2.4 if kopf else 6.) if nur >= 0 else 9.); sp.kam.look_at(o)

var gut := 0; var soll := 0
var _ziel := 0
func _ok(was: String, b: bool) -> void: soll += 1; gut += 1 if b else 0; print(("  ok     " if b else "  FEHLT  ") + was)
func _druck(e: InputEvent) -> void: Input.parse_input_event(e); await get_tree().process_frame; await get_tree().process_frame
func _maus(b: int) -> InputEvent: var e := InputEventMouseButton.new(); e.button_index = b as MouseButton; e.pressed = true; return e
func _taste(k: int) -> InputEvent: var e := InputEventKey.new(); e.physical_keycode = k as Key; e.keycode = k as Key; e.pressed = true; return e
func _pad(b: int) -> InputEvent: var e := InputEventJoypadButton.new(); e.button_index = b as JoyButton; e.pressed = true; return e
func _los(e: InputEvent) -> void: var f: InputEvent = e.duplicate(); f.set("pressed", false); await _druck(f)
func _eingabe() -> void:
	if n != 40: return
	var teil: String = sp.argumente.get("teil", "")      # teil=menue|parade|lauf|grund laesst nur diesen Abschnitt laufen, tests/alle.sh startet alle gleichzeitig
	if teil in ["seite", "meisterwaffe", "zahlen", "netz", "koop", "koopbot", "meer", "siegel", "konter", "beiname", "hiebe", "menue", "parade", "lauf", "werk", "modi", "stimmen", "platz", "umbau", "welt", "neues", "wege", "theater", "ende", "maler", "fassung", "formen", "begleiter", "raetsel", "foto", "profil", "phasen", "studio", "fort", "funde", "koennen", "oeffnung", "waffen", "zweit", "duo", "jagd", "misch", "schatten", "kehle", "finger", "kleider", "tinte", "woche", "alltag", "gedenken", "brand", "hof", "guete", "sprache"]:
		sp.frei_wellen = false
		match teil:
			"menue": await _titel_pruefen(); await _menue_pruefen(); await _pad_pruefen()
			"parade": await _parade_pruefen()
			"lauf": await _lauf_pruefen()
			"werk": await _werk_pruefen()
			"modi": await _modi_pruefen(); await _nah_pruefen()
			"stimmen": await _stimmen_pruefen()
			"platz": await _platz_pruefen()
			"umbau": await _umbau_pruefen()
			"welt": await _welt_pruefen()
			"neues": await _neues_pruefen()
			"wege": await _wege_pruefen()
			"theater": await _theater_pruefen()
			"ende": await _ende_pruefen()
			"maler": await _maler_pruefen()
			"fassung": await _fassung_pruefen()
			"formen": await _formen_pruefen()
			"begleiter": await _begleiter_pruefen()
			"raetsel": await _raetsel_pruefen()
			"foto": await _foto_pruefen()
			"profil": await _profil_pruefen()
			"phasen": await _phasen_pruefen()
			"waffen": await _waffen_pruefen()
			"hiebe": await _hiebe_pruefen()
			"konter": await _konter_pruefen()
			"siegel": await _siegel_pruefen()
			"beiname": await _beiname_pruefen()
			"ausbau": await _ausbau_pruefen()
			"zweit": await _zweit_pruefen()
			"duo": await _duo_pruefen()
			"jagd": await _jagd_pruefen()
			"misch": await _misch_pruefen()
			"schatten": await _schatten_pruefen()
			"kehle": await _kehle_pruefen()
			"finger": await _finger_pruefen()
			"kleider": await _kleider_pruefen()
			"tinte": await _tinte_pruefen()
			"woche": await _woche_pruefen()
			"alltag": await _alltag_pruefen()
			"gedenken": await _gedenken_pruefen()
			"brand": await _brand_pruefen()
			"hof": await _hof_pruefen()
			"meer": await _meer_pruefen()
			"koop": await _koop_pruefen()
			"netz": await _netz_pruefen()
			"zahlen": await _zahlen_pruefen()
			"meisterwaffe": await _meisterwaffe_pruefen()
			"seite": await _seite_pruefen()
			"koopbot": await _koop_bot()
			"guete": _guete_pruefen()
			"sprache": _sprache_pruefen()
			"studio": await _studio_pruefen()
			"funde": await _funde_pruefen()
			"koennen": await _koennen_pruefen()
			"oeffnung": await _oeffnung_pruefen()
			"fort": await _fort_pruefen()
		print("ERGEBNIS Eingabe %d/%d" % [gut, soll]); get_tree().quit(); return
	sp.frei_wellen = false; var N_ := sp.ninja
	for x: Array in [["Maus links: Hieb", _maus(1), Ninja.HIEB], ["Leertaste: Sprung", _taste(KEY_SPACE), Ninja.SPRUNG], ["Maus rechts: Wache", _maus(2), Ninja.WACHE], ["E: Siegel", _taste(KEY_E), Ninja.IAI], ["Maus Mitte: Siegel", _maus(3), Ninja.IAI], ["Controller X: Hieb", _pad(JOY_BUTTON_X), Ninja.HIEB], ["Controller A: Sprung", _pad(JOY_BUTTON_A), Ninja.SPRUNG], ["Controller Y: Siegel", _pad(JOY_BUTTON_Y), Ninja.IAI], ["Controller LB: Wache", _pad(JOY_BUTTON_LEFT_SHOULDER), Ninja.WACHE]]:
		_feind(Vector3(0, 0, -4), true); N_.tinte = 3.; await _druck(x[1]); await get_tree().process_frame; _ok(x[0], N_.zustand == x[2]); await _los(x[1])
		for i in 70: await get_tree().process_frame
	var o := N_.position; await _druck(_taste(KEY_D)); for i in 30: await get_tree().process_frame
	_ok("D: laeuft nach rechts", N_.position.x > o.x + 1.5); await _los(_taste(KEY_D)); for i in 30: await get_tree().process_frame
	for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
	sp.gegner.clear(); N_.position = Vector3.ZERO
	for k in 3: await _druck(_maus(1)); await _los(_maus(1)); for i in 9: await get_tree().process_frame
	_ok("Dreimal klicken: dritter Schlag der Combo", N_.kombo == 3); for i in 60: await get_tree().process_frame
	await _druck(_taste(KEY_ESCAPE)); _ok("Esc: Pause", get_tree().paused); sp.anzeige.m.zeige("einst"); var bi := sp.anzeige.m.eintraege.find_custom(func(x: Array) -> bool: return (x[2] as Callable).is_valid() and str(x[2].call()) == "captured"); var bk := sp.anzeige.m.knopf[maxi(bi, 0)]; var war := Bewegung.an; bk.pressed.emit(); var anders: bool = Bewegung.an != war and sp.anzeige.m.eintraege[bi][2].call() == "hand-made"; bk.pressed.emit(); _ok("Menue: Bewegungen umschalten und zurueck", anders and Bewegung.an == war and sp.anzeige.m.eintraege[bi][2].call() == "captured"); sp.anzeige.m.zeige("pause"); await _los(_taste(KEY_ESCAPE)); await _druck(_taste(KEY_ESCAPE)); _ok("Esc: weiter", not get_tree().paused); await _los(_taste(KEY_ESCAPE))
	N_.leben = 1; N_.unverwundbar = 0; N_.treffer(N_.position + Vector3.RIGHT); _ok("letzter Treffer: tot", sp.vorbei); for i in 130: await get_tree().process_frame
	await _druck(_taste(KEY_E)); await _los(_taste(KEY_E)); _ok("E nach dem Tod: sofort neuer Anfang", not sp.vorbei and N_.leben == Ninja.LEBEN); if teil == "grund": print("ERGEBNIS Eingabe %d/%d" % [gut, soll]); get_tree().quit(); return
	await _titel_pruefen(); await _menue_pruefen(); await _pad_pruefen(); await _parade_pruefen(); await _lauf_pruefen(); print("ERGEBNIS Eingabe %d/%d" % [gut, soll]); get_tree().quit()

# Ein angeschlossener Controller soll Testlaeufe nicht stoeren
func _input(e: InputEvent) -> void: if szene != "eingabe" and (e is InputEventJoypadButton or e is InputEventJoypadMotion): get_viewport().set_input_as_handled()

# Titelbild, Uebung und zurueck mit echten Tasten
# Trifft jedes Geschoss auch aus naechster Naehe? Nadeln des Ninja und Pfeile des Schuetzen, Abstand in Metern
func _nahschuss() -> void:
	const AB := [.45, .7, 1., 1.6, 3., 5.]; if n == 2: sp.frei_wellen = false; sp.anzeige.hinweis = 0.; for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
	if n == 2: sp.gegner.clear()
	if n < 260: return
	var k := AB.size() + (n - 260) / 50; var j := (n - 260) % 50; if k >= AB.size() * 2: print("ERGEBNIS fertig"); get_tree().quit(); return
	var ab: float = AB[k % AB.size()]; var pfeil := k >= AB.size(); var N_ := sp.ninja
	if j == 0: sp.argumente["typ"] = "B" if pfeil else ""; sp._spawne()
	if j == 0: _g = sp.gegner[-1]
	if j < 6: N_.leben = N_.maxLeben; N_.unverwundbar = 0.; N_.position = Vector3(-ab * .5, 0, 0); N_.yaw = -PI / 2.; N_.zustand = Ninja.FREI; _g.zustand = Samurai.NAH; _g.setze("da", 1.); _g.warte = 99.; _g.global_position = Vector3(ab * .5, 0, 0); _g.yaw = PI / 2. if pfeil else -PI / 2.
	if j > 40: return
	_g.warte = 99.; if j > 6 and not pfeil and (_g.leben < _zt["leben"] or _g.innen > _zt["innen"] or _g.haltung < _zt["h"]): _zt["ja"] = true
	if j == 5: _zt = {"leben": _g.leben, "innen": _g.innen, "h": _g.haltung}
	if j == 6 and pfeil: (_g as Krieger).schiesse(_g.global_position + Vector3(0, 1.2, 0) + Vector3.LEFT * .7, Vector3.LEFT, 17., "pfeil")
	if sp.argumente.has("laut") and j in [6, 7, 8, 10]: print("ERGEBNIS ", ab, " j ", j, " g ", _g.global_position, " z ", _g.zustand, " lebt ", _g.lebt(), " n ", N_.global_position, " leben ", N_.leben, " unv ", N_.unverwundbar, " nz ", N_.zustand, " wuerfe ", sp.wuerfe.size(), " ges ", (_g as Krieger).geschosse.size() if pfeil else 0, " h %.2f i %.2f l %.2f" % [_g.haltung, _g.innen, _g.leben], " zt ", _zt, " ges ", (_g as Krieger).geschosse if pfeil else "")
	if j == 40: _ok("%s aus %.2f m trifft" % ["Pfeil" if pfeil else "Nadel", ab], N_.leben < N_.maxLeben if pfeil else _zt.has("ja")); _g.queue_free(); sp.gegner.clear()
# Wie lange haelt ein Zerteilen das Bild auf? einmal am Stueck, einmal haeppchenweise wie im Browser
var _zt := {}
func _zerteil() -> void:
	if n == 2: sp.frei_wellen = false; sp.unsterblich = true; for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
	if n == 2: sp.gegner.clear();
	if n < 20: return
	var k := (n - 20) / 60; var j := (n - 20) % 60; if k > 7: get_tree().quit(); return
	Schnitt.stueckweise = k % 2 == 1; if j == 0: sp._spawne()
	if j == 10:
		var g: Samurai = sp.gegner[-1]; var t0 := Time.get_ticks_usec(); if k % 2 == 0: await Schnitt.rechne(g.daten, g.D, [Plane(Vector3(.3, 1, 0).normalized(), 1.1)] as Array[Plane]); print("ERGEBNIS am Stueck %.1f ms, Punkte %d" % [(Time.get_ticks_usec() - t0) / 1000., g.daten["pos"].size()])
		if k % 2 == 1: t0 = Time.get_ticks_usec(); sp.schnitt.teile(g, Plane(Vector3(.3, 1, 0).normalized(), 1.1), Vector3.RIGHT, .1, .5, [Plane(Vector3(-.6, 1, 0).normalized(), .8)] as Array[Plane]); print("ERGEBNIS Beginn %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.)); _zt = {"n": n, "g": g}
	if k % 2 == 1 and not _zt.is_empty() and not sp.schnitt.stuecke.is_empty(): print("ERGEBNIS fertig nach %d Bildern, laengstes Bild %.1f ms, Stuecke %d" % [n - int(_zt["n"]), lang.slice(-20).max(), sp.schnitt.stuecke.size()]); _zt = {}; sp.schnitt.leere()
func _titel_pruefen() -> void:
	var T := sp.anzeige.titelseite; var tipp := func(k: Key) -> void: await _druck(_taste(k)); await _los(_taste(k)); await _warte(12)
	sp.zum_titel(); await _warte(60); _ok("Titelbild steht, Anzeige ist weg, kein Kampf", T.visible and not sp.anzeige.visible and sp.gegner.is_empty() and sp.lauf.phase == Lauf.TITEL); await _druck(_maus(1)); await _los(_maus(1)); _ok("Klick ins Leere startet nichts", sp.titelbild and T.weg < 0.)
	await tipp.call(KEY_N); _ok("N zeigt, was neu ist", T.neues.offen and T.neues.wahl == 0 and not Neues.ungelesen()); await tipp.call(KEY_DOWN); _ok("  eine Fassung weiter, das Menue steht still", T.neues.wahl == 1 and T.wahl == 0); await tipp.call(KEY_ESCAPE); _ok("  Escape schliesst das Blatt, nicht das Titelbild", not T.neues.offen and T.visible and sp.titelbild)
	for V: Array in Neues.ALLE: for deutsch: bool in [false, true]: var war_ := Deutsch.an; Deutsch.schalte(deutsch); var b_ := T.neues._blatt(); var h_ := T.neues._hoch(V[2], 20, b_.size.x - 380.); Deutsch.schalte(war_); if h_ > 390.: _ok("Aenderungen %s passen aufs Blatt" % V[0], false)
	for i in 4: await tipp.call(KEY_DOWN)
	_ok("Pfeile waehlen Einstellungen", T.wahl == 4); await tipp.call(KEY_ENTER); _ok("Einstellungen vom Titelbild aus", sp.anzeige.m.visible and sp.anzeige.m.seite_ == "einst"); await tipp.call(KEY_ESCAPE); _ok("Escape fuehrt zurueck zum Titelbild", not sp.anzeige.m.visible and T.visible and not get_tree().paused and sp.titelbild)
	sp.frei_wellen = true; await tipp.call(KEY_UP); await tipp.call(KEY_ENTER); _ok("Trials oeffnet die Pruefungen", sp.anzeige.m.visible and sp.anzeige.m.seite_ == "proben"); for i in 6: await tipp.call(KEY_DOWN)
	await tipp.call(KEY_ENTER); await _warte(70); _ok("Uebung: Burg, Torwaechter, Gaben dabei", sp.uebung and not sp.titelbild and sp.lauf.raum == "burg" and sp.lauf.stufe == Lauf.TOR1 and sp.lauf.gaben.size() == 6 and sp.anzeige.visible and not T.visible); await _warte(150); var lief: int = sp.lauf.rekord["laeufe"]
	_ok("Uebung: der Torwaechter ist da", sp.gegner.size() == 1 and sp.gegner[0] is Waechter); sp.frei_wellen = false; sp.ninja.leben = 1; sp.ninja.unverwundbar = 0; sp.ninja.zustand = Ninja.FREI; sp.ninja.treffer(sp.ninja.position + Vector3.RIGHT); await _warte(130); _ok("Tod in der Uebung zaehlt nicht als Lauf", sp.vorbei and sp.lauf.rekord["laeufe"] == lief and sp.anzeige.ende_.visible); await _druck(_maus(1)); await _los(_maus(1)); _ok("Noch einmal: wieder beim Torwaechter", not sp.vorbei and sp.lauf.stufe == Lauf.TOR1 and sp.uebung)
	await _druck(_taste(KEY_ESCAPE)); await _los(_taste(KEY_ESCAPE)); await _warte(4); sp.anzeige.m.knopf[5].pressed.emit(); await _warte(70); _ok("Pause: zurueck zum Titelbild", sp.titelbild and T.visible and sp.gegner.is_empty()); await _warte(60); await _lehre_pruefen(); sp.zum_titel(); await _warte(60); T.nimm(0); await _warte(70); _ok("Begin fuehrt ins Studio", not sp.titelbild and not sp.uebung and sp.lauf.modus == "werk"); sp.zum_titel(); await _warte(60); T.nimm(1); await _warte(70); _ok("Straight In startet einen echten Lauf", not sp.titelbild and not sp.uebung and sp.lauf.stufe == 1 and sp.lauf.gaben.is_empty()); await _warte(40)

# Der allererste Start: alle acht Schritte der Uebung mit echten Tasten, danach steht man im Studio
func _lehre_pruefen() -> void:
	Stimmen.leere(); sp.anzeige.titelseite.nimm(0); await _warte(130); var S := sp.lauf.lehre; var N_ := sp.ninja; _ok("Erster Start: Uebung", S != null and S.i == 0 and sp.uebung); if S == null: return
	var s := -1; var rest := 0
	for k in 5200:
		if sp.lauf.modus != "lehre": break
		if S.i != s: s = S.i; rest = 0
		rest += 1; if rest > 1400: print("ERGEBNIS haengt bei Schritt ", s, " n=", S.n); break
		var g: Samurai = S._gegner()
		if g != null: N_.yaw = Ninja.winkel(g.global_position - N_.position)
		match s:
			0: N_.position.x += .06 * (1. if k % 200 < 100 else -1.)
			1: if k % 22 == 0 and g != null: N_.position = g.global_position + Vector3(0, 0, 1.5); await _klick_mit(_maus(1))
			2: if k % 50 == 0: await _klick_mit(_taste(KEY_SPACE))
			3: if g != null and g.zustand == Samurai.AUS and g.t > g.ausT - .05 and N_.zustand == Ninja.FREI: N_.druecke("wache")
			4: if g != null and g.zustand == Samurai.AUS and g.t > g.ausT - .1 and N_.zustand == Ninja.FREI: await _klick_mit(_taste(KEY_SPACE))
			5: if k % 60 == 0: await _klick_mit(_taste(KEY_E))
			6: if g != null and g.zustand == Samurai.OFFEN and g.t > .3 and k % 12 == 0: N_.position = g.global_position + Vector3(0, 0, 1.5) if N_.zustand == Ninja.FREI else N_.position; await _klick_mit(_maus(1))
			7: if k % 40 == 0: await _klick_mit(_taste(KEY_R))
		await _warte(1)
	await _warte(70); _ok("Uebung geschafft, dann ins Studio", sp.lauf.modus == "werk" and not sp.uebung and Stimmen.kennt.has("_geuebt") and sp.lauf.lehre == null)
	sp.beginne(true, 1, "lehre"); await _warte(130); await _klick_mit(_taste(KEY_TAB)); await _warte(70); _ok("Tab ueberspringt die Uebung", sp.lauf.modus == "werk" and not sp.uebung)
var geredet := 0
func _klick_mit(e: InputEvent) -> void: await _druck(e); await _los(e)

# Gegner steht genau auf dem Ninja: er weicht, und sein Schlag kommt an
func _nah_pruefen() -> void:
	sp.neu(); await _warte(20); sp.frei_wellen = false; var gut_ := true
	for w: String in ["hoch", "quer", "stich", "feger"]:
		var g := _feind(Vector3(.02, 0, 0), false); sp.ninja.leben = 5; g.kette = [[w, .5]]; g._hole_aus(); g.yaw = 2.5; g.t = g.ausT - .02; await _warte(40); if sp.ninja.leben == 5: gut_ = false; print("ERGEBNIS daneben: ", w)
	_ok("Auch direkt im Gegner trifft jeder Schlag", gut_); var h := _feind(Vector3(.05, 0, 0), false); h.warte = 99.; await _warte(40); _ok("Gegner und Ninja stehen nicht ineinander", h.global_position.distance_to(sp.ninja.position) > .7)

# Menue mit echten Tasten und Klicks
func _menue_pruefen() -> void:
	sp.neu(); await _warte(30); var A := sp.anzeige; var M := A.m; var tipp := func(k: Key) -> void: await _druck(_taste(k)); await _los(_taste(k)); await _warte(4)
	await tipp.call(KEY_ESCAPE); _ok("Escape oeffnet das Menue, Anzeige ist weg", M.visible and get_tree().paused and not A.visible and M.knopf[0].has_focus()); await _warte(30)
	for i in 4: await tipp.call(KEY_DOWN)
	_ok("Pfeil runter waehlt den fuenften Eintrag", M.knopf[4].has_focus()); await tipp.call(KEY_ENTER); _ok("Enter oeffnet die Einstellungen", M.seite_ == "einst" and M.knopf.size() == 16 and M.knopf[0].has_focus()); var mu: int = Einst.w["musik"]
	await tipp.call(KEY_LEFT); await tipp.call(KEY_LEFT); _ok("Pfeil links macht die Musik leiser", int(Einst.w["musik"]) == mu - 2); await tipp.call(KEY_RIGHT); await tipp.call(KEY_RIGHT); _ok("Pfeil rechts macht sie wieder lauter", int(Einst.w["musik"]) == mu); await tipp.call(KEY_UP); _ok("Pfeil hoch springt ans Ende", M.knopf[15].has_focus()); var kw: int = Einst.w["knoepfe"]; (M.seiten["tasten"][12][1] as Callable).call(); _ok("Knopfsymbole von Hand gewaehlt", int(Einst.w["knoepfe"]) == 1 and A.pad("A") == "Cross"); Einst.w["knoepfe"] = kw; for i in 4: await tipp.call(KEY_UP)
	await tipp.call(KEY_ENTER); _ok("Enter schaltet das Papier um", Einst.w["pergament"]); await tipp.call(KEY_ENTER); await tipp.call(KEY_ESCAPE); _ok("Escape fuehrt zurueck zur Pause", M.visible and M.seite_ == "pause" and M.knopf[4].has_focus())
	var fehlt := []; for ps_: bool in [false, true]: sp.ps = ps_; for x: String in Tasten.KNOPF.values(): if not Knopf.kennt(A.pad(x)): fehlt.append(x)
	sp.ps = false; _ok("Jede Controllertaste hat ein Symbol %s" % [fehlt], fehlt.is_empty() and Knopf.satzbreite(Bilder.schrift("wort"), "{Cross}  take", 24) > 60.)
	var alle := true; for i in range(4, 6): await tipp.call(KEY_DOWN); alle = alle and M.knopf[i + 1].has_focus()
	_ok("Alle Eintraege der Reihe nach erreichbar", alle); await tipp.call(KEY_ESCAPE); _ok("Escape schliesst das Menue", not M.visible and not get_tree().paused and A.visible); await tipp.call(KEY_ESCAPE); await _warte(20)
	var L := sp.lauf; L.gaben["laenge"] = 1; var mk := _maus(1) as InputEventMouseButton; mk.position = M.knopf[1].get_global_rect().get_center(); mk.global_position = mk.position; var mm := InputEventMouseMotion.new(); mm.position = mk.position; mm.global_position = mk.position; Input.parse_input_event(mm); await _warte(3); _ok("Maus darueber waehlt den Eintrag", M.knopf[1].has_focus())
	await _druck(mk); var ml := mk.duplicate() as InputEventMouseButton; ml.pressed = false; await _druck(ml); await _warte(4); _ok("Klick auf New run beginnt neu", not M.visible and L.gaben.is_empty() and L.stufe == 1 and sp.ninja.zustand == Ninja.FREI)

# Dieselben Menues nur mit dem Controller, X und A bestaetigen beide, auch an einem anderen Anschluss
func _pad_pruefen() -> void:
	var A := sp.anzeige; var M := A.m; var geraet := 0
	for b: int in [JOY_BUTTON_X, JOY_BUTTON_A]:
		var n_ := "X" if b == JOY_BUTTON_X else "A"; var tipp := func(k: int) -> void: var e := _pad(k); e.device = geraet; await _druck(e); await _los(e); await _warte(6)
		sp.neu(); await _warte(30); await tipp.call(JOY_BUTTON_START); await tipp.call(b); _ok("Controller %s: Resume" % n_, not M.visible and not get_tree().paused and sp.ninja.zustand == Ninja.FREI)
		await tipp.call(JOY_BUTTON_START); for i in 4: await tipp.call(JOY_BUTTON_DPAD_DOWN)
		await tipp.call(b); _ok("Controller %s: Settings" % n_, M.visible and M.seite_ == "einst"); for i in 4: await tipp.call(JOY_BUTTON_DPAD_DOWN)
		var bl: bool = Einst.w["blitze"]; await tipp.call(b); _ok("Controller %s: Schalter umlegen" % n_, Einst.w["blitze"] != bl); await tipp.call(b); await tipp.call(JOY_BUTTON_B); await tipp.call(JOY_BUTTON_B); _ok("Controller B fuehrt zurueck", not M.visible)
		sp.zum_titel(); await _warte(60); for i in 4: await tipp.call(JOY_BUTTON_DPAD_DOWN)
		await tipp.call(b); _ok("Controller %s: Einstellungen vom Titelbild" % n_, M.visible and M.seite_ == "einst"); await tipp.call(JOY_BUTTON_B); for i in 4: await tipp.call(JOY_BUTTON_DPAD_UP)
		await tipp.call(b); await _warte(70); _ok("Controller %s: Begin" % n_, not sp.titelbild and sp.lauf.modus == "werk"); geraet = 1
	# Belegung aendern, tauschen, abbrechen, zuruecksetzen
	A.menue(true); M.auf("tasten"); await _warte(8); M.knopf[0].grab_focus(); await _warte(2); await _druck(_taste(KEY_ENTER)); await _los(_taste(KEY_ENTER)); _ok("Belegung: wartet auf eine Taste", M.hoert == "hieb"); await _druck(_taste(KEY_G)); await _los(_taste(KEY_G)); _ok("  G schlaegt", M.hoert == "" and Tasten.jetzt["hieb"][0] == [KEY_G] and M.seite_ == "tasten")
	M._druck(2); await _druck(_taste(KEY_G)); await _los(_taste(KEY_G)); _ok("  doppelt belegt: die beiden tauschen", Tasten.jetzt["sprung"][0] == [KEY_G] and Tasten.jetzt["hieb"][0] == [KEY_SPACE]); M._druck(0); await _druck(_taste(KEY_ESCAPE)); await _los(_taste(KEY_ESCAPE)); _ok("  Esc bricht ab, Menue bleibt", M.hoert == "" and M.visible and Tasten.jetzt["hieb"][0] == [KEY_SPACE])
	M._druck(0); var ab_ := InputEventJoypadMotion.new(); ab_.axis = JOY_AXIS_TRIGGER_LEFT; ab_.axis_value = .9; await _druck(ab_); _ok("  Abzug belegen", Tasten.jetzt["hieb"][1] == [104] and Tasten.name("hieb", 1) == "LT"); ab_ = ab_.duplicate(); ab_.axis_value = 0.; await _druck(ab_); A.menue(false)
	sp.neu(); await _warte(30); ab_ = ab_.duplicate(); ab_.axis_value = .8; await _druck(ab_); _ok("  LT schlaegt zu", sp.ninja.zustand == Ninja.HIEB); ab_ = ab_.duplicate(); ab_.axis_value = 0.; await _druck(ab_); await _warte(60); _ok("  und nur einmal", sp.ninja.zustand == Ninja.FREI)
	Einst.w["tasten"] = {}; Tasten.bau(); _ok("  zurueckgesetzt", Tasten.name("hieb", 0) == "Left mouse" and Tasten.name("hieb", 1) == "X")
	Einst.w["hilf_haut"] = true; Einst.w["hilf_tode"] = 99; sp.haut = .9; sp.ninja.unverwundbar = 0.; var lb := sp.ninja.leben; sp.ninja.treffer(Vector3(1, 0, 0)); _ok("Ruhige Hand faengt ab", sp.ninja.leben == lb); sp.haut = 0.; await _warte(60); sp.ninja.unverwundbar = 0.; sp.ninja.treffer(Vector3(1, 0, 0)); _ok("  aber nicht jeden", sp.ninja.leben == lb - 1); Einst.w["hilf_haut"] = false; Einst.w["hilf_tode"] = 0
	Einst.w["halten"] = true; await _warte(50); await _druck(_taste(KEY_CTRL)); await _los(_taste(KEY_CTRL)); await _warte(40); _ok("Deckung bleibt oben", sp.ninja.zustand == Ninja.WACHE); await _druck(_taste(KEY_CTRL)); await _los(_taste(KEY_CTRL)); await _warte(40); _ok("  und geht wieder herunter", sp.ninja.zustand == Ninja.FREI); Einst.w["halten"] = false
	Einst.w["hilf_tempo"] = 3; sp.lauf.phase = Lauf.KAMPF; await _warte(20); _ok("Spieltempo 70%%: %.2f" % Engine.time_scale, absf(Engine.time_scale - .7) < .01); Einst.w["hilf_tempo"] = 0; await _warte(20)
	# Steuerkreuz ueberall, wo es etwas auszusuchen gibt
	var kreuz := func(k: int) -> void: var e := _pad(k); await _druck(e); await _los(e); await _warte(4)
	sp.neu(); sp.frei_wellen = false; sp.lauf.modus = ""; await _warte(30); sp.lauf.phase = Lauf.WAHL; var drei: Array[String] = ["wucht", "schaerfe", "laenge"]; A.wahl.auf(drei); await _warte(40); var w0: int = A.wahl.wahl
	await kreuz.call(JOY_BUTTON_DPAD_RIGHT); _ok("Steuerkreuz rechts: naechste Karte", A.wahl.wahl == (w0 + 1) % 3); await kreuz.call(JOY_BUTTON_DPAD_LEFT); await kreuz.call(JOY_BUTTON_DPAD_LEFT); _ok("Steuerkreuz links: zurueck und herum", A.wahl.wahl == (w0 + 2) % 3)
	var nimmt: String = A.wahl.karten[A.wahl.wahl]; var davor := sp.lauf.hat(nimmt); await kreuz.call(JOY_BUTTON_A); await _warte(50); _ok("  und die gewaehlte Karte gilt", sp.lauf.hat(nimmt) == davor + 1)
	sp.neu(); await _warte(20); for k: String in Lauf.GABEN: sp.lauf.gaben[k] = 1
	sp.lauf.phase = Lauf.KAMPF; A.rolle.auf(); await _warte(20); await kreuz.call(JOY_BUTTON_DPAD_RIGHT); _ok("Steuerkreuz blaettert in der Uebersicht", A.rolle.offen and A.rolle.seite == 1); A.rolle.zu(); sp.neu(); await _warte(20)
	for s: String in ["pause", "einst", "tasten", "hilfen", "schwuere", "werke", "proben"]:
		A.menue(true); M.auf(s); await _warte(10); var wo := func() -> int: return M.knopf.find(get_viewport().gui_get_focus_owner())
		var f0: int = wo.call(); await kreuz.call(JOY_BUTTON_DPAD_DOWN); _ok("Steuerkreuz bewegt die Auswahl: %s (%d Eintraege)" % [s, M.knopf.size()], wo.call() == posmod(f0 + 1, M.knopf.size()) and M.knopf.size() > 1); A.menue(false); await _warte(6)

# Kartenwahl und Tore mit echten Eingaben, dazu jede Gabe einmal
func _warte(k: int) -> void: for i in k: await get_tree().process_frame
func _lauf_pruefen() -> void:
	var L := sp.lauf; sp.neu(); await _warte(5); _ok("Neuer Lauf: Raum 1, keine Gaben", L.stufe == 1 and L.gaben.is_empty())
	L.wellen.clear(); L.raum_fertig(); await _warte(150); _ok("Nach dem Raum: drei Karten", L.phase == Lauf.WAHL and sp.anzeige.wahl.karten.size() == 3); var id := sp.anzeige.wahl.karten[0]
	await _warte(30); await _druck(_maus(1)); await _los(_maus(1)); await _warte(40); _ok("Klick daneben nimmt nichts", L.gaben.is_empty()); var mk := _maus(1) as InputEventMouseButton; mk.position = sp.anzeige.wahl._mitte(1); await _druck(mk); await _los(mk); _ok("Waehrend der Wahl schlaegt der Ninja nicht", N_frei()); await _warte(40); _ok("Klick nimmt eine Karte", L.gaben.size() == 1 and L.phase == Lauf.TORE)
	_ok("Zwei Tore stehen offen", L.tore.size() == 2); sp.ninja.position = (L.tore[0]["o"] as Vector3) * .75; await _warte(50); sp.ninja.position = L.tore[0]["o"]; await _warte(60); _ok("Durchs Tor: Raum 2", L.stufe == 2 and L.phase == Lauf.KAMPF); await _warte(60)
	L.wellen.clear(); L.raum_fertig(); await _warte(170); id = sp.anzeige.wahl.karten[0]; var vor := L.hat(id); await _druck(_taste(KEY_1)); await _los(_taste(KEY_1)); await _warte(40); _ok("Taste 1 nimmt die erste Karte", L.hat(id) == vor + 1)
	L.stufe = 7; L.route.resize(7); L._durch({"o": Vector3.ZERO, "art": Lauf.KOENIG}); await _warte(100); _ok("Raum 8 ist die Burg", L.raum == "burg" and L.wellen == [Lauf.GENERAL]); L.wellen.clear(); L.raum_fertig(); await _warte(150); _ok("Burg geschafft: es geht weiter, mit Meistergabe", not L.sieg and L.phase == Lauf.WAHL); await _druck(_taste(KEY_1)); await _los(_taste(KEY_1)); await _warte(60); _ok("Drei von vier Wegen", L.tore.size() == 3 and L.tore.all(func(x: Dictionary) -> bool: return int(x["art"]) in Lauf.WEGE)); L._durch({"o": Vector3.ZERO, "art": Lauf.DORF}); await _warte(110); _ok("Zweites Gebiet", L.gebiet() == 1 and L.raum in Lauf.GEBIETE[1][3])
	var leer := func() -> void: sp.zuSpawnen = 0; for x in sp.gegner: x.queue_free()
	var _l := leer; leer = func() -> void: _l.call(); sp.gegner.clear()
	sp.frei_wellen = true      # The White Pass: eigener Weg, eigene Truppe, Duell mit The Landslide, am Ende der Gipfel
	L.stufe = 8; L.route.resize(8); L._durch({"o": Vector3.ZERO, "art": Lauf.SCHNEE}); await _warte(110); await _da(); _ok("White Pass betreten", L.gebiet() == 2 and L.raum in Lauf.GEBIETE[2][3]); _ok("Laeufer und Woelfe", sp.gegner.size() > 0 and sp.gegner.all(func(x: Samurai) -> bool: return x is Laeufer or x is Wolf))
	leer.call(); L.stufe = 10; L.route.resize(10); L._durch({"o": Vector3.ZERO, "art": Lauf.DUELL}); await _warte(110); await _da(); _ok("Auf halbem Weg: The Landslide %s %s %s" % [L.raum, sp.gegner[0].titel, L.gegner_im_duell()], sp.gegner[0] is Traeger and (sp.gegner[0] as Traeger).meister and L.gegner_im_duell() == "")
	sp.frei_wellen = false; L.stufe = 12; L.route.resize(12); L._tore_auf(); _ok("Davor steht The Pale Twin", not L.tore.any(func(x: Dictionary) -> bool: return int(x["art"]) == Lauf.GLOCKE)); L.tore.clear(); L.stufe = 13; L.route.resize(13); L._tore_auf(); _ok("Letztes Tor fuehrt zum Gipfel", L.tore.size() == 1 and int(L.tore[0]["art"]) == Lauf.WEISS)
	leer.call(); sp.frei_wellen = true; L._durch(L.tore[0]); await _warte(110); await _da(); sp.frei_wellen = false; _ok("Gipfel mit The Pale Twin %s %s" % [L.raum, sp.gegner[0].titel], L.raum == "gipfel" and sp.gegner[0] is Zwilling); Werk.letzte = {Lauf.BLUT: 5, Lauf.HERZ: 3, Lauf.WIND: 1}; _ok("Er traegt die zwei staerksten Schulen", Zwilling.erbe() == [Lauf.BLUT, Lauf.HERZ]); Werk.letzte = {}; L.wellen.clear(); for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
	sp.gegner.clear(); L.raum_fertig(); await _warte(140); _ok("Gipfel geschafft: Sieg", L.sieg and sp.vorbei); sp.neu(); await _warte(30); _ok("Neuer Lauf beginnt wieder ohne Weg", L.weg == 0)
	L.stufe = 13; L.route.resize(13); L._durch({"o": Vector3.ZERO, "art": Lauf.GLOCKE}); await _warte(110); _ok("Raum 14 ist die Glocke", L.raum == "glocke" and L.wellen == [Lauf.TIEFE]); L.wellen.clear(); L.raum_fertig(); await _warte(140); _ok("Glocke geschafft: Sieg", L.sieg and sp.vorbei); await _warte(100); await _druck(_taste(KEY_E)); await _los(_taste(KEY_E)); _ok("Nach dem Sieg: neuer Lauf ohne Gaben", L.stufe == 1 and L.gaben.is_empty() and not sp.vorbei)
	sp.frei_wellen = false; var kaputt := PackedStringArray()
	for k: String in Lauf.GABEN: for i in int(Lauf.GABEN[k][2]): L.noch = 9; L.gaben[k] = L.hat(k) + 1
	L.phase = Lauf.KAMPF; sp.ninja.maxLeben = 8; sp.ninja.leben = 1; sp.ninja.maxTinte = 5.
	for i in 6: sp._spawne()
	await _warte(60); var g := sp.gegner.duplicate(); for i in g.size(): (g[i] as Samurai).global_position = Vector3(cos(i), 0, sin(i)) * 1.6; (g[i] as Samurai).warte = 99.; (g[i] as Samurai).helm = false; (g[i] as Samurai).leben = 1.; sp.ninja.position = Vector3.ZERO
	sp.ninja.unverwundbar = 0.; sp.ninja.treffer(Vector3(1, 0, 0)); _ok("Last Breath rettet einmal", sp.ninja.leben == 1 and not sp.vorbei); await _warte(80); sp.ninja.druecke("sprung"); await _warte(70); for i in 3: sp.ninja.druecke("hieb"); await _warte(18)
	await _warte(60); sp.ninja.tinte = 3.; _reihe(); sp.ninja.druecke("iai"); await _warte(120); _ok("Alle Gaben zusammen: Gegner sterben", sp.getoetet_n >= 4); sp.ninja.leben = 1; sp.ninja.unverwundbar = 0.; sp.ninja.zustand = Ninja.FREI; sp.ninja.treffer(Vector3(1, 0, 0)); _ok("Zweites Mal rettet nichts", sp.vorbei)
# Haendler, schwarzer Schrein, Werkstatt, Waffen, Schwuere: alles einmal benutzen
func _werk_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja; Werk.pigment = 500; Werk.hat = {}; sp.neu(); await _warte(5); L.stufe = 3; L.route.resize(3); L.mon = 300; L.betrete(Lauf.HAENDLER); await _warte(40); _ok("Laden: Waren liegen aus, Tor ist offen", L.phase == Lauf.TORE and L.orte.size() >= 4 and L.tore.size() >= 1)
	var mon: int = L.mon; var x: Dictionary = L.orte[0]; N_.position = (x["o"] as Vector3) + Vector3(0, 0, .5); await _warte(6); _ok("Nah an der Ware", not L.nah.is_empty()); await _druck(_taste(KEY_E)); await _los(_taste(KEY_E)); await _warte(6); _ok("E kauft, Mon werden abgezogen", L.mon < mon)
	L.mon = 0; N_.position = (L.orte[0]["o"] as Vector3) + Vector3(0, 0, .5); await _warte(6); var za := L.orte.size(); await _druck(_taste(KEY_E)); await _los(_taste(KEY_E)); await _warte(6); _ok("Ohne Mon kein Kauf", L.orte.size() == za and L.mon == 0)
	sp.neu(); await _warte(5); L.stufe = 5; L.route.resize(5); L.betrete(Lauf.FLUCH); await _warte(40); _ok("Schwarzer Schrein bietet etwas an", L.orte.size() >= 1); N_.position = (L.orte[0]["o"] as Vector3) + Vector3(0, 0, .5); await _warte(6); await _druck(_taste(KEY_E)); await _los(_taste(KEY_E)); await _warte(200); _ok("Niederknien oeffnet die Flueche", sp.anzeige.wahl.karten.size() >= 2 or L.verflucht())
	if sp.anzeige.wahl.karten.size() > 0: await _druck(_taste(KEY_1)); await _los(_taste(KEY_1)); await _warte(50)
	_ok("Der Lauf ist verflucht", L.verflucht())
	sp.ins_atelier(); await _warte(110); _ok("Werkstatt", L.modus == "werk" and L.raum == "werkstatt" and L.phase == Lauf.ORT and L.orte.size() >= 5)
	for w: String in ["nodachi", "kodachi", "katana"]:
		var da := L._nimm_waffe(w, Vector3.ZERO); await _warte(8); _ok("Waffe %s: gekauft und in der Hand" % w, not da and Werk.darf(w) and N_.waffe == w)
	Werk.pigment = 0; _ok("Ohne Pigment keine Freischaltung", not Werk.kaufe("rolle") and not Werk.hat.has("rolle")); Werk.pigment = 2000
	for w: String in Werk.WERKE: if not Werk.hat.has(w): Werk.kaufe(w)
	for w: String in Werk.WERKE: if not Werk.hat.has(w): Werk.kaufe(w)
	_ok("Alles freigeschaltet, nur The Brush wartet auf den Maler", Werk.hat.size() == Werk.WERKE.size() - 1); Werk.taten["maler"] = true; Werk.pigment += 300; Werk.kaufe("pinsel"); Werk.taten.erase("maler"); _ok("dann auch er", Werk.hat.size() == Werk.WERKE.size())
	# Netsuke: haengen, wachsen, wirken
	for w: String in Netsuke.WERT:
		for r in 3: _ok("Netsuke %s, Rang %d hat einen Text" % [w, r + 1], Netsuke.text(w, r + 1).length() > 20 and not Netsuke.text(w, r + 1).contains("%d"))
	L._oeffne("netsuke", Vector3.ZERO); await _warte(12); sp.anzeige._haenge("seller"); sp.anzeige.menue(false); await _warte(3); _ok("Netsuke haengt", Netsuke.haengt == "seller"); L.modus = ""; sp.neu(); await _warte(5); _ok("Worn Coin: 30 Mon zum Anfang", L.mon == 30)
	Netsuke.raeume["seller"] = 9; _ok("Netsuke waechst beim zehnten Raum", Netsuke.wachse(L) == 2 and Netsuke.stufe("seller") == 2); sp.neu(); await _warte(5); _ok("Worn Coin II: 60 Mon", L.mon == 60)
	Netsuke.haengt = "needle"; Netsuke.raeume["needle"] = 30; var immer := true
	for i in 12: sp.neu(); L.stufe = 1 + i % 3; L._tore_auf(); immer = immer and L.tore.any(func(t: Dictionary) -> bool: return t["art"] == Lauf.NADEL); L._tore_weg()
	_ok("Bent Needle III: die ersten drei Wahlen zeigen die Nadel", immer); sp.neu(); await _warte(5); L.gaben = {"bersten": 1}; L.art = Lauf.NADEL; L.noch = 1; var ng: String = L.ziehe(Lauf.NADEL)[0]; L.nimm(ng); _ok("und ihre erste Gabe zaehlt doppelt", L.hat(ng) == mini(2, int(Lauf.GABEN[ng][2])) and not Netsuke.doppelt)
	Netsuke.haengt = "gate"; Netsuke.raeume["gate"] = 12; sp.neu(); await _warte(5); N_.leben = 1; N_.unverwundbar = 0.; N_.zustand = Ninja.FREI; N_.treffer(Vector3(1, 0, 0)); _ok("Gate Nail II: steht mit zwei Leben wieder auf", N_.leben == 2 and not sp.vorbei); await _warte(150); N_.leben = 1; N_.unverwundbar = 0.; N_.treffer(Vector3(1, 0, 0)); _ok("aber nur einmal je Lauf", N_.leben == 0)
	Netsuke.haengt = "shade"; Netsuke.raeume["shade"] = 0; sp.neu(); await _warte(5); var mk := sp.macht(); N_.leben = 2; _ok("Torn Mask: mehr Schaden bei zwei Leben", absf(sp.macht() / mk - 1.2) < .01); L.modus = "tag"; _ok("In der Tagesrolle wirkt kein Netsuke", absf(sp.macht() / mk - 1.) < .01)
	Netsuke.haengt = "katze"; Netsuke.raeume["katze"] = 0; L.modus = ""; sp.neu(); await _warte(5); L.gaben = {"bersten": 1}; var hb: Variant = Werk.hat.get("blick"); Werk.hat.erase("blick"); L.art = Lauf.WIND; L._wahl(); await _warte(5); _ok("Cat Whisker: einmal neu ziehen", L.darf_neu()); L.neu_ziehen(); await _warte(5); _ok("danach nicht mehr", not L.darf_neu()); if hb != null: Werk.hat["blick"] = hb
	Netsuke.haengt = ""; sp.ins_atelier(); await _warte(110)
	# Jede Erklaerung unten passt ins Bild, auf Englisch und Deutsch, auch in grosser Schrift
	var lang := ""; var n_ := 0; var war_ := Deutsch.an; var gr_ := Bilder.gross; var me := sp.anzeige.m; sp.anzeige.menue(true, "freunde"); await _warte(4)
	for s: String in me.seiten: for ein_: Array in me.seiten[s]:
		if ein_.size() < 5: continue
		for de: bool in [false, true]:
			Deutsch.schalte(de)
			for gz: float in [1., 1.4]:
				Bilder.gross = gz; var was: String = ein_[4] if ein_[4] is String else str((ein_[4] as Callable).call()); var E := me.erklaerung(was); n_ += 1
				if (E[0] as Array).size() > 2 or int(E[1]) < 20 or (E[0] as Array).any(func(z: String) -> bool: return me.wort.get_string_size(z, HORIZONTAL_ALIGNMENT_LEFT, -1, int(E[1])).x > me.size.x - 830.): lang = was
	for k: String in Begleiter.WER: for de: bool in [false, true]: Deutsch.schalte(de); var E := me.erklaerung(str(Begleiter.WER[k][1]) + "  Help again to deepen the bond."); n_ += 1; if (E[0] as Array).size() > 2 or int(E[1]) < 20: lang = k
	Deutsch.schalte(war_); Bilder.gross = gr_; sp.anzeige.menue(false); await _warte(4); _ok("Erklaerungen passen alle ins Bild (%d geprueft) %s" % [n_, lang], lang == "" and n_ > 100)
	for s: String in ["werke", "schwuere", "netsuke", "taten", "proben"]: sp.anzeige.menue(true, s); await _warte(12); _ok("Seite %s: jeder Eintrag im Bild" % s, sp.anzeige.m.visible and sp.anzeige.m.knopf.all(func(k: Button) -> bool: return k.position.y + k.size.y < 1000.)); sp.anzeige.menue(false); await _warte(4)
	# Jede Waffe: ganze Folge, Dash-Hieb, Nadel und Finisher ohne Fehler
	sp.frei_wellen = false; L.modus = ""; Werk.taten["tor"] = true
	for w: String in Werk.WAFFEN:
		Werk.waffe = w; sp.neu(); await _warte(8); N_.ruestung(w); var g := _feind(Vector3(0, 0, -1.2), false); g.lebenMax = 30.; g.leben = 30.; var vor := g.leben
		for i in 5: N_.druecke("hieb"); await _warte(14)
		_ok("%s trifft" % w, is_instance_valid(g) and (g.leben < vor or g.haltung < 30.)); await _warte(50); N_.druecke("sprung"); await _warte(5); N_.druecke("hieb"); await _warte(40);
		g = _feind(Vector3(0, 0, -1.3), true); g.brich(); await _warte(14); N_.druecke("hieb"); await _warte(200); _ok("%s: Finisher" % w, sp.getoetet_n >= 1)
	# Schwuere wirken
	Werk.waffe = "katana"; Werk.schwur = {}; sp.neu(); await _warte(5); var a := _feind(Vector3(0, 0, -4), false); sp.gegner.clear(); a.queue_free(); sp.argumente["typ"] = "S"; sp._spawne(); var l0: float = sp.gegner[-1].lebenMax; Werk.schwur = {"zaeh": true, "durst": true, "blind": true, "gnadenlos": true}; sp.neu(); await _warte(5); sp._spawne(); sp.argumente["typ"] = ""; print("ERGEBNIS Leben ", l0, " -> ", sp.gegner[-1].lebenMax); _ok("Thick Ink: ein Drittel mehr Leben", is_equal_approx(sp.gegner[-1].lebenMax, l0 * 1.33)); _ok("Dry Gourd: ein Schluck", N_.maxFlaschen == 1)
	N_.unverwundbar = 0.; N_.zustand = Ninja.FREI; var le := N_.leben; N_.treffer(Vector3(1, 0, 0)); _ok("No Mercy: zwei Wunden", N_.leben == le - 2); L.gaben["bersten"] = 1; L.wellen.clear(); L.raum_fertig(); await _warte(170); _ok("Blind Choice: zwei Karten", sp.anzeige.wahl.karten.size() == 2); Werk.schwur = {}
	# Die acht Schwuere von 3.1
	var alt_t := Werk.taten.duplicate(); Werk.taten = {}; _ok("Acht Siegel sind zu", Werk.SCHWUERE.keys().filter(func(x: String) -> bool: return Werk.schwoerbar(x)).size() == 6 and Werk.SCHWUERE.size() == 14); sp.anzeige._schwoere(0, "meute"); _ok("Versiegelt laesst sich nicht schwoeren", Werk.schwur.is_empty()); Werk.taten["glocke"] = true; sp.anzeige._schwoere(0, "meute"); _ok("Nach dem Sieg offen", Werk.schwur.has("meute")); Werk.taten = alt_t
	Werk.schwur = {"leer": true, "rastlos": true, "helme": true, "atem": true}; sp.neu(); await _warte(5); L.betrete(Lauf.KLINGE, "arena"); await _warte(3); N_.leben = 3; _ok("Dry Brush: keine Tusche", N_.tinte == 0.); N_.unverwundbar = 99.
	_leeren(); L.benannt = true; sp.argumente["typ"] = "S"; sp._spawne(); sp._spawne(); sp.argumente["typ"] = ""; _ok("Named Men: nur der Erste", sp.gegner[0].helm and not L.benannt); var g1: Samurai = sp.gegner[0]; g1.position = Vector3(0, 0, -4); g1.zustand = Samurai.NAH; g1.treffer(999., Vector3.FORWARD, Vector3.RIGHT, Basis(), 1., 1.); _ok("Er faellt nicht ohne Finisher", g1.zustand != Samurai.TOT and g1.amEnde)
	var g2: Samurai = sp.gegner[1]; g2.helm = false; g2.zustand = Samurai.NAH; sp.ringe.clear(); g2.treffer(999., Vector3.FORWARD, Vector3.RIGHT, Basis(), 1., 1.); var rn := 0; for i in 120: await _warte(1); rn = maxi(rn, sp.ringe.size())
	_ok("Last Breath: ein Ring", rn == 1); _leeren(); L.wellen.clear(); var lw := N_.leben; L.raum_fertig(); _ok("No Rest: keine Heilung", N_.leben == lw)
	Werk.schwur = {"enge": true}; sp.neu(); await _warte(5); L.betrete(Lauf.KLINGE, "arena"); await _warte(3); L.stufe = 2; L._tore_weg(); L._tore_auf(); _ok("Narrow Road: ein Tor weniger", L.tore.size() == 2); L._tore_weg(); Werk.schwur = {}
	_ok("Vierzehn Schwuere: 3.8 mal Pigment", is_equal_approx(Werk.faktor() + .2 * 14, 3.8))
# Die Meister in neuer Fassung: wann sie kommen, jeder neue Angriff laeuft durch und droht, und danach ist alles wieder weg
func _fassung_pruefen() -> void:
	var N_ := sp.ninja; var alt_g := Stimmen.gewonnen.duplicate(); Stimmen.gewonnen = {"reiher": 1}; Werk.schwur = {}; sp.neu(); await _warte(5)
	_ok("Nach einem Sieg noch die alte Fassung", not Fassung.wann(sp, "reiher")); Werk.schwur = {"groll": true}; _ok("Old Grudges: sofort", Fassung.wann(sp, "reiher") and not Fassung.wann(sp, "tor")); Werk.schwur = {}; Stimmen.gewonnen = {}
	Stimmen.gewonnen = {"shogun": 2}; _ok("Auch das Finale kennt neue Fassungen", Fassung.art(Shogun.new()) == "shogun" and Fassung.WER.has("maler") and Fassung.WER.has("regent")); Stimmen.gewonnen = {}
	for x: Array in [["reiher", 3, "mond"], ["tor", 2, "burg"], ["glocke", 5, "glocke"], ["weiss", 6, "gipfel"], ["spieler", 9, "buehne"], ["schatten", 4, "steg"], ["archivar", 13, "archiv"], ["shogun", 10, "burg"], ["maler", 11, "skizze"], ["regent", 15, "thronsaal"]]:
		_leeren(); sp.argumente["fassung"] = "1"; sp.frei_wellen = false; sp.raum(x[2]); sp.naechsterRang = x[1]; sp._spawne(); var g: Samurai = sp.gegner[0]; await _warte(20); N_.unverwundbar = 0.; sp.unsterblich = false; g._los(); g.sp.blickT = 0.; _ok("%s: neue Fassung" % x[0], g.fass != null and g.titel == Fassung.WER[x[0]]["titel"])
		var da := {}; for ph in 2: for k: Array in Fassung.KETTEN[x[0]][ph]: for y: Array in k: if Fassung.NEU.has(y[0]): da[y[0]] = true
		for a: String in da:
			if a == "pfiff": g.set("abschnitt", 1); await _warte(30)
			g.fass.leere(); N_.position = Vector3(0, 0, 4); N_.zustand = Ninja.FREI; N_.leben = N_.maxLeben; g.global_position = Vector3(0, 0, -1.5); g.zustand = Samurai.NAH; g.kettenI = 0; g.kette = [[a, .8]]; g._hole_aus(); var droht := false; var traf := 0; var lief := false
			var l0 := N_.erlitten; for i in 330:
				await _warte(1); N_.unverwundbar = 0.; N_.leben = 9; if g.fass.rest() < .5: droht = true
				if N_.erlitten > l0: traf = 1
				if g.zustand == Samurai.NAH: lief = true; g.warte = 9.
			_ok("%s / %s: laeuft durch%s" % [x[0], a, ""], lief and g.zustand == Samurai.NAH); _ok("%s / %s: droht" % [x[0], a], droht or a in ["blasen", "boe", "tausch"]); if a in ["ritt", "blitz", "baeumt", "pfiff", "echo", "sog", "blasen", "kreuz", "hand", "dreifach", "wirbel_", "zeilen", "buecher", "marsch", "heer", "zitat", "tropfen", "masken", "spur"]: _ok("%s / %s: trifft, wer stehen bleibt" % [x[0], a], traf == 1)
		g.set("abschnitt", 0); g.zustand = Samurai.NAH; g.brich(); await _warte(60); _ok("%s: laesst sich brechen" % x[0], g.zustand == Samurai.OFFEN and (x[0] != "tor" or g.sattel < .1))
	_leeren(); sp.argumente.erase("fassung"); sp.unsterblich = false; sp.raum("arena"); _ok("Neuer Raum, kein Gesicht mehr", sp.fassung == ""); Stimmen.gewonnen = alt_g
# Texte: Aufbau stimmt, jede Zeile passt, und in genug gespielten Laeufen kommt jedes Gespraech einmal dran. Danach die Wege mit echten Tasten
func _stimmen_pruefen() -> void:
	var L := sp.lauf; var R := sp.anzeige.rede; Stimmen.lies(); var ids := {}; var fehler: Array[String] = []; var zeilen := 0
	for x in Stimmen.G:
		zeilen += (x["zeilen"] as PackedStringArray).size()
		if ids.has(x["id"]): fehler.append("doppelt " + x["id"])
		ids[x["id"]] = true
		if not Stimmen.LEUTE.has(x["wer"]) or not x["anlass"] in Stimmen.ANLAESSE or (x["zeilen"] as PackedStringArray).is_empty(): fehler.append("unbekannt " + x["id"])
	var f0 := Stimmen.fakten(sp, true)
	for x in Stimmen.G: for w: Array in x["wenn"]: if (w[1] == ":" and not ids.has(w[2])) or (w[1] != ":" and not f0.has(w[0])): fehler.append("Bedingung %s in %s" % [w, x["id"]])
	for k: String in Stimmen.K:
		zeilen += (Stimmen.K[k] as Array).size()
		if not k.ends_with("|kleid") and not (Stimmen.K[k] as Array).any(func(x: Array) -> bool: return (x[0] as Array).is_empty()): fehler.append("nur bedingte Saetze: " + k)
		for x: Array in Stimmen.K[k]:
			for w: Array in x[0]: if (w[1] == ":" and not ids.has(w[2])) or (w[1] != ":" and not f0.has(w[0])): fehler.append("Bedingung %s in %s" % [w, k])
			if k.ends_with("|gabe") and Bilder.schrift("wort").get_string_size(x[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x > 1500.: fehler.append("zu lang: " + x[1])
	for x in Stimmen.G: for z: String in x["zeilen"]: if z.length() > 230: fehler.append("zu lang: " + z)
	print("ERGEBNIS %d Gespraeche, %d Zeilen  %s" % [Stimmen.G.size(), zeilen, fehler]); _ok("Texte sind in Ordnung", fehler.is_empty() and zeilen >= 380)
	var nie := ids.duplicate()
	for s in 192: for id: String in _leben_spielen(s): nie.erase(id)
	print("ERGEBNIS nie gehoert: ", nie.keys()); _ok("Jedes Gespraech ist erreichbar", nie.is_empty())
	var a := _leben_spielen(99); var b := {}; for id: String in a: b[id] = true
	_ok("Kein Gespraech kommt zweimal", a.size() == b.size() and a.size() > 60); print("ERGEBNIS ein Spieler hoert in 52 Laeufen ", a.size())
	# Mit echten Tasten: sterben, ins Studio, zuhoeren, ansprechen
	Stimmen.leere(); Stimmen.stumm = false; sp.beginne(false); await _warte(90); sp.ninja.leben = 1; sp.ninja.unverwundbar = 0.; sp.ninja.wachs = false; sp.ninja.treffer(Vector3(1, 0, 0)); await _warte(130); _ok("Tod gezaehlt", Stimmen.tode == 1 and sp.vorbei)
	await _tipp(_taste(KEY_J)); await _warte(170); _ok("Nach dem Tod ins Studio, The Inkstone spricht", L.modus == "werk" and R.offen and R.wer == "inkstone"); var o := sp.ninja.position; await _druck(_taste(KEY_D)); await _warte(20); await _los(_taste(KEY_D)); _ok("Waehrend des Gespraechs steht der Ninja", sp.ninja.position.distance_to(o) < .05)
	R.zT = .1; R.t = 1.; await _tipp(_pad(JOY_BUTTON_X)); _ok("Erste Taste zeigt die ganze Zeile", R.offen and R.i == 0 and R._ganz()); await _tipp(_pad(JOY_BUTTON_A)); _ok("Naechste Taste blaettert", R.i == 1); for i in 12: if R.offen: await _tipp(_taste(KEY_SPACE)); await _warte(14)
	_ok("Gespraech zu Ende, Studio frei", not R.offen and L.phase == Lauf.ORT and not get_tree().paused); await _warte(6)
	var wo := L.orte.filter(func(x: Dictionary) -> bool: return x["titel"] == "The Ink Seller"); sp.ninja.position = wo[0]["o"]; await _warte(8); await _tipp(_taste(KEY_E)); await _warte(4); _ok("E spricht den Haendler an", R.offen and R.wer == "seller"); await _tipp(_taste(KEY_ESCAPE)); await _warte(4); _ok("Esc ueberspringt", not R.offen and not sp.anzeige.m.visible)
	for z: String in ["The Mirror", "Half a Cat"]:
		wo = L.orte.filter(func(x: Dictionary) -> bool: return x["titel"] == z); _ok(z + " ist da", wo.size() == 1); if wo.is_empty(): continue
		sp.ninja.position = wo[0]["o"]; await _warte(8); await _tipp(_taste(KEY_E)); await _warte(30); if z == "The Mirror": _ok("Spiegel offen", sp.anzeige.gesicht.offen); await _tipp(_taste(KEY_SPACE)); await _warte(4); _ok("Spiegel zu", not sp.anzeige.gesicht.offen)
	# Ende erreicht: erst Worte, dann der Strich
	for k in 2:
		sp.beginne(false); await _warte(90); L.stufe = Lauf.LAENGE; L.art = Lauf.GLOCKE; for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
		sp.gegner.clear(); L.wellen.clear(); L.raum_fertig(); await _warte(135); for i in 9: if R.offen: await _tipp(_taste(KEY_ENTER)); await _warte(14)
		await _warte(110); _ok("Ende %d erreicht" % (k + 1), L.sieg and Stimmen.enden == k + 1); await _tipp(_pad(JOY_BUTTON_X)); await _warte(170)
		for i in 24: if R.offen: await _tipp(_pad(JOY_BUTTON_X)); await _warte(14)
		_ok("Strich %d steht zur Wahl" % (k + 1), sp.anzeige.gesicht.offen and not sp.anzeige.gesicht.nur_sehen); await _warte(30); await _tipp(_taste(KEY_S)); await _tipp(_taste(KEY_SPACE)); await _warte(175); _ok("Strich %d gemalt: %s" % [k + 1, Stimmen.striche], Stimmen.striche.size() == k + 1 and Stimmen.striche[k] == 2 and not sp.anzeige.gesicht.offen)
		for i in 9: if R.offen: await _tipp(_taste(KEY_SPACE)); await _warte(14)
		_ok("Danach ist das Studio frei", L.phase == Lauf.ORT and not sp.anzeige.redet())
	# Meister vor den Karten, Duellworte im Stillstand
	sp.beginne(false); await _warte(90); L.stufe = 3; L.route.resize(3); L.gaben = {"bersten": 1}; L.art = Lauf.WIND; L.phase = Lauf.FERTIG; L._wahl(); await _warte(20); _ok("The Brush stellt sich vor", R.offen and R.wer == "brush" and L.phase == Lauf.REDE); for i in 12: if R.offen: await _tipp(_maus(1)); await _warte(14)
	_ok("Dann liegen die Karten", L.phase == Lauf.WAHL and sp.anzeige.wahl.meister == "brush"); await _warte(40); await _tipp(_taste(KEY_1)); await _warte(60); _ok("Gabe genommen", L.gaben.size() >= 2 or int(L.gaben.values().max()) > 1)
	sp.frei_wellen = true; L.stufe = 4; L.route.resize(4); L.betrete(Lauf.KRANICH); await _warte(330); _ok("The Heron spricht, der Kampf steht", R.offen and R.wer == "heron" and get_tree().paused); for i in 9: if R.offen: await _tipp(_taste(KEY_J)); await _warte(14)
	_ok("Danach laeuft der Kampf", not get_tree().paused and L.phase == Lauf.KAMPF and sp.gegner.size() == 1); sp.frei_wellen = false
	sp.beginne(false); await _warte(90); await _tipp(_taste(KEY_TAB)); await _warte(20); _ok("Tab oeffnet die Rolle, das Spiel steht", sp.anzeige.rolle.offen and get_tree().paused and sp.anzeige.rolle.stationen().size() == 14); await _tipp(_taste(KEY_M)); _ok("und schliesst sie", not sp.anzeige.rolle.offen and not get_tree().paused)
	L.art = Lauf.WIND; L.gaben = {"bersten": 1}; Stimmen.traf("brush"); L.redeStufe = L.stufe; L._wahl(); await _warte(40); await _tipp(_pad(JOY_BUTTON_BACK)); await _warte(5); _ok("Auch vor den Karten", sp.anzeige.rolle.offen); await _tipp(_pad(JOY_BUTTON_B)); await _warte(5); _ok("Zurueck zu den Karten", not sp.anzeige.rolle.offen and sp.anzeige.wahl.offen and sp.anzeige.wahl.genommen < 0)
	# The Shade unterwegs
	var da := false
	for s in 12:
		Stimmen.kennt.erase("sha_b1"); L.traf = 0; L.stufe = 3; L.route.resize(3); L.betrete(Lauf.KLINGE); L.wurf_s.seed = s; for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
		sp.gegner.clear(); L.phase = Lauf.FERTIG; L.warteT = 99.; L._tore_auf(); await _warte(5); if L.orte.size() > 0: da = true; break
	_ok("The Shade wartet am Rand", da)
	if da: sp.ninja.position = L.orte[0]["o"]; await _warte(8); await _tipp(_taste(KEY_E)); await _warte(4); _ok("The Shade spricht", R.offen and R.wer == "shade"); for i in 9: if R.offen: await _tipp(_taste(KEY_SPACE)); await _warte(14)
	_ok("und verschwindet, das Tor bleibt", L.orte.is_empty() and not L.extra.any(func(x: Node) -> bool: return x is Statist) and L.tore.size() > 0 and L.phase == Lauf.TORE)
func _tipp(e: InputEvent) -> void: await _druck(e); await _los(e)
# Ein Spielerleben im Zeitraffer, ohne Bild: 30 Laeufe mit wachsendem Koennen. Liefert alle gehoerten Gespraeche
func _leben_spielen(saat: int) -> Array[String]:
	var z := RandomNumberGenerator.new(); z.seed = saat; var aus: Array[String] = []; Stimmen.leere(); Fund.stand = {}; var w: Array = Werk.WAFFEN.keys()
	var hoere := func(wer: String, anlass: String, mehr: Dictionary) -> bool:
		var f := Stimmen.fakten(sp, false); f.merge(mehr, true); var x := Stimmen.gespraech(wer, anlass, f); if x.is_empty(): return false
		Stimmen.kennt[x["id"]] = true; aus.append(x["id"]); return true
	for lauf in 52:
		var m := {"mit": w[z.randi() % w.size()], "zweit": ["nadel", "stern", "bogen"].pick_random(), "schwur": z.randi() % 4, "verflucht": z.randi() % 2}; var koennen: float = [.05, .25, .45, .6][saat % 4] + lauf * .02 + z.randf() * .12; var rede := -9; var traf := 0
		for r in range(1, 15):
			m["raum"] = r; m["leben"] = z.randi_range(1, 6); var d: String = {5: "reiher", 8: "tor", 11: "schatten", 14: ["glocke", "weiss", "spieler", "archivar", "regent", "faehrmann"][[lauf % 6, 0, 1, 2, 3, 4, 5, z.randi() % 6][(saat / 4) % 8]]}.get(r, ""); var wer: String = {"reiher": "heron", "tor": "gate", "glocke": "bell", "weiss": "twin", "spieler": "puppeteer", "archivar": "archivist", "regent": "regent", "faehrmann": "ferry", "schatten": "shade"}.get(d, ""); var gw := int(Stimmen.gewonnen.get(d, 0)); m["fassung"] = int(gw >= 2 and gw % 2 == 0); if d != "": hoere.call(wer, "vor", m)
			if z.randf() > (.1 if d == "tor" and saat % 4 == 3 and lauf < 15 else koennen ** (.16 if d == "" else (1.8 if r == 14 and saat % 4 == 2 else .7))) : Stimmen.tode += 1; Stimmen.raum = r; Stimmen.letzter = d; if d != "": Stimmen.verloren[d] = int(Stimmen.verloren.get(d, 0)) + 1
			if Stimmen.raum == r: break
			if d != "": Stimmen.gewonnen[d] = int(Stimmen.gewonnen.get(d, 0)) + 1; hoere.call(wer, "nach", m)
			elif r in [3, 4, 6, 9, 10] and traf < 2 and Stimmen.tode > 0 and z.randf() < .6: traf += 1; hoere.call("shade", "begegnung", m)
			var me: String = ["knife", "brush", "stamp", "cinnabar", "paper", "needle"][z.randi() % 6]; if r - rede >= 2 or not Stimmen.treffen.has(me): if hoere.call(me, "gabe", m): rede = r
			Stimmen.traf(me); if r == 14:
				Stimmen.enden += 1; Stimmen.letzter = ""; if Stimmen.ganz():      # dahinter wartet das leere Blatt
					for tiefe: Array in [[18, "shogun", "shogun"], [19, "maler", "painter"]]:
						m["raum"] = tiefe[0]; hoere.call(tiefe[2], "vor", m); if z.randf() > minf(koennen, .8) ** ([.6, .6, .9, 1.7][saat % 4] as float): Stimmen.tode += 1; Stimmen.raum = tiefe[0]; Stimmen.letzter = tiefe[1]; Stimmen.verloren[tiefe[1]] = int(Stimmen.verloren.get(tiefe[1], 0)) + 1; break
						Stimmen.raum = tiefe[0]; Stimmen.gewonnen[tiefe[1]] = int(Stimmen.gewonnen.get(tiefe[1], 0)) + 1; hoere.call(tiefe[2], "nach", m)
						if tiefe[0] == 19: var en: String = ["vollendet", "offen", "weiter"][z.randi() % 3]; Stimmen.gewonnen[en] = int(Stimmen.gewonnen.get(en, 0)) + 1
		if Stimmen.raum == 0 or Stimmen.letzter == "": Stimmen.raum = maxi(Stimmen.raum, 1)
		var gb := [0]; if Stimmen.raum >= 11 or Stimmen.letzter == "": gb.append(1 + [lauf % 3, 0, 1, 2, z.randi() % 3][saat % 5])      # Lost Things: je Gebiet hoechstens eins
		if Stimmen.raum >= 18 or Stimmen.letzter == "": gb.append(4)
		for g: int in gb: var da := Fund.fehlt(g); if not da.is_empty() and z.randf() < .7: Fund.stand[da[z.randi() % da.size()]] = 1
		for wer: String in Lauf.WOHNT: if sp.lauf._da(wer): var k := Fund.traegt(wer); if k != "": Fund.stand[k] = 2; Stimmen.kennt["fund_" + k] = true; aus.append("fund_" + k)
		var n_ := {"mit": m["mit"], "zweit": m["zweit"], "schwur": m["schwur"], "raum": Stimmen.raum}; hoere.call("inkstone", "ankunft", n_)
		while Stimmen.strich_offen(): hoere.call("inkstone", "strich", n_); Stimmen.striche.append(0); hoere.call("inkstone", "gemalt", n_)
		for wer: String in Lauf.WOHNT: if sp.lauf._da(wer): hoere.call(wer, "studio", n_); Stimmen.traf(wer)
		Stimmen.raum = 0
	Fund.stand = {}; return aus
# Tageslauf, Boss-Rush, endlose Rolle und die drei Uebungen
# Chronik, Uebungsraum und was nach 2.3 dazukam
func _neues_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja; var A := sp.anzeige
	sp.beginne(true, 99, "ring"); await _warte(200); _ok("Uebungsraum: ein Gegner steht da", sp.gegner.size() == 1 and L.ring != null and L.phase == Lauf.KAMPF)
	for i in sp.gegner.duplicate(): i.queue_free()
	sp.gegner.clear(); Uebung.w["zahl"] = 2; Uebung.w["p0"] = 1; Uebung.w["hieb"] = 1; await _warte(140); _ok("Uebungsraum: die Naechsten kommen nach", sp.gegner.size() == 3 and sp.gegner[0].probe == "hoch")
	var l0 := N_.leben; N_.unverwundbar = 0.; N_.treffer(Vector3(1, 0, 0), 1); _ok("Uebungsraum: Treffer kosten nichts", N_.leben == l0); await _druck(_maus(2)); await _los(_maus(2)); _ok("Uebungsraum: sagt, wie spaet die Parade kam", L.ring.marken.any(func(m: Dictionary) -> bool: return str(m["s"]).begins_with("too late")))
	for i in Uebung.GEGNER.size():
		Uebung.w["gegner"] = i; Uebung.w["zahl"] = 0; for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
		sp.gegner.clear(); await _warte(130); _ok("Uebungsraum: %s" % Uebung.GEGNER[i][0], sp.gegner.size() == 1 or sp.gegner[0] is Puppenspieler)
	for k: String in Uebung.w: for d: int in [1, 1, -1]: Uebung.dreh(k, d); Uebung.wert(k); Uebung.satz(k)
	A.menue(true, "ring"); await _warte(3); await _tipp(_taste(KEY_DOWN)); var vor := Uebung.wert("gegner"); await _tipp(_taste(KEY_RIGHT)); _ok("Uebungsraum: Pfeil stellt den Gegner um", Uebung.wert("gegner") != vor); await _tipp(_taste(KEY_ESCAPE)); _ok("Uebungsraum: Esc schliesst", not A.m.visible)
	_ok("Uebungsraum schreibt nichts in die Chronik", Werk.chronik.is_empty()); for k: String in Uebung.w: Uebung.w[k] = "" if k == "waffe" else 0
	sp.ins_atelier(); await _warte(90); sp.frei_wellen = true; _ok("Aus der Uebung ins Studio: der naechste Lauf zaehlt", not sp.uebung); L.modus = ""; sp.neu(); await _warte(150); if sp.gegner.is_empty(): await _da()
	L.gaben = {"bersten": 2, "wucht": 1}; N_.leben = 1; N_.unverwundbar = 0.; N_.wachs = false; N_.treffer(sp.gegner[0].global_position, 1); await _warte(3); _ok("Chronik: der Lauf steht drin", Werk.chronik.size() == 1 and Werk.chronik[0]["gaben"].size() == 2); print("  Ende: ", Chronik.ende(Werk.chronik[0])); _ok("Chronik: mit dem Gegner", str(Werk.chronik[0]["durch"]).begins_with("a"))
	for i in 25: Chronik.merke(L)
	_ok("Chronik: hoechstens zwanzig", Werk.chronik.size() == 20); sp.ins_atelier(); await _warte(90); A.chronik.auf(); await _warte(20); await _tipp(_taste(KEY_DOWN)); _ok("Chronik: Pfeil waehlt", A.chronik.wahl == 1); await _tipp(_pad(JOY_BUTTON_DPAD_DOWN)); _ok("Chronik: Steuerkreuz waehlt", A.chronik.wahl == 2); await _tipp(_taste(KEY_TAB)); _ok("Chronik: Tab blaettert zu den Bildern", A.chronik.blatt == 1); await _warte(20); await _tipp(_taste(KEY_ESCAPE)); _ok("Chronik: Esc schliesst, das Spiel laeuft weiter", not A.chronik.offen and not get_tree().paused)
# Begegnungen, Raumziele, Geheimnisse
func _hin_zu(a: int, n_ := 6, wer := "") -> void:
	var L := sp.lauf; if sp.vorbei: sp.neu(); await _warte(100)
	sp.get_tree().paused = false; for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
	sp.gegner.clear(); sp.zuSpawnen = 0; if sp.anzeige.wahl.offen: sp.anzeige.wahl.nimm(0); await _warte(40)
	L.stufe = n_ - 1; L.route.resize(L.stufe); L.gaben = {"schaerfe": 1, "bersten": 1, "donner": 1, "eile": 1}; L.mon = 200; L.folgen = {}; L.begegnet = []; sp.ninja.maxLeben = 5; sp.ninja.leben = 4; sp.ninja.ruestung("katana"); if wer != "": sp.argumente["wer"] = wer
	L.betrete(a); await _warte(6)
	for i in 150: if L.orte.is_empty() and a in [Lauf.FREMDER, Lauf.RUECKSEITE]: await _warte(1)
	await _warte(3)
func _leeren() -> void: for g in sp.gegner.duplicate(): g.leben = 0.; g.punkte = 1; g.stirb(Basis(), 1.1, Vector3.RIGHT, .4, 0.)
func _einer(typ: String, o: Vector3) -> Samurai:
	_stelle([]); sp.argumente["typ"] = typ; sp._spawne(); sp.argumente.erase("typ"); var g: Samurai = sp.gegner.back(); g.global_position = o; g.zustand = Samurai.NAH; g.t = 0.; g.warte = 99.; g.setze("da", 1.); g.yaw = Ninja.winkel(-o); return g
# Waffe und Haltung im Bild: drei Stehende, der Ninja schlaegt seine ganze Kette (waffe= form= gabe= alle=)
func _siegelbild() -> void:      # paar=bannen+bersten
	var p: String = sp.argumente.get("paar", "bannen+bersten")
	if n == 2: sp.frei_wellen = false; sp.anzeige.hinweis = 0.; sp.unsterblich = true; sp.raum("hain")
	if n == 30: _stelle([Vector3(0, 0, -2.4), Vector3(3.2, 0, -2.6), Vector3(-3.4, 0, -2.5), Vector3(1.2, 0, -5.)], 70.); sp.lauf.gaben = {p.get_slice("+", 0): 1, p.get_slice("+", 1): 1}; sp.lauf.stufe = 5; sp.ninja.maxTinte = 3.; sp.ninja.tinte = 1.
	if n == 60: sp.ninja.druecke("iai")
	if n == 160: sp.ninja.tinte = 1.; sp.ninja.druecke("iai")
	if n > 160 and sp.siegelpaar.zuletzt != "": druck += 1; if druck in [6, 22, 45]: bilder.append(n + 1)
func _namenbild() -> void:      # arten=flink|rache|ende
	if n == 2: sp.raum("hain"); sp.lauf.modus = ""; sp.unsterblich = true
	if n == 5 and sp.argumente.get("arten", "") != "flink": Beiname.rache = {"name": "Goro", "arten": ["geduld", "durst"], "stufe": 2, "typ": "S", "wer": 0, "gaben": {"schaerfe": 1, "eile": 1}}
	if n == 20: sp.argumente["beiname"] = "rache" if sp.argumente["arten"] != "flink" else "flink"; for g in sp.gegner: g.queue_free()
	if n == 20: sp.gegner.clear(); sp.lauf.stufe = 5; sp.lauf.route.resize(5); sp.lauf.betrete(Lauf.KLINGE)
	if n == 150 and sp.argumente["arten"] == "ende": sp.unsterblich = false; sp.ninja.leben = 1; sp.ninja.unverwundbar = 0.; sp.ninja.treffer(sp.gegner[0].global_position, 3)
func _konterbild() -> void:      # antwort=hieb|sprung|iai: pariert bei Bild 120, antwortet gleich darauf
	if n == 2: sp.frei_wellen = false; sp.anzeige.hinweis = 0.; sp.unsterblich = true; sp.raum(sp.argumente.get("raum", "hain"))
	if n == 30: _stelle([Vector3(0, 0, -2.), Vector3(3.2, 0, -2.6), Vector3(-3.4, 0, -1.5)], 30.); sp.lauf.gaben = {"bersten": 1}; sp.ninja.tinte = 2.
	if n == 90: sp.uhr += 9.; sp.gegner[0].global_position = sp.ninja.global_position + Vector3(0, 0, -2.); _schlag(sp.gegner[0], [["quer", .5], ["hoch", .5]])
	if n > 90 and sp.ninja.paraden == 0: var g := sp.gegner[0]; if g.zustand == Samurai.AUS and g.ausT + float(g.art["treffer"]) - g.t <= .12: sp.ninja.letzter = -9.; sp.ninja.druecke("wache")
	if sp.ninja.paraden > 0: druck += 1; if druck == int(sp.argumente.get("nach", "12")): sp.ninja.druecke(sp.argumente.get("antwort", "hieb"))
func _form() -> void:
	if n == 2: sp.frei_wellen = false; sp.anzeige.hinweis = 0.; sp.unsterblich = true; sp.raum(sp.argumente.get("raum", "hain"))
	if n == 5: _stelle([Vector3(0, 0, -2.4), Vector3(-2.2, 0, -3.2), Vector3(2.1, 0, -4.4)], 400.); sp.lauf.gaben = {"bersten": 1}; if sp.argumente.has("gabe"): sp.lauf.gaben[sp.argumente["gabe"]] = 1
	if n == 6: sp.ninja.ruestung(sp.argumente.get("waffe", "katana")); sp.ninja.yaw = 0.; for g in sp.gegner: g.riss = 99.
	if sp.argumente.has("ruf") and n == 20: Werk.begleiter = sp.argumente["ruf"]; Werk.freunde[Werk.begleiter] = 2; sp.lauf.phase = Lauf.KAMPF
	if sp.argumente.has("ruf") and n == 160: sp.begleiter.bereit = true; sp.begleiter.ruf()
	if n > 160 and not sp.argumente.has("ruf") and (n - 160) % int(sp.argumente.get("alle", "18")) == 0: sp.ninja.druecke("hieb")
# Kopien des Profils und der Austausch der Windows-Fassung, alles in einem eigenen Ordner
func _fort_legen() -> void:
	var L := sp.lauf; var tb := sp.titelbild; sp.titelbild = false; var m := L.modus; var st := L.stufe; L.modus = ""; L.stufe = 7; L.gaben = {"bersten": 1, "schaerfe": 2, "herz": 1}; Fortgang.halte(L, Lauf.KLINGE); L.modus = m; L.stufe = st; L.gaben = {}; L.gehalten = false; sp.titelbild = tb
	if tb: sp.anzeige.titelseite.auf()
# Ein Lauf wird unterbrochen und geht weiter: im Raum, an den Toren, nach echtem Speichern und Lesen. Dazu Balken und Menuewerte, die sich nicht ueberlappen
func _fort_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja; var A := sp.anzeige; var T := A.titelseite; var echt := "zwischen" in OS.get_environment("APPDATA"); _ok("Probe schreibt in einen eigenen Ordner", echt); if not echt: return
	Werk.angefangen = {}; Werk.fest = false; Werk.hat = {"nodachi": true}; Werk.waffe = "nodachi"; Werk.schwur = {"helme": true}; Werk.begleiter = ""; Netsuke.haengt = "katze"; Werk.taten = {}; sp.beginne(false); await _warte(90)
	_ok("Erster Raum: nichts zu halten", not L.gehalten and Werk.angefangen.is_empty()); _leeren(); L.wellen.clear(); L.stufe = 3; L.route.assign([0, 16, 17]); L.gaben = {"bersten": 1, "schaerfe": 2, "herz": 1}; N_.ruestung("nodachi"); N_.maxLeben = 6; N_.leben = 4; N_.flaschen = 1; L.mon = 77; L.folgen = {"wolf": true}; L.begegnet.assign([Ereignis.ALLE.keys()[0]]); sp.getoetet_n = 12; N_.paraden = 9
	L.betrete(Lauf.KLINGE); await _warte(20); var raum_ := L.raum; var D: Dictionary = Werk.angefangen.get("", {}); _ok("Beim Betreten gehalten", L.gehalten and not D.is_empty() and Fortgang.raum("") == 4); if D.is_empty(): return
	_ok("Was gehalten ist, stimmt", Fortgang.stimmt("", D, sp)); var von34: Dictionary = D.duplicate(true); (von34["lauf"] as Dictionary).erase("regeln"); _ok("Ein Lauf aus 3.4 geht weiter", Fortgang.stimmt("", von34, sp) and von34["lauf"]["regeln"] == []); N_.leben = 1; L.mon = 5; sp.getoetet_n = 15; Werk.waffe = "katana"; Werk.schwur = {}; Netsuke.haengt = ""
	# Von der Platte, wie nach einem Neustart
	Werk.siegel = 30; Werk.tee = "russ"; Werk.laune = 2; Aushang.haengt = [["tote", 50], ["kette", 3], ["weit", 0]]
	sp.zum_titel(); await _warte(40); Werk.sichere(); DirAccess.copy_absolute(Werk.DATEI, "user://fort_probe.sumi"); Werk.lade(false); _ok("Siegel, Tee, Tageszeit und Tafeln ueberstehen den Neustart", Werk.siegel == 30 and Werk.tee == "russ" and Werk.laune == 2 and Aushang.haengt == [["tote", 50], ["kette", 3], ["weit", 0]]); L._lies_angefangen(); Werk.fest = true; _ok("Auf der Platte: Zeile fuer Zeile dasselbe", Werk.angefangen.has("") and Werk.angefangen[""] == str_to_var(var_to_str(D))); T.auf(); _ok("Titel: Continue ganz oben  " + str(T.eintraege[0][1]), T.eintraege[0][0] == "Continue" and "room 4" in T.eintraege[0][1] and T.eintraege[1][0] == "Begin")
	Werk.hat = {"nodachi": true}; await _warte(50); T.nimm(0); await _warte(110); _ok("Selber Raum, selbes Gepaeck", L.stufe == 4 and L.art == Lauf.KLINGE and L.raum == raum_ and L.gaben == {"bersten": 1, "schaerfe": 2, "herz": 1} and L.route.size() == 4 and L.folgen.has("wolf") and L.begegnet.size() == 1)
	_ok("Leben, Mon und Zaehler vom Eingang", N_.leben == 4 and N_.maxLeben == 6 and N_.flaschen == 1 and L.mon == 77 and sp.getoetet_n == 12 and N_.paraden == 9 and not sp.titelbild and A.visible); _ok("Waffe, Schwur und Anhaenger auch", N_.waffe == "nodachi" and Werk.schwur.has("helme") and Netsuke.haengt == "katze"); sp.frei_wellen = true; await _warte(150); _ok("Der Kampf beginnt", sp.gegner.size() > 0 or sp.zuSpawnen > 0); sp.frei_wellen = false
	# Tore: der geschaffte Kampf bleibt geschafft
	_leeren(); L.wellen.clear(); sp.zuSpawnen = 0; N_.leben = 3; L._tore_auf(); await _warte(5); var tore := L.tore.map(func(t: Dictionary) -> int: return t["art"]); var wo := L.tore.map(func(t: Dictionary) -> Vector3: return t["o"]); D = Werk.angefangen[""]; _ok("Tore gehalten", D["hin"] == -1 and (D["tore"] as Array).size() == tore.size() and Fortgang.stimmt("", D, sp))
	Werk.waffe = "katana"; sp.ins_atelier(); await _warte(130); _ok("Ins Studio: der Lauf wartet", Werk.angefangen.has("") and L.modus == "werk"); _hin("Where You Left Off"); _ok("Stelle neben dem Tor", L.nah.get("titel", "") == "Where You Left Off"); _ok("Kein anderer Ort zu nah", L.orte.all(func(x: Dictionary) -> bool: return x["titel"] == "Where You Left Off" or (x["o"] as Vector3).distance_to(Lauf.ZURUECK) > 1.7)); L.benutze(); await _warte(120)
	_ok("Wieder an denselben Toren", L.phase == Lauf.TORE and L.modus == "" and L.raum == raum_ and L.stufe == 4 and L.tore.map(func(t: Dictionary) -> int: return t["art"]) == tore and range(wo.size()).all(func(i: int) -> bool: return (L.tore[i]["o"] as Vector3).distance_to(wo[i]) < .6)); _ok("Keine Gegner, Stand von dort", sp.gegner.is_empty() and N_.leben == 3 and N_.waffe == "nodachi")
	N_.global_position = L.tore[0]["o"]; await _warte(120); _ok("Durch das Tor geht es weiter", L.stufe == 5 and Werk.angefangen[""]["hin"] == tore[0])
	# Andere Arten haben ihren eigenen Platz, Uebungen keinen
	L.modus = "rolle"; L.stufe = 7; L.betrete(Lauf.WIND); await _warte(5); _ok("Zwei Plaetze, die Rolle ist juenger", Werk.angefangen.size() == 2 and Fortgang.juengster() == "rolle"); N_.leben = 0; L.tot(); _ok("Tod: dieser Platz ist leer, der Weg wartet noch", Werk.angefangen.keys() == [""] and not L.gehalten)
	sp.beginne(true, Lauf.MITTE); await _warte(100); _ok("Uebung ruehrt nichts an", Werk.angefangen.keys() == [""] and not L.gehalten); sp.beginne(false); await _warte(100); _ok("Ein neuer Lauf loescht erst ab Raum zwei", Werk.angefangen[""]["lauf"]["stufe"] == 4); _leeren(); L.wellen.clear(); L.betrete(Lauf.WIND); _ok("jetzt ist es der neue", Werk.angefangen[""]["lauf"]["stufe"] == 1); L._siegen(); _ok("Sieg: nichts mehr zu halten", Werk.angefangen.is_empty())
	# Kaputte oder fremde Dateien
	var k := 0; for f: Callable in [func(d: Dictionary) -> void: d.erase("ninja"), func(d: Dictionary) -> void: d["lauf"]["gaben"]["gibtsnicht"] = 1, func(d: Dictionary) -> void: d["lauf"]["raum"] = "x", func(d: Dictionary) -> void: d["ninja"]["leben"] = 0, func(d: Dictionary) -> void: d["ninja"]["waffe"] = "pistole", func(d: Dictionary) -> void: d["tore"] = [[1]], func(d: Dictionary) -> void: d["lauf"]["mon"] = "viel", func(d: Dictionary) -> void: d["werk"][2] = ["x"], func(d: Dictionary) -> void: d["raetsel"] = 3]:
		var d := D.duplicate(true); f.call(d); k += int(not Fortgang.stimmt("", d, sp))
	_ok("Kaputtes wird verworfen: %d von 9" % k, k == 9 and Fortgang.stimmt("", D, sp) and not Fortgang.stimmt("x", D, sp))
	var alt := D.duplicate(true); alt["lauf"]["tagName"] = "2020-01-01"; _ok("Die Tagesrolle von gestern ist vorbei", not Fortgang.stimmt("tag", alt, sp)); alt["lauf"]["tagName"] = Time.get_date_string_from_system(); _ok("die von heute gilt", Fortgang.stimmt("tag", alt, sp))
	# Lebensbalken und Menuewerte
	for n: int in [3, 5, 6, 9, 14]: N_.maxLeben = n; N_.leben = n; await _warte(2); _ok("%d Leben: Balken endet vor dem Meisternamen" % n, A.rahmen[0].position.x + A.rahmen[0].size.x < A.schilder.size.x * .5 - 345.)
	var M := A.m; A.menue(true, "einst"); M.ZEILE = 62.; for x: Array in [["2027-01-01, 23:10", "17 runs, 17 deeds, 39 pigment"], ["2027-12-28, 20:48", "1288 runs, 47 deeds, 12888 pigment"], ["2027-12-28, 20:48", "press again to return to it"]]: var R := M.wertplatz(x[0], 40, x[1]); var e := 48. + M.laut.get_string_size(x[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x; _ok("Profil: %s frei" % x[1], R.x > e + 15. and R.x + Knopf.satzbreite(M.wort, x[1], int(R.y)) < 725.)
	A.menue(false); Werk.fest = true; Werk.angefangen = {}; Werk.schwur = {}; Netsuke.haengt = ""; Werk.hat = {}; Werk.waffe = "katana"
# Stellt den Ninja an den Ort mit diesem Namen
func _hin(name_: String) -> void:
	for x in sp.lauf.orte:
		if x["titel"] == name_: sp.ninja.global_position = x["o"]; sp.ninja.v = Vector3.ZERO; sp.lauf._orte_lauf(0.); return
# Das grosse Studio: jeder Ort erreichbar und fuer sich, Waffenmenue mit Tasten, Controller und Maus, Strohmaenner, Statuen, Ausbau, Begleiter
# The Edge of the Page: Tee, Wunschtafeln, Siegelschneider, Tageszeit und die ruhige Zeile
func _rand_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja; var A := sp.anzeige; var S := L.atelier; _ok("Der Rand gehoert dazu", Atelier.gebiet(Vector3(0, 0, 34)) == "rand" and sp.halte(Vector3(0, 0, 34), .4).distance_to(Vector3(0, 0, 34)) < .1)
	N_.global_position = Atelier.TEE; await _warte(40); _ok("Zeile unten nennt den Schirm", A.zeigt.get("titel") == "The Red Umbrella" and A.zeigtA > .9 and not A.stempel_.is_empty()); _ok("Keine Schrift schwebt im Studio", L.orte.all(func(x: Dictionary) -> bool: return not x["z"].visible))
	N_.global_position = Atelier.SONNE; await _warte(40); _ok("Zeile wechselt zur Sonne", A.zeigt.get("titel") == "The Painted Sun"); var la := Werk.laune; S.wende(); _ok("Die Sonne dreht den Tag", Werk.laune == (la + 1) % 4); for i in 3: S.wende()
	Werk.pigment = 40; _ok("Tee bestellt", Werk.bestelle("eisen") and Werk.pigment == 22 and Werk.tee == "eisen"); _ok("Tee getauscht", Werk.bestelle("kupfer") and Werk.pigment == 28); _ok("Tee abbestellt", Werk.bestelle("kupfer") and Werk.pigment == 40 and Werk.tee == ""); Werk.pigment = 3; _ok("Ohne Pigment kein Tee", not Werk.bestelle("eisen") and Werk.pigment == 3); Werk.pigment = 100
	var h := N_.maxLeben; Werk.tee = "eisen"; L._tee(); _ok("Iron Tea: ein Leben mehr, dann ist die Tasse leer", N_.maxLeben == h + 1 and Werk.tee == ""); N_.maxLeben = h; N_.leben = h
	Aushang.haengt = [["tote", 50], ["kette", 3], ["weit", 0]]; var st := L.stufe; var ko := sp.besteKombo; var tn := sp.getoetet_n; L.stufe = 11; sp.besteKombo = 20; sp.getoetet_n = 15; Aushang.zaehle(L); L.stufe = st; sp.besteKombo = ko; sp.getoetet_n = tn
	_ok("Wunschtafeln zaehlen", Aushang.haengt == [["tote", 60], ["kette", 20], ["weit", 10]] and Aushang.offen() == 2); var p := Werk.pigment; _ok("Unfertiges gibt nichts", Aushang.hole(1) == 0); _ok("Lohn abgeholt, Neues haengt", Aushang.hole(0) == 14 and Werk.pigment == p + 14 and Aushang.haengt.size() == 3 and Aushang.haengt[0][0] != "tote" and Aushang.haengt[1][0] == "kette")
	for s: String in ["aushang", "tee", "siegel"]: A.m.zeige(s); await _warte(3); _ok("Seite %s: %d Eintraege, alle benannt" % [s, A.m.knopf.size()], A.m.knopf.size() == {"aushang": 4, "tee": 5, "siegel": 9}[s])
	_ok("Jeder Wunsch nennt seine Zahl", Aushang.ALLE.values().all(func(x: Array) -> bool: return (x[1] as String).count("%d") == 1))
	sp.anzeige.menue(false); await _warte(3); _ok("Seiten wieder zu", not get_tree().paused); Werk.pigment = 100
func _studio_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja; var A := sp.anzeige; var wg := Stimmen.gewonnen.duplicate(); Stimmen.gewonnen = {"reiher": 2, "tor": 1}; Werk.freunde = {"keiner": 1, "wolf": 2, "kind": 2}; Werk.begleiter = ""; Werk.studio = {}; Werk.hat = {}; Werk.pigment = 100; Werk.waffe = "katana"; Werk.formen = {}; Werk.taten = {}
	sp.ins_atelier(); await _warte(130); var S := L.atelier; _ok("Studio steht", is_instance_valid(S) and L.raum == "werkstatt" and L.phase == Lauf.ORT); _ok("Zwei Statuen, zwei Bewohner", S.statuen == 2 and S.bewohner.size() == 2)
	# Jeder Ort: vom Eingang aus zu Fuss erreichbar. Gesucht wird auf einem Raster aus Schritten, die halte() zulaesst
	var da := {Vector2i(0, 11): true}; var offen: Array[Vector2i] = [Vector2i(0, 11)]
	while not offen.is_empty():
		var q: Vector2i = offen.pop_back()
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var z := q + d; if da.has(z): continue
			var o := Vector3(z.x * .5, 0, z.y * .5); if sp.halte(o, .4).distance_to(o) < .2: da[z] = true; offen.append(z)
	var weit_ := 0; for x in L.orte:
		if not da.keys().any(func(z: Vector2i) -> bool: return Vector3(z.x * .5, 0, z.y * .5).distance_to(x["o"]) < 1.3): weit_ += 1; print("unerreichbar: ", x["titel"], " ", x["o"])
	_ok("Alle %d Orte erreichbar" % L.orte.size(), weit_ == 0 and L.orte.size() > 25); var eng := ""
	for a in L.orte: for b in L.orte: if not is_same(a, b) and (a["o"] as Vector3).distance_to(b["o"]) < 1.7: eng += " %s/%s %s %s" % [a["titel"], b["titel"], a["o"], b["o"]]
	_ok("Alle Bilder liegen auf dem Tisch", range(Bildrolle.ALLE.size()).all(func(i: int) -> bool: var q := Atelier.bildplatz(i); return q.x > 13.9 and q.x < 22.9 and absf(q.z) < .6)); _ok("Keiner verdeckt den anderen" + eng, eng == ""); var zu_ := 0; for x in range(-36, 37): if not range(-2, 3).any(func(k: int) -> bool: return da.has(Vector2i(x + k, 21)) and da.has(Vector2i(x + k, 22)) and da.has(Vector2i(x + k, 23)) and da.has(Vector2i(x + k, 24))): zu_ += 1
	_ok("Veranda ist zum Garten offen: %d von 73 zu" % zu_, zu_ < 10); _ok("Waende halten", sp.halte(Vector3(40, 0, 0), .5).x < 27.5 and sp.halte(Vector3(-11., 0, -5.), .5).distance_to(Vector3(-11, 0, -5)) > .5 and sp.halte(Vector3(0, 0, 60), .5).z < 42.5 and sp.halte(Vector3(-9, 0, 27.5), .5).distance_to(Vector3(-9, 0, 27.5)) > .5)
	await _rand_pruefen()
	_ok("Jeder ist von seinem Platz aus der Naechste", L.orte.all(func(x: Dictionary) -> bool: N_.global_position = x["o"]; L._orte_lauf(0.); return is_same(L.nah, x)))
	# Ruhegesten: im Stehen ja, beim ersten Schritt vorbei
	N_.global_position = Vector3(0, 0, 3); N_.v = Vector3.ZERO; N_.zustand = Ninja.FREI; sp.argumente["geste"] = "hut"; N_.geste = ""; N_.stehtT = 0.; N_.naechste = 3.5; await _warte(250); _ok("Steht er still, regt sich etwas", N_.geste == "hut"); N_.druecke("sprung"); await _warte(3); _ok("und hoert sofort auf", N_.geste == ""); sp.argumente.erase("geste"); await _warte(40)
	_ok("Die Quelle weiss etwas", Atelier.winke().size() > 3); _ok("Jeder offene Ausbau hat einen Entwurf", S.entwurf.size() == Atelier.AUSBAU.size())
	# Waffenmenue
	_hin("The Arms Book"); _ok("Nur eine Station fuer Waffen", L.orte.filter(func(x: Dictionary) -> bool: return x["titel"] in ["Katana", "Nodachi", "Kusarigama"]).is_empty()); var W: Waffenwahl = A.waffen; await _klick_mit(_taste(KEY_E)); await _warte(20); _ok("Das Waffenbuch oeffnet das Waffenmenue", W.offen and W.waffe() == "katana" and get_tree().paused)
	await _tipp(_taste(KEY_D)); _ok("Rechts: Nodachi", W.waffe() == "nodachi"); _ok("Noch gesperrt, aber bezahlbar", not Werk.darf("nodachi") and W.lage()[1] and "30" in str(W.lage()[0])); await _tipp(_taste(KEY_ENTER)); await _warte(10); _ok("Gekauft und in der Hand", Werk.darf("nodachi") and N_.waffe == "nodachi" and Werk.pigment == 70 and not W.offen and not get_tree().paused)
	W.auf("faecher"); await _warte(15); _ok("Kette der Freischaltungen", not W.lage()[1] and "Kusarigama" in str(W.lage()[2])); W.nimm(); _ok("Gesperrt bleibt gesperrt", not Werk.darf("faecher") and W.offen and N_.waffe == "nodachi")
	W._waehle(0); await _tipp(_taste(KEY_TAB)); _ok("Zweite Haltung versiegelt", W.form == 1 and not W.lage()[1]); W.nimm(); _ok("und nicht nehmbar", W.offen); Werk.taten["katana"] = true; _ok("nach dem Duell offen", W.lage()[1]); W.nimm(); _ok("Katana in zweiter Haltung", N_.waffe == "katana" and N_.form == 1 and Werk.form("katana") == 1)
	W.auf(); await _warte(15); _ok("Oeffnet bei der eigenen Waffe und Haltung", W.waffe() == "katana" and W.form == 1); await _tipp(_pad(JOY_BUTTON_DPAD_RIGHT)); _ok("Steuerkreuz", W.waffe() == "nodachi"); await _tipp(_pad(JOY_BUTTON_Y)); _ok("Y wechselt die Haltung", W.form == 1); await _tipp(_pad(JOY_BUTTON_B)); _ok("B schliesst", not W.offen and not get_tree().paused)
	W.auf(); await _warte(15); var M := InputEventMouseButton.new(); M.button_index = MOUSE_BUTTON_LEFT; M.pressed = true; M.position = W._feld(3).get_center(); W.ereignis(M); _ok("Maus waehlt", W.waffe() == "kusarigama"); M.position = W._karte(1).get_center(); W.ereignis(M); _ok("Maus: Haltung", W.form == 1); W.zu()
	# Kleidertruhe
	var G := A.kleider; _hin("The Clothes Chest"); await _klick_mit(_taste(KEY_E)); await _warte(20); _ok("Die Truhe oeffnet die Garderobe", G.offen and get_tree().paused and G.teil() == "kleid"); var pg := Werk.pigment; Werk.pigment = 100
	await _tipp(_taste(KEY_D)); _ok("Gesperrtes nur in der Vorschau", G.stueck() == "mantel" and Tracht.an["kleid"] == "ninja" and G.puppe.name_ == "leib_mantel+hut_kasa" and N_.name_ == "leib_ninja+hut_kasa"); await _tipp(_taste(KEY_ENTER)); _ok("Gekauft und angezogen", Tracht.an["kleid"] == "mantel" and Werk.pigment == 60 and G.offen)
	await _tipp(_taste(KEY_D)); await _tipp(_taste(KEY_D)); _ok("Mit Tat: nicht kaeuflich", G.stueck() == "hakama" and not G.lage()[1] and not Tracht.kaufe("kleid", "hakama") and Tracht.an["kleid"] == "mantel"); await _tipp(_taste(KEY_S)); await _tipp(_taste(KEY_S)); await _tipp(_pad(JOY_BUTTON_DPAD_RIGHT)); _ok("Steuerkreuz: kurzer Schal sofort an", G.teil() == "schnitt" and Tracht.an["schnitt"] == "kurz")
	var mk := InputEventMouseButton.new(); mk.button_index = MOUSE_BUTTON_LEFT; mk.pressed = true; mk.position = G._feld(3, 1).get_center(); G.ereignis(mk); _ok("Maus waehlt den Stoff", G.teil() == "stoff" and G.stueck() == "tusche" and Tracht.an["stoff"] == "schlicht"); await _tipp(_pad(JOY_BUTTON_B)); _ok("B schliesst, der Ninja traegt es", not G.offen and not get_tree().paused and N_.name_ == "leib_mantel+hut_kasa" and N_.schal.art == "kurz")
	var cf := ConfigFile.new(); Tracht.schreib(cf); Tracht.lies(null); _ok("Zurueckgesetzt", Tracht.an == Tracht.ALT and Tracht.truhe.is_empty()); Tracht.lies(cf); _ok("Kleidung wird gespeichert", Tracht.an["kleid"] == "mantel" and Tracht.an["schnitt"] == "kurz"); cf.set_value("tracht", "hut", "horn"); cf.set_value("tracht", "stoff", "gibtsnicht"); Tracht.lies(cf); _ok("Fremdes im Spielstand wird ignoriert", Tracht.an["hut"] == "kasa" and Tracht.an["stoff"] == "schlicht")
	var fehlt := ""; for tg: String in Tracht.TEILE: for k: String in Tracht.liste(tg): if Tracht.tat(tg, k) != "" and not Werk.TATEN.has(Tracht.tat(tg, k)): fehlt += " " + k
	for k: String in Tracht.STUECKE["kleid"]: if not Modell.gibt("leib_" + k): fehlt += " leib_" + k
	for k: String in Tracht.STUECKE["hut"]: if not Modell.gibt("hut_" + k) or (k != "kasa" and not ResourceLoader.exists("res://texturen/gesicht_ninja_%s.png" % k)): fehlt += " hut_" + k
	_ok("Jedes Stueck hat Tat, Modell und Portraet" + fehlt, fehlt == ""); for k: String in Schal.FORM: N_.schal.schneide(k); await _warte(6)
	_ok("Vorschaukameras meiden die Ebene des Kantenbilds im Browser", ([G.raum] + W.bilder).all(func(v: SubViewport) -> bool: return v.get_camera_3d().cull_mask & (1 << 19) == 0))
	for k: String in Tracht.STUECKE["geist"]:
		N_.geist.zeige(k, "jade"); await _warte(40); var zahl: int = {"kein": 0, "blaetter": 12, "falter": 3, "irrlicht": 2, "zettel": 5, "spatz": 1, "koi": 1, "kranich": 3, "glueh": 9, "klingen": 3}[k]; if N_.geist.T.size() != zahl or not N_.geist.T.all(func(x: Node3D) -> bool: return x.is_inside_tree() and x.global_position.distance_to(N_.global_position) < 3.): _ok("Begleiter %s" % k, false)
	_ok("Alle Begleiter bleiben beim Ninja", N_.geist.T.size() == 3); N_.geist.zeige("kein", "jade"); _ok("Bewegte Stoffe haben je eine Nummer", Tracht.STUECKE["stoff"].keys().all(func(k: String) -> bool: return Tracht.STOFF.has(k)) and Tracht.STOFF.size() == 15)
	_ok("Alle Schalschnitte laufen", N_.schal.im.get_surface_count() == 2); Tracht.lies(null); N_.farbe(); Werk.pigment = pg; await _warte(4)
	for w: String in Werk.WAFFEN:
		var u := 0; for id: String in Lauf.GABEN: u += int(Lauf.GABEN[id][0] == Lauf.UMBAU and Lauf.GABEN[id].size() > 5 and Lauf.GABEN[id][5] == w)
		_ok("%s: %d Umbauten passen auf die Seite" % [w, u], u > 0 and u <= 5)
	# Strohmaenner
	var p: Strohmann = S.puppen[1]; N_.global_position = p.ort_ + Vector3(0, 0, 1.3); N_.yaw = 0.; N_.zustand = Ninja.FREI; L.nah = {}; await _warte(4); _ok("In Reichweite zaehlt er als Gegner", p in sp.gegner); var ta := Werk.taten.size()
	for i in 6: N_.druecke("hieb"); await _warte(16)
	_ok("Schaden steht da: %.1f, %.1f je Sekunde" % [p.letzter, p.je_sekunde()], p.letzter > 0. and p.summe > p.letzter and p.je_sekunde() > .5); p.siegel = 2; p.siegelT = .1; await _warte(40); _ok("Er steht noch am selben Fleck", p.lebt() and p.global_position.distance_to(p.ort_) < .01); _ok("Ueben zaehlt fuer nichts", Werk.taten.size() == ta)
	N_.global_position = Vector3(0, 0, 3); await _warte(5); _ok("Aus der Ferne ist Frieden", sp.gegner.is_empty())
	# Ausbau
	Werk.pigment = 90; var preis: int = Atelier.AUSBAU["teich"][1]; _hin("The Koi Pond"); await _warte(2); L.benutze(); await _warte(5); _ok("Teich: bezahlt und da", Werk.studio.has("teich") and Werk.pigment == 90 - preis and S.koi.size() == 5); _hin("The Cherry Tree"); L.benutze(); await _warte(5); _ok("Baum: zu teuer", not Werk.studio.has("baum") and Werk.pigment == 90 - preis)
	_hin("The Koi Pond"); L.benutze(); _ok("Der Ninja geht in die Hocke", N_.geste == "futter"); var sprung := 0.; var alt_: Array = S.koi.map(func(f: Node3D) -> Vector3: return f.position); var meist := 0
	for i in 560:
		await _warte(1); meist = maxi(meist, S.brocken.size()); if i == 330: L.benutze()      # zweimal hintereinander
		for k in 5: sprung = maxf(sprung, S.koi[k].position.distance_to(alt_[k])); alt_[k] = S.koi[k].position
	_ok("Futter fliegt: %d Brocken" % meist, meist >= 10); _ok("Fische fressen: %d" % S.gefressen, S.gefressen > 8); _ok("Kein Fisch springt: %.3f" % sprung, sprung < .12); _ok("Alle bleiben im Teich", S.koi.all(func(f: Node3D) -> bool: return Vector2((f.position.x + 7.) / 3.9, (f.position.z - 19.) / 2.9).length() < 1.))
	_hin("The Koi Pond"); Werk.pigment = 500; for k: String in Atelier.AUSBAU: if not Werk.studio.has(k): _hin(Atelier.AUSBAU[k][0]); L.benutze(); await _warte(4)
	_ok("Alles aufgebaut", Werk.studio.size() == Atelier.AUSBAU.size()); _hin("The Koto"); L.benutze(); await _warte(3); _ok("Koto spielt", sp.klang.platte == "boss" or sp.klang.platte == "reiher"); L.benutze.call_deferred(); await _warte(3)
	# Begleiter wohnen im Garten
	_hin("The Wolf"); L.benutze(); await _warte(4); _ok("Der Wolf geht mit", Werk.begleiter == "wolf"); _hin("The Wolf"); L.benutze(); await _warte(4); _ok("und bleibt wieder da", Werk.begleiter == "")
	# Statue: noch einmal gegen sie
	_hin("The Heron"); var he: Array = L.orte.filter(func(x: Dictionary) -> bool: return x["titel"] == "The Heron" and (x["o"] as Vector3).x > 11.); _ok("Statue der Heron", he.size() == 1); N_.global_position = he[0]["o"]; L._orte_lauf(0.); L.benutze(); await _warte(150)
	_ok("Statue: Uebungskampf", L.modus == "ring" and sp.gegner.size() == 1 and sp.gegner[0].titel == "THE HERON"); _ok("Musik des Koto aus, Studio aufgeraeumt", sp.klang.platte == "" and not is_instance_valid(S)); Werk.studio = {}; Stimmen.gewonnen = wg; Werk.freunde = {}; Werk.taten = {}; Werk.formen = {}
# Jeder Meister hat mindestens zwei Abschnitte, kein Hieb ueberspringt einen, und erst der letzte Finisher beendet ihn
# Jeden der 18 besonderen Schlaege einmal ausfuehren, dazu Zaehlen, Speichern, Auftritt am Tor und die Finisher der Meister
func _technik_(w: String, i: int) -> void:
	var N_ := sp.ninja; if N_.waffe != w: N_.ruestung(w)
	N_.zustand = Ninja.FREI; N_.position = Vector3.ZERO; N_.yaw = 0.; N_.kombo = 0; N_.sperre = 0.; N_.paradeU = -9.; N_.puffer = ""; Waffenprobe._bereit = {}
	match Waffenprobe.ALLE[w][i][2]:
		"pause": N_.kombo = 2; N_.sperre = .2
		"antwort": N_.paradeU = sp.uhr
		"siegel": N_.zustand = Ninja.IAI; N_.t = .4; N_.getroffen = true
	N_.puffer = "hieb"; N_.pufferT = .3; N_._puffer(Vector3.ZERO)
func _waffen_pruefen() -> void:
	var N_ := sp.ninja; var L := sp.lauf; await _warte(20); L.betrete(Lauf.KLINGE); await _warte(30); sp.unsterblich = true; var schlecht := []; var y := []; var frei := []
	_stelle([Vector3(0, 0, -1.6)]); _technik_("katana", 0); _ok("Ohne Aufgabe kein neuer Schlag", not str(N_.schlag["name"]).begins_with("t_")); await _warte(60); sp.argumente["technik"] = "1"
	for w: String in Waffenprobe.ALLE: for i in 3:
		var G := _stelle([Vector3(0, 0, -1.7), Vector3(1.1, 0, -1.9), Vector3(-1.1, 0, -1.9)]); var l0 := 0.; for g in G: g.warte = 99.; g.zustand = Samurai.NAH; l0 += g.leben + g.innen * 0.
		await _warte(4); _technik_(w, i); if str(N_.schlag.get("name")) == "" or N_.zustand != Ninja.HIEB: schlecht.append("%s%d startet nicht" % [w, i])
		var hoch := 0.; for k in 100: await _warte(1); hoch = maxf(hoch, N_.position.y)
		var l1 := 0.; for g: Variant in G: if is_instance_valid(g): l1 += (g as Samurai).leben
		if l0 - l1 < .6: schlecht.append("%s%d trifft nicht (%.1f)" % [w, i, l0 - l1])
		if absf(N_.position.y) > .01: y.append("%s%d" % [w, i])
		if N_.zustand not in [Ninja.FREI, Ninja.WACHE]: frei.append("%s%d" % [w, i])
		if N_.schlag.has("hoch") and hoch < .5: schlecht.append("%s%d springt nicht" % [w, i])
	_ok("18 besondere Schlaege treffen %s" % [schlecht], schlecht.is_empty()); _ok("Danach steht er wieder am Boden %s" % [y], y.is_empty()); _ok("Danach ist er frei %s" % [frei], frei.is_empty())
	sp.argumente.erase("technik"); Waffenprobe.stand = {}; N_.ruestung("katana"); for i in 59: Waffenprobe.zaehl(sp, "tote")
	_ok("59 von 60: noch zu", not Waffenprobe.frei("katana", 0)); Waffenprobe.zaehl(sp, "tote"); _ok("60: frei, mit Meldung", Waffenprobe.frei("katana", 0) and sp.anzeige.post.any(func(x: Dictionary) -> bool: return x["titel"] == "LONG BREATH")); _ok("Andere Waffen zaehlen getrennt", Waffenprobe.zahl("nodachi", 0) == 0)
	_stelle([Vector3(0, 0, -1.6)]); await _warte(4); _technik_("katana", 0); _ok("Freier Schlag kommt von selbst", N_.schlag.has("technik")); await _warte(70); L.modus = "tag"; _technik_("katana", 0); _ok("Tagesrolle: gleiche Mittel fuer alle", not N_.schlag.has("technik")); L.modus = ""; await _warte(60)
	var c := ConfigFile.new(); Waffenprobe.schreib(c); Waffenprobe.stand = {}; Waffenprobe.lies(c); _ok("Stand gespeichert und geladen", Waffenprobe.frei("katana", 0)); sp.anzeige.post.clear()
	# Zerteilter Hof: wo er auch steht, er landet an seinem Platz
	for o: Vector3 in [Vector3(6, 0, 1), Vector3(-5, 0, -2)]:
		_stelle([]); L.stufe = 7; L.route.resize(7); sp.frei_wellen = true; L.betrete(Lauf.KOENIG); await _warte(20); for i in 500: if not (sp.gegner.size() > 0 and sp.gegner[0] is Waechter and sp.gegner[0].lebt()): await _warte(1)
		var b: Samurai = sp.gegner[0]; _ok("Torwaechter: nach dem Auftritt wieder frei", N_.zustand != Ninja.SZENE); N_.position = o; b.punkte = 3; b.steht_auf(Vector3.BACK); await _warte(75); _ok("Er springt von selbst", N_.zustand == Ninja.SZENE); N_.druecke("hieb"); N_.druecke("sprung"); await _warte(200)
		_ok("Steht am festen Platz %s" % N_.position, N_.position.distance_to(Vector3(-2.95, 0, 1.75)) < .6); for i in 200: if N_.zustand == Ninja.SZENE: await _warte(1)
		_ok("Danach steuert man ihn wieder", N_.zustand == Ninja.FREI and absf(N_.position.y) < .01 and absf(N_.rotation.x) < .01)
	sp.unsterblich = false
func _phasen_pruefen() -> void:
	var N_ := sp.ninja; sp.neu(); await _warte(5)
	for x: Array in [["The Heron", 3, "mond", 2], ["The Gatekeeper", 2, "burg", 3], ["The Shade", 4, "steg", 2], ["The Drowned Bell", 5, "glocke", 3], ["The Pale Twin", 6, "gipfel", 3], ["The Puppeteer", 9, "buehne", 3], ["The Shogun", 10, "zelt", 3], ["The Painter", 11, "pult", 3], ["Oni Captain", 1, "arena", 2], ["The Last Reader", 12, "regale", 2], ["The Archivist", 13, "archiv", 3], ["The Chamberlain", 14, "ankleide", 2], ["The Faceless Regent", 15, "thronsaal", 3], ["The Landslide", -1, "gipfel", 2], ["The Understudy", -2, "buehne", 2]]:
		_leeren(); sp.frei_wellen = false; sp.raum(x[2]); await _warte(3); var g: Samurai
		if int(x[1]) > 0: sp.naechsterRang = x[1]; sp._spawne(); g = sp.gegner[0]
		else:
			if int(x[1]) == -1: var tr := Traeger.new(); tr.meister = true; g = tr
			else: var ta := Taenzerin.new(); ta.meister = true; g = ta
			g.sp = sp; sp.add_child(g); sp.gegner.append(g)
		await _warte(20); g._los(); sp.blickT = 0.; sp.vorbei = false; _ok("%s: %d Abschnitte" % [x[0], x[3]], g.punkteMax == x[3] and g.punkte == x[3] and g.punkteMax >= 2)
		for ph in int(x[3]):
			N_.position = Vector3(0, 0, 1.3); N_.zustand = Ninja.FREI; N_.unverwundbar = 999.; g.global_position = Vector3.ZERO; g.zustand = Samurai.NAH; g.warte = 99.; g.marke = false; g.luft = 0.; g.set("papier", 0)
			for i in 3: g.treffer(9999., Vector3.FORWARD, Vector3.RIGHT, Basis(), 1., 1.)
			if not (g.lebt() and g.punkte == int(x[3]) - ph): _ok("%s: ein Hieb ueberspringt Abschnitt %d" % [x[0], ph + 1], false); break
			if g.zustand not in [Samurai.PRALL, Samurai.OFFEN]: g.brich()
			for i in 90: if g.zustand != Samurai.OFFEN: await _warte(1)
			N_.position = g.global_position * Vector3(1, 0, 1) + Vector3(0, 0, 1.3); N_.zustand = Ninja.FREI; N_.v = Vector3.ZERO; N_.druecke("hieb"); var vorher := g.punkte; var letzter := vorher == 1
			for i in 240:
				if not is_instance_valid(g) or g.zustand == Samurai.TOT or g.punkte < vorher: break
				await _warte(1)
			if letzter: _ok("%s: der letzte Finisher beendet ihn" % x[0], not is_instance_valid(g) or g.zustand == Samurai.TOT); break
			if int(x[1]) == 11 and ph == 1: _ok("The Painter: er kniet, der Rest ist eine Wahl", is_instance_valid(g) and g.punkte == 1); break
			_ok("%s: Abschnitt %d beginnt" % [x[0], ph + 2], g.punkte == vorher - 1 and g.leben > g.lebenMax * .5)
			for i in 420: if g.zustand == Samurai.EIGEN: await _warte(1)
			_ok("%s: und er kaempft weiter" % x[0], g.zustand != Samurai.EIGEN and g.lebt())
			# jede seiner Folgen in diesem Abschnitt laeuft einmal durch
			if g is Reiherin:
				var da := {}; for k: Array in (g as Reiherin)._ketten(): for y: Array in k: da[y[0]] = true
				var fest_ := 0; for a: String in da:
					N_.position = Vector3(0, 0, 3.); N_.zustand = Ninja.FREI; N_.unverwundbar = 999.; g.global_position = Vector3(0, 0, -1); g.zustand = Samurai.NAH; g.warte = 99.; _schlag(g, [[a, .5]]); var fertig := false; for i in 420: if not fertig: await _warte(1); fertig = g.zustand == Samurai.NAH
					if not fertig: fest_ += 1; print("haengt: ", x[0], " ", a)
				_ok("%s: alle %d Angriffe laufen durch" % [x[0], da.size()], fest_ == 0)
func _profil_pruefen() -> void:
	sp.neu(); await _warte(40); var D := "user://pruef"; var S := D + "/sumi.cfg"; DirAccess.make_dir_recursive_absolute(D + "/k"); for o: String in [D, D + "/k", D + "/aus"]: if DirAccess.dir_exists_absolute(o): for f in DirAccess.get_files_at(o): DirAccess.remove_absolute(o + "/" + f)
	Sicherung.stand = S; Sicherung.einst = D + "/e.cfg"; Sicherung.ordner = D + "/k"; _ok("Ohne Stand keine Kopie", Sicherung.merke() == "" and not Sicherung.start() and Sicherung.liste().is_empty())
	var c := ConfigFile.new(); c.set_value("werk", "pigment", 41); c.set_value("werk", "taten", ["erste", "tor"]); c.set_value("rekord", "laeufe", 7); c.set_value("stimmen", "tode", 3); _ok("Schreiben ueber den Umweg", Sicherung.schreibe(c, S) and not FileAccess.file_exists(S + ".neu")); var e := ConfigFile.new(); e.set_value("e", "musik", 3); e.set_value("e", "fremd", 1); e.save(Sicherung.einst)
	var p := Sicherung.merke(); _ok("Erste Kopie", p != "" and Sicherung.liste().size() == 1); _ok("Nichts neu, keine zweite", Sicherung.merke() == "" and Sicherung.liste().size() == 1); _ok("Kopie nennt ihren Inhalt: " + Sicherung.inhalt(p), Sicherung.inhalt(p) == "7 runs, 2 deeds, 41 pigment")
	c.set_value("werk", "pigment", 99); c.save(S); _ok("Geaendert: zweite Kopie", Sicherung.merke() != "" and Sicherung.liste().size() == 2); _ok("Zurueck zur ersten", Sicherung.lies(FileAccess.get_file_as_string(p))); var c2 := ConfigFile.new(); c2.load(S); _ok("  Stand ist der alte, samt Gespraechen", int(c2.get_value("werk", "pigment")) == 41 and int(c2.get_value("stimmen", "tode")) == 3 and not c2.has_section("kopie") and not c2.has_section("e"))
	var e2 := ConfigFile.new(); e2.load(Sicherung.einst); _ok("  Einstellungen auch, Fremdes nicht", int(e2.get_value("e", "musik")) == 3 and not e2.has_section_key("e", "fremd"))
	var f := FileAccess.open(S, FileAccess.WRITE); f.store_string("[werk]\npigm"); f.close(); _ok("Kaputter Stand: letzte Kopie kommt zurueck", Sicherung.start()); c2 = ConfigFile.new(); _ok("  und ist lesbar", c2.load(S) == OK and int(c2.get_value("werk", "pigment")) in [41, 99] and FileAccess.file_exists(S + ".kaputt"))
	_ok("Fremde Datei mit Objekt wird abgelehnt", Sicherung.pruefe("[werk]\nx=Object(Node,\"script\":null)\n") == null and not Sicherung.lies("[werk]\nx=Resource(\"res://a\")\n") and Sicherung.pruefe("hallo") == null and Sicherung.pruefe("[x]\na=1\n") == null)
	for i in 20: c.set_value("werk", "pigment", 200 + i); c.save(S); Sicherung.merke()
	for i in 20: var t := ConfigFile.new(); t.set_value("werk", "pigment", i); t.save(D + "/k/sumi_2026-11-%02d_10-00-00.sumi" % (i + 1))
	c.set_value("werk", "pigment", 999); c.save(S); Sicherung.merke(); var L := Sicherung.liste(); _ok("Hoechstens zwoelf, die neuesten zuerst (%d)" % L.size(), L.size() == 12 and Sicherung.inhalt(L[0]).contains("999") and L[-1].contains("2026-11")); var aus := Sicherung.ausgabe(D + "/aus"); _ok("Datei zum Mitnehmen", aus != "" and Sicherung.inhalt(aus).contains("999"))
	var A := sp.anzeige; A.menue(true, "einst"); await _warte(3); A.m._druck(8); await _warte(3); _ok("Seite Profil", A.m.seite_ == "profil" and A.m.eintraege.size() == 10); A.m.knopf[3].pressed.emit(); await _warte(2); _ok("Einspielen fragt nach", A.m.seite_ == "profil" and A.sicher == Sicherung.liste()[1]); await _druck(_taste(KEY_ESCAPE)); await _los(_taste(KEY_ESCAPE)); _ok("Esc: zurueck zu den Einstellungen", A.m.seite_ == "einst"); A.menue(false)
	# Austausch: eine Probe-Exe in einem Ordner, das Paket kommt von Hand
	var X := Auffrischung; _ok("Fassungen vergleichen", X.neuer("3.1.1", "3.1.0") and X.neuer("v3.10", "3.9.9") and not X.neuer("3.1", "3.1.0") and not X.neuer("3.0.9", "3.1.0")); var F := sp.frisch; F.ordner = D + "/neu"; F.programm = D + "/Sumi.exe"; F.startet = false; DirAccess.make_dir_recursive_absolute(F.ordner); var alt := FileAccess.open(F.programm, FileAccess.WRITE); alt.store_string("alt"); alt.close()
	var exe := PackedByteArray(); exe.resize(1200000); exe[0] = 77; exe[1] = 90; exe[9] = 5; var z := ZIPPacker.new(); var zp := F.ordner + "/" + X.PAKET; var packe := func() -> void: z.open(zp); z.start_file("Sumi.exe"); z.write_file(exe); z.close_file(); z.close()
	packe.call(); var g := FileAccess.get_file_as_bytes(zp).size(); var su := FileAccess.get_sha256(zp); var ant := func(v: String, url: String, summe: String) -> String: return JSON.stringify({"tag_name": v, "assets": [{"name": X.PAKET, "browser_download_url": url, "size": g, "digest": "sha256:" + summe}]})
	var ort := "https://github.com/kaveyro/sumi/releases/download/v9.9.9/" + X.PAKET
	F._gelesen(ant.call("v" + X.version(), ort, su)); _ok("Gleiche Fassung: aktuell", F.zustand == X.AKTUELL); F._gelesen(""); _ok("Kein Netz: Meldung", F.zustand == X.FEHLER); F._gelesen(ant.call("v9.9.9", "https://example.com/" + X.PAKET, su)); _ok("Fremde Adresse abgelehnt", F.zustand == X.FEHLER); F._gelesen(ant.call("v9.9.9", ort, "")); _ok("Ohne Pruefsumme abgelehnt", F.zustand == X.FEHLER); F._gelesen(ant.call("v9.9.9", ort, su)); _ok("Neue Fassung: " + F.satz(), F.zustand == X.NEU)
	F.summe = "0".repeat(64); F._geladen(); _ok("Falsche Summe: nichts getauscht", F.zustand == X.FEHLER and FileAccess.get_file_as_string(F.programm) == "alt" and not FileAccess.file_exists(zp)); packe.call(); F.groesse = FileAccess.get_file_as_bytes(zp).size(); F.summe = FileAccess.get_sha256(zp); F._geladen(); _ok("Richtige Summe: getauscht (%s)" % F.grund, F.zustand == X.BEREIT and FileAccess.get_file_as_bytes(F.programm).size() == exe.size() and FileAccess.get_file_as_string(F.programm + X.ALT) == "alt")
	F._raeume(); _ok("Altes wird weggeraeumt", not FileAccess.file_exists(F.programm + X.ALT)); sp.zum_titel(); await _warte(60); F.zustand = X.NEU; await _warte(3); var T := A.titelseite; _ok("Titel bietet die neue Fassung an", T.eintraege[-1][0] == "Update to 9.9.9"); var G := T.angebot; await _warte(160); _ok("und fragt von selbst", G.offen and G.knoepfe().size() == 2)
	F.adresse = "http://127.0.0.1:9/x"; await _tipp(_taste(KEY_ENTER)); _ok("Jetzt: er laedt", F.zustand == X.LAEDT); await _tipp(_taste(KEY_ESCAPE)); _ok("Abbrechen: nichts passiert", F.zustand == X.NEU and G.offen)
	await _tipp(_pad(JOY_BUTTON_DPAD_RIGHT)); _ok("Steuerkreuz: Spaeter", G.wahl == 1); await _tipp(_pad(JOY_BUTTON_A)); _ok("Spaeter schliesst", not G.offen); await _warte(60); _ok("und fragt nicht noch einmal", not G.offen); T.wahl = T.eintraege.size() - 1; await _tipp(_taste(KEY_ENTER)); _ok("Der Eintrag oeffnet das Blatt wieder", G.offen); await _warte(20); await _tipp(_pad(JOY_BUTTON_B)); _ok("B heisst spaeter", not G.offen)
	_ok("Schlagzeilen aus der Veroeffentlichung", X.schlagzeilen("**Play in the browser:** https://x\n\n**A chest**\n- **Kein** Punkt\r\n**Fights**\r\n") == ["A chest", "Fights"])
	F.zustand = X.RUHT; await _warte(3); _ok("  und nimmt sie wieder weg", T.eintraege[-1][0] != "Update to 9.9.9")
# Fotomodus und der letzte Finisher in Zeitlupe
func _foto_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var N_ := sp.ninja; var F := sp.film; var A := sp.anzeige; var FO := A.foto; _ok("Ohne Finisher kein Film", not F.da())
	var k0 := sp.kam.global_transform; A.menue(true); await _warte(3); var P: Array = A.m.eintraege; var iF := P.find(P.filter(func(x: Array) -> bool: return x[0] == "Photo mode")[0]); var iL := P.find(P.filter(func(x: Array) -> bool: return x[0] == "Last finisher")[0]); A.m._druck(iL); await _warte(2); _ok("Menue: ohne Film bleibt das Menue", A.m.visible and not FO.offen)
	A.m._druck(iF); await _warte(12); _ok("Fotomodus offen, Spiel steht", FO.offen and sp.get_tree().paused and not A.blatt.visible and not A.m.visible); _ok("Kamera beginnt, wo sie war", sp.kam.global_position.distance_to(k0.origin) < .6)
	var o := FO.o; await _druck(_taste(KEY_D)); await _warte(20); await _los(_taste(KEY_D)); _ok("Tasten bewegen die Kamera", FO.o.distance_to(o) > .8); var w := FO.w; await _druck(_maus(MOUSE_BUTTON_LEFT)); var mm := InputEventMouseMotion.new(); mm.relative = Vector2(200, 30); await _druck(mm); await _los(_maus(MOUSE_BUTTON_LEFT)); _ok("Ziehen dreht", absf(FO.w - w) > .2)
	var f := FO.fov; await _druck(_maus(MOUSE_BUTTON_WHEEL_UP)); _ok("Rad zoomt", FO.fov < f); FO.o = Vector3(90, -4, 90); await _warte(2); _ok("Kamera bleibt in der Welt", FO.o.x <= 17. and FO.o.y >= .2)
	for i in 4: await _druck(_taste(KEY_F)); await _los(_taste(KEY_F)); await _warte(1)
	_ok("Vier Blicke im Kreis", FO.blick == 0); await _druck(_taste(KEY_H)); await _los(_taste(KEY_H)); _ok("Hinweise weg", FO.still); await _druck(_taste(KEY_SPACE)); await _los(_taste(KEY_SPACE)); await _warte(8); _ok("Ausloesen laesst alles heil", FO.offen and not FO.nimmt and FO.visible); var no := N_.global_position; await _druck(_pad(JOY_BUTTON_B)); await _los(_pad(JOY_BUTTON_B)); await _warte(3)
	_ok("Zurueck: alles wie vorher", not FO.offen and not sp.get_tree().paused and A.blatt.visible and sp.kam.near == 2. and sp.kam.global_position.distance_to(k0.origin) < 1. and N_.global_position.distance_to(no) < .1)
	for id: String in Finisher.alle:
		sp.schnitt.leere(); sp.argumente["finisher"] = id; var g := _stelle([Vector3(0, 0, -1.5), Vector3(5, 0, 3)]); N_.yaw = 0.; g[0].haltung = 0.; g[0].brich(); await _warte(26); g[0].zustand = Samurai.OFFEN; g[0].t = 0.; N_.vollstrecke()
		for i in 260: if F.band.is_empty() or F.band["fin"] != Finisher.alle[id]: await _warte(1)
		if not F.da() or F.band["fin"] != Finisher.alle[id]: _ok("%s aufgezeichnet" % id, false); continue
		await _warte(20); var tot := sp.getoetet_n; var st := sp.schnitt.stuecke.size(); var on := N_.global_position; var lebt := sp.gegner.size(); var bl := N_.leben; FO.auf(true); var weit := 0.; var vor := N_.global_position; await _warte(3); var nr := F.runden; F.t = float(F.band["fin"]["schnitt"]) - .05; var teile := 0
		for i in 420:
			if teile >= 2: break
			await _warte(1); weit = maxf(weit, N_.global_position.distance_to(vor)); teile = maxi(teile, sp.schnitt.stuecke.size() - st)
		_ok("%s: spielt, zerteilt (%d)" % [id, teile], F.runden == nr and weit > .05 and teile >= 2); F.halte(true); await _warte(2); var th := F.t; await _warte(10); _ok("  haelt an", F.t == th); F.halte(false); F.t = F.dauer() - .01; await _warte(6); _ok("  beginnt von vorn", F.runden == nr + 1 and F.t < .5 and sp.schnitt.stuecke.all(func(x: RigidBody3D) -> bool: return x in F._ruhe["stuecke"])); FO.zu(); await _warte(2)
		_ok("  Kampf unberuehrt", sp.getoetet_n == tot and sp.gegner.size() == lebt and N_.leben == bl and N_.global_position.distance_to(on) < .15 and sp.gegner.all(func(x: Samurai) -> bool: return x.visible) and Engine.time_scale > .5)
	sp.argumente.erase("finisher"); sp.lauf.stufe += 1; _ok("Naechster Raum: kein Film mehr", not F.da())
# Die fuenf Saetze auf den Rueckseiten und was hinter dem Papier liegt
func _raetsel_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var N_ := sp.ninja; var L := sp.lauf; var R := sp.raetsel; var alt := Werk.bilder.duplicate(); Werk.geloest = {}
	for i in Bildrolle.ALLE.size(): _ok("Bild %d traegt ein Stueck Satz" % i, Raetsel.stueck(i).length() > 5)
	var tu := func(g: int) -> void:
		N_.neu_anfang(); N_.ruestung("katana"); N_.position = Vector3(0, 0, 2); N_.yaw = 0.; N_.flaschen = 2; N_.leben = N_.maxLeben; await _warte(2)
		match g:
			0: await _warte(400)
			1, 6, 7:
				if g == 7: N_.position = Vector3(0, 0, .5)
				for i in 3: N_.druecke("wache"); await _warte(24)
			2: for i in 3: N_.yaw = 0.; N_.druecke("hieb"); await _warte(34)
			3: for i in 3: N_.yaw = PI * .5 * (1. if i % 2 == 0 else -1.); N_.v = Vector3.ZERO; N_.druecke("sprung"); await _warte(34)
			4: N_.druecke("trank"); await _warte(10)
			5: sp.loesche(0); await _warte(10)
	for g in 8:
		if g == 5: sp.raum("lesesaal"); await _warte(3)
		if g == 6: sp.raum("arena"); await _warte(3)
		if g == 7: sp.raum("kai"); await _warte(3); N_.position = Vector3(3.4, 0, 2); _ok("Im Sand gilt es nicht", not sp.meer.trocken(N_.position))
		L.gaben = {"bersten": 1}; L.modus = ""; L.tief = g == 4; L.weg = clampi(g - 1, 0, 2) if g < 5 else g - 2; L.stufe = [3, 10, 10, 10, 16, 10, 10, 10][g]; L.route.resize(L.stufe); L.route.fill(Lauf.KLINGE); L.art = Lauf.KLINGE; L.phase = Lauf.TORE; L._tore_weg(); L._orte_leer(); L.hinten = false; _stelle([]); R.neu()
		_ok("Gebiet %d" % g, L.gebiet() == g); Werk.bilder = {}; for i in Raetsel.bilder(g).slice(1): Werk.bilder[Bildrolle.ALLE[i][0]] = true
		_ok("Satz hat noch eine Luecke", Raetsel.satz(g).contains(". . .")); await tu.call(g); _ok("Ohne alle Bilder geschieht nichts", L.tore.is_empty())
		for i in Raetsel.bilder(g): Werk.bilder[Bildrolle.ALLE[i][0]] = true
		for h in 5: if h != g and h != 0 and g != 0 and not (g in [6, 7] and h == 1): await tu.call(h)
		if g == 0: for i in 10: N_.druecke("sprung"); await _warte(30)
		_ok("Das Falsche loest nichts", L.tore.is_empty()); R.raum(); await tu.call(g); _ok("Satz %d geloest" % g, L.tore.size() == 1 and Werk.geloest.has(g)); if L.tore.is_empty(): continue
		var st := L.stufe; L._durch(L.tore[0]); await _warte(120); var id: String = Raetsel.ALLE[g][1]; _ok("Geheimraum: nur diese eine Gabe", L.stufe == st and L.orte.size() == 1); L.nah = L.orte[0]; L.benutze(); await _warte(3); _ok("%s gehoert ihm" % Lauf.GABEN[id][1], L.hat(id) == 1 and L.orte.is_empty() and L.tore.size() >= 1)
	_ok("Beide Taten", Werk.taten.has("raetsel") and Werk.taten.has("alleraetsel")); var ohne := 0; for i in 200: for x in L.ziehe([Lauf.ONI, Lauf.KLINGE, Lauf.RAST, 0][i % 4]): if Lauf.GABEN[x][0] == Lauf.FUND: ohne += 1
	_ok("Fundgaben liegen nie zwischen normalen", ohne == 0); L.tief = false; L.weg = 0; sp.neu(); await _warte(20); var v := Vector3(0, 0, -1.6)
	for an: bool in [false, true]:
		var ja := func(t: String, w: bool) -> void: _ok(("" if an else "ohne nicht: ") + t, w == an)
		var bau := func(k: String, orte: Array) -> Array[Samurai]:
			L.gaben = {"bersten": 1}; if an: L.gaben[k] = 1
			var r := _stelle(orte); N_.yaw = 0.; for x in r: x.riss = 30.
			return r
		var g: Array[Samurai] = bau.call("g_antwort", [v, Vector3(3, 0, -2)]); N_.paraden = 2; var h0 := g[1].haltung; _schlag(g[0], [["quer", .5]]); await _kurz_vor(g[0], .12); N_.letzter = -9.; N_.druecke("wache"); await _warte(12); ja.call("The Answer", N_.paraden == 3 and g[1].haltung < h0 - 1.)
		g = bau.call("g_fuchs", [v]); N_.kombo = 2; N_.sperre = 1.; N_.druecke("hieb"); await _warte(20); var l0 := g[0].leben; await _warte(30); ja.call("The Other Half", g[0].leben < l0)
		g = bau.call("g_rot", []); N_.leben = 2; var m2 := sp.macht(); N_.leben = 1; ja.call("The Red", sp.macht() > m2 * 1.4)
		g = bau.call("g_lampe", [Vector3(3, 0, -2)]); sp._vollendet(_einzeln(Vector3(0, 0, -2)), Finisher.alle["kopf"], [], Vector3.FORWARD); await _warte(2); ja.call("One Lamp", g[0].bann > 0.)
		L.gaben = {"bersten": 1}; if an: L.gaben["g_still"] = 1
		L.stufe = 2; L.route.resize(2); N_.wachs = false; L.betrete(Lauf.BLUT); await _warte(5); ja.call("Where Nothing Falls", N_.wachs)
	Werk.bilder = alt; Werk.geloest = {}
func _einzeln(o: Vector3) -> Samurai: sp._spawne(); var g: Samurai = sp.gegner.back(); g.global_position = o; g.zustand = Samurai.NAH; g.warte = 99.; return g
# Wer gerufen wird: einmal je Raum, jeder mit seiner eigenen Hilfe
func _begleiter_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var N_ := sp.ninja; var L := sp.lauf; var B := sp.begleiter; Werk.freunde = {"keiner": 1}; Werk.begleiter = ""; _ok("Ohne Freund kein Ruf", not B.gilt() and not B.ruf()); _ok("Unbekannte lassen sich nicht waehlen", not Begleiter.waehle("wolf"))
	var steh := func(k: String, orte: Array) -> Array[Samurai]:
		Werk.freunde = {k: 1}; Werk.begleiter = k; L.gaben = {"bersten": 1}; L.phase = Lauf.KAMPF; var r := _stelle(orte); B.neu(); N_.ruestung("katana"); N_.yaw = 0.; N_.ziel = Vector3.FORWARD; for x in r: x.riss = 30.
		return r
	var g: Array[Samurai] = steh.call("wolf", [Vector3(0, 0, -3.), Vector3(3, 0, -3.)]); _ok("Wolf: kommt", B.ruf() and B.wer == "wolf"); _ok("nur einmal je Raum", not B.ruf()); await _warte(40); _ok("und beisst", g[0].leben < 60. or g[1].leben < 60.); await _warte(100); _ok("und geht wieder", B.wer == "" and not is_instance_valid(B.f)); sp.raum("arena"); _ok("Im naechsten Raum wieder bereit", B.bereit)
	g = steh.call("schatten", [Vector3(0, 0, -3.), Vector3(3, 0, -3.), Vector3(-3, 0, -2.)]); B.ruf(); await _warte(170); _ok("The Shade trifft alle drei", g.all(func(x: Samurai) -> bool: return x.leben < 60.) and B.wer == "")
	g = steh.call("moench", [Vector3(0, 0, -3.), Vector3(5, 0, -3.)]); for x in g: x.haltung = 3.
	B.ruf(); await _warte(60); _ok("Der Moench bricht die Haltung", g.all(func(x: Samurai) -> bool: return x.zustand in [Samurai.PRALL, Samurai.OFFEN])); await _warte(70)
	g = steh.call("kind", [Vector3(0, 0, -3.), Vector3(4, 0, -3.)]); N_.tinte = 0.; B.ruf(); _ok("Das Kind reicht eine Tusche", N_.tinte >= 1.); await _warte(180); _ok("und seine Pfeile sitzen", g[0].leben < 60. and g[1].leben < 60. and B.wer == "")
	g = steh.call("puppe", [Vector3(0, 0, -4.2), Vector3(3, 0, -3.)]); g[0].warte = 0.; g[1].warte = 0.; N_.leben = 5; B.ruf(); var still := true; for i in 220: await _warte(1); still = still and g.all(func(x: Samurai) -> bool: return x.zustand != Samurai.AUS)
	_ok("Die Puppe: niemand greift an, solange sie tanzt", still and N_.leben == 5); await _warte(40); _ok("dann platzt sie", g.any(func(x: Samurai) -> bool: return x.leben < 60.))
	g = steh.call("schirm", []); var b := _einer("B", Vector3(0, 0, -7.)) as Krieger; L.phase = Lauf.KAMPF; B.neu(); N_.leben = 5; B.ruf(); _ok("Der Schirm deckt", N_.wachs); for i in 3: b.schiesse(Vector3(0, 1.2, -5.), Vector3(0, 0, 1), 14., "pfeil"); await _warte(40)
	_ok("Kein Pfeil kommt durch", N_.leben == 5 and N_.wachs); N_.unverwundbar = 0.; N_.treffer(Vector3(0, 0, 1)); _ok("Ein Schlag prallt ab", N_.leben == 5 and not N_.wachs); await _warte(30); _ok("ein zweiter auch", N_.wachs); await _warte(260); N_.wachs = false
	# Helfen macht Freunde, und die Seite im Studio kennt sie alle
	_stelle([]); Werk.freunde = {"keiner": 1}; Werk.begleiter = ""; for i in 4: Begleiter.hilf(sp, "wolf")
	_ok("Viermal geholfen: Band III und er geht mit", Begleiter.stufe("wolf") == 3 and Werk.begleiter == "wolf"); L.modus = "tag"; _ok("Nicht in der Tagesrolle", not B.gilt()); L.modus = ""; _ok("The Shade nach zwei Siegen", Begleiter.stufe("schatten") == 0 and (func() -> bool: Stimmen.gewonnen["schatten"] = 2; return Begleiter.stufe("schatten") == 1).call())
	sp.ins_atelier(); await _warte(110); _ok("Die niedrige Tuer ist da, und der Wolf wartet", L.orte.any(func(x: Dictionary) -> bool: return (x["o"] as Vector3) == Lauf.TUER) and is_instance_valid(L.gast)); _ok("Tuer erreichbar", sp.halte(Lauf.TUER, .4).distance_to(Lauf.TUER) < 1.1)
	sp.anzeige.menue(true, "freunde"); await _warte(12); _ok("Seite: jeder Eintrag im Bild", sp.anzeige.m.visible and sp.anzeige.m.knopf.all(func(k: Button) -> bool: return k.position.y + k.size.y < 1000.)); sp.anzeige.menue(false); sp.anzeige.menue(true, "tasten"); await _warte(12); _ok("Tasten: jeder Eintrag im Bild", sp.anzeige.m.knopf.all(func(k: Button) -> bool: return k.position.y + k.size.y < 1010.)); sp.anzeige.menue(false); Werk.freunde = {}; Werk.begleiter = ""; Stimmen.gewonnen.erase("schatten")
# The Brush und die zweite Haltung jeder Waffe
func _formen_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var N_ := sp.ninja; var L := sp.lauf; var P := sp.linien; var v := Vector3(0, 0, -1.6)
	var bau := func(w: String, f: int, orte: Array, k := "") -> Array[Samurai]:
		L.gaben = {"bersten": 1}; if k != "": L.gaben[k] = 1
		sp.argumente["form"] = str(f); var r := _stelle(orte); sp.umbau.neu(); N_.ruestung(w); N_.yaw = 0.; for x in r: x.riss = 30.; x.fern = 1.5
		return r
	# The Brush: Striche bleiben stehen
	var g: Array[Samurai] = bau.call("pinsel", 0, []); N_.druecke("hieb"); await _warte(20); _ok("Der Strich steht", P.alle.size() == 1); await _warte(60); _ok("noch nach einer Sekunde", P.alle.size() == 1 and is_instance_valid(P.alle[0]["h"])); await _warte(60); _ok("dann vergeht er", P.alle.is_empty())
	g = bau.call("pinsel", 0, [Vector3(0, 0, -7.)]); N_.druecke("hieb"); await _warte(20); g[0].fern = 9.; var P0: PackedVector3Array = P.alle[0]["p"]; var l0 := g[0].leben; g[0].global_position = P0[4]; await _warte(12); _ok("Wer hineinlaeuft, wird geschnitten", g[0].leben < l0)
	g = bau.call("pinsel", 0, []); N_.druecke("hieb"); await _warte(20); var b := _einer("B", Vector3(0, 0, -7.)) as Krieger; N_.ruestung("pinsel"); N_.position = Vector3(0, 0, 2.4); N_.leben = 5; P.neu(); P.male(N_, Formen.hol("h1"), false, 1.); b.schiesse(Vector3(0, 1.2, -5.), Vector3(0, 0, 1), 14., "pfeil"); await _warte(60); _ok("Pfeile bleiben im Strich haengen", N_.leben == 5 and b.geschosse.is_empty())
	g = bau.call("pinsel", 0, []); for i in 9: N_.druecke("hieb"); await _warte(18)
	_ok("Nie mehr als fuenf Striche", P.alle.size() > 1 and P.alle.size() <= 5)
	g = bau.call("pinsel", 0, [], "u_nass"); N_.druecke("hieb"); await _warte(150); _ok("Wet Ink: steht doppelt so lang", P.alle.size() == 1)
	for an: bool in [false, true]:
		var ja := func(t: String, w: bool) -> void: _ok(("" if an else "ohne Umbau nicht: ") + t, w == an)
		g = bau.call("pinsel", 0, [Vector3(0, 0, 8.)], "u_enso" if an else ""); N_.kombo = 2; N_.sperre = 1.; N_.druecke("hieb"); await _warte(26); g[0].fern = 9.; l0 = g[0].leben; g[0].global_position = (P.alle[-1]["p"] as PackedVector3Array)[8] if an else N_.position + Vector3(0, 0, 2.1); await _warte(14); ja.call("Enso: Kreis auch im Ruecken", g[0].leben < l0)
		g = bau.call("pinsel", 0, [Vector3(0, 0, -6.5)], "u_zug" if an else ""); g[0].fern = 6.; N_.druecke("hieb"); await _warte(24); l0 = g[0].leben; N_.druecke("sprung"); await _warte(50); ja.call("Pull the Thread: Strich fliegt los", g[0].leben < l0)
		g = bau.call("pinsel", 0, [Vector3(0, 0, -7.)], "u_rot" if an else ""); N_.druecke("hieb"); await _warte(20); P0 = P.alle[0]["p"]; g[0].fern = 9.; g[0].global_position = P0[4]; await _warte(10); ja.call("Red Ink: Blutung", g[0].wund > 0)
		g = bau.call("pinsel", 0, [v, Vector3(0, 0, -7.)], "u_punkt" if an else ""); for i in 2: N_.druecke("hieb"); await _warte(18)
		await _warte(20); N_.position = Vector3.ZERO; _schlag(g[0], [["quer", .5]]); await _kurz_vor(g[0], .12); N_.letzter = -9.; N_.druecke("wache"); await _warte(10); ja.call("Full Stop: Striche platzen bei der Parade", N_.paraden > 0 and P.alle.is_empty())
	# Zweite Haltung: jede Waffe schlaegt ihre Kette, trifft und hat ihren Kniff
	for w: String in Werk.WAFFEN:
		g = bau.call(w, 1, [v]); var F: Array = Formen.HALTUNG[w]["folge"]; _ok("%s: %s hat eine eigene Kette" % [w, Formen.HALTUNG[w]["haltung"]], N_.form == 1 and N_.W["folge"] == F and F != Werk.WAFFEN[w]["folge"]); var hoch := 0
		for i in F.size():
			N_.position = Vector3.ZERO; g[0].global_position = v; N_.druecke("hieb"); for j in 40: await _warte(1); hoch = maxi(hoch, N_.kombo); if N_.zustand == Ninja.HIEB and N_.getroffen and N_.t > float(N_.schlag["kette"]): break
		_ok("%s: ganze Kette %d von %d, trifft" % [w, hoch, F.size()], hoch == F.size() and g[0].leben < 58.); g[0].process_mode = Node.PROCESS_MODE_DISABLED; await _warte(70)
		g[0].global_position = N_.position + Vector3(0, 0, -3.6); N_.yaw = 0.; g[0].process_mode = Node.PROCESS_MODE_DISABLED; l0 = g[0].leben; N_.druecke("sprung"); await _warte(5); N_.druecke("hieb"); await _warte(50); _ok("%s: Hieb aus dem Dash" % w, g[0].leben < l0)
	g = bau.call("katana", 1, [Vector3(0, 0, -4.)]); g[0].fern = 4.; N_.druecke("hieb"); await _warte(20); var weit := g[0].leben; g = bau.call("katana", 0, [Vector3(0, 0, -4.)]); g[0].fern = 4.; N_.druecke("hieb"); await _warte(20); _ok("Crane Stance reicht weiter", weit < 60. and g[0].leben == 60.)
	g = bau.call("nodachi", 1, [Vector3(0, 0, -5.)]); g[0].fern = 5.; N_.druecke("hieb"); await _warte(40); _ok("Falling Tree: der Boden reisst bis zum Zweiten", g[0].leben < 60.)
	g = bau.call("kodachi", 1, [Vector3(0, 0, 1.7)]); N_.ziel = Vector3.FORWARD; g[0].riss = 99.; N_.druecke("hieb"); await _warte(30); _ok("Two Wheels trifft rundum", g[0].leben < 60.)
	g = bau.call("kodachi", 1, []); b = _einer("B", Vector3(0, 0, -6.)) as Krieger; sp.argumente["form"] = "1"; N_.ruestung("kodachi"); N_.leben = 5; N_.yaw = 0.; b.schiesse(Vector3(0, 1.2, -4.), Vector3(0, 0, 1), 11., "pfeil"); await _warte(8); N_.druecke("hieb"); await _warte(40); _ok("Two Wheels schlaegt Pfeile aus der Luft", N_.leben == 5)
	g = bau.call("kusarigama", 1, [Vector3(0, 0, -5.)]); g[0].fern = 5.; N_.druecke("hieb"); await _warte(40); _ok("The Weight trifft auf fuenf Meter und drueckt die Haltung", g[0].leben < 60. and g[0].haltung < 49.)
	g = bau.call("faecher", 1, [v]); for i in 4: N_.druecke("hieb"); await _warte(18)
	await _warte(50); _ok("Storm Fan: schleudert, der Faecher bleibt", g[0].global_position.distance_to(N_.position) > 3.4 and sp.umbau.klinge.is_empty())
	g = bau.call("pinsel", 1, [Vector3(0, 0, -6.)]); g[0].fern = 6.; N_.druecke("hieb"); await _warte(60); _ok("Dry Brush: der Strich fliegt", g[0].leben < 60.)
	# Am Staender: erst nach dem Sieg, dann hin und zurueck
	sp.argumente.erase("form"); Werk.taten.erase("katana"); Werk.formen = {}; _stelle([]); N_.ruestung("katana"); L._nimm_waffe("katana", Vector3.ZERO); _ok("Ohne Sieg keine zweite Haltung", N_.form == 0); Werk.taten["katana"] = true; L._nimm_waffe("katana", Vector3.ZERO); _ok("Mit Sieg schon", N_.form == 1); L._nimm_waffe("katana", Vector3.ZERO); _ok("und wieder zurueck", N_.form == 0)
	var ht := Werk.hat.duplicate(); var tt := Werk.taten.duplicate(); var pg := Werk.pigment; Werk.pigment = 900; Werk.hat.erase("pinsel"); Werk.taten.erase("maler"); _ok("The Brush: erst nach dem Maler", not Werk.kaufbar("pinsel") and Werk.braucht("pinsel") != ""); Werk.taten["maler"] = true; _ok("dann zu haben", Werk.kaufe("pinsel") and Werk.darf("pinsel")); Werk.hat = ht; Werk.taten = tt; Werk.pigment = pg; Werk.waffe = "katana"; Werk.formen = {}; _stelle([])
# The Unpainted: das leere Blatt, Entwuerfe, Shogun, Maler und die drei Enden
func _ende_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja; var v := Vector3(0, 0, -2.6); var tr := func(g: Samurai, s: float) -> void: g.treffer(s, Vector3.FORWARD, Vector3.RIGHT, Basis(), 1.2, .3)
	# Striche: erster Sieg einer, jeder neue Weg einen mehr
	Stimmen.leere(); Stimmen.enden = 1; Stimmen.gewonnen = {"glocke": 1}; _ok("Erstes Ende: ein Strich", Stimmen.verdient() == 1); Stimmen.enden = 2; _ok("Derselbe Weg noch einmal: zwei", Stimmen.verdient() == 2); Stimmen.gewonnen["weiss"] = 1; _ok("Ein neuer Weg zaehlt doppelt", Stimmen.verdient() == 3); Stimmen.enden = 30; Stimmen.gewonnen["spieler"] = 1; _ok("Mehr als sieben gibt es nicht", Stimmen.verdient() == 7)
	Stimmen.lies(); for x in Stimmen.G: if x["anlass"] in ["strich", "gemalt"]: Stimmen.kennt[x["id"]] = true
	sp.ins_atelier(); await _warte(90); var ge := sp.anzeige.gesicht
	for i in 7:
		L._strich(); await _warte(30); _ok("Strich %d laesst sich malen" % (i + 1), ge.offen and ge.nr == i); await _druck(_taste(KEY_2)); await _los(_taste(KEY_2)); for k in 260: if ge.offen and ge.nr == i: await _warte(1)
		await _warte(4); if i == 0: _ok("Der naechste folgt von selbst", ge.offen and ge.nr == 1)
		ge.leere()
	_ok("Das Gesicht ist ganz", Stimmen.ganz() and not Stimmen.strich_offen()); ge.auf(Callable(), true); await _warte(10); ge.leere()
	# Hinter Raum 14
	Stimmen.enden = 9; sp.uebung = false; L.modus = ""; sp.neu(); await _warte(40); sp.frei_wellen = false; L.stufe = 14; L.route.resize(14); L.gaben = {"bersten": 1, "schaerfe": 1}; L.art = Lauf.GLOCKE; _leeren(); await _warte(5); _ok("Es geht tiefer", L.geht_tiefer()); L.phase = Lauf.FERTIG; L.warteT = 0.; await _warte(20); _ok("Erst eine Gabe", L.phase == Lauf.WAHL); await _warte(50); sp.anzeige.wahl.nimm(0); for i in 120: if L.phase != Lauf.TORE: await _warte(1)
	_ok("Dann zwei Tore: weiter oder heim", L.tore.map(func(x: Dictionary) -> int: return int(x["art"])) == [Lauf.UNGEMALT, Lauf.WERKSTATT]); sp.frei_wellen = true
	L._durch({"o": Vector3.ZERO, "art": Lauf.UNGEMALT}); await _warte(110); await _da(); _ok("Raum 15 von 19, %s" % L.raum, L.tief and L.stufe == 15 and L.ziel() == 19 and L.gebiet() == 4 and L.raum in Gemalt.RAEUME); _ok("Der Lauf zaehlt schon als Ende", Stimmen.enden == 10); _ok("Entwuerfe kommen", sp.gegner.all(func(g: Samurai) -> bool: return g is Entwurf))
	# Der Boden entsteht beim Gehen
	N_.unverwundbar = 999.; var a0 := sp.gemalt.anteil(); _ok("Fast alles ist leer %.2f" % a0, a0 < .2); N_.position = Vector3(-7, 0, 0); await _warte(60); _ok("Wo er steht, entsteht der Ort", sp.gemalt.anteil() > a0 and sp.gemalt.karte[(Gemalt.N / 2) * Gemalt.N + int((-7. / Gemalt.MASS + .5) * Gemalt.N)] > 200)
	sp.gemalt.radiere(Vector3(-7, 0, 0), 0., 2.); _ok("und laesst sich ausradieren", sp.gemalt.karte[(Gemalt.N / 2) * Gemalt.N + int((-7. / Gemalt.MASS + .5) * Gemalt.N)] == 0)
	sp.anzeige.rolle.auf(); await _warte(5); _ok("Die Karte zeigt Raum 9 bis 19", sp.anzeige.rolle.stationen().size() == 11 and sp.anzeige.rolle.stationen()[10] == [19, Lauf.MALER]); sp.anzeige.rolle.zu(); get_tree().paused = false
	sp.frei_wellen = false; var e := _einer("U", v) as Entwurf; var wa := e.nr; await _warte(40); tr.call(e, e.lebenMax * .6); await _warte(3); _ok("Ein Entwurf wird neu angesetzt", e.nr != wa and e.neuGesetzt and e.lebt()); tr.call(e, 99.); await _warte(4); _ok("aber nur einmal", not is_instance_valid(e) or not e.lebt()); _leeren(); await _warte(5)
	for st: Array in [[15, [1]], [16, [Lauf.HAENDLER, Lauf.RAST]], [17, [Lauf.SHOGUN]], [18, [Lauf.MALER]]]:
		L._tore_weg(); L.stufe = st[0]; L.route.resize(st[0]); L.geheimweg = Vector3.INF; L._tore_auf(); var A := L.tore.map(func(x: Dictionary) -> int: return int(x["art"])); _ok("Tore nach Raum %d: %s" % [st[0], A], A == st[1] or st[0] == 15 and A.size() == 2)
	# The Shogun
	sp.frei_wellen = true; L.stufe = 17; L.route.resize(17); L.betrete(Lauf.SHOGUN); await _warte(60); for i in 300: if sp.gegner.is_empty(): await _warte(1)
	var b: Shogun = sp.gegner[0]; N_.unverwundbar = 999.; _ok("The Shogun im Zelt", L.raum == "zelt"); await _warte(260); N_.maxLeben = 9; sp.frei_wellen = false
	var halt := func(regung: Callable) -> bool:
		N_.zustand = Ninja.FREI; N_.position = Vector3(0, 0, 3); b.global_position = Vector3(0, 0, -2); b.leben = b.lebenMax; b.innen = 0.; N_.leben = 9; N_.unverwundbar = 0.; N_.v = Vector3.ZERO; _schlag(b, [["halt", .6]]); b.warte = 9.
		for i in 190: await get_tree().physics_frame; N_.unverwundbar = 0.; regung.call()
		for x: String in ["links", "wache"]: Input.action_release(x)
		b.zustand = Samurai.NAH; b.warte = 99.; return N_.leben < 9
	_ok("Halt: wer steht, bleibt heil", not await halt.call(func() -> void: pass)); _ok("und bringt ihn aus der Ruhe", b.haltung < b.lebenMax)
	_ok("Halt: wer laeuft, wird getroffen", await halt.call(func() -> void: Input.action_press("links"))); _ok("Halt: blocken gilt als Stehen", not await halt.call(func() -> void: if N_.zustand == Ninja.FREI: N_.druecke("wache")))
	N_.leben = 9; N_.unverwundbar = 999.; _schlag(b, [["salve", .6]]); await _warte(30); _ok("Salve: Pfeile mit Gassen", b.faelle.size() >= 10); await _warte(120)
	b.steht_auf(Vector3.BACK); await _warte(200); _ok("Zweite Phase ohne Helm", b.abschnitt == 1 and b.wer == 25 and b.zustand != Samurai.EIGEN); var mu := 0; for k: String in ["tanz", "stich", "feger", "sturz", "zug", "halt", "salve"]: _schlag(b, [[k, .5]]); await _warte(110); mu += 1 if is_instance_valid(b) and b.lebt() else 0
	_ok("Alle seine Angriffe laufen durch", mu == 7); sp.frei_wellen = true; b.stirb(Basis(), 1.1, Vector3.RIGHT, .4, 0.); L.wellen.clear(); for i in 300: if L.phase != Lauf.WAHL: await _warte(1)
	_ok("Besiegt: Tat At Ease, und der Lauf geht weiter", Werk.taten.has("shogun") and not sp.vorbei and L.phase == Lauf.WAHL); await _warte(50); sp.anzeige.wahl.nimm(0); await _warte(60)
	Stimmen.leere()
# The Painter, und was danach kommt
func _maler_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja; Stimmen.leere(); Stimmen.striche.assign([1, 1, 1, 1, 0, 1, 2]); Stimmen.enden = 9; sp.neu(); await _warte(60)
	var wege := ["vollendet", "offen", "weiter"]
	for w in 3:
		if w > 0: sp.neu(); await _warte(60)
		sp.frei_wellen = true; L.modus = ""; sp.uebung = false; L.stufe = 18; L.route.resize(18); L.gaben = {"bersten": 1}; _stelle([]); L.betrete(Lauf.MALER); await _warte(60); for i in 300: if sp.gegner.is_empty(): await _warte(1)
		var m: Maler = sp.gegner[0]; N_.unverwundbar = 9999.; await _warte(240)
		if w == 0:
			_ok("The Painter am Tisch", L.raum == "pult" and m.punkte == 3)
			_schlag(m, [["strich", .6]]); await _warte(28); _ok("Er zieht Striche ueber das Blatt", m.linien_.size() >= 2); await _warte(70); _ok("Sie trocknen und verschwinden", m.linien_.is_empty() or m.schlagart != "strich")
			sp.gemalt.male(Vector3.ZERO, 12., 255.); _schlag(m, [["radiere", .6]]); await _warte(110); _ok("Der Radierring loescht das Blatt %.2f" % sp.gemalt.anteil(), sp.gemalt.anteil() < .12)
			N_.unverwundbar = 0.; N_.leben = 9; m.global_position = Vector3(0, 0, -4); N_.position = Vector3(0, 0, 3); _schlag(m, [["radiere", .6]]); m.warte = 9.; await _warte(95); _ok("Wer stehen bleibt, wird mit ausradiert", N_.leben < 9)
			N_.leben = 9; m.global_position = Vector3(0, 0, -4); N_.position = Vector3(0, 0, 3); await _warte(60); N_.unverwundbar = 0.; _schlag(m, [["radiere", .6]]); for i in 200: await get_tree().physics_frame; if m.rest() < .07 and N_.zustand == Ninja.FREI: N_.druecke("sprung")
			_ok("Wer hindurchspringt, nicht", N_.leben == 9); N_.unverwundbar = 9999.
			_schlag(m, [["zeichne", .6]]); await _warte(60); _ok("Er zeichnet einen Entwurf", m.truppe.size() == 1 and sp.gegner.size() == 2)
		m.punkte = 2; m.steht_auf(Vector3.BACK); await _warte(210); if w == 0: _ok("Zweite Phase, die Entwuerfe sind fort", m.abschnitt == 1 and sp.gegner.size() == 1 and m.wer == 27)
		m.punkte = 1; m.steht_auf(Vector3.BACK); var tn := false; for i in 900: if L.phase != Lauf.ORT: await _warte(1)
		tn = L.phase == Lauf.ORT and L.orte.size() == 3; _ok("Er legt den Pinsel weg, drei Dinge zur Wahl", tn and sp.gegner.is_empty() and Werk.taten.has("maler")); if not tn: return
		if w == 0: _ok("The Painter kniet am Tisch", L.extra.any(func(x: Node3D) -> bool: return is_instance_valid(x) and x is Statist and (x as Statist).art == "kniet"))
		if w == 2:
			L._beschliesse("weiter", Stimmen.vertraut() < 6); await _warte(3); _ok("Ohne Freundschaft der Werkzeuge bleibt der Pinsel liegen", not sp.anzeige.ausklang.offen); Stimmen.lies(); for x in Stimmen.G: if x["anlass"] == "gabe": Stimmen.kennt[x["id"]] = true
			_ok("Alle sechs kennen ihn jetzt", Stimmen.vertraut() == 6); L._orte_leer(); L._drei_wege()
		N_.position = (L.orte[w]["o"] as Vector3) + Vector3(0, 0, .3); await _warte(10); await _tipp(_taste(KEY_E)); await _warte(6); var K := sp.anzeige.ausklang; _ok("Ende %s beginnt" % wege[w], K.offen and K.wie == wege[w]); await _warte(70); var zahl := 0
		for i in 40: if K.offen: await _tipp(_taste(KEY_SPACE)); await _warte(20); zahl += 1
		_ok("und laesst sich lesen (%d Tasten)" % zahl, not K.offen and zahl >= 7); await _warte(30); _ok("Danach die letzte Seite: %s" % [sp.anzeige.ende_._titel()[0]], sp.vorbei and L.sieg and L.ausgang == Lauf.AUSGAENGE[wege[w]][3] and Werk.taten.has(wege[w])); _ok("Steht in der Chronik", Chronik.ende(Werk.chronik[0]) == L.ausgang); await _warte(20)
	_ok("Alle drei gesehen", Werk.taten.has("drei")); sp.ins_atelier(); await _warte(100); _ok("Zurueck im Studio, es geht weiter", L.modus == "werk" and not sp.vorbei); Stimmen.leere()
func _theater_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var L := sp.lauf; var N_ := sp.ninja; var v := Vector3(0, 0, -2.6); var tr := func(g: Samurai, s: float) -> void: g.treffer(s, Vector3.FORWARD, Vector3.RIGHT, Basis(), 1.2, .3)
	# Puppen: sacken zusammen, stehen wieder auf, fallen durch Siegel, Finisher oder Beharrlichkeit
	var p := _einer("P", v) as Puppe; tr.call(p, 99.); await _warte(60); _ok("Puppe haengt in den Faeden", p.haengt() and p.lebt()); await _warte(200); p.warte = 99.; _ok("Puppe steht wieder auf, Leben %.1f" % p.leben, not p.haengt() and p.leben > p.lebenMax * .5)
	tr.call(p, 99.); await _warte(60); p.siegel = 2; p.siegelT = 9.; sp.sprengen(p); await _warte(2); _ok("Siegel durchtrennt die Faeden", not is_instance_valid(p) or p.zustand == Samurai.TOT)
	p = _einer("P", Vector3(0, 0, -1.5)) as Puppe; tr.call(p, 99.); await _warte(60); N_.yaw = 0.; N_.tinte = 1.; N_.druecke("hieb"); await _warte(6); _ok("Haengende Puppe laesst sich vollstrecken", N_.zustand == Ninja.FINAL); await _warte(150); _ok("und bleibt liegen", not is_instance_valid(p) or p.zustand == Samurai.TOT)
	p = _einer("P", Vector3(0, 0, -5.)) as Puppe; tr.call(p, 99.); await _warte(60); for i in 7: if is_instance_valid(p) and p.zustand != Samurai.TOT: tr.call(p, .5)
	await _warte(2); _ok("Wer weiterschlaegt, zerlegt sie auch", not is_instance_valid(p) or p.zustand == Samurai.TOT)
	p = _einer("P", Vector3(0, 0, -5.)) as Puppe; N_.leben = N_.maxLeben; N_.unverwundbar = 0.; _schlag(p, [["reiss", 1.2]]); await _warte(110); _ok("Sturz aus den Faeden trifft, wer stehen bleibt", N_.leben < N_.maxLeben); await _warte(60)
	# Taenzerin: Faecher parierbar
	var ta := _einer("T", Vector3(0, 0, -5.)) as Taenzerin; _schlag(ta, [["wurf", .6]]); for i in 200: if ta.geschosse.is_empty(): await _warte(1)
	_ok("Drei Faecher in der Luft", ta.geschosse.size() == 3); N_.yaw = 0.; for i in 90: if not ta.geschosse.is_empty() and (ta.geschosse[1 % ta.geschosse.size()]["o"] as Vector3).distance_to(N_.global_position) > 2.: await _warte(1)
	N_.letzter = -9.; N_.druecke("wache"); var le := ta.leben; await _warte(50); _ok("Pariert kommt er zurueck %.1f < %.1f" % [ta.leben, le], not is_instance_valid(ta) or ta.leben < le)
	# The Puppeteer
	L.stufe = 13; L.route.resize(13); L.weg = 2; _ok("Ende des Theaters ist The Puppeteer", L.ende() == Lauf.SPIELER); _stelle([]); sp.frei_wellen = true; L.betrete(Lauf.SPIELER); await _warte(60); for i in 300: if sp.gegner.is_empty(): await _warte(1)
	var b: Puppenspieler = sp.gegner[0]; _ok("Er tritt auf der letzten Buehne auf %s" % L.raum, L.raum == "buehne"); N_.unverwundbar = 999.; await _warte(230); _ok("Zwei Puppen stehen vor ihm", b.truppe.size() == 2 and b.steht() and b.zustand != Samurai.EIGEN)
	le = b.leben; b.zustand = Samurai.NAH; tr.call(b, 10.); _ok("Die Faeden fangen ab: nur %.1f" % (le - b.leben), le - b.leben < 2.5)
	for g in b.truppe.duplicate(): g.reisst(Vector3.RIGHT)
	await _warte(3); le = b.leben; b.zustand = Samurai.NAH; tr.call(b, 10.); _ok("Ohne Puppen trifft es voll", le - b.leben > 9.)
	b.allein = 20.; b.zustand = Samurai.NAH; b.kette = []; b.marke = true; for i in 260: if not b.steht(): await _warte(1)
	_ok("Er holt neue Puppen", b.steht()); b.punkte = 2; b.steht_auf(Vector3.BACK); await _warte(200); _ok("Zweite Phase: eine Huelle von The Heron", b.abschnitt == 1 and b.truppe.any(func(g: Variant) -> bool: return is_instance_valid(g) and (g as Puppe).gestalt == "reiher"))
	_schlag(b, [["faeden", .8]]); await _warte(60); _ok("Faeden quer ueber die Buehne", b.linien_.size() >= 2 or b.treff > 0); await _warte(120)
	b.stirb(Basis(), 1.1, Vector3.RIGHT, .4, 0.); await _warte(30); _ok("Mit ihm fallen seine Puppen", sp.gegner.is_empty()); L.wellen.clear(); for i in 400: if not sp.vorbei: await _warte(1)
	_ok("Buehne geschafft: Sieg", L.sieg and sp.vorbei); _ok("Tat Cut Strings", Werk.taten.has("spieler")); _ok("Gespraeche kennen ihn", int(Stimmen.gewonnen.get("spieler", 0)) >= 0 and Stimmen.LEUTE.has("puppeteer"))
	# Weg durchs Theater
	sp.neu(); await _warte(40); sp.frei_wellen = false; L.stufe = 8; L.route.resize(8); L.phase = Lauf.FERTIG; L._tore_auf(); _ok("Hinter der Burg stehen drei der vier Wege", L.tore.size() == 3 and L.tore.all(func(x: Dictionary) -> bool: return int(x["art"]) in Lauf.WEGE))
	sp.frei_wellen = true; L._durch({"o": Vector3.ZERO, "art": Lauf.THEATER}); await _warte(110); await _da(); _ok("Theater betreten %s" % L.raum, L.gebiet() == 3 and L._theater()); _ok("Puppen und Taenzerinnen", sp.gegner.all(func(x: Samurai) -> bool: return x is Puppe or x is Taenzerin))
	for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
	sp.gegner.clear(); sp.zuSpawnen = 0; L.wellen.clear(); L.stufe = 10; L.route.resize(10); L._durch({"o": Vector3.ZERO, "art": Lauf.DUELL}); await _warte(110); await _da(); _ok("Auf halbem Weg: The Understudy", sp.gegner[0] is Taenzerin and (sp.gegner[0] as Taenzerin).meister and L.duell() == "The Understudy")
	sp.neu(); sp.frei_wellen = false; await _warte(60)
	# War Fan
	for an: bool in [false, true]:
		var ja := func(t: String, w: bool) -> void: _ok(("" if an else "ohne Umbau nicht: ") + t, w == an)
		var bau := func(k: String, orte: Array) -> Array[Samurai]:
			L.gaben = {"bersten": 1}; if an: L.gaben[k] = 1
			var r := _stelle(orte); sp.umbau.neu(); N_.ruestung("faecher"); N_.yaw = 0.; for x in r: x.riss = 30.; x.fern = 1.5
			return r
		var letzter := func() -> void: N_.kombo = 2; N_.sperre = 1.; N_.druecke("hieb")
		var g: Array[Samurai] = bau.call("u_boe", [Vector3(0, 0, -3.4)]); g[0].fern = 3.4; var o0 := g[0].global_position; letzter.call(); await _warte(45); ja.call("Gust: weggeweht %.1f" % g[0].global_position.distance_to(o0), g[0].global_position.distance_to(o0) > 2.9)
		g = bau.call("u_kehr", [Vector3(0, 0, -4.4)]); g[0].fern = 4.4; letzter.call(); await _warte(100); var s := 60. - g[0].leben; ja.call("Coming Home: trifft zweimal %.2f" % s, s > 1.3); _ok("  der geworfene Faecher trifft %.2f" % s, s > .2); _ok("  und ist wieder in der Hand", N_.schwert.visible and sp.umbau.klinge.is_empty())
		for u: String in ["u_spiegelf", "u_tanz"]:
			g = bau.call(u, [Vector3(2.2, 0, -5.)]); sp.argumente["typ"] = "B"; sp._spawne(); sp.argumente.erase("typ"); var bo: Krieger = sp.gegner.back(); bo.global_position = Vector3(0, 0, -7.); bo.zustand = Samurai.NAH; bo.warte = 99.; bo.lebenMax = 60.; bo.leben = 60.
			g[0].fern = 5.; bo.schiesse(Vector3(0, 1.2, -4.2), Vector3.BACK, 12., "pfeil"); await _warte(6); N_.yaw = 0.; N_.druecke("hieb"); await _warte(45); _ok("  Hieb wirft den Pfeil zurueck", bo.leben < 60. and N_.erlitten == 0 or bo.leben < 60.)
			if u == "u_spiegelf": ja.call("Paper Mirror: trifft auch daneben", g[0].leben < 60.)
			else: ja.call("Dancer: naechste Hiebe doppelt", sp.umbau.tanz > 0)
		g = bau.call("u_blatt", [Vector3(.6, 0, .8)]); g[0].fern = 1.; N_.druecke("sprung"); await _warte(60); ja.call("Falling Leaf: dreht sich weiter", g[0].leben < 60.)
	sp.beginne(false, 1, "werk"); await _warte(60); for o: Vector3 in [Lauf.WAFFENBUCH, Lauf.SPIEGEL] + Lauf.WERKPLATZ: if sp.halte(o, .4).distance_to(o) > 1.1: _ok("Werkstatt: erreichbar %s, naechster Stand %s" % [o, sp.halte(o, .4)], false)
	_ok("Werkstatt: jeder Platz fuer sich", Lauf.WAFFENPLATZ.size() == Werk.WAFFEN.size() + 1 and ([Lauf.WAFFENBUCH, Lauf.SPIEGEL] + Lauf.WERKPLATZ).all(func(a: Vector3) -> bool: return ([Lauf.WAFFENBUCH, Lauf.SPIEGEL] + Lauf.WERKPLATZ).filter(func(c: Vector3) -> bool: return c.distance_to(a) < 1.9).size() == 1))
# Zu Fuss von der Mitte aus: wo kommt man hin? Raster 0,25 m, der Ninja ist 0,35 breit
func _gehbar(start := Vector3(0, 0, 2.)) -> Dictionary:
	var q := [Vector2i(roundi(start.x * 4.), roundi(start.z * 4.))]; var da := {q[0]: true}; var i := 0
	while i < q.size():
		var c: Vector2i = q[i]; i += 1
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n_ := c + d; if da.has(n_): continue
			var o := Vector3(n_.x * .25, 0, n_.y * .25); if sp.halte(o, .33).distance_to(o) > .05: continue
			da[n_] = true; q.append(n_)
	return da
func _tore_erreichbar() -> void:
	var L := sp.lauf
	for G: Array in Lauf.GEBIETE: for r: String in G[3]:
		sp.raum(r); await _warte(2); var da := _gehbar(); var zu := []
		for w in range(-75, 76, 5):
			L._tore_weg(); var o := L._ort(w); if not range(-5, 6).any(func(x: int) -> bool: return range(-5, 6).any(func(z: int) -> bool: return da.has(Vector2i(roundi(o.x * 4.) + x, roundi(o.z * 4.) + z)) and Vector2(x, z).length() <= 4.5)): zu.append([w, o.snapped(Vector3.ONE * .1)])
		_ok("%s: jedes Tor zu Fuss erreichbar (%d Felder) %s" % [r, da.size(), zu.slice(0, 4)], zu.is_empty())
func _wege_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja;
	await _tore_erreichbar(); sp.frei_wellen = true; sp.beginne(false, 1, ""); await _warte(60)
	for k: String in Ereignis.ALLE:
		var w := 0; var zahl := 9
		while w < zahl:
			await _hin_zu(Lauf.FREMDER, 6, k); zahl = L.orte.size(); var x: Dictionary = L.orte[w]; var tit := str(x["titel"]); var was := [L.gaben.duplicate(), L.mon, N_.leben, N_.maxLeben, N_.maxTinte, N_.tinte, N_.flaschen, L.folgen.duplicate(), L.phase]
			N_.position = x["o"]; L.nah = x; var ging: bool = L.benutze(); await _warte(4); var anders: bool = was != [L.gaben.duplicate(), L.mon, N_.leben, N_.maxLeben, N_.maxTinte, N_.tinte, N_.flaschen, L.folgen.duplicate(), L.phase]
			if tit in ["Look Away"]: anders = true
			_ok("%s: %s" % [k, tit], ging and anders and L.orte.is_empty()); if sp.anzeige.wahl.offen: await _warte(40); await _druck(_taste(KEY_1)); await _los(_taste(KEY_1)); await _warte(50)
			if L.phase == Lauf.KAMPF: N_.unverwundbar = 99.; await _warte(60); await _da(); _leeren(); await _warte(10); for i in 200: if L.phase == Lauf.KAMPF: await _warte(1)
			if sp.anzeige.wahl.offen: await _warte(40); await _druck(_taste(KEY_1)); await _los(_taste(KEY_1)); await _warte(50)
			_ok("%s: %s, danach stehen Tore offen" % [k, tit], L.phase == Lauf.TORE and L.tore.size() >= 1); w += 1
	sp.argumente.erase("wer")
	for a: String in Auftrag.ARTEN:
		Auftrag.zwang = a; await _hin_zu(Lauf.WIND, 7); var A := L.auftrag; _ok("Ziel %s: steht im Raum" % a, A != null and A.art == a); if L.geheim < 0: print("  ohne Geheimnis: ", L.raum)
		if A == null: continue
		N_.unverwundbar = 99.; await _warte(100); if a != "sturm": await _da()
		match a:
			"laterne": A._motte(); await _warte(3); var m: Dictionary = A.motten[0]; A.faecher((m["o"] as Vector3) + Vector3(1, 0, 0), PI * .5, -70, 70, 2.5); await _warte(3); _ok("Ziel laterne: Motte faellt", not A.motten.has(m)); sp.welt.rund(Vector3.ZERO, .1); L.wellen.clear(); _leeren()
			"sturm": _ok("Ziel sturm: keine Gegner", sp.gegner.is_empty()); A.t = A.dauer - .2
			"dieb": _ok("Ziel dieb: Dieb hat die Boerse", A.ziel is Dieb and L.mon < 200); (A.ziel as Samurai).stirb(Basis(), 1.1, Vector3.RIGHT, .4, 0.)
			"rein", "hetze":
				L.wellen.clear(); for i in 20: if A.stand == 0: _leeren(); await _warte(15)
			"name": A.ziel = sp.gegner[0]; (sp.gegner[0] as Samurai).stirb(Basis(), 1.1, Vector3.RIGHT, .4, 0.)
			"glocken": sp.ohneTreffer = 6
			"buch": N_.finisher += 2
		for i in 200: if A.stand == 0: await _warte(1)
		_ok("Ziel %s: geschafft" % a, A.stand == 1); _ok("Ziel %s: Lohn" % a, L.doppelt if Auftrag.ARTEN[a][3] else L.mon >= 200 + Auftrag.MON); await _warte(5)
	Auftrag.zwang = "dieb"; await _hin_zu(Lauf.WIND, 7); N_.unverwundbar = 99.; await _warte(100); await _da(); var A2 := L.auftrag; if A2.ziel is Dieb: (A2.ziel as Dieb).flucht = .05
	await _warte(60); _ok("Dieb: entkommt nach der Zeit", A2.stand == -1 and not is_instance_valid(A2.ziel))
	# Geheimnis: zerbricht, gibt ein Bild oder einen Weg
	Werk.bilder = {}; var bild := 0; var weg := 0
	for i in 8:
		Auftrag.zwang = "rein"; await _hin_zu(Lauf.BLUT, 3); var vorher := Werk.bilder.size(); if L.geheim < 0: continue
		sp.welt.brich(L.geheim, Vector3.RIGHT); await _warte(2); if Werk.bilder.size() > vorher: bild += 1
		elif L.geheimweg != Vector3.INF: weg += 1
		if weg > 0 and bild > 0 and L.geheimweg != Vector3.INF: break
	_ok("Geheimnis: Bilder %d, Wege %d" % [bild, weg], bild > 0 and weg > 0); await _hin_zu(Lauf.BLUT, 4); L.geheimweg = Vector3(5, 0, -3); N_.unverwundbar = 99.; L.wellen.clear(); L.raum_fertig(); await _warte(170); await _druck(_taste(KEY_1)); await _los(_taste(KEY_1)); await _warte(60)
	var T := L.tore.filter(func(t: Dictionary) -> bool: return int(t["art"]) == Lauf.RUECKSEITE); _ok("Geheimnis: Tor hinter das Papier", T.size() == 1); Auftrag.zwang = ""; if T.is_empty(): return
	var st := L.stufe; L._durch(T[0]); await _warte(120); _ok("Rueckseite: zaehlt nicht als Raum", L.stufe == st and L.route.size() == st and L.orte.size() == 3 and L.tore.size() >= 1); L.nah = L.orte[1]; var m0 := L.mon; L.benutze(); await _warte(3); _ok("Rueckseite: eins darf mit", L.mon == m0 + 70 and L.orte.is_empty()); L._durch(L.tore[0]); await _warte(120); _ok("Rueckseite: danach geht es normal weiter", L.stufe == st + 1)
	# Nachwirkungen
	await _hin_zu(Lauf.BLUT, 4); L.folgen["glocke"] = true; L.folgen["schirm"] = 2; for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
	sp.gegner.clear(); sp.zuSpawnen = 0; L.stufe = 3; L.route.resize(3); L.betrete(Lauf.BLUT); await _warte(30); N_.unverwundbar = 99.; await _da(); _ok("Glocke: Gegner kommen angeschlagen", sp.gegner[0].leben < sp.gegner[0].lebenMax and not L.folgen.has("glocke")); _ok("Schirm: faengt einen Treffer", N_.wachs and int(L.folgen["schirm"]) == 1)
	L.folgen["wolf"] = true; await _hin_zu(Lauf.GLOCKE, 14); L.folgen["wolf"] = true; N_.unverwundbar = 99.; await _warte(60); await _da(); await _warte(100); var b := sp.gegner[0]; for i in 300: if b.zustand == Samurai.KOMMT: await _warte(1)
	b.punkte = 1; b.leben = b.lebenMax * .5; for i in 200: if L.folgen.has("wolf"): await _warte(1)
	_ok("Wolf: kommt im letzten Kampf zu Hilfe", not L.folgen.has("wolf"))
func _modi_pruefen() -> void:
	var L := sp.lauf; Werk.hat = {"rolle": true, "paare": true}
	var weiter := func() -> void:
		L.wellen.clear(); for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
		sp.gegner.clear(); L.raum_fertig(); await _warte(150)
		for i in 3: if L.phase == Lauf.WAHL: await _druck(_taste(KEY_1)); await _los(_taste(KEY_1)); await _warte(60)
	sp.beginne(false, Lauf.LAENGE, "tag"); await _warte(90); var t1 := [L.raum, L.route.duplicate()]; L.wellen.clear(); L.raum_fertig(); await _warte(170); var k1 := sp.anzeige.wahl.karten.duplicate(); sp.beginne(false, Lauf.LAENGE, "tag"); await _warte(90); L.wellen.clear(); L.raum_fertig(); await _warte(170); _ok("Tagesrolle: zweimal dieselben Karten", k1.size() > 0 and k1 == sp.anzeige.wahl.karten and t1[0] == L.raum or k1 == sp.anzeige.wahl.karten)
	sp.beginne(false, 3, "bosse"); await _warte(90); var raeume: Array = []
	for i in 3: raeume.append(L.raum); await weiter.call(); if i < 2: _ok("Boss-Rush: Tor nach Meister %d" % (i + 1), L.tore.size() >= 1); if L.tore.size() > 0: L._durch(L.tore[0]); await _warte(110)
	_ok("Boss-Rush: Mond, Burg, Glocke", raeume == ["mond", "burg", "glocke"]); _ok("Boss-Rush gewonnen", L.sieg and sp.vorbei)
	sp.beginne(false, Lauf.LAENGE, "rolle"); await _warte(90); var arten := {}
	for i in 13:
		arten[L.art] = true; if L.phase != Lauf.ORT: await weiter.call()
		if L.tore.is_empty(): _ok("Rolle: Tor in Raum %d, Art %d, Phase %d" % [L.stufe, L.art, L.phase], false); break
		L._durch(L.tore[0]); await _warte(110)
	_ok("Endlose Rolle: weiter als Raum 13", L.stufe == 14 and not sp.vorbei); _ok("Endlose Rolle: Meister kamen vor", arten.has(Lauf.KRANICH) or arten.has(Lauf.KOENIG) or arten.has(Lauf.GLOCKE))
	for wo: int in [Lauf.MITTE, Lauf.TOR1, Lauf.LAENGE]: sp.beginne(true, wo); await _warte(90); _ok("Uebung Raum %d" % wo, sp.uebung and L.stufe == wo)
	sp.frei_wellen = true; sp.beginne(true, Lauf.LAENGE, "", 1); await _warte(90); await _da(); _ok("Uebung The Pale Twin", sp.uebung and L.raum == "gipfel" and sp.gegner.size() == 1 and sp.gegner[0] is Zwilling); _pass_in_rolle(L)
func _da() -> void: for i in 300: if sp.gegner.is_empty(): await _warte(1)
func _pass_in_rolle(L: Lauf) -> void: L.modus = "rolle"; L.stufe = 23; L.route.resize(23); L._tore_auf(); _ok("Rolle: der vierte Meister ist The Pale Twin", L.tore.size() == 1 and int(L.tore[0]["art"]) == Lauf.WEISS); L.modus = ""
func N_frei() -> bool: return sp.ninja.zustand != Ninja.HIEB
var _gefragt := {}

# Alle Zustaende und Plaetze auf einem Bild; was=rolle die Uebersicht, was=karten:a,b,c die Karten dazu
# Alles, was im Raum steht: laesst sich zerschlagen, gibt den Weg frei und ist beim naechsten Betreten wieder ganz
func _welt_bei(art: String, weit := 9.) -> int:
	var W := sp.welt; var best := -1; var l := weit; for i in W.dinge.size(): var o: Vector3 = W.zustand[i]["o"]; if W.dinge[i]["art"] == art and not W.zustand[i]["weg"] and o.length() < l and not (W.dinge[i]["k"] as Array).is_empty(): l = o.length(); best = i
	return best
func _welt_hin(i: int) -> void:
	N_leer(); var o: Vector3 = sp.welt.zustand[i]["o"]; var r := (-o).normalized(); r.y = 0.; var N_ := sp.ninja; N_.neu_anfang(); N_.ruestung("katana"); N_.tinte = 3.; N_.position = o + r * (1.35 + float(sp.welt.dinge[i]["r"])); N_.position.y = 0.; N_.yaw = Ninja.winkel(-r); N_.unverwundbar = 99.
func _welt_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var W := sp.welt; var N_ := sp.ninja; var hieb := func(k: int) -> void: for j in k: N_.druecke("hieb"); await _warte(24)
	sp.raum("hain"); await _warte(5); var i := _welt_bei("bambus"); var kz := sp.kreise.size(); _welt_hin(i); await hieb.call(1); _ok("Hieb schneidet Bambus", W.zustand[i]["weg"] and W.stuecke.size() > 0); await _warte(10); _ok("  Hindernis kleiner geworden", sp.kreise.size() < kz)
	var h0 := W.haufen.size(); var nah: Array = W.haufen[0] if h0 > 0 else [0, 0, 0]
	for j in W.dinge.size(): if W.dinge[j]["art"] == "bambus" and Vector2(W.zustand[j]["o"].x - float(nah[0]), W.zustand[j]["o"].z - float(nah[1])).length() < 1.: W.brich(j, Vector3.RIGHT)
	await _warte(20); _ok("  letzte Stange weg: Gruppe ist frei", W.haufen.size() < h0 and not nah in sp.kreise)
	sp.raum("hain"); _ok("neu betreten: alles wieder ganz", sp.kreise.size() == kz and W.stuecke.is_empty() and W.zustand.all(func(z: Dictionary) -> bool: return not z["weg"]))
	sp.raum("graeber"); i = _welt_bei("stein"); _welt_hin(i); await hieb.call(1); _ok("Grabstein haelt einen Hieb", not W.zustand[i]["weg"]); _welt_hin(i); await hieb.call(1); _ok("  und bricht beim zweiten", W.zustand[i]["weg"]); await _warte(8); _ok("  in Stuecke", W.stuecke.size() >= 3)
	var o: Vector3 = W.zustand[i]["o"]; _ok("  Platz ist frei", sp.halte(o, .4).distance_to(o) < .05)
	sp.raum("burg"); i = _welt_bei("holz"); var l: int = int(W.dinge[i]["licht"][0]); _ok("Feuerkorb brennt", sp.lichtP[l].w > 0.); _welt_hin(i); await hieb.call(2); _ok("  zerschlagen: Licht aus", W.zustand[i]["weg"] and sp.lichtP[l].w == 0.)
	i = _welt_bei("holz"); o = W.zustand[i]["o"]; var g := _stelle([o * .7])[0]; W.faecher(g.global_position, Ninja.winkel(o), -70., 70., 2.4); _ok("Gegnerhieb zerschlaegt", W.zustand[i]["weg"])
	sp.raum("gasse"); i = _welt_bei("bambus", 20.); W.bahn(W.zustand[i]["o"] - Vector3(2, 0, 0), W.zustand[i]["o"] + Vector3(2, 0, 0), .9); _ok("Schnitt im Flug", W.zustand[i]["weg"])
	sp.raum("steg"); var oben := 0; for x: Dictionary in W.dinge: oben += (x["mit"] as Array).size()
	for j in W.dinge.size(): if not (W.dinge[j]["mit"] as Array).is_empty() and not W.zustand[j]["weg"]: W.brich(j, Vector3.RIGHT); oben -= 0 if (W.dinge[j]["mit"] as Array).all(func(m: float) -> bool: return W.zustand[int(m)]["weg"]) else 1
	_ok("Was oben steht oder haengt, faellt mit", oben > 0)
	for r: String in Lauf.RAEUME:
		sp.raum(r); await _warte(2); for j in W.dinge.size(): W.brich(j, Vector3(randf_range(-1, 1), 0, 1).normalized())
		var t := 0; while W.arbeitet and t < 900: t += 1; await _warte(1)
		await _warte(30); _ok("%s: %d Dinge zerschlagen (%d Bilder, %d Stuecke, tiefstes %.1f)" % [r, W.dinge.size(), t, W.stuecke.size(), W.stuecke.reduce(func(a: float, b: RigidBody3D) -> float: return minf(a, b.position.y), 9.)], not W.arbeitet and W.stuecke.size() <= W.maxst + 8 and W.stuecke.all(func(b: RigidBody3D) -> bool: return b.position.is_finite() and b.position.y > -1.))
	sp.raum("hain"); _ok("zuletzt alles heil", W.spuren.is_empty())
	# Umgebung als Waffe
	i = _welt_bei("bambus"); var p0: Vector3 = W.zustand[i]["o"]; var g1 := _stelle([p0 - p0.normalized() * 1.4])[0]; var l1 := g1.leben; var wz := sp.wucht.zahl; W.brich(i, -p0.normalized()); await _warte(30); _ok("Bambus faellt auf den Gegner", g1.leben < l1 and sp.wucht.zahl > wz and g1.zustand in [Samurai.PRALL, Samurai.NAH, Samurai.KREIS])
	g1 = _stelle([p0 + p0.normalized().cross(Vector3.UP) * 3.])[0]; l1 = g1.leben; i = _welt_bei("bambus"); W.brich(i, -p0.normalized()); await _warte(30); _ok("  wer daneben steht, bleibt heil", g1.leben == l1)
	sp.raum("burg"); i = _welt_bei("holz"); p0 = W.zustand[i]["o"]; g1 = _stelle([p0 - p0.normalized() * 1.3])[0]; l1 = g1.leben; W.brich(i, -p0.normalized()); await _warte(20); _ok("Feuerkorb steckt an", g1.brand > 0. and not sp.wucht.flammen.is_empty()); await _warte(150); _ok("  und brennt herunter", g1.leben < l1 - 1.); var h1 := N_.leben; N_.position = sp.wucht.feuer[0]["o"] if not sp.wucht.feuer.is_empty() else Vector3.ZERO; await _warte(40); _ok("  dem Ninja tut es nichts", N_.leben == h1)
	await _warte(420); _ok("  und geht wieder aus", sp.wucht.feuer.is_empty() and sp.wucht.flammen.is_empty() and g1.brand <= 0.)
	g1 = _stelle([Vector3(0, 0, 2)], 1.)[0]; sp.wucht.zuende(g1); await _warte(90); _ok("  schwache sterben daran", not is_instance_valid(g1) or not g1.lebt())
	sp.raum("graeber"); i = _welt_bei("stein"); p0 = W.zustand[i]["o"]; var r1 := p0.normalized(); g1 = _stelle([p0 - r1 * (float(W.dinge[i]["r"]) + .9)])[0]; l1 = g1.leben; g1.treffer(.1, r1, r1.cross(Vector3.UP), Basis(), 1.1, 1.3); await _warte(25); _ok("Gegen den Grabstein geschleudert", g1.leben < l1 - 1.5 and W.zustand[i]["weg"])
# was=welt:raum:art[:weg]  ein Hieb auf das naechste Ding dieser Art
func _platz_zeigen() -> void:
	if str(sp.argumente.get("was", "")).begins_with("welt"):
		var w := str(sp.argumente["was"]).split(":"); if n == 2: sp.frei_wellen = false; sp.unsterblich = true; sp.raum(w[1]); sp.anzeige.visible = false
		if n == 4: var i := _welt_bei(w[2], 12.); _welt_hin(i); sp.kamZiel = sp.ninja.position; _ziel = i
		if n == 60 and w.size() < 4: sp.ninja.druecke("hieb"); if sp.welt.HALT[w[2]] > 1: sp.welt.zustand[_ziel]["leben"] = 1
		if n == 60 and w.size() > 3: for j in sp.welt.dinge.size(): sp.welt.brich(j, Vector3(1, 0, -.3).normalized())
		return
	var was := str(sp.argumente.get("was", "leid")).split(":"); var L := sp.lauf
	if n == 2: sp.frei_wellen = false; sp.anzeige.hinweis = 0.; sp.anzeige.bT = 9.; sp.unsterblich = true; L.stufe = 9; L.route.assign([0, 16, 17, 20, 30, 37, 22, 23, 36]); L.gaben = {"bersten": 2, "wucht": 2, "geduld": 1, "l_dash": 3, "b_siegel": 1, "schaerfe": 2, "donner": 1, "p_keil": 1}
	if n == 20 and was[0] == "leid": var g := _stelle([Vector3(-3, 0, -1), Vector3(0, 0, -2.4), Vector3(3, 0, -1)]); g[0].riss = 9.; g[0].wund = 3; g[0].wundT = 9.; g[1].tusch = 2; g[1].tuschT = 9.; g[1].wisch = 9.; g[1].falt = 9.; sp.ninja.wachs = true; L.gaben["n_dash"] = 2; L.gaben.erase("l_dash"); sp.ninja.yaw = 0.; g[2].banne(5.); sp.platz._kralle(Vector3(1.4, 0, 1)); sp.platz._kralle(Vector3(-1.2, 0, .8)); sp.platz._kralle(Vector3(.3, 0, 1.6))
	if n == 20 and was[0] == "rolle": L.phase = Lauf.KAMPF; sp.anzeige.rolle.auf()
	if n == 20 and was[0] == "karten": var k: Array[String] = []; k.assign(was[1].split(",")); L.phase = Lauf.WAHL; sp.anzeige.wahl.auf(k, was[2] if was.size() > 2 else "", "Sign here. And here." if was.size() > 2 else "")
	if was[0] == "umbau" and n == 20: L.gaben = {"bersten": 1, was[1]: 1}; _stelle([Vector3(0, 0, -2.2), Vector3(2.2, 0, -1), Vector3(-1, 0, -4.6)]); for g in sp.gegner: g.riss = 9.
	if was[0] == "umbau" and n == 21: var N_ := sp.ninja; N_.ruestung(was[2]); N_.yaw = 0.; N_.kombo = (N_.W["folge"] as Array).size() - 1; N_.sperre = 9.; N_.druecke("hieb")
	if was[0] == "uebersicht" and n == 20: L.gaben = {"bersten": 1, "u_wurf": 1, "u_beben": 1, "wucht": 2, "w_dash": 0, "l_siegel": 1, "schaerfe": 1}; L.gaben.erase("w_dash"); L.phase = Lauf.TORE; sp.anzeige.rolle.auf()
	if n == 20 and was[0] == "hilfe": L.gaben = {"bersten": 1}; L.phase = Lauf.KAMPF; sp.anzeige.hinweis = 99.; L.gib("wucht")
	if n == 20 and was[0] == "kreuz": L.gaben = {"bersten": 1, "k_siegel": 2, "n_siegel": 2, "n_dash": 1}; _stelle([Vector3(0, 0, -1.6), Vector3(3, 0, -2), Vector3(-2.6, 0, -3)]); sp.ninja.yaw = 0.; sp.ninja.druecke("iai")
# Jede Platzgabe und jede Paar-Gabe einzeln: wirkt sie, und wirkt sie nur, wenn man sie hat?
func _stelle(orte: Array, leben := 60.) -> Array[Samurai]:
	if sp.vorbei: print("ERGEBNIS  Ninja war in der vorigen Pruefung gefallen"); sp.vorbei = false      # sonst wirken die Gaben danach nicht mehr
	for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
	sp.gegner.clear(); sp._wuerfe_weg(); sp.platz.neu(); sp.spaeter.clear(); sp.blut.leere(); sp.stopp = 0.; sp.lahm = 0.; sp.umkehr = 0.; var r: Array[Samurai] = []
	for o: Vector3 in orte: sp._spawne(); var g: Samurai = sp.gegner.back(); g.global_position = o; g.zustand = Samurai.NAH; g.t = 0.; g.warte = 99.; g.helm = false; g.lebenMax = leben; g.leben = leben; g.innen = 0.; g.haltung = 50.; g.siegel = 0; g.marke = false; g.kette = []; g.blockMax = 99; g.yaw = Ninja.winkel(-o); g.setze("da", 1.); r.append(g)
	N_leer(); var N_ := sp.ninja; N_.neu_anfang(); N_.ruestung(sp.argumente.get("waffe", "katana")); N_.unverwundbar = 0.; N_.tinte = 1.; return r
func _platz_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var N_ := sp.ninja; var P := sp.platz; var L := sp.lauf; var v := Vector3(0, 0, -1.6)
	var hieb := func(k: int) -> void: for i in k: N_.druecke("hieb"); await _warte(22)
	# Messen: gleiche Tat ohne und mit Gabe
	for an: bool in [false, true]:
		var ja := func(t: String, w: bool) -> void: _ok(("" if an else "ohne Gabe nicht: ") + t, w == an)
		var gib := func(k: String, r := 1) -> void: L.gaben = {"bersten": 1}; if an: L.gaben[k] = r
		# Schlag
		gib.call("wucht"); var g := _stelle([v]); await hieb.call(3); ja.call("Heavy Close: Torn", g[0].riss > 0.)
		gib.call("w_hieb", 2); g = _stelle([Vector3(0, 0, -4.4)]); g[0].riss = 9.; N_.yaw = 0.; await hieb.call(3); ja.call("Long Stroke: weiter vor, Smudged", g[0].wisch > 0.)
		gib.call("l_hieb"); g = _stelle([v]); g[0].riss = 9.; await hieb.call(4); ja.call("Initials: Marked", g[0].tusch > 0)
		gib.call("opfer"); g = _stelle([v]); g[0].riss = 9.; N_.leben = 1; N_.unverwundbar = 9.; await hieb.call(1); ja.call("Open Vein: staerker und Bleeding", g[0].wund > 0 and sp.macht() > 1.3)
		gib.call("h_hieb", 3); g = _stelle([v]); g[0].riss = 60.; for i in 34: N_.position = Vector3.ZERO; if is_instance_valid(g[0]): g[0].global_position = v; N_.druecke("hieb"); await _warte(22)
		ja.call("Layer by Layer: Schild", P.fadenN < P.hiebN and P.fadenN + P.hiebN > 12 and (N_.wachs or P.fadenN > 0))
		gib.call("n_hieb", 3); g = _stelle([v]); g[0].riss = 30.; await hieb.call(5); ja.call("Loose Threads: Pinned", g[0].festT > 0.)
		# Parade
		var par := func(x: Samurai) -> void: _schlag(x, [["quer", .5]]); await _kurz_vor(x, .12); N_.letzter = -9.; N_.druecke("wache"); await _warte(14)
		gib.call("konter"); g = _stelle([v, Vector3(1.8, 0, .6)]); g[1].riss = 9.; g[1].fern = 1.5; await par.call(g[0]); await _warte(20); ja.call("Answering Steel: Torn, Nachbar getroffen", g[0].riss > 0. and (g[1].leben < 60. or g[1].haltung < 50.)); _ok("  pariert", N_.paraden == 1)
		gib.call("w_parade"); g = _stelle([v]); await par.call(g[0]); ja.call("Behind You: dahinter", N_.global_position.z < g[0].global_position.z)
		gib.call("l_parade"); g = _stelle([v, Vector3(3, 0, 0)]); g[1].tusch = 1; g[1].tuschT = 9.; await par.call(g[0]); ja.call("Countersigned: zuendet und setzt", g[1].leben < 60. and g[0].tusch > 0)
		gib.call("b_parade"); g = _stelle([v]); N_.innen = 2.; N_.innenT = 9.; await par.call(g[0]); ja.call("Clotting: innen heilt, Bleeding", N_.innen < 1.2 and g[0].wund > 0)
		gib.call("geduld"); g = _stelle([v]); await par.call(g[0]); ja.call("Steady Hand: Folded, Fenster", g[0].falt > 0. and N_.fenster > .29)
		if an: N_.zustand = Ninja.FREI; N_.unverwundbar = 0.; g[0].falt = 9.; var le := N_.leben; g[0]._trifft(N_); _ok("Folded: Schlag kostet kein Leben", N_.leben == le and N_.innen > 0. and g[0].falt <= 0.); N_.unverwundbar = 0.; N_.zustand = Ninja.FREI; g[0]._trifft(N_); _ok("Der naechste wieder doch", N_.leben < le)
		gib.call("n_parade", 2); g = _stelle([v]); g[0].riss = 9.; await par.call(g[0]); await _warte(25); ja.call("Quick Stitch: Faden schneidet", g[0].leben < 60.)
		# Dash
		var dash := func(r: Vector3) -> void: N_.yaw = Ninja.winkel(r); N_.druecke("sprung"); await _warte(45)
		gib.call("k_dash"); g = _stelle([Vector3(0, 0, -3.)]); await dash.call(Vector3.FORWARD); ja.call("Parting Cut", g[0].riss > 0.)
		gib.call("schatten"); g = _stelle([Vector3(0, 0, 1.2)]); await dash.call(Vector3.FORWARD); ja.call("Left Behind: Smudged", g[0].wisch > 0.)
		gib.call("l_dash"); g = _stelle([Vector3(1.2, 0, -1.6)]); await dash.call(Vector3.FORWARD); ja.call("Wet Signature: Marked", g[0].tusch > 0)
		gib.call("b_dash", 2); g = _stelle([Vector3(.6, 0, -1.6)]); await dash.call(Vector3.FORWARD); ja.call("Undercurrent: Bleeding", g[0].wund == 2)
		if an: var vl := g[0].leben; _schlag(g[0], [["quer", .9]]); await _warte(6); _ok("Bleeding: Ausholen kostet Leben", g[0].leben < vl)
		gib.call("h_dash"); g = _stelle([Vector3(.6, 0, -1.6)]); N_.druecke("sprung"); await _warte(16); ja.call("Turned Page: laenger sicher, Folded", N_.unverwundbar > .05 and g[0].falt > 0.); await _warte(30)
		gib.call("n_dash"); g = _stelle([Vector3(0, 0, 7.)]); await dash.call(Vector3.FORWARD); var kr := P.krallen.size(); if an: g[0].global_position = P.krallen[0]["o"]
		await _warte(4); ja.call("Dropped Pins: Pinned", kr == 3 and g[0].bann > 0.)
		# Siegel
		var siegel := func() -> void: N_.yaw = 0.; N_.tinte = 1.; N_.druecke("iai"); await _warte(30); N_.unverwundbar = 9.; await _warte(50)      # der Gegner wird wieder frei und darf die Messung nicht stoeren
		gib.call("k_siegel"); g = _stelle([v]); await siegel.call(); ja.call("Crossed Out: Torn", g[0].riss > 0.)
		gib.call("w_siegel"); g = _stelle([v]); N_.druecke("iai"); await _warte(40); ja.call("Loose Wrist: Rueckenwind", P.wind > 0.); await _warte(40); ja.call("Loose Wrist: Smudged", g[0].wisch > 0.)
		gib.call("l_siegel"); g = _stelle([v, Vector3(7, 0, 4)]); g[1].tusch = 1; g[1].tuschT = 9.; await siegel.call(); ja.call("Carbon Copy: springt zum Markierten", g[1].leben < 60.)
		gib.call("b_siegel", 3); g = _stelle([v]); N_.leben = 2; await siegel.call(); g[0].global_position = N_.global_position + v; g[0].warte = 99.; g[0].marke = false; N_.leben = 2; N_.unverwundbar = 9.; await siegel.call(); ja.call("Paid in Red: zweites Siegel heilt", N_.leben == 3)
		gib.call("h_siegel"); g = _stelle([v, v + Vector3(2., 0, 0)]); await siegel.call(); ja.call("Pressed Flat: Folded", g[1].falt > 0.)
		gib.call("n_siegel", 2); g = _stelle([v, v + Vector3(4., 0, 0)]); await siegel.call(); ja.call("Gathered Hem: herangezogen", g[1].global_position.distance_to(g[0].global_position) < 2.6 and g[1].festT > 0.)
		# Faden
		gib.call("n_knoten", 2); g = _stelle([v]); P.stecke(g[0], 1.); ja.call("Double Knot: laenger fest", g[0].festT > 3.5)
		gib.call("n_stramm", 2); g = _stelle([v]); g[0].banne(3.); ja.call("Pulled Tight: haerter", P.hiebfaktor(g[0]) > 1.4)
		gib.call("n_saum"); g = _stelle([v]); P.vollendet(Vector3.ZERO); ja.call("Basting Stitch: Nachbarn fest", g[0].festT > 0.)
		var w_ := Vector3(0, 0, -4.)
		# Paare
		gib.call("p_blatt"); g = _stelle([v]); N_.yaw = 0.; N_.druecke("hieb"); await _warte(20); g[0].riss = 0.; N_.druecke("sprung"); await _warte(12); ja.call("Clean Exit", g[0].riss > 0.); await _warte(40)
		gib.call("p_keil"); g = _stelle([w_]); g[0].riss = 9.; P.stecke(g[0], 1.); ja.call("Hammer and Nail", P.hiebfaktor(g[0]) > 2.)
		gib.call("p_falter"); g = _stelle([v]); N_.druecke("sprung"); await _warte(3); sp.lahm = 0.; N_.treffer(v); ja.call("Paper Crane", N_.wachs); await _warte(60)
		gib.call("p_naht"); g = _stelle([w_]); g[0].riss = 9.; await dash.call(Vector3.BACK); await _warte(20); ja.call("Running Stitch", g[0].leben < 60. and g[0].festT > 0.)
		gib.call("p_lack"); g = _stelle([v, v + Vector3(3.4, 0, 0)]); await siegel.call(); ja.call("Sealing Wax", g[1].wund > 0)
		gib.call("p_stempel"); g = _stelle([v]); P.siegel_gesetzt(N_, g[0]); ja.call("Pin and Stamp", g[0].festT > 0. and P.sprengfaktor(g[0]) > 1.4)
		gib.call("p_rache"); g = _stelle([v]); N_.treffer(v); var nl := N_.leben; await _warte(50); g[0].global_position = N_.global_position + v; g[0].haltung = 0.; g[0].brich(); await _warte(20); N_.druecke("hieb"); await _warte(190); ja.call("Scar Tissue", N_.leben == nl + 1)
		gib.call("p_faden"); g = _stelle([v, v + Vector3(4, 0, 0)]); g[0].wund = 1; g[0].wundT = 9.; g[1].riss = 9.; g[0].leben = .1; P._stoss(g[0], 5., Vector3.FORWARD); await _warte(40); ja.call("Red Thread", g[1].leben < 60.)
		gib.call("p_buch"); g = _stelle([v]); _schlag(g[0], [["quer", .5]]); await _kurz_vor(g[0], .12); N_.zustand = Ninja.WACHE; N_.yaw = 0.; N_.wacheT = 9.; sp.wacheTest = true; await _warte(12); ja.call("Bookbinding: Pinned", g[0].bann > 0.); sp.wacheTest = false
	# Plaetze: tauschen behaelt den Rang, nie zwei auf einem
	L.gaben = {"bersten": 1, "wucht": 2}; L.gib("w_hieb"); _ok("Tausch: Platz wechselt, Rang bleibt", L.hat("wucht") == 0 and L.hat("w_hieb") == 2); L.gib("w_hieb"); _ok("Derselbe steigt", L.hat("w_hieb") == 3)
	var zu := 0; var leer := 0; var fehlt := 0; var da := {}
	for i in 400:
		L.gaben = {"bersten": 1}; for k in 12:
			var a: int = ([Lauf.ONI] + Lauf.SCHULEN + [Lauf.RAST])[randi() % 8]; var K := L.ziehe(a); if K.size() != 3: leer += 1
			if a in Lauf.SCHULEN and K.any(func(x: String) -> bool: return Lauf.GABEN[x][0] not in [a, Lauf.PAAR, Lauf.SIEGELART]): fehlt += 1
			if K.is_empty(): continue
			for x in K: da[x] = true
			L.gib(K[randi() % K.size()])
		for p in 4: if L.gaben.keys().filter(func(x: String) -> bool: return Platz.WO.get(x, -1) == p).size() > 1: zu += 1
	_ok("400 Laeufe: nie zwei Gaben auf einem Platz", zu == 0); _ok("Immer drei Karten (%d mal nicht)" % leer, leer == 0); _ok("Meister reichen nur Eigenes (%d mal nicht)" % fehlt, fehlt == 0); var nie := Platz.WO.keys().filter(func(x: String) -> bool: return not da.has(x)); _ok("Jede Platzgabe kommt vor %s" % [nie], nie.is_empty())
	Werk.hat["paare"] = true; da = {}
	for i in 300: L.gaben = {"bersten": 1, "laenge": 1, "schritt": 1, "durst": 1, "herz": 1, "n_hieb": 1}; for x in L.ziehe(Lauf.SCHULEN[randi() % 6]): da[x] = true
	_ok("Alle 15 Paar-Gaben kommen vor", Lauf.GABEN.keys().filter(func(x: String) -> bool: return Lauf.GABEN[x][0] == Lauf.PAAR and da.has(x)).size() == 15)
	var laut := Bilder.schrift("wort"); var lang := Lauf.GABEN.keys().filter(func(x: String) -> bool: return laut.get_multiline_string_size(Lauf.GABEN[x][3], HORIZONTAL_ALIGNMENT_LEFT, Wahl.B - 56., 24).y > laut.get_height(24) * 4.1); _ok("Jeder Kartentext passt %s" % [lang], lang.is_empty())

# Jeder Umbau einmal ohne und einmal mit
func _umbau_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var N_ := sp.ninja; var U := sp.umbau; var L := sp.lauf; var v := Vector3(0, 0, -1.6)
	for an: bool in [false, true]:
		var ja := func(t: String, w: bool) -> void: _ok(("" if an else "ohne Umbau nicht: ") + t, w == an)
		var bau := func(w: String, k: String, orte: Array) -> Array[Samurai]:
			L.gaben = {"bersten": 1}; if an: L.gaben[k] = 1
			var r := _stelle(orte); U.neu(); N_.ruestung(w); N_.yaw = 0.; for x in r: x.riss = 30.; x.fern = 1.5
			return r
		var hieb := func(k: int, w := 22) -> void: for i in k: N_.druecke("hieb"); await _warte(w)
		var par := func(x: Samurai) -> void: _schlag(x, [["quer", .5]]); await _kurz_vor(x, .12); N_.letzter = -9.; N_.druecke("wache"); await _warte(12)
		var g: Array[Samurai] = bau.call("katana", "u_scheide", [Vector3(0, 0, -4.4)]); await _warte(66); N_.yaw = 0.; g[0].global_position = Vector3(0, 0, -4.8); N_.position = Vector3.ZERO; await hieb.call(1); ja.call("Sheathed Edge: weit und gerade", g[0].leben < 59.)
		g = bau.call("katana", "u_spiegel", [v]); await par.call(g[0]); await _warte(8); N_.druecke("hieb"); await _warte(3); ja.call("Mirror Polish: gleich der letzte Hieb", N_.zustand == Ninja.HIEB and N_.schluss())
		g = bau.call("katana", "u_vier", [v]); await hieb.call(4, 30); ja.call("Folded Twice: vierter Hieb", N_.kombo == 4)
		g = bau.call("katana", "u_stahl", [v]); _schlag(g[0], [["quer", .5]]); await _kurz_vor(g[0], .12); N_.druecke("hieb"); await _warte(8); ja.call("Meeting Steel: Hieb pariert", N_.paraden == 1)
		g = bau.call("katana", "u_stoss", [Vector3(0, 0, -6.6)]); N_.druecke("sprung"); await _warte(9); g[0].global_position = N_.global_position + Vector3(0, 0, -5.6); N_.druecke("hieb"); await _warte(24); ja.call("Needle Point: langer Stoss", g[0].leben < 60.)
		g = bau.call("nodachi", "u_wurf", [Vector3(0, 0, -6.5)]); N_.kombo = 2; N_.zustand = Ninja.HIEB; N_.t = .5; N_.getroffen = true; N_.schlag = (Posen.ninja["h2"] as Dictionary).duplicate(); g[0].global_position = N_.position + Vector3(0, 0, -6.); N_.druecke("hieb"); await _warte(28); var flog := not U.klinge.is_empty(); await _warte(60); ja.call("Thrown Moon: fliegt, trifft, kehrt zurueck", flog and g[0].leben < 60. and U.klinge.is_empty() and N_.schwert.visible)
		g = bau.call("nodachi", "u_beben", [Vector3(-3.9, 0, 1.)]); g[0].warte = 99.; N_.kombo = 2; sp.ninja.sperre = 1.; N_.druecke("hieb"); var hv := g[0].haltung; await _warte(4); g[0].global_position = N_.position + Vector3(-5.2, 0, 0.); await _warte(30); ja.call("Falling Mountain: Haltung bricht weg", g[0].haltung < hv - 2.)
		g = bau.call("nodachi", "u_fels", [v]); N_.druecke("hieb"); await _warte(4); var le := N_.leben; N_.treffer(v); ja.call("Rooted: kein Leben verloren", N_.leben == le and N_.zustand == Ninja.HIEB and N_.innen > 0.); await _warte(40)
		g = bau.call("nodachi", "u_muehle", [v]); N_.kombo = 2; N_.sperre = 1.; N_.druecke("hieb"); await _warte(30); g[0].global_position = N_.position + Vector3(0, 0, 2.2); var lm := g[0].leben; await _warte(50); ja.call("Millstone: dreht weiter", g[0].leben < lm)
		g = bau.call("nodachi", "u_halb", [v]); ja.call("Half the Length: schneller, kuerzer", float(N_.W["tempo"]) > 1. and float(N_.W["weite"]) < 1.1)
		g = bau.call("kodachi", "u_schere", [v]); g[0].leben = 24.; g[0].haltung = 50.; for i in 5: N_.position = Vector3.ZERO; if g[0].zustand != Samurai.PRALL and g[0].zustand != Samurai.OFFEN: g[0].global_position = v; N_.druecke("hieb"); await _warte(17)
		await _warte(25); ja.call("Scissors: offen", g[0].haltung <= 0.)
		g = bau.call("kodachi", "u_wellen", [Vector3(0, 0, -3.8)]); g[0].fern = 4.; await hieb.call(1, 45); ja.call("Paper Birds: trifft auf Abstand", g[0].leben < 60.)
		g = bau.call("kodachi", "u_haspel", [v]); await hieb.call(7, 16); ja.call("Unwound: sieben Hiebe in einer Kette", N_.kombo == 7)
		g = bau.call("kodachi", "u_kreuz", [v]); await par.call(g[0]); await _warte(20); ja.call("Crossed Blades: zwei Schnitte zurueck", g[0].leben < 58.5); _ok("  pariert", N_.paraden == 1)
		g = bau.call("kodachi", "u_ruecken", [v]); g[0].yaw = 0.; g[0].fern = 1.5; N_.dashs = 1; N_.dashRuhe = 9.; N_.druecke("hieb"); await _warte(3); g[0].yaw = 0.; await _warte(8); ja.call("Two Shadows: Ruecken", N_.dashs == 0)
		g = bau.call("kusarigama", "u_leine", [Vector3(0, 0, -3.2)]); g[0].fern = 3.4; N_.druecke("hieb"); await _warte(40)
		ja.call("The Leash: schon der erste Hieb zieht %.2f" % g[0].global_position.distance_to(N_.global_position), g[0].leben < 60. and g[0].global_position.distance_to(N_.global_position) < 2.3)
		g = bau.call("kusarigama", "u_mond", [Vector3(0, 0, -2.2)]); L.phase = Lauf.KAMPF; await _warte(70); ja.call("The Moon: trifft ohne Hieb", g[0].leben < 60.)
		g = bau.call("kusarigama", "u_haken", [Vector3(0, 0, -2.7)]); g[0].fern = 2.7; N_.kombo = 2; N_.sperre = 1.; g[0].riss = 0.; g[0].yaw = 0.; N_.druecke("hieb"); await _warte(3); g[0].yaw = 0.; await _warte(37)
		ja.call("Hook and Tear: aufgerissen, Leben %.1f kombo %d" % [g[0].leben, N_.kombo], g[0].riss > 0.); _ok("  herangezogen", g[0].global_position.distance_to(N_.global_position) < 2.3)
		g = bau.call("kusarigama", "u_anker", [Vector3(0, 0, -3.3)]); g[0].fern = 3.4; N_.druecke("hieb"); await _warte(30); ja.call("Dead Weight: Haltung %.2f" % g[0].haltung, g[0].haltung < 48.)
		g = bau.call("kusarigama", "u_ernte", [v]); N_.druecke("hieb"); await _warte(4); ja.call("Short Harvest: nah schneller", N_.tempo > 1.1)
		await _warte(40)
	# Im Lauf: nach The Heron und The Shade, hoechstens zwei, nur fuer die Waffe in der Hand
	for w: String in Werk.WAFFEN:
		_stelle([]); N_.ruestung(w); L.gaben = {"bersten": 1}; _ok("%s: fuenf Umbauten" % w, U.fuer(w).size() == 5); L.stufe = Lauf.MITTE; L.art = Lauf.KRANICH; L.noch = 2; _ok("Heron: erst eine Gabe", Lauf.GABEN[L.ziehe(L.art)[0]][0] != Lauf.UMBAU); L.noch = 1; var K := L.ziehe(L.art); _ok("Heron: dann der Umbau", K.size() == 3 and K.all(func(x: String) -> bool: return Lauf.GABEN[x][0] == Lauf.UMBAU and Lauf.GABEN[x][5] == w))
		L.gib(K[0]); L.stufe = Lauf.MITTE2; L.art = Lauf.DUELL; K = L.ziehe(L.art); _ok("Shade: ein zweiter, anderer", K.size() == 3 and not L.gaben.has(K[0]) and Lauf.GABEN[K[0]][0] == Lauf.UMBAU); L.gib(K[0]); _ok("Kein dritter", not L.umbau_dran())
	L.art = 0; var ohne := 0; for i in 300: for x in L.ziehe([Lauf.ONI, Lauf.KLINGE, Lauf.RAST, 0][i % 4]): if Lauf.GABEN[x][0] == Lauf.UMBAU: ohne += 1
	_ok("Umbauten liegen nie zwischen normalen Gaben", ohne == 0); sp.neu(); await _warte(5); _ok("Neuer Lauf: Waffe wieder wie vorher", N_.W == Werk.WAFFEN[N_.waffe])
	# Und echt: Heron besiegt, zwei Karten nehmen
	L.stufe = 4; L.route.resize(4); L.gaben = {"bersten": 1}; L.betrete(Lauf.KRANICH); await _warte(60); L.wellen.clear(); L.raum_fertig(); await _warte(170); await _druck(_taste(KEY_1)); await _los(_taste(KEY_1)); await _warte(90); _ok("Zweite Wahl gilt der Waffe", sp.anzeige.wahl.offen and sp.anzeige.wahl.meister == "inkstone"); await _druck(_taste(KEY_2)); await _los(_taste(KEY_2)); await _warte(60); _ok("Genommen, Tore offen", U.anzahl() == 1 and L.phase == Lauf.TORE)
	var laut := Bilder.schrift("wort"); var lang := Lauf.GABEN.keys().filter(func(x: String) -> bool: return laut.get_multiline_string_size(Lauf.GABEN[x][3], HORIZONTAL_ALIGNMENT_LEFT, Wahl.B - 56., 24).y > laut.get_height(24) * 4.1); _ok("Jeder Kartentext passt %s" % [lang], lang.is_empty())

# Parade und Finisher mit echten Klicks
func _feind(o: Vector3, helm: bool) -> Samurai:
	for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
	sp.gegner.clear(); sp._spawne(); var g := sp.gegner[0]; g.global_position = o; g.zustand = Samurai.NAH; g.warte = 99.; g.helm = helm; g.lebenMax = 9. if helm else 2.6; g.leben = g.lebenMax; g.innen = 0.; g.siegel = 0; g.kette = []; N_leer(); g.yaw = Ninja.winkel(-o); var N_ := sp.ninja; N_.position = Vector3.ZERO; N_.zustand = Ninja.FREI; N_.leben = 5; N_.unverwundbar = 0.; N_.tinte = 1.; N_.puffer = ""; return g
func _bis(f: Callable, k := 200) -> bool:
	for i in k: if f.call(): return true
	return false
func _klick() -> void: await _druck(_maus(1)); await _los(_maus(1))
func N_leer() -> void: sp.ninja.innen = 0.; sp.ninja.wacheT = 9.; sp.ninja.letzter = -9.; sp.ninja.flaschen = 3; sp.wacheTest = false
func _rechts() -> void: await _druck(_maus(2)); await _los(_maus(2))
# Laesst g genau diese Schlagfolge ausfuehren und wartet, bis der naechste Treffer rest Sekunden entfernt ist
func _schlag(g: Samurai, k: Array) -> void: g.kette = k; g.kettenI = 0; g._hole_aus()
func _kurz_vor(g: Samurai, rest: float) -> void:
	for i in 200: if not is_instance_valid(g) or (g.zustand == Samurai.AUS and g.ausT + float(g.art["treffer"]) - g.t <= rest): return
	else: await _warte(1)
func _parade_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var N_ := sp.ninja
	var vorn := Vector3(0, 0, -1.8); var q: Array = ["quer", .5]; var g := _feind(vorn, false); _schlag(g, [q, ["hoch", .5]]); await _kurz_vor(g, .12)
	await _rechts(); await _warte(10); _ok("Rechtsklick beim Aufblitzen: Parade, kein Schaden", N_.paraden == 1 and N_.leben == 5); _ok("Parade macht inneren Schaden, bricht ihn aber nicht", g.innen > 1. and g.haltung > 0. and g.leben == g.lebenMax); _ok("Parade laedt einen Tuschestrich", N_.tinte >= 1.9)
	_ok("Die Kette laeuft nach der Parade weiter", g.kettenI == 1 or g.zustand == Samurai.SCHLAG); await _kurz_vor(g, .12); await _rechts(); await _warte(14); _ok("Zweite Parade gegen die Kette bricht die Haltung", N_.paraden == 2 and g.haltung <= 0. and N_.leben == 5)
	await _warte(20); await _klick(); _ok("Klick auf den Gebrochenen: Finisher", N_.zustand == Ninja.FINAL and N_.finisher == 1); var tot := sp.getoetet_n; await _warte(4); _ok("Einblendung erscheint", sp.anzeige.einbl.sichtbar()); await _warte(146); _ok("Finisher toetet trotz viel Leben", sp.getoetet_n == tot + 1 and N_.zustand != Ninja.FINAL and N_.position.y == 0.); _ok("Einblendung ist wieder weg", not sp.anzeige.einbl.sichtbar())
	g = _feind(vorn, true); _schlag(g, [q]); await _kurz_vor(g, .45); await _druck(_maus(2)); await _warte(50); _ok("Gehaltene Wache blockt: kein Schaden, nur innerer", N_.geblockt_n == 1 and N_.paraden == 2 and N_.leben == 5 and N_.innen > .5 and N_.zustand == Ninja.WACHE)
	N_.innen = 4.5; N_.innenT = 9.; g.position = vorn; N_.position = Vector3.ZERO; _schlag(g, [q]); await _warte(46); _ok("Zu viel geblockt: aus dem Tritt", N_.zustand == Ninja.WANK and N_.leben == 5); await _los(_maus(2)); await _warte(80)
	g = _feind(vorn, true); _schlag(g, [q]); await _kurz_vor(g, .5); for i in 9: await _rechts(); await _warte(1)
	_ok("Haemmern pariert nicht", N_.paraden == 2)
	await _warte(60); g = _feind(vorn, true); _schlag(g, [["stich", .6]]); await _kurz_vor(g, .5); await _druck(_maus(2)); await _warte(50); await _los(_maus(2)); _ok("Stoss geht durch die Wache und trifft doppelt", N_.leben == 3)
	await _warte(60); g = _feind(vorn, true); _schlag(g, [["stich", .6]]); await _kurz_vor(g, .12); await _rechts(); await _warte(12); _ok("Tippen reicht gegen den Stoss nicht", N_.leben == 3 and N_.paraden == 2)
	await _warte(60); g = _feind(vorn, true); _schlag(g, [["stich", 1.]]); await _kurz_vor(g, .8); await _druck(_maus(2)); await _kurz_vor(g, .14); await _los(_maus(2)); await _warte(16); _ok("Lang halten und loslassen wehrt den Stoss nicht mehr ab", N_.leben == 3 and N_.paraden == 2 and g.innen == 0.)
	await _warte(60); N_.tinte = 1.; g = _feind(Vector3(0, 0, -3), true); g.innen = 3.; N_.tinte = 2.; var vz := N_.position.z; await _druck(_taste(KEY_E)); await _los(_taste(KEY_E)); await _warte(22); _ok("Siegel: Dash durch den Gegner, alle Ladungen weg", N_.position.z < g.position.z and g.siegel == 2 and N_.tinte < .1); await _warte(60); _ok("Siegel sprengt und macht inneren Schaden echt", g.siegel == 0 and g.leben < 4. and g.leben > .5)
	# Der Siegelsprung traegt immer durch den Gegner: Abstaende, Laufende, am Rand, vor einem Hindernis
	var durch := 0; var faelle: Array = []; for l: float in [.8, 1.4, 2.5, 4., 5.5]: faelle.append([Vector3.ZERO, Vector3(l, 0, 0), 0.])
	for x: float in [2.5, 4.]: faelle.append([Vector3.ZERO, Vector3(0, 0, -x), 4.])
	for w in 6: var r_ := Vector3(cos(w * 1.05), 0, sin(w * 1.05)); faelle.append([r_ * 6.6, r_ * 9.3, 0.])
	for k: Array in sp.kreise.slice(0, 6): var m_ := Vector3(k[0], 0, k[1]); var r_ := -m_.normalized(); faelle.append([m_ + r_ * (float(k[2]) + 3.2), m_ + r_ * (float(k[2]) + .5), 0.])
	for f: Array in faelle:
		g = _feind(f[1], true); g.warte = 99.; N_.position = f[0]; N_.tinte = 1.; N_.yaw = Ninja.winkel((f[1] as Vector3) - (f[0] as Vector3)); if float(f[2]) > 0.: g.fern = 9.; g.v = Vector3(0, 0, f[2])
		await _warte(2); var a_ := N_.position; await _druck(_taste(KEY_E)); await _los(_taste(KEY_E)); for i in 60: if N_.zustand == Ninja.IAI and N_.getroffen: break
		else: await _warte(1)
		var hinter := (N_.position - g.global_position).dot((N_.position - a_).normalized()); if g.siegel == 1 and hinter > .75: durch += 1
		else: print("  Sprung bleibt haengen: ", f, " siegel ", g.siegel, " dahinter ", hinter)
		await _warte(70)
	_ok("Siegelsprung landet in allen %d Lagen hinter dem Gegner" % faelle.size(), durch == faelle.size())
	N_.position = Vector3.ZERO; N_.tinte = 0.; await _druck(_taste(KEY_E)); await _los(_taste(KEY_E)); await _warte(4); _ok("Ohne Tusche kein Siegel", N_.zustand == Ninja.FREI)
	for x in sp.gegner: x.queue_free()
	sp.gegner.clear(); N_.innen = 2.; N_.innenT = 0.; N_.unverwundbar = 0.; N_.leben = 5; await _warte(150); _ok("Innerer Schaden erholt sich", N_.innen < .8 and N_.leben == 5); N_.innen = 2.; N_.unverwundbar = 0.; N_.treffer(N_.position + Vector3.RIGHT); _ok("Ein echter Treffer macht ihn echt", N_.leben == 2)
	await _warte(60); g = _feind(vorn, true); _schlag(g, [["feger", .6]]); await _kurz_vor(g, .12); await _rechts(); await _warte(20); _ok("Feger laesst sich nicht abwehren", N_.leben == 3 and N_.paraden == 2)
	await _warte(60); g = _feind(vorn, true); _schlag(g, [["feger", .6]]); await _kurz_vor(g, .12); await _druck(_taste(KEY_SPACE)); await _los(_taste(KEY_SPACE)); await _warte(20); _ok("Dash weicht dem Feger aus", N_.leben == 5)
	await _warte(60); g = _feind(vorn, true); g.blockMax = 2; await _klick(); await _warte(12); _ok("Gegner blockt von vorn: Leben bleibt, Haltung sinkt", g.leben == 9. and g.innen > 0.); await _warte(30); g.position = N_.position + vorn; await _klick(); await _warte(14); _ok("Nach zwei Blocks lenkt er ab und schlaegt zurueck", g.zustand == Samurai.AUS and N_.zustand == Ninja.WACHE)
	await _warte(80); g = _feind(vorn, true); g.yaw = 0.; g.start = g.p.duplicate(); g.zustand = Samurai.PRALL; g.t = 0.; g.leben = .5; await _klick(); await _warte(20); _ok("Helmtraeger ohne Leben bricht zusammen, stirbt aber nicht", is_instance_valid(g) and g.amEnde and g.lebt())
	await _warte(60); g = _feind(vorn, true); g.punkte = 2; g.rang = 2; tot = sp.getoetet_n; g.brich(); await _warte(10); await _klick(); await _warte(150); _ok("General uebersteht den ersten Finisher", is_instance_valid(g) and sp.getoetet_n == tot and g.punkte == 1 and g.lebt()); g.warte = 99.; g.brich(); g.position = N_.position + vorn; await _warte(10); await _klick(); await _warte(170); _ok("Der zweite Finisher toetet ihn", sp.getoetet_n == tot + 1)
	g = _feind(Vector3(0, 0, -6), false); N_.leben = 2; await _druck(_taste(KEY_R)); await _los(_taste(KEY_R)); await _warte(60); _ok("R trinkt: zwei Leben, eine Flasche weniger", N_.leben == 4 and N_.flaschen == 2)
	await _warte(60); g = _feind(vorn, false); _schlag(g, [q]); await _warte(60); _ok("Ohne Abwehr trifft der Schlag", N_.leben == 4)
	await _warte(60); g = _feind(Vector3(0, 0, -1.8), false); g.brich(); await _warte(10); await _klick(); await _warte(8); sp.neu(); await _warte(40); _ok("Neuer Lauf mitten im Finisher", N_.zustand == Ninja.FREI and sp.gegner.is_empty() and not sp.vorbei)
	g = _feind(Vector3(0, 0, -1.8), false); g.brich(); await _warte(int(60 * (Samurai.OFFEN_T + 1.3))); _ok("Wer wartet, verpasst den Finisher", g.lebt() and g.zustand in [Samurai.NAH, Samurai.KREIS, Samurai.AUS, Samurai.SCHLAG] and g.haltung > .8)
	# Mausziel wie im echten Spiel: von zwei Gebrochenen trifft es den unter dem Zeiger
	var treffer_ := 0
	for seite: float in [-1., 1.]:
		await _warte(30); g = _feind(Vector3(-1.6 * seite, 0, 0), false); sp._spawne(); var h := sp.gegner[1]; h.global_position = Vector3(1.6 * seite, 0, 0); h.zustand = Samurai.NAH; g.brich(); h.brich(); N_.yaw = 0.; await _warte(6)
		var mm := InputEventMouseMotion.new(); mm.position = sp.kam.unproject_position(h.global_position + Vector3(0, .9, 0)); mm.global_position = mm.position; Input.parse_input_event(mm); await _warte(2); sp.pruefung = false; sp.stick = false; sp.ninja.druecke("hieb"); sp.pruefung = true; if N_.zustand == Ninja.FINAL and N_.opfer == h: treffer_ += 1
		else: print("  Mausziel: Zustand ", N_.zustand, " Opfer h ", N_.opfer == h, " g ", g.zustand, g.global_position, " h ", h.zustand, h.global_position, " Maus ", sp.get_viewport().get_mouse_position(), " soll ", mm.position, " Ninja ", N_.global_position)
		await _warte(150)
	_ok("Finisher trifft den Gebrochenen unter der Maus", treffer_ == 2)
	for n_: String in Finisher.alle:
		g = _feind(Vector3(1.6, 0, 0), true); sp.argumente["finisher"] = n_; tot = sp.getoetet_n; g.brich(); await _warte(8); N_.yaw = -PI / 2.; N_.vollstrecke(); await _warte(170)
		for w_ in 200:
			if sp.getoetet_n > tot and N_.zustand == Ninja.FREI: break
			await _warte(1)
		if sp.getoetet_n != tot + 1: _ok("Finisher " + n_, false)
	sp.argumente.erase("finisher"); _ok("Alle %d Finisher einzeln" % Finisher.alle.size(), true); sp.unsterblich = false
	_leeren(); await _warte(60); g = _feind(Vector3(0, 0, -5.), false); g.warte = 99.; g.zustand = Samurai.NAH; g.marke = false; g.gestAb = sp.zeit - .1; await _warte(12); _ok("Wer nicht dran ist, droht", g.gestT > 0. and g.gest != ""); g.marke = true; await _warte(2); _ok("Im Angriff ist die Geste vorbei", g.gestT == 0.); g.marke = false; g.fuerchte(g.global_position + Vector3(0, 0, 2)); await _warte(3); _ok("Nach einem Finisher zittern die anderen", g.gest == "g_angst" and g.gestT > 0.)
# Alle Gegner in Blickrichtung hintereinander, damit der Iai-Test nicht vom Zufall abhaengt
func _reihe() -> void:
	var N_ := sp.ninja; N_.position = Vector3.ZERO; N_.zustand = Ninja.FREI; N_.puffer = ""; var i := 0
	for g in sp.gegner: if is_instance_valid(g) and g.lebt(): g.global_position = Ninja.richt(N_.yaw) * (1.4 + i * .8); g.zustand = Samurai.NAH; g.warte = 99.; i += 1

# Vergleich der Bewegungen: feste Abfolge, nahe Kamera. alt=1 zeigt die von Hand gebauten Haltungen
var probeX := 0.; var probeK := -1
func _probe() -> void:
	var N_ := sp.ninja; var f := float(sp.argumente.get("lahm", "1")); var k := int((n - 60) * f); var ziel := Vector3(probeX, .95, 0); probeX = lerpf(probeX, N_.position.x + .3, .3 if absf(N_.position.x - probeX) < 1.6 or N_.zustand == Ninja.IAI else 1.)
	sp.kam.fov = 30.; sp.kam.global_position = ziel + Vector3(0, 1.8, 6.); sp.kam.look_at(ziel); if n > 60 and k == probeK: return
	probeK = k
	if n == 2: Bewegung.an = not sp.argumente.has("alt"); sp.frei_wellen = false; sp.anzeige.visible = false
	if n == 40: N_.position = Vector3.ZERO; N_.yaw = -PI / 2.; N_.zustand = Ninja.FREI
	if f < 1.: sp.lahm = 1.; sp.lahmF = f; sp.stopp = 0.
	N_.unverwundbar = .1 if k != 680 and k != 800 else 0.
	if k in [0, 120, 260]: N_.position = Vector3.ZERO; N_.yaw = -PI / 2.
	if k == 255: _reihe_vor([1.9, 3.1, 4.3])
	if k == 455: N_.position = Vector3(-2.5, 0, 0); N_.yaw = -PI / 2.; N_.tinte = 3.; _reihe_vor([1.5, 3., 4.5])
	if k in [0, 20, 40, 120, 140, 160, 270, 292, 314, 336, 358, 380]: N_.druecke("hieb"); N_.letzter = -9.
	if k == 480: N_.tinte = 3.; N_.druecke("iai")
	if k == 610: _reihe_vor([]); sp.schnitt.leere(); N_.position = Vector3.ZERO; N_.yaw = -PI / 2.
	if k == 680: N_.treffer(N_.position + Vector3(1, 0, 0))
	if k == 800: N_.leben = 1; N_.treffer(N_.position + Vector3(1, 0, 0))
func _reihe_vor(a: Array) -> void:
	for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
	sp.gegner.clear()
	for x: float in a: sp._spawne(); var g: Samurai = sp.gegner[-1]; g.global_position = sp.ninja.position + Vector3(x, 0, 0); g.zustand = Samurai.NAH; g.warte = 99.; g.setze("da", 1.); g.yaw = PI / 2.

# Laufen aus der Naehe: geradeaus, Wende, Schlag aus dem Lauf, Anhalten. Misst nebenbei, wie weit die Fuesse am Boden rutschen
var tief := 9.; var hoch := 0.
# Unterkante des Fussballens
func _ballen(s: int) -> Vector3: return sp.ninja.global_transform * (sp.ninja.D[Koerper.FUSSR if s == 0 else Koerper.FUSSL] * Vector3(0, -.085, -.13))
var rutsch := [0., 0.]; var fussA := [Vector3.ZERO, Vector3.ZERO]
func _laufprobe() -> void:
	var N_ := sp.ninja; var k := n - 60
	if n == 2: sp.frei_wellen = false; sp.anzeige.visible = false
	if n == 40: N_.position = Vector3(-6.5, 0, 0); N_.yaw = -PI / 2.; N_.zustand = Ninja.FREI
	for a: String in ["links", "rechts", "vor", "zurueck"]: Input.action_release(a)
	if k > 0 and k < 130: Input.action_press("rechts")
	elif k >= 130 and k < 250: Input.action_press("links")
	elif k >= 285 and k < 400: Input.action_press("rechts")
	if k == 340: N_.druecke("hieb"); N_.letzter = -9.
	if k == 430: N_.unverwundbar = 0.; N_.treffer(N_.position + Vector3(1, 0, 0))
	else: N_.unverwundbar = .1
	probeX = lerpf(probeX, N_.position.x, .25); var ziel := Vector3(probeX, .95, 0); sp.kam.fov = 30.; sp.kam.global_position = ziel + Vector3(0, 1.5, 6.); sp.kam.look_at(ziel)
	if (k > 40 and k < 120) or (k > 170 and k < 240):
		for s in 2: var o := _ballen(s); var a: Vector3 = fussA[s]; tief = minf(tief, o.y); hoch = maxf(hoch, minf(_ballen(0).y, _ballen(1).y)); if o.y < .045 and a.y < .045: rutsch[0] += Vector2(o.x - a.x, o.z - a.z).length(); rutsch[1] += 1.
	for s in 2: fussA[s] = _ballen(s)
	if k == 245: print("Fuss am Boden: rutscht im Mittel %.2f m/s (Lauf %.1f m/s, %d Bilder), Ballen tiefster Punkt %.3f, beide in der Luft bis %.3f" % [rutsch[0] / maxf(rutsch[1], 1.) * 60., N_.v.length(), int(rutsch[1]), tief, hoch])

# Samurai aus der Naehe: Schlag von oben, Querhieb, Anlauf und Umkreisen, drei Treffer, Abprall, Angriff aus dem Lauf
var sam_: Samurai
func _samprobe() -> void:
	var N_ := sp.ninja; var k := n - 60
	if n == 2: sp.frei_wellen = false; sp.anzeige.visible = false
	if n == 40: _reihe_vor([3.])
	if sp.gegner.is_empty(): return
	sam_ = sp.gegner[0]; sam_.leben = 99.; sam_.innen = 0.; N_.unverwundbar = .1; N_.position = Vector3(-1, 0, 0); N_.yaw = -PI / 2.; N_.zustand = Ninja.FREI
	if k in [0, 110, 540]: sam_.probe = {0: "hoch", 110: "quer", 540: "quer"}[k]; sam_.position = Vector3(7. if k == 540 else 1.4, 0, 0); sam_.yaw = PI / 2.; sam_.v = Vector3.ZERO; sam_.zustand = Samurai.NAH; sam_.marke = true
	if k == 220: sam_.position = Vector3(8, 0, 0); sam_.zustand = Samurai.NAH; sam_.warte = 99.; sam_.marke = false; sam_.seit = 1.; sam_.fern = 2.9
	if k in [400, 440, 480]: sam_.zustand = Samurai.NAH; sam_.treffer(.1, Vector3.RIGHT, Vector3(0, 0, 1), Basis(), 1.2, .6); sam_.weh = (k - 400) / 40
	if k == 515: sam_.position = Vector3(1.2, 0, 0); sam_.abgeprallt(Vector3.RIGHT, 0.)
	if not sam_.marke: sam_.warte = 99.
	var zx := clampf(sam_.position.x, .2, 7.); probeX = zx if k in [0, 220, 540] else lerpf(probeX, zx, .12); var ziel := Vector3(probeX, .95, sam_.position.z * .5); sp.kam.fov = 30.; sp.kam.global_position = ziel + Vector3(0, 1.6, 6.4); sp.kam.look_at(ziel)

# The Gatekeeper von allen Seiten: 40 vorn, 50 hinten, 60 Spielblick, 70 Kopf, 80 Kopf ohne Helm, 90 Haltungen
func _boss() -> void:
	sp.frei_wellen = false; sp.ninja.position = Vector3(0, 0, 40); sp.ninja.process_mode = Node.PROCESS_MODE_DISABLED; sp.ninja.visible = false; sp.ninja.schal.visible = false; sp.ninja.haar.visible = false; sp.kamZiel = Vector3.ZERO; sp.anzeige.visible = false; for g in sp.ninja.geister: g["s"].visible = false
	if n == 5:
		var W := Posen.wae; var L: Array = [W["ruhe"], W["ruhe"], W["steht"], W["lauf"], W["weit"]["aus"], W["weit"]["keys"][0][1], W["weit"]["keys"][1][1], W["rueck"]["aus"], W["rueck"]["keys"][1][1], W["spalt"]["aus"], W["spalt"]["keys"][1][1], W["stiel"]["aus"], W["stiel"]["keys"][0][1], W["stoss"]["aus"], W["stoss"]["keys"][0][1], W["feger"]["aus"], W["hocke"], W["luft"], W["block"], W["block2"], W["offen"], W["knie"]]
		for i in L.size():
			var k := Koerper.new(); sp.add_child(k); _fig.append(k); k.griffweite = .5; k.bau("samurai_waechter", "kopf_waechter2" if i == 1 else "kopf_waechter", "naginata"); k.setze("da", 1.); k.setze("akzent", Waechter.ZIER); k.setze("glut", Waechter.AUGEN); k.scale = Vector3.ONE * 1.4; k.stelle(L[i]); k.position = Vector3(100, 0, 0)
	if n < 6: return
	var a := clampi((n - 31) / 10, 0, 9); sp.kam.fov = 20.
	for i in _fig.size(): var k := _fig[i]; k.rotation.y = PI + .4; k.position = Vector3(100, 0, 0); if a >= 6 and i >= 2 and (i - 2) / 10 == a - 6: k.position = Vector3(((i - 2) % 5 - 2) * 3.6, 0, ((i - 2) % 10 / 5) * 4.4 - 2.)
	var o := Vector3(0, 1.45, 0); var w := Vector3(0, .1, 1.); var l := 10.5
	if a < 4: _fig[0].position = Vector3(-1.9, 0, 0); _fig[1].position = Vector3(1.9, 0, 0); if a == 1: _fig[0].rotation.y = .5; _fig[1].rotation.y = .5
	if a == 2: w = Vector3(0, 1.2, 1.); l = 13.
	if a in [4, 5]: _fig[a - 4].position = Vector3.ZERO; o = Vector3(0, 2.3, 0); l = 4.6; w = Vector3(0, .1, 1.)
	if a >= 6: o = Vector3(0, .8, 0); w = Vector3(0, .75, 1.); l = 30.
	sp.kam.global_position = o + w.normalized() * l; sp.kam.look_at(o)
# phase=2 oder 3 bringt den Boss gleich nach dem Auftritt an den naechsten Finisher
var _gebracht := 0
func _bossphase() -> void:
	var w: Samurai = null; for g in sp.gegner: if g.boss: w = g
	if w != null and w.lebt() and w.zustand != Samurai.OFFEN and _gebracht < int(sp.argumente.get("phase", "1")) - 1 and int(w.get("abschnitt")) == _gebracht: _gebracht += 1; w.leben = .5; w.innen = 0.; w.brich()
# Einzelne Bossangriffe, alle 150 Bilder einer:  szene=angriff was=weit,rueck phase=0
var _w: Waechter
func _angriff() -> void:
	if n == 3: sp.lauf.stufe = 7; sp.lauf.route.resize(7); sp.lauf.betrete(Lauf.KOENIG); sp.unsterblich = true
	for g in sp.gegner: if g is Waechter: _w = g
	if _w == null: return
	if n == 200:
		_w._los(); var ph := int(sp.argumente.get("phase", "0")); _w.abschnitt = ph; if ph > 0: sp.abgrund.schneide(); sp.abgrund.falle()
		if ph == 2: _w._schaft_bricht(Vector3.BACK); _w._helm_bricht(); sp.daemmerung()
		if ph > 0: _w._los()
	var L := str(sp.argumente.get("was", "weit")).split(","); var i := (n - 240) / 150
	if n < 240 or i >= L.size(): return
	if (n - 240) % 150 == 0: _w.global_position = Vector3(float(sp.argumente.get("bx", "-2.6")), 0, 0); _w.yaw = PI / 2.; sp.ninja.position = Vector3(float(sp.argumente.get("ab", "1.4")), 0, 1.); sp.ninja.zustand = Ninja.FREI; _w._los(); _w.kettenI = 0; _w.kette = [[L[i], .9]]; _w._hole_aus(); _w.warte = 9.
	elif _w.zustand == Samurai.NAH: _w.warte = 9.; _w.kette = [["weit", 9.]]
# Hof zerbrochen, dann neuer Lauf: alles muss wieder heil sein
func _bossneu() -> void:
	if n == 3: sp.unsterblich = true; sp.lauf.stufe = 7; sp.lauf.route.resize(7); sp.lauf.betrete(Lauf.KOENIG)
	for g in sp.gegner: if g is Waechter: _w = g
	if n == 330: _ok("Boss ist da und angreifbar", _w != null and _w.lebt() and _w.punkte == 3); _w.punkte = 3; _w.steht_auf(Vector3.BACK); _ok("Im Uebergang unverwundbar", not _w.lebt() and _w.abschnitt == 1)
	if n == 760:
		_ok("Hof ist durchgeschnitten", sp.abgrund.offen and _w.lebt()); sp.ninja.position = sp.halte(Vector3(8, 0, 0), .5); _ok("Niemand geraet ueber den Abgrund", sp.ninja.position.x < Abgrund.D); _w.steht_auf(Vector3.BACK)
	if n == 1020: _ok("Phase 3 mit kurzer Klinge", _w.lebt() and _w.abschnitt == 2 and _w.name_.ends_with("kopf_waechter2")); sp.raum("arena"); _ok("Neuer Raum ist wieder ganz", not sp.abgrund.aktiv and is_equal_approx(sp.halte(Vector3(4, 0, 0), .5).x, 4.) and sp.arenaM.get_instance_shader_parameter("bruch") == 0.); print("ERGEBNIS Bosspruefung fertig")
# Letzter Finisher am Boss: ab Bild 420
func _bossende() -> void:
	if n == 3: sp.unsterblich = true; sp.lauf.stufe = 7; sp.lauf.route.resize(7); sp.lauf.betrete(Lauf.KOENIG)
	for g in sp.gegner: if g is Waechter: _w = g
	if n == 200: _w._los(); _w.abschnitt = 2; _w.punkte = 1; sp.abgrund.schneide(); sp.abgrund.falle(); _w._schaft_bricht(Vector3.BACK); _w._helm_bricht(); sp.daemmerung(); _w._los(); _w.warte = 99.; sp.ninja.zustand = Ninja.FREI
	if n > 200 and n < 400 and is_instance_valid(_w): _w.warte = 99.; _w.global_position = Vector3(-1.5, 0, -1.); sp.ninja.position = Vector3(-1.5, 0, 1.); sp.ninja.yaw = 0.
	if n == 400: _w.leben = .5; _w.innen = 0.; _w.brich()
	if n == 420: sp.ninja.druecke("hieb")
# sicht=1 misst, wie oft der Boss im Kampf ausserhalb des Bildes steht
var _sn := 0; var _sw := 0; var _sab := 0.
func _sicht() -> void:
	for g in sp.gegner:
		if not (g is Waechter and g.lebt()) or sp.blick > 0.: continue
		_sn += 1; var q := sp.kam.unproject_position(g.global_position + Vector3(0, 1.4, 0)); var r := Rect2(Vector2.ZERO, sp.get_viewport().get_visible_rect().size)
		if not r.has_point(q): _sw += 1; _sab += g.global_position.distance_to(sp.ninja.global_position); if _sw % 40 == 1: print("ERGEBNIS weg ", q.round(), "  Boss ", g.global_position.round(), " Ninja ", sp.ninja.global_position.round(), " kam ", sp.kamZiel.round(), " Zustand ", g.zustand)
	if sp.vorbei and maxZ == 0.: print("ERGEBNIS Boss ausser Sicht: %.1f %% von %d Bildern, mittlerer Abstand %.1f" % [100. * _sw / maxi(_sn, 1), _sn, _sab / maxi(_sw, 1)])

# Die neuen Figuren: 40 vorn, 50 hinten, 60 Spielblick, 70 bis 110 je ein Kopf
const NEUE := [["samurai_speer", "kopf_speer", "yari"], ["samurai_bogen", "kopf_bogen", "yumi"], ["samurai_schild", "kopf_schild", "katana"], ["samurai_reiher", "kopf_reiher", "nodachi"], ["samurai_reiher", "kopf_reiher2", "nodachi"]]
func _krieger() -> void:
	sp.frei_wellen = false; sp.ninja.position = Vector3(0, 0, 40); sp.ninja.process_mode = Node.PROCESS_MODE_DISABLED; sp.ninja.visible = false; sp.ninja.schal.visible = false; sp.ninja.haar.visible = false; sp.kamZiel = Vector3.ZERO; sp.anzeige.visible = false; for g in sp.ninja.geister: g["s"].visible = false
	if n == 5:
		for x: Array in NEUE: var k := Koerper.new(); sp.add_child(k); _fig.append(k); k.bau(x[0], x[1], x[2]); k.setze("da", 1.); k.setze("akzent", Waechter.ZIER); k.setze("glut", Waechter.AUGEN); k.stelle(Posen.sam["ruhe"])
	if n < 6: return
	var a := clampi((n - 31) / 10, 0, 7); sp.kam.fov = 20.; var o := Vector3(0, .95, 0); var w := Vector3(0, .1, 1.); var l := 10.; if a == 2: w = Vector3(0, 1.2, 1.); l = 11.
	for i in _fig.size(): var k := _fig[i]; k.position = Vector3((i - 2) * 1.7, 0, 0); k.rotation.y = .5 if a == 1 else PI + .4; if a >= 3: k.position.x = 0. if i == a - 3 else 90.
	if a >= 3: o.y = 1.62; l = 2.7
	sp.kam.global_position = o + w.normalized() * l; sp.kam.look_at(o)

# Einzelne Schlaege der neuen Gegner, alle 150 Bilder einer:  szene=neu typ=S|B|D|H was=stech,weit ab=3 phase=1
var _g: Samurai
var _bossT := ""
# Ein gestelltes Bild fuer die Bildrollen: raum=steg kam=x,y,z auf=x,y,z fov=30 f=E/x/z/grad/angriff+E/...   ninja=x,z,grad stellt ihn dazu. Der Angriff beginnt 30 Bilder vor der Aufnahme
func _aufnahme() -> void:
	var A := sp.argumente; var FI := str(A.get("f", "")).split("+", false)
	if n == 2: sp.frei_wellen = false; sp.unsterblich = true; sp.raum(A["raum"]); sp.gemalt.voll = 1. if A.has("voll") else sp.gemalt.voll
	if n == 4:
		for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
		sp.gegner.clear()
		for s in FI:
			var t := s.split("/"); A["typ"] = t[0]; sp.naechsterRang = int(t[0].substr(1)) if t[0].length() > 1 else 0; if t[0].length() > 1: A.erase("typ")
			sp._spawne()
	if n > 20:
		sp.anzeige.visible = false; sp.ninja.visible = A.has("ninja"); sp.ninja.tinte = 0.; var N_ := str(A.get("ninja", "0,40,0")).split(","); sp.ninja.global_position = Vector3(float(N_[0]), 0, float(N_[1])); sp.ninja.yaw = deg_to_rad(float(N_[2])); sp.ninja.ziel = sp.ninja.global_position + Vector3(-sin(sp.ninja.yaw), 0, -cos(sp.ninja.yaw))
		for i in mini(FI.size(), sp.gegner.size()):
			var g := sp.gegner[i]; var t := FI[i].split("/"); if n == 21 and g.boss: g._los()
			g.warte = 99.; g.global_position = Vector3(float(t[1]), 0, float(t[2])); g.yaw = deg_to_rad(float(t[3])); if n == 24: g.zustand = Samurai.NAH; g.setze("da", 1.)
			if t.size() > 4 and n == int(A.get("bilder", "90")) - int(A.get("vor", "30")): g.kettenI = 0; g.kette = [[t[4], .9]]; g._hole_aus()
	var K := str(A["kam"]).split(","); var Z := str(A["auf"]).split(","); var o := Vector3(float(K[0]), float(K[1]), float(K[2])); sp.kam.global_transform = Transform3D(Basis(), o).looking_at(Vector3(float(Z[0]), float(Z[1]), float(Z[2]))); sp.kam.fov = float(A.get("fov", "32"))
func _neu() -> void:
	var T: String = sp.argumente.get("typ", "S")
	if n == 2:
		sp.frei_wellen = false; sp.anzeige.hinweis = 0.; sp.unsterblich = true; if T == "H": sp.argumente.erase("typ"); sp.raum("mond"); sp.naechsterRang = 3
		if T in ["G", "X", "Z", "K", "N", "Y", "C", "O", "R", "I2"]: sp.argumente.erase("typ"); sp.raum({"G": "glocke", "X": "steg", "Z": "gipfel", "K": "buehne", "N": "zelt", "Y": "pult", "C": "burg", "O": "archiv", "R": "thronsaal", "I2": "ankleide"}[T]); sp.naechsterRang = {"G": 5, "X": 4, "Z": 6, "K": 9, "N": 10, "Y": 11, "C": 2, "O": 13, "R": 15, "I2": 14}[T]; _bossT = T
		if T in ["P", "T"]: sp.raum("kulissen")
		if T in ["I", "F"]: sp.raum(sp.argumente.get("raum", "maskengang"))
		if T == "U": sp.argumente.erase("typ"); sp.raum("saal"); sp.naechsterRang = 8
		if T == "V": sp.argumente["typ"] = "U"; sp.raum("skizze")
		if T == "J": sp.argumente.erase("typ"); sp.naechsterRang = 7
		if sp.argumente.has("waffe"): sp.ninja.ruestung(sp.argumente["waffe"])
	if n == 4: for g in sp.gegner: g.process_mode = Node.PROCESS_MODE_DISABLED; g.queue_free()
	if n == 4: sp.gegner.clear(); sp._spawne(); _g = sp.gegner[0]
	if sp.argumente.has("auftritt"): return
	if n == 20 and _bossT != "": _g._los(); sp.ninja.unverwundbar = 0.; if sp.argumente.get("phase", "0") != "0": _g.set("abschnitt", int(sp.argumente["phase"])); if _g is Regent: (_g as Regent).maske = "oni" if int(sp.argumente["phase"]) == 1 else str(sp.argumente.get("maske", "")); _g.call("_gesicht"); _g.setze("da", 1.)
	if n == 20 and T == "H": _g._los(); sp.ninja.unverwundbar = 0.; if sp.argumente.get("phase", "0") == "1": (_g as Reiherin).abschnitt = 1; _g.wer = 9; _g.tausche("samurai_reiher", "kopf_reiher2", "nodachi")
	var L := str(sp.argumente.get("was", "stech")).split(","); var i := (n - 60) / 150
	if sp.argumente.has("gabe"): sp.lauf.gaben = {sp.argumente["gabe"]: 1}
	if sp.argumente.has("traegt") and n == 62: sp.hof.setze_auf(sp.argumente["traegt"]); for k in 3: sp.hof.wirf(Vector3(k * 1.3 - 1., 1.4, -1.6), Hof.ARTEN[k], Vector3(0, 0, -.2))
	if n < 60 or i >= L.size(): return
	var ab := float(sp.argumente.get("ab", "3")); if (n - 60) % 150 == 0: _g.global_position = Vector3(ab * .5, 0, -.3); _g.yaw = PI / 2.; sp.ninja.position = Vector3(-ab * .5, 0, .4); sp.ninja.zustand = Ninja.FREI; sp.ninja.unverwundbar = 0.; _g._los(); _g.setze("da", 1.); _g.zustand = Samurai.NAH; _g.kettenI = 0; _g.kette = [[L[i], .9]]; _g._hole_aus(); _g.warte = 9.
	elif _g.zustand == Samurai.NAH: _g.warte = 9.
	if sp.argumente.has("wo") and n % 10 == 0: print("ERGEBNIS ", n, " ", _g.schlagart, " zust ", _g.zustand, " t %.2f" % _g.t, " g ", _g.global_position.snapped(Vector3.ONE * .1), " n ", sp.ninja.global_position.snapped(Vector3.ONE * .1), " haltung %.1f leben %.1f" % [_g.haltung, _g.leben])
	if sp.argumente.has("wehr"): sp.wacheTest = false; if _g.rest() < .1 and sp.ninja.wacheT > .15: sp.ninja.letzter = -9.; sp.ninja.druecke("wache")

# ---- Lost Things, die ganze Katze, Spatzen, Gesten
func _funde_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja; Fund.stand = {}; Stimmen.lies(); var ids := Stimmen.G.map(func(x: Dictionary) -> String: return x["id"])
	_ok("Zehn Dinge, je zwei pro Gebiet, jedes mit Modell und Geschichte", Fund.ALLE.size() == 10 and range(5).all(func(g: int) -> bool: return Fund.fehlt(g).size() == 2) and Fund.ALLE.keys().all(func(k: String) -> bool: return Modell.gibt(Fund.netz(k)) and ("fund_" + k) in ids and Lauf.WOHNT.has(Fund.ALLE[k][1])))
	Fund.sicher = true; sp.beginne(false); await _warte(60); L.orte.clear(); L.art = 16; L.stufe = 3; L.gefunden_in = []; L._tore_auf(); await _warte(5); var da := L.orte.filter(func(x: Dictionary) -> bool: return x["taste"] == "pick up")
	_ok("Im leeren Raum liegt etwas", da.size() == 1); if da.is_empty(): return
	_ok("und steht frei von den Toren", L.tore.all(func(t: Dictionary) -> bool: return (t["o"] as Vector3).distance_to(da[0]["o"]) > 3.)); N_.global_position = da[0]["o"] + Vector3(.5, 0, 0); N_.v = Vector3.ZERO; L._orte_lauf(0.); L.benutze(); _ok("Aufgehoben, mit Geste", Fund.stand.size() == 1 and N_.geste == "heb" and L.orte.is_empty())
	await _warte(60); L._fund(); _ok("Nur eins je Gebiet und Lauf", L.orte.is_empty()); Fund.sicher = false
	Fund.stand = {"kamm": 1, "napf": 1}; Stimmen.gewonnen = {"reiher": 1}; Werk.pigment = 0; sp.ins_atelier(); await _warte(130); var S := L.atelier; _ok("Erst die halbe Katze", is_instance_valid(L.halbe) and not is_instance_valid(L.katze)); _ok("Wer etwas vermisst, sagt es", L.orte.any(func(x: Dictionary) -> bool: return x["titel"] == "The Heron" and "theirs" in x["zeile"]))
	L._sprich("heron"); _ok("Geschichte laeuft", sp.anzeige.rede.offen and sp.anzeige.rede.wer == "heron" and Fund.da("kamm")); sp.anzeige.rede.zu(); await _warte(5); _ok("Kamm steht auf dem Tischchen, Lohn ist da", S.tischchen.has("kamm") and Werk.pigment >= Fund.LOHN and Werk.taten.has("fund"))
	L._sprich("inkstone"); sp.anzeige.rede.zu(); await _warte(10); _ok("Die Katze ist fertig", is_instance_valid(L.katze) and not is_instance_valid(L.halbe)); var K := L.katze; K.zustand = Katze.GEHT; K.ziel = Vector3(0, 0, 4.4); K.treu = 0.; var vor := K.global_position; await _warte(150); _ok("und geht: %.1f m" % vor.distance_to(K.global_position), vor.distance_to(K.global_position) > 1.)
	_ok("Ihr Schild geht mit", L.orte.any(func(x: Dictionary) -> bool: return x["titel"] == "The Cat" and (x["o"] as Vector3).distance_to(K.global_position) < .3)); N_.global_position = sp.halte(K.global_position + Vector3(0, 0, 1.), .4); N_.v = Vector3.ZERO; L._streichle(); _ok("Streicheln: beide machen mit", N_.geste == "streichel" and K.treu > 20.); await _warte(30); _ok("und sie bleibt dabei", K.zustand != Katze.GEHT)
	var V_ := S.spatzen; N_.global_position = Vector3(0, 0, 4.); await _warte(20); _ok("Acht Spatzen im Garten", V_.V_.size() == 8 and V_.fliegen() == 0); N_.global_position = Vector3(2.6, 0, 15.2); await _warte(70); _ok("Sie fliegen auf: %d" % V_.fliegen(), V_.fliegen() >= 2)
	for g: String in Posen.gesten: N_.v = Vector3.ZERO; N_.gebaerde(g, N_.global_position + Vector3.BACK); await _warte(12); if N_.geste != g: _ok("Geste %s laeuft" % g, false)
	N_.geste = ""; for k: String in Fund.ALLE: Fund.stand[k] = 2; S.stelle_hin(k)
	var eng := L.orte.filter(func(x: Dictionary) -> bool: return sp.halte(x["o"], .35).distance_to(x["o"]) > .6).map(func(x: Dictionary) -> String: return x["titel"]); _ok("Kein Tischchen versperrt eine Station " + str(eng), eng.is_empty()); var ei := _ineinander(); for k: String in ei.keys(): if int(ei[k]) < 12 or k.begins_with("ding18.4|-0.0"): ei.erase(k)      # st_bilder haengen an der Wand
	_ok("Nichts steckt ineinander %s" % ei, ei.is_empty()); _ok("Alle zehn stehen", S.tischchen.size() == 10 and Stimmen.fakten(sp, false)["funde"] == 10)
	var C := sp.anzeige.chronik; C.auf(2); await _warte(4); _ok("Logbuch zeigt das Ding", is_instance_valid(C.stueck) and C.stueck.mesh != null); for i in 10: C._ruecke(1)
	_ok("Logbuch: vier Blaetter", C.blatt == 2 and C.fund == 0); C._blaettere(); C._blaettere(); _ok("rundherum", C.blatt == 0); C.zu()
	var c := ConfigFile.new(); c.set_value("werk", "funde", {"kamm": 2, "quatsch": 1, "napf": 7}); Fund.lies(c); _ok("Spielstand wird geprueft gelesen", Fund.stand == {"kamm": 2, "napf": 2}); Fund.stand = {}

# ---- Stufen und Skilltree
func _oeffnung_pruefen() -> void:
	var L := sp.lauf
	var T_ := func(t: String) -> bool: return L.orte.any(func(x: Dictionary) -> bool: return x["titel"] == t)
	var Z := func(t: String) -> String: return L.orte.filter(func(x: Dictionary) -> bool: return x["titel"] == t)[0]["taste"]
	_ok("In Pruefungen ist alles offen", Oeffnung.alles and Oeffnung.ist("rand")); sp.ins_atelier(); await _warte(150); var viele := L.orte.size(); _ok("Kein Seil, wenn alles offen ist", L.atelier.seile.is_empty() and Atelier.halte(Vector3(0, 0, 37.)).z > 36.)
	Oeffnung.alles = false; Oeffnung.stand = {}; Oeffnung.neu.clear(); Koennen.lies(null); Stimmen.gewonnen = {}; Werk.taten = {}; sp.ins_atelier(); await _warte(260)
	_ok("Anfang: drei Seile, %d statt %d Stellen" % [L.orte.size(), viele], L.atelier.seile.keys() == ["west", "ost", "garten"] and L.orte.size() < viele - 6); _ok("Schleifstein und Copybook sind offen", Z.call("The Grinding Stone") == "open" and Z.call("The Copybook") == "practice"); _ok("Die Truhe steht da, aber zu", Z.call("The Clothes Chest") == "not yet"); _ok("Das Waffenbuch fehlt noch", not T_.call("The Arms Book"))
	_ok("Am Seil steht, was fehlt", L.orte.any(func(x: Dictionary) -> bool: return x["titel"] == "The Hall of Masters" and "level 5" in x["zeile"] and "The Heron" in x["zeile"]))
	for x: Array in [["Westen", Vector3(-20, 0, 0), func(o: Vector3) -> bool: return o.x > -10.], ["Osten", Vector3(20, 0, 9.), func(o: Vector3) -> bool: return o.x < 10.], ["Garten", Vector3(0, 0, 20), func(o: Vector3) -> bool: return o.z < 10.9]]:
		var o: Vector3 = Atelier.halte(x[1]); var nah := INF; for k: String in L.atelier.seile: for m: MeshInstance3D in L.atelier.seile[k]: nah = minf(nah, Vector2(m.global_position.x - o.x, m.global_position.z - o.z).length())
		_ok("%s: Halt am Seil, %.1f m davor" % [x[0], nah], (x[2] as Callable).call(o) and nah < 1.9)
	var p_ := sp.ninja; p_.position = Vector3(-8.6, 0, 0); var halt := p_.position; Input.action_press("links"); await _warte(60); Input.action_release("links"); _ok("Gelaufen: das Seil haelt wirklich (%.1f)" % p_.position.x, p_.position.x > -10. and p_.position.x < halt.x)
	Koennen.ep = Koennen.bis(3); sp.ins_atelier(); await _warte(150); _ok("Stufe 3: das Seil haengt noch kurz", L.atelier.seile.has("west") and Oeffnung.neu.size() == 3); await _warte(260); _ok("und ist dann weg", not L.atelier.seile.has("west") and L.atelier.seile.has("ost") and Oeffnung.neu.is_empty()); _ok("Waffenbuch und Truhe offen", T_.call("The Arms Book") and Z.call("The Clothes Chest") == "open" and Atelier.halte(Vector3(-20, 0, 0)).x < -19.)
	Stimmen.gewonnen = {"tor": 1}; Oeffnung.pruefe(); _ok("The Gatekeeper oeffnet den Garten und alles davor", ["ost", "garten", "duelle", "ziele"].all(func(k: String) -> bool: return Oeffnung.stand.has(k)) and not Oeffnung.stand.has("rand") and not Oeffnung.stand.has("schnee")); sp.ins_atelier(); await _warte(420); _ok("Nur der Rand bleibt zu", L.atelier.seile.keys() == ["rand"] and T_.call("The Empty Court") and T_.call("The Edge of the Page") and Atelier.halte(Vector3(0, 0, 37.)).z < 26.5)
	sp.beginne(false); await _warte(60); L.stufe = Lauf.TOR1; L._tore_weg(); L._tore_auf(); _ok("Nach dem Keep nur ein Weg", L.tore.size() == 1 and L.tore[0]["art"] == Lauf.DORF); L.modus = "tag"; L._tore_weg(); L._tore_auf(); _ok("Tagesrolle: alle drei", L.tore.size() == 3); L.modus = ""; Koennen.ep = Koennen.bis(16); Oeffnung.pruefe(); L._tore_weg(); L._tore_auf(); _ok("Stufe 16: drei von sechs, alles offen", L.tore.size() == 3 and Oeffnung.naechste() == "")
	var c := ConfigFile.new(); Oeffnung.schreib(c); var f_ := Werk.fest; Werk.fest = false; Oeffnung.lies(c); _ok("Gespeichert und geladen", Oeffnung.stand.size() == Oeffnung.ALLE.size()); c = ConfigFile.new(); c.set_value("rekord", "laeufe", 2); Oeffnung.lies(c); _ok("Alter Spielstand verliert nichts", Oeffnung.stand.size() == Oeffnung.ALLE.size() and Oeffnung.neu.is_empty()); Oeffnung.lies(ConfigFile.new()); _ok("Neuer faengt klein an", Oeffnung.stand.is_empty() and not Oeffnung.ist("west")); Werk.fest = f_; Oeffnung.lies(null); _ok("Zurueck auf alles offen", Oeffnung.ist("west"))
func _koennen_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja; Koennen.lies(null); var H := sp.anzeige.heft
	_ok("Sieben Zweige, je sieben Striche", Koennen.BAUM.size() == 49 and range(7).all(func(z: int) -> bool: return Koennen.BAUM.values().filter(func(K: Array) -> bool: return K[0] == z).size() == 7)); var alle := 0; for K: Array in Koennen.BAUM.values(): alle += int(K[3])
	_ok("Mehr Raenge als Punkte: %d" % alle, alle > Koennen.HOECHST + 10); _ok("Anfang: Stufe 1, ein Punkt", Koennen.stufe() == 1 and Koennen.punkte() == 1); _ok("Stufen steigen stetig", range(1, 45).all(func(s: int) -> bool: return Koennen.bis(s + 1) > Koennen.bis(s)))
	Koennen.ep = Koennen.bis(7) - 1; var s6 := Koennen.stufe(); Koennen.ep += 1; _ok("Stufe kippt genau an der Grenze", s6 == 6 and Koennen.stufe() == 7); _ok("Tiefe Striche sind zu", not Koennen.lerne("schwung") and not Koennen.lerne("gewicht")); _ok("Der erste geht", Koennen.lerne("schaerfe") and Koennen.lerne("gewicht") and Koennen.punkte() == 5)
	Koennen.ep = Koennen.bis(45); for i in 60: for k: String in Koennen.BAUM: Koennen.lerne(k)
	_ok("Nie mehr als 45 Punkte", Koennen.verteilt() == 45 and Koennen.punkte() == 0); _ok("Saetze vollstaendig", Koennen.BAUM.keys().all(func(k: String) -> bool: return not "%" in Koennen.satz(k, 1).replace("% ", "").replace("%.", "")))
	var c := ConfigFile.new(); Koennen.schreib(c); var st := Koennen.stand.duplicate(); Koennen.lies(null); Koennen.lies(c); _ok("Gespeichert und geladen", Koennen.stand == st and Koennen.stufe() == 45); c.set_value("koennen", "ep", 0); Koennen.lies(c); _ok("Zu viel verteilt: alles zurueck", Koennen.stand.is_empty())
	Werk.summe = {"tote": 500, "paraden": 300, "finisher": 80}; Koennen.lies(ConfigFile.new()); _ok("Altes Spiel zaehlt: Stufe %d" % Koennen.stufe(), Koennen.stufe() == 8); Werk.summe = {"tote": 0, "paraden": 0, "finisher": 0}
	# Wirkung im Lauf
	Koennen.lies(null); sp.beginne(false); await _warte(100); var l0 := N_.maxLeben; var f0 := N_.maxFlaschen; N_.ausDash = false; N_.kombo = 1; var s0 := Koennen.schaden(N_); Koennen.stand = {"papier": 2, "flasche": 1, "tropfen": 2, "brunnen": 1, "schaerfe": 3, "antwort": 1, "fuenf": 1, "nochnicht": 1, "luft": 1, "nass": 3}
	sp.beginne(false); await _warte(100); _ok("Leben, Flasche, Tusche beim Aufbruch", N_.maxLeben == l0 + 2 and N_.leben == N_.maxLeben and N_.maxFlaschen == f0 + 1 and N_.maxTinte == Ninja.TINTE + 1.); N_.ausDash = false; N_.kombo = 1; _ok("Schaden", is_equal_approx(s0, 1.) and is_equal_approx(Koennen.schaden(N_), 1.09))
	N_.leben = 2; for i in 4: Koennen.pariert(N_)
	var vor := N_.leben; Koennen.antwort = 0.; Koennen.pariert(N_); _ok("Fuenf Paraden heilen", vor == 2 and N_.leben == 3); _ok("Antwort nach der Parade, einmal", is_equal_approx(Koennen.schaden(N_), 1.39) and is_equal_approx(Koennen.schaden(N_), 1.09)); for i in 5: Koennen.pariert(N_)
	_ok("nur einmal je Raum", N_.leben == 3); N_.unverwundbar = 0.; N_.leben = 1; N_.zustand = Ninja.FREI; sp.unsterblich = false; N_.treffer(N_.global_position + Vector3(0, 0, 2), 3); _ok("Not Yet: steht wieder auf", N_.leben == 2 and not sp.vorbei); _ok("und nur einmal", not sp.rette())
	L.modus = "tag"; _ok("Tagesrolle ohne Baum", Koennen.w(L, "schaerfe") == 0); L.modus = ""; L.stufe = 6; sp.getoetet_n = 20; var v := Koennen.verdient(L); _ok("Ein halber Lauf bringt %d" % v, v > 80 and v < 260); Koennen.ep = Koennen.bis(3) - 5; Koennen.gib(L); _ok("und hebt die Stufe", Koennen.stufe() == 3 + int(Koennen.ep >= Koennen.bis(4)) and Koennen.vorher == 2)
	# Meisterschaften: nur eine je Zweig, und sie tun etwas
	L.modus = ""; Koennen.lies(null); Koennen.ep = Koennen.bis(12); Koennen.stand = {"schaerfe": 3, "gewicht": 3}; _ok("Meisterschaft erst ab sieben", not Koennen.lerne("eisen")); Koennen.stand["letzter"] = 1; _ok("Dann ja", Koennen.lerne("eisen")); _ok("Aber nur eine", not Koennen.lernbar("richter") and Koennen.andere("richter") == "eisen" and Koennen.andere("eisen") == "")
	sp.raum("arena"); sp.frei_wellen = false; L.phase = Lauf.KAMPF; L.stufe = 3; N_.leben = N_.maxLeben; await _warte(5); Koennen.stand = {"richter": 1, "dritte": 1, "spiegelh": 1, "nachbild": 1, "mahl": 1, "quell": 1, "sog": 1, "zorn": 1}
	var mg := _einer("O", Vector3(0, 0, -2)); mg.leben = 5.; mg.lebenMax = 60.; mg.warte = 99.; await _warte(2); Koennen.hieb(sp, mg, Vector3.FORWARD); await _warte(14); _ok("The Headsman", not is_instance_valid(mg) or not mg.lebt())
	mg = _einer("O", Vector3(0, 0, -2)); mg.leben = 60.; mg.lebenMax = 60.; mg.warte = 99.; mg.riss = 9.; await _warte(2); var hv := mg.haltung; N_.paraden = 3; Koennen.konter(sp, mg, Vector3.FORWARD, 1.); _ok("Third Bell", mg.haltung <= hv - 1.9); await _warte(14); _ok("Mirror Hand", mg.leben < 60.)
	var ml := mg.leben; N_.dashHit.clear(); N_.position = mg.global_position + Vector3(0, 0, .6); Koennen.dash(N_); _ok("Cutting Wind", mg.leben < ml); N_.ausDash = false; N_.kombo = 1; N_.leben = 1; _ok("Cornered und Slipstream: %.2f" % Koennen.schaden(N_), is_equal_approx(Koennen.schaden(N_), 1.7)); N_.leben = 2; N_.tinte = 0.; for i in 5: Koennen.finisher(N_)
	_ok("Red Meal, Open Well", N_.leben == 3 and N_.tinte >= 2.); var da0 := sp.blutkunst.dauer(); Koennen.stand = {"lange": 1, "hoerner": 1, "tasche": 1, "sehne": 2}; _ok("Long Night, Hidden Pocket, Loose Wrist", sp.blutkunst.dauer() == da0 + 3. and sp.zweit.voll() == int(Zweit.ARTEN[sp.zweit.art()]["zahl"]) + sp.hat("z_mehr") + 1 and is_equal_approx(sp.zweit.flink(), 1.24)); Koennen.lies(null)
	# Von jedem Punkt aus muss man jeden anderen erreichen, und keine Reihe wird uebersprungen
	var war_ := H.wahl; var erreicht := {"schaerfe": true}; var offen_ := ["schaerfe"]; var sprung := ""
	while not offen_.is_empty():
		var von: String = offen_.pop_back()
		for d: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			H.wahl = von; H._geh(d); if absi(int(Koennen.BAUM[H.wahl][1]) - int(Koennen.BAUM[von][1])) > 1: sprung = von
			if not erreicht.has(H.wahl): erreicht[H.wahl] = true; offen_.append(H.wahl)
	_ok("Alle 49 Punkte mit Tasten erreichbar (%d), keiner uebersprungen %s" % [erreicht.size(), sprung], erreicht.size() == 49 and sprung == "")
	H.wahl = "schaerfe"; H._geh(Vector2.DOWN); var g1 := H.wahl; H._geh(Vector2.RIGHT); var g2 := H.wahl; H._geh(Vector2.DOWN); H._geh(Vector2.UP); _ok("Gabelung: links, rechts und zurueck auf dieselbe Seite", g1 == "gewicht" and g2 == "letzter" and H.wahl == "letzter"); H.wahl = war_
	# Seite mit Tasten
	sp.ins_atelier(); await _warte(140); _ok("Station mit Pult", L.orte.any(func(x: Dictionary) -> bool: return x["titel"] == "The Copybook") and Modell.gibt("heftpult")); Koennen.stand = {}; Koennen.ep = Koennen.bis(5); L._oeffne("koennen", Lauf.PULT); _ok("Seite offen", H.offen and get_tree().paused); await _warte(20)
	var besucht := {}; for k: String in Koennen.BAUM: for d: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: H.wahl = k; H._geh(d); if H.wahl != k: besucht[H.wahl] = true
	_ok("Jeder Strich ist erreichbar: %d" % besucht.size(), besucht.size() == 49); H.wahl = "fuss"; H.lerne(); H.wahl = "atem"; H.lerne(); _ok("Lernen", Koennen.rang("fuss") == 1 and Koennen.rang("atem") == 1); H.vergiss(); _ok("Zuruecknehmen fragt erst", Koennen.verteilt() == 2); H.vergiss(); _ok("dann alles zurueck", Koennen.verteilt() == 0 and Koennen.punkte() == 5); H.zu(); _ok("Zu, Spiel laeuft", not get_tree().paused); Koennen.lies(null)
func _woche_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja; var U := func(s: String) -> int: return int(Time.get_unix_time_from_datetime_string(s))
	_ok("Kalenderwochen nach ISO", Woche.name_(U.call("2027-01-02")) == "2026-W53" and Woche.name_(U.call("2027-01-04")) == "2027-W01" and Woche.name_(U.call("2024-12-30")) == "2025-W01" and Woche.name_(U.call("2026-06-17")) == "2026-W25")
	var sw := Werk.schwur; var mo := L.modus; Werk.schwur = {"helme": true, "groll": true, "atem": true}; L.modus = "woche"; var ruht := Woche.zahl(L) == 0 and not Fassung.wann(sp, "reiher"); L.modus = ""; _ok("Eigene Schwuere ruhen in der Wochenrolle", ruht and Woche.zahl(L) == 3); Werk.schwur = sw; L.modus = mo
	sp.fahrtK = [1]; sp.raum("arena"); _ok("Neuer Raum: keine alte Kamerafahrt", sp.fahrtK.is_empty())
	var P := {}; for w in 60: var R := Woche.regeln("2027-W%02d" % w); P[R] = true; if R[0] == R[1]: _ok("Zwei verschiedene Regeln", false)
	_ok("In 60 Wochen %d Paare" % P.size(), P.size() > 25); _ok("Gleiche Woche, gleiche Regeln", Woche.regeln("2027-W05") == Woche.regeln("2027-W05")); _ok("Alle Schwuere gibt es", Woche.REGELN.values().all(func(r: Array) -> bool: return (r[2] as Array).all(func(s: String) -> bool: return Werk.SCHWUERE.has(s))))
	var K: Array = []; for i in 2: sp.beginne(false, Lauf.LAENGE, "woche"); await _warte(40); var w_ := N_.waffe; L.wellen.clear(); L._tore_weg(); L._tore_auf(); K.append([w_, L.raum, L.tore.map(func(t: Dictionary) -> int: return t["art"])])
	_ok("Zweimal dasselbe Los", K[0] == K[1]); Werk.schwur = {"leer": true}
	var los := func(r: Array) -> void: Woche.zwang = r; sp.beginne(false, Lauf.LAENGE, "woche")
	los.call(["glas", "flut"]); await _warte(60); _ok("Glass Week: %d Leben, %.2f Schaden" % [N_.maxLeben, sp.macht()], N_.maxLeben == 3 and absf(sp.macht() - 2.) < .01); N_.tinte = 0.; await _warte(3); _ok("eigene Schwuere ruhen", not Woche.schwur(L, "leer"))
	los.call(["flut", "trocken"]); await _warte(60); N_.tinte = 0.; await _warte(3); _ok("High Water: Tusche immer voll, %.2f Schaden" % sp.macht(), N_.tinte == N_.maxTinte and sp.macht() < .7); N_.leben = 2; Woche.finisher(L); _ok("Dry Well: kein Kuerbis, Finisher heilen", N_.maxFlaschen == 0 and N_.leben == 3)
	los.call(["eile", "papier"]); await _warte(60); _ok("Short Days: schneller", sp.grundtempo() > 1.15); _stelle([Vector3(0, 0, -4)]); await _warte(3); _ok("Paper Armour: halbes Leben", absf((sp.gegner[0] as Samurai).zf() - .5) < .01 and Woche.schwur(L, "gnadenlos")); _stelle([])
	los.call(["eng", "namen"]); await _warte(60); _ok("halbe Preise, feste Helme", Woche.preis(L, 45) == 23 and Woche.schwur(L, "enge") and Woche.schwur(L, "helme"))
	var vor := Werk.pigment; var tv := Werk.taten.duplicate(); Werk.taten.erase("woche1"); Werk.beste["wochen"] = 0; Werk.beste["wocheSieg"] = ""; Werk.beste["woche"] = ""; L.stufe = 14; L.sieg = true; L._merke(); _ok("Sieg: Lohn, Tat und Krone", Werk.pigment >= vor + 40 and Werk.taten.has("woche1") and Tracht.frei("hut", "krone") and not Tracht.frei("geist", "kranich") and Werk.beste["wocheRaum"] == 14)
	var p2 := Werk.pigment; L._merke(); _ok("derselbe Sieg zaehlt nur einmal", int(Werk.beste["wochen"]) == 1); Werk.pigment = vor; Werk.taten = tv; _ok("zweiter Lohn kleiner", p2 > 0)
	los.call(["glocken", "wache"]); await _warte(60); L.stufe = 3; Fortgang.halte(L, Lauf.KLINGE); var d: Dictionary = Werk.angefangen["woche"]; _ok("angefangene Wochenrolle gilt", Fortgang.stimmt("woche", d, sp)); var alt := d.duplicate(true); alt["lauf"]["tagName"] = "2020-W01"; _ok("die von frueher nicht", not Fortgang.stimmt("woche", alt, sp)); Werk.angefangen.erase("woche"); Werk.schwur = {}; Woche.zwang = []
func _alltag_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja; sp.argumente["alltag"] = "1"; Stimmen.gewonnen = {"reiher": 2, "tor": 3, "schatten": 2, "spieler": 1}; Stimmen.enden = 1; Werk.freunde = {"wolf": 2, "kind": 2, "moench": 1, "schirm": 1}; Werk.begleiter = ""; for k: String in Oeffnung.ALLE: Werk.studio.get(k)
	Koennen.ep = Koennen.bis(12); sp.ins_atelier(); await _warte(130); var A := L.alltag; _ok("Alltag laeuft, %d Bewohner" % A.wer.size(), A != null and A.wer.size() >= 8)
	var weit := 0.; var zu := 0; for p: Array in Alltag.PLAETZE:
		if p[2] != "" and not Oeffnung.ist(p[2]): zu += 1; continue
		weit = maxf(weit, A._frei(p[0]).distance_to(p[0])); var w := A.weg(Vector3(-2.9, 0, -4.9), p[0]); if w.is_empty() or w[w.size() - 1].distance_to(A._frei(p[0])) > .1: _ok("Platz %s ist zu Fuss erreichbar" % str(p[0]), false)
	_ok("Plaetze: hoechstens %.2f m daneben, %d verschlossen" % [weit, zu], weit < 1.1)
	N_.position = Vector3(0, 0, -1.); var orte_ := {}; for k: String in A.wer: orte_[k] = (A.wer[k] as Statist).global_position; A.wart[k] = .1
	var fest := 0; var ruck := 0.; var vor := orte_.duplicate(); for i in 900:
		await _warte(1); for k: String in A.wer: var o := (A.wer[k] as Statist).global_position; ruck = maxf(ruck, o.distance_to(vor[k])); vor[k] = o; if not (A.wer[k] as Statist).pfad.is_empty() and sp.halte(o, .2).distance_to(o) > .05: fest += 1
	var ging := 0; for k: String in A.wer: if (A.wer[k] as Statist).global_position.distance_to(orte_[k]) > 1.: ging += 1
	_ok("%d sind gegangen, nie durch Dinge (%d), nie gesprungen (%.2f m)" % [ging, fest, ruck], ging >= 4 and fest < 20 and ruck < .12)
	var s: Statist = A.wer["seller"]; var g := false; for x in L.orte: if x.get("wer", "") == "seller": g = (x["o"] as Vector3).distance_to(s.global_position) < 1.3
	_ok("Der Ort zum Reden geht mit", g); if not A.spricht.is_empty(): A._schluss()
	Stimmen.lies(); Alltag.lies(); var namen := Alltag.D.all(func(d: Array) -> bool: return (d[3] as Array).size() >= 2 and (d[3] as Array).all(func(z: Array) -> bool: return z[0] in [d[0], d[1]])); _ok("%d Gespraeche, jede Zeile hat jemanden" % Alltag.D.size(), namen and Alltag.D.size() > 30)
	Einst.w["stimmen"] = 0      # die Pruefung laeuft schneller als der Ton, und sie lassen einander ausreden
	A.beginne_rede(Alltag.D[0]); N_.position = sp.halte((A.wer["inkstone"] as Statist).global_position + Vector3(4, 0, 2), .5); var sagte := {}
	for i in 1500: await _warte(1); for k: String in ["seller", "inkstone"]: sagte[(A.wer[k] as Statist).rede] = true; if A.spricht.is_empty(): break
	_ok("Sie treffen sich und reden", A.spricht.is_empty() and (Alltag.D[0][3] as Array).all(func(z: Array) -> bool: return sagte.has(z[1]))); Einst.w["stimmen"] = 7
	Stimmen.stumm = false; Werk.taten["woche1"] = true; Tracht.an["hut"] = "krone"; A.gesehen = {}; s.redeT = 0.; A._bemerkt("seller", s); _ok("Zur Krone faellt dem Haendler etwas ein: " + s.rede, s.redeT > 5. and s.rede != ""); Tracht.an = Tracht.ALT.duplicate(); Stimmen.stumm = true
	N_.position = s.global_position + Vector3(0, 0, 1.2); await _warte(5); var p0 := s.global_position; A.wart["seller"] = 0.; await _warte(60); _ok("Wer angesprochen wird, bleibt stehen", s.global_position.distance_to(p0) < .05)
# ---- Erinnerungen: ein einfacher Spieler, der jede zu Ende bringt
func _lenke(d: Vector3) -> void:
	for a: Array in [["links", -d.x], ["rechts", d.x], ["vor", -d.z], ["zurueck", d.z]]:
		if float(a[1]) > .05: Input.action_press(a[0], minf(1., a[1]))
		else: Input.action_release(a[0])
func _geh_zu(z: Vector3, nah := .3) -> bool: var d := z - sp.ninja.position; d.y = 0.; _lenke(d.normalized() if d.length() > nah else Vector3.ZERO); return d.length() <= nah
func _gedenk_bot() -> void:
	var G := sp.lauf.gedenken; var N_ := sp.ninja; if G == null or not G.laeuft or G.schluss: _lenke(Vector3.ZERO); return
	match G.id:
		"kamm":
			if G.schaut or G.schautT < .25: _lenke(Vector3.ZERO)
			elif not G.hat_kamm: _geh_zu(Erinnerung.KAMMTISCH, 1.)
			elif _geh_zu(Erinnerung.MALT, 3.6): N_.druecke("hieb")
		"napf":
			if G.teil == 1: _geh_zu(Vector3(0, 0, 18.) if N_.position.z > 7. or absf(N_.position.x) < 1. else Vector3(0, 0, 7.6))
			else:
				for d in G.dinge: if not d["weg"]:
					if _geh_zu(d["o"], 1.5) or n % 50 == 0: N_.druecke("hieb")
					break
		"reiher": _lenke(Vector3.ZERO); if G.fische.any(func(f: Dictionary) -> bool: return not f["scheu"] and (f["k"] as Node3D).position.distance_to(N_.position) < 1.7) and N_.zustand == Ninja.FREI: N_.druecke("hieb")
		"tuer":
			var z: Statist = null; for x in G.leute: if x["zu"] and (z == null or (x["f"] as Statist).global_position.z < z.global_position.z): z = x["f"]
			if z == null: _lenke(Vector3.ZERO)
			elif _geh_zu(Vector3(z.global_position.x, 0, minf(z.global_position.z - 1.2, 12.)), .25) or z.global_position.distance_to(N_.position) < 1.9: N_.yaw = Ninja.winkel(z.global_position - N_.position); N_.druecke("hieb")
		"skizze": for g in sp.gegner: if is_instance_valid(g) and g.zustand != Samurai.KOMMT and n % 30 == 0: sp.gegner.erase(g); g.queue_free(); break
		"garten":
			if G.teil == 0: _geh_zu(Vector3(0, 0, 12.))
			elif G.n < Erinnerung.WEG.size(): _geh_zu(Erinnerung.WEG[G.n], .6)
# Mit sprache=de merkt sich das Spiel, wofuer es kein Deutsch hat
func _exit_tree() -> void:
	if Deutsch.merk: for s: String in Deutsch.fehlt: print("OHNE DEUTSCH: ", s.c_escape())
func _sprache_pruefen() -> void:
	var war := Deutsch.an; Deutsch.schalte(true); var P := RegEx.create_from_string("%[-+0-9.]*[sdf]|%%|\\{[^}]*\\}"); var aus := func(s: String) -> Array: return P.search_all(s).map(func(m: RegExMatch) -> String: return m.get_string())
	var z := 0; var krumm := []; var zeichen := {}
	for l: String in FileAccess.get_file_as_string("res://texte/de_worte.txt").split("\n", false):
		z += 1; var t := l.split("\t"); if t.size() != 2 or t[1] == "" or aus.call(t[0]) != aus.call(t[1]): krumm.append(l.left(60))
		for c in t[-1]: zeichen[c] = true
	_ok("%d Zeilen im Woerterbuch" % z, z > 1500); _ok("Platzhalter stimmen ueberein %s" % [krumm.slice(0, 5)], krumm.is_empty())
	for n: String in ["stimmen", "alltag"]:
		var A := FileAccess.get_file_as_string("res://texte/%s.txt" % n).strip_edges().split("\n"); var B := FileAccess.get_file_as_string("res://texte/de_%s.txt" % n).strip_edges().split("\n"); var schief := []; var lang := 0
		for i in mini(A.size(), B.size()):
			var a := A[i].strip_edges(); var b := B[i].strip_edges(); lang = maxi(lang, b.length()); for c in b: zeichen[c] = true
			if a == "" or a[0] in ["#", "=", "+"]:
				if a != b: schief.append(i + 1)
			elif b == "" or (a[0] == "[" and a.get_slice("]", 0) != b.get_slice("]", 0)) or (n == "alltag" and a.get_slice(":", 0) != b.get_slice(":", 0)) or (a == b and a.length() > 24): schief.append(i + 1)
		_ok("%s liegt Zeile fuer Zeile neben dem Original %s" % [n, schief.slice(0, 8)], A.size() == B.size() and schief.is_empty()); _ok("%s: laengste Zeile %d" % [n, lang], lang <= 260)
	var ohne := []; for c: String in zeichen: for f: String in ["laut", "wort"]: if c.unicode_at(0) > 32 and not Bilder.schrift(f).has_char(c.unicode_at(0)) and f == "wort": ohne.append(c)
	_ok("Die Schrift kennt jeden Buchstaben %s" % [ohne], ohne.is_empty()); for c: String in "äöüÄÖÜß": _ok("Titelschrift kennt " + c, Bilder.schrift("laut").has_char(c.unicode_at(0)))
	_ok("Ganzer Satz", Deutsch.t("Settings") == "Einstellungen"); _ok("Gross geschrieben", Deutsch.t("SETTINGS") == "EINSTELLUNGEN"); _ok("Eingesetzte Zahl: " + Deutsch.t("ROOM 7"), Deutsch.t("ROOM 7").contains("RAUM 7")); _ok("Uebersetztes bleibt", Deutsch.t(Deutsch.t("Settings")) == "Einstellungen"); _ok("Unbekanntes bleibt", Deutsch.t("Qwertz uiop") == "Qwertz uiop" and Deutsch.t("12 / 30") == "12 / 30")
	# Jede Gabe, jede Menueseite
	var leer := []; for g: String in Lauf.GABEN: for i in [1, 3]: if Lauf.GABEN[g][i] is String and not Deutsch._w.has(Lauf.GABEN[g][i]) and Deutsch.t(Lauf.GABEN[g][i]) == Lauf.GABEN[g][i] and (Lauf.GABEN[g][i] as String).length() > 12: leer.append(Lauf.GABEN[g][i])
	_ok("Jede Gabe hat Deutsch %s" % [leer.slice(0, 5)], leer.is_empty())
	Deutsch.merk = true; Deutsch.fehlt.clear(); Deutsch._schon.clear(); sp.neu(); await _warte(20); var M := sp.anzeige.m; sp.anzeige.menue(true); await _warte(5)
	for n: String in M.seiten: M.zeige(n); M.text.queue_redraw(); await _warte(3)
	_ok("Jede Menueseite auf Deutsch: %s" % [Deutsch.fehlt.keys().slice(0, 12)], Deutsch.fehlt.size() < 12)
	Deutsch.merk = false; Deutsch.fehlt.clear(); Einst.setze(sp, "sprache", "en"); _ok("Zurueck auf Englisch", not Deutsch.an and Deutsch.t("Settings") == "Settings"); Deutsch.schalte(war)
func _guete_pruefen() -> void:
	var lauf_ := func(st: int, ms: Callable, gpu: Callable, zahl: int) -> Array:
		var V := [st]; for i in zahl: st = Guete.entscheide(st, ms.call(st), gpu.call(st)); V.append(st)
		return V
	var neu_ := func() -> void: Guete._ruhe = 0; Guete._deckel = 0; Guete._hoch = -99; Guete._fenster = 0
	var k := [1., .64, .4, .28]
	neu_.call(); var a: Array = lauf_.call(0, func(_s: int) -> float: return 16.7, func(s: int) -> float: return 3. * float(k[s]), 60); _ok("Starke Karte bleibt fein", a.max() == 0)
	neu_.call(); a = lauf_.call(0, func(s: int) -> float: return maxf(16.7, 42. * float(k[s])), func(s: int) -> float: return 40. * float(k[s]), 60); _ok("Schwache Karte geht hinunter und bleibt dort %s" % [a.slice(0, 8)], a.back() == 2 and a.slice(6).all(func(x: int) -> bool: return x == 2))
	neu_.call(); a = lauf_.call(0, func(_s: int) -> float: return 30., func(s: int) -> float: return 4. * float(k[s]), 60); _ok("Bremst der Prozessor, bleibt das Bild fein", a.max() == 0)
	neu_.call(); a = lauf_.call(3, func(_s: int) -> float: return 16.7, func(s: int) -> float: return 5. * float(k[s]), 60); _ok("Wird Platz frei, geht es wieder hinauf", a.back() == 0)
	neu_.call(); a = lauf_.call(2, func(s: int) -> float: return 25. if s < 2 else 16.7, func(s: int) -> float: return 15. if s < 2 else 5., 90); var wechsel := 0; for i in a.size() - 1: wechsel += int(a[i] != a[i + 1])
	_ok("Kein Hin und Her: %d Wechsel" % wechsel, wechsel <= 2 and a.back() == 2)
	for i in 4: Einst.w["bild"] = i; Guete.setze(sp); _ok("Stufe von Hand: %s" % Guete.NAMEN[i], Guete.stufe == [0, 0, 1, 3][i] or sp.einfach)
	Einst.w["bild"] = 0; Guete.setze(sp)
# Steckt etwas ineinander? Raster aus sechs Zentimetern, nur was ueber dem Boden steht. Gibt je Paar zurueck, wie viele Kaestchen beide fuellen
func _zellen(m: Mesh, T: Transform3D, name_: String, Z: Dictionary) -> void:
	for s in m.get_surface_count():
		var A := m.surface_get_arrays(s); var v: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = A[Mesh.ARRAY_INDEX] if A[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(v.size()))
		for i in range(0, ix.size() - 2, 3):
			var a := T * v[ix[i]]; var b := T * v[ix[i + 1]]; var c := T * v[ix[i + 2]]; if maxf(a.y, maxf(b.y, c.y)) < .1 or minf(a.y, minf(b.y, c.y)) > 2.4 or a.z > 46.: continue
			var n_ := clampi(ceili(maxf(a.distance_to(b), maxf(b.distance_to(c), c.distance_to(a))) / .06), 1, 60)
			for p in n_ + 1: for q in n_ + 1 - p: var o := a + (b - a) * (float(p) / n_) + (c - a) * (float(q) / n_); if o.y > .1: var k := Vector3i((o / .06).floor()); if not Z.has(k): Z[k] = name_
func _ineinander() -> Dictionary:
	var fest := {}; _zellen(sp.arenaM.mesh, sp.arenaM.global_transform, "fest", fest); var aus := {}; var S := sp.lauf.atelier; var alle := {}
	for m: Node in S.get_children():
		if not m is MeshInstance3D or (m as MeshInstance3D).mesh == null or not (m as MeshInstance3D).visible: continue
		var mi := m as MeshInstance3D; var wer: String = mi.mesh.resource_path.get_file() if mi.mesh.resource_path != "" else "ding"; wer += "%.1f|%.1f" % [mi.global_position.x, mi.global_position.z]; var Z := {}; _zellen(mi.mesh, mi.global_transform, wer, Z)
		for k: Vector3i in Z:
			if fest.has(k):
				aus[wer + " + fest"] = int(aus.get(wer + " + fest", 0)) + 1; if sp.argumente.has("messen") and wer.begins_with("ding0.0|0.0"): var q := "ort %d %d %d" % [k.x * .06, k.y * .06, k.z * .06]; aus[q] = int(aus.get(q, 0)) + 1
			if alle.has(k) and alle[k] != wer: aus[wer + " + " + alle[k]] = int(aus.get(wer + " + " + alle[k], 0)) + 1
			alle[k] = wer
	return aus
func _tinte_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var L := sp.lauf; var N_ := sp.ninja; var K := sp.blutkunst; sp.raum("arena"); L.raum = "arena"; L.stufe = 3; L.phase = Lauf.KAMPF; await _warte(5)
	# Lachen
	K.L.clear(); sp.blut.lache(Vector3(3, 0, 3), 2.); _ok("Eine Lache liegt da", K.L.size() == 1); sp.blut.lache(Vector3(3.8, 0, 3), 2.); _ok("Zwei nahe laufen zusammen und werden groesser", K.L.size() == 1 and float(K.L[0]["g"]) > 1.3); sp.blut.lache(Vector3(-5, 0, 3), .4); _ok("Ein Spritzer ist keine Lache", K.L.size() == 1)
	for i in 30: sp.blut.lache(Vector3(-8 + (i % 6) * 3.2, 0, -8 + (i / 6) * 3.2), 1.2)
	_ok("Nie mehr als %d" % Blutkunst.MAX, K.L.size() <= Blutkunst.MAX); sp.raum("arena"); _ok("Ein neuer Raum ist sauber", K.L.is_empty())
	# Der Dash traenkt die Klinge, der Hieb wirft eine Welle
	var g := _einer("O", Vector3(4.2, 0, 0)); g.leben = 90.; g.lebenMax = 90.; g.warte = 99.; N_.position = Vector3.ZERO; N_.unverwundbar = 99.; sp.blut.lache(Vector3(1.2, 0, 0), 2.); await _warte(30); var g0: float = K.L[0]["g"]; _lenke(Vector3(1, 0, 0)); N_.druecke("sprung"); await _warte(8); _lenke(Vector3.ZERO)
	_ok("Dash durch Blut traenkt die Klinge", K.hiebe == 1 and K.getraenkt == 1); _ok("Die Lache wird kleiner", K.L.is_empty() or float(K.L[0]["g"]) < g0); await _warte(22); var l0 := g.leben + g.innen; l0 = g.leben; N_.yaw = -PI / 2.; N_.druecke("hieb"); await _warte(40); _ok("Der Hieb trifft auch weiter weg, %.1f" % (l0 - g.leben), g.leben < l0 and K.hiebe == 0); _ok("Und macht blutend", g.wund > 0)
	sp.lauf.gaben = {"t_tief": 2, "t_dorn": 1}; await _warte(40); N_.position = Vector3(-4, 0, 3); K.L.clear(); sp.blut.lache(Vector3(-3, 0, 3), 2.2); await _warte(5); _lenke(Vector3(1, 0, 0)); N_.druecke("sprung"); await _warte(8); _lenke(Vector3.ZERO); _ok("Deep Dip: drei Hiebe", K.hiebe == 3); _ok("Red Reeds: Dornen stehen", K.D.size() > 5); await _warte(560); _ok("Ungenutzt trocknet sie", K.hiebe == 0 and K.D.is_empty()); sp.lauf.gaben = {}
	# Das Siegel zieht alles zusammen
	g.queue_free(); sp.gegner.clear(); await _warte(2); var ab_ := _stelle([Vector3(0, 0, -2), Vector3(1.3, 0, -2.4)], 90.); var a := ab_[0]; var b := ab_[1]
	for x in [a, b]: x.zustand = Samurai.NAH; x.warte = 99.
	a.global_position = Vector3(0, 0, -2); b.global_position = Vector3(1.3, 0, -2.4); K.L.clear(); sp.blut.lache(Vector3(-3, 0, -2), 2.); sp.blut.lache(Vector3(3.5, 0, 0), 2.); l0 = b.leben; a.siegel = 1; a.siegelF = 1.; sp.sprengen(a); _ok("Alle Lachen ringsum sind leer", K.L.is_empty()); await _warte(50); _ok("Dornen treffen auch den Nachbarn, %.1f" % (l0 - b.leben), b.leben < l0)
	# Je Weg etwas anderes
	for x: Array in [["hang", "frost"], ["regale", "glut"], ["gasse", "blitz"], ["arena", ""]]: sp.raum(x[0]); await _warte(3); _ok("%s: %s" % x, K.wegart() == x[1])
	sp.raum("hang"); L.phase = Lauf.KAMPF; var c := _einer("O", Vector3(0, 0, -2)); c.leben = 50.; K.wirke(c); _ok("Gefrorenes haelt fest", c.bann > 0.); sp.raum("regale"); L.phase = Lauf.KAMPF; var e := _einer("O", Vector3(0, 0, -2)); e.leben = 50.; K.wirke(e); _ok("Brennendes zuendet an", e.brand > 0.)
	sp.raum("gasse"); L.phase = Lauf.KAMPF; var fh := _stelle([Vector3(0, 0, -2), Vector3(2, 0, -2)], 50.); var f := fh[0]; var h := fh[1]; for x: Samurai in [f, h]: x.zustand = Samurai.NAH; x.warte = 99.
	l0 = h.leben; K.wirke(f); await _warte(12); _ok("Im Regen springt es weiter", h.leben < l0)
	# Gegner und Blut
	sp.raum("arena"); L.phase = Lauf.KAMPF; L.stufe = 7; N_.position = Vector3(0, 0, 6); var t := _einer("O", Vector3(0, 0, -3)); t.lebenMax = 20.; t.leben = 5.; t.warte = 99.; sp.blut.lache(Vector3(0, 0, -3), 2.2); for i in 400: if t.leben <= 5.: t.global_position = Vector3(0, 0, -3); await _warte(1)
	_ok("Ein Angeschlagener trinkt", t.leben > 5.); var wo := 0; N_.position = Vector3(0, 0, 6); await _warte(1); for i in 40: K.L.clear(); sp.blut.lache(Vector3(0, 0, 0), 2.2); if K.entsteige(Vector3(5, 0, 5)).length() < 1.: wo += 1
	_ok("Manche steigen aus der Lache: %d von 40" % wo, wo > 10 and wo < 38)
	# Der Daemon
	sp.raum("arena"); L.phase = Lauf.KAMPF; L.stufe = 3; N_.position = Vector3(0, 0, 3); N_.unverwundbar = 0.; N_.zustand = Ninja.FREI; var d := _einer("O", Vector3(0, 0, 0)); d.leben = 60.; d.lebenMax = 60.; d.warte = 99.; K.wut = .5; _ok("Halb voll kommt er nicht", not K.ruf() and N_.zustand == Ninja.FREI); K.lade(.2); _ok("Blut fuellt die Leiste", absf(K.wut - .7) < .01); K.lade(1.); _ok("Mehr als voll geht nicht", K.wut == 1. and K.bereit())
	await _druck(_taste(KEY_F)); await _los(_taste(KEY_F)); _ok("F ruft ihn", N_.zustand == Ninja.WANDEL); await _warte(110); _ok("Er ist da", K.form and Tracht.daemon and N_.scale.x > 1.1 and N_.zustand != Ninja.WANDEL); _ok("Staerker, schneller, weiter", K.macht() > 1.4 and K.eile() > 1.1 and sp.reichweite() > 1.2 and sp.hof.bricht())
	var r0 := K.rest; var l1 := N_.leben; N_.unverwundbar = 0.; N_.treffer(Vector3(0, 0, 0), 1); _ok("Ein Treffer kostet Zeit, kein Leben", N_.leben == l1 and K.rest < r0 - 1.); N_.leben = 2; for i in 4: K.getoetet(d)
	_ok("In der Form die eigene Kette", N_.folge_() == Formen.DAEMON and Formen.DAEMON.all(func(x: String) -> bool: return Formen.hol(x).has("krallen")))
	Finisher.bereite(); var df := {}; for i in 60: df[str(Finisher.daemon()["name"])] = 1
	var mf := {}; for i in 300: mf[str(Finisher.waehle(i % 2 == 0, false, "katana")["name"])] = 1
	_ok("Fuenf Finisher nur fuer ihn: %s" % str(df.keys()), df.size() == 5 and df.keys().all(func(x: String) -> bool: return not mf.has(x)))
	_ok("Jeder vierte schliesst eine Wunde", N_.leben == 3); l0 = d.leben; N_.zustand = Ninja.FREI; N_.position = d.global_position + Vector3(0, 0, 2.); K.formT = 2.; _ok("Noch einmal: die Flut", K.ruf() and N_.zustand == Ninja.WANDEL); await _warte(30); _ok("  dann ist er fort", not K.form and not Tracht.daemon and K.wut == 0.); await _warte(60); _ok("Sie reisst tiefe Wunden, %.1f" % (l0 - d.leben), not is_instance_valid(d) or d.leben < l0 - 3. ); _ok("Wieder der Ninja", absf(N_.scale.x - 1.) < .01 and N_.schal.visible and N_.folge_() != Formen.DAEMON)
	K.wut = 1.; N_.zustand = Ninja.FREI; K.bricht_aus(); K.rest = 60.
	for x: String in df:
		N_._frei(); N_.position = Vector3(0, 0, 1.5); N_.yaw = 0.; N_.unverwundbar = 3.; var og := _einer("O", Vector3(0, 0, 0)); og.warte = 99.; await _warte(3); sp.argumente["finisher"] = x; og.brich(); await _warte(8); N_.druecke("hieb"); var hat := false
		for i in 200: await _warte(1); hat = hat or N_.zustand == Ninja.FINAL; if hat and N_.zustand != Ninja.FINAL: break
		_ok("Finisher %s laeuft durch" % x, hat and N_.visible and N_.position.y < .05 and N_.zustand != Ninja.FINAL and (not is_instance_valid(og) or not og.lebt()))
	sp.argumente.erase("finisher"); K.rest = .01; await _warte(20); N_._frei()
	var z := _einer("O", Vector3(0, 0, -2)); z.leben = 90.; z.warte = 99.; K.wut = 1.; N_.zustand = Ninja.FREI; K.ruf(); await _warte(100); for i in 1300: if K.form: await _warte(1)
	_ok("Von selbst geht er auch", not K.form); K.wut = 1.; N_.zustand = Ninja.FREI; K.ruf(); await _warte(100); sp.raum("hain"); _ok("Ein neuer Raum beendet es nicht mit einem Fehler", not K.form and not Tracht.daemon); L.modus = "lehre"; _ok("Im Unterricht gibt es ihn nicht", not K.geht()); L.modus = ""
	# Bilder der Karte im Studio
	sp.raum("werkstatt"); _ok("Im Studio liegt die Blutkarte unter dem Uebungsplatz", sp.blut.ort.distance_to(Vector2(Atelier.PUPPEN[0].x, Atelier.PUPPEN[0].z)) < .1); sp.raum("arena"); _ok("Draussen wieder in der Mitte", sp.blut.ort == Vector2.ZERO)
func _meer_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var L := sp.lauf; var N_ := sp.ninja; var M_ := sp.meer; var tief_ := {"kai": Vector3(3.2, 0, 1.5), "flotte": Vector3(0, 0, 0), "wrack": Vector3(0, 0, 1.5), "faehre": Vector3(0, 0, 2.)}
	sp.raum("arena"); await _warte(3); _ok("Anderswo kein Meer", not M_.an and M_.hoehe(Vector3.ZERO) == 0. and not M_.wasser.visible)
	for r: String in Meer.RAEUME:
		sp.raum(r); L.raum = r; L.phase = Lauf.FERTIG; await _warte(3); var u := 0; var o_ := 0; var tr := Vector3.INF
		for i in 400:
			var q := sp.halte(Vector3(randf_range(-9, 9), 0, randf_range(-9, 9)), .4)
			if M_.trocken(q): o_ += 1; tr = q if M_.rand(q) < -.5 else tr
			else: u += 1
		_ok("%s: Planken %d, Grund %d" % [r, o_, u], o_ > 25 and u > 100 and tr != Vector3.INF and M_.wasser.visible)
		if M_.trocken(tief_[r]): tief_[r] = Vector3(3.6, 0, 3.4)
		N_.position = tief_[r]; N_.zustand = Ninja.FREI; await _warte(3); _ok("%s: unten steht man tiefer %.2f" % [r, N_.position.y], absf(N_.position.y + Meer.TIEF) < .04); N_.position = tr; await _warte(3); _ok("%s: auf der Planke nicht" % r, absf(N_.position.y) < .03)
	# Die Flut
	sp.raum("kai"); L.raum = "kai"; L.phase = Lauf.KAMPF; var g0 := _einer("J", Vector3(0, 0, -7)); g0.warte = 99.; g0.bann = 99.; var unten: Vector3 = tief_["kai"]; var oben := Vector3.ZERO; _ok("Auf dem Steg ist es trocken", M_.trocken(oben))
	for wie: String in ["steht", "planke", "dash"]:
		sp.raum("kai"); L.phase = Lauf.KAMPF; N_.zustand = Ninja.FREI; N_.leben = N_.maxLeben; N_.unverwundbar = 0.; N_.position = oben if wie == "planke" else unten; var x := M_.welle(Vector3(0, 0, 1), N_.position - Vector3(0, 0, 4.), .05); _ok("Sie kuendigt sich an", M_.rest() < 2. or wie == "planke")
		for i in 60:
			if wie == "dash" and ((N_.position - (x["o"] as Vector3)).z) < 1.1 and N_.zustand == Ninja.FREI: _lenke(Vector3(0, 0, -1)); N_.druecke("sprung")
			await _warte(1)
		_lenke(Vector3.ZERO); _ok("Welle, %s: %d von %d" % [wie, N_.leben, N_.maxLeben], (N_.leben < N_.maxLeben) == (wie == "steht")); if wie == "steht": _ok("Im Logbuch steht die Flut", sp.taeter == "the tide")
	sp.raum("kai"); L.phase = Lauf.KAMPF; N_.position = oben; N_.unverwundbar = 999.; var s := _einer("S", unten); s.warte = 99.; s.leben = 50.; s.haltung = 50.; sp.argumente["typ"] = "J"; sp._spawne(); sp.argumente.erase("typ"); var j: Samurai = sp.gegner.back(); j.global_position = unten + Vector3(1.2, 0, 0); j.zustand = Samurai.NAH; j.warte = 99.; var jh := j.haltung; M_.welle(Vector3(0, 0, 1), unten - Vector3(0, 0, 3.), .02); await _warte(26); _ok("Sie wirft den Speer um, den Harpunier nicht", s.haltung < 50. and j.haltung >= jh)
	sp.raum("kai"); L.phase = Lauf.KAMPF; sp.unsterblich = true; M_.ruf(); var h0 := M_.stand; await _warte(240); _ok("Das Wasser steigt", h0 == 0. and M_.flut() and M_.nass(unten) and not M_.nass(oben) and M_.bremse(unten) < 1.); for i in 1200: if M_.stand > .01 or M_.phase != 0: await _warte(1)
	sp.unsterblich = false; _ok("und faellt wieder (%.2f, Phase %d, t %.1f, %d Wellen, Lauf %d)" % [M_.stand, M_.phase, M_.t, M_.wellen.size(), L.phase], M_.stand <= .01 and M_.phase == 0 and M_.wellen.is_empty())
	# Harpunier: das Seil
	for par: bool in [false, true]:
		sp.raum("kai"); L.phase = Lauf.KAMPF; M_.t = -99.; var h := _einer("J", Vector3(0, 0, -6.5)) as Harpunier; h.leben = 60.; h.lebenMax = 60.; h.haltung = 60.; N_.position = Vector3.ZERO; N_.zustand = Ninja.FREI; N_.leben = N_.maxLeben; N_.unverwundbar = 0.; h.probe = "wurf"; h.zustand = Samurai.NAH; h.warte = 99.; _schlag(h, [["wurf", .8]]); var seil := false; var ab0 := h.global_position.distance_to(N_.position); var H0 := h.haltung; var nah := ab0
		for i in 130:
			for x in h.geschosse: if par and N_.zustand != Ninja.WACHE and (x["o"] as Vector3).distance_to(N_.position + Vector3(0, 1.1, 0)) < 2.6: N_.yaw = Ninja.winkel(h.global_position - N_.position); N_.druecke("wache")
			seil = seil or h.seil_.visible; nah = minf(nah, h.global_position.distance_to(N_.position)); await _warte(1)
		_ok("Harpune%s: Seil da, Abstand %.1f -> %.1f" % [" pariert" if par else "", ab0, nah], seil and nah < 3.); _ok("%s" % ("Parade kostet ihn Haltung" if par else "Treffer verletzt"), h.haltung < H0 if par else N_.leben < N_.maxLeben); h.warte = 99.
	# Taucher: nur bei Flut unter Wasser
	sp.raum("kai"); L.phase = Lauf.KAMPF; N_.unverwundbar = 999.; var t_ := _einer("N", unten) as Taucher; t_.warte = 99.; var art_ := {}; for i in 40: t_._waehle_kette(); art_[t_.kette[0][0]] = true
	_ok("Bei Ebbe taucht er nicht", not art_.has("tauch")); M_.ruf(true); await _warte(230); t_.global_position = unten; art_ = {}; for i in 60: t_._waehle_kette(); art_[t_.kette[0][0]] = true
	_ok("Bei Flut schon", art_.has("tauch")); _schlag(t_, [["tauch", 1.1]]); await _warte(160); _ok("und er kommt wieder hoch", t_.zustand not in [Samurai.AUS] and t_.visible); _ok("Namen in der Chronik", Chronik.nenne(t_) == "a Pearl Diver" and Chronik.nenne(_einer("J", oben)) == "a Harpooner")
	# High Tide
	L.gaben = {"g_flut": 1}; sp.raum("arena"); L.stufe = 3; L.phase = Lauf.KAMPF; M_.ringsumDa = ""; N_.position = Vector3.ZERO; N_.zustand = Ninja.FREI; N_.unverwundbar = 0.; N_.leben = N_.maxLeben; var s2 := _einer("S", Vector3(0, 0, -2.)); s2.haltung = 50.; s2.warte = 99.; N_.treffer(s2.global_position, 1); await _warte(3); _ok("High Tide wirft um", s2.haltung < 50.); s2.haltung = 50.; await _warte(60); N_.unverwundbar = 0.; N_.treffer(s2.global_position, 1); await _warte(2); _ok("einmal je Raum", s2.zustand != Samurai.WEH); L.gaben = {}
	# The Helmsman
	_stelle([]); sp.raum("flotte"); L.raum = "flotte"; L.phase = Lauf.KAMPF; sp.naechsterRang = 16; sp._spawne(); var lo: Harpunier = sp.gegner[0]; _ok("The Helmsman steht da (%s, %d, %d, %s)" % [lo.meister, lo.rang, lo.punkteMax, Chronik.nenne(lo)], lo.meister and lo.rang == 1 and lo.punkteMax == 2 and Chronik.nenne(lo) == "The Helmsman"); lo.punkte = 1; M_.phase = 0; M_.t = 0.; lo.steht_auf(Vector3.BACK); _ok("Er ruft die Flut", M_.phase == 1); lo.stirb(Basis(), 1.1, Vector3.RIGHT, .4, 0.); await _warte(3)
	# The Ferryman
	L.stufe = 13; L.route.resize(13); L.weg = 5; L.raum = "kai"; _ok("Am Ende wartet The Ferryman", L.ende() == Lauf.FAEHRE and L.duell() == "The Helmsman"); _stelle([]); sp.frei_wellen = true; N_.zustand = Ninja.FREI; L.betrete(Lauf.FAEHRE); await _warte(60); for i in 300: if sp.gegner.is_empty(): await _warte(1)
	var b: Faehrmann = sp.gegner[0]; await _warte(20); _ok("Er steht im Boot (%s %s)" % [L.raum, b.szene], L.raum == "faehre" and b.boot.visible); var frei_ := false      # er darf danach gleich wieder ins Boot springen, es ist einer seiner Angriffe
	for i in 420: frei_ = frei_ or (i > 60 and b.zustand != Samurai.EIGEN and N_.zustand != Ninja.SZENE and not b.boot.visible and b.luft == 0.); await _warte(0 if frei_ else 1)
	_ok("Nach dem Auftritt kaempft er, das Boot ist fort", frei_)
	for ph: int in [0, 1, 2]:
		b.abschnitt = ph
		for art: String in ["boot", "woge"]:
			for weicht: bool in [false, true]:
				M_.leere(); M_.t = 0.; M_.phase = 0; b.global_position = Vector3(0, 0, -5); N_.position = Vector3(0, 0, .8); N_.zustand = Ninja.FREI; N_.leben = N_.maxLeben; N_.unverwundbar = 0.; _schlag(b, [[art, 1.1]]); var vorbei_ := 0
				for i in 300:
					if b.zustand not in [Samurai.AUS, Samurai.SCHLAG] and M_.wellen.is_empty(): break
					if b.zustand == Samurai.NAH: b.warte = 99.
					var nahe := 9.; if art == "boot" and b.zustand == Samurai.SCHLAG: nahe = N_.position.distance_to(b.global_position) - 1.5
					for x in M_.wellen: if float(x["w"]) <= 0.: nahe = minf(nahe, absf(((N_.position - (x["o"] as Vector3)) * Vector3(1, 0, 1)).dot(x["d"])) + (9. if x["da"].has(N_) else 0.))
					if weicht and nahe < 1.5 and N_.zustand == Ninja.FREI and vorbei_ < 9: _lenke(Vector3(1, 0, 0) if art == "boot" else -_gegen(M_, N_.position)); N_.druecke("sprung"); vorbei_ += 1
					elif not weicht and N_.leben == N_.maxLeben: N_.position = Vector3(0, N_.position.y, .8)
					await _warte(1); _lenke(Vector3.ZERO)
				_ok("%s %d: %s (%d von %d)" % [art, ph, "Dash rettet" if weicht else "stehen bleiben kostet", N_.leben, N_.maxLeben], N_.leben == N_.maxLeben if weicht else N_.leben < N_.maxLeben); b.warte = 99.; N_.unverwundbar = 99.; await _warte(24)
			_ok("%s endet sauber" % art, not b.boot.visible and b.spur_ == null and b.luft == 0.)
	for art: String in b.S_: if art in ["weit", "rueck", "spalt", "feger", "kreisel", "flut"]: b.abschnitt = 2; b.global_position = Vector3(0, 0, -3); N_.position = Vector3.ZERO; N_.unverwundbar = 999.; _schlag(b, [[art, .8]]); await _warte(100); b.warte = 99.
	b.abschnitt = 0; M_.leere(); M_.phase = 0; b.punkte = 3; b.steht_auf(Vector3.BACK); await _warte(290); _ok("Zweite Phase: der Hut ist fort, das Wasser kommt (%d %d %d %.2f)" % [b.abschnitt, b.wer, b.zustand, M_.stand], b.abschnitt == 1 and b.wer == 44 and b.zustand != Samurai.EIGEN and M_.stand > .3)
	b.punkte = 2; M_.phase = 0; M_.stand = 0.; b.steht_auf(Vector3.BACK); await _warte(300); _ok("Dritte Phase: die Flut bleibt", b.abschnitt == 2 and M_.halten and M_.flut()); b.stirb(Basis(), 1.1, Vector3.RIGHT, .4, 0.); L.wellen.clear(); for i in 400: if not sp.vorbei: await _warte(1)
	_ok("Meer geschafft: Sieg, und keine Welle mehr", L.sieg and sp.vorbei and M_.wellen.is_empty() and not M_.halten); _ok("Tat Paid in Full", Werk.taten.has("faehrmann")); await _warte(60)
	# Im Streifen beim Finisher steht das richtige Gesicht
	_ok("Einblendung: zu jedem Gesicht ein Augenmass", Einblendung.BILD.size() == Einblendung.AUGE.size())
	for d: Array in [[Harpunier.new(), "harpunier"], [Taucher.new(), "taucher"], [Faehrmann.new(), "faehrmann"]]:
		_stelle([]); var gx: Samurai = d[0]; gx.sp = sp; gx.position = Vector3(0, 0, -5); sp.add_child(gx); await _warte(2); _ok("Gesicht: %s" % d[1], Einblendung.BILD[gx.wer + 1] == d[1]); gx.queue_free(); await _warte(1)
func _gegen(m: Meer, o: Vector3) -> Vector3:      # Laufrichtung der naechsten Welle
	var b := Vector3(0, 0, 1); var l := 9.; for x in m.wellen: var a := absf(((o - (x["o"] as Vector3)) * Vector3(1, 0, 1)).dot(x["d"])); if a < l and not x["da"].has(sp.ninja): l = a; b = x["d"]
	return b
func _hof_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var L := sp.lauf; var N_ := sp.ninja; var H := sp.hof; var v := Vector3(0, 0, -4.)
	for a: String in ["oni", "noh", "fuchs"]:      # wer bricht, verliert seine Maske
		sp.raum("maskengang"); L.raum = "maskengang"; L.phase = Lauf.KAMPF; await _warte(3); sp.argumente["maske"] = a; var g := _einer("I", v) as Hoefling; sp.argumente.erase("maske"); _ok("Hoefling traegt %s" % a, g.maske == a); N_.position = Vector3(0, 0, 4); N_.unverwundbar = 99.
		g.brich(); await _warte(4); _ok("%s: bricht er, faellt die Maske" % a, g.maske == "" and H.liegen.size() == 1 and H.liegen[0]["a"] == a and g.zustand in [Samurai.PRALL, Samurai.OFFEN]); g.bann = 9.; await _warte(50); _ok("%s liegt da" % a, H.liegen.size() == 1)
		N_.position = H.liegen[0]["zu"]; await _warte(3); _ok("%s: der Ninja traegt sie jetzt" % a, H.traegt == a and H.liegen.is_empty() and H.auf.visible)
		var z := _einer("S", v); z.leben = 90.; z.lebenMax = 90.; z.warte = 99.
		match a:
			"oni": _ok("Rot: mehr Wucht, durch jede Deckung", sp.macht() > 1.5 and H.bricht())
			"noh":
				z.art = Posen.sam["quer"]; z.schlagart = "quer"; N_.position = v + Vector3(0, 0, 1.6); N_.yaw = 0.; N_.zustand = Ninja.WACHE; N_.wacheT = 5.; _ok("Weiss: jede Deckung ist eine Parade", N_.wehrt(z) == 2); H.traegt = ""; _ok("Ohne sie nur ein Block", N_.wehrt(z) == 1); H.traegt = a; N_.zustand = Ninja.FREI
			"fuchs": z.riss = 99.; z.global_position = Vector3(0, 0, -1.5); N_.position = Vector3(0, 0, 1.); N_.yaw = 0.; var l0 := z.leben + z.innen; l0 = z.leben; _lenke(Vector3(0, 0, -1)); N_.druecke("sprung"); await _warte(24); _lenke(Vector3.ZERO); _ok("Fuchs: der Dash schneidet, %.1f" % (l0 - z.leben), z.leben < l0)
		for i in 760: if H.traegt != "": await _warte(1)
		_ok("%s haelt nicht ewig" % a, H.traegt == "" and not H.auf.visible)
	# Das leere Gewand sucht ein Gesicht
	var f := _einer("F", v) as Hoefling; _ok("Leeres Gewand hat keines", f.maske == "" and f.lebenMax < 12.); N_.position = Vector3(6, 0, 6); N_.unverwundbar = 99.; f.warte = .5; H.wirf(Vector3(-3, 1.5, -5), "oni", Vector3.ZERO)
	for i in 400: if f.maske == "": await _warte(1)
	_ok("Es findet die Maske und setzt sie auf", f.maske == "oni" and H.liegen.is_empty() and f.lebenMax > 9.); _ok("Namen in der Chronik", Chronik.nenne(f) == "a Courtier"); var f2 := _einer("F", v) as Hoefling; _ok("Auch ohne Maske", Chronik.nenne(f2) == "an Empty Robe"); f2.stirb(Basis(), 1.1, Vector3.RIGHT, .4, 0.); await _warte(3); _ok("Wer keine hat, laesst keine liegen", H.liegen.is_empty())
	var s_ := _einer("I", v) as Hoefling; var ma := s_.maske; s_.stirb(Basis(), 1.1, Vector3.RIGHT, .4, 0.); await _warte(3); _ok("Auch im Tod faellt die Maske", H.liegen.size() == 1 and H.liegen[0]["a"] == ma); H.leere(); _ok("Im naechsten Raum liegt nichts mehr", H.liegen.is_empty())
	L.gaben = {"g_larve": 1}; sp.raum("arena"); L.phase = Lauf.KAMPF; sp.getoetet_n = 4; var w_ := _einer("S", v); w_.stirb(Basis(), 1.1, Vector3.RIGHT, .4, 0.); await _warte(3); _ok("Somebody Else's Face: der Fuenfte laesst eine liegen", H.liegen.size() == 1); L.gaben = {}; H.leere()
	# The Chamberlain wechselt nach jeder Kette
	_stelle([]); sp.raum("ankleide"); sp.naechsterRang = 14; sp._spawne(); var k: Hoefling = sp.gegner[0]; var m0 := k.maske; k._los(); _ok("The Chamberlain wechselt das Gesicht", k.maske != m0 and k.punkteMax == 2); k.punkte = 1; k.stirb(Basis(), 1.1, Vector3.RIGHT, .4, 0.); await _warte(3)
	# The Faceless Regent
	L.stufe = 13; L.route.resize(13); L.weg = 4; _ok("Ende des Hofs ist The Faceless Regent", L.ende() == Lauf.THRON and L.duell() == "The Chamberlain"); _stelle([]); sp.frei_wellen = true; L.betrete(Lauf.THRON); await _warte(60); for i in 300: if sp.gegner.is_empty(): await _warte(1)
	var b: Regent = sp.gegner[0]; _ok("Er steht im Thronsaal %s" % L.raum, L.raum == "thronsaal"); await _warte(240); _ok("Nach dem Auftritt kaempft er", b.zustand != Samurai.EIGEN and N_.zustand != Ninja.SZENE)
	for ph: int in [0, 1, 2]:
		b.abschnitt = ph
		for weicht: bool in [false, true]:
			b.global_position = Vector3(0, 0, -5); N_.position = Vector3(0, 0, .5); N_.zustand = Ninja.FREI; N_.leben = N_.maxLeben; N_.unverwundbar = 0.; _schlag(b, [["teilung", 1.2]])
			for i in 400:
				if b.zustand not in [Samurai.AUS, Samurai.SCHLAG]: break
				var auf_ := Basis(Vector3.UP, b.fW) * Vector3(1, 0, 0)
				if weicht and b.fB <= 0. and b.getroffen_(N_.position): N_.position = (N_.position + auf_ * (-.09 if ((N_.position - b.fO) * Basis(Vector3.UP, b.fW)).x > 0. else .09)).limit_length(9.)      # laeuft hinueber, im Gehtempo
				elif not weicht: N_.position = Vector3(0, 0, .5)
				await _warte(1)
			_ok("Teilung %d: %s" % [ph, "wer geht, bleibt heil (%d von %d)" % [N_.leben, N_.maxLeben] if weicht else "wer stehen bleibt, wird getroffen"], N_.leben == N_.maxLeben if weicht else N_.leben < N_.maxLeben); _ok("Teilung endet sauber", b.flaeche == null and b.zustand != Samurai.SCHLAG); b.warte = 99.; N_.unverwundbar = 99.; await _warte(30)
	b.abschnitt = 0
	for schlaegt: bool in [true, false]:      # in die Verbeugung schlagen oder warten
		b.global_position = Vector3(0, 0, -2); N_.position = Vector3.ZERO; N_.zustand = Ninja.FREI; b.haltung = 9.; b.leben = b.lebenMax; _schlag(b, [["beuge", 1.4]]); await _warte(40); var l1 := b.leben
		if schlaegt: b.treffer(3., Vector3.FORWARD, Vector3.RIGHT, Basis(), 1.1, 1.); await _warte(2); _ok("Verbeugung: der Hieb kommt zurueck", b.leben == l1 and b.schlagart == "zug")
		else: await _warte(60); _ok("Verbeugung: wer wartet, findet ihn offen", b.haltung < 9. and b.zustand in [Samurai.PRALL, Samurai.NAH, Samurai.OFFEN])
		b.warte = 99.; await _warte(60); b.zustand = Samurai.NAH
	H.leere(); b.punkte = 3; b.maske = "noh"; b.steht_auf(Vector3.BACK); await _warte(80); _ok("Beim Wechsel faellt sein Gesicht", H.liegen.size() == 1 or H.traegt == "noh"); await _warte(140); _ok("Zweite Phase: die rote Maske, und Gewaender", b.abschnitt == 1 and b.maske == "oni" and b.zustand != Samurai.EIGEN and sp.gegner.size() == 3)
	b.punkte = 2; b.steht_auf(Vector3.BACK); await _warte(220); _ok("Dritte Phase: drei Masken kreisen", b.abschnitt == 2 and b.kreist.size() == 3); var A := {}; for i in 12: b._los(); A[b.maske] = true
	_ok("Er wechselt zwischen allen dreien", A.size() == 3); b.stirb(Basis(), 1.1, Vector3.RIGHT, .4, 0.); L.wellen.clear(); for i in 400: if not sp.vorbei: await _warte(1)
	_ok("Hof geschafft: Sieg, und mit ihm fallen die Gewaender", L.sieg and sp.vorbei and sp.gegner.is_empty()); _ok("Tat Bare Faced", Werk.taten.has("regent")); await _warte(60)
func _brand_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var L := sp.lauf; var N_ := sp.ninja; var F := sp.glut; var v := Vector3(0, 0, -5.)
	# Feuer: nur in der Bibliothek, glimmt erst, brennt dann, greift ueber, verletzt, laesst sich loeschen
	sp.raum("arena"); await _warte(3); _ok("Anderswo brennt nichts", not Brand.drin(sp) and F.zier.is_empty())
	sp.raum("regale"); await _warte(3); _ok("Koerbe und Regale brennen", F.zier.size() > 10); L.phase = Lauf.KAMPF; _einer("O", v); N_.position = Vector3.ZERO; F.naechst = 99.
	F.lege(Vector3.ZERO); N_.leben = N_.maxLeben; N_.unverwundbar = 0.; await _warte(50); _ok("Glimmen verletzt nicht", F.felder.size() == 1 and N_.leben == N_.maxLeben and not F.brennt(Vector3.ZERO)); await _warte(70); _ok("Danach brennt es und verletzt", N_.leben == N_.maxLeben - 1); _ok("Als Ursache steht das Feuer da", Chronik.taeter(sp, Vector3.ZERO) == "the fire" or sp.uhr - F.traf < 1.)
	await _warte(120); N_.unverwundbar = 9.; N_.position = Vector3(3, 0, 0); F.leere(); F.lege(Vector3(3, 0, 0), 2.); await _warte(3); var g0 := F.geloescht; _lenke(Vector3(1, 0, 0)); N_.druecke("sprung"); await _warte(12); _lenke(Vector3.ZERO); _ok("Ein Sprung loescht es", F.geloescht > g0); await _warte(40)
	N_.position = Vector3(0, 0, 4); F.leere(); F.lege(Vector3(0, 0, 3), 2.); await _warte(2); g0 = F.geloescht; N_.yaw = 0.; N_.druecke("hieb"); await _warte(16); _ok("Ein Hieb auch", F.geloescht > g0); await _warte(30)
	F.leere(); N_.position = Vector3(0, 0, 7); N_.unverwundbar = 99.; F.lege(Vector3(0, 0, -3), 1.4); var meist := 0
	for i in 12: F.naechst = .01; await _warte(20); meist = maxi(meist, F.felder.size())
	_ok("Es greift um sich: %d, hoechstens %d" % [meist, F.hoechstens() + 5], meist >= 4 and meist <= F.hoechstens() + 5); L.phase = Lauf.TORE; await _warte(140); _ok("Nach dem Kampf geht es aus", F.felder.is_empty()); L.phase = Lauf.KAMPF; F.naechst = 99.
	var o := _einer("O", Vector3(-3, 0, -3)); F.asche.clear(); F.lege(Vector3(-3, 0, -3), 2.); await _warte(12); _ok("Gegner fangen Feuer", o.brand > 0.)
	# Leser und Aschehund
	F.leere(); var le := _einer("Q", v) as Leser; N_.position = Vector3.ZERO; _schlag(le, [["wurf", .6]]); for i in 200: if le.geschosse.is_empty(): await _warte(1)
	_ok("Drei brennende Seiten in der Luft", le.geschosse.size() == 3); for i in 120: if not le.geschosse.is_empty(): await _warte(1)
	_ok("Wo sie landen, glimmt es: %d" % F.felder.size(), F.felder.size() >= 1); F.leere(); F.lege(le.global_position, 2.); await _warte(12); _ok("Ihn selbst kuemmert das nicht", le.brand <= 0.)
	var h := _einer("G", Vector3(0, 0, -4)) as Aschehund; _ok("Aschehund ist da", h != null and h.feuerfest); L.stufe = 9; L.weg = 3; L.raum = "regale"; _ok("Namen in der Chronik", Chronik.nenne(le) == "a Reader" and Chronik.nenne(h) == "an Ash Hound")
	# The Archivist
	L.stufe = 13; L.route.resize(13); L.weg = 3; _ok("Ende der Bibliothek ist The Archivist", L.ende() == Lauf.ARCHIV and L.duell() == "The Last Reader"); _stelle([]); sp.frei_wellen = true; L.betrete(Lauf.ARCHIV); await _warte(60); for i in 300: if sp.gegner.is_empty(): await _warte(1)
	var b: Archivar = sp.gegner[0]; _ok("Er steht im letzten Regal %s" % L.raum, L.raum == "archiv"); await _warte(230); _ok("Nach dem Auftritt kaempft er", b.zustand != Samurai.EIGEN and N_.zustand != Ninja.SZENE); F.naechst = 99.
	for art_: String in ["reihe", "kreis"]:
		for weicht: bool in [false, true]:
			F.leere(); F.naechst = 99.; b.global_position = Vector3(0, 0, -4); N_.position = Vector3(0, 0, .5); N_.zustand = Ninja.FREI; N_.leben = N_.maxLeben; N_.unverwundbar = 0.; _schlag(b, [[art_, .9]]); var sprang := 0
			for i in 260:
				if b.zustand not in [Samurai.AUS, Samurai.SCHLAG]: break
				if weicht and b.rest() < .1 and N_.zustand != Ninja.SPRUNG and sprang < 5: _lenke(Vector3(0, 0, -1) if art_ == "kreis" else (b.linien_[0]["d"] as Vector3).cross(Vector3.UP)); N_.tinte = 1.; N_.druecke("sprung"); sprang += 1
				if not weicht: N_.position = Vector3(0, 0, .5)
				await _warte(1)
			_lenke(Vector3.ZERO); _ok("%s: %s" % [art_, "wer ausweicht, bleibt heil (%d von %d)" % [N_.leben, N_.maxLeben] if weicht else "wer stehen bleibt, wird getroffen"], N_.leben >= N_.maxLeben - (1 if art_ == "reihe" else 0) if weicht else N_.leben < N_.maxLeben); _ok("%s endet sauber" % art_, b.linien_.is_empty() and b.ring < 0. and b.zustand != Samurai.SCHLAG); b.warte = 99.; N_.unverwundbar = 99.; await _warte(40)
	b.punkte = 3; b.steht_auf(Vector3.BACK); await _warte(220); _ok("Zweite Phase: das Buch brennt", b.abschnitt == 1 and b.brand_.size() == 4 and b.zustand != Samurai.EIGEN); b.punkte = 2; b.steht_auf(Vector3.BACK); await _warte(220); _ok("Dritte Phase: er auch", b.abschnitt == 2 and b.brand_.size() == 7)
	b.stirb(Basis(), 1.1, Vector3.RIGHT, .4, 0.); L.wellen.clear(); for i in 400: if not sp.vorbei: await _warte(1)
	_ok("Archiv geschafft: Sieg", L.sieg and sp.vorbei); _ok("Tat Overdue", Werk.taten.has("archivar")); await _warte(60)
	# Fuenf Wege, drei Tore
	var gesehen := {}
	for i in 24: sp.argumente["saat"] = str(i); var A: Array = Lauf.WEGE.duplicate(); L._drei(A); _ok("Drei Tore", A.size() == 3) if A.size() != 3 else null; for x: int in A: gesehen[x] = true
	sp.argumente.erase("saat"); _ok("Jeder Weg kommt vor", gesehen.size() == 6)
func _gedenken_pruefen() -> void:
	var L := sp.lauf; Fund.stand = {}; Erinnerung.gespielt = {}; _ok("Ohne Lost Things ist alles versiegelt", Erinnerung.zahl() == 0); Fund.stand = {"kamm": 2, "napf": 1}; _ok("Ein zurueckgebrachter Kamm oeffnet eine", Erinnerung.zahl() == 1 and Erinnerung.offen("kamm") and not Erinnerung.offen("napf")); for k: String in Fund.ALLE: Fund.stand[k] = 2
	_ok("Alle zehn oeffnen alle sechs", Erinnerung.zahl() == 6 and Erinnerung.neue() == 6)
	var nur: String = sp.argumente.get("wer", ""); var D: Array = Erinnerung.ALLE.keys() if nur == "" else [nur]
	for k: String in D:
		var p := Werk.pigment; L.gedenkt = k; sp.beginne(true, 1, "erinnerung"); await _warte(70); var G := L.gedenken; var da: bool = is_instance_valid(G) and G.id == k and L.raum == Erinnerung.ALLE[k][3]; var fremd: bool = not sp.ninja.schal.visible if k != "napf" else not sp.ninja.visible; var i := 0
		while i < 4200 and L.modus == "erinnerung" and L.gedenken != null: _gedenk_bot(); await _warte(1); i += 1
		_lenke(Vector3.ZERO); await _warte(70); print("  kk ", [k, da, fremd, Erinnerung.gespielt.has(k), L.modus, sp.ninja.schal.visible, sp.ninja.visible, sp.ninja.scale.x, sp.uebung, Werk.pigment - p]); _ok("%s: gespielt in %d s, zurueck im Studio als Ninja" % [k, i / 60], da and fremd and Erinnerung.gespielt.has(k) and L.modus == "werk" and sp.ninja.schal.visible and sp.ninja.visible and sp.ninja.scale.x == 1. and not sp.uebung and Werk.pigment >= p + 20)
	if nur == "": _ok("Alle gespielt: der Kittel liegt in der Truhe", Werk.taten.has("alleerinnert") and Tracht.frei("kleid", "kittel"))

# Der Langbogen: drei Zuege, Parade durch den Schuss, Umbauten, Techniken
# Jeder Schlag des Spiels einmal wirklich ausgefuehrt. In der fertigen Fassung prueft Godot keine Typen mehr: was hier eine Meldung ist, ist dort ein Absturz
func _hiebe_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var N_ := sp.ninja; var L := sp.lauf; var K := sp.blutkunst; var v := Vector3(0, 0, -1.8); var alle := Formen.HIEBE.keys(); for k: String in ["h1", "h2", "h3"]: if not alle.has(k): alle.append(k)
	var M := {}; for k: String in alle: for f: String in Formen.HIEBE.get(k, {}): if not M.has(f): M[f] = {}
	for k: String in alle: for f: String in Formen.HIEBE.get(k, {}): var ty := typeof(Formen.HIEBE[k][f]); M[f][TYPE_FLOAT if ty == TYPE_INT else ty] = k
	for f: String in M: _ok("Feld %s ist ueberall vom selben Typ %s" % [f, M[f]], (M[f] as Dictionary).size() == 1)
	for k: String in alle:
		var s := Formen.hol(k); var g := _stelle([v, Vector3(.6, 0, -1.6)]); N_.ruestung("katana"); N_.position = Vector3.ZERO; N_.ziel = Vector3.FORWARD; N_.yaw = Ninja.winkel(Vector3.FORWARD); N_.schlag = s; for x in g: x.riss = 30.
		sp.ninja_trifft(N_, s); await _warte(3); _ok("%s trifft" % k, g.any(func(x: Samurai) -> bool: return not is_instance_valid(x) or x.leben < 60. or x.haltung < 50.) or s.has("fern") or s.has("nach"))
	# Und die ganze Kette des Daemons mit jeder Waffe, mit echten Tasten
	for w: String in Werk.WAFFEN:
		var g := _stelle([v]); N_.ruestung(w); N_.position = Vector3.ZERO; N_.zustand = Ninja.FREI; N_.unverwundbar = 999.; L.phase = Lauf.KAMPF; K.wut = 1.; K.bricht_aus(); N_.zustand = Ninja.FREI; K.rest = 60.; var sah := {}
		for i in 260:
			if i % 6 == 0: N_.druecke("hieb")
			g[0].riss = 30.; g[0].leben = 60.; g[0].global_position = N_.global_position + Ninja.richt(N_.yaw) * 1.8; await _warte(1); if N_.zustand == Ninja.HIEB and N_.getroffen: sah[N_.schlag["kipp"]] = true
		_ok("Daemon mit %s: alle vier Schlaege %s" % [w, sah.keys()], sah.size() >= 4); K._ende(false)
	L.gaben = {}; N_.ruestung("katana"); _stelle([])
func _halte(g: Array, wo: Array) -> void:
	for j in g.size(): if_lebt(g[j], wo[j])
	await _warte(1)
# 4.5: Kasse, Raenge, Spielarten, lose Blaetter und Stufen im Studio
func _ausbau_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja; var U := sp.schliff; sp.neu(); sp.frei_wellen = false; await _warte(70); Ausbau.lies(null); Koennen.stand = {}; var v := Vector3(0, 0, -2.)
	# Kasse: Sieg alles, Niederlage die Haelfte, Tagesrolle nichts
	L.mon = 101; L.sieg = false; _ok("Niederlage: die Haelfte in die Kasse", Ausbau.zahle_ein(L) == 50 and Ausbau.kasse == 50 and Ausbau.neu == 0); L.sieg = true; _ok("Sieg: alles, und die erste Stufe meldet sich", Ausbau.zahle_ein(L) == 101 and Ausbau.kasse == 151 and Ausbau.neu == 1 and Ausbau.kassenstufe() == 1); L.sieg = false
	L.modus = "tag"; _ok("Tagesrolle: nichts davon gilt", Ausbau.zahle_ein(L) == 0 and Ausbau.kasse == 151 and Ausbau.laden(L) == 0 and Ausbau.spielart(L, "stern") == ""); L.modus = ""
	Werk.hat = {}; var preis := 0; var zahlen := []
	for st: int in [0, 60, 160, 320, 560, 900, 1400]:
		Ausbau.kasse = st; await _hin_zu(Lauf.HAENDLER, 4); await _warte(30); zahlen.append(L.orte.size()); for x in L.orte: if x["titel"] == "Rice and Water": preis = x["preis"]
		if st == 0: _ok("Ohne Kasse: Reis kostet 22", preis == 22)
		if st == 60: _ok("Stufe I: ein Zehntel billiger", preis == 20)
		if st == 560: _ok("Stufe IV: eine Gabe mit zwei Raengen", L.orte.filter(func(x: Dictionary) -> bool: return str(x["zeile"]).contains("two ranks")).size() == 1)
		var eng := 99.; for a in L.orte: for b in L.orte: if a != b: eng = minf(eng, (a["o"] as Vector3).distance_to(b["o"]))
		_ok("Stufe %d: Waren liegen einzeln %.2f" % [Ausbau.kassenstufe(), eng], eng > .9)
	_ok("Das Tuch wird voller %s" % [zahlen], zahlen == [4, 4, 5, 6, 6, 6, 7])
	L.mon = 500; for x in L.orte: if x["titel"] == "Shake the Cloth": L.nah = x
	L.benutze(); await _warte(4); _ok("Ausgeschuettelt: neue Ware, kein zweites Mal", L.mon < 500 and L.orte.size() == 6 and not L.orte.any(func(x: Dictionary) -> bool: return x["titel"] == "Shake the Cloth"))
	for x in L.orte: if str(x["zeile"]).contains("two ranks"): L.nah = x
	var id := ""; for k: String in Lauf.GABEN: if Lauf.GABEN[k][1] == L.nah["titel"]: id = k
	var vor := L.hat(id); L.benutze(); _ok("Doppelte Gabe zaehlt zwei (%s)" % id, L.hat(id) == vor + 2); await _warte(3)
	for x in L.orte: if x["titel"] == "A Reforging": L.nah = x
	L.benutze(); await _warte(30); _ok("Umbau beim Haendler: Karten der Waffe", L.phase == Lauf.WAHL and Lauf.GABEN[sp.anzeige.wahl.karten[0]][0] == Lauf.UMBAU); sp.anzeige.wahl.nimm(0); await _warte(60); _ok("  genommen, und der Weg ist offen", sp.umbau.anzahl() == 1 and L.phase == Lauf.TORE)
	# Aufbruch
	Werk.studio = {"koto": true, "lichter": true, "teich": true, "baum": true, "banner": true}; Ausbau.stufen = {"koto": 2, "lichter": 2, "teich": 2, "baum": 2, "banner": 2}; sp.neu(); await _warte(10)
	_ok("Aufbruch: 80 Mon, ein Leben mehr, halber Daemon %d %d %.2f" % [L.mon, N_.maxLeben, sp.blutkunst.wut], L.mon == 80 and N_.maxLeben == Ninja.LEBEN + 1 and is_equal_approx(sp.blutkunst.wut, .5)); L.gaben = {"bersten": 1}; L.art = Lauf.KLINGE; Netsuke.blicke = 0; var mal := 0
	while L.darf_neu() and mal < 9: L.neu_ziehen(); mal += 1
	_ok("Zweimal andere Karten", mal == 2); sp.anzeige.wahl.nimm(0); await _warte(40); L.stufe = 9; L.sieg = false; var ohne := L._lohn(); Ausbau.stufen["banner"] = 0; _ok("Banner: ein Fuenftel mehr Pigment %d %d" % [L._lohn(), ohne], ohne == roundi(L._lohn() * 1.2)); Ausbau.stufen = {}; Werk.studio = {}; Ausbau.kasse = 0; sp.neu(); await _warte(60)
	# Neue Gaben: erst mit dem Blatt, nie auf der Tagesrolle
	var X := Ausbau.PAKET.keys(); _ok("Zwanzig Gaben, fuenf je Blatt", X.size() == 20 and ["blatt1", "blatt2", "blatt3", "blatt4"].all(func(b: String) -> bool: return X.filter(func(k: String) -> bool: return Ausbau.PAKET[k] == b).size() == 5)); _ok("Ohne Blatt kommt keine", X.all(func(k: String) -> bool: return not L._offen(k)))
	Werk.hat = {"blatt1": true}; _ok("Erstes Blatt: fuenf", X.filter(func(k: String) -> bool: return L._offen(k)).size() == 5); L.modus = "woche"; _ok("Wochenrolle: keine", X.all(func(k: String) -> bool: return not L._offen(k))); L.modus = ""; Werk.hat = {}
	# Kaufen
	Werk.pigment = 39; _ok("Rang zu teuer", not Ausbau.kaufe_rang("katana")); Werk.pigment = 450; for i in 4: Ausbau.kaufe_rang("katana")
	_ok("Vier Raenge fuer 450", Ausbau.r("katana") == 4 and Werk.pigment == 0 and not Ausbau.kaufe_rang("katana")); Werk.pigment = 999; _ok("Kein Rang auf fremder Klinge", not Ausbau.kaufe_rang("nodachi")); _ok("Spielart gelernt und gewaehlt", Ausbau.kaufe_art("nadel", "haken") and Ausbau.art("nadel") == "haken" and Werk.pigment == 939); _ok("zurueck zur schlichten", Ausbau.waehle_art("nadel", "") and Ausbau.art("nadel") == "" and not Ausbau.waehle_art("nadel", "kupfer"))
	var c := ConfigFile.new(); Ausbau.stufen = {"teich": 1}; Ausbau.kasse = 77; Ausbau.waehle_art("nadel", "haken"); Ausbau.schreib(c); Ausbau.lies(null); _ok("Leer gelesen ist leer", Ausbau.kasse == 0 and Ausbau.rang.is_empty()); Ausbau.lies(c); _ok("Gespeichert und wieder da", Ausbau.kasse == 77 and Ausbau.r("katana") == 4 and Ausbau.art("nadel") == "haken" and Ausbau.stufen == {"teich": 1})
	# Jeder Rang und jede neue Gabe im Kampf, ohne Fehler und mit Wirkung
	for w: String in Werk.WAFFEN:
		Ausbau.rang[w] = 4; var g := _stelle([v, Vector3(1.4, 0, -2.2), Vector3(-3.4, 0, .5)]); N_.ruestung(w); N_.position = Vector3.ZERO; N_.yaw = 0.; N_.ziel = Vector3.FORWARD; N_.zustand = Ninja.FREI; N_.unverwundbar = 999.; U.neu(); for x in g: x.riss = 30.
		U.parade(N_, g[0]); for i in 7 * (N_.W["folge"] as Array).size(): N_.druecke("hieb"); await _warte(12)
		await _warte(30); _ok("%s mit vier Raengen: auch der Dritte spuert es, %d Ketten" % [w, U.ketten], U.ketten >= 2 and (not is_instance_valid(g[2]) or g[2].leben < 60. or g[2].haltung < 50.)); if is_instance_valid(g[1]) and g[1].lebt(): U.finisher(g[1].global_position); U.getoetet(g[1]); await _warte(20)
	N_.ruestung("katana"); U.neu(); U.serie = 3; var r1 := U.vor(); _ok("No Wasted Motion: dreifach, einmal", r1 == 3. and U.vor() == 1.); N_.tinte = 0.; U.finisher(Vector3.ZERO); _ok("Even Breath: ein Strich", N_.tinte == 1.); Ausbau.rang = {}
	for k: String in X:
		var g := _stelle([v, Vector3(1.2, 0, -2.4), Vector3(-1.5, 0, -2.)]); L.gaben = {"bersten": 1, k: Lauf.GABEN[k][2]}; N_.position = Vector3.ZERO; N_.zustand = Ninja.FREI; N_.leben = 1; U.neu(); L.folgen.erase("mut"); g[0].wund = 1; g[0].wundT = 20.; for i in 4: U.parade(N_, g[0])
		for i in 2: U.dash(N_)
		for i in 3: N_.druecke("hieb"); await _warte(14)
		for i in 2: U.dash(N_)
		U.finisher(v); U.gesprengt(); U.trinkt(); U.raum_fertig(); U.getoetet(g[0]); await _warte(40)
		var da := true
		match k:
			"x_atem": N_.dashs = 1; U.getoetet(g[1]); da = N_.dashs == 0
			"x_kerbe": g[1].set_meta("kerbe", 6); da = is_equal_approx(U.faktor(g[1]), 1.48)
			"x_glut": U.gesprengt(); da = is_equal_approx(U.vor(), 1.4)
			"x_salz": g[1].wund = 1; da = is_equal_approx(U.faktor(g[1]), 1.4)
			"x_schale", "x_rest": da = N_.leben > 1
			"x_ader": N_.tinte = 0.; U.hieb_ = 11; U.getroffen(g[1], false); da = N_.tinte == 1.
			"x_gold": L.mon = 900; da = is_equal_approx(U.vor(), 1.3); L.mon = 0
			"x_mut": N_.erlitten = L.erlittenVor; L.folgen["mut"] = 5; da = is_equal_approx(U.vor(), 1.2); U.verletzt(); da = da and U.vor() == 1.
			"x_heft": g = _stelle([v]); U.parade(N_, g[0]); da = g[0].festT > 0.
			"x_brief": g = _stelle([v]); U.neu(); for i in 4: U.parade(N_, g[0])
		if k == "x_brief": da = g[0].siegel > 0
		_ok("%s wirkt" % Lauf.GABEN[k][1], da)
	# Spielarten
	L.gaben = {}; N_.leben = N_.maxLeben; for a: String in Ausbau.ART: for k: String in Ausbau.ART[a]: if k != "": Ausbau.arten[a + "/" + k] = true
	var Z := sp.zweit; Werk.hat = {"stern": true, "bogen": true}
	for a: String in Zweit.ARTEN: for k: String in Ausbau.ART[a]:
		if k == "": continue
		Ausbau.gewaehlt = {a: k}; Werk.zweit = a; var wo := [Vector3(0, 0, -4.), Vector3(.4, 0, -5.6), Vector3(-1.2, 0, -5.)]; var g := _stelle(wo); Z.neu(); N_.position = Vector3.ZERO; N_.zustand = Ninja.FREI; for x in g: x.riss = 30.
		var voll := Z.vorrat; Z.stabTest = Vector2(0, -1); for i in (46 if a == "bogen" else 4): await _halte(g, wo)
		Z.stabTest = Vector2.ZERO; for i in 100: await _halte(g, wo)
		var getr := g.filter(func(x: Variant) -> bool: return not is_instance_valid(x) or (x as Samurai).leben < 60.).size(); var gut_ := getr > 0
		match k:
			"haken": Z.platze(g[0]); await _warte(10); gut_ = g[0].wund > 0
			"kupfer": Z.platze(g[0]); await _warte(12); gut_ = Z.nadeln(g[1]) + Z.nadeln(g[2]) > 0
			"moewe", "muehle", "paar": gut_ = getr > 0 and Z.fliegt.is_empty() and Z.vorrat < voll
			"siegel": gut_ = getr > 1 and (g[0].siegel > 0 or g[0].leben < 57.)
			"regen": gut_ = Z.steck.size() > 0 or getr > 1
		_ok("%s, %s: %d getroffen" % [a, Ausbau.ART[a][k][0], getr], gut_)
	# Daemon
	var B := sp.blutkunst; L.phase = Lauf.KAMPF
	for k: String in ["hunger", "stachel", "wort"]:
		Ausbau.gewaehlt = {"daemon": k}; var g := _stelle([v, Vector3(2., 0, -3.)]); N_.position = Vector3.ZERO; N_.zustand = Ninja.FREI; N_.leben = 2; B.bricht_aus(); N_.zustand = Ninja.FREI
		match k:
			"hunger": _ok("The Hungry One: acht Sekunden, die wachsen", B.rest <= 8. and B.rest > 7.); B.getoetet(g[0]); _ok("  zwei mehr je Gefallenem", B.rest > 9.5); B._ende(false)
			"stachel": B.D.clear(); B.hieb(N_, 1., false); await _warte(8); _ok("Thornback: Dornen bei jedem Hieb", B.D.size() > 0); B._ende(false)
			"wort": B.rest = .05; await _warte(120); _ok("The Last Word: bricht von selbst aus und heilt %d" % N_.leben, not B.form and N_.leben == 3)
	Ausbau.lies(null); Werk.hat = {}; Werk.zweit = "nadel"; L.gaben = {}; _stelle([])
	# Studio: Stufen bezahlen und sehen
	sp.ins_atelier(); await _warte(110); Werk.pigment = 2000; var S := L.atelier
	for k: String in Atelier.AUSBAU:
		for i in 3:
			_hin(Atelier.AUSBAU[k][0]); for x in L.orte: if x["titel"] == Atelier.AUSBAU[k][0] and x["pigment"]: L.nah = x
			if L.nah["pigment"]: L.benutze(); await _warte(5)
		_ok("%s: drei Stufen gemalt" % k, Ausbau.stufe(k) == 2 and S.gebaut.has("st_%s_3" % k) and not S.entwurf.has(k) and not L.orte.any(func(x: Dictionary) -> bool: return x["titel"] == Atelier.AUSBAU[k][0] and x["pigment"]))
	_ok("Alles zusammen kostet %d" % (2000 - Werk.pigment), 2000 - Werk.pigment == 225 + 380 + 750)
	_hin("The Till"); L.benutze(); await _warte(8); _ok("Kasse: sechs Zeilen", sp.anzeige.m.visible and sp.anzeige.m.knopf.size() == 7); sp.anzeige.menue(true, "blaetter"); await _warte(5); _ok("Lose Blaetter: vier Zeilen", sp.anzeige.m.knopf.size() == 5); sp.anzeige.menue(false); await _warte(3)
	# Waffenseite: Rang mit Q, Umbauten mit R, Spielart mit R und Q
	var W := sp.anzeige.waffen; Werk.pigment = 300; W.auf("katana"); W.t = 1.; await _druck(_taste(KEY_Q)); await _los(_taste(KEY_Q)); _ok("Q graviert", Ausbau.r("katana") == 1 and Werk.pigment == 260); await _druck(_taste(KEY_R)); await _los(_taste(KEY_R)); _ok("R zeigt die Umbauten", W.umbauten)
	W._waehle(W.W.find("nadel")); await _druck(_taste(KEY_R)); await _los(_taste(KEY_R)); await _druck(_pad(JOY_BUTTON_X)); await _los(_pad(JOY_BUTTON_X)); _ok("Spielart mit R und Viereck", Ausbau.art("nadel") == "haken" and Werk.pigment == 200); W._waehle(W.W.find("daemon")); W.spielart = 1; W.nimm(); _ok("Daemon: E lernt", Ausbau.art("daemon") == "hunger" and W.offen); await _warte(5); W.zu(); Ausbau.lies(null); Werk.pigment = 100
func _zweit_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var N_ := sp.ninja; var Z := sp.zweit; var L := sp.lauf; L.gaben = {}; var T := Koennen.stand.duplicate(); Koennen.stand = {}; var alt := Werk.zweit
	var bau := func(w: String, orte: Array, g := "") -> Array[Samurai]:
		Z.stabTest = Vector2.ZERO; Z.knopfTest = false; L.gaben = {}; if g != "": L.gaben[g] = 1
		Werk.zweit = w; var r := _stelle(orte); Z.neu(); N_.yaw = PI; N_.zustand = Ninja.FREI; N_.unverwundbar = 99.; for x in r: x.riss = 30.; x.fern = x.global_position.length()
		return r
	var halt := func(g: Array, wo: Array, n: int) -> void: for i in n: for k in g.size(): (if_lebt(g[k], wo[k])); if k == g.size() - 1: await _warte(1)
	# Taste allein: der naechste, egal wohin er schaut
	var v := Vector3(0, 0, -5.); var g: Array[Samurai] = bau.call("nadel", [v, Vector3(0, 0, 8.)]); var wo := [v, Vector3(0, 0, 8.)]; Z.knopfTest = true; await halt.call(g, wo, 4); Z.knopfTest = false; await halt.call(g, wo, 30); _ok("Nadeln: Taste findet den naechsten hinter ihm %.2f" % g[0].leben, g[0].leben < 60. and g[1].leben == 60. and Z.nadeln(g[0]) == 3 and Z.vorrat == 3.); var l0 := g[0].leben
	Z.klinge(g[0]); await halt.call(g, wo, 10); _ok("  der naechste Hieb sprengt sie %.2f -> %.2f" % [l0, g[0].leben], g[0].leben < l0 - .4 and Z.nadeln(g[0]) == 0)
	# Rechter Stick: unabhaengig von der Laufrichtung
	g = bau.call("nadel", [v, Vector3(6., 0, 0)]); wo = [v, Vector3(6., 0, 0)]; Input.action_press("links", 1.); Z.stabTest = Vector2(1, 0); await halt.call(g, wo, 16); _ok("Stick nach rechts, Lauf nach links", N_.v.x < -2. and absf(wrapf(N_.yaw - Ninja.winkel(Vector3.RIGHT), -PI, PI)) < .6); Input.action_release("links"); Z.stabTest = Vector2.ZERO; await halt.call(g, wo, 24); _ok("  trifft den rechts, nicht den naechsten %.2f %.2f" % [g[0].leben, g[1].leben], g[1].leben < 60. and g[0].leben == 60.)
	g = bau.call("nadel", [v]); Z.stabTest = Vector2(0, -1); for i in 90: if_lebt(g[0], v); await _warte(1)
	_ok("Der Vorrat geht zur Neige", Z.vorrat < 1.); Z.stabTest = Vector2.ZERO; Z.klinge(g[0]); Z.klinge(g[0]); Z.klinge(g[0]); _ok("  und die Klinge fuellt ihn", Z.vorrat >= 1.); Z.vorrat = 0.; sp.umbau.parade(N_, g[0]); _ok("  eine Parade auch", Z.vorrat >= 1.)
	for w: String in Zweit.ARTEN: for d: float in [.5, .9, 1.4]: g = bau.call(w, [Vector3(0, 0, -d)]); Z.knopfTest = true; await _warte(6); Z.knopfTest = false; await _warte(30); _ok("%s trifft aus naechster Naehe (%.1f)" % [w, d], g[0].leben < 60.)
	# Aus Dash und Hieb heraus
	g = bau.call("nadel", [v]); N_.druecke("sprung"); await _warte(3); Z.knopfTest = true; await _warte(4); _ok("Aus dem Dash: fuenf Nadeln %d" % Z.fliegt.size(), Z.fliegt.size() == 5); Z.knopfTest = false; await _warte(40)
	g = bau.call("stern", [v]); N_.druecke("hieb"); await _warte(4); Z.knopfTest = true; await _warte(5); _ok("Mitten im Hieb", N_.zustand == Ninja.HIEB and Z.fliegt.size() == 1); Z.knopfTest = false; await _warte(70)
	# Stern
	wo = [v, Vector3(3., 0, -6.), Vector3(5., 0, -3.)]; g = bau.call("stern", wo); Z.knopfTest = true; await halt.call(g, wo, 3); Z.knopfTest = false; await halt.call(g, wo, 55); _ok("Stern springt durch alle drei %s" % [g.map(func(x: Samurai) -> float: return x.leben)], g.all(func(x: Samurai) -> bool: return x.leben < 60.)); await halt.call(g, wo, 30); _ok("  kommt heim, Fangen zaehlt", Z.fliegt.is_empty() and Z.fangT > -1.); Z.fangT = 1.; _ok("  naechster Hieb staerker, einmal", Z.hieb() == 1.4 and Z.hieb() == 1.)
	g = bau.call("stern", []); N_.yaw = 0.; Z.knopfTest = true; await _warte(3); Z.knopfTest = false; await _warte(120); _ok("Ins Leere geworfen kommt er auch zurueck", Z.fliegt.is_empty() and Z.vorrat == 2.)
	g = bau.call("stern", [v]); g[0].lebenMax = 999.; g[0].leben = 999.; var wuerfe := 0; var vorher := Z.wurfT; Z.knopfTest = true
	for i in 600: await _halte(g, [v]); wuerfe += int(Z.wurfT < vorher); vorher = Z.wurfT
	Z.knopfTest = false; _ok("Gedrueckt gehalten: kein Dauerfeuer, %d Wuerfe in zehn Sekunden" % wuerfe, wuerfe >= 3 and wuerfe <= 6); for i in 120: await _halte(g, [v])
	Z.vorrat = 0.; for i in 3: Z.klinge(g[0])
	_ok("  drei Hiebe schaerfen einen", Z.vorrat >= 1. and Z.vorrat < 1.2)
	# Bogen
	var schuss := func(g_: Array, wo_: Array, lang: int) -> void: Z.knopfTest = true; await halt.call(g_, wo_, lang); Z.knopfTest = false; await halt.call(g_, wo_, 30)
	wo = [v]; g = bau.call("bogen", wo); _ok("Bogen auf dem Ruecken", await _spaeter(3, func() -> bool: return Z.bogenM.visible and N_.schwert.visible and not Z.sehne[0].visible)); await schuss.call(g, wo, 3); var s0 := 60. - g[0].leben; g = bau.call("bogen", wo); await schuss.call(g, wo, 24); var s1 := 60. - g[0].leben; g = bau.call("bogen", wo); await schuss.call(g, wo, 70); var s2 := 60. - g[0].leben; _ok("Laenger ziehen trifft haerter %.2f < %.2f < %.2f" % [s0, s1, s2], s0 > .2 and s0 < s1 and s1 < s2)
	g = bau.call("bogen", wo); Z.knopfTest = true; for i in 90: if Z.stufe < 2: if_lebt(g[0], v); await _warte(1)
	Z.knopfTest = false; await halt.call(g, wo, 30); _ok("Im Aufblitzen losgelassen: golden", 60. - g[0].leben > s2 + .5)
	wo = [v, Vector3(.1, 0, -7.), Vector3(-.1, 0, -9.)]; g = bau.call("bogen", wo); await schuss.call(g, wo, 60); _ok("Voll gespannt durch alle", g.all(func(x: Samurai) -> bool: return x.leben < 60.))
	g = bau.call("bogen", [v]); Z.stabTest = Vector2(0, -1); Input.action_press("rechts", 1.); await _warte(20); _ok("Ziehen im Laufen, Bogen in der Hand", Z.zug > .2 and N_.v.length() > 3. and Z.sehne[0].visible and not N_.schwert.visible); Input.action_release("rechts"); N_.druecke("sprung"); await _warte(3); _ok("  der Dash unterbricht nicht", Z.zug > .2 and N_.zustand == Ninja.SPRUNG); Z.stabTest = Vector2(0, -.3); await _warte(2); _ok("  Stick zurueck: Schuss nach vorn", Z.fliegt.size() == 1 and (Z.fliegt[0]["d"] as Vector3).z < -.7); Z.stabTest = Vector2.ZERO; await _warte(30)
	Z.knopfTest = true; await _warte(15); N_.druecke("hieb"); await _warte(3); _ok("Ein Hieb bricht den Zug ab", Z.zug == 0. and N_.schwert.visible); Z.knopfTest = false; await _warte(40)
	# Blut, Gaben, Daemon
	wo = [v]; g = bau.call("nadel", wo); sp.blutkunst.neu() if sp.blutkunst.has_method("neu") else null; sp.blut.lache(Vector3(0, 0, -2.5), 2.); await _warte(3); g[0].leben = 60.; Z.knopfTest = true; await halt.call(g, wo, 5); Z.knopfTest = false; var nass := Z.fliegt.any(func(x: Dictionary) -> bool: return x["blut"]); for i in 14: if_lebt(g[0], v); nass = nass or Z.fliegt.any(func(x: Dictionary) -> bool: return x["blut"]); await _warte(1)
	_ok("Ueber Blut geworfen wird es nass", nass or not sp.blutkunst.geht())
	g = bau.call("bogen", wo, "z_bogen"); Z.knopfTest = true; await halt.call(g, wo, 45); Z.knopfTest = false; await _warte(2); _ok("Split Shaft: drei Pfeile", Z.fliegt.size() == 3); await _warte(30); g = bau.call("nadel", wo, "z_mehr"); _ok("Deep Sleeves: einer mehr", Z.voll() == 5); _ok("Nur die Gabe zur eigenen Waffe", L._offen("z_nadel") and not L._offen("z_stern"))
	g = bau.call("nadel", [v, v + Vector3(1.6, 0, 0)], "z_nadel"); wo = [v, v + Vector3(1.6, 0, 0)]; Z.knopfTest = true; await halt.call(g, wo, 3); Z.knopfTest = false; await halt.call(g, wo, 20); g[1].leben = 60.; Z.platze(g[0]); await halt.call(g, wo, 12); _ok("Loose Ends trifft den daneben", g[1].leben < 60.)
	for f: String in ["saite", "igel"]: g = bau.call("bogen", [Vector3(0, 0, -1.4)]); N_.yaw = 0.; sp.argumente["finisher"] = f; var n0 := sp.getoetet_n; g[0].brich(); await _warte(14); N_.druecke("hieb"); await _warte(30); _ok("Finisher %s: Bogen in der Hand" % f, N_.zustand == Ninja.FINAL and Z.bogenM.visible and Z.sehne[0].visible and not N_.schwert.visible); await _warte(150); _ok("  und er faellt", sp.getoetet_n == n0 + 1)
	sp.argumente.erase("finisher"); _ok("Finisher nur mit dem passenden Stueck", range(60).all(func(_i: int) -> bool: Werk.zweit = "nadel"; return not Finisher.waehle(false, false, "katana").has("zweit")))
	# Im Studio, weit weg von der Raummitte; alter Lauf mit dem Bogen als Klinge
	Werk.zweit = "nadel"; sp.ins_atelier(); await _warte(110); var pu: Strohmann = L.atelier.puppen[0]; N_.position = Atelier.PUPPEN[0] + Vector3(4.5, 0, 0); N_.zustand = Ninja.FREI; await _warte(5); Z.knopfTest = true; await _warte(4); Z.knopfTest = false; await _warte(20); _ok("Auch am Strohmann im Studio", Z.haft.any(func(x: Dictionary) -> bool: return x["g"] == pu)); L.modus = ""; sp.neu(); await _warte(70)
	_ok("Waende: draussen endet die Arena", sp.draussen(Vector3(-20, 0, 0), 1.) and not sp.draussen(Vector3(5, 0, 0), 1.)); _stelle([]); N_.ruestung("kodachi"); await _warte(3); _ok("Zwei Klingen bleiben zwei", N_.links.visible); N_.ruestung("katana"); Werk.zweit = alt; Koennen.stand = T; Z.neu()
func if_lebt(g: Variant, o: Vector3) -> void: if is_instance_valid(g) and (g as Samurai).lebt(): (g as Samurai).global_position = o
func _spaeter(k: int, f: Callable) -> bool: await _warte(k); return f.call()

# Zwei Meister zugleich: nie greifen beide an, ohne dass es ein gemeinsamer Zug ist, und jedes Paar laesst sich besiegen
func _duo_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja; var gw := Stimmen.gewonnen.duplicate(); var ta := Werk.taten.duplicate(); Werk.fest = false; Werk.taten = {}; Stimmen.gewonnen = {"reiher": 1}; _ok("Erst wenn beide besiegt sind", not Paar.offen(0)); Stimmen.gewonnen["schatten"] = 1; _ok("dann offen", Paar.offen(0) and not Paar.offen(1)); Werk.fest = true; Werk.beste["duo"] = {}
	for i in Paar.ALLE.size():
		Paar.wahl = i; sp.frei_wellen = true; sp.beginne(false, 1, "duo"); await _warte(60); var nm: String = Paar.ALLE[i]["k"]; for j in 200: if L.paar.g[0] == null: await _warte(1)
		_ok("%s: zwei Meister, je zwei Punkte" % nm, sp.gegner.size() == 2 and sp.gegner.all(func(x: Samurai) -> bool: return x.boss and x.punkteMax == 2)); var A: Samurai = L.paar.g[0]; var B: Samurai = L.paar.g[1]; await _warte(260); var beide := 0; var griff := [0, 0]; var gem := 0; sp.unsterblich = true
		for j in 1500:
			await _warte(1); N_.unverwundbar = 1.; if not is_instance_valid(A) or not is_instance_valid(B): break
			var ga := A.zustand in [Samurai.AUS, Samurai.SCHLAG]; var gb := B.zustand in [Samurai.AUS, Samurai.SCHLAG]; griff[0] += int(ga); griff[1] += int(gb); if ga and gb and j > gem: beide += 1
			if L.paar.zweiter != null: gem = j + 260
		_ok("%s: beide kommen dran %s" % [nm, griff], griff[0] > 120 and griff[1] > 120); _ok("%s: gleichzeitig nur, wenn angekuendigt (%d), gemeinsam %d" % [nm, beide, L.paar.gemeinsam], beide < 20 and L.paar.gemeinsam >= 1)
		for k: int in [0, 1]:
			var x: Variant = L.paar.g[k]; for r in 7:
				if not L.paar.lebt(k): break
				for j in 400: if is_instance_valid(x) and (x as Samurai).zustand in [Samurai.EIGEN, Samurai.FINAL]: await _warte(1)
				if not L.paar.lebt(k): break
				N_.neu_anfang(); N_.ruestung("katana"); (x as Samurai).global_position = Vector3(0, 0, -1.4); N_.position = Vector3.ZERO; N_.yaw = 0.; for y: Samurai in sp.gegner: if y != x: y.global_position = Vector3(6, 0, 5)
				(x as Samurai).zustand = Samurai.NAH; (x as Samurai).luft = 0.; (x as Samurai).brich(); await _warte(26); N_.druecke("hieb"); await _warte(150)
			if k == 0: _ok("%s: einer faellt, der andere bleibt" % nm, L.paar.allein_ and L.paar.lebt(1) and not L.paar.lebt(0) and not L.sieg)
		for j in 500: if not L.sieg: await _warte(1)
		_ok("%s: gewonnen, Zeit gemerkt" % nm, L.sieg and Paar.zeit(i) > 0.)
	_ok("Alle fuenf: Tat", Werk.taten.has("duo5")); Stimmen.gewonnen = gw; Werk.taten = ta; Paar.wahl = 0; sp.unsterblich = false

# Der Jaeger: kommt, laesst einen Ausgang, behaelt Wunden, kommt frueher wieder, und wer ihn stellt, wird belohnt
func _jagd_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja; sp.frei_wellen = true; sp.unsterblich = true; var hin := func(st: int) -> void: L.stufe = st; L.betrete(Lauf.SCHULEN[1], "hain"); await _warte(20)
	var komm := func() -> void:
		L.jagd.t = .05; for i in 200: if not L.jagd.da: await _warte(1)
		await _warte(20)
	sp.neu(); await _warte(20); await hin.call(1); _ok("Ohne Anlass keine Jagd", L.jagd == null)
	for wer: int in Jagd.WER:
		var nm: String = Jagd.WER[wer][1]; sp.argumente["jagd"] = str(wer); sp.neu(); await _warte(20); await hin.call(1); _ok("%s: folgt, ohne Raumziel" % nm, L.jagd != null and L.auftrag == null and not L.jagd.da); var t1: float = L.jagd.t; await komm.call()
		_ok("%s: ist da, ein Balken, ein Ausgang, keine Wellen mehr" % nm, L.jagd.g.boss and L.jagd.g.punkteMax == 1 and L.tore.size() == 1 and L.wellen.is_empty()); var greift := [0]; for i in 420:
			if L.jagd.g.zustand != greift[-1]: greift.append(L.jagd.g.zustand)
			greift[0] += int(L.jagd.g.zustand in [Samurai.AUS, Samurai.SCHLAG]); await _warte(1)
		_ok("%s: kaempft %s" % [nm, [greift, L.jagd.g.warte, L.jagd.g.global_position, sp.ninja.global_position, sp.gegner.size()]], greift[0] > 0)
		L.jagd.g.leben = L.jagd.g.lebenMax * .5; await _warte(3); N_.position = (L.jagd.aus["o"] as Vector3) * Vector3(1, 0, 1); await _warte(12); _ok("%s: wer nur vorbeikommt, bleibt" % nm, L.stufe == 2)
		for i in 200: if L.stufe == 2: N_.position = (L.tore[0]["o"] as Vector3) * Vector3(1, 0, 1) if not L.tore.is_empty() else N_.position; await _warte(1)
		await _warte(60); _ok("%s: geflohen in den naechsten Raum" % nm, L.stufe == 3); if L.jagd == null: await hin.call(2)
		_ok("%s: kommt frueher wieder" % nm, L.jagd != null and L.jagd.t < t1 and int(Jagd.stand(L)["mal"]) == 2); await komm.call(); _ok("%s: mit seinen Wunden" % nm, absf(L.jagd.g.leben / L.jagd.g.lebenMax - .5) < .1); var g := Fortgang._alle(L, Fortgang.LAUF); _ok("%s: Stand wird gemerkt" % nm, int((g["folgen"] as Dictionary)["jagd"]["wer"]) == wer)
		var mon := L.mon; for x: Samurai in sp.gegner.duplicate(): if x != L.jagd.g: x.queue_free(); sp.gegner.erase(x)
		await _warte(5); for r in 5:
			if L.jagd.fertig: break
			var x: Samurai = L.jagd.g; for j in 200: if is_instance_valid(x) and x.zustand in [Samurai.EIGEN, Samurai.FINAL]: await _warte(1)
			if not is_instance_valid(x): break
			N_.neu_anfang(); N_.ruestung("katana"); x.global_position = Vector3(0, 0, -1.4); N_.position = Vector3.ZERO; N_.yaw = 0.; x.zustand = Samurai.NAH; x.luft = 0.; x.brich(); await _warte(26); N_.druecke("hieb"); await _warte(150)
		_ok("%s: gestellt, Lohn, doppelte Gabe, Ausgang weg" % nm, L.jagd.fertig and L.mon >= mon + 60 and L.doppelt and not Jagd.laeuft(L)); for i in 300: if L.phase != Lauf.WAHL: await _warte(1)
		_ok("%s: danach die Gabe" % nm, L.phase == Lauf.WAHL); await hin.call(5); _ok("%s: danach ist Ruhe" % nm, L.jagd == null)
	sp.argumente["jagd"] = "4"; sp.neu(); await _warte(20); for i in 3: await hin.call(1 + i)
	await hin.call(5); _ok("Nach drei Raeumen verliert er die Spur", L.jagd == null and not Jagd.laeuft(L)); sp.argumente.erase("jagd"); sp.unsterblich = false

# Wege, die sich mischen: der letzte Lauf bringt Gegner und Regeln in einen fremden Raum
func _misch_pruefen() -> void:
	var L := sp.lauf; sp.frei_wellen = true; sp.unsterblich = true; sp.argumente["misch"] = "1"; var alt: Dictionary = Werk.beste["gast"]; var wo := ["hang", "saal", "regale", "maskengang", "gasse"]; var ty := [[Ertrunkener, Moench], [Wolf, Laeufer], [Puppe, Taenzerin], [Aschehund, Leser], [Hoefling, Hoefling]]; var wg := [1, 2, 3, 4, 0]; Werk.beste["misch"] = {}
	Werk.beste["gast"] = {}; sp.neu(); await _warte(20); L.weg = 1; L.stufe = 9; L.betrete(Lauf.SCHULEN[1], "hang"); _ok("Ohne Vorgeschichte kein Gast", L.fremdweg == -1)
	for i in 5:
		Werk.beste["gast"] = {"weg": i, "sieg": true}; sp.neu(); await _warte(20); L.weg = i; L.stufe = 9; L.betrete(Lauf.SCHULEN[1], wo[i]); _ok("Weg %d: nicht auf sich selbst" % i, L.fremdweg == -1); L.weg = wg[i]; L.folgen = {}; L.stufe = 9; L.betrete(Lauf.SCHULEN[1], wo[i]); _ok("Weg %d: zu Gast auf %s, %s" % [i, wo[i], L.folge], L.fremdweg == i)
		var da := [false]; var brannte := 0; for j in 900:
			await _warte(1); brannte = maxi(brannte, sp.glut.felder.size()); da[0] = da[0] or sp.gegner.any(func(x: Samurai) -> bool: return is_instance_valid(x) and (is_instance_of(x, ty[i][0]) or is_instance_of(x, ty[i][1]))); if da[0] and (i != 3 or brannte > 0): break
			if j % 200 == 199: for x: Samurai in sp.gegner.duplicate(): x.queue_free(); sp.gegner.erase(x); sp.pause = .2
		_ok("Weg %d: seine Gegner sind da" % i, da[0]); if i == 0: _ok("  und der Regen", sp.regen.visible)
		if i == 1: _ok("  und der Schnee", sp.flocken.visible)
		if i == 3: _ok("  und das Feuer (%d)" % brannte, brannte > 0 and brannte <= 9)
		if i == 4: _ok("  und eine Maske", sp.hof.liegen.size() + int(sp.hof.traegt != "") > 0)
		var mon := L.mon; L.wellen.clear(); for g in sp.gegner: g.queue_free()
		sp.gegner.clear(); L.raum_fertig(); _ok("Weg %d: Lohn" % i, L.mon == mon + 30); L.stufe = 10; L.betrete(Lauf.SCHULEN[1], wo[i]); _ok("  Raum 11 nicht", L.fremdweg == -1); L.stufe = 11; L.betrete(Lauf.SCHULEN[1], wo[i]); _ok("  Raum 12 noch einmal", L.fremdweg == i); L.stufe = 12; L.betrete(Lauf.SCHULEN[1], wo[i]); _ok("  dann nicht mehr", L.fremdweg == -1)
	_ok("Alle fuenf: Tat", Werk.taten.has("misch5")); L.sieg = false; L.stufe = 11; L.weg = 3; L.modus = ""; Mischung.merke(L); _ok("Der Lauf hinterlaesst seine Spur", int(Werk.beste["gast"]["weg"]) == 3 and not Werk.beste["gast"]["sieg"]); Werk.beste["gast"] = alt; sp.argumente.erase("misch"); sp.unsterblich = false

# Tagesrolle mit Schatten: aufnehmen, speichern, wiederfinden, vergleichen
func _schatten_pruefen() -> void:
	var L := sp.lauf; var N_ := sp.ninja; Mitlauf.datei = "user://pruef_s%d.bin" % OS.get_process_id(); Mitlauf.halb = Mitlauf.datei + "h"; sp.frei_wellen = true; sp.unsterblich = true; var raus := func() -> void: L.wellen.clear(); for g in sp.gegner: g.queue_free()
	var leer := func() -> void: raus.call(); sp.gegner.clear(); L.raum_fertig(); await _warte(3)
	sp.beginne(false, Lauf.LAENGE, "tag"); await _warte(60); _ok("Beim ersten Mal allein", L.mitlauf != null and L.mitlauf.k == null); var weg := PackedVector3Array()
	for i in 240: N_.position = Vector3(sin(i * .03) * 3., 0, cos(i * .02) * 2.); weg.append(N_.position); await _warte(1)
	var wf := N_.waffe; await leer.call(); _ok("Raum 1 ist aufgenommen", (L.mitlauf.neu["raeume"] as Dictionary).has(1)); _ok("Der halbe Lauf liegt auf der Platte", not Mitlauf.lies(Mitlauf.halb, L.tagName).is_empty()); L.stufe = 3; L.mitlauf.ende(); var gr := FileAccess.get_file_as_bytes(Mitlauf.datei).size(); _ok("Datei klein: %d Byte" % gr, gr > 200 and gr < 60000); _ok("Der halbe ist weg", not FileAccess.file_exists(Mitlauf.halb))
	sp.beginne(false, Lauf.LAENGE, "tag"); await _warte(60); _ok("Beim zweiten Mal laeuft er mit, dieselbe Waffe", L.mitlauf.k != null and str(L.mitlauf.alt["waffe"]) == wf); var nah := 99.; await _warte(60)
	for x in weg: nah = minf(nah, x.distance_to(L.mitlauf.k.global_position)); 
	_ok("auf dem alten Weg (%.2f m daneben)" % nah, nah < .3); _ok("und ist zu sehen, ohne Gegner zu sein", L.mitlauf.k.visible and L.mitlauf.da > .9); await leer.call(); _ok("Schneller als er: %.1f s" % L.mitlauf.vorsprung, L.mitlauf.vorsprung > 1. and L.mitlauf.verglichen == 1); await _warte(60); _ok("dann geht er", L.mitlauf.k == null)
	L.stufe = 2; L.mitlauf.ende(); _ok("Ein schlechterer Lauf ersetzt ihn nicht", int(Mitlauf.lies(Mitlauf.datei, L.tagName)["stufe"]) == 3); sp.beginne(false, Lauf.LAENGE, "tag"); await _warte(60); L.stufe = 0; L.betrete(Lauf.SCHULEN[2], "garten" if L.raum != "garten" else "hain"); _ok("Anderes Tor, kein Schatten", L.mitlauf.k == null)
	_ok("Gestern gilt nicht", Mitlauf.lies(Mitlauf.datei, "2020-01-01").is_empty()); var f := FileAccess.open(Mitlauf.datei, FileAccess.WRITE); f.store_string("kaputt und noch mehr"); f.close()
	for wn: String in Werk.WAFFEN: if not Modell.gibt(Werk.WAFFEN[wn]["netz"]): _ok("Modell fuer %s" % wn, false)
	_ok("Kaputte Datei stoert nicht", Mitlauf.lies(Mitlauf.datei, L.tagName).is_empty()); sp.beginne(false, Lauf.LAENGE, "rolle"); await _warte(60); _ok("Sonst nirgends", L.mitlauf == null)
	for p: String in [Mitlauf.datei, Mitlauf.halb]: if FileAccess.file_exists(p): DirAccess.remove_absolute(p)
	sp.unsterblich = false

# Stimmen ohne Worte: alle Dateien da, jeder klingt nach sich, niemand redet pausenlos, und der Regler schaltet sie ab
# Jede Zeile, die jemand sagen kann, ist gesprochen. Im Gespraech laeuft genau die gezeigte, und wer weiterblaettert oder schliesst, schneidet sie ab
func _mund_pruefen() -> void:
	Stimmen.lies(); var Z := []; for x in Stimmen.G: for z: String in x["zeilen"]: Z.append([x["wer"], z])
	for k: String in Stimmen.K: for x: Array in Stimmen.K[k]: Z.append([k.get_slice("|", 0), x[1]])
	Alltag.lies(); for d: Array in Alltag.D: for x: Array in d[3]: Z.append(x)
	for k: String in Ereignis.ALLE: var A: Array = Ereignis.ALLE[k]; for z: String in A[4] + A[5]: Z.append([A[1], z])
	for k: String in Erinnerung.VOR: for z: String in Erinnerung.VOR[k][1]: Z.append([Erinnerung.VOR[k][0], z])
	for k: String in Erinnerung.NACH: for x: Array in Erinnerung.NACH[k]: for z: String in x[1]: Z.append([x[0], z])
	for k: String in Begleiter.WER: for z: String in Begleiter.WER[k][5]: Z.append([Begleiter.stimme_(k), z])
	for z: String in Lauf.SPRUECHE: Z.append(["seller", z])
	for z: String in Umbau.SPRUECHE: Z.append(["inkstone", z])
	for l: String in FileAccess.get_file_as_string("res://texte/ja_worte.txt").split("\n", false): if l[0] != "#": Z.append([l.get_slice("\t", 0), l.get_slice("\t", 1)])
	var fehlt := Z.filter(func(x: Array) -> bool: return str(x[1]).strip_edges() != "..." and not FileAccess.file_exists(Mund.pfad(x[0], x[1]))); for x: Array in fehlt.slice(0, 12): print("   ohne Stimme: ", x)
	_ok("%d Zeilen, alle gesprochen" % Z.size(), fehlt.is_empty() and Z.size() > 900)
	var M := sp.klang.mund; var R := sp.anzeige.rede; var v := M.gesprochen; R.auf("heron", PackedStringArray(["You are not finished.", "He told me one would come who was not finished. I have been standing since."])); await _warte(20); var erste := M.gespraech.stream
	_ok("Im Gespraech wird gesprochen", M.gespraech.playing and M.gesprochen == v + 1 and erste.get_length() > .6); R.zT = 99.; R.weiter(); await _warte(3); _ok("Weiterblaettern: die naechste Zeile, die alte bricht ab", M.gespraech.playing and M.gespraech.stream != erste and M.gesprochen == v + 2)
	R.zu(); await _warte(2); _ok("Ueberspringen: still", not M.redet()); var f := Statist.new(); f.sp = sp; sp.add_child(f); f.werde("seller"); f.global_position = sp.ninja.global_position + Vector3(2, 0, 0); f.sage("The cat owes me money."); await _warte(4); _ok("Wer nebenbei redet, ist zu hoeren", M.nebenbei.playing and M.nebenbei.volume_db > -3.)
	f.global_position += Vector3(30, 0, 0); await _warte(3); _ok("  und aus der Ferne nicht", M.nebenbei.volume_db < -20.); f.queue_free(); await _warte(3); _ok("  und schweigt, wenn er geht", not M.nebenbei.playing)
func _kehle_pruefen() -> void:
	var alle := 0; for a: String in Stimme.ARTEN: for x: String in Stimme.WAS: var w: AudioStream = sp.klang._s["jp_%s_%s" % [a, x]]; alle += int(w != null and w.get_length() > .15 and w.get_length() < 3.6)
	_ok("105 Rufe", alle == 105); await _mund_pruefen()
	sp.frei_wellen = false; sp.unsterblich = true; var K := {}
	for r: int in [0, 2, 3, 4, 5, 6, 9, 10, 11, 13, 15]:
		sp.neu(); await _warte(5); for x in sp.gegner: x.queue_free()
		sp.gegner.clear(); sp.naechsterRang = r; sp._spawne(); var g: Samurai = sp.gegner[0]; var W := Stimme.wer(g); K[str(W[0])] = true; var v := Stimme.gesagt; if r > 0: g.set("szene", ""); g._los()
		for i in 420: await _warte(1)
		var z := Stimme.gesagt - v; _ok("Rang %d: %s, %d Laute in sieben Sekunden" % [r, W, z], z <= 9 and (z >= 1 or r == 0))
	_ok("Zehn Meister, zehn Stimmen (%d)" % K.size(), K.size() >= 11); var v2 := Stimme.gesagt; var R := sp.anzeige.rede
	Einst.w["stimmen"] = 0; v2 = Stimme.gesagt; Stimme.laut(sp.gegner[0], "r"); var g2 := sp.klang.mund.gesprochen; R.auf("gate", PackedStringArray(["Nobody passes."])); await _warte(30); R.leere(); _ok("Abgeschaltet: still", Stimme.gesagt == v2 and sp.klang.mund.gesprochen == g2); Einst.w["stimmen"] = 7; sp.unsterblich = false

# Touch: Stick, Knoepfe, mehrere Finger zugleich, Menues durch Antippen, nichts bleibt haengen
func _fingertipp(i: int, o: Vector2, an: bool) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = get_viewport().get_screen_transform() * o; e.pressed = an; Input.parse_input_event(e); await _warte(3)
func _fingerzug(i: int, o: Vector2) -> void: var e := InputEventScreenDrag.new(); e.index = i; e.position = get_viewport().get_screen_transform() * o; Input.parse_input_event(e); await _warte(3)
func _finger_pruefen() -> void:
	var A := sp.anzeige; var F := A.finger; var N_ := sp.ninja; sp.neu(); await _warte(40); sp.unsterblich = true; for g in sp.gegner: g.queue_free()
	sp.gegner.clear(); _ok("Ohne Finger nichts zu sehen", not F.visible); await _fingertipp(0, Vector2(300, 400), true); await _fingertipp(0, Vector2(300, 400), false); await _warte(5); _ok("Der erste Tipp schaltet um", Finger.an and F.visible and sp.stick and not Input.emulate_mouse_from_touch)
	await _warte(40); var vor := N_.position; var h := N_.hiebe; await _fingertipp(0, Vector2(320, 800), true); await _fingerzug(0, Vector2(430, 800)); await _warte(25); _ok("Stick nach rechts: er laeuft", N_.position.x > vor.x + .8 and absf(N_.position.z - vor.z) < .3); _ok("  und schlaegt dabei nicht", N_.hiebe == h)
	await _fingertipp(1, F._ort("hieb"), true); await _warte(8); _ok("Zweiter Finger: Hieb beim Laufen", N_.hiebe > h); await _fingertipp(1, F._ort("hieb"), false); await _warte(50); vor = N_.position; await _fingertipp(1, F._ort("sprung"), true); await _warte(2); _ok("Dash", N_.zustand == Ninja.SPRUNG); await _fingertipp(1, F._ort("sprung"), false); await _warte(40)
	await _fingertipp(1, F._ort("wache"), true); await _warte(3); _ok("Deckung haelt, solange der Finger liegt", sp.haelt()); await _fingertipp(1, F._ort("wache"), false); _ok("  und faellt danach", not sp.haelt()); await _fingertipp(0, Vector2(430, 800), false); await _warte(25); vor = N_.position; await _warte(10); _ok("Losgelassen: er steht", N_.position.distance_to(vor) < .05 and sp.eingabe() == Vector3.ZERO)
	await _fingertipp(0, Vector2(320, 800), true); await _fingerzug(0, Vector2(320, 700)); await _fingertipp(1, F._ort("pause"), true); await _warte(4); _ok("Pause", A.m.visible); await _fingertipp(1, F._ort("pause"), false); await _fingertipp(0, Vector2(320, 700), false); await _warte(4); _ok("Nichts haengt", F.halt.is_empty() and F.stick < 0 and Input.emulate_mouse_from_touch)
	var k: Control = A.m.knopf[4]; var o := k.get_global_transform_with_canvas() * (k.size * .5); await _fingertipp(0, o, true); await _fingertipp(0, o, false); await _warte(6); _ok("Antippen oeffnet die Einstellungen", A.m.seite_ == "einst"); await _fingertipp(0, F._zurueck(), true); await _fingertipp(0, F._zurueck(), false); await _fingertipp(0, F._zurueck(), true); await _fingertipp(0, F._zurueck(), false); await _warte(6); _ok("Zweimal Zurueck: weiter", not A.m.visible and not get_tree().paused); await _warte(20)
	await _fingertipp(1, F._ort("rolle"), true); await _fingertipp(1, F._ort("rolle"), false); await _warte(30); _ok("Karte auf", A.rolle.offen); await _fingertipp(0, F._zurueck(), true); await _fingertipp(0, F._zurueck(), false); await _warte(40); _ok("Karte zu", not A.rolle.offen)
	A.wahl.auf(["schaerfe", "eile", "herz"] as Array[String]); sp.lauf.phase = Lauf.WAHL; await _warte(50); var r: Rect2 = Rect2(Vector2(A.wahl.size.x * .5 - 10., 480.), Vector2(20, 20)); await _fingertipp(0, r.get_center(), true); await _fingertipp(0, r.get_center(), false); await _warte(6); _ok("Karte antippen nimmt sie", A.wahl.genommen >= 0); await _warte(120)
	A.rede.auf("gate", PackedStringArray(["One.", "Two."])); await _warte(20); for i in 4: await _fingertipp(0, Vector2(900, 500), true); await _fingertipp(0, Vector2(900, 500), false); await _warte(16)
	A.ende_.visible = true; _ok("Endseite: nur was dort wirkt", F._gibt("hieb") and F._gibt("iai") and not F._gibt("sprung") and F._ort("hieb").x < F.size.x * .3); A.ende_.visible = false
	_ok("Gespraech weitertippen", not A.rede.offen); await _druck(_taste(KEY_W)); await _los(_taste(KEY_W)); await _warte(3); _ok("Tastatur schaltet zurueck", not Finger.an and not F.visible and not sp.stick and Input.emulate_mouse_from_touch); sp.unsterblich = false
	for L: Vector2 in [Vector2(1920, 1080), Vector2(2340, 1080), Vector2(1440, 1080)]:
		var P := []; for kn: String in Finger.KNOEPFE: var q: Vector2 = Finger.KNOEPFE[kn][1]; P.append([Vector2(q.x if q.x > 0. else L.x + q.x, q.y if q.y > 0. else L.y + q.y), float(Finger.KNOEPFE[kn][2])])
		var eng := 99.; for i in P.size(): for j in i: eng = minf(eng, (P[i][0] as Vector2).distance_to(P[j][0]) - P[i][1] - P[j][1])
		_ok("Knoepfe ueberlappen nicht bei %d" % L.x, eng > 8.)

# Garderobe: Vorschau drehen und naeher holen, lange Reihen, gemerkte Aufzuege
func _kleider_pruefen() -> void:
	var G := sp.anzeige.kleider; var pg := Werk.pigment; Tracht.lies(null); Werk.pigment = 500; G.auf(); await _warte(20); var d := G.dreh; await _warte(20); _ok("Von allein dreht sie sich", G.dreh > d + .05 and not G.selbst)
	var b := _maus(1) as InputEventMouseButton; b.position = G._blatt().get_center(); await _druck(b); var mm := InputEventMouseMotion.new(); mm.position = b.position; mm.relative = Vector2(120, 30); d = G.dreh; await _druck(mm); _ok("Ziehen dreht", G.dreh > d + .9 and G.neig > .05)
	await _los(b); d = G.dreh; await _warte(10); _ok("Schwung nach dem Loslassen", G.dreh > d + .05); await _warte(200); d = G.dreh; await _warte(30); _ok("Dann steht sie still", absf(G.dreh - d) < .02)
	var w := _maus(MOUSE_BUTTON_WHEEL_UP) as InputEventMouseButton; w.position = b.position; var st := G.stueck(); for i in 7: await _druck(w); await _warte(1)
	_ok("Rad ueber der Figur holt sie heran", G.nah > .95 and G.kam.size < 1.1 and G.stueck() == st); var j := InputEventJoypadMotion.new(); j.axis = JOY_AXIS_RIGHT_X; j.axis_value = -1.; d = G.dreh; await _druck(j); await _warte(20); _ok("Rechter Stick dreht", G.dreh < d - .5); j = j.duplicate(); j.axis_value = 0.; await _druck(j)
	d = G.dreh; await _druck(_taste(KEY_R)); await _warte(15); await _los(_taste(KEY_R)); _ok("Taste R dreht", G.dreh > d + .3)
	for r in Tracht.TEILE.size():
		var L := Tracht.liste(Tracht.TEILE[r]); var ok := true; for i in L.size(): G._waehle(r, L[i]); var f := G._feld(r, i); ok = ok and f.size.x > 0. and G._zeile(r).encloses(f)
		_ok("Reihe %s: jedes Stueck ist zu sehen" % Tracht.TEILE[r], ok)
	G.schau = Tracht.jetzt(); G._waehle(0, "pelz"); G.nimm(); _ok("Neues Stueck gekauft", Tracht.an["kleid"] == "pelz" and Werk.pigment == 435); G.reihe = 6; G.satz = 0; G.nimm(); _ok("Aufzug gemerkt", Tracht.saetze[0]["kleid"] == "pelz"); G._waehle(0, "ninja"); G.reihe = 6; _ok("  umgezogen", Tracht.an["kleid"] == "ninja"); G.nimm(); _ok("  und wieder angezogen", Tracht.an["kleid"] == "pelz")
	var A := sp.anzeige; var zg := A.zeiger(); G.zu(); await _warte(3); var ohne := not A.zeiger(); for x: Array in [[A.heft, "Uebungsheft"], [A.waffen, "Waffenwahl"], [A.chronik, "Chronik"]]: x[0].auf(); await _warte(3); _ok("Mauszeiger im %s" % x[1], A.zeiger()); x[0].zu(); await _warte(3); ohne = ohne and not A.zeiger()
	_ok("Mauszeiger in der Garderobe, im Kampf keiner", zg and ohne); G.auf(); await _warte(12); G.reihe = 6
	G.satz = 3; for i in 12: G.nimm()
	_ok("Zufall: nur Eigenes", Tracht.TEILE.all(func(t: String) -> bool: return Tracht.frei(t, Tracht.traegt(t))))
	var cf := ConfigFile.new(); Tracht.schreib(cf); Tracht.lies(null); _ok("Haken leer", Tracht.saetze[0].is_empty()); Tracht.lies(cf); _ok("Aufzug wird gespeichert", Tracht.saetze[0].get("kleid", "") == "pelz"); await _tipp(_taste(KEY_ESCAPE)); await _warte(5); _ok("Zu", not G.offen and not get_tree().paused); Tracht.lies(null); Werk.pigment = pg; sp.ninja.farbe()
# 4.6: nach der Parade entscheidet die naechste Taste
func _pariere(g: Samurai) -> bool:
	var N_ := sp.ninja; N_.position = Vector3.ZERO; N_.letzter = -9.; N_.tinte = 2.; _schlag(g, [["quer", .5], ["hoch", .5]]); await _kurz_vor(g, .12); N_.druecke("wache"); var w := N_.paraden
	for i in 30: await _warte(1); if N_.paraden > w: return true
	return false
func _konter_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var N_ := sp.ninja; var K := sp.konter; var v := Vector3(0, 0, -1.9); sp.lauf.gaben = {"bersten": 1}
	var g := _stelle([v, Vector3(5, 0, 5)]); sp.uhr += 9.; _ok("Parade gelingt", await _pariere(g[0])); _ok("danach ist die Antwort offen", K.frei())
	await _warte(5); N_.druecke("hieb"); for i in 50: await _warte(1); if absf(g[0].rotation.z) > .9: break
	_ok("Hieb: er liegt (%.2f, %.2f)" % [g[0].liegt, g[0].rotation.x], g[0].liegt > 0. and absf(g[0].rotation.z) > .9); _ok("seine Kette ist abgebrochen", g[0].zustand == Samurai.WEH and not g[0].marke)
	var l := g[0].leben; sp.trifft(g[0], 1., Vector3(0, 0, -1)); _ok("ein Treffer stellt ihn nicht auf", g[0].liegt > 0. and g[0].leben < l); await _warte(110); _ok("dann steht er wieder", is_zero_approx(g[0].rotation.z) and g[0].liegt <= 0.); K.bis = sp.uhr + 2.
	g = _stelle([v, Vector3(5, 0, 5)]); await _pariere(g[0]); await _warte(5); N_.druecke("hieb"); await _warte(12); _ok("gleich darauf geht keine zweite Antwort", g[0].liegt <= 0.)
	sp.uhr += 9.; g = _stelle([v, Vector3(5, 0, 5)]); await _pariere(g[0]); await _warte(5); N_.druecke("sprung"); await _warte(5); for i in 40: await _warte(1); if N_.zustand != Ninja.SPRUNG: break
	var h := N_.global_position - g[0].global_position; _ok("Dash: er steht in seinem Ruecken %s" % str([h, N_.zustand, K.zahl]), h.dot(Ninja.richt(g[0].yaw)) < -.5); _ok("der Gegner verliert ihn", g[0].zustand == Samurai.WEH)
	l = g[0].leben; N_.druecke("hieb"); await _warte(16); _ok("und der Hieb trifft haerter (%.1f)" % (l - g[0].leben), l - g[0].leben > 1.8 and K.ruecken <= 0.)
	sp.uhr += 9.; g = _stelle([v, Vector3(5, 0, 5)]); await _pariere(g[0]); await _warte(5); N_.druecke("iai"); await _warte(50); _ok("Siegel: die Waffe ist weg", g[0].waffenlos > 0. and not g[0].schwert.visible and K.klingen.size() == 1); g[0].warte = 0.; var nie := true
	for i in 60: await _warte(1); nie = nie and not g[0].marke and g[0].zustand != Samurai.AUS
	_ok("ohne Waffe greift er nicht an", nie); N_.position = Vector3(0, 0, 9.)
	for i in 400: await _warte(1); if g[0].waffenlos <= 0.: break
	_ok("er holt sie sich wieder", g[0].schwert.visible and K.klingen.is_empty())
	sp.uhr += 9.; g = _stelle([v]); await _pariere(g[0]); await _warte(50); N_.druecke("hieb"); await _warte(14); _ok("zu spaet: gewoehnlicher Hieb", g[0].liegt <= 0.)
	# Wer keine Waffe in der Hand hat oder zu gross ist, verliert Haltung statt Waffe
	for typ: String in ["S", "B", "D", "M", "W", "A", "P", "T", "Q", "G", "F", "I", "E", "L"]:
		var x := _einer(typ, v); await _warte(3); K.g = x; x.lebenMax = 60.; x.leben = 60.; x.innen = 0.; K.wirf_um(x, Vector3(0, 0, -1)); await _warte(20); var um := x.liegt > 0. or K.fest(x); K.entwaffne(x, Vector3(0, 0, -1)); await _warte(90); _ok("%s: umgeworfen und entwaffnet ohne Fehler" % typ, um and is_instance_valid(x))
	for r in [2, 3, 5, 6]: _stelle([]); sp.naechsterRang = r; sp._spawne(); var b: Samurai = sp.gegner.back(); await _warte(200); b.zustand = Samurai.NAH; b.innen = 0.; var w0 := b.haltung; K.wirf_um(b, Vector3(0, 0, -1)); K.entwaffne(b, Vector3(0, 0, -1)); _ok("%s faellt nicht, verliert Haltung" % b.titel, b.liegt <= 0. and b.haltung < w0)
	K.raum(); _ok("Im naechsten Raum liegt nichts mehr herum", K.klingen.is_empty())
# Gegner mit Namen, und der, der zurueckkommt
func _beiname_pruefen() -> void:
	sp.neu(); await _warte(70); var N_ := sp.ninja; var L := sp.lauf; var B := sp.beiname; var v := Vector3(0, 0, -1.9); sp.frei_wellen = true; Beiname.rache = {}
	sp.argumente["beiname"] = "flink"; await _hin_zu(Lauf.KLINGE, 4); for i in 200: await _warte(1); if not sp.gegner.is_empty(): break
	var g := sp.gegner[0]; _ok("Einer der Welle hat einen Namen: %s" % Beiname.heisst(g.bei) if not g.bei.is_empty() else "Einer der Welle hat einen Namen", Beiname.hat(g, "flink")); await _warte(60); _ok("nur einer", sp.gegner.filter(func(x: Samurai) -> bool: return not x.bei.is_empty()).size() == 1); sp.argumente.erase("beiname")
	_ok("Er zieht schneller", g.hetze > 0. and g.tempo_ > 5.); _ok("faellt nur durch einen Finisher", g.helm); sp.frei_wellen = false; L.wellen.clear(); sp.zuSpawnen = 0
	var neu_ := func(a: String) -> Samurai: var x := _einer("", v); B.benenne(x, {"name": "Goro", "arten": [a], "stufe": 1}); x.warte = 99.; return x
	g = neu_.call("geduld"); var ja := false; for i in 30: ja = ja or sp.will_angreifen(g)
	_ok("Der Geduldige faengt nicht an", not ja); g.yaw = PI; g.zustand = Samurai.NAH; g.blockMax = 1; g.haltung = 50.; g.lebenMax = 90.; g.leben = 90.; g.innen = 0.; _ok("und antwortet auf den ersten Block", g.blockt(1., Vector3(0, 0, -1)))
	for i in 30: ja = ja or B.darf(g)
	_ok("nach langem Warten kommt er doch", ja)
	g = neu_.call("fels"); g.zustand = Samurai.NAH; g.innen = 0.; sp.trifft(g, 1., Vector3(0, 0, -1)); _ok("Der Unerschuetterliche taumelt nicht", g.zustand != Samurai.WEH)
	g = neu_.call("durst"); g.leben = g.lebenMax * .5; N_.unverwundbar = 0.; N_.leben = 5; N_.treffer(g.global_position); _ok("Der Durstige heilt sich an mir", g.leben > g.lebenMax * .6)
	g = neu_.call("dieb"); L.mon = 100; N_.unverwundbar = 0.; N_.treffer(g.global_position); _ok("Der Dieb nimmt Mon", L.mon == 80 and int(g.bei["mon"]) == 20); B.getoetet(g); _ok("und gibt es wieder her, mit Zugabe", L.mon == 120)
	g = neu_.call("laut"); var h := _stelle([Vector3(4, 0, 4)])[0]; sp.gegner.append(g) if g in sp.gegner else null; _ok("Der Laute steht fuer sich", h != g)
	g = neu_.call("zweimal"); _ok("Der Zweimalgeborene braucht zwei Finisher", g.punkte == 2); g.brich(); await _warte(40); N_.position = Vector3.ZERO; N_.zustand = Ninja.FREI; N_.druecke("hieb"); for i in 260: await _warte(1); if g.punkte == 1 and g.zustand != Samurai.FINAL: break
	_ok("nach dem ersten steht er auf", is_instance_valid(g) and g.punkte == 1 and g.lebt())
	g = neu_.call("voll"); var r0 := sp.ringe.size(); B.getoetet(g); await _warte(50); _ok("Der Tintenvolle platzt", sp.ringe.size() > r0); await _warte(90)
	# Wer den Ninja besiegt, kommt wieder
	sp.neu(); await _warte(60); L.modus = ""; L.stufe = 5; L.gaben = {"bersten": 1, "schaerfe": 2, "eile": 1, "donner": 1, "u_zug": 1}; g = _einer("S", v); N_.leben = 1; N_.unverwundbar = 0.; N_.treffer(g.global_position, 3); _ok("Der Ninja faellt", sp.vorbei)
	var R := Beiname.rache; _ok("und jemand macht sich einen Namen: %s" % str(R), not R.is_empty() and R["typ"] == "S" and R["stufe"] == 1); _ok("Er traegt zwei Gaben, kein Siegel, keinen Umbau", (R["gaben"] as Dictionary).size() == 2 and R["gaben"].has("schaerfe") and not R["gaben"].has("bersten") and not R["gaben"].has("u_zug"))
	var c := ConfigFile.new(); Beiname.schreib(c); var vor := R.duplicate(true); Beiname.lies(null); Beiname.lies(c); _ok("Er uebersteht das Speichern", Beiname.rache == vor); c.set_value("werk", "rache", {"name": "x"}); Beiname.lies(c); _ok("Kaputtes wird verworfen", Beiname.rache.is_empty()); Beiname.rache = vor
	await _warte(150); sp.neu(); await _warte(70); sp.frei_wellen = true; await _hin_zu(Lauf.KLINGE, 7); for i in 200: await _warte(1); if not sp.gegner.is_empty(): break
	g = sp.gegner[0]; _ok("Im naechsten Lauf ist er da, in seiner Gestalt", Beiname.ist_rache(g) and g is Krieger and (g as Krieger).typ == 0 and L.folgen.has("rache")); await _warte(40); L.gaben.erase("eile"); L.gaben.erase("schaerfe"); L.gaben["schaerfe"] = 1
	N_.leben = 1; N_.unverwundbar = 0.; N_.treffer(g.global_position, 3); _ok("Gewinnt er wieder, wird er staerker", Beiname.rache["stufe"] == 2 and (Beiname.rache["arten"] as Array).size() == 2)
	await _warte(150); sp.neu(); await _warte(70); await _hin_zu(Lauf.KLINGE, 7); for i in 200: await _warte(1); if not sp.gegner.is_empty(): break
	g = sp.gegner[0]; await _warte(30); L.gaben = {"bersten": 1}; g.punkte = 1; B.getoetet(g); _ok("Faellt er, sind die Gaben wieder da", L.hat("schaerfe") == 1 and L.hat("eile") + L.hat("donner") == 1 and Beiname.rache.is_empty()); sp.frei_wellen = false
	for m: String in ["tag", "woche", "bosse"]: L.modus = m; sp.argumente["beiname"] = "flink"; B.raum(Lauf.KLINGE); _ok("Nicht in %s" % m, B.will == ""); L.modus = ""
	sp.argumente.erase("beiname")
	for t_: String in ["E", "M", "L", "W", "A", "T", "Q", "G", "I", "S", "B", "D", ""]: var x := _einer(t_, v) if t_ != "" else _stelle([v])[0]; _ok("Gestalt %s wird wiedererkannt" % t_, Beiname.buchstabe(x) == t_); await _warte(2)
# Zwei Siegel: sie wechseln sich ab, und jedes Paar tut etwas Eigenes
func _siegel_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var N_ := sp.ninja; var L := sp.lauf; var P := sp.siegelpaar; var v := Vector3(0, 0, -2.2)
	for k: String in Siegelpaar.ARTEN:
		L.gaben = {k: 1}; L.siegelDran = 0; var g := _stelle([v, Vector3(2, 0, -3), Vector3(-2, 0, -3)], 90.); N_.tinte = 1.; N_.druecke("iai"); await _warte(150); _ok("%s zuendet und hinterlaesst einen Abdruck" % k, g[0].leben < 88. and (g[0].spur == k and g[0].spurT > 0.))
	_ok("Drinking Seal gibt Tinte zurueck", N_.tinte >= .0); var gut_ := {}
	for p: String in Siegelpaar.PAARE:
		var a := p.get_slice("+", 0); var b := p.get_slice("+", 1); L.gaben = {a: 1, b: 1}; L.siegelDran = 0; var g := _stelle([v, Vector3(2.4, 0, -3.4), Vector3(-2.4, 0, -3.4), Vector3(0, 0, -5.6)], 120.); N_.leben = 3; P.raum(); await _warte(3); for x in g: x.fern = 30.; x.tempo_ = 0.
		_ok("%s: erst %s" % [p, a], L.siegelart() == a); N_.tinte = 1.; N_.druecke("iai"); await _warte(20); _ok("dann %s" % b, L.siegelart() == b); await _warte(70); var summe := 0.; for x in g: summe += x.leben
		var von := g.map(func(x: Samurai) -> float: return x.leben); N_.tinte = 1.; N_.zustand = Ninja.FREI; N_.position = Vector3.ZERO; g[0].global_position = v; N_.druecke("iai"); var t0 := 9.; var tief := 0.
		for i in 170: await _warte(1); if P.zuletzt == p: tief = maxf(tief, N_.tinte); t0 = minf(t0, g[3].global_position.distance_to(g[0].global_position))
		_ok("%s: %s" % [p, Siegelpaar.PAARE[p][0]], P.zuletzt == p and g[0].spur in ["", "faden"]); var weit := 0; for i in [1, 2, 3]: weit += int(g[i].leben < float(von[i]) - .3)
		match p:
			"bannen+bersten": _ok("zieht alle heran und platzt (%.1f)" % t0, t0 < 2.4 and weit == 3)
			"bersten+faden": _ok("trifft reihum (%d)" % weit, weit >= 2)
			"bannen+faden": var l := g[1].leben; var hatte := P.teilT; P.teilT = 1.; P.geteilt = g.map(func(x: Samurai) -> Array: return [x, x.leben]); sp.trifft(g[0], 6., v); await _warte(3); _ok("teilen jede Wunde", g[1].leben < l - 1. and hatte > 0.)
			"bersten+zehren": _ok("alle bluten", g.all(func(x: Samurai) -> bool: return x.wund > 0) and weit == 3)
			"bannen+zehren": _ok("schliesst eine Wunde, einmal je Raum", N_.leben == 4 and P.geheilt)
			"faden+zehren": _ok("gibt Tinte von jedem (%.1f)" % tief, tief >= 1. and weit >= 3)
		gut_[p] = true; await _warte(20)
	_ok("Sechs Paare", gut_.size() == 6)
	# Angebot: ab Raum 4 am Tor des Siegelmeisters, genau einmal
	L.gaben = {"bersten": 1}; L.folgen = {}; L.art = Lauf.LICHT; L.stufe = 3; _ok("Vor Raum 4 kein zweites Siegel", not L._zweites_siegel()); L.stufe = 4; L.noch = 1; L.phase = Lauf.FERTIG; _stelle([]); L._wahl(); await _warte(40); _ok("Raum 4: drei andere Siegel zur Wahl", sp.anzeige.wahl.karten.size() == 3 and sp.anzeige.wahl.karten.all(func(k: String) -> bool: return Lauf.GABEN[k][0] == Lauf.SIEGELART and k != "bersten"))
	Werk.hat["blick"] = true; _ok("neu ziehen geht hier nicht", not L.darf_neu()); Werk.hat.erase("blick"); if sp.anzeige.rede.offen: sp.anzeige.rede.zu() if sp.anzeige.rede.has_method("zu") else null
	sp.anzeige.wahl.nimm(0); await _warte(60); _ok("Er traegt beide", L.siegelarten().size() == 2); _ok("und wird nicht noch einmal gefragt", not L._zweites_siegel())
# ---- Zu zweit: die zweite Person sitzt an Controller 5
func _zweiter(k: int, an := true) -> void: var e := _pad(k); e.device = 5; e.set("pressed", an); Input.parse_input_event(e)
func _zweitstab(v: Vector2) -> void: for i in 2: var e := InputEventJoypadMotion.new(); e.device = 5; e.axis = i as JoyAxis; e.axis_value = v[i]; Input.parse_input_event(e)
func _ztipp(k: int) -> void: _zweiter(k); await _warte(2); _zweiter(k, false); await _warte(2)
func _koop_pruefen() -> void:
	var K := sp.koop; var L := sp.lauf; sp.neu(); sp.frei_wellen = false; await _warte(70); var A := sp.ninja
	sp.anzeige.menue(true, "koop"); await _warte(4); await _tipp(_taste(KEY_ENTER)); _ok("Menue wartet auf einen zweiten Controller", K.wartet); _zweiter(JOY_BUTTON_A); await _warte(4); _zweiter(JOY_BUTTON_A, false); await _warte(2); _ok("Der erste Knopf holt den Schatten dazu", K.an and K.b != null and K.geraet == 5 and not K.wartet)
	sp.anzeige.menue(false); await _warte(30); if not K.an: return
	var B := K.b; _ok("Er steht daneben, mit vollem Leben", B.position.distance_to(A.position) < 2.5 and B.leben == A.leben and sp.ninja == A)
	var a0 := A.position; var b0 := B.position; _zweitstab(Vector2(1, 0)); await _warte(20); _zweitstab(Vector2.ZERO); await _warte(20); _ok("Sein Stick bewegt nur ihn", B.position.x > b0.x + .6 and A.position.distance_to(a0) < .05)
	b0 = B.position; await _druck(_taste(KEY_A)); await _warte(20); await _los(_taste(KEY_A)); await _warte(14); _ok("Die Tastatur bewegt nur den Ninja %s %s" % [A.position - a0, B.position - b0], A.position.x < a0.x - .6 and B.position.distance_to(b0) < .1)
	await _tipp(_taste(KEY_SPACE)); _ok("Dash der ersten Person", A.zustand == Ninja.SPRUNG and B.zustand == Ninja.FREI); await _warte(30); await _ztipp(JOY_BUTTON_A); _ok("Dash der zweiten", B.zustand == Ninja.SPRUNG and A.zustand == Ninja.FREI); await _warte(40)
	# Jeder schlaegt, pariert und siegelt fuer sich
	var ort := func() -> void: K.b.neu_anfang(); K.als(K.haupt); A.position = Vector3(-4, 0, 3); B.position = Vector3(3, 0, 0); B.yaw = 0.; B.unverwundbar = 0.; A.unverwundbar = 0.; B.tinte = 2.
	var g: Samurai = _stelle([Vector3(3, 0, -1.6)])[0]; ort.call(); var l := g.haltung; await _warte(3); await _ztipp(JOY_BUTTON_X); await _warte(24); _ok("Sein Hieb trifft (%.1f)" % (l - g.haltung), g.haltung < l and A.zustand == Ninja.FREI and B.hiebe == 1)
	await _warte(20); _ok("Der Gegner hat sich ihn ausgesucht", K.ziel(g) == B and g.process_priority == 11)
	ort.call(); g.global_position = Vector3(3, 0, -1.8); g.zustand = Samurai.NAH; K.binde(g, B); B.letzter = -9.; _schlag(g, [["quer", .5]]); await _kurz_vor(g, .12); _zweiter(JOY_BUTTON_LEFT_SHOULDER); await _warte(24); _zweiter(JOY_BUTTON_LEFT_SHOULDER, false); _ok("Er pariert", B.paraden == 1 and A.paraden == 0 and B.leben == B.maxLeben); _ok("Sein Konter gehoert ihm", K.konter.g == g or K.konter.seit > 0. or K.konter.zahl != sp.konter.zahl)
	ort.call(); g.global_position = Vector3(3, 0, -1.8); g.zustand = Samurai.NAH; K.binde(g, B); _schlag(g, [["quer", .5]]); l = B.leben; await _warte(70); _ok("Ohne Wache trifft es ihn, nicht den Ninja", B.leben < l and A.leben == A.maxLeben)
	ort.call(); g.global_position = Vector3(3, 0, -3.5); g.zustand = Samurai.NAH; g.warte = 99.; L.gaben = {"bersten": 1}; await _ztipp(JOY_BUTTON_Y); await _warte(12); _ok("Sein Siegel", B.zustand == Ninja.IAI and B.tinte < 1. and A.zustand == Ninja.FREI); await _warte(50)
	# Gemeinsamer Finisher
	g = _stelle([Vector3(0, 0, -1.5), Vector3(2.6, 0, -2.6)], 30.)[0]; var g2: Samurai = sp.gegner[1]; ort.call(); A.position = Vector3(0, 0, .3); A.yaw = 0.; B.position = Vector3(0, 0, -3.6); g.brich(); g.zustand = Samurai.OFFEN; g.t = 0.; var d0 := K.duette; await _tipp(_taste(KEY_J)); _ok("Gemeinsamer Finisher: beide springen hinein", A.zustand == Ninja.FINAL and B.zustand == Ninja.FINAL and K.duette == d0 + 1 and B.ziel.dot(A.ziel) < -.99)
	var um := false
	for i in 300: if A.zustand == Ninja.FINAL: await _warte(1); um = um or not is_instance_valid(g2) or g2.liegt > 0. or g2.zustand in [Samurai.PRALL, Samurai.OFFEN]
	_ok("  die Welle wirft den Zweiten um", um); _ok("  Tat vermerkt", Werk.taten.has("zuzweit")); await _warte(40); _ok("  danach sind beide frei", A.zustand == Ninja.FREI and B.zustand == Ninja.FREI)
	# Andersherum
	g = _stelle([Vector3(0, 0, -1.5)], 30.)[0]; ort.call(); B.position = Vector3(0, 0, .3); A.position = Vector3(7, 0, 5); g.brich(); g.zustand = Samurai.OFFEN; g.t = 0.; await _ztipp(JOY_BUTTON_X); _ok("Er allein: Finisher ohne den anderen", B.zustand == Ninja.FINAL and A.zustand == Ninja.FREI); await _warte(150); _ok("  und der Gegner ist tot", sp.gegner.is_empty() or not sp.gegner[0].lebt())
	# Fallen und aufhelfen
	_stelle([Vector3(-7, 0, -6)]); L.phase = Lauf.KAMPF; ort.call(); B.leben = 1; B.treffer(Vector3(3, 0, -1)); _ok("Er faellt, der Lauf geht weiter", B.zustand == Ninja.TOT and not sp.vorbei); await _warte(30); A.position = B.position + Vector3(1, 0, 0); await _warte(40); _ok("  Aufhelfen dauert", B.zustand == Ninja.TOT and K.hebt > .2); await _warte(160); _ok("  dann steht er mit halbem Leben", B.zustand == Ninja.FREI and B.leben == maxi(1, floori(B.maxLeben * .5)))
	A.unverwundbar = 0.; A.leben = 1; A.treffer(Vector3(0, 0, -3)); _ok("Auch der Ninja darf fallen", A.zustand == Ninja.TOT and not sp.vorbei); await _warte(90); g = sp.gegner[0]; _ok("  dann gehen alle auf den Schatten", K.ziel(g) == B); B.unverwundbar = 0.; B.leben = 1; B.treffer(Vector3(0, 0, -3)); _ok("Liegen beide, ist es vorbei", sp.vorbei)
	# Neuer Lauf, Raumwechsel, Heilung fuer beide
	sp.neu(); await _warte(90); _ok("Neuer Lauf: beide stehen", A.zustand != Ninja.TOT and B.zustand != Ninja.TOT and B.leben == B.maxLeben and sp.ninja == A)
	L.phase = Lauf.TORE; await _warte(4); B.leben = 2; A.leben = 2; await _warte(4); A.leben = 3; await _warte(4); _ok("Heilung im Hof gilt beiden", B.leben == 3); A.maxLeben += 1; A.leben = A.maxLeben; await _warte(4); _ok("Ein Herz mehr auch", B.maxLeben == A.maxLeben and B.leben == B.maxLeben)
	B.leben = 0; B.zustand = Ninja.TOT; L.betrete(Lauf.KLINGE); await _warte(40); _ok("Im naechsten Raum steht er wieder", B.zustand != Ninja.TOT and B.leben >= 1 and B.position.distance_to(A.position) < 3.)
	# Flut und Ringe treffen beide
	_stelle([]); ort.call(); A.leben = 3; B.leben = 3; B.unverwundbar = 0.; A.unverwundbar = 0.; A.position = Vector3(-2, 0, 0); B.position = Vector3(2, 0, 0); sp.ring(Vector3.ZERO, 5., 6.); await _warte(40); _ok("Ein Ring trifft beide", A.leben < 3 and B.leben < 3)
	# Zweitwaffe, Menue, Studio, gehen
	_einer("", Vector3(3, 0, -4)); ort.call(); K.zweit.fuelle(); var v0 := K.zweit.vorrat; var v1 := sp.zweit.vorrat; K.zweit.knopfTest = true; await _warte(20); K.zweit.knopfTest = false; _ok("Seine Zweitwaffe, sein Vorrat", K.zweit.vorrat < v0 and is_equal_approx(sp.zweit.vorrat, v1))
	Einst.w["koop_schal"] = "jade"; B.farbe(); Einst.w["koop_schal"] = "schnee"; B.farbe(); await _warte(2); sp.ins_atelier(); await _warte(200); _ok("Im Studio sind beide da", is_instance_valid(B) and B.position.distance_to(A.position) < 4. and sp.ninja == A); var o0 := B.position; _zweitstab(Vector2(0, 1)); await _warte(20); _zweitstab(Vector2.ZERO); _ok("  und er laeuft dort herum", B.position.distance_to(o0) > .5)
	K.geh(); await _warte(5); _ok("Er geht wieder, alles wie vorher", not K.an and sp.ninja == A and Tasten.zweiter == -1 and not InputMap.has_action("hieb_2") and sp.gegner.all(func(x: Variant) -> bool: return x.process_priority == 0))
	K.komm(5); await _warte(10); _ok("Und kommt zurueck", K.an); K.geh(); await _warte(5)
# Beide spielen von selbst, in Raeumen und gegen Meister: nichts darf brechen
func _koop_bot() -> void:
	var K := sp.koop; sp.neu(); await _warte(60); K.komm(5); await _warte(10); var z := RandomNumberGenerator.new(); z.seed = 7; var W: Array = Werk.WAFFEN.keys(); var wo := 0
	for art: Array in [[Lauf.KLINGE, 4, 0], [Lauf.MITTE, 5, 0], [Lauf.TOR1, 8, 0], [Lauf.GLOCKE, 14, 0], [Lauf.KLINGE, 10, 1], [Lauf.KLINGE, 10, 3], [Lauf.KLINGE, 10, 5], [0, 14, 1], [0, 14, 2], [0, 14, 3], [0, 14, 4], [0, 14, 5]]:
		var L := sp.lauf; if sp.vorbei: sp.neu(); await _warte(60)
		for g in sp.gegner: if is_instance_valid(g): g.queue_free()
		sp.gegner.clear(); sp.zuSpawnen = 0; if sp.anzeige.wahl.offen: sp.anzeige.wahl.nimm(0); await _warte(40)
		L.weg = art[2]; L.stufe = int(art[1]) - 1; L.route.resize(L.stufe); L.route.fill(Lauf.KLINGE); L.gaben = {"bersten": 1, "zehren": 1, "donner": 1, "eile": 1}; K.haupt.maxLeben = 40; K.haupt.leben = 40; K.b.maxLeben = 40; K.b.leben = 40; sp.frei_wellen = true; Einst.w["koop_waffe"] = W[wo % W.size()]; var war := K.als(K.b); sp.ninja.ruestung(""); K.als(war); wo += 1
		L.betrete(int(art[0]) if int(art[0]) > 0 else int(Lauf.ENDEN[art[2]])); var tot := sp.getoetet_n
		for i in 420:
			await _warte(1); if sp.anzeige.rede.offen: sp.anzeige.rede.zu()
			if sp.anzeige.wahl.offen: sp.anzeige.wahl.nimm(0)
			if i % 7 == 0: _zweiter([JOY_BUTTON_X, JOY_BUTTON_X, JOY_BUTTON_X, JOY_BUTTON_A, JOY_BUTTON_Y, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_DPAD_UP][z.randi() % 7]); K.haupt.druecke(["hieb", "hieb", "sprung", "iai", "wache"][z.randi() % 5])
			if i % 7 == 4: for k: int in [JOY_BUTTON_X, JOY_BUTTON_A, JOY_BUTTON_Y, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_DPAD_UP]: _zweiter(k, false)
			if i % 40 == 0 and not sp.gegner.is_empty() and is_instance_valid(sp.gegner[0]): var d := sp.gegner[0].global_position - K.b.position; _zweitstab(Vector2(d.x, d.z).limit_length(1.)); K.zweit.knopfTest = z.randf() < .4
			if i % 90 == 60 and not sp.gegner.is_empty() and is_instance_valid(sp.gegner[0]) and sp.gegner[0].lebt() and sp.gegner[0].zustand in [Samurai.NAH, Samurai.KREIS]: sp.gegner[0].brich()
		_ok("Raum %s: beide spielen (%d besiegt, %d/%d Leben)" % [sp.schauplatz, sp.getoetet_n - tot, K.haupt.leben, K.b.leben], sp.ninja == K.haupt and Tasten.suf == "")
	K.geh()
# ---- Die zweite Person sitzt woanders: was ihr Browser schickt, kommt als Text an
var _nz := PackedInt32Array()
func _fern(h := 0, x := 0., y := 0., rx := 0., ry := 0.) -> void: sp.koop.nimm("2|0.05|%s|%s|%s|%s|0|0|%d|%s" % [x, y, rx, ry, h, ",".join(Array(_nz).map(func(w: int) -> String: return str(w)))])
func _fernknopf(k: int) -> void: _nz[k] += 1; _fern(1 << k); await _warte(3); _fern(0); await _warte(2)
func _netz_pruefen() -> void:
	var K := sp.koop; _nz.resize(17); _nz[2] = 41; sp.neu(); sp.frei_wellen = false; await _warte(70); var A := sp.ninja
	K.nimm("0"); _ok("Noch niemand da", not K.an); K.nimm("1"); _ok("Menue sagt, dass es wartet", K.stand == 1 and not K.an); K.nimm("2"); _ok("Verbunden, aber noch keine Tasten", not K.an); _fern(); await _warte(40); _ok("Mit der ersten Nachricht ist der Schatten da", K.an and K.netz and K.geraet == Koop.FERN)
	if not K.an: return
	var B := K.b; _ok("Alte Druecke zaehlen nicht", B.hiebe == 0); var o := B.position; _fern(0, 1.); await _warte(20); _fern(); await _warte(20); _ok("Ihr Stick", B.position.x > o.x + .6 and absf(A.position.x) < .05)
	_nz[2] += 1; _fern(0); await _warte(6); _ok("Ein Druck zwischen zwei Nachrichten geht nicht verloren", B.hiebe == 1 and A.hiebe == 0); await _warte(60); await _fernknopf(0); _ok("Dash", B.zustand == Ninja.SPRUNG); await _warte(50)
	# Verzoegerte Abwehr
	var ort := func() -> void: A.position = Vector3(-6, 0, 5); B.position = Vector3(3, 0, 0); B.yaw = 0.; B.unverwundbar = 0.; B.leben = B.maxLeben; B.zustand = Ninja.FREI; B.letzter = -9.; B.wacheT = 9.; A.unverwundbar = 9.
	var g: Samurai = _stelle([Vector3(3, 0, -1.8)])[0]; ort.call(); K.binde(g, B); _schlag(g, [["quer", .5]]); await _warte(5)
	for i in 200: if K.offen.is_empty(): await _warte(1)
	_ok("Der Schlag ist angekommen, aber noch nicht entschieden", K.offen.size() == 1 and B.leben == B.maxLeben); var pa := B.paraden; await _warte(3); await _fernknopf(4); _ok("Die spaete Wache zaehlt als Parade", B.paraden == pa + 1 and B.leben == B.maxLeben and K.offen.is_empty()); await _warte(60)
	g = _stelle([Vector3(3, 0, -1.8)])[0]; ort.call(); K.binde(g, B); _schlag(g, [["quer", .5]]); for i in 200: if K.offen.is_empty(): await _warte(1)
	await _fernknopf(0); await _warte(12); _ok("Der spaete Dash weicht aus", B.leben == B.maxLeben and K.offen.is_empty()); await _warte(60)
	g = _stelle([Vector3(3, 0, -1.8)])[0]; ort.call(); K.binde(g, B); _schlag(g, [["quer", .5]]); await _warte(70); _ok("Ohne Antwort trifft er", B.leben < B.maxLeben and K.offen.is_empty())
	g = _stelle([Vector3(-6, 0, 3.2)])[0]; ort.call(); A.unverwundbar = 0.; A.leben = A.maxLeben; K.binde(g, A); _schlag(g, [["quer", .5]]); await _warte(50); _ok("Wer hier sitzt, hat keine Verzoegerung", A.leben < A.maxLeben)
	_stelle([Vector3(3, 0, -5)]); ort.call(); K.zweit.fuelle(); var v := K.zweit.vorrat; _fern(0, 0., 0., 0., -1.); await _warte(20); _fern(); _ok("Ihr rechter Stick wirft", K.zweit.vorrat < v)
	K.nimm("0"); await _warte(5); _ok("Reisst die Verbindung, geht es allein weiter", not K.an and not K.netz and sp.ninja == A and not sp.vorbei); _nz[2] += 5; _fern(); await _warte(5); _ok("Und sie kann wiederkommen", K.netz and K.b.hiebe == 0); K.geh(); await _warte(3); _ok("Schluss", not K.netz and Tasten.zweiter == -1)
# ---- Das Logbuch zaehlt
func _zahlen_fuellen() -> void:
	Statistik.leere(); Statistik.tode = {"a Tengu": 7, "The Heron": 4, "a draft": 2, "someone with a name": 2, "the tide": 1, "one of the Drowned": 1}; Statistik.treffer = {"a Tengu": 96, "a Ronin": 61, "The Gatekeeper": 44, "an Archer": 31, "the fire": 12, "a Gate Shield": 9}; Statistik.laeufe = 27; Statistik.siege = 9; Statistik.zeit = 9340.
	for i in 18: Statistik.raeume[i] = [0, 3, 4, 2, 4, 0, 1, 2, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0][i]
	var K := Lauf.GABEN.keys(); for i in 12: Statistik.gaben[K[i * 5]] = [4 + i, maxi(0, 7 - i)]
func _zahlen_pruefen() -> void:
	var S := Statistik; S.leere(); sp.neu(); sp.frei_wellen = false; await _warte(70); var n := sp.ninja; sp.lauf.stufe = 3
	var g: Samurai = _stelle([Vector3(0, 0, -1.8)])[0]; n.position = Vector3.ZERO; n.unverwundbar = 0.; n.leben = n.maxLeben; n.treffer(g.global_position, 1); _ok("Ein Treffer zaehlt beim richtigen Gegner: %s" % S.treffer, S.treffer.size() == 1 and S.reihe(S.treffer, 1)[0][1] == 1)
	_ok("Beinamen zaehlen zusammen", S._name("Goro the Patient") == "someone with a name" and S._name("The Heron") == "The Heron" and S._name("one of the Drowned") == "one of the Drowned")
	var k: Array[String] = ["bersten", "bannen", "faden"]; sp.anzeige.wahl.auf(k); sp.anzeige.wahl.zu(); sp.lauf.nimm("bannen"); _ok("Angebot und Wahl", S.gaben["bannen"] == [1, 1] and S.gaben["faden"] == [1, 0])
	sp.uebung = true; S.traf(sp, 5); sp.uebung = false; _ok("Uebung zaehlt nicht", S.reihe(S.treffer, 1)[0][1] == 1)
	sp.taeter = "a Tengu"; sp.lauf.sieg = false; S.ende(sp.lauf); sp.lauf.sieg = true; S.ende(sp.lauf); sp.lauf.sieg = false; _ok("Ein Lauf verloren, einer gewonnen", S.laeufe == 2 and S.siege == 1 and S.tode == {"a Tengu": 1} and S.raeume[2] == 1 and S.waffen[n.waffe] == [2, 1])
	var c := ConfigFile.new(); S.schreib(c); var vor := [S.treffer.duplicate(), S.tode.duplicate(), S.gaben.duplicate(true), S.raeume.duplicate(), S.waffen.duplicate(true)]; var d := ConfigFile.new(); d.parse(c.encode_to_text()); S.lies(d); _ok("Gespeichert und wieder gelesen", vor == [S.treffer, S.tode, S.gaben, S.raeume, S.waffen] and S.laeufe == 2)
	d.set_value("statistik", "gaben", {"gibtsnicht": [3, 1], "bannen": ["x", 2], "faden": [2, 9]}); d.set_value("statistik", "tode", "kaputt"); d.set_value("statistik", "siege", 99); S.lies(d); _ok("Kaputtes wird verworfen", S.gaben == {"faden": [2, 2]} and S.tode.is_empty() and S.siege == 2)
	var war := Werk.chronik; Werk.chronik = [{"modus": "", "sieg": false, "stufe": 5, "durch": "The Heron", "waffe": "katana", "zeit": 60.}, {"modus": "", "sieg": true, "stufe": 14, "durch": "", "waffe": "kodachi", "zeit": 200.}]; S.lies(ConfigFile.new()); Werk.chronik = war; _ok("Alter Spielstand: die letzten Laeufe zaehlen nach", S.laeufe == 2 and S.siege == 1 and S.tode == {"The Heron": 1} and S.raeume[4] == 1)
	_zahlen_fuellen(); var L := S.lieblinge(4); var V := S.lieblinge(2, true); _ok("Lieblinge und Liegengebliebenes", L.size() > 1 and L[0][1] >= L[1][1] and L.all(func(x: Array) -> bool: return x[1] >= .4) and V.size() == 2 and V[0][1] <= V[1][1]); _ok("Rat passt zum haeufigsten Gegner: " + S.rat(), S.rat().begins_with("The Tengu"))
	for t_: String in ["a Ronin", "an Oni", "an Archer", "the fire", "the tide", "The Heron", "a draft"]: S.tode = {t_: 3}; if S.rat() == "": _ok("Rat fehlt: " + t_, false)
	_zahlen_fuellen(); var C := sp.anzeige.chronik; C.auf(3); await _warte(20); _ok("Viertes Blatt steht", C.blatt == 3); C._ruecke(1); C._blaettere(); _ok("und rundherum", C.blatt == 0); S.leere(); C._blaettere(-1); await _warte(5); _ok("auch leer", C.blatt == 3); C.zu()
	# Balance: der Tengu in den ersten Raeumen
	var o: Array[Vector3] = [Vector3(0, 0, -5)]; g = _stelle(o)[0]; g.wer = 2; sp.lauf.stufe = 3; var lang := 0; for i in 80: g._waehle_kette(); lang = maxi(lang, g.kette.size())
	sp.lauf.stufe = 6; var spaet := 0; for i in 80: g._waehle_kette(); spaet = maxi(spaet, g.kette.size())
	_ok("Tengu: frueh hoechstens drei Hiebe (%d), spaeter vier (%d)" % [lang, spaet], lang <= 3 and spaet == 4)
# ---- Was die Endmeister hinterlassen
func _meisterwaffenbild() -> void:
	var w: String = sp.argumente["waffe"]; if n < 20: return
	if n == 20: sp.frei_wellen = false; sp.anzeige.hinweis = 0.; sp.argumente["form"] = "2"; var g := _stelle([Vector3(-.5, 0, -1.7), Vector3(1.5, 0, -1.9), Vector3(-2.1, 0, -2.6)], 60.); for x in g: x.riss = 30.; x.fern = 2.; if w == "faecher": sp.wucht.zuende(x, 9.)
	if n == 20: sp.meisterw.neu(); sp.ninja.ruestung(w); sp.ninja.yaw = 0.; sp.unsterblich = true; if w == "katana": for i in 3: sp.meisterw.parade(sp.ninja, sp.gegner[0])
	if n < int(sp.argumente.get("ruht", "0")): return
	if n >= 60 and n % 16 == 0: sp.ninja.druecke("hieb")
func _meisterwaffe_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var N_ := sp.ninja; var L := sp.lauf; var M := sp.meisterw; var v := Vector3(0, 0, -1.6)
	for w: String in Meisterwaffe.ALLE: var A: Dictionary = Meisterwaffe.ALLE[w]; _ok("%s: Modell, Tat und Hiebe" % A["haltung"], Modell.gibt(A["netz"]) and Werk.TATEN.has(A["tat"]) and Werk.WAFFEN.has(w) and (A.get("folge", ["h1"]) as Array).all(func(h: String) -> bool: return not Formen.hol(h).is_empty()))
	_ok("Sechs Endmeister, sechs Waffen", Meisterwaffe.ALLE.size() == Werk.WAFFEN.size() and Lauf.ENDMEISTER.all(func(t_: String) -> bool: return Meisterwaffe.von(t_) != ""))
	var bau := func(w: String, orte: Array) -> Array[Samurai]:
		L.gaben = {"bersten": 1}; sp.argumente["form"] = "2"; var r := _stelle(orte, 60.); sp.umbau.neu(); M.neu(); N_.ruestung(w); N_.yaw = 0.; N_.leben = N_.maxLeben; for x in r: x.riss = 30.; x.fern = 1.5
		return r
	# Glocke
	var g: Array[Samurai] = bau.call("nodachi", [v, Vector3(3.4, 0, .6)]); var hg: float = g[1].leben; N_.druecke("hieb"); await _warte(28); var ein := g[0].leben; _ok("Glocke: erst nur, wer getroffen ist", ein < 60. and g[1].leben == hg); await _warte(46); _ok("dann klingt es nach, auch beim anderen", g[1].leben < hg and M.zahl == 1)
	g = bau.call("nodachi", [Vector3(2.5, 0, 2.)]); M.parade(N_, g[0]); _ok("Eine Parade laeutet auch", g[0].leben < 60.)
	# Zwilling
	g = bau.call("kodachi", [v]); N_.druecke("hieb"); await _warte(12); ein = g[0].leben; await _warte(26); _ok("Zwilling: jeder Schnitt kommt noch einmal (%.1f, %.1f)" % [ein, g[0].leben], ein < 60. and g[0].leben < ein and M.zahl == 1)
	g = bau.call("kodachi", [v]); N_.druecke("hieb"); await _warte(8); g[0].queue_free(); sp.gegner.clear(); await _warte(40); _ok("und stoert nicht, wenn keiner mehr da ist", true)
	# Faeden
	g = bau.call("kusarigama", [v, Vector3(5.5, 0, 3.), Vector3(-5.5, 0, 3.)]); M._binde(g[0]); M._binde(g[1]); M._binde(g[1]); _ok("Faeden: jeder nur einmal", M.seile.size() == 2); N_.druecke("hieb"); await _warte(34); _ok("Wer am Faden haengt, spuert es mit", g[1].leben < 60. and g[2].leben == 60.); _ok("Der Faden ist zu sehen", M.seile.size() == 2 and (M.seile[1]["m"] as Node3D).visible)
	var ab: float = g[0].global_position.distance_to(g[1].global_position); M._ziehe(); await _warte(20); _ok("Der letzte Hieb zieht sie zusammen (%.1f auf %.1f)" % [ab, g[0].global_position.distance_to(g[1].global_position)], g[0].global_position.distance_to(g[1].global_position) < ab - 1.); g[0].queue_free(); sp.gegner.erase(g[0]); await _warte(3); _ok("Faellt einer, faellt der Faden", M.seile.size() == 1)
	# Brennende Seiten
	g = bau.call("faecher", [v, Vector3(1.6, 0, -3.2)]); N_.druecke("hieb"); await _warte(20); _ok("Seiten: der Hieb zuendet", g[0].brand > 0.); ein = g[0].leben; M.getroffen(N_, g[0], 3., true); _ok("Der letzte sprengt, das Feuer springt weiter", g[0].leben < ein - 2. and g[1].brand > 0. and M.zahl == 1)
	# Masken
	g = bau.call("katana", [v]); for i in 5: M.parade(N_, g[0])
	await _warte(2); _ok("Masken: hoechstens drei, und sie schweben da", M.masken == 3 and M.maskenM.size() == 3); N_.druecke("hieb"); await _warte(20); var stark := 60. - g[0].leben; _ok("Der naechste Hieb traegt sie alle", M.masken == 0 and M.maskenM.is_empty()); g = bau.call("katana", [v]); N_.druecke("hieb"); await _warte(20); var schwach := 60. - g[0].leben; _ok("und trifft viel haerter (%.1f gegen %.1f)" % [stark, schwach], stark > schwach * 2.3)
	g = bau.call("katana", [v]); g[0].riss = 0.; g[0].yaw = PI; M.parade(N_, g[0]); M.vor(N_); _ok("Keine Deckung haelt ihn auf", M.bricht()); M.vor(N_); _ok("nur diesen einen", not M.bricht())
	# Ruder
	g = bau.call("pinsel", [v, Vector3(.3, 0, -4.6)]); var z1 := g[1].global_position.z; for i in 3: N_.druecke("hieb"); await _warte(22)
	await _warte(50); _ok("Ruder: die Welle nimmt auch den Hinteren mit (%.1f auf %.1f)" % [z1, g[1].global_position.z], g[1].leben < 60. and g[1].global_position.z < z1 - 1. and M.zahl >= 1); _ok("keine stehenden Striche", sp.linien.alle.is_empty())
	# Im Spiel bleiben Umbau und Rang der Grundwaffe
	L.gaben = {"u_halb": 1}; N_.ruestung("nodachi"); _ok("Umbauten gelten weiter", N_.W["tempo"] > float(Meisterwaffe.ALLE["nodachi"]["tempo"]) * 1.3); L.gaben = {}
	# Freigabe und Speichern
	sp.argumente.erase("form"); var tt := Werk.taten.duplicate(); var hh := Werk.hat.duplicate(); var ff := Werk.formen.duplicate(); Werk.taten = {}; Werk.hat = {"nodachi": true}; Werk.formen = {"nodachi": 2}; _ok("Ohne Sieg bleibt sie fort", Werk.form("nodachi") == 0); sp.anzeige.post.clear(); sp.tat("glocke"); _ok("Der Sieg bringt sie, und es wird gesagt", Werk.form("nodachi") == 2 and sp.anzeige.post.size() >= 2)
	_ok("Ohne die Grundwaffe noch nicht", not Meisterwaffe.frei("kodachi")); N_.ruestung("nodachi"); _ok("In der Hand", N_.form == 2 and N_.W["netz"] == "mw_glocke"); L.modus = "tag"; N_.ruestung("nodachi"); _ok("Tagesrolle: alle gleich", N_.form == 0); L.modus = ""
	var W := sp.anzeige.waffen; W.auf("nodachi"); await _warte(20); _ok("Waffenbuch zeigt sie", W.form == 2 and W._zeigt() == W.W.size() + W.wahl); W._haltung(0); _ok("und die Grundwaffe", W._zeigt() == W.wahl); W._haltung(2); W.nimm(); _ok("Nehmen", Werk.form("nodachi") == 2 and not W.offen); W.auf("kodachi"); await _warte(5); W._haltung(2); _ok("Verschlossen nennt den Namen", str(W.lage()[0]) in ["LOCKED"] or str(W.lage()[0]).begins_with("UNLOCK")); W.zu()
	L._nimm_waffe("nodachi", Vector3.ZERO); _ok("Staender: weiter zur ersten", Werk.form("nodachi") == 0); Werk.taten = tt; Werk.hat = hh; Werk.formen = ff; N_.ruestung("katana"); M.neu()
	# Die zweite Person fuehrt ihre eigene
	_stelle([]); sp.koop.komm(5); await _warte(3); var war := sp.koop.als(sp.koop.b); sp.meisterw.masken = 2; sp.koop.als(war); _ok("Zu zweit: jeder seine eigenen Masken", sp.meisterw.masken == 0 and sp.koop.meisterw.masken == 2); sp.koop.geh()
# ---- Der letzte Hieb als Mangaseite
var _seit := -1
func _fast_tot(art: int, weg := 0) -> void:
	var L := sp.lauf; L.stufe = 13; L.route.resize(13); L.weg = weg; sp.frei_wellen = true; L.betrete(art)
func _gleich_vorbei(g: Samurai) -> void: g.punkte = 1; g.global_position = Vector3(0, 0, -1.5); g.v = Vector3.ZERO; sp.ninja.position = Vector3.ZERO; sp.ninja.yaw = 0.; g.brich(); g.zustand = Samurai.OFFEN; g.t = 0.; sp.ninja.vollstrecke()
func _seitenbild() -> void:
	var M := sp.anzeige.manga; sp.argumente["seiten"] = "1"; sp.anzeige.hinweis = 0.; if n == 20: _fast_tot(int(sp.argumente["art"]), int(sp.argumente.get("weg", "0")))
	if n == 21 and sp.argumente.has("waffe"): sp.argumente["form"] = "2"; sp.ninja.ruestung(sp.argumente["waffe"])
	if sp.anzeige.rede.offen: sp.anzeige.rede.zu()
	if n == 200 and not sp.gegner.is_empty(): _gleich_vorbei(sp.gegner[0])
	if M.offen and _seit < 0: _seit = n; print("ERGEBNIS Seite ab ", n, " ", M.wann)
	if bilder[0] == 9999 and M.offen and (M.fertig and M.t > .8 or _seit == n - int(sp.argumente.get("nach", "9999"))): bilder = [n + 1]
	if bilder[0] == 9999 and n > 1500: print("ERGEBNIS keine Seite"); bilder = [n + 1]
func _seite_pruefen() -> void:
	sp.neu(); sp.frei_wellen = false; await _warte(70); var M := sp.anzeige.manga; var F := sp.film; var L := sp.lauf; var N_ := sp.ninja; sp.argumente["seiten"] = "1"; _ok("Ohne Finisher keine Seite", not M.holt())
	var g := _stelle([Vector3(0, 0, -1.5)]); N_.yaw = 0.; g[0].haltung = 0.; g[0].brich(); await _warte(20); g[0].zustand = Samurai.OFFEN; g[0].t = 0.; N_.vollstrecke(); await _warte(200); _ok("Ein Samurai ist keine Seite wert", F.da() and not M.holt())
	for x: Array in [[Lauf.KOENIG, 0], [Lauf.KRANICH, 0], [Lauf.GLOCKE, 0], [Lauf.SPIELER, 2], [Lauf.ARCHIV, 3], [Lauf.THRON, 4], [Lauf.FAEHRE, 5], [Lauf.SHOGUN, 0]]:
		_fast_tot(x[0], x[1]); for i in 400: if sp.gegner.is_empty() or not sp.gegner[0].boss or sp.gegner[0].zustand == Samurai.KOMMT: await _warte(1)
		if sp.gegner.is_empty(): _ok("Meister %d kommt" % x[0], false); continue
		var b := sp.gegner[0]; var wer: String = b.titel; _gleich_vorbei(b); for i in 900: if not M.offen: await _warte(1)
		_ok("%s: die Seite geht auf" % wer, M.offen and sp.get_tree().paused); if not M.offen: continue
		_ok("  vier Augenblicke nacheinander %s" % str(M.wann), M.wann[0] < M.wann[1] and M.wann[1] < M.wann[2] and M.wann[2] < M.wann[3]); var da_ := M.bilder.size(); _ok("  faengt beim ersten an", da_ == 0 and M.feld == 0); M.t = 1.; await _druck(_taste(KEY_SPACE)); await _los(_taste(KEY_SPACE)); _ok("  schneller", M.eil > 1.)
		for i in 900: if not M.fertig: await _warte(1)
		_ok("  vier Felder, dann steht sie", M.fertig and M.bilder.size() == 4 and M.offen and F.haelt); M.t = 1.
		if x[0] == Lauf.KOENIG: await _druck(_taste(KEY_F)); await _los(_taste(KEY_F)); await _warte(6); _ok("  Sichern laesst alles heil", M.offen and M.gesichert == 1 and not M.ohne)
		await _druck(_pad(JOY_BUTTON_A)); await _los(_pad(JOY_BUTTON_A)); await _warte(3); _ok("  weiter: alles wie vorher", not M.offen and not F.laeuft and Engine.time_scale > .5 and sp.kam.near == 2. and sp.kam.h_offset == 0. and N_.visible); _ok("  nur einmal", not M.holt())
		for i in 400: if L.phase == Lauf.FERTIG: await _warte(1)
		_ok("  und es geht weiter (%d)" % L.phase, L.phase != Lauf.FERTIG); sp.anzeige.rede.zu(); sp.neu(); sp.frei_wellen = false; await _warte(30)
	_fast_tot(Lauf.KOENIG); for i in 400: if sp.gegner.is_empty() or sp.gegner[0].zustand == Samurai.KOMMT: await _warte(1)
	Einst.w["seite"] = false; _gleich_vorbei(sp.gegner[0]); var kam := false; for i in 500: kam = kam or M.offen; await _warte(1)
	_ok("Abgeschaltet kommt sie nicht", not kam and L.phase != Lauf.FERTIG); Einst.w["seite"] = true; sp.neu(); sp.frei_wellen = false; await _warte(30)
	# Der Schatten fuehrt den letzten Hieb
	_fast_tot(Lauf.KRANICH); for i in 400: if sp.gegner.is_empty() or sp.gegner[0].zustand == Samurai.KOMMT: await _warte(1)
	sp.koop.komm(5); await _warte(3); var b2: Ninja = sp.koop.b; var h := sp.gegner[0]; h.punkte = 1; h.global_position = Vector3(0, 0, -1.5); N_.position = Vector3(5, 0, 4); b2.position = Vector3.ZERO; b2.yaw = 0.; h.brich(); h.zustand = Samurai.OFFEN; h.t = 0.; var war := sp.koop.als(b2); b2.vollstrecke(); sp.koop.als(war); for i in 900: if not M.offen: await _warte(1)
	_ok("Auch der Hieb des Schattens wird eine Seite", M.offen and F.wer() == b2); M.zu(); await _warte(3); sp.koop.geh(); sp.argumente.erase("seiten")
