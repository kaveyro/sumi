// Uebergang zwischen Raeumen: Tusche laeuft ueber das Blatt. t 0..1 zu, 1..2 auf
shader_type canvas_item;
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
uniform sampler2D pinsel : repeat_enable, filter_linear_mipmap;
uniform float t = 0.0;
void fragment() {
	vec2 p = UV * vec2(1.78, 1.0); float n = texture(rausch, p * 0.55).r * 0.5 + texture(rausch, p * 1.9).g * 0.16, b = texture(pinsel, vec2(p.x * 0.35, p.y * 1.3)).r * 0.16;
	float s = UV.x * 0.8 + UV.y * 0.35 + n * 0.45 + b; float a = t < 1.0 ? smoothstep(0.0, 0.02, t * 1.75 - s) : smoothstep(0.0, 0.02, s - (t - 1.0) * 1.75);
	COLOR = vec4(vec3(0.02), a);
}
