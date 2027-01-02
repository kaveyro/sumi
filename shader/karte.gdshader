// Malt auf die Blutkarte. COLOR: r 1 = Blut, 0 = Tusche; g Schwelle; b Dicke; a unter 0.5 = Tropfen statt Spritzer
shader_type canvas_item;
render_mode blend_mix;
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
varying vec4 f;
void vertex() { f = COLOR; }
void fragment() {
	vec2 l = fract(UV * vec2(4.0, 2.0)) - 0.5; float n = texture(rausch, UV * 1.7).g - 0.5;
	float s = f.a > 0.5 ? texture(TEXTURE, UV).r : clamp(1.0 - length(l) * 2.0 + n * 0.22, 0.0, 1.0);
	float a = smoothstep(f.g, f.g + 0.1, s);
	COLOR = f.r < 0.5 && f.b > 0.95 ? vec4(0.0, 0.0, 0.0, a) : vec4(f.r, 1.0 - f.r, f.b, a);      // volle Dicke ohne Blut = Papier wieder sauber
}
