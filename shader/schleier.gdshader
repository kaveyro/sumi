// Hintergrund der Kartenwahl: das Spiel wird blass, Strahlen am Rand ziehen den Blick zur Mitte
shader_type canvas_item;
#include "res://shader/muster.gdshaderinc"
uniform vec2 mass = vec2(1920.0, 1080.0); uniform float auf = 1.0; uniform float t = 0.0;
void fragment() {
	vec2 p = UV * mass - mass * vec2(0.5, 0.52); float r = length(p * vec2(0.62, 1.0)) / (mass.y * 0.5); vec3 papier = blattfarbe();
	float l = strahlen(p * vec2(0.62, 1.0), 150.0, 560.0, t * 0.35) * smoothstep(0.95, 1.5, r), s = l * 0.55;
	COLOR = vec4(mix(papier, vec3(0.03), s), auf * mix(0.78, 0.9, s));
}
