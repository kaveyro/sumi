// Rechnet Bewegungen der Universal Animation Library 1 und 2 (Quaternius, CC0) in unsere 32 Werte je Bild um:  node werkzeug/bewegung.mjs
// Ergebnis: modelle/bewegung.bin = u32 Laenge, JSON {name: {ab, bilder, hieb}}, dann float32 [Bild][32], 60 Bilder je Sekunde
import fs from 'fs'; import {lade, klinge, qm, qi, qv, add, sub, mul, norm, dot, cross, len} from './glb.mjs';
const ORT = new URL('.', import.meta.url).pathname.replace(/^\/(\w:)/, '$1'), G1 = lade(ORT + 'quellen/UAL1_Standard.glb'), G2 = lade(ORT + 'quellen/UAL2_Standard.glb'), G = {lage: (c, t) => (G2.namen.includes(c) ? G2 : G1).lage(c, t)}, FPS = 60, R = 180 / Math.PI;
const NAMEN = 'HX HY HZ HW HN HR BW BN BR KW KN GW GR GH KL KS KO ZH LX LY LZ FLX FLY FLZ FLW FLN FRX FRY FRZ FRW FRN DR'.split(' ');
// Gelenke unserer Figur
const J = {becken: [0, .93, 0], bauch: [0, 1.06, 0], brust: [0, 1.24, 0], arm: .19, schulter: 1.42};
const NAH = {HX: 0, HY: -.17, HZ: 0, HW: -28, HN: 16, HR: 0, BW: -8, BN: 8, BR: 0, KW: 0, KN: 6, GW: -72, GR: .42, GH: -.32, KL: -118, KS: -12, KO: 0, FLW: 6, FLN: 0, FRW: -48, FRN: 0};      // Ausgangshaltung: Winkel beginnen in ihrer Naehe
const aq = (a, w) => [...mul(a, Math.sin(w / 2)), Math.cos(w / 2)], Y = [0, 1, 0], X = [1, 0, 0], Z = [0, 0, 1];
const eb = (w, n, r) => qm(qm(aq(Y, w / R), aq(X, -n / R)), aq(Z, -r / R));
const nah = (w, a) => w + 360 * Math.round((a - w) / 360);
const slerp = (a, b, t) => { let d = a.reduce((s, x, i) => s + x * b[i], 0); if (d < 0) { b = b.map(x => -x); } const r = a.map((x, i) => x + (b[i] - x) * t), l = Math.hypot(...r); return r.map(x => x / l); };
function winkel(q, alt) {      // q = Ry(w) Rx(-n) Rz(-r), die zum vorigen Bild passende der beiden Loesungen
	const x = qv(q, X), y = qv(q, Y), z = qv(q, Z); const n = Math.asin(Math.max(-1, Math.min(1, z[1]))) * R; let w, r;
	if (Math.abs(z[1]) > .9995) { w = alt[0]; const o = qv(qi(eb(w, n, 0)), x); r = -Math.atan2(o[1], o[0]) * R; } else { w = Math.atan2(z[0], z[2]) * R; r = -Math.atan2(x[1], y[1]) * R; }
	const l = [[w, n, r], [w + 180, 180 - n, r + 180]].map(k => k.map((v, i) => nah(v, alt[i]))); const m = k => k.reduce((s, v, i) => s + Math.abs(v - alt[i]), 0); return m(l[0]) <= m(l[1]) + 1 ? l[0] : l[1]; }
const T = G.lage('A_TPose', 0), delta = (L, k) => qm(L[k].q, qi(T[k].q)), S = .97, AR = 1.007;
const fussN = v => Math.asin(norm(v)[1]) * R, FN = {r: fussN(sub(T.ball_r.p, T.foot_r.p)), l: fussN(sub(T.ball_l.p, T.foot_l.p))};

