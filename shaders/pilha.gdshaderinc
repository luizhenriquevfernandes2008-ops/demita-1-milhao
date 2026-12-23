// Altura do monte de demitidos num ponto do chão (mesma conta de Pilha.altura no código).
uniform float topo = 0.0;
uniform float raio = 30.0;
uniform vec2 centro = vec2(-20.0, -62.0);
float monte(vec2 p) {
	float d = length((p - centro) * vec2(0.8, 1.0)) / raio;
	float h = topo * pow(max(0.0, 1.0 - d * d), 0.8);
	h *= 1.0 + 0.06 * sin(p.x * 0.31) * cos(p.y * 0.27) + 0.04 * sin(p.x * 0.11 + p.y * 0.17);
	return h * smoothstep(-15.5, -21.0, p.y);
}
