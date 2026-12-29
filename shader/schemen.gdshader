// Nachbild beim Sprung: verwischte Tusche
shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
instance uniform float rest = 0.0;
varying vec3 rp;
void vertex() { rp = CUSTOM0.xyz; }
void fragment() { NUR_BILD
	float n = texture(rausch, vec2(rp.y * 0.9, rp.x * 2.0 + rp.z)).b * 0.6 + texture(rausch, rp.xy * 1.2).g * 0.4;
	ALPHA = smoothstep(0.0, 0.15, rest - n) * 0.8; ALBEDO = mix(vec3(0.0, 0.8, 0.26), vec3(0.01, 0.06, 0.07), smoothstep(0.25, 0.7, rest));
	ALBEDO = zeige(ALBEDO);
}
