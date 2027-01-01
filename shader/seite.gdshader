// Unter Text bleibt das Papier glatt, Punktraster nur hinter dem Ninja.
// Pausenmenue als Manga-Seite: links der Ninja, oben der angehaltene Kampf, darunter Eintraege und Gaben. auf = Sekunden seit dem Oeffnen
shader_type canvas_item;
#include "res://shader/muster.gdshaderinc"
uniform sampler2D schirm : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D ninja : repeat_disable, filter_linear_mipmap;
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
uniform vec2 mass = vec2(1920.0, 1080.0); uniform vec2 mitte = vec2(0.5); uniform float auf = 9.0; uniform float t = 0.0;
const float NEIG = 0.16;
float ein(float ab) { float x = clamp((auf - ab) / 0.2, 0.0, 1.0); return pow(1.0 - x, 3.0); }
float kante(float y) { return 690.0 - NEIG * (y - 540.0); }
void fragment() {
	vec2 p = UV * mass; vec3 papier = blattfarbe(), schwarz = vec3(0.025), c = papier; float n = (texture(rausch, p / 420.0).r - 0.5) * 5.0; float b = mass.x;
	vec2 pa = p + vec2(900.0 * ein(0.0), 0.0), pb = p + vec2(0.0, 500.0 * ein(0.05)), pc = p - vec2(1500.0 * ein(0.09), 0.0), pd = p - vec2(0.0, 400.0 * ein(0.14));
	float da = (kante(pa.y) - pa.x) * 0.987 + n;
	float ob = 318.0 - 0.055 * (pb.x - 1300.0), un = 846.0 + 0.035 * (pc.x - 1300.0);
	float db = min((pb.x - kante(pb.y) - 20.0) * 0.987, ob - pb.y) + n, dc = min(min((pc.x - kante(pc.y) - 20.0) * 0.987, b + 40.0 - pc.x), min(pc.y - (318.0 - 0.055 * (pc.x - 1300.0)) - 18.0, un - pc.y)) + n, dd = min((pd.x - kante(pd.y) - 20.0) * 0.987, pd.y - (846.0 + 0.035 * (pd.x - 1300.0)) - 18.0) + n;
	if (da > 0.0) {
		float gross = 0.535 * max(1.0, mass.y / 1080.0);      // hohe Bildformate: der Ninja fuellt weiter die ganze Hoehe
		vec2 s = mat2(vec2(0.97, 0.24), vec2(-0.24, 0.97)) * pa; vec3 g = mix(schwarz, vec3(0.4), raster(pa, 9.0, smoothstep(300.0, 1200.0, pa.y) * 0.45)); g = mix(g, papier, tempo(s + vec2(400.0, 0.0), 13.0, t * 0.5));
		vec2 u = (pa - vec2(318.0, 575.0 * gross / 0.535)) / (vec2(1500.0, 2160.0) * gross) + 0.5; vec4 z = all(greaterThan(u, vec2(0.0))) && all(lessThan(u, vec2(1.0))) ? texture(ninja, u) : vec4(0.0);
		float saum = z.a; for (int i = 0; i < 12; i++) { float w = float(i) * 0.5236; vec2 v = u + vec2(cos(w), sin(w)) * 7.0 / (vec2(1500.0, 2160.0) * gross); if (all(greaterThan(v, vec2(0.0))) && all(lessThan(v, vec2(1.0)))) saum = max(saum, texture(ninja, v).a); }
		g = mix(g, papier, smoothstep(0.35, 0.65, saum)); g = mix(g, z.rgb * papier / vec3(0.955, 0.95, 0.94), smoothstep(0.35, 0.65, z.a)); c = mix(schwarz, g, smoothstep(7.0, 8.2, da));
	} else if (db > 0.0) { vec2 u = mitte + (pb - vec2(0.5 * (b + 720.0), 175.0)) / (mass * 1.15); c = mix(schwarz, textureLod(schirm, u, 0.0).rgb, smoothstep(7.0, 8.2, db)); }
	else if (dc > 0.0) c = mix(schwarz, papier * (1.0 - 0.07 * smoothstep(b * 0.72, b * 1.1, pc.x + (pc.y - 600.0) * 0.7)), smoothstep(7.0, 8.2, dc));
	else if (dd > 0.0) c = mix(schwarz, papier * 0.93, smoothstep(7.0, 8.2, dd));
	COLOR = vec4(c, smoothstep(0.0, 0.12, auf));
}
