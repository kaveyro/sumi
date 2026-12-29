shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, depth_draw_never;
void fragment() { ALBEDO = COLOR.rgb; ALPHA = 1.0; }
