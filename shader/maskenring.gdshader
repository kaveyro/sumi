// Ring am Boden unter einer Maske. t = was vom Kreis noch uebrig ist, still = 1 heisst: sie liegt da und wartet
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
instance uniform float t = 1.0; instance uniform float still = 0.0; instance uniform vec3 ton = vec3(1.0);
void fragment() { NUR_BILD
	vec2 p = (UV - 0.5) * 2.0; float r = length(p), f = fwidth(r) * 1.3, w = atan(p.x, -p.y) / 6.28318 + 0.5, puls = 0.5 + 0.5 * sin(TIME * 5.0);
	float band = smoothstep(0.05 + f, 0.05, abs(r - 0.86)), dunkel = smoothstep(0.1 + f, 0.1, abs(r - 0.86)), da = mix(step(w, t), 1.0, still);
	float zacken = smoothstep(0.03 + f, 0.03, abs(r - 0.66)) * step(0.5, fract(w * 12.0 + TIME * 0.25)) * still, hof = smoothstep(0.86, 0.1, r) * (0.16 + 0.14 * puls) * still;
	float hell = max(band * da, zacken); ALPHA = clamp(max(max(hell, dunkel * mix(0.35, 0.75, da)), hof), 0.0, 1.0); ALBEDO = zeige(mix(vec3(0.02), ton * 1.5, max(hell, hof * 3.0)));
}
