// Nachbearbeitung: Konturen aus Tiefe, Normalen und Kennung, dazu Papier. Der Rand der Welt bleibt unbemaltes Blatt.
shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, fog_disabled, shadows_disabled, cull_disabled;
#include "res://shader/lage.gdshaderinc"
global uniform float farbe;
uniform sampler2D bild : hint_screen_texture, filter_nearest, repeat_disable;
uniform sampler2D tiefe : hint_depth_texture, filter_nearest, repeat_disable;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
uniform sampler2D nr : filter_nearest, repeat_disable;      // kommt aus dem Lagebild, siehe lage.gdshaderinc
#else
uniform sampler2D nr : hint_normal_roughness_texture, filter_nearest, repeat_disable;
#endif
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
uniform sampler2D papier : repeat_enable, filter_linear_mipmap;
uniform vec2 schub;
uniform float umkehr = 0.0;
uniform vec3 umkehrTon = vec3(1.0);
uniform float gefahr = 0.0;
uniform float takt = 0.0;
uniform float fokus = 0.0;
uniform vec3 sonne = vec3(0.0);      // Titelbild: Ort im Bild und Halbmesser, 0 = keine
uniform float nacht = 0.0;      // 1 = jenseits des Hofs steht kein Papier, sondern Dunkel
uniform float haus = 0.0;      // im Studio reicht das Bild bis an die Mauern statt im Kreis um die Mitte
uniform float dunstig = 1.0;      // Bodennebel, in der Werkstatt aus
uniform float fett = 1.25;      // Strichstaerke, groesser fuer Nahaufnahmen

void vertex() { POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0); }

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
float z(vec2 uv, mat4 ip) { vec4 p = ip * vec4(vec3(uv, texture(tiefe, uv).r) * 2.0 - 1.0, 1.0); return -p.z / p.w; }
vec4 nrm(vec2 uv) { vec3 p = texture(nr, uv).rgb; vec2 n = p.rg * 2.0 - 1.0; return vec4(n, sqrt(max(0.0, 1.0 - dot(n, n))), p.b); }
#else
float z(vec2 uv, mat4 ip) { vec4 p = ip * vec4(uv * 2.0 - 1.0, texture(tiefe, uv).r, 1.0); return -p.z / p.w; }
vec4 nrm(vec2 uv) { vec4 p = texture(nr, uv); return vec4(normalize(p.xyz * 2.0 - 1.0), p.a); }      // Godot entschluesselt die Rauheit beim Lesen schon selbst
#endif

