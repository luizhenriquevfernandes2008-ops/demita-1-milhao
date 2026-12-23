shader_type sky;
uniform float galaxia = 0.0;
uniform float dia = 0.0;   // 1 = céu azul da subida, 0 = espaço
float hash(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float noise(vec3 x) { vec3 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
float fbm(vec3 p) { return noise(p) * 0.5 + noise(p * 2.1) * 0.28 + noise(p * 4.3) * 0.14 + noise(p * 8.7) * 0.08; }
void sky() {
	vec3 d = EYEDIR; vec3 col = mix(vec3(0.004, 0.006, 0.016), vec3(0.016, 0.006, 0.04), galaxia);
	float band = exp(-pow(dot(d, normalize(vec3(0.35, 0.8, 0.25))) * 3.2, 2.0));
	float n = fbm(d * 3.0 + 4.0);
	col += mix(vec3(0.05, 0.06, 0.10) * band * n, (vec3(0.42, 0.10, 0.55) * smoothstep(0.42, 0.75, n) + vec3(0.05, 0.30, 0.45) * smoothstep(0.45, 0.8, fbm(d * 2.4 + 11.0)) + vec3(0.6, 0.25, 0.10) * band * n * 0.5) * 0.6, galaxia);
	for (int k = 0; k < 2; k++) {
		float s = k == 0 ? 90.0 : 190.0; vec3 g = floor(d * s); vec3 f = fract(d * s) - 0.5; float r = hash(g + float(k) * 31.0);
		float lim = k == 0 ? 0.988 : 0.975;
		if (r > lim) col += vec3(0.9, 0.95, 1.0) * smoothstep(0.38, 0.0, length(f)) * (r - lim) / (1.0 - lim) * (k == 0 ? 1.6 : 0.8);
	}
	vec3 azul = mix(mix(vec3(0.10, 0.24, 0.62), vec3(0.95, 0.62, 0.38), smoothstep(0.45, 1.0, dia)), vec3(0.05, 0.16, 0.52), smoothstep(-0.12, 0.55, d.y));
	COLOR = mix(col, azul, dia);
}
