// Anzeige: Textur als Deckkraft, franst beim Verschwinden aus. COLOR.a = Rest
shader_type canvas_item;
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
varying vec4 f; varying vec2 p;
void vertex() { f = COLOR; p = VERTEX; }
void fragment() { float n = texture(rausch, p / 420.0).g; COLOR = vec4(f.rgb, smoothstep(0.35, 0.6, texture(TEXTURE, UV).r) * smoothstep(0.0, 0.12, f.a * 1.12 - n)); }
