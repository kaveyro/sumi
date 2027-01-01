// Sprengung eines Siegels: Ringe, Strahlen und Zeichenreste in Jade, der Kern glueht weiss. am_boden = liegende Druckwelle
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
uniform sampler2D bild : repeat_disable, filter_linear_mipmap;
instance uniform float t = 0.0; instance uniform float am_boden = 0.0; instance uniform float saat = 0.0; instance uniform vec3 ton = vec3(0.0, 1.0, 0.22);
float glyphe(vec2 q, float n) { if (any(lessThan(q, vec2(0.0))) || any(greaterThan(q, vec2(1.0)))) return 0.0; return texture(bild, (q + vec2(mod(n, 4.0), floor(n / 4.0))) * vec2(0.25, 1.0 / 12.0)).r; }
void fragment() { NUR_BILD
	vec2 p = (UV - 0.5) * 2.0; float r = length(p), w = atan(p.y, p.x), auf = 1.0 - pow(1.0 - clamp(t, 0.0, 1.0), 4.0), weg = smoothstep(0.3, 1.0, t), f = fwidth(r) * 1.5;
	float n = texture(rausch, vec2(w * 0.32 + saat, r * 0.4 - t * 0.3)).g; float a = 0.0, h = 0.0;
	float r1 = 0.94 * auf, b1 = 0.06 * (1.0 - weg) + 0.004; float ring = smoothstep(b1 + f, b1, abs(r - r1 + (n - 0.5) * 0.09 * (1.0 - am_boden * 0.5))) * step(weg * 0.9, n + 0.12); a = max(a, ring); h = max(h, ring * step(abs(r - r1), b1 * 0.35));
	float r2 = 0.66 * auf; float ring2 = smoothstep(0.012 + f, 0.012, abs(r - r2)) * step(weg, 0.75); a = max(a, ring2);
	if (am_boden < 0.5) {
		float z = pow(abs(sin(w * 7.0 + saat * 9.0) * cos(w * 4.0 + saat * 5.0)), 3.0); float stern = smoothstep(f, 0.0, r - (0.12 + 0.9 * z) * auf * (1.0 - weg * 1.05)); a = max(a, stern); h = max(h, smoothstep(f, 0.0, r - (0.08 + 0.5 * z) * auf * (1.0 - weg * 1.4)));
	} else {
		float k = floor((w / 6.2832 + 0.5) * 8.0); float wk = (k + 0.5) / 8.0 * 6.2832 - 3.1416; vec2 m = vec2(cos(wk), sin(wk)) * 0.79 * auf; vec2 q = p - m; q = mat2(vec2(cos(wk + 1.5708), -sin(wk + 1.5708)), vec2(sin(wk + 1.5708), cos(wk + 1.5708))) * q; a = max(a, glyphe(q / (0.24 * auf + 0.01) + 0.5, 11.0 + mod(k * 5.0 + floor(saat * 9.0), 17.0)) * (1.0 - weg) * step(weg, n + 0.2));
	}
	ALPHA = clamp(a, 0.0, 1.0); ALBEDO = mix(ton * 1.3, vec3(2.2), h);
	ALBEDO = zeige(ALBEDO);
}
