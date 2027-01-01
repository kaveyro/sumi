// Gemaltes am Boden des Studios. art 0 = das grosse Rollbild in der Halle: ein Tuschekreis, der sich beim Heimkommen selbst malt, und ein Siegel je besiegtem Meister.  art 1 = The Edge of the Page: rote Sonne ueber Bergen, mit jedem Ende ein Bergzug mehr
shader_type spatial;
render_mode unshaded, blend_mul, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap; uniform sampler2D zeichen : repeat_disable, filter_linear_mipmap;
uniform int art = 0; uniform float malt = 1.0; uniform int fertig = 0; uniform int eigen = 29; uniform int berge = 1; uniform vec2 mass = vec2(12.0, 12.5); uniform vec3 rot = vec3(0.62, 0.012, 0.018);
const int MARKEN[8] = {30, 23, 33, 35, 50, 55, 56, 58};
const vec3 TUSCHE = vec3(0.004, 0.0035, 0.005);
float glyph(int nr, vec2 u) { return (u.x > 0.02 && u.y > 0.02 && u.x < 0.98 && u.y < 0.98) ? smoothstep(0.35, 0.6, textureLod(zeichen, (vec2(float(nr % 4), float(nr / 4)) + u) / vec2(4.0, 16.0), 1.0).r) : 0.0; }
// Siegel: gefuelltes Quadrat, das Zeichen bleibt frei
float stempel(vec2 p, float g, int nr, float w) { p = mat2(vec2(cos(w), sin(w)), vec2(-sin(w), cos(w))) * p; vec2 q = abs(p) / (g * 0.5); float n = texture(rausch, p * 0.9 + float(nr)).r - 0.5, m = texture(rausch, p * 3.7).g; float k = pow(pow(q.x, 7.0) + pow(q.y, 7.0), 1.0 / 7.0) + n * 0.1; return smoothstep(1.0, 0.95, k) * (1.0 - glyph(nr, p / (g * 0.84) + 0.5)) * smoothstep(0.16, 0.3, m + 0.06); }
void fragment() { NUR_BILD
	vec2 p = (UV - 0.5) * mass; vec3 c = TUSCHE; float a = 0.0;
	if (art == 0) {
		vec2 m = p - vec2(0.0, 0.1); float r = length(m), w = fract(atan(m.x, m.y) / 6.28318 + 0.04);      // beginnt unten und laeuft einmal herum
		float n = texture(rausch, m * 0.07).r - 0.5, mr = 4.0 + 0.32 * sin(w * 5.2 + 0.6) + n * 0.5, br = mix(0.72, 0.3, w) * (1.0 + 0.5 * n) * smoothstep(0.0, 0.035, w + 0.012);
		float haar = texture(rausch, vec2((r - mr) * 0.9 + 0.3, w * 0.55)).g, haar2 = texture(rausch, vec2((r - mr) * 2.6, w * 0.9 + 0.4)).r, trocken = smoothstep(0.3, 1.0, w) * 0.72;
		float q = abs(r - mr) / br, strich = smoothstep(1.0, 0.9, q + (haar - 0.5) * 0.35) * smoothstep(trocken - 0.16, trocken + 0.1, mix(haar, haar2, 0.45) + 0.16), da = smoothstep(0.0, 0.02, malt * 0.965 - w - (haar - 0.5) * 0.03);
		a = strich * da; float sp = texture(rausch, m * 0.31 + 0.2).b; a = max(a, smoothstep(0.7, 0.72, texture(rausch, m * 0.23).g - 0.34 * smoothstep(0.35, 1.7, abs(r - mr))) * step(0.52, texture(rausch, m * 0.05 + 0.6).r) * da * 0.9 * step(0.0, sp));
		float s = 0.0; for (int i = 0; i < 8; i++) if ((fertig & (1 << i)) != 0) { vec2 o = vec2(i < 4 ? -5.2 : 5.2, -4.65 + 1.25 * float(i % 4)); s = max(s, stempel(p - o, 0.98, MARKEN[i], 0.05 * sin(float(i) * 2.4))); }
		s = max(s, stempel(p - vec2(2.6, 5.0), 1.25, eigen, -0.04) * step(0.99, malt)); c = mix(c, rot, step(0.02, s)); a = max(a, s * 0.95);
	} else {
		vec2 m = p - vec2(0.0, -3.4); float r = length(m), n = texture(rausch, m * 0.06).r - 0.5, haar = texture(rausch, vec2(m.x * 0.05 + 0.3, m.y * 0.55)).g;      // die Sonne, waagrecht gestrichen
		float s = smoothstep(4.7, 4.55, r + n * 0.9 + (haar - 0.5) * 0.35) * mix(1.0, smoothstep(0.3, 0.46, haar + 0.1), smoothstep(-1.0, 4.4, m.y + m.x * 0.4)); s = max(s, smoothstep(0.7, 0.72, texture(rausch, m * 0.19 + 0.4).g - 0.12 * smoothstep(4.6, 6.6, r)) * step(0.5, texture(rausch, m * 0.045 + 0.1).r) * smoothstep(7.2, 5.0, r) * step(4.5, r)); a = s * 0.96; c = rot;
		for (int i = 0; i < 6; i++) if (i < berge) {
			float f = float(i), x = p.x + f * 7.3, k = 0.6 * sin(x * 0.31 + f * 2.1) + 0.42 * sin(x * 0.83 + f * 4.0) + 0.2 * sin(x * 2.1 + f) + 0.5 * (texture(rausch, vec2(x * 0.045, f * 0.17)).r - 0.5), kamm = -0.9 + 1.25 * f - k * 1.5, t = p.y - kamm;
			float seite = smoothstep(17.0, 9.0, abs(p.x) + 3.0 * (texture(rausch, p * 0.05).g - 0.5)), h = texture(rausch, vec2(x * 0.5, t * 0.07)).g, b = smoothstep(0.0, 0.06, t) * smoothstep(2.3, 0.1, t + (h - 0.5) * 1.6) * seite; b *= mix(0.5, 0.97, smoothstep(0.0, 4.0, f)) * mix(0.75, 1.0, h);
			c = mix(c, TUSCHE, b); a = max(a, b);
		}
	}
	ALBEDO = mix(vec3(1.0), zeige(c), clamp(a, 0.0, 1.0));      // malnehmen: Schatten und Blut bleiben auf dem Papier sichtbar
}