function wandle(clip, von, bis, dreh = 0) {
	const n = Math.round((bis - von) * FPS) + 1, erg = []; let alt = {...NAH}; const gier = []; let g0 = 0;
	for (let i = 0; i < n; i++) { const v = qv(delta(G.lage(clip, von + i / FPS), 'pelvis'), [0, 0, -1]); let w = Math.atan2(-v[0], -v[2]) * R; w = i ? nah(w, g0) : w; gier.push(w); g0 = w; }
	const ganz = gier.at(-1) - gier[0], ziel = dreh ? 360 * Math.sign(ganz) : 0; if (dreh) console.log('   Drehung der Huefte', ganz.toFixed(0));
	for (let i = 0; i < n; i++) {
		const L = G.lage(clip, von + i / FPS), a = {}, dr = dreh ? Math.max(0, Math.min(1, (gier[i] - gier[0]) / ganz)) * ziel : 0; const U = aq(Y, -dr / R), P = k => qv(U, L[k].p), Q = k => qm(U, delta(L, k)), W = (k, d) => nah(d, alt[k]);
		a.DR = dr; const h = sub(P('pelvis'), qv(U, [T.pelvis.p[0], 0, T.pelvis.p[2]])); a.HX = h[0] * S; a.HY = (L.pelvis.p[1] - T.pelvis.p[1]) * S; a.HZ = -h[2] * S;
		const bh = Q('pelvis'); [a.HW, a.HN, a.HR] = winkel(bh, [alt.HW, alt.HN, alt.HR]); const bc = Q('spine_03'); [a.BW, a.BN, a.BR] = winkel(qm(qi(bh), bc), [alt.BW, alt.BN, alt.BR]);
		const hh = add(J.becken, [a.HX, a.HY, -a.HZ]), pb = add(hh, qv(bh, sub(J.bauch, J.becken))), pc = add(pb, qv(slerp(bh, bc, .5), sub(J.brust, J.bauch)));
		[a.KW, a.KN] = winkel(Q('Head'), [alt.KW, alt.KN, 0]);
		// Schwerthand
		const sr = add(pc, qv(bc, [J.arm, J.schulter - J.brust[1], 0])), ar = mul(sub(P('hand_r'), P('upperarm_r')), AR), g = sub(add(sr, mul(ar, 1 + .06 / len(ar))), pc); a.GH = g[1]; let gw = Math.atan2(-g[0], -g[2]) * R, gr = Math.hypot(g[0], g[2]);
		const g1 = nah(gw, alt.GW), g2 = nah(gw + 180, alt.GW); if (Math.abs(g1 - alt.GW) <= Math.abs(g2 - alt.GW) + 60 * Math.min(1, gr / .1)) { a.GW = g1; a.GR = gr; } else { a.GW = g2; a.GR = -gr; }
		const Kl = klinge(L), kd = qv(U, Kl.z), vor = qv(U, Kl.vor); const ks = Math.asin(Math.max(-1, Math.min(1, kd[1]))) * R, kl = Math.atan2(-kd[0], -kd[2]) * R; const k = [[kl, ks], [kl + 180, 180 - ks]].map(x => [nah(x[0], alt.KL), nah(x[1], alt.KS)]); const m = x => Math.abs(x[0] - alt.KL) + Math.abs(x[1] - alt.KS); [a.KL, a.KS] = m(k[0]) <= m(k[1]) + 5 ? k[0] : k[1];
		const e0 = mul(cross(qv(aq(Y, a.KL / R), X), kd), -1), sch = norm(sub(vor, mul(kd, dot(vor, kd)))); a.KO = nah(Math.atan2(dot(cross(e0, sch), kd), dot(e0, sch)) * R, alt.KO);
		// freie Hand im Raum der Brust
		const sl = [-J.arm, J.schulter - J.brust[1], 0], lh = add(sl, qv(qi(bc), mul(sub(P('hand_l'), P('upperarm_l')), AR))); a.LX = lh[0]; a.LY = lh[1]; a.LZ = -lh[2]; a.ZH = 0;
		for (const s of ['l', 'r']) { const F = 'F' + s.toUpperCase(), f = mul(P('foot_' + s), S), d = norm(sub(P('ball_' + s), P('foot_' + s))); a[F + 'X'] = f[0]; a[F + 'Y'] = (L['foot_' + s].p[1] - T['foot_' + s].p[1]) * S; a[F + 'Z'] = -f[2]; // zeigt die Spitze ueber die Senkrechte hinaus nach hinten, ist das mehr Neigung und keine halbe Drehung
			const fw = Math.atan2(-d[0], -d[2]) * R, fn = fussN(d), k = [[W(F + 'W', fw), FN[s] - fn], [W(F + 'W', fw + 180), nah(FN[s] - 180 + fn, alt[F + 'N'])]], ab = x => Math.abs(x[0] - alt[F + 'W']) + Math.abs(x[1] - alt[F + 'N']); const z = ab(k[0]) <= ab(k[1]) ? k[0] : k[1], mx = i ? 14 : 999, w = alt[F + 'W'] + Math.max(-mx, Math.min(mx, z[0] - alt[F + 'W']));      // steht der Fuss fast senkrecht, ist die Drehung unbestimmt: nur langsam folgen
			a[F + 'W'] = w; a[F + 'N'] = nah(FN[s] - Math.atan2(d[1], -d[0] * Math.sin(w / R) - d[2] * Math.cos(w / R)) * R, z[1]); }
		erg.push(NAMEN.map(k => a[k])); alt = a;
	}
	return erg; }

