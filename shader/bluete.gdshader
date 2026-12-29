// Treibende Bluetenblaetter um den Ninja, ganz auf der Grafikkarte bewegt
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
global uniform vec3 spielerort;
uniform vec3 ton = vec3(1.0);
varying float art;
float h(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
void vertex() {
	float i = float(INSTANCE_ID); vec3 kiste = vec3(22.0, 5.5, 18.0), b = vec3(h(i), h(i + 31.0), h(i + 67.0)) * kiste; float tempo = 0.6 + 0.7 * h(i + 9.0), z = TIME * tempo + i;
	b += vec3(-1.5, -0.55, 0.6) * TIME * tempo + vec3(sin(z * 1.3), 0.35 * sin(z * 2.1), cos(z * 1.1)) * 0.45;
	vec3 m = vec3(spielerort.x, 0.0, spielerort.z) - vec3(kiste.x, 0.0, kiste.z) * 0.5; vec3 o = m + mod(b - m, kiste); o.y = mod(b.y, kiste.y);
	float g = 0.035 + 0.03 * h(i + 5.0); g *= smoothstep(0.0, 0.3, o.y) * smoothstep(5.5, 4.8, o.y); g *= smoothstep(3.0, 7.0, distance(o, CAMERA_POSITION_WORLD)); art = h(i + 3.0);
	float x = z * 2.3, y = z * 1.7; mat3 R = mat3(vec3(cos(y), 0, -sin(y)), vec3(0, 1, 0), vec3(sin(y), 0, cos(y))) * mat3(vec3(1, 0, 0), vec3(0, cos(x), sin(x)), vec3(0, -sin(x), cos(x)));
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(o + R * (VERTEX * g * vec3(1.0, 1.5, 1.0)), 1.0);
}
void fragment() { NUR_BILD
	vec2 p = (UV - 0.5) * 2.0; float w = fwidth(p.x) + 0.01; float d = length(vec2(p.x * (1.25 + 0.5 * p.y), p.y)) - 0.86 + 0.3 * max(0.0, 0.25 - abs(p.x)) * step(p.y, 0.0);
	ALPHA = smoothstep(w, -w, d); ALPHA *= 0.75; ALBEDO = ton * (0.8 + 0.2 * art);      // ohne Tuscherand, sonst sehen sie aus wie Geschosse
	ALBEDO = zeige(ALBEDO);
}
