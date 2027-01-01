// Schnee: weiche Flocken, die schraeg um den Ninja treiben. Dunkler Rand, damit sie auch vor weissem Grund stehen
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
global uniform vec3 spielerort;
varying float art;
float h(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
void vertex() {
	float i = float(INSTANCE_ID); vec3 kiste = vec3(26.0, 10.0, 24.0), b = vec3(h(i), h(i + 31.0), h(i + 67.0)) * kiste, f = vec3(-2.3, -1.7, 0.9) * (0.7 + 0.6 * h(i + 9.0)); b += f * TIME + vec3(sin(TIME * 0.9 + i), 0.0, cos(TIME * 0.7 + i * 1.7)) * 0.35;
	vec3 m = vec3(spielerort.x, 0.0, spielerort.z) - vec3(kiste.x, 0.0, kiste.z) * 0.5, o = m + mod(b - m, kiste); o.y = mod(b.y, kiste.y); art = h(i + 3.0);
	vec3 z = normalize(CAMERA_POSITION_WORLD - o), q = normalize(cross(vec3(0.0, 1.0, 0.0), z)); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(o + (q * VERTEX.x + cross(z, q) * VERTEX.y) * (0.06 + 0.1 * art * art), 1.0);
}
void fragment() { NUR_BILD float d = length(UV - 0.5) * 2.0; ALPHA = smoothstep(1.0, 0.8, d) * 0.9; ALBEDO = zeige(d > 0.62 ? vec3(0.3, 0.4, 0.55) : vec3(1.0)); }
