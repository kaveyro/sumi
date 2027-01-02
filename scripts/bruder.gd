class_name Bruder extends Ninja
# Der Schatten des Ninja, gespielt von der zweiten Person. Alles andere kann er von ihm, siehe koop.gd
func _process(dt: float) -> void: var a := sp.koop.als(self); super(dt); sp.koop.als(a)
func farbe() -> void:
	var d := Tracht.daemon; Tracht.daemon = false; super(); Tracht.daemon = d; if sp == null: return
	var f := Koop.schalfarbe(); setze("akzent", f); schal.set_instance_shader_parameter("akzent", f); setze("glut", Vector3(1., .62, .1))
func ruestung(w: String) -> void: super(w if sp == null or sp.pruefung and sp.argumente.has("waffe2") else Koop.waffe()); setze("glut", Vector3(1., .62, .1))
func raeum() -> void: for g in geister: (g["s"] as Node).queue_free()
