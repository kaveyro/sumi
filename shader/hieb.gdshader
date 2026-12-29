// Schwertstrich im Anime-Stil: scharfe Sichel mit weissgluehendem Kern, schwarzer (nach Treffern roter) Koerper, der sich in Tempolinien aufloest
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
uniform sampler2D pinsel : repeat_enable, filter_linear_mipmap;
uniform float von; uniform float bis; uniform float radius = 2.2; uniform float breite = 0.8;
uniform float gerade = 0.0; uniform float t = 0.0; uniform float rot = 0.0; uniform float saat = 0.0; uniform vec3 ton = vec3(0.0); uniform float gefaerbt = 0.0;
varying float u; varying float v;
void vertex() {
	u = UV.x; v = UV.y; float w = mix(von, bis, u);
	float b = breite * 1.12 * pow(sin(3.1416 * pow(clamp(u * 0.985 + 0.008, 0.0, 1.0), 1.7)), 0.9);
	float r = radius * mix(0.84, 1.03, smoothstep(0.0, 0.6, u)) - b * v; VERTEX = gerade > 0.0 ? vec3((v - 0.5) * b, 0.0, -u * gerade) : vec3(-sin(w) * r, 0.0, -cos(w) * r);
}
void fragment() { NUR_BILD
	float kopf = clamp(t / 0.17, 0.0, 1.0), ende = smoothstep(0.22, 1.0, t), q = gerade > 0.0 ? abs(v - 0.5) * 2.0 : v;
	float s = texture(pinsel, vec2(u * 0.12 + saat, q * 0.8 + saat * 3.0)).r, s2 = texture(pinsel, vec2(u * 0.07 - saat, q * 1.7)).g; float n = s * 0.6 + s2 * 0.4;
	float hinten = (1.0 - u) * mix(0.55, 1.25, ende);      // zum Anfang des Zuges hin loest er sich zuerst auf
	float w = fwidth(q) * 1.2 + 0.004, koerper = 1.02 - ende * 1.1 - hinten * 0.55 + (n - 0.5) * (0.35 + 1.1 * ende + hinten * 0.6);
	float a = smoothstep(kopf + 0.002, kopf - 0.012, u) * smoothstep(-w, w, koerper - q);
	float kern = smoothstep(-w, w, 0.13 * (1.0 - ende * 1.15) * smoothstep(0.05, 0.55, u) + (n - 0.5) * 0.05 - abs(q - (gerade > 0.0 ? 0.0 : 0.23))) * step(0.02, 1.0 - ende);
	float linien = smoothstep(0.62, 0.66, s) * smoothstep(0.35, 0.6, q) * (1.0 - ende);
	vec3 c = mix(vec3(0.003), vec3(0.74, 0.0, 0.012), rot * smoothstep(0.02, 0.12, q)); c = mix(c, ton * 1.05, gefaerbt); c = mix(c, vec3(0.9), linien * 0.55); c = mix(c, vec3(1.7), kern);
	ALPHA = clamp(a, 0.0, 1.0); ALBEDO = c;
	ALBEDO = zeige(ALBEDO);
}
