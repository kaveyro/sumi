// Schriftzeichen in der Welt: weisser Pinselzug mit Tuscherand
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
uniform sampler2D bild : repeat_disable, filter_linear_mipmap;
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
instance uniform float nr = 0.0;
instance uniform float weg = 0.0;
instance uniform vec3 innen = vec3(0.95);
float z(vec2 q, float nr_) { vec2 a = (clamp(q, 0.004, 0.996) + vec2(mod(nr_, 4.0), floor(nr_ / 4.0))) * vec2(0.25, 1.0 / 18.0); return texture(bild, a).r; }
void fragment() { NUR_BILD
	vec2 q = (UV - 0.5) * 1.14 + 0.5; float m = z(q, nr), r = m;
	for (int i = 0; i < 16; i++) { float w = float(i) * 0.3927; r = max(r, max(z(q + vec2(cos(w), sin(w)) * 0.03, nr), z(q + vec2(cos(w), sin(w)) * 0.058, nr))); }
	float n = texture(rausch, UV * 0.8 + nr * 0.13).g; ALPHA = r * step(weg, n + 0.001); ALBEDO = mix(vec3(0.015), innen, smoothstep(0.35, 0.65, m));
	ALBEDO = zeige(ALBEDO);
}
