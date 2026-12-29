// Gluehwuermchen, Irrlichter und Funken. steig = wie schnell es nach oben geht
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, blend_add;
#include "res://shader/lage.gdshaderinc"
global uniform vec3 spielerort;
uniform vec3 ton = vec3(1.0); uniform float steig = 0.0; uniform float gross = 0.05;
varying float hell;
float h(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
void vertex() {
	float i = float(INSTANCE_ID); vec3 kiste = vec3(24.0, 3.6, 20.0), b = vec3(h(i), h(i + 31.0), h(i + 67.0)) * kiste; float z = TIME * (0.4 + 0.5 * h(i + 9.0)) + i * 3.1;
	b += vec3(sin(z * 1.1) + 0.5 * sin(z * 2.7), 0.35 * sin(z * 1.7), cos(z * 0.9) + 0.4 * sin(z * 2.2)) * 0.7 + vec3(-0.35, 1.0, 0.1) * steig * TIME * (0.6 + 0.8 * h(i + 2.0)); vec3 m = vec3(spielerort.x, 0.0, spielerort.z) - vec3(kiste.x, 0.0, kiste.z) * 0.5, o = m + mod(b - m, kiste); o.y = 0.15 + mod(b.y, kiste.y);
	hell = (steig > 0.1 ? 0.6 + 0.4 * sin(z * 17.0) : smoothstep(-0.3, 0.6, sin(z * 2.3 + i))) * smoothstep(3.7, 2.8, o.y); vec4 v = VIEW_MATRIX * vec4(o, 1.0); v.xy += VERTEX.xy * gross * (0.5 + 0.8 * h(i + 5.0)) * 3.0; POSITION = PROJECTION_MATRIX * v;
}
void fragment() { NUR_BILD float r = length(UV - 0.5) * 2.0; float k = smoothstep(0.34, 0.26, r); ALBEDO = mix(ton * 1.6, vec3(2.2), k * 0.55) * (k + 0.28 * pow(max(1.0 - r, 0.0), 2.0)) * hell; ALPHA = 1.0; ALBEDO = zeige(ALBEDO); }
