// Zeigt eine fertige Karte mit hartem Schatten. cut > 0: zerteilt, die Haelften gleiten auseinander
shader_type canvas_item;
uniform sampler2D karte : repeat_disable, filter_linear_mipmap;
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
uniform vec2 mass = vec2(660.0, 830.0);
uniform vec2 gr = vec2(420.0, 590.0);
uniform float cut = 0.0; uniform float kipp = -0.5; uniform float schatten = 10.0;
vec4 hol(vec2 p) { vec2 u = p / gr + 0.5; return all(greaterThan(u, vec2(0.0))) && all(lessThan(u, vec2(1.0))) ? texture(karte, u) : vec4(0.0); }
vec4 mit(vec2 p) { vec4 k = hol(p); float s = hol(p - vec2(schatten, schatten)).a; return vec4(mix(vec3(0.02), k.rgb, k.a), max(k.a, s * 0.9)); }
void fragment() {
	vec2 p = (UV - 0.5) * mass;
	if (cut <= 0.0) COLOR = mit(p);
	else {
		vec2 l = vec2(cos(kipp), sin(kipp)), n = vec2(-l.y, l.x), s = n * (4.0 + 70.0 * cut * cut) + l * (8.0 + 90.0 * cut); vec4 a = dot(p - s, n) > 0.0 ? mit(p - s) : vec4(0.0), b = dot(p + s, n) < 0.0 ? mit(p + s) : vec4(0.0);
		COLOR = a.a > b.a ? a : b; COLOR = mix(COLOR, vec4(1.0), step(abs(dot(p, n)), 7.0 * (1.0 - cut * 5.0)) * step(cut, 0.2)); COLOR.a *= smoothstep(-0.05, 0.05, texture(rausch, p / 380.0).g + 0.1 - smoothstep(0.4, 1.0, cut) * 1.2);
	}
}
