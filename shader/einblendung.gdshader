// Manga-Einblendung: schraeger Streifen mit Nahaufnahme und Tempolinien. Mit cut > 0 ist er zerteilt, die Haelften gleiten auseinander.
shader_type canvas_item;
global uniform float farbe;
uniform sampler2D gesicht : repeat_disable, filter_linear_mipmap;
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
uniform sampler2D spritzer : repeat_disable, filter_linear_mipmap;
uniform vec2 mass = vec2(100.0);      // Groesse der Flaeche in Punkten
uniform vec2 halb = vec2(40.0);       // halbe Groesse des Streifens
uniform float neig = 0.0;
uniform float schraeg = 0.0;
uniform float auf = 0.0;
uniform float weg = 0.0;
uniform float cut = 0.0;
uniform float kipp = 0.4;
uniform float dunkel = 1.0;
uniform float spiegel = 1.0;
uniform float t = 0.0;
uniform vec2 ort = vec2(0.0);
uniform vec2 bild = vec2(1800.0, 720.0);
uniform vec3 rahmen = vec3(-1.0);      // eigene Farbe der aeusseren Linie, sonst Papier

float zufall(float x) { return fract(sin(x * 91.7) * 4375.5); }

vec4 tafel(vec2 p) {
	float y = p.y - neig * p.x, x = p.x + schraeg * y, n = texture(rausch, p / 260.0).r - 0.5;
	float d = min(halb.y * auf - abs(y), halb.x - abs(x)) + n * 5.0;
	if (d < -10.0) return vec4(0.0);
	vec3 papier = mix(vec3(0.955, 0.95, 0.94), vec3(0.88, 0.8, 0.66), farbe), schwarz = vec3(0.025);
	// Tempolinien laufen am Gesicht vorbei
	float zeile = y / 9.0 + 0.012 * x, nr = floor(zeile), h1 = zufall(nr), h2 = zufall(nr + 37.0), lang = 0.18 + 0.5 * h2;
	float ph = fract(x * spiegel * 0.0009 * (0.6 + h2) + t * (2.2 + 2.0 * h1) + h1 * 7.0), dicke = 0.5 * (1.0 - ph / lang) * (0.35 + 0.65 * h1);
	float lin = step(ph, lang) * smoothstep(0.06, -0.06, abs(fract(zeile) - 0.5) - dicke) * step(0.35, h2);
	vec3 c = mix(mix(papier, schwarz, lin), mix(schwarz, papier, lin), dunkel);
	vec2 g = (p - ort) / bild; g.x *= spiegel; g += 0.5;
	if (all(greaterThan(g, vec2(0.0))) && all(lessThan(g, vec2(1.0)))) { vec4 f = texture(gesicht, g); float rand = min(g.x, 1.0 - g.x) * bild.x; f.a *= smoothstep(-6.0, 6.0, rand - 46.0 - 90.0 * (texture(rausch, vec2(p.x / 900.0, y / 60.0)).g - 0.5));      // breite Teile laufen als Pinselstrich aus
		c = mix(c, f.rgb * papier / vec3(0.955, 0.95, 0.94), smoothstep(0.35, 0.65, f.a)); }
	if (cut > 0.0) {      // Blut entlang der Schnittkante
		vec2 lt = vec2(cos(kipp), sin(kipp)), ln = vec2(-lt.y, lt.x); vec2 q = vec2(dot(p - ort * 0.9, lt), dot(p - ort * 0.9, ln));
		vec2 b1 = vec2(q.x / 620.0 + 0.5, q.y / 230.0 + 0.5); float s = all(greaterThan(b1, vec2(0.02))) && all(lessThan(b1, vec2(0.98))) ? texture(spritzer, (b1 + vec2(1.0, 0.0)) / vec2(4.0, 2.0)).r : 0.0;
		s = max(s * smoothstep(0.0, 0.12, cut), 1.0 - smoothstep(0.0, 1.0, abs(q.y) / (7.0 + 18.0 * texture(rausch, vec2(q.x / 200.0, 0.3)).g))); c = mix(c, vec3(0.8, 0.02, 0.035), smoothstep(0.38, 0.46, s));
	}
	c = mix(schwarz, c, smoothstep(5.0, 6.5, d)); c = mix(rahmen.x < 0.0 ? papier : rahmen * rahmen, c, smoothstep(-0.8, 0.8, d));
	return vec4(c, smoothstep(-9.5, -8.0, d));
}

void fragment() {
	vec2 p = UV * mass - mass * 0.5; vec4 c;
	if (cut <= 0.0) c = tafel(p);
	else {
		vec2 lt = vec2(cos(kipp), sin(kipp)), ln = vec2(-lt.y, lt.x), z = ort * 0.9; float w = 0.18 * cut + 0.82 * cut * cut;
		vec2 s = ln * (4.0 + 46.0 * w) + lt * (10.0 + 60.0 * w); float r = dot(p - z, ln);
		vec4 a = dot(p - s - z, ln) > 0.0 ? tafel(p - s) : vec4(0.0), b = dot(p + s - z, ln) < 0.0 ? tafel(p + s) : vec4(0.0);
		c = a.a > b.a ? a : b; c = mix(c, vec4(1.0), step(abs(r), 5.0 * (1.0 - cut * 6.0)) * step(cut, 0.16));
	}
	c.a *= smoothstep(-0.05, 0.05, texture(rausch, p / 380.0).g - weg * 1.15 + 0.08);
	COLOR = c;
}
