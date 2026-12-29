// Leuchtender Umriss um den, der gerade angreift: blau = parieren, gold = ausweichen
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
instance uniform vec3 droh_ton : instance_index(8) = vec3(1.0); instance uniform float droh : instance_index(9) = 0.0;
void vertex() {
	vec3 v = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, n = MODELVIEW_NORMAL_MATRIX * NORMAL; vec4 c = PROJECTION_MATRIX * vec4(v, 1.0), h = PROJECTION_MATRIX * vec4(v + normalize(v) * 0.16, 1.0);
	c.xy += normalize(n.xy + vec2(1e-5)) * droh * 6.0 * 2.0 / 1080.0 * vec2(VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, 1.0) * c.w; c.z = h.z / h.w * c.w; POSITION = c;      // etwas nach hinten, damit nur der Rand uebersteht
}
void fragment() { NUR_BILD ALPHA = step(0.02, droh); ALBEDO = droh_ton; ALBEDO = zeige(ALBEDO); }
