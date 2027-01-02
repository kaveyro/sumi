// The Court divides: der halbe Saal oder zwei Viertel werden gleich getroffen. wp liegt in der gewaehlten Seite oder nicht. t 0..1 bis zum Schlag, blitz = der Schlag selbst
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
instance uniform float t = 0.0; instance uniform float blitz = 0.0; instance uniform float viertel = 0.0; instance uniform float seite = 1.0; instance uniform float rand = 11.0; varying vec3 wp; varying vec2 lo;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; lo = VERTEX.xz; }
void fragment() { NUR_BILD
	float a = lo.x, b = lo.y, s = (viertel > 0.5 ? a * b : a) * seite, d = viertel > 0.5 ? min(abs(a), abs(b)) : abs(a), f = fwidth(a) * 1.5;
	if (s < 0.0 || length(wp.xz) > rand) discard;
	float kante = smoothstep(0.13 + f, 0.13, d), vor = smoothstep(f, -f, abs(d - (1.0 - t) * 7.0) - 0.09), bahn = smoothstep(0.5, 0.56, abs(fract((a + b) * 0.42 - TIME * 0.5) - 0.5) * 2.0);
	float fl = (0.16 + 0.34 * t) * mix(0.72, 1.0, bahn); vec3 gold = vec3(1.0, 0.4, 0.02);
	ALPHA = clamp(max(max(fl, kante), vor * 0.8) + blitz, 0.0, 1.0) * (blitz > 0.0 ? blitz * 0.78 : 1.0); ALBEDO = zeige(mix(gold * mix(0.75, 1.5, max(kante, vor)), vec3(1.35, 0.95, 0.42), blitz));
}
