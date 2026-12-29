// Regen: schraege helle Striche rund um den Ninja
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
global uniform vec3 spielerort;
varying float art;
float h(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
void vertex() {
	float i = float(INSTANCE_ID); vec3 kiste = vec3(26.0, 11.0, 24.0), b = vec3(h(i), h(i + 31.0), h(i + 67.0)) * kiste, f = vec3(-2.6, -21.0, 1.2) * (0.85 + 0.3 * h(i + 9.0)); b += f * TIME;
	vec3 m = vec3(spielerort.x, 0.0, spielerort.z) - vec3(kiste.x, 0.0, kiste.z) * 0.5, o = m + mod(b - m, kiste); o.y = mod(b.y, kiste.y); art = h(i + 3.0);
	vec3 l = normalize(f), q = normalize(cross(l, CAMERA_POSITION_WORLD - o)); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(o + l * VERTEX.y * (0.55 + 0.5 * art) + q * VERTEX.x * 0.011, 1.0);
}
void fragment() { NUR_BILD ALPHA = (0.25 + 0.5 * art) * smoothstep(0.0, 0.4, UV.y) * smoothstep(1.0, 0.9, UV.y); ALBEDO = art > 0.75 ? vec3(0.01, 0.01, 0.03) : vec3(0.85, 0.9, 1.0); ALBEDO = zeige(ALBEDO); }
