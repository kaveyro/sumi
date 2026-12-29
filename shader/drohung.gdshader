// Schatten unter dem springenden Torwaechter: waechst, bis er landet
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
instance uniform float t = 0.0;
void fragment() { NUR_BILD
	float r = length((UV - 0.5) * 2.0), f = fwidth(r) * 1.3, g = mix(0.25, 0.97, smoothstep(0.1, 0.95, t));
	float schatten = smoothstep(g + f, g - 0.12, r), rand = smoothstep(0.022 + f, 0.022, abs(r - 0.965)) * smoothstep(0.35, 0.6, t);
	ALPHA = max(schatten * 0.62, rand); ALBEDO = mix(vec3(0.006), vec3(1.0, 0.36, 0.015) * 1.3, rand);
	ALBEDO = zeige(ALBEDO);
}
