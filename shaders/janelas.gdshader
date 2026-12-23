shader_type spatial;
uniform vec4 cor : source_color = vec4(1.0);
varying vec3 wp;
varying vec3 wn;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	vec3 c = cor.rgb; float luz = 0.0;
	if (abs(wn.y) < 0.5) {
		vec2 q = vec2(abs(wn.x) > 0.5 ? wp.z : wp.x, wp.y) / vec2(3.2, 3.8); vec2 f = fract(q);
		float w = step(0.25, f.x) * step(f.x, 0.75) * step(0.25, f.y) * step(f.y, 0.78);
		float longe = smoothstep(500.0, 1000.0, length(VERTEX));   // de longe vira uma média, sem chuvisco
		w = mix(w, 0.27, longe); luz = step(0.8, hash(floor(q))) * w * (1.0 - longe);
		c = mix(c, vec3(0.16, 0.26, 0.40), w * 0.85);
	}
	ALBEDO = c; ROUGHNESS = 0.9; EMISSION = vec3(1.0, 0.72, 0.35) * luz * 0.9;
}
