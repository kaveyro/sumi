// Papierstreifen mit leuchtendem Schriftzeichen. glut = wie stark er brennt
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
#include "res://shader/lage.gdshaderinc"
uniform sampler2D bild : repeat_disable, filter_linear_mipmap;
uniform vec3 ton = vec3(0.0, 1.0, 0.3);
uniform float weht = 1.0;
global uniform vec3 spielerort;
instance uniform float glut = 0.0; instance uniform float nr_ = 28.0;
varying flat float nr; varying float puls;
void vertex() {
	float i = float(INSTANCE_ID); nr = weht > 0.5 ? 11.0 + mod(i * 7.0, 17.0) : nr_; vec3 o = MODEL_MATRIX[3].xyz; float u = 0.5 - VERTEX.y; puls = 0.75 + 0.25 * sin(TIME * 1.7 + i * 2.1);
	if (weht > 0.5) { float s = sin(TIME * 1.4 + o.x * 0.7 + i) * 0.5 + sin(TIME * 3.1 + i * 1.7) * 0.2; VERTEX.z += s * u * u * 0.5; VERTEX.x += s * u * 0.12; }
}
void fragment() { NUR_BILD
	if (weht > 0.5) { vec3 zk = normalize(CAMERA_POSITION_WORLD - spielerort), d = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz - spielerort; float u = dot(d, zk); if (u > 0.6 && length(d - zk * u) < 2.6) discard; }      // nie zwischen Kamera und Kampf
	vec2 p = abs(UV - 0.5) * vec2(0.42, 1.0); float d = min(0.21 - p.x, 0.5 - p.y); vec2 q = vec2((UV.x - 0.5) * 0.42 / 0.36 + 0.5, (UV.y - 0.45) / 0.36 + 0.5); float g = 0.0;
	if (all(greaterThan(q, vec2(0.0))) && all(lessThan(q, vec2(1.0)))) g = texture(bild, (q + vec2(mod(nr, 4.0), floor(nr / 4.0))) * vec2(0.25, 1.0 / 12.0)).r;
	float l = step(abs(p.x - 0.16), 0.008) + step(p.x, 0.07) * step(abs(abs(UV.y - 0.5) - 0.37), 0.012) + step(p.x, 0.12) * step(abs(abs(UV.y - 0.5) - 0.42), 0.01); float s = max(smoothstep(0.35, 0.6, g), min(l, 1.0));
	vec3 papier = mix(vec3(0.02, 0.045, 0.045), vec3(0.0, 0.2, 0.07), glut); ALBEDO = mix(d < 0.022 ? vec3(0.004) : papier, ton * (1.05 + 0.7 * glut) + glut * 0.5 * puls, s); ALPHA = 1.0;
	ALBEDO = zeige(ALBEDO);
}
