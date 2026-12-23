shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
// Contorno que fica sempre atrás do corpo: não vaza na boca, na barba nem no crachá.
uniform vec3 cor : source_color = vec3(0.3, 1.0, 0.6);
uniform float grossura = 0.016;
uniform float recuo = 0.16;

void vertex() {
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX + NORMAL * grossura, 1.0);
	v.xyz *= 1.0 + recuo / max(length(v.xyz), 0.5);
	POSITION = PROJECTION_MATRIX * v;
}

void fragment() {
	ALBEDO = cor;
}
