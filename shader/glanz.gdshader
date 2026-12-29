// Vierzackiger Stern: Aufblitzen der Klinge und Funken beim Klingenprall. Weiss mit Tuscherand.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
instance uniform float t = 0.0; instance uniform float zacken = 0.0; instance uniform vec3 ton = vec3(1.0);
float stern(vec2 p, float d) {
	float a = max(0.0, 1.0 - abs(p.x)) * d, b = max(0.0, 1.0 - abs(p.y)) * d; float s = max(a * a - abs(p.y) * 1.0, b * b - abs(p.x) * 1.0);
	if (zacken > 0.5) { float w = atan(p.y, p.x), r = length(p); float z = pow(abs(sin(w * 6.5 + zacken * 7.0)) * abs(cos(w * 4.0 + zacken * 3.0)), 5.0); s = max(s, (0.16 + 0.8 * z) * d * 1.6 - r); }
	return s; }
void fragment() { NUR_BILD
	vec2 p = (UV - 0.5) * 2.0; float g = sin(clamp(t, 0.0, 1.0) * 3.14159); float d = 0.42 * g; float s = stern(p, d), r = stern(p, d + 0.13 * g);
	ALPHA = step(0.0, r) * step(0.02, g); float k = step(0.0, stern(p, d * 0.62)); vec3 rd = ton.x > 0.99 && ton.y > 0.99 ? vec3(0.004) : ton * 1.1; ALBEDO = mix(rd, mix(ton * 1.3, vec3(2.0), k), step(0.0, s));
	ALBEDO = zeige(ALBEDO);
}
