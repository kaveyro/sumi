// Der Radierring des Malers: eine helle, ausgefranste Kante laeuft ueber das Blatt, vorn ein goldener Saum, dahinter Kruemel
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap; instance uniform float r = 0.0;
void fragment() { NUR_BILD
	vec2 q = (UV - 0.5) * 30.0; float l = length(q), w = atan(q.y, q.x), n = texture(rausch, q * 0.11).r, m = texture(rausch, vec2(w * 1.3, l * 0.05 - r * 0.03)).g;
	float d = r - l + (n - 0.5) * 0.35, saum = smoothstep(-0.02, 0.05, d) * smoothstep(0.24, 0.16, d), band = smoothstep(0.1, 0.16, d) * smoothstep(1.1, 0.5, d + m * 0.6), kruem = step(0.67, texture(rausch, q * 0.9).g) * smoothstep(0.6, 0.9, d) * smoothstep(2.3, 1.2, d);
	ALPHA = clamp(max(saum, max(band, kruem)), 0.0, 1.0); ALBEDO = zeige(mix(mix(vec3(0.95), vec3(0.12), kruem * (1.0 - band)), vec3(1.5, 0.6, 0.06), saum));
}
