// Blutstoss und Tuscheklecks als Bild zur Kamera
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
uniform sampler2D bild : repeat_disable, filter_linear_mipmap;
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
global uniform vec3 spielerort;
instance uniform float nr = 0.0;
instance uniform float t = 0.0;
instance uniform float rot = 1.0;
void fragment() { NUR_BILD
	vec2 p = UV - 0.5; float auf = 1.0 - pow(1.0 - clamp(t / 0.22, 0.0, 1.0), 3.0); vec2 q = p / mix(0.3, 1.0, auf) + 0.5;
	float s = (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) ? 0.0 : texture(bild, (q + vec2(mod(nr, 4.0), floor(nr / 4.0))) * vec2(0.25, 0.5)).r;
	float weg = smoothstep(0.35, 1.0, t); float sw = mix(0.1, 0.95, weg);
	float n = texture(rausch, UV * 1.3 + nr * 0.2).g;
	ALPHA = smoothstep(sw, sw + 0.07, s) * step(weg * 0.8, n + 0.15);
	vec3 zk = normalize(CAMERA_POSITION_WORLD - spielerort), wo = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz - spielerort; ALPHA *= smoothstep(0.42, 0.62, length(cross(wo, zk)) + (n - 0.5) * 0.3);      // der Ninja bleibt frei
	float tief = smoothstep(0.45, 0.8, s + n * 0.25);
	float rand = smoothstep(sw + 0.17, sw + 0.12, s); float gl = smoothstep(0.7, 0.72, n) * smoothstep(0.75, 0.8, s) * (1.0 - weg);
	ALBEDO = mix(vec3(0.002), mix(mix(mix(vec3(0.72, 0.001, 0.003), vec3(0.3, 0.0, 0.001), step(0.5, tief)), vec3(1.0, 0.7, 0.7), gl), vec3(0.05, 0.0, 0.0), rand), max(rot, 0.0));
	if (rot < -0.5) ALBEDO = mix(mix(vec3(1.0), vec3(0.6, 0.74, 0.92), step(0.5, tief)), vec3(0.09, 0.15, 0.3), rand);      // Schnee
	ALBEDO = zeige(ALBEDO);
}
