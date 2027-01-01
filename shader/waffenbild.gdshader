// Waffe im Waffenmenue: das Bild aus dem kleinen Raum, darum ein Tuscherand
shader_type canvas_item;
uniform vec4 rand : source_color = vec4(0.03, 0.03, 0.03, 1.0);
uniform float dick = 5.0;
varying vec4 ton;
void vertex() { ton = COLOR; }
void fragment() {
	vec4 c = texture(TEXTURE, UV); float a = c.a;
	for (int i = 0; i < 16; i++) { float w = 6.2832 * float(i) / 16.0; vec2 r = vec2(cos(w), sin(w)) * TEXTURE_PIXEL_SIZE; a = max(a, max(texture(TEXTURE, UV + r * dick).a, texture(TEXTURE, UV + r * dick * 0.5).a)); }
	vec3 f = c.a > 0.01 ? c.rgb / max(c.a, 0.01) : vec3(0.0); COLOR = vec4(mix(rand.rgb, f * ton.rgb, c.a), a * ton.a);
}
