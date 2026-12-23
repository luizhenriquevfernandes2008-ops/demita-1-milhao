shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;
void fragment() {
	vec2 p = UV - 0.5; float d = length(p) * 2.0; float a = atan(p.y, p.x);
	float anel = smoothstep(0.09, 0.0, abs(d - 0.82)) * (0.65 + 0.35 * sin(a * 10.0 + TIME * 3.0));
	ALBEDO = vec3(0.35, 1.0, 0.5); ALPHA = (anel + smoothstep(0.85, 0.2, d) * 0.16) * (0.65 + 0.35 * sin(TIME * 4.0));
}
