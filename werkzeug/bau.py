# Gemeinsame Bausteine fuer Figuren und Arena. Blender-Achsen: x rechts, y vorn, z oben. Godot: (x, z, -y), vorn ist -Z.
import bpy, bmesh, numpy as np, json, math, struct, os
ORT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "modelle")
TAU = math.tau
V = lambda *a: np.array(a, float)
glatt = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))

def rot(achse, w):
    a = np.array(achse, float); a /= np.linalg.norm(a); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3) + math.sin(w) * K + (1 - math.cos(w)) * K @ K

def rohr(pts, rad, n=16, seite=(1, 0, 0), mod=None, eck=1.0):
    """Schlauch entlang pts, rad = Zahl oder (rx, ry) je Ring. Geschlossen mit Deckeln."""
    P = np.array(pts, float); N = len(P); T = np.gradient(P, axis=0); vs = []; s0 = np.array(seite, float)
    for i in range(N):
        t = T[i] / (np.linalg.norm(T[i]) + 1e-9); s = s0 - t * (s0 @ t); s /= np.linalg.norm(s) + 1e-9; o = np.cross(t, s)
        r = rad[i]; rx, ry = r if isinstance(r, (tuple, list)) else (r, r)
        for k in range(n):
            w = TAU * k / n; c, si = math.cos(w), math.sin(w)
            if eck != 1.0: c, si = math.copysign(abs(c) ** eck, c), math.copysign(abs(si) ** eck, si)
            m = mod(w, i / (N - 1)) if mod else 1.0
            vs.append(P[i] + s * rx * c * m + o * ry * si * m)
    fs = [(i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k) for i in range(N - 1) for k in range(n)]
    fs += [tuple(range(n))[::-1], tuple((N - 1) * n + k for k in range(n))]
    return np.array(vs), fs

def platte(P, dicke):
    """Flaeche P[nu][nv] zu einem duennen Koerper."""
    P = np.array(P, float); nu, nv = P.shape[:2]; du = np.gradient(P, axis=0); dv = np.gradient(P, axis=1); n = np.cross(du, dv); n /= np.linalg.norm(n, axis=2, keepdims=True) + 1e-9
    A = (P + n * dicke / 2).reshape(-1, 3); B = (P - n * dicke / 2).reshape(-1, 3); M = nu * nv; i = lambda u, v: u * nv + v
    fs = [(i(u, v), i(u + 1, v), i(u + 1, v + 1), i(u, v + 1)) for u in range(nu - 1) for v in range(nv - 1)]; fs += [tuple(M + k for k in f[::-1]) for f in fs]
    rand = [i(u, 0) for u in range(nu)] + [i(nu - 1, v) for v in range(1, nv)] + [i(u, nv - 1) for u in range(nu - 2, -1, -1)] + [i(0, v) for v in range(nv - 2, 0, -1)]
    fs += [(rand[k], rand[k] + M, rand[(k + 1) % len(rand)] + M, rand[(k + 1) % len(rand)]) for k in range(len(rand))]
    return np.vstack([A, B]), fs

def kugel(mitte, r, nu=20, nv=14, form=None):
    vs = [V(0, 0, 1)]; vs += [V(math.sin(math.pi * j / nv) * math.cos(TAU * i / nu), math.sin(math.pi * j / nv) * math.sin(TAU * i / nu), math.cos(math.pi * j / nv)) for j in range(1, nv) for i in range(nu)] + [V(0, 0, -1)]
    E = len(vs) - 1; k = lambda j, i: 1 + (j - 1) * nu + i % nu
    fs = [(0, k(1, i), k(1, i + 1)) for i in range(nu)] + [(k(j, i), k(j + 1, i), k(j + 1, i + 1), k(j, i + 1)) for j in range(1, nv - 1) for i in range(nu)] + [(k(nv - 1, i), E, k(nv - 1, i + 1)) for i in range(nu)]
    r = np.array(r if isinstance(r, (tuple, list)) else (r, r, r), float)
    return np.array([(v if form is None else form(v)) * r + np.array(mitte, float) for v in vs]), fs

def quader(mitte, mass, R=None):
    m = np.array(mass, float) / 2; vs = np.array([(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)], float) * m
    if R is not None: vs = vs @ np.array(R).T
    return vs + np.array(mitte, float), [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]

