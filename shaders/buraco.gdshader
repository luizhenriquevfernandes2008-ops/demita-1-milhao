shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
uniform float forca = 1.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 q = UV * 2.0 - 1.0; float r = length(q); float a = atan(q.y, q.x);
	float w = a + 2.6 / max(r, 0.05) * 0.35 + TIME * 0.35 / max(r, 0.2);
	float n = noise(vec2(cos(w) * 3.0 + r * 9.0, sin(w) * 3.0)) * 0.65 + noise(vec2(cos(w) * 8.0, sin(w) * 8.0 + r * 14.0)) * 0.35;
	float m = smoothstep(0.24, 0.33, r) * smoothstep(1.0, 0.45, r);
	vec3 c = mix(vec3(1.0, 0.85, 0.55), mix(vec3(1.0, 0.35, 0.12), vec3(0.45, 0.10, 0.75), smoothstep(0.5, 0.95, r)), smoothstep(0.3, 0.55, r));
	ALBEDO = c * m * (0.35 + 1.5 * n) * forca;
}
