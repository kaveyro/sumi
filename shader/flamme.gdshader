// Feuer wie mit dem Pinsel: schwarzer Rand, rote Zunge, heller Kern. gr = Groesse, da = wie sehr es brennt
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "res://shader/lage.gdshaderinc"
instance uniform float da = 1.0; instance uniform float gr = 1.0; instance uniform float saat = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	vec4 v = VIEW_MATRIX * MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0); vec2 q = vec2(VERTEX.x, VERTEX.y + 0.5) * vec2(1.0, 1.5) * gr; v.xyz += vec3(q.x, 0.0, 0.0) + (VIEW_MATRIX * vec4(0.0, q.y * 0.8, 0.0, 0.0)).xyz + vec3(0.0, q.y * 0.3, 0.1); POSITION = PROJECTION_MATRIX * v;
}
void fragment() { NUR_BILD
	float t = floor(TIME * 14.0) / 14.0; vec2 p = vec2(UV.x - 0.5, 1.0 - UV.y);      // gezeichnet, also in Stufen
	float w = (n(vec2(p.x * 5.0 + saat, p.y * 3.4 - t * 3.2)) - 0.5) * 0.34 * p.y + (n(vec2(p.x * 13.0, p.y * 8.0 - t * 5.5 + saat)) - 0.5) * 0.14 * p.y; float zunge = n(vec2(p.x * 9.0 + saat * 3.0, t * 2.3)) * 0.34;
	float hoch = (0.98 - zunge) * da, breit = 0.34 * sqrt(clamp(p.y * 7.0, 0.0, 1.0)) * pow(clamp(1.0 - p.y / max(hoch, 0.01), 0.0, 1.0), 0.62); float d = breit - abs(p.x + w);
	if (d < 0.0 || da < 0.02) discard;
	vec3 c = d < 0.032 ? vec3(0.006) : (d < 0.085 ? vec3(1.0, 0.07, 0.01) : (d < 0.17 ? vec3(1.3, 0.42, 0.03) : vec3(1.5, 1.15, 0.5))); ALBEDO = zeige(c); ALPHA = 1.0;
}
