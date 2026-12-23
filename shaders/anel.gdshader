shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;
uniform vec4 cor : source_color = vec4(1.0);
uniform float k = 0.0;
void fragment() {
	float d = length(UV - 0.5) * 2.0; float r = mix(0.15, 0.95, 1.0 - pow(1.0 - k, 3.0)); float l = 0.22 * (1.0 - k) + 0.01;
	ALBEDO = cor.rgb; ALPHA = smoothstep(l, 0.0, abs(d - r)) * (1.0 - k) * 0.8;
}
