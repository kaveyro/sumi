// Schnittflaeche des Hofs: Steinlage, Erdschichten als Tuschestriche, nach unten loest sie sich im Papier auf. UV in Metern
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap; uniform float glut = 0.0;
void fragment() {
	float n = texture(rausch, UV * vec2(0.05, 0.09)).r, n2 = texture(rausch, UV * vec2(0.4, 0.13)).g, y = UV.y; float unten = 3.1 + (n - 0.5) * 3.4 + (n2 - 0.5) * 1.6;
	if (y > unten) discard;
	float schicht = y * 2.3 + n * 2.2; float strich = smoothstep(0.1, 0.05, abs(fract(schicht) - 0.5)) * step(0.42, n2); float t = mix(0.34, 0.2, step(0.5, fract(floor(schicht) * 0.37)));
	vec3 c = vec3(t) * vec3(0.95, 0.62, 0.7); if (y < 0.24) c = vec3(0.66) * vec3(1.06, 0.86, 0.72) * (1.0 - 0.8 * step(abs(fract(UV.x * 0.9 + n2 * 0.1) - 0.5), 0.02)); c *= 1.0 - 0.75 * strich * step(0.24, y); c = mix(c, vec3(0.03), step(abs(y - 0.24), 0.02)); c = mix(c, vec3(0.03), step(unten - y, 0.09));
	ALBEDO = pow(c, vec3(2.2)) + vec3(1.0, 0.45, 0.04) * 2.6 * glut * smoothstep(0.12, 0.02, y); ROUGHNESS = 0.02; if (IM_LAGEBILD) ALBEDO = lage(NORMAL, 0.02);
	ALBEDO = zeige(ALBEDO);
}
