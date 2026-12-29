shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, depth_draw_never;
#include "res://shader/lage.gdshaderinc"
void fragment() { NUR_BILD ALBEDO = COLOR.rgb; ALPHA = 1.0; ALBEDO = zeige(ALBEDO); }
