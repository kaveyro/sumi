// Gemeinsame Manga-Muster fuer Menue und Karten
global uniform float farbe;
float zufall(float x) { return fract(sin(x * 91.7) * 4375.5); }
vec3 blattfarbe() { return mix(vec3(0.955, 0.95, 0.94), vec3(0.88, 0.8, 0.66), farbe); }
// Rasterpunkte: 1 = Schwarz. dicht 0..1, w Abstand in Punkten
float raster(vec2 p, float w, float dicht) { p = mat2(vec2(0.7071, 0.7071), vec2(-0.7071, 0.7071)) * p / w; float r = length(fract(p) - 0.5), z = sqrt(clamp(dicht, 0.0, 1.0)) * 0.72, a = fwidth(p.x) * 0.9; return smoothstep(z + a, z - a, r) * step(0.004, dicht); }
// Tempolinien laengs x: 1 = Linie
float tempo(vec2 p, float h, float t) {
	float z = p.y / h, nr = floor(z), a = zufall(nr), b = zufall(nr + 37.0), lang = 0.18 + 0.5 * b, ph = fract(p.x * 0.0009 * (0.6 + b) + t * (0.5 + a) + a * 7.0), d = 0.5 * (1.0 - ph / lang) * (0.35 + 0.65 * a);
	return step(ph, lang) * smoothstep(0.06, -0.06, abs(fract(z) - 0.5) - d) * step(0.35, b);
}
// Strahlen auf einen Punkt zu: 1 = Linie. frei = Radius ohne Linien
float strahlen(vec2 p, float n, float frei, float t) {
	float w = (atan(p.y, p.x) / 6.28318 + 0.5) * n, nr = floor(w), a = zufall(nr + 3.0 + floor(t * 9.0) * 17.0), r = length(p), ab = frei * (0.75 + 0.8 * a);
	return smoothstep(0.03, -0.03, abs(fract(w) - 0.5) - 0.46 * (0.3 + 0.7 * zufall(nr + 71.0)) * smoothstep(ab, ab * 3.2, r)) * step(ab, r);
}
