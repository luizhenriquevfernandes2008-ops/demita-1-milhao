shader_type spatial;
render_mode world_vertex_coords, cull_back;
#include "res://shaders/pilha.gdshaderinc"
varying vec3 wp;
varying float h;
varying vec3 wn;
vec2 hash(vec2 p) { p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3))); return fract(sin(p) * 43758.5453); }
void vertex() {
	h = monte(VERTEX.xz);
	float hx = monte(VERTEX.xz + vec2(1.0, 0.0));
	float hz = monte(VERTEX.xz + vec2(0.0, 1.0));
	NORMAL = normalize(vec3(h - hx, 1.0, h - hz));
	wn = NORMAL;
	VERTEX.y += h - 0.4;
	wp = VERTEX;
}
void fragment() {
	if (h < 0.15) discard;
	// cada célula é uma pessoa vista de longe: camisa, calça ou cabeça
	vec2 q = (wn.y > 0.6 ? wp.xz : (abs(wn.z) > abs(wn.x) ? wp.xy : wp.zy)) * 1.05; vec2 c = floor(q); float best = 9.0; vec2 id = c;
	for (int i = -1; i <= 1; i++) for (int j = -1; j <= 1; j++) {
		vec2 g = c + vec2(float(i), float(j)); vec2 o = g + hash(g); vec2 d = q - o; float a = hash(g + 7.0).x * 6.28;
		d = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * d; float l = length(d * vec2(0.6, 1.25));
		if (l < best) { best = l; id = g; }
	}
	float k = hash(id + 3.0).x;
	vec3 cor = k < 0.18 ? vec3(0.16, 0.40, 0.75) : k < 0.34 ? vec3(0.93, 0.62, 0.42) : k < 0.48 ? vec3(0.95, 0.72, 0.20) : k < 0.62 ? vec3(0.10, 0.12, 0.25) : k < 0.76 ? vec3(0.80, 0.18, 0.15) : k < 0.88 ? vec3(0.90, 0.88, 0.80) : vec3(0.40, 0.20, 0.50);
	ALBEDO = pow(cor, vec3(1.3)) * mix(1.05, 0.28, smoothstep(0.15, 0.75, best));
	ROUGHNESS = 0.95;
}
