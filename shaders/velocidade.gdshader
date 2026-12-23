shader_type canvas_item;
// riscos de quadrinho saindo do centro quando o combo esquenta
uniform float forca = 0.0;
float hash(float n) { return fract(sin(n * 91.7) * 43758.5); }
void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.78, 1.0); float a = atan(p.y, p.x) * 14.0; float d = length(p); float i = floor(a * 2.0); float f = fract(a * 2.0);
	float h = hash(i + floor(TIME * 14.0) * 7.0); float ini = 0.62 + 0.3 * hash(i * 3.1);
	COLOR = vec4(1.0, 0.95, 0.75, step(0.62, h) * smoothstep(0.5, 0.2, abs(f - 0.5)) * smoothstep(ini, ini + 0.25, d) * forca);
}
