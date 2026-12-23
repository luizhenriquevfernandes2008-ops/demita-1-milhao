shader_type spatial;
render_mode world_vertex_coords;
#include "res://shaders/pilha.gdshaderinc"
void vertex() {
	float h = monte(MODEL_MATRIX[3].xz);
	if (h < 0.5) VERTEX = vec3(0.0, -5000.0, 0.0); else VERTEX.y += h;
}
void fragment() { ALBEDO = COLOR.rgb; ROUGHNESS = 0.9; }
