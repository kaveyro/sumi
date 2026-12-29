shader_type canvas_item;
uniform sampler2D pinsel : repeat_enable, filter_linear_mipmap;
uniform float wert = 1.0; uniform float nach = 1.0; uniform float saat = 0.0; uniform float innen = 0.0; uniform vec3 farbton = vec3(0.02);
void fragment() {
	vec4 p = texture(pinsel, vec2(UV.x * 0.7 + saat, UV.y * 0.8 + saat)); float r = (p.g - 0.5) * 0.06; float x = UV.x + r * 0.5;
	float form = smoothstep(0.0, 0.1, UV.y - 0.12 - 0.1 * (p.b - 0.5) - 0.08 * UV.x + r) * smoothstep(0.0, 0.1, 0.9 - UV.y - 0.08 * UV.x + r) * smoothstep(0.0, 0.012, x - 0.01 * p.b);
	float v = smoothstep(wert + 0.012, wert, x + (p.b - 0.5) * 0.045), n = smoothstep(nach + 0.012, nach, x + (p.b - 0.5) * 0.045), ganz = smoothstep(1.0, 0.985, x + (p.b - 0.5) * 0.05);
	float trocken = step(0.13 + 0.35 * smoothstep(0.55, 1.0, UV.x), p.r);
	float a = form * max(max(v * max(trocken, 0.0), n * 0.45 * step(0.4, p.r)), ganz * 0.13); float in_ = smoothstep(wert - innen - 0.006, wert - innen + 0.006, x + (p.b - 0.5) * 0.045) * step(0.001, innen) * v; float schr = step(0.45, fract((UV.x * 26.0 + UV.y * 1.6)));
	COLOR = vec4(mix(farbton, mix(vec3(0.82, 0.4, 0.12), vec3(0.98, 0.72, 0.4), schr), in_), max(a, in_ * form * 0.9));
}
