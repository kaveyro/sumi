// Verkohlter Fleck auf den Dielen: waechst, am Rand glimmt es. t 0..1 wie weit, glimmt = wie heiss
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
instance uniform float t = 0.0; instance uniform float glimmt = 1.0; instance uniform float saat = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() { NUR_BILD
	vec2 p = (UV - 0.5) * 2.0; float w = (n(p * 2.6 + saat * 7.0) - 0.5) * 0.52 + (n(p * 7.0 + saat * 3.0) - 0.5) * 0.26, r = length(p) + w, g = t * 0.86, f = fwidth(r) * 1.3;
	float innen = smoothstep(g + f, g - f, r), heiss = smoothstep(g - 0.2, g - 0.03, r) * innen, fl = 0.75 + 0.25 * sin(TIME * 7.0 + saat * 20.0 + p.x * 5.0), adern = smoothstep(0.045, 0.02, abs(n(p * 4.0 + saat) - 0.5)) * innen;
	float gl = clamp(max(step(0.5, heiss), adern * 0.9) * glimmt, 0.0, 1.0);
	ALBEDO = zeige(mix(vec3(0.014, 0.01, 0.01), mix(vec3(1.0, 0.16, 0.01), vec3(1.5, 0.75, 0.12), step(0.8, heiss)) * fl, gl)); ALPHA = innen * mix(0.84, 1.0, gl);
}
