shader_type spatial;
uniform float aro = 0.9;   // brilho da atmosfera na borda
varying vec3 p;
float hash(vec3 q) { q = fract(q * 0.3183099 + 0.1); q *= 17.0; return fract(q.x * q.y * q.z * (q.x + q.y + q.z)); }
float noise(vec3 x) { vec3 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
float fbm(vec3 q) { return noise(q) * 0.55 + noise(q * 2.2) * 0.27 + noise(q * 4.7) * 0.18; }
void vertex() { p = normalize(VERTEX); }
void fragment() {
	float c = fbm(p * 2.3 + 5.0); vec3 col = mix(vec3(0.03, 0.17, 0.52), vec3(0.06, 0.36, 0.72), smoothstep(0.36, 0.5, c));
	if (c > 0.52) col = mix(vec3(0.20, 0.52, 0.18), vec3(0.62, 0.52, 0.28), smoothstep(0.56, 0.68, c));
	col = mix(col, vec3(0.95), smoothstep(0.8, 0.9, abs(p.y) + c * 0.12));
	col = mix(col, vec3(1.0), smoothstep(0.52, 0.68, fbm(p * vec3(3.0, 6.0, 3.0) + vec3(TIME * 0.02, 9.0, 0.0))) * 0.85);
	float rim = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 3.0);
	ALBEDO = col; ROUGHNESS = 0.8; EMISSION = col * 0.22 + vec3(0.25, 0.55, 1.0) * rim * aro;
}
