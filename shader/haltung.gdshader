// Leben eines Gegners als Pinselstrich. Der jadegruene Teil ist innerer Schaden: erreicht er das ganze Leben, bricht die Haltung
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
instance uniform float wert = 0.0; instance uniform float innen = 0.0; instance uniform float da = 0.0;
void fragment() { NUR_BILD
	vec2 p = (UV - 0.5) * 2.0; float n = texture(rausch, UV * vec2(0.6, 0.12)).g - 0.5; float x = UV.x + n * 0.02, y = abs(p.y + n * 0.4);
	float rand = step(abs(p.x), 0.99 + n * 0.04) * step(y, 0.86), u = (x - 0.025) / 0.95, voll = step(0.0, u) * step(u, wert) * step(y, 0.46), in_ = voll * step(wert - innen, u) * step(0.001, innen);
	ALPHA = rand * da; ALBEDO = mix(mix(vec3(0.004), vec3(0.95), voll), vec3(0.0, 0.72, 0.24), in_);
	ALBEDO = zeige(ALBEDO);
}
