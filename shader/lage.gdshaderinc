// Im Browser (Compatibility) gibt es kein Normalenbild. Dort zeichnet eine zweite Kamera mit der Ebene 20 nur Normalen und Kennung, siehe spiel.gd _lagebild.
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
#define IM_LAGEBILD ((CAMERA_VISIBLE_LAYERS & 524288u) != 0u)
#define NUR_BILD if (IM_LAGEBILD) { discard; }
vec3 lage(vec3 n, float kennung) { return pow(clamp(vec3(n.xy * 0.5 + 0.5, kennung), 0.0, 1.0), vec3(2.2)); }
vec3 zeige(vec3 c) { return pow(max(c, vec3(0.0)), vec3(0.4545)); }      // unbeleuchtete Farben kommen dort ungewandelt auf den Schirm
vec3 schirmton(vec3 c) { return c; }
#else
vec3 zeige(vec3 c) { return c; }
vec3 schirmton(vec3 c) { return pow(max(c, vec3(0.0)), vec3(0.4545)); }
#define IM_LAGEBILD false
#define NUR_BILD
vec3 lage(vec3 n, float kennung) { return vec3(0.0); }
#endif
