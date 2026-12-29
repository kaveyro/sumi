// Der Titel malt sich selbst: R Tusche, G Zeitpunkt des Pinsels. t 0..1 malen, weg 0..1 verlaufen
shader_type canvas_item;
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
uniform float t = 1.0; uniform float weg = 0.0; uniform vec3 ton = vec3(0.025); uniform float saum = 0.0;
void fragment() {
	vec3 b = texture(TEXTURE, UV).rgb; float n = texture(rausch, UV * vec2(3.0, 1.0)).g, a = b.r * smoothstep(0.0, 0.012, t * 1.03 - b.g);
	if (saum > 0.5) { a = 0.0; for (int i = 0; i < 16; i++) { float w = float(i) * 0.3927; vec3 c = texture(TEXTURE, UV + vec2(cos(w), sin(w) * 3.0) * 0.006).rgb; a = max(a, smoothstep(0.25, 0.5, c.b) * smoothstep(0.0, 0.012, t * 1.03 - c.g)); } }
	COLOR = vec4(ton, a * smoothstep(0.0, 0.1, (1.0 - weg) * 1.1 - n));
}
