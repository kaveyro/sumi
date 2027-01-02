// Grundmaterial im Anime-Stil: flache Toene, harte Schattenkante, Glanzband und Lichtkante auf Figuren, Rasterpunkte am Rand der Schatten. Blut ist die einzige Farbe.
// COLOR: r Grauwert, g Muster, b Kennung fuer Konturen, a Wind (Laub), Lage am Schal oder bei Figuren 1 minus eingebauter Schatten
shader_type spatial;
render_mode cull_disabled, specular_disabled, ambient_light_disabled, fog_disabled;
#include "res://shader/lage.gdshaderinc"
global uniform float farbe;
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
uniform sampler2D karte : repeat_disable, filter_linear_mipmap, hint_default_black;
uniform float karte_an = 0.0; uniform vec2 karte_ort = vec2(0.0); uniform float blut_art = 0.0;      // Blut am Boden: 1 gefroren, 2 glimmend, 3 im Regen
global uniform vec3 spielerort;
uniform float karte_mass = 36.0;
uniform float wind = 0.0;
uniform float schal = 0.0;
uniform float fleisch = 0.0;
uniform float dichte = 17.0;
uniform vec3 licht_ton = vec3(1.0); uniform vec3 schatten_ton = vec3(1.0); uniform vec3 laub_ton = vec3(1.0); uniform vec3 ader_ton = vec3(0.02, 1.0, 0.62);
instance uniform vec3 akzent = vec3(1.0);      // Farbe von Ruestung und Baendern
instance uniform vec3 glut = vec3(1.0);      // Farbe der leuchtenden Augen
uniform vec3 riss = vec3(1.0, 0.0, 99.0); uniform float riss_glut = 0.0; instance uniform float bruch = 0.0;      // Schnittebene durch den Hof: 1 behaelt diese Seite, -1 die andere
uniform vec4 lichter[16]; uniform int licht_n = 0; uniform vec3 feuer = vec3(1.0, 0.5, 0.14);      // Lampen und Feuerkoerbe
uniform int ort = 0; uniform float regen = 0.0; uniform sampler2D zeichen : repeat_disable, filter_linear_mipmap;      // 1 Schrein, 5 Burg
uniform sampler2D gemalt : repeat_disable, filter_linear, hint_default_white; uniform float gemalt_an = 0.0;      // The Unpainted: wo noch niemand war, ist leeres Papier
uniform vec3 spieler = vec3(0.0, -50.0, 0.0);
instance uniform float blut = 0.0;
instance uniform float da = 1.0; instance uniform float tarn = 0.0;      // tarn: Figur verschwindet im Schnee, der Schatten bleibt
instance uniform float blitz = 0.0;
instance uniform float saat = 0.0;
instance uniform float tot = 0.0;
instance uniform float tuch = 0.0;      // bewegter Stoff: 1 Tusche, 2 Glut, 3 Wellen, 4 Sterne, 5 Blueten, 6 Goldnaehte
varying vec3 rp;
varying vec3 wp;
varying float v_ton;
varying float v_blut;
varying float v_dick;
varying float v_tinte;
varying float v_n;
varying float v_glanz;
varying float v_licht;
varying vec4 v_vier;      // vier Werte in einem, es gibt nur 32 Plaetze
#define v_rand v_vier.x
#define v_nass v_vier.y
#define v_schraff v_vier.z
#define v_feuer v_vier.w
varying vec3 v_satt;      // Inneres einer Lache, Adern darin, Ringe
varying float v_schatt;
varying float v_akz;
varying float v_laub;
varying vec4 v_mal;