void fragment() {
	float ps = VIEWPORT_SIZE.y / 1080.0; vec2 px = ps / VIEWPORT_SIZE, uv = SCREEN_UV;
	vec2 blatt = FRAGCOORD.xy / ps / 1024.0 * vec2(1.0, -1.0) + schub;
	vec4 r1 = texture(rausch, blatt * 2.0), r2 = texture(rausch, blatt * 3.0 + takt * 0.37);
	vec2 w = uv + (r1.rg - 0.5) * px * 0.9;
	float zc = z(w, INV_PROJECTION_MATRIX); vec4 nc = nrm(w);
	float welt = step(nrm(uv).a, 0.47); float dick = mix(0.95, 1.45, r1.g) * mix(1.0, 0.72, welt) * fett;
	float silu = 0.0, innen = 0.0, zmin = zc;
	for (int i = 0; i < 4; i++) {
		vec2 d = i == 0 ? vec2(1, 0) : i == 1 ? vec2(0, 1) : i == 2 ? vec2(0.71, 0.71) : vec2(0.71, -0.71);
		vec2 a = d * px * dick * 1.35, b = d * px * dick * 0.75;
		float za = z(w + a, INV_PROJECTION_MATRIX), zb = z(w - a, INV_PROJECTION_MATRIX);
		silu = max(silu, abs(za + zb - 2.0 * zc) / zc); zmin = min(zmin, min(za, zb));
		vec4 na = nrm(w + b), nb = nrm(w - b);
		innen = max(innen, max(1.0 - dot(na.xyz, nb.xyz), 0.0) * 0.9); innen = max(innen, step(0.006, abs(na.a - nb.a)) * 0.62);
	}
	float strich = smoothstep(0.0035, 0.009, silu);
	strich = max(strich, smoothstep(0.25, 0.6, innen) * 0.95);
	strich *= 1.0 - step(0.965, nrm(uv).a);
	float nah = 0.0, fern2 = 0.0;
	if (nc.a < 0.47) for (int i = 0; i < 10; i++) { float w2 = float(i) * 0.6283; vec2 o = vec2(cos(w2), sin(w2)) * px; nah = max(nah, step(0.49, nrm(w + o * 1.9 * dick).a)); fern2 = max(fern2, step(0.49, nrm(w + o * 4.2).a)); }
	float saum = fern2 * (1.0 - nah); strich = max(strich * (1.0 - saum), nah);
	vec4 v = INV_PROJECTION_MATRIX * vec4(uv * 2.0 - 1.0, 0.5, 1.0); vec3 strahl = v.xyz / v.w; strahl *= zmin / -strahl.z;
	vec3 wp = (INV_VIEW_MATRIX * vec4(strahl, 1.0)).xyz;
	float fern = length(wp.xz * vec2(0.92, 1.0)) + (r1.r - 0.5) * 5.0 + max(wp.y - 3.0, 0.0) * 0.5 + max(-wp.y - 0.8, 0.0) * 1.15;      // in der Tiefe wird es wieder leeres Papier
	if (haus > 0.5) { vec2 au = abs(wp.xz - vec2(0.0, 18.4)) - vec2(28.9, 29.6); fern = 11.5 + max(max(au.x, au.y), 0.0) + (r1.r - 0.5) * 3.0 * step(-2.0, max(au.x, au.y)) + max(wp.y - 4.4, 0.0) * 0.5; }
	float wasch = 1.0 - smoothstep(12.0, 15.5, fern), kont = 1.0 - smoothstep(14.5, 18.5, fern + (r2.r - 0.5) * 3.0);

	vec3 c = schirmton(texture(bild, uv).rgb);
	vec4 pa = texture(papier, blatt); vec4 pf = texture(papier, blatt * 2.3 + 0.3);
	float gb = max(c.g, c.b), rot = clamp((c.r - gb) * 6.0, 0.0, 1.0) * smoothstep(0.52, 0.42, gb / max(c.r, 0.01));      // nur Blut, nicht das warme Licht
	vec3 dk = 1.0 - clamp(c, 0.0, 1.0);
	dk *= mix(0.97, 1.03, pa.r);
	dk = mix(vec3(0.965 - 0.03 * r2.g), dk, max(wasch, 1.0 - nacht)); dk *= max(wasch, nacht) * (1.0 - 0.93 * saum); float lin = strich * kont; vec3 lf = mix(vec3(0.97), min(dk + mix(0.13, 0.38, smoothstep(0.1, 0.5, wp.y)), vec3(0.97)), welt * (1.0 - nah)); dk = mix(dk, max(dk, lf), lin * (1.0 - nacht * (1.0 - wasch)));      // Figuren schwarz umrandet, die Welt nur einen Ton dunkler als ihre Flaeche
	float figur = step(0.49, nrm(uv).a);
	// Bodennebel in zwei klaren Stufen, zum Rand des Hofs hin dichter
	float nb = texture(rausch, wp.xz * vec2(0.022, 0.035) + vec2(TIME * 0.004, 0.0)).r * 0.65 + texture(rausch, wp.xz * 0.06 - vec2(TIME * 0.006, 0.0)).g * 0.35 + smoothstep(7.0, 13.0, fern) * 0.34 - 0.1 - smoothstep(0.2, 1.8, wp.y) * 0.3;
	float dunst = (smoothstep(0.6, 0.64, nb) * 0.3 + smoothstep(0.7, 0.74, nb) * 0.3) * smoothstep(5.0, 8.0, fern) * dunstig; dk *= 1.0 - dunst * (1.0 - figur) * (1.0 - rot);
	// Lichtbahnen schraeg durchs Bild
	float qs = (uv.x * 1.78 * 0.82 + uv.y * 0.57) * 0.55 + schub.x * 0.25; float ls = smoothstep(0.54, 0.6, texture(rausch, vec2(qs, 0.31 + TIME * 0.002)).r) * smoothstep(1.1, 0.0, uv.y + uv.x * 0.3); dk *= 1.0 - 0.3 * ls * (1.0 - figur * 0.7);
	vec3 weiss = mix(vec3(0.955, 0.95, 0.94), vec3(0.88, 0.8, 0.66), farbe) * (1.0 - 0.025 * pf.r - 0.02 * pa.b);
	float ecke = smoothstep(0.62, 1.05, length((uv - 0.5) * vec2(1.12, 1.18)) + (r1.r - 0.5) * 0.1 + gefahr * 0.3);
	dk = mix(dk, vec3(0.96), ecke * (0.35 + 0.6 * gefahr));
	if (fokus > 0.01) {      // Tempolinien von den Raendern zur Mitte
		vec2 m = (uv - vec2(0.5, 0.52)) * vec2(1.78, 1.0); float w3 = atan(m.y, m.x) * 24.0, zelle = floor(w3), hz = fract(sin(zelle * 91.7 + takt * 13.1) * 4375.5), hy = fract(hz * 57.3);
		float in3 = mix(1.0, 0.36, fokus) + hz * 0.3, br = (length(m) - in3) * 1.1 * (0.35 + hy); float tl = smoothstep(0.02, -0.02, abs(fract(w3) - 0.5) - br) * step(0.3, hy);
		dk = mix(dk, vec3(hy > 0.66 ? 0.0 : 0.97), tl );
	}
	vec3 aus = weiss * (1.0 - dk); vec3 ueber = max(c - 1.0, vec3(0.0)); aus = mix(aus, c, clamp(max(ueber.r, max(ueber.g, ueber.b)) * 4.0, 0.0, 1.0) * (1.0 - strich * 0.6));      // Leuchtendes bleibt ueber Weiss, damit es glueht
	if (sonne.z > 0.01) {      // rote Sonne hinter allem, unten im Dunst
		vec2 sd = (uv - sonne.xy) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0); float sr = length(sd) + (r1.g - 0.5) * 0.008; float su = smoothstep(sonne.z, sonne.z - 0.004, sr) * smoothstep(0.02, 0.3, texture(rausch, vec2(sd.x * 0.5, sd.y * 2.6) + TIME * 0.003).r * 0.5 + 0.42 - smoothstep(0.0, 0.3, sd.y) * 0.75);
		aus = mix(aus, vec3(0.8, 0.03, 0.04) * (0.9 + 0.12 * pf.r), su * (1.0 - wasch) * (1.0 - max(strich * kont, figur)));
	}
	if (umkehr > 0.5) { float h = dot(aus, vec3(0.3, 0.5, 0.2)); aus = mix(vec3(smoothstep(0.5, 0.18, h)) * 0.95 * umkehrTon, vec3(0.86, 0.02, 0.04), step(0.4, rot) * (1.0 - strich)); }
	ALBEDO = zeige(pow(clamp(aus, 0.0, 3.0), vec3(2.2)));
}
