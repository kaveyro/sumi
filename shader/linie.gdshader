// Angekuendigter Schnitt quer durch den Hof: ein gluehender Riss, zwei Raender laufen auf ihn zu
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
instance uniform float t = 0.0; instance uniform vec3 riss = vec3(1.0, 0.0, 99.0); varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() { NUR_BILD
	if (dot(wp.xz, riss.xy) > riss.z) discard;      // ueber dem Abgrund ist nichts zu zerschneiden
	float q = abs(UV.y - 0.5) * 2.0, f = fwidth(q) * 1.5, ein = smoothstep(0.0, 0.22, t);
	float innen = smoothstep(0.03 + f, 0.03, abs(q - 0.94 * (1.0 - t))), kern = smoothstep(0.055 + f, 0.055, q);
	ALPHA = max(innen * 0.85, kern) * step(abs(UV.x - 0.5) * 2.0, ein); ALBEDO = mix(vec3(1.0, 0.36, 0.015) * mix(1.0, 1.7, kern), vec3(2.0), step(0.86, t) * kern);
	ALBEDO = zeige(ALBEDO);
}
