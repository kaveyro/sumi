// Licht, das beim Ausholen vom Griff zur Spitze laeuft: ist es oben, kommt der Schlag. strahl = duenne Ziellinie eines Stosses
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
instance uniform float t = 0.0; instance uniform float breite = 0.2; instance uniform float strahl = 0.0; instance uniform vec3 ton = vec3(1.0);
varying float u; varying float x;
void vertex() {
	vec3 a = (MODEL_MATRIX * vec4(0.0, -0.5, 0.0, 1.0)).xyz, b = (MODEL_MATRIX * vec4(0.0, 0.5, 0.0, 1.0)).xyz; u = VERTEX.y + 0.5; x = VERTEX.x * 2.0;
	vec3 s = normalize(cross(b - a, CAMERA_POSITION_WORLD - (a + b) * 0.5) + vec3(1e-5)); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(mix(a, b, u) + s * x * breite * 0.5, 1.0);
}
void fragment() { NUR_BILD
	float ax = abs(x), f = fwidth(x) * 1.2, ende = smoothstep(0.86, 1.0, t); vec3 kern = mix(ton * 1.6, vec3(2.0), 0.6);
	if (strahl > 0.5) {
		float s = fract(u * 9.0 - TIME * 3.0), w = 0.55 * (1.0 - u * 0.75), an = step(u, smoothstep(0.0, 0.7, t)) * mix(step(0.35, s), 1.0, ende); ALPHA = smoothstep(w + f, w, ax) * an * (1.0 - u * 0.5); ALBEDO = mix(ton * 1.3, kern, step(ax, w * 0.45));
	} else {
		float w = 0.92 * pow(max(1.0 - u, 0.0), 0.6) * smoothstep(-0.02, 0.05, u) * mix(0.6, 1.0, max(t, ende)), an = smoothstep(0.02, -0.02, u - t * 1.02);
		float kopf = length(vec2(x, (u - t * 0.9) * 6.5)); float a = max(smoothstep(w + f, w, ax) * an, smoothstep(0.72, 0.62, kopf));      // der Lichtpunkt laeuft vorneweg
		float hell = max(step(ax, w * 0.42) * an, step(kopf, 0.4)); ALPHA = a; ALBEDO = mix(step(ax, w * 0.8) * an > 0.5 || kopf < 0.56 ? ton * 1.15 : vec3(0.004), kern, hell);
	}
	ALBEDO = zeige(ALBEDO);
}
