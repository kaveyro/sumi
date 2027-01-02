extends SceneTree
# Nachladen der Stimmen wie im Browser: godot --headless --path . -s tests/mundprobe.gd -- http://127.0.0.1:PORT/sprache/
func _init() -> void: los.call_deferred()
func los() -> void:
	var m := Mund.new(); m._adresse = OS.get_cmdline_user_args()[0]; root.add_child(m)
	m._lade("karte.json", func(b: PackedByteArray) -> void: m._karte = JSON.parse_string(b.get_string_from_utf8()); for k: String in m._reihe.duplicate(): m._paket(k))
	var gut := 0; var K: Array = []; m.hol("2c28f6656d03"); while m._karte.is_empty(): await process_frame
	K = m._karte.keys(); for i in range(0, K.size(), 7):
		m.hol(K[i]); var t := 0; while m._lager.get(K[i]) == null and t < 400: await process_frame; t += 1; OS.delay_msec(1)
		if m._lager.get(K[i]) != null and absf((m._lager[K[i]] as AudioStreamOggVorbis).get_length() - AudioStreamOggVorbis.load_from_file("res://sprache/%s.oga" % K[i]).get_length()) < .01: gut += 1
	m.sprich("inkstone", "Ah. It stands. Good."); for i in 200: await process_frame
	print("gleich %d von %d, gesprochen %d, Pakete im Speicher %d" % [gut, ceili(K.size() / 7.), m.gesprochen, m._pakete.size()]); quit()