void vertex() {
	rp = schal > 0.5 ? vec3(UV * vec2(0.12, 1.1), 0.0) : CUSTOM0.xyz;
	if (wind > 0.0) {
		float w = COLOR.a * wind; vec3 p = rp;
		float b = sin(TIME * 1.3 + p.x * 0.5 + p.z * 0.35) * 0.6 + sin(TIME * 2.9 + p.x * 1.7 - p.z * 1.1) * 0.3 + sin(TIME * 6.1 + p.x * 5.0 + p.y * 4.0) * 0.12;
		VERTEX += vec3(b * 0.13 + 0.05, -abs(b) * 0.03, b * 0.07) * w;
	}
	wp = bruch < -0.5 ? VERTEX : (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;      // was faellt, nimmt Blut und Raster mit
}

float zuf(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float linie(float s, float breite) {
	float f = fwidth(s); float d = abs(fract(s) - 0.5) * 2.0;
	return (1.0 - smoothstep(breite - f * 1.4, breite + f * 1.4, d)) * (1.0 - smoothstep(0.35, 0.8, f));
}

// Muster auf dem Stoff. q in Metern, y zeigt nach oben. Farbe im Licht, a macht den Grund dunkler
vec4 muster(vec2 q, float art) {
	float T = TIME; int k = int(art + 0.5);
	if (k == 1) { float f = texture(rausch, q * vec2(1.1, 0.34) + vec2(0.0, T * 0.07)).r * 0.6 + texture(rausch, q * vec2(1.9, 0.7) + vec2(0.3, T * 0.12)).g * 0.4; return vec4(mix(akzent, vec3(1.0), 0.15) * smoothstep(0.045, 0.02, abs(f - 0.5)) * 0.8, 0.6); }
	if (k == 2) { float h = smoothstep(1.35, 0.2, schal > 0.5 ? 1.2 + q.y * 0.75 : q.y), f = texture(rausch, q * vec2(1.2, 0.9) - vec2(0.0, T * 0.09)).r + 0.05 * sin(T * 3.0 + q.x * 9.0), g = smoothstep(0.76 - 0.18 * h, 0.78 - 0.17 * h, f) * step(0.08, h); return vec4(mix(vec3(0.95, 0.1, 0.0), vec3(1.0, 0.62, 0.12), smoothstep(0.86 - 0.18 * h, 0.89 - 0.18 * h, f)) * g, 0.45); }
	if (k == 3) {
		vec2 p = q / vec2(0.15, 0.075); float d = 9.0; for (int j = 1; j >= -1; j--) { float r = floor(p.y) + float(j); vec2 z = vec2(floor(p.x - 0.5 * mod(r, 2.0)) + 0.5 + 0.5 * mod(r, 2.0), r); float e = length((p - z) * vec2(1.0, 0.5)); if (p.y >= z.y && e < 0.56) d = e; }
		float s = smoothstep(0.24, 0.16, abs(fract(d * 5.2 - T * 0.35) - 0.5)) * step(d, 1.0), l = 0.3 + 0.7 * smoothstep(0.3, 1.0, sin(q.y * 7.0 + q.x * 3.0 + T * 1.8)); return vec4(akzent * s * l, 0.4);
	}
	if (k == 4) { vec3 s = akzent * 0.16 * smoothstep(0.45, 0.7, texture(rausch, q * 0.8 + T * 0.01).r); for (int i = 0; i < 2; i++) { vec2 p = q / (0.085 - 0.035 * float(i)) + float(i) * 5.3, z = floor(p); float u = zuf(z), e = length(p - z - 0.25 - 0.5 * vec2(zuf(z + 3.0), zuf(z + 7.0))); s += mix(vec3(1.0), akzent, 0.3 * u) * smoothstep(0.24, 0.1, e) * step(0.5, u) * (0.35 + 0.65 * pow(0.5 + 0.5 * sin(T * (1.0 + 2.5 * u) + u * 40.0), 2.0)); } return vec4(s, 0.65); }
	if (k == 5) { float s = 0.0; for (int i = 0; i < 2; i++) { vec2 p = (q + vec2(0.03 * sin(T * 0.9 + q.y * 5.0 + float(i)), T * (0.1 + 0.05 * float(i)))) / (0.12 - 0.03 * float(i)) + float(i) * 3.7, z = floor(p); float u = zuf(z), w = T * (0.6 + u) + u * 6.3; vec2 e = p - z - 0.5; e = mat2(vec2(cos(w), sin(w)), vec2(-sin(w), cos(w))) * e; s = max(s, smoothstep(0.34, 0.28, length(e * vec2(1.0, 1.9)) + 0.12 * step(abs(e.y), 0.03) * step(0.1, e.x)) * step(0.35, u)); } return vec4(mix(vec3(1.0, 0.36, 0.5), akzent, 0.25) * s * 0.9, 0.3); }
	if (k == 7) { float z = floor(T * 1.4), f = abs(texture(rausch, q * vec2(0.9, 0.42) + vec2(zuf(vec2(z, 1.0)), zuf(vec2(z, 2.0)))).r - 0.5); float an = step(0.3, zuf(vec2(z, 3.0))) * exp(-fract(T * 1.4) * 3.2); return vec4(mix(akzent, vec3(1.0), 0.55) * (smoothstep(0.022, 0.006, f) * an + smoothstep(0.1, 0.0, f) * an * 0.25) + akzent * 0.05, 0.6); }
	if (k == 8) { vec2 p = q / vec2(0.066, 0.048); float d = 9.0, u = 0.0; for (int j = 1; j >= 0; j--) { float r = floor(p.y) + float(j); vec2 z = vec2(floor(p.x - 0.5 * mod(r, 2.0)) + 0.5 + 0.5 * mod(r, 2.0), r); float e = length((p - z) * vec2(1.0, 0.72)); if (e < 0.72 && p.y <= z.y) { d = e; u = zuf(z); } } float l = pow(0.5 + 0.5 * sin(q.y * 5.0 - q.x * 3.0 - T * 1.5 + u * 1.6), 4.0); return vec4(akzent * (smoothstep(0.5, 0.64, d) * step(d, 1.0) * 0.45 + 0.75 * l * smoothstep(0.62, 0.2, d)), 0.4); }
	if (k == 9) { float n = texture(rausch, q * vec2(0.5, 0.12) + vec2(T * 0.018, 0.0)).r, b = pow(0.5 + 0.5 * sin(q.x * 9.0 + n * 14.0 + T * 0.5), 3.0), h = 0.5 + 0.5 * sin(q.y * 4.0 + n * 9.0 - T * 0.7); return vec4(mix(akzent, vec3(0.45, 0.3, 1.0), h) * b * (0.35 + 0.65 * h), 0.55); }
	if (k == 10) { float sp = floor(q.x / 0.07); vec2 p = vec2(fract(q.x / 0.07) - 0.5, (q.y + T * (0.03 + 0.05 * zuf(vec2(sp, 4.0)))) / 0.062); float ze = floor(p.y); p.y = fract(p.y) - 0.5; vec2 s = vec2(sp, ze); float i = 0.0; for (int j = 0; j < 3; j++) { float w = zuf(s + float(j) * 7.3), o = (zuf(s + float(j) * 3.1) - 0.5) * 0.5; vec2 e = w > 0.5 ? p.yx : p; i = max(i, step(abs(e.x - o), 0.055) * step(abs(e.y), 0.18 + 0.16 * w)); } return vec4(mix(akzent, vec3(1.0), 0.25) * i * step(0.12, zuf(s + 9.0)) * (0.35 + 0.65 * zuf(s + 2.0)), 0.5); }
	if (k == 11) { vec2 p = (q + vec2(T * 0.012, 0.0)) / 0.085; float s = mod(floor(p.x) + floor(p.y), 2.0), l = 0.45 + 0.35 * sin(floor(p.x) * 1.7 + floor(p.y) * 2.3 + T * 1.3); return vec4(akzent * s * l, 0.55); }
	if (k == 12) { float s = 0.0; for (int i = 0; i < 2; i++) { float b = 0.021 - 0.006 * float(i), c = floor(q.x / b), u = zuf(vec2(c, float(i) * 9.0)), y = fract(q.y * (1.5 + float(i)) + T * (1.1 + u * 0.8) + u * 7.0); s += smoothstep(0.5, 0.25, abs(fract(q.x / b) - 0.5)) * smoothstep(0.3, 0.0, y) * smoothstep(0.0, 0.02, y) * step(0.35, u) * (1.0 - 0.4 * float(i)); } return vec4(mix(akzent, vec3(1.0), 0.4) * s, 0.5); }
	if (k == 13) { vec2 p = q / vec2(0.15, 0.1); p.x += 0.5 * mod(floor(p.y), 2.0); vec2 z = floor(p), e = (p - z - 0.5) * vec2(1.0, 0.75); float u = zuf(z), auf = smoothstep(0.02, 0.1, abs(fract(T * 0.13 + u) - 0.5)) * (0.6 + 0.4 * u), h = 0.2 * auf * (1.0 - e.x * e.x * 6.5); float w = smoothstep(0.0, 0.02, h - abs(e.y)), i = length(e - vec2(0.1 * sin(T * 0.7 + u * 6.0), 0.0)); return vec4((mix(vec3(0.9), akzent, smoothstep(0.13, 0.11, i)) * (1.0 - smoothstep(0.06, 0.045, i))) * w * 0.9 + akzent * smoothstep(0.03, 0.0, abs(h - abs(e.y))) * step(abs(e.x), 0.4) * 0.5, 0.6); }
	if (k == 14) { vec2 p = q / 0.12; p.x += 0.5 * mod(floor(p.y), 2.0); vec2 z = floor(p), e = p - z - 0.5; float ph = fract((z.x * 3.0 + z.y * 5.0) / 14.0 + T * 0.03) * 2.0 - 1.0, r = length(e), d = smoothstep(0.34, 0.31, r), n = smoothstep(0.34, 0.31, length(e - vec2(ph * 0.72, 0.0))); return vec4(mix(akzent, vec3(1.0), 0.55) * d * (1.0 - n) + akzent * 0.14 * d, 0.55); }
	vec2 p = q * vec2(8.0, 6.5), z = floor(p); float a = 9.0, b = 9.0; for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 n = z + vec2(float(x), float(y)); float e = length(n + vec2(zuf(n), zuf(n + 4.0)) - p); if (e < a) { b = a; a = e; } else if (e < b) b = e; }
	return vec4(vec3(1.0, 0.66, 0.16) * smoothstep(0.11, 0.05, b - a) * (0.5 + 0.7 * smoothstep(0.5, 1.0, sin(q.y * 4.0 - q.x * 2.0 + T * 1.6))), 0.25);
}

void fragment() {
	float rs = dot(rp.xz, riss.xy) - riss.z; if (rs * bruch > 0.0) discard;
	vec3 q = rp + saat;
	float n1 = texture(rausch, q.xy * 0.55 + q.zz * 0.37).r;
	float n2 = texture(rausch, q.xz * 1.9 + q.yy * 1.3).g;
	if (da < 1.0 && n1 * 0.55 + n2 * 0.45 > da * 1.05) discard;
	if (tarn > 0.0 && !IN_SHADOW_PASS && n1 * 0.45 + n2 * 0.55 < tarn * 0.93) discard;
	if (spieler.y > -10.0 && !IN_SHADOW_PASS) {      // freie Sicht: was zwischen Kamera und Ninja steht, faellt weg
		vec3 zk = normalize(CAMERA_POSITION_WORLD - spieler), d = wp - spieler; float u = dot(d, zk);
		if (wp.y > 0.35 && u > 0.55 && length(d - zk * u) + (n2 - 0.5) * 0.7 < 1.35) discard;
	}
	float t = COLOR.r;
	int m = int(COLOR.g * 20.0 + 0.5);
	float kennung = (karte_an > 0.5 || wind > 0.0 || tot > 0.5 || fleisch > 0.5) ? COLOR.b * 0.4 + 0.02 : (m == 20 ? 1.0 : 0.52 + clamp(COLOR.b, 0.0, 1.0) * 0.4);      // ueber 0.5 = lebende Figur, bekommt einen hellen Saum
	if (IM_LAGEBILD) { ALBEDO = vec3(0.0); EMISSION = lage(NORMAL, kennung); } else {
	// Muster: 6 Stoff, 7 Rinde, 8 Lamellen, 11 Flechtband, 12 Wickel, 14 Haar, 16 Stroh, 18 Schienen, 5 Putz, 4 Stein, 1 Boden, 3 Rot
	if (m == 8) { float a = atan(rp.x, rp.z) * 26.0; t *= mix(1.0, 0.5, linie(a, 0.22)); }
	else if (m == 11) { t = mix(t, 0.75, linie(rp.y * 38.0 + abs(fract(rp.x * 16.0) - 0.5) * 1.4, 0.32) * 0.7); }
	else if (m == 6) { t *= 1.0 - 0.06 * smoothstep(0.55, 0.6, n1); }
	else if (m == 16) { vec2 hu = vec2(rp.x, rp.z - 0.004 - 0.36 * (rp.y - 1.727)); float a = atan(hu.x, hu.y); float r = length(hu); t *= 1.0 - 0.5 * linie(a * 5.093, 0.12) * step(0.07, r) - 0.3 * linie(r * 15.0, 0.1); }
	else if (m == 18) { t = mix(t, t + 0.16, linie(atan(rp.x - sign(rp.x) * 0.115, -rp.z) * 3.2, 0.3)); }
	else if (m == 1) {      // Boden: grosse ruhige Farbflaechen mit klarer Kante
		float erde = texture(rausch, wp.xz * 0.05).r;
		t *= 0.97 - 0.05 * smoothstep(0.56, 0.58, erde) - 0.03 * smoothstep(0.68, 0.7, erde);
	}
	else if (m == 2 && ort > 0) { float pk = fract(COLOR.b * 17.3); t = t < 0.35 ? 0.42 : t * (ort == 5 ? mix(0.62, 0.86, pk) : 0.86 + 0.16 * pk); t *= 1.0 - 0.07 * smoothstep(0.55, 0.57, texture(rausch, rp.xz * 0.31 + pk * 7.0).g); }
	else if (m == 2) { t = t < 0.35 ? 0.5 : t; t *= 1.0 - 0.06 * smoothstep(0.58, 0.6, texture(rausch, wp.xz * 0.12 + 0.3).r); }
	else if (m == 4 || m == 5) { t *= 1.0 - 0.12 * smoothstep(0.58, 0.6, n1); }
	else if (m == 7) { t *= mix(1.0, 0.55, linie(rp.y * 1.6 + n1 * 3.0 + rp.x * 5.0, 0.2)); }

	bool nass = m == 9 && karte_an > 0.5;
	// Blut
	v_satt = vec3(0.0); float b = 0.0, d = 0.0; v_tinte = 0.0; v_rand = 0.0; v_nass = 0.0;
	if (blut > 0.0) {
		float c = schal > 0.5 ? clamp(blut * 2.3 - (1.0 - COLOR.a) * 1.3, 0.0, 1.0) : blut;
		b = smoothstep(-0.03, 0.03, c - (n1 * 0.72 + n2 * 0.28) - 0.01); d = 0.35;
	}
	if (karte_an > 0.5) {
		vec2 ku = (wp.xz - karte_ort) / karte_mass + 0.5; vec4 k = texture(karte, ku) * step(abs(ku.x - 0.5), 0.498) * step(abs(ku.y - 0.5), 0.498);      // jenseits der Karte liegt kein Blut
		float rau = (n2 - 0.5) * 0.35, oben = 1.0 - smoothstep(0.25, 0.8, wp.y);
		b = max(b, smoothstep(0.42, 0.52, k.r + rau * k.r) * oben); d = k.b; float f_ = k.r + rau * k.r; v_n = 0.0;
		v_rand = smoothstep(0.62, 0.5, f_); v_nass = smoothstep(0.9, 0.94, f_) * smoothstep(0.8, 0.81, texture(rausch, wp.xz * vec2(0.3, 0.55)).g); v_tinte = smoothstep(0.42, 0.52, k.g + rau * k.g) * oben;
		float satt = smoothstep(0.7, 0.8, f_) * smoothstep(0.56, 0.68, k.b) * step(wp.y, 0.16);      // tiefe Lachen spiegeln, Spritzer sind matt
		if (satt > 0.01) {
			float fl = texture(rausch, wp.xz * vec2(0.045, 0.13) + CAMERA_POSITION_WORLD.xz * 0.02 + vec2(TIME * 0.004, 0.0)).r, ad = texture(rausch, wp.xz * 0.23 + vec2(TIME * 0.004, 0.3)).r, sp = length(wp.xz - spielerort.xz);
			v_nass *= 1.0 - satt; v_nass = max(v_nass, satt * max(smoothstep(0.022, 0.016, abs(fl - 0.6)), smoothstep(0.008, 0.004, abs(fl - 0.64)))); v_nass = max(v_nass, satt * smoothstep(0.7, 0.76, k.r) * (1.0 - smoothstep(0.84, 0.95, k.r)) * smoothstep(0.5, 0.52, fl));
			float ring = linie(sp * 1.7 - TIME * 1.5, 0.1) * smoothstep(1.9, 0.5, sp);
			if (blut_art > 2.5) { vec2 zg = wp.xz * 1.7, zl = fract(zg) - 0.5; float hz = fract(sin(dot(floor(zg), vec2(12.99, 78.23))) * 43758.5), tr = fract(TIME * (0.9 + 0.5 * hz) + hz); ring = max(ring, smoothstep(0.05, 0.02, abs(length(zl) - tr * 0.44)) * (1.0 - tr)); }
			v_satt = vec3(satt, smoothstep(0.045, 0.02, abs(ad - 0.5)) + smoothstep(0.03, 0.01, abs(texture(rausch, wp.xz * 0.5).g - 0.5)) * 0.6, ring * satt); if (blut_art > 0.5 && blut_art < 1.5) v_satt.z = 0.0;
		}
	}
	if (fleisch > 0.5) {
		b = 1.0; d = 0.35 + 0.5 * smoothstep(0.55, 0.95, COLOR.r) + 0.3 * n2; float kn = 1.0 - smoothstep(0.2, 0.26, COLOR.r + (n2 - 0.5) * 0.06);
		b *= 1.0 - kn * COLOR.g; t = mix(0.95, 0.2, 1.0 - smoothstep(0.05, 0.1, COLOR.r));
	}
	t = mix(t, 0.66, tot * 0.5);
	v_blut = b; v_dick = d; v_ton = t; v_n = n1 * 0.6 + n2 * 0.4;
	v_glanz = (m == 8 || m == 18) ? 1.0 : (m == 14 ? 0.8 : (m == 0 && t < 0.35 ? 0.7 : 0.0)); v_licht = m == 13 ? 1.0 : 0.0; v_schatt = schal > 0.5 ? 0.0 : 1.0 - COLOR.a;
	v_akz = (m == 8 || m == 18 || m == 11) ? 1.0 : (m == 6 ? 0.55 : 0.25); v_laub = wind > 0.0 ? clamp(COLOR.a * 1.6, 0.0, 1.0) : 0.0;
	v_feuer = m == 19 ? 1.0 : 0.0; if (m == 19) { v_laub = 0.0; v_blut = 0.0; }
	v_schraff = 0.0; v_mal = vec4(0.0);
	if (karte_an > 0.5) {
		vec2 sq = wp.xz + wp.y * vec2(0.7, 0.4); float gr = texture(rausch, sq * 0.045 + 0.21).g; v_schraff = linie((sq.x * 0.62 + sq.y) * 4.2 + n2 * 0.35, 0.3) * smoothstep(0.5, 0.56, gr) * 0.8; v_schraff = max(v_schraff, linie((sq.x - sq.y * 0.5) * 4.2 + n2 * 0.35, 0.24) * smoothstep(0.66, 0.7, gr) * 0.8);
		if ((m == 1 || m == 2) && wp.y < 0.2) {
			float rr = length(wp.xz), ab = texture(rausch, wp.xz * 0.21 + 0.4).g * 0.6 + n2 * 0.4;      // Farbe blaettert ab
			float mo = smoothstep(0.7, 0.715, texture(rausch, wp.xz * 0.085 + 0.63).r * 0.86 + n2 * 0.06 + 0.16 * smoothstep(3.5, 10.0, rr)) * (ort == 5 || (ort > 10 && ort != 15) ? 0.0 : 1.0); v_mal = vec4(mix(laub_ton, vec3(0.35, 0.5, 0.25), 0.45) * 0.62, mo * 0.45);
			if (ort == 1 && m == 2) { float z = max(smoothstep(0.93, 0.9, rr), max(smoothstep(0.04, 0.0, abs(rr - 1.75) - 0.27), smoothstep(0.04, 0.0, abs(rr - 2.85) - 0.2))); z *= smoothstep(0.38, 0.44, ab); v_mal = mix(v_mal, vec4(1.0, 0.98, 0.92, 0.5), z); }
			if (ort == 5) {      // das Wappen des Torwaechters, und ein Goldband um den Platz
				vec2 g = wp.xz / 6.4 + 0.5; float z = 0.0; if (all(greaterThan(g, vec2(0.01))) && all(lessThan(g, vec2(0.99)))) z = smoothstep(0.4, 0.6, textureLod(zeichen, (vec2(3.0, 5.0) + g) / vec2(4.0, 18.0), 1.0).r);
				z = max(z, smoothstep(0.04, 0.0, abs(rr - 4.35) - 0.16)); z *= smoothstep(0.33, 0.39, ab); v_mal = mix(v_mal, vec4(1.0, 0.88, 0.74, 0.42), z); float gb = max(smoothstep(0.03, 0.0, abs(rr - 8.7) - 0.09), smoothstep(0.03, 0.0, abs(rr - 9.05) - 0.03)) * smoothstep(0.3, 0.36, ab); v_mal = mix(v_mal, vec4(1.0, 0.66, 0.18, 0.85), gb);
			}
			if (ort > 10 && ort < 15) {      // Schnee: blaue Mulden mit klarer Kante, Windrippen. Auf dem See Eis mit Rissen, auf dem Gipfel leeres Papier mit Faserkanten
				float mu = texture(rausch, wp.xz * 0.06 + 0.37).r * 0.9 + n2 * 0.1, ri = linie(wp.x * 1.1 + wp.z * 0.5 + texture(rausch, wp.xz * 0.09).g * 5.0, 0.16) * smoothstep(0.5, 0.6, texture(rausch, wp.xz * 0.04 + 0.8).g);
				if (ort == 13) { float e1 = abs(texture(rausch, wp.xz * 0.045 + 0.13).r - 0.5), e2 = abs(texture(rausch, wp.xz * 0.13 + 0.61).g - 0.5); float rs2 = max(smoothstep(0.008, 0.003, e1), 0.6 * smoothstep(0.008, 0.003, e2)); float schn = smoothstep(0.56, 0.575, mu); v_mal = vec4(mix(schatten_ton * 0.7, licht_ton * 0.8, 0.45 + 0.3 * smoothstep(0.4, 0.41, e1 + n2 * 0.4)), 0.72 * (1.0 - schn)); v_mal = mix(v_mal, vec4(0.95, 1.0, 1.0, 0.95), rs2 * (1.0 - schn)); }
				else if (ort == 14) { v_mal = vec4(schatten_ton, 0.22 * smoothstep(0.57, 0.58, mu)); }
				else { v_mal = vec4(mix(schatten_ton, licht_ton, 0.4), 0.5 * smoothstep(0.55, 0.562, mu)); v_mal = mix(v_mal, vec4(mix(schatten_ton, licht_ton, 0.3), 0.42), ri * step(v_mal.a, 0.1)); }
			}
			if (ort > 15 && ort < 20) {      // Theater: Scheinwerfer auf schwarzem Holz, der Rand loest sich in Pinselspuren auf
				float fr_ = (texture(rausch, wp.xz * 0.09 + 0.2).r - 0.5) * 1.1 + (n2 - 0.5) * 0.35; vec2 q = wp.xz; float s1 = smoothstep(0.06, -0.06, length(q) - (ort == 19 ? 8.9 : 7.6) + fr_);
				if (ort == 17) s1 = max(smoothstep(0.06, -0.06, length(q - vec2(-2.6, 0.8)) - 5.6 + fr_), smoothstep(0.06, -0.06, length(q - vec2(3.2, -1.2)) - 5.2 + fr_));
				if (ort == 18) s1 *= 1.0 - 0.75 * step(0.82, fract(q.x * 0.24 + q.y * 0.1));
				float s2 = smoothstep(0.06, -0.06, length(q - vec2(0.3, 0.4)) - (ort == 19 ? 6.0 : 4.4) + fr_); float fuge = mix(0.5, 1.0, smoothstep(0.02, 0.05, t)); v_mal = vec4(vec3(0.2 + 0.17 * s2) * fuge, 0.9 * s1); if (ort == 19) { float ri = smoothstep(0.03, 0.0, abs(rr - 8.1) - 0.06) + smoothstep(0.03, 0.0, abs(rr - 7.75) - 0.02); v_mal = mix(v_mal, vec4(0.85, 0.06, 0.08, 0.9), clamp(ri, 0.0, 1.0) * smoothstep(0.3, 0.36, ab)); }
			}
			if (ort > 23 && ort < 28) {      // Burning Library: verkohlte Stellen mit glimmendem Rand, nach aussen immer mehr
				float ko = texture(rausch, wp.xz * 0.052 + 0.44).r * 0.8 + n2 * 0.1 + 0.4 * smoothstep(6.5, 11.5, rr) - 0.13 - (ort == 25 ? 0.05 : 0.0), sw = smoothstep(0.735, 0.747, ko), gl = smoothstep(0.716, 0.726, ko) * (1.0 - smoothstep(0.738, 0.75, ko));
				v_mal = vec4(0.07, 0.05, 0.05, 0.86 * sw); v_mal = mix(v_mal, vec4(1.5, 0.5, 0.06, 1.0), gl * (0.72 + 0.28 * sin(TIME * 2.2 + wp.x * 1.3 + wp.z)));
				float pl = smoothstep(0.55, 0.57, texture(rausch, wp.xz * vec2(0.03, 0.22) + 0.6).g); v_mal = mix(v_mal, vec4(licht_ton * 0.62, 0.3), pl * (1.0 - sw) * (1.0 - gl));
			}
			else if (ort > 19 && ort < 24) {      // The Unpainted: breite Pinselbahnen statt Erde, im Zelt und auf dem Tisch warm, auf dem Linienblatt blau
				float bn = texture(rausch, wp.xz * vec2(0.035, 0.16) + 0.3).r, bm = texture(rausch, wp.xz * vec2(0.15, 0.045) + 0.7).g, st = texture(rausch, wp.xz * vec2(0.06, 0.9)).g;
				vec3 f1 = mix(laub_ton, licht_ton * 0.8, ort == 20 ? 0.45 : 0.72) * 0.84, f2 = mix(schatten_ton, licht_ton, 0.5) * 0.9; v_mal = vec4(mix(f1, f2, smoothstep(0.5, 0.515, bm)), 0.8); v_mal.rgb *= 1.0 - 0.14 * smoothstep(0.52, 0.535, bn); v_mal.a *= 1.0 - 0.5 * smoothstep(0.62, 0.66, st);
				if (ort == 21) v_mal = mix(v_mal, vec4(0.1, 0.24, 0.6, 0.7), max(linie(wp.x * 0.5, 0.035), linie(wp.z * 0.5, 0.035)) * smoothstep(0.34, 0.4, ab));
				if (ort == 23) { vec2 g = (wp.xz + vec2(0.0, 1.0)) / 7.6 + 0.5; if (all(greaterThan(g, vec2(0.01))) && all(lessThan(g, vec2(0.99)))) v_mal = mix(v_mal, vec4(0.72, 0.04, 0.05, 0.85), smoothstep(0.4, 0.6, textureLod(zeichen, (vec2(2.0, 14.0) + g) / vec2(4.0, 18.0), 1.0).r) * smoothstep(0.33, 0.39, ab)); }
			}
			if (ort > 31) {      // Ink Sea: nasser Sand mit Rippen, dunkle Pfuetzen, Tang am Rand. Die Planken sind grau vom Salz
				if (wp.y < -0.12) {
					float we = texture(rausch, wp.xz * 0.07 + 0.13).g, ri = linie(wp.z * 1.5 + wp.x * 0.35 + we * 4.0, 0.14) * smoothstep(0.42, 0.52, we), pf = smoothstep(0.6, 0.612, texture(rausch, wp.xz * 0.055 + 0.47).r * 0.9 + n2 * 0.08), ra = smoothstep(0.585, 0.592, texture(rausch, wp.xz * 0.055 + 0.47).r * 0.9 + n2 * 0.08) - pf;
					v_mal = vec4(mix(schatten_ton, licht_ton, 0.34), 0.46 * ri); v_mal = mix(v_mal, vec4(mix(schatten_ton, ader_ton, 0.24) * 0.62, 0.84), pf); v_mal = mix(v_mal, vec4(0.96, 0.97, 0.94, 0.8), ra);
				} else if (wp.y > -0.03) {
					float sa = smoothstep(0.55, 0.57, texture(rausch, wp.xz * vec2(0.5, 0.09) + 0.3).g); v_mal = vec4(mix(vec3(0.5, 0.42, 0.36), schatten_ton, 0.3), COLOR.r < 0.72 ? 0.7 : 0.16); v_mal = mix(v_mal, vec4(0.92, 0.92, 0.88, 0.5), sa * 0.5);
				}
			}
			if (ort > 27 && ort < 32) {      // Court of Masks: Lack in zwei Farben, Laeufer und Teppiche mit Goldkante, im Thronsaal das Gesicht, das niemandem gehoert
				vec2 q = wp.xz; float we = 0.9 + 0.1 * smoothstep(0.3, 0.7, fract(q.y * 5.0 + 0.5 * floor(q.x * 5.0))), ba = smoothstep(0.24, 0.3, ab), e = 0.03; vec3 rot_ = vec3(0.74, 0.07, 0.11), gold = vec3(1.0, 0.68, 0.2), nacht = vec3(0.16, 0.08, 0.26);
				if (ort != 29 && m == 2) v_mal = vec4(COLOR.r < 0.72 ? nacht * (ort == 30 ? 2.1 : 1.5) : vec3(0.98, 0.93, 0.86), 0.62 * smoothstep(0.02, 0.05, t));
				if (ort == 28 || ort == 31) {
					float x = abs(q.x), br = ort == 28 ? 1.55 : 1.8, in_ = smoothstep(e, -e, x - br), ka = smoothstep(e, 0.0, abs(x - br + 0.2) - 0.05), ra = abs(fract(q.y * 0.5) - 0.5) * 2.0 + x * 0.9, mu = smoothstep(0.03, 0.0, abs(ra - 0.75) - 0.05) * step(x, br - 0.34);
					v_mal = mix(v_mal, vec4(mix(rot_ * we, gold, max(ka, mu * 0.55)), 0.94), in_ * mix(0.75, 1.0, ba));
				}
				if (ort == 30 || ort == 31) {
					vec2 o = q - vec2(0.0, 0.4); float r_ = length(o), R_ = ort == 30 ? 4.6 : 4.3, in_ = smoothstep(e, -e, r_ - R_), ka = max(smoothstep(e, 0.0, abs(r_ - R_ + 0.22) - 0.07), smoothstep(e, 0.0, abs(r_ - R_ + 0.55) - 0.025));
					vec2 sz = vec2(o.x * 1.15, o.y * 2.3); float zl = floor(sz.y); vec2 se = vec2(fract(sz.x + 0.5 * mod(zl, 2.0)) - 0.5, fract(sz.y) * 0.5); float wl = smoothstep(0.03, 0.0, abs(fract(length(se) * 6.0) - 0.5) - 0.13) * step(length(se), 0.5);
					gold = mix(gold, vec3(0.62, 0.44, 0.3), 0.55); vec3 gr = ort == 30 ? mix(vec3(0.5, 0.1, 0.34), vec3(0.86, 0.42, 0.52), wl * 0.7) * we : nacht * 0.8; float z = ka;
					if (ort == 31) { vec2 g = o / 6.0 + 0.5; if (all(greaterThan(g, vec2(0.01))) && all(lessThan(g, vec2(0.99)))) z = max(z, smoothstep(0.4, 0.6, textureLod(zeichen, (vec2(2.0, 16.0) + g) / vec2(4.0, 18.0), 1.0).r) * ba); }
					v_mal = mix(v_mal, vec4(mix(gr, z > ka ? vec3(0.44, 0.28, 0.66) : gold, z), 0.94), in_ * mix(0.8, 1.0, ba));
				}
				if (ort == 29) v_mal = mix(vec4(0.98, 0.97, 1.0, 0.4), vec4(rot_, 0.85), max(smoothstep(e, 0.0, abs(rr - 8.7) - 0.1), smoothstep(e, 0.0, abs(rr - 9.05) - 0.03)) * smoothstep(0.3, 0.36, ab));
			}
			if (regen > 0.01) {      // Pfuetzen und Ringe der Tropfen
				float pf = smoothstep(0.7, 0.712, texture(rausch, wp.xz * 0.055 + 0.17).r * 0.94 + n2 * 0.06) * step(wp.y, 0.045); vec2 wq = wp.xz * 1.7; float ringe = 0.0;
				for (int i = 0; i < 2; i++) { vec2 zq = wq + float(i) * vec2(0.37, 0.71), id = floor(zq); float ph = TIME * 1.5 + zuf(id + float(i) * 9.0) * 7.0, zy = floor(ph); vec2 mt = id + 0.3 + 0.4 * vec2(zuf(id + zy), zuf(id - zy)); float dd = length(zq - mt), u = fract(ph); ringe = max(ringe, smoothstep(0.03, 0.0, abs(dd - u * 0.3)) * (1.0 - u) * step(0.35, zuf(id * 1.3 + zy))); }
				float sp = smoothstep(0.66, 0.69, texture(rausch, wp.xz * vec2(0.05, 0.3) + vec2(TIME * 0.012, 0.0)).r); v_mal = mix(v_mal, vec4(licht_ton * mix(0.62, 0.95, sp), 0.62), pf); v_mal = mix(v_mal, vec4(1.0), ringe * (0.35 + 0.65 * pf) * regen);
			}
		}
	}
	vec3 spiegel = vec3(0.0);
	if (nass) {      // Wasser: ton = 0 tief .. 1 seicht, a = 0 am Ufer .. 1 frei
		vec2 wz = texture(rausch, wp.xz * 0.11 + vec2(TIME * 0.010, -TIME * 0.007)).rg - 0.5; float w1 = texture(rausch, wp.xz * vec2(0.07, 0.26) + wz * 0.12 + vec2(TIME * 0.008, TIME * 0.011)).r, w2 = texture(rausch, wp.xz * vec2(0.13, 0.41) - wz * 0.1 - vec2(TIME * 0.012, 0.0)).g;
		vec3 wc = mix(schatten_ton * 0.62, mix(schatten_ton, licht_ton, 0.42), smoothstep(0.1, 0.8, t)); wc = mix(wc, wc * 0.72, smoothstep(0.44, 0.425, w1)); wc = mix(wc, mix(wc, licht_ton, 0.26), smoothstep(0.58, 0.592, w1)); wc = mix(wc, licht_ton, 0.7 * smoothstep(0.735, 0.745, w1 * 0.7 + w2 * 0.35));
		float u = COLOR.a, rw = u * 5.0 - TIME * 0.35 + wz.x * 1.6, ri = smoothstep(0.16, 0.1, abs(fract(rw) - 0.5)) * (1.0 - smoothstep(0.25, 0.6, u)); wc = mix(wc, licht_ton * 1.02, ri * 0.55); wc = mix(wc, licht_ton, smoothstep(0.05, 0.03, u + (n2 - 0.5) * 0.05) * 0.8);
		vec2 wq = wp.xz * 1.5; float ringe = 0.0; for (int i = 0; i < 2; i++) { vec2 zq = wq + float(i) * vec2(0.37, 0.71), id = floor(zq); float ph = TIME * 1.2 + zuf(id + float(i) * 9.0) * 7.0, zy = floor(ph); vec2 mt = id + 0.3 + 0.4 * vec2(zuf(id + zy), zuf(id - zy)); float dd = length(zq - mt), uu = fract(ph); ringe = max(ringe, smoothstep(0.03, 0.0, abs(dd - uu * 0.3)) * (1.0 - uu) * step(0.35, zuf(id * 1.3 + zy))); } wc = mix(wc, vec3(1.0), ringe * regen);
		v_mal = vec4(wc, 1.0); vec3 sg = normalize(wp - CAMERA_POSITION_WORLD);
		for (int i = 0; i < licht_n; i++) { vec3 L = lichter[i].xyz; float hoehe = 2.0 * wp.y - L.y; vec3 dl = vec3(L.x, hoehe, L.z) - CAMERA_POSITION_WORLD; float tr = (wp.y - CAMERA_POSITION_WORLD.y) / dl.y; vec2 dp = wp.xz - (CAMERA_POSITION_WORLD.xz + dl.xz * tr) + vec2((w1 - 0.5) * 1.6 + wz.x * 0.5, 0.0); float st = 1.0 - length(dp * vec2(2.6, 0.62)); st *= 0.55 + 0.9 * smoothstep(0.45, 0.6, w2); spiegel += feuer * smoothstep(0.24, 0.3, st) * (0.4 + 0.6 * smoothstep(0.5, 0.56, st)) * lichter[i].w; }
		spiegel *= 0.62 * (1.0 - v_blut);
	}
	float ader = 0.0;
	if (karte_an > 0.5 && (m == 1 || m == 4 || m == 5) && wp.y < 0.14) {      // Formation im Hof: Ringe, Trigramme und Leitbahnen, durch die Licht laeuft
		float r = length(wp.xz), w = atan(wp.z, wp.x), f = fwidth(r) + 0.004; float l = 0.0;
		l = max(l, smoothstep(0.035 + f, 0.035, abs(r - 5.2))); l = max(l, smoothstep(0.018 + f, 0.018, abs(r - 5.5))); l = max(l, smoothstep(0.018 + f, 0.018, abs(r - 3.6)));
		float k = floor(w / 0.7854), wk = (fract(w / 0.7854) - 0.5) * 0.7854 * r; float bit = 0.0; for (int i = 0; i < 3; i++) { float d1 = abs(r - 4.05 - float(i) * 0.3); float luecke = mod(floor((k + 4.0) / exp2(float(i))), 2.0); bit = max(bit, smoothstep(0.055 + f, 0.055, d1) * step(abs(wk), 0.62) * (luecke > 0.5 ? step(0.1, abs(wk)) : 1.0)); } l = max(l, bit);
		float wz = abs(fract(w / 0.7854) - 0.5) * 0.7854 * r; float eck = 5.5 + 1.1; float bahn = smoothstep(0.02 + f, 0.02, abs(wz - (r < eck ? 0.0 : min((r - eck), 0.8)))) * step(5.5, r) * step(r, 9.4); l = max(l, bahn);
		float lauf_ = 0.35 + 0.65 * smoothstep(0.55, 1.0, sin(r * 1.6 - TIME * 1.5) * 0.5 + 0.5); ader = l * lauf_ * smoothstep(0.32, 0.5, n2 * 0.5 + n1 * 0.5 + 0.12) * (1.0 - v_blut) * (1.0 - v_tinte * 0.8);
	}
	if (gemalt_an > 0.5) {
		float gm = texture(gemalt, wp.xz / 36.0 + 0.5).r, gk = gm + (texture(rausch, wp.xz * vec2(0.19, 0.34) + wp.y * 0.21).r * 0.8 + n2 * 0.25 - 0.5) * 1.1 * smoothstep(0.0, 0.2, gm) * smoothstep(1.0, 0.75, gm), gu = smoothstep(0.47, 0.5, gk);
		float blei = (m == 1 || m == 2) && wp.y < 0.3 ? 0.2 * max(linie(wp.x, 0.03), linie(wp.z, 0.03)) + 0.16 * linie(length(wp.xz) * 0.25, 0.014) : 0.15 * linie((rp.x + rp.y * 1.3 + rp.z * 0.7) * 5.0, 0.12) * step(0.55, n1); float saum = smoothstep(0.4, 0.44, gk) * (1.0 - gu);
		v_ton = mix(0.99 - blei - 0.55 * saum, v_ton, gu); v_mal.a *= gu; v_schraff *= gu; v_laub *= gu; ader *= gu; v_feuer *= gu; v_blut = max(v_blut * mix(0.9, 1.0, gu), 0.0);
	}
	vec4 mu = vec4(0.0); if (tuch > 0.5 && (schal > 0.5 || m == 6)) { mu = muster(schal > 0.5 ? UV * vec2(0.12, -1.0) : vec2(rp.x + rp.z * 0.7, rp.y), tuch); mu *= (1.0 - v_blut) * (1.0 - tot); v_mal.a = mu.a; }      // bei Figuren ist v_mal frei
	ALBEDO = vec3(1.0);
	ROUGHNESS = kennung;
	EMISSION = vec3(blitz * 2.0) + pow(mu.rgb, vec3(1.6)) + spiegel + v_feuer * mix(feuer * vec3(1.0, 0.55, 0.3), feuer * vec3(1.35, 1.25, 1.1) + 0.12, smoothstep(0.7, 0.95, t)) * 1.5 * (0.93 + 0.07 * sin(TIME * 7.0 + rp.x * 3.0 + rp.z * 5.0)) + glut * v_licht * 2.2 * (1.0 - tot) + v_satt.x * v_satt.y * v_blut * (blut_art > 2.5 ? vec3(0.25, 0.8, 1.3) * 1.6 * step(0.8, fract(sin(floor(TIME * 7.0) * 12.7) * 437.5)) : (blut_art > 1.5 ? vec3(1.5, 0.34, 0.03) * (0.7 + 0.3 * sin(TIME * 3.0 + wp.x * 2.0 + wp.z)) : vec3(0.0))) + ader_ton * ader * 0.55 + vec3(1.0, 0.5, 0.05) * 2.4 * riss_glut * smoothstep(0.085, 0.03, abs(rs)) * step(0.5, abs(bruch));
	}
}

float raster(vec3 p, vec3 n) {      // Rasterpunkte in der Ebene, auf der sie liegen: 0 in der Punktmitte, 1 am weitesten weg
	n = abs(n); vec2 q = n.y > 0.6 ? p.xz : (n.x > n.z ? p.zy : p.xy);
	q = mat2(vec2(0.7071, 0.7071), vec2(-0.7071, 0.7071)) * q * 15.0; return length(fract(q) - 0.5) * 1.414;
}

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		float nl = dot(NORMAL, LIGHT); bool umwelt = karte_an > 0.5 || wind > 0.0; vec3 c; float rh;
		if (umwelt) {
			vec3 nw = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; float pt = karte_an > 0.5 && abs(nw.y) < 0.6 && wp.y < 0.1 ? 0.5 : raster(wp, nw);
			float a = smoothstep(0.0, 1.0, ATTENUATION), f = smoothstep(0.02, 0.34, nl);      // Licht 0..1, am Rand loest es sich in Punkte auf
			float h = min(a, f), hell = smoothstep(-0.07, 0.07, h * 1.24 - 0.12 - pt);
			hell = mix(hell, step(0.5, h), step(0.98, abs(h - 0.5) * 2.0));
			float tief = smoothstep(-0.32, -0.3, nl);
			rh = mix(mix(0.34, 0.46, tief), 1.0, hell); c = vec3(v_ton * rh);
			float wo = smoothstep(0.4, 0.49, texture(rausch, (wp.xz + wp.y * vec2(0.8, 0.6)) * 0.013 + vec2(TIME * 0.0016, TIME * 0.0009)).r + 0.17 - 0.24 * smoothstep(2.5, 9.5, length(wp.xz)));      // Wolken- und Baumschatten ziehen ueber den Hof
			wo = smoothstep(-0.07, 0.07, wo * 1.24 - 0.12 - pt); c *= mix(0.84, 1.0, max(wo, 1.0 - hell));
			float hk = c.r / max(v_ton, 0.01); c *= mix(schatten_ton * 1.12, licht_ton, smoothstep(0.55, 0.95, hk)); if (v_laub > 0.02) c = mix(c, laub_ton * mix(0.42, 0.95, smoothstep(0.4, 1.0, hk)) * mix(0.75, 1.0, v_ton), smoothstep(0.02, 0.12, v_laub));
			c *= 1.0 - v_schraff * 0.2 * (1.0 - hell); c = mix(c, v_mal.rgb * mix(schatten_ton * 0.55, licht_ton, max(hell, 0.12)) * mix(0.75, 1.0, rh), v_mal.a);
			float wm = 0.0; for (int i = 0; i < licht_n; i++) { vec3 dl = lichter[i].xyz - wp; float dw = length(dl * vec3(1.0, 0.6, 1.0)), fl = 1.0 + 0.05 * sin(TIME * 8.3 + float(i) * 2.1) + 0.035 * sin(TIME * 19.0 + float(i)); wm = max(wm, (1.0 - dw / (3.3 * lichter[i].w * fl)) * mix(0.55, 1.0, smoothstep(-0.2, 0.5, dot(nw, normalize(dl))))); }
			float w1 = smoothstep(-0.05, 0.05, wm * 1.6 - pt * 0.6), w2 = smoothstep(-0.05, 0.05, wm * 1.6 - 0.5 - pt * 0.45); c = mix(c, v_ton * mix(feuer * 0.8 + 0.06, vec3(1.0), 0.12) * (0.62 + 0.42 * w2) + c * 0.18, w1 * mix(0.62, 0.3, hell)); c *= 1.0 - v_feuer;
			c = mix(c, vec3(ort > 15 && ort < 20 ? 0.93 * mix(0.55, 1.0, hell) : 0.02), v_tinte); rh = mix(0.5, 1.0, hell);
		} else {
			float l = nl + 0.06 - v_schatt * 1.1;      // Figuren schattieren sich nur nach der Form, geworfene Schatten machen die Flaechen unruhig
			 if (schal > 0.5) l = max(l, 0.0) + 0.2;
			float hell = smoothstep(0.112, 0.118, l), voll = smoothstep(0.735, 0.741, l), fr = 1.0 - max(dot(NORMAL, VIEW), 0.0);
			float dunkel = 1.0 - smoothstep(0.2, 0.36, v_ton);
			float ton = v_ton * mix(mix(0.3, 0.5, smoothstep(0.7, 0.9, v_ton)), 1.0, hell) + voll * (0.05 + 0.05 * dunkel);
			float kante = smoothstep(0.56, 0.6, fr) * smoothstep(-0.25, -0.2, nl); ton = mix(ton, max(ton, 0.62), kante * dunkel * 0.8);      // Lichtkante trennt schwarz von schwarz
			float gl = smoothstep(0.908, 0.913, dot(NORMAL, normalize(LIGHT + VIEW))) * v_glanz * hell; ton = mix(ton, 0.95, gl * 0.85);
			rh = mix(0.55, 1.0, hell) + 0.35 * gl + 0.25 * kante; vec3 ak = akzent; c = schal > 0.5 ? ak * mix(0.5, 1.0, hell) : vec3(ton) * mix(vec3(1.0), ak * 1.25, v_akz * smoothstep(0.98, 0.5, v_ton)) + ak * 0.09 * v_akz; c *= 1.0 - v_mal.a;
		}
		vec3 rot = mix(vec3(0.86, 0.02, 0.03), vec3(0.5, 0.0, 0.01), smoothstep(0.35, 0.65, v_dick));
		if (karte_an > 0.5) { rot = mix(vec3(0.8, 0.02, 0.03), vec3(0.52, 0.0, 0.01), smoothstep(0.45, 0.6, v_dick)); rot = mix(rot, vec3(0.3, 0.0, 0.0), v_rand); rot = mix(rot, mix(vec3(1.0, 0.86, 0.86), vec3(1.0, 0.66, 0.66), v_satt.x), v_nass * step(0.6, rh)); rot = mix(rot, vec3(0.6, 0.004, 0.02), v_satt.x * (1.0 - v_nass)); rot = mix(rot, vec3(0.95, 0.42, 0.44), v_satt.z * 0.8); if (blut_art > 0.5 && blut_art < 1.5) rot = mix(rot, mix(vec3(0.72, 0.2, 0.27), vec3(0.97, 0.88, 0.94), max(v_nass, min(v_satt.y, 1.0))), v_satt.x * 0.88); }
		c = mix(c, rot * rh, v_blut * (1.0 - 0.18 * tot));
		DIFFUSE_LIGHT += pow(max(c, vec3(0.0)), vec3(2.2));
	}
}
