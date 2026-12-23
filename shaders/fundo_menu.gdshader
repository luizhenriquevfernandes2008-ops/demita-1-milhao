shader_type canvas_item;
// listras e bolinhas andando devagar atrás dos painéis
uniform vec4 a : source_color = vec4(0.10, 0.12, 0.25, 0.80);
uniform vec4 b : source_color = vec4(0.16, 0.19, 0.38, 0.80);
void fragment() {
	vec2 p = UV * vec2(17.8, 10.0); float l = step(0.5, fract((p.x + p.y) * 0.28 - TIME * 0.05));
	vec2 g = fract(p + vec2(TIME * 0.12, -TIME * 0.12)) - 0.5; float bola = smoothstep(0.13, 0.10, length(g)) * 0.35;
	COLOR = mix(a, b, clamp(l * 0.7 + bola, 0.0, 1.0)); COLOR.a += 0.12 * smoothstep(0.3, 0.8, length(UV - 0.5));
}