// Bogen der Klingenspitze um den Treffer: Ebene durch die Brust, Anfangs- und Endwinkel fuer den gemalten Hieb
function bogen(clip, tt, vor, nach, mitDreh) { const p = []; let x = 0, y = 0;
	for (let t = tt - vor; t <= tt + nach; t += 1 / 240) { const L = G.lage(clip, t), K = klinge(L), o = sub(add(K.h, K.z, .85), L.spine_03.p); p.push(o); }
	let a = 0, b = 0; for (const o of p) { a += o[0] * o[1]; b += o[0] * o[0]; } const kipp = Math.atan2(a, b) * R; let alt = null, w = p.map(o => { const q = qv(aq(Z, -kipp / R), o); let v = Math.atan2(-q[0], -q[2]) * R; v = alt === null ? v : nah(v, alt); alt = v; return v; });
	return {kipp: +kipp.toFixed(1), w0: +w[0].toFixed(0), w1: +w.at(-1).toFixed(0), hoehe: +(G.lage(clip, tt).spine_03.p[1]).toFixed(2)}; }

const LISTE = {hieb1: ['Sword_Regular_A', 0, .433], hieb1r: ['Sword_Regular_A_Rec', 0, .967], hieb2: ['Sword_Regular_B', 0, .533], hieb2r: ['Sword_Regular_B_Rec', 0, 1.033], hieb3: ['Sword_Regular_C', 0, 2, 1], iai: ['Sword_Dash', 0, 1.567], sturz: ['Hit_Knockback', 0, .833], lauf: ['Jog_Fwd_Loop', 0, .9333], brust: ['Hit_Chest', 0, .3333], geh: ['Walk_Loop', 0, 1.3333], quer: ['Sword_Heavy_Combo', 0, .8], hoch: ['Sword_Heavy_Combo', 2.05, 3.65], wank: ['Idle_Shield_Break', 0, 1.0667]};
const kopf = {}, daten = []; let ab = 0;
for (const [n, [c, v, b, d]] of Object.entries(LISTE)) { const e = wandle(c, v, b, d); kopf[n] = {ab, bilder: e.length}; ab += e.length; daten.push(...e.flat()); let sprung = [0]; e.forEach((q, i) => i && q.forEach((x, k) => { const s = Math.abs(x - e[i - 1][k]); if (s > sprung[0] && /W|N$|KL|KS|KO|R$/.test(NAMEN[k]) && !/GR|DR/.test(NAMEN[k])) sprung = [s, NAMEN[k], i]; })); console.log(n, e.length, 'Bilder, groesster Winkelsprung', sprung.map(x => typeof x === 'number' ? +x.toFixed(1) : x).join(' ')); }
if (daten.some(x => !Number.isFinite(x))) throw 'ungueltige Zahl';
console.log(bogen('Sword_Regular_A', .25, .05, .05), bogen('Sword_Regular_B', .267, .04, .05), bogen('Sword_Regular_C', .65, .08, .06), bogen('Sword_Regular_C', .3, .12, .08), bogen('Sword_Dash', .333, .06, .06), 'Samurai', bogen('Sword_Heavy_Combo', .487, .09, .06), bogen('Sword_Heavy_Combo', 2.575, .08, .05));
const k = Buffer.from(JSON.stringify(kopf)), l = Buffer.alloc(4); l.writeUInt32LE(k.length); fs.writeFileSync(ORT + '../modelle/bewegung.bin', Buffer.concat([l, k, Buffer.from(Float32Array.from(daten).buffer)])); console.log(ab, 'Bilder');
