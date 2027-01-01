// Wellenring am Boden: laeuft nach aussen, vorn scharf und hell, dahinter Schaum. r = Radius im Verhaeltnis zum Blatt
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
instance uniform float r = 0.0; instance uniform float weg = 0.0; instance uniform float weit = 8.0; instance uniform vec3 ton = vec3(1.0, 0.42, 0.02); instance uniform float saat = 0.0;
void fragment() { NUR_BILD
	vec2 p = (UV - 0.5) * 2.0; float d = length(p) * weit, w = atan(p.y, p.x), R = r * weit; float n = texture(rausch, vec2(w * 0.955 + saat, d * 0.12 - r)).g; float x = R - d + (n - 0.5) * 0.22; float f = fwidth(d) * 1.4;
	float vorn = smoothstep(-f, f, x) * smoothstep(0.2 + f, 0.2, x); float dunkel = smoothstep(-0.1 - f, -0.1 + f, x) * smoothstep(0.34 + f, 0.34, x); float schaum = smoothstep(0.0, 0.1, x) * smoothstep(1.5, 0.2, x) * smoothstep(0.45, 0.62, n + 0.25 * (1.0 - x / 1.5));
	float a = max(max(dunkel, vorn), schaum * 0.6) * (1.0 - weg); vec3 c = mix(vec3(0.02), ton * 1.5, max(vorn, schaum * 0.7)); c = mix(c, vec3(2.0, 1.8, 1.4), vorn * smoothstep(0.12, 0.02, abs(x - 0.1)) * 0.6);
	ALPHA = clamp(a, 0.0, 1.0); ALBEDO = zeige(c);
}
