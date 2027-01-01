// Gabenkarte als Manga-Bild: oben die Szene mit dem Muster der Schule, unten Papier fuer den Text. an = ausgewaehlt
shader_type canvas_item;
#include "res://shader/muster.gdshaderinc"
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
uniform sampler2D szene : repeat_disable, filter_linear_mipmap;
uniform sampler2D spritzer : repeat_disable, filter_linear_mipmap;
uniform float an = 0.0; uniform float saat = 0.0; uniform float t = 0.0;
uniform int art = 0;      // 0 Klinge, 1 Wind, 2 Licht, 3 Blut, 4 Herz
const vec2 G = vec2(420.0, 590.0);
void fragment() {
	vec2 p = UV * G; float n = texture(rausch, p / 300.0 + saat).r - 0.5, f = texture(rausch, p / 90.0 + saat).g - 0.5;
	vec3 papier = blattfarbe(), schwarz = vec3(0.025); vec2 q = min(p, G - p); float rand = min(q.x, q.y) + n * 3.0 + f * 1.5;
	vec3 c = papier * (1.0 - 0.06 * smoothstep(420.0, 640.0, p.y + (p.x - 210.0) * 0.35));      // unter dem Text glattes Papier, kein Raster
	// Bild
	float unten = 338.0 - (p.x - 210.0) * 0.1; float d = min(min(p.x - 17.0, 403.0 - p.x), min(p.y - 17.0, unten - p.y)) + n * 3.0;
	if (d > 0.0) {
		vec2 m = p - vec2(215.0, 170.0); float l = 0.0, g = 0.0;
		if (art == 0) { vec2 s = mat2(vec2(0.82, 0.57), vec2(-0.57, 0.82)) * m; l = tempo(s + vec2(900.0, 0.0), 9.0, t); g = smoothstep(0.0, 260.0, s.y + 90.0) * 0.35; }
		else if (art == 1) { l = tempo(vec2(-m.x + 700.0, m.y + 16.0 * sin(m.x * 0.013 + 0.6)), 7.0, t * 1.6); g = smoothstep(200.0, -120.0, m.y) * 0.3; }
		else if (art == 2) { l = strahlen(m, 90.0, 105.0, t); g = smoothstep(60.0, 260.0, length(m)) * 0.3; }
		else if (art == 3) { l = strahlen(m + vec2(0.0, 60.0), 54.0, 125.0, t * 0.6); g = smoothstep(-60.0, 190.0, m.y) * 0.5; }
		else { float w = length(m - vec2(0.0, -10.0)); l = smoothstep(1.5, 0.0, abs(fract(w / 46.0 - t * 0.55) - 0.5) * 46.0 - 3.0 * (1.0 - w / 330.0)) * step(80.0, w); g = 0.12 + 0.25 * smoothstep(100.0, 260.0, w); }
		float zu = smoothstep(0.35, 0.65, an + (texture(rausch, p / 500.0).g - 0.5) * 0.5 * step(0.01, an) * step(an, 0.99));
		vec3 schule = art == 0 ? vec3(0.36, 0.56, 0.86) : art == 1 ? vec3(0.2, 0.74, 0.56) : art == 2 ? vec3(0.98, 0.7, 0.2) : art == 3 ? vec3(0.9, 0.84, 0.8) : vec3(0.95, 0.56, 0.62);      // jede Schule hat ihre Farbe
		vec3 hell = mix(mix(mix(papier, schule, 0.85), schule * 0.55, raster(p, 6.0, g)), schwarz, l), dunkel = mix(mix(schwarz, vec3(0.42), raster(p, 6.0, g * 0.8)), mix(papier, schule, 0.9), l); vec3 b = mix(hell, dunkel, zu);
		if (art == 3) { vec2 u = (m + vec2(40.0, 20.0)) / 430.0 + 0.5; if (all(greaterThan(u, vec2(0.01))) && all(lessThan(u, vec2(0.99)))) b = mix(b, vec3(0.8, 0.02, 0.035), smoothstep(0.36, 0.46, texture(spritzer, (u + vec2(2.0, 0.0)) / vec2(4.0, 2.0)).r)); }
		float gr = 1.0 + 0.07 * an; vec2 u = (m + vec2(0.0, -4.0)) / (vec2(462.0, 330.0) * gr) + 0.5; vec4 z = all(greaterThan(u, vec2(0.0))) && all(lessThan(u, vec2(1.0))) ? texture(szene, u) : vec4(0.0);
		// heller Saum trennt die schwarze Figur vom Grund
		float saum = z.a; for (int i = 0; i < 12; i++) { float w = float(i) * 0.5236; vec2 v = u + vec2(cos(w), sin(w)) * 4.0 / (vec2(462.0, 330.0) * gr); if (all(greaterThan(v, vec2(0.0))) && all(lessThan(v, vec2(1.0)))) saum = max(saum, texture(szene, v).a); }
		b = mix(b, papier, smoothstep(0.35, 0.65, saum)); b = mix(b, z.rgb * papier / vec3(0.955, 0.95, 0.94), smoothstep(0.35, 0.65, z.a)); c = mix(schwarz, b, smoothstep(4.0, 5.0, d));
	}
	c = mix(c, schwarz, smoothstep(1.0, 0.0, rand - mix(6.0, 9.0, an))); COLOR = vec4(c, smoothstep(0.5, 1.5, rand));
}