class Bau:
    def __init__(s, knochen=None):
        s.k = knochen or []; s.L = {n: [] for n in ("pos", "nrm", "col", "bone", "gew", "teil")}; s.idx = []; s.n = 0; s.teile = []; s.gruppen = []
    def teil(s, vf, ton=.5, art=0., gruppe=0, gew=None, kante=None, fase=0., sub=0, winkel=38, seg=2, wieder=True, schatten=0.):
        """ton: Grauwert (Zahl oder Funktion), art: Muster 0..1 fuer den Shader, kante: Kennung, zwischen deren Werten eine Linie gezogen wird, schatten: 0..1 legt das Teil bei Figuren eher in den Schatten"""
        vs, fs = vf; me = bpy.data.meshes.new("t"); me.from_pydata([tuple(v) for v in vs], [], [tuple(f) for f in fs])
        if wieder:
            bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
        if fase or sub:
            ob = bpy.data.objects.new("t", me); bpy.context.scene.collection.objects.link(ob)
            if fase: m = ob.modifiers.new("b", "BEVEL"); m.width = fase; m.segments = seg; m.limit_method = "ANGLE"
            if sub: m = ob.modifiers.new("s", "SUBSURF"); m.levels = sub
            dg = bpy.context.evaluated_depsgraph_get(); me2 = bpy.data.meshes.new_from_object(ob.evaluated_get(dg)); bpy.data.objects.remove(ob); me = me2
        me.polygons.foreach_set("use_smooth", np.ones(len(me.polygons), bool)); me.set_sharp_from_angle(angle=math.radians(winkel)); me.calc_loop_triangles()
        P = np.zeros(len(me.vertices) * 3); me.vertices.foreach_get("co", P); P = P.reshape(-1, 3)
        N = np.zeros(len(me.loops) * 3); me.corner_normals.foreach_get("vector", N); N = N.reshape(-1, 3)
        LV = np.zeros(len(me.loops), int); me.loops.foreach_get("vertex_index", LV)
        TL = np.zeros(len(me.loop_triangles) * 3, int); me.loop_triangles.foreach_get("loops", TL)
        S = np.hstack([LV[:, None], np.round(N * 200).astype(int)]); _, erst, inv = np.unique(S, axis=0, return_index=True, return_inverse=True); inv = inv.reshape(-1)
        p = P[LV[erst]]; n = N[erst]; M = len(p); tid = len(s.teile); s.teile.append(tid); s.gruppen.append(gruppe)
        t = np.array([ton(q) for q in p]) if callable(ton) else np.full(M, ton)
        kid = (tid * 0.37 % 1.0) if kante is None else kante
        s.L["pos"].append(p[:, [0, 2, 1]] * [1, 1, -1]); s.L["nrm"].append(n[:, [0, 2, 1]] * [1, 1, -1])
        s.L["col"].append(np.stack([t, np.full(M, art), np.full(M, kid), np.full(M, 1 - schatten)], 1)); s.L["teil"].append(np.full(M, tid))
        b = np.zeros((M, 4), int); g = np.zeros((M, 4)); g[:, 0] = 1
        if gew is not None:
            for i, q in enumerate(p):
                w = sorted(gew(q).items(), key=lambda x: -x[1])[:4]; su = sum(x[1] for x in w)
                for j, (kn, x) in enumerate(w): b[i, j] = s.k.index(kn); g[i, j] = x / su
        s.L["bone"].append(b); s.L["gew"].append(g)
        s.idx.append(inv[TL].reshape(-1, 3)[:, ::-1] + s.n); s.n += M; bpy.data.meshes.remove(me); return tid
    def schreib(s, name, extra=None):
        A = {k: np.concatenate(v).astype(np.int32 if k in ("bone",) else np.float32) for k, v in s.L.items()}; A["idx"] = np.concatenate(s.idx).astype(np.int32)
        kopf = {"felder": {}, "gruppen": s.gruppen, **(extra or {})}; blob = b""
        for k, a in A.items(): kopf["felder"][k] = [len(blob), a.size, "i" if a.dtype == np.int32 else "f"]; blob += a.tobytes()
        j = json.dumps(kopf).encode(); j += b" " * (-len(j) % 4)
        with open(os.path.join(ORT, name + ".bin"), "wb") as f: f.write(struct.pack("<I", len(j)) + j + blob)
        print(f"{name}: {s.n} Punkte, {len(A['idx']) // 3} Dreiecke, {len(s.teile)} Teile")
