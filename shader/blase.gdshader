// Luftblase unter Wasser: schaut immer zur Kamera, Tuscherand und ein Glanzlicht
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
instance uniform float g = 1.0; instance uniform float saat = 0.0;
void vertex() { MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * g, INV_VIEW_MATRIX[1] * g, INV_VIEW_MATRIX[2] * g, MODEL_MATRIX[3]); }
void fragment() { NUR_BILD
	vec2 p = (UV - 0.5) * 2.2; float w = atan(p.y, p.x); float d = length(p) + 0.035 * sin(w * 3.0 + TIME * 4.0 + saat); float f = fwidth(d) * 1.4;
	float rand = smoothstep(1.0 + f, 1.0, d) * smoothstep(0.86 - f, 0.86, d), innen = smoothstep(0.9, 0.82, d); float licht = smoothstep(0.24 + f, 0.24, length(p - vec2(-0.36, -0.38))) + smoothstep(0.1 + f, 0.1, length(p - vec2(0.4, 0.42)));
	ALPHA = clamp(rand + innen * (0.26 + 0.3 * d * d) + licht * innen, 0.0, 1.0); ALBEDO = zeige(mix(mix(vec3(0.1, 0.72, 1.0), vec3(0.01, 0.03, 0.06), rand), vec3(1.7), licht * innen));
}
