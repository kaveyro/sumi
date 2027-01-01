// Blaetter, Holzsplitter, Steinbroeckchen und Papierfetzen aus zerschlagenen Dingen. INSTANCE_CUSTOM: r Art, g Zufall
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
uniform vec3 laub = vec3(0.3, 0.7, 0.4);
varying flat float art; varying flat float z;
void vertex() { art = INSTANCE_CUSTOM.r; z = INSTANCE_CUSTOM.g; if (art > 0.5 && art < 1.5) { VERTEX.x *= 0.28; } if (art < 0.5) { VERTEX.xy *= vec2(0.7, 1.9); } }
void fragment() { NUR_BILD
	vec2 p = UV * 2.0 - 1.0; float d = art < 0.5 ? length(vec2(p.x * (1.2 + 0.5 * p.y), p.y)) : max(abs(p.x + p.y * (z - 0.5) * 0.5), abs(p.y - p.x * (fract(z * 7.0) - 0.5) * 0.6)) + 0.12;
	ALPHA = smoothstep(0.98, 0.9, d);      // durchsichtig gezeichnet, sonst bekommt jedes Teilchen einen weissen Tuscherand
	vec3 c = art < 0.5 ? laub * (0.45 + 0.6 * z) : (art < 1.5 ? vec3(0.78, 0.66, 0.5) * (0.6 + 0.5 * z) : (art < 2.5 ? vec3(0.62, 0.64, 0.7) * (0.6 + 0.5 * z) : vec3(0.97, 0.94, 0.86)));
	ALBEDO = zeige(d > 0.74 ? c * 0.3 : c);
}
