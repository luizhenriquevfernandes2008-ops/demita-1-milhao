shader_type spatial;
varying vec3 w;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec2 hash2(vec2 p) { return vec2(hash(p), hash(p + 41.7)); }
float noise(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
// uma camada de crateras: borda levantada e fundo baixo
float crateras(vec2 p, float dens) {
	vec2 c = floor(p); float h = 0.0;
	for (int i = -1; i <= 1; i++) for (int j = -1; j <= 1; j++) {
		vec2 g = c + vec2(float(i), float(j)); if (hash(g + 9.0) > dens) continue;
		float r = mix(0.15, 0.48, hash(g + 3.0)); float d = length(p - g - hash2(g)) / r;
		h += r * (exp(-pow((d - 1.0) * 4.5, 2.0)) * 0.45 - (1.0 - smoothstep(0.55, 1.0, d)) * 0.4);
	}
	return h;
}
float alt(vec2 p) { return crateras(p * 0.012, 0.6) * 46.0 + crateras(p * 0.045 + 7.0, 0.55) * 12.0 + crateras(p * 0.16 + 3.0, 0.5) * 3.2 + noise(p * 0.03) * 5.0 + noise(p * 0.5) * 0.35; }
void vertex() { w = VERTEX; }
void fragment() {
	vec2 p = w.xz; float h = alt(p); vec2 e = vec2(0.35, 0.0);
	vec2 g = vec2(alt(p + e.xy) - h, alt(p + e.yx) - h) / e.x * exp(-length(VERTEX) * 0.0016);
	NORMAL = normalize(NORMAL - (VIEW_MATRIX * vec4(g.x, 0.0, g.y, 0.0)).xyz * 0.85);
	float n = noise(p * 0.008) * 0.6 + noise(p * 0.05) * 0.4;
	ALBEDO = mix(vec3(0.20, 0.21, 0.26), vec3(0.52, 0.52, 0.56), n) * clamp(1.0 + h * 0.012, 0.6, 1.25); ROUGHNESS = 1.0; SPECULAR = 0.1;
}
