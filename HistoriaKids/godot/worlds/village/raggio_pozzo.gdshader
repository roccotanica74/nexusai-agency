shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never;

// Fascio di luce morbido dall'oculo verso la vasca: additivo, sfuma sui bordi.
uniform vec4 colore : source_color = vec4(1.0, 0.90, 0.74, 1.0);
uniform float intensita = 0.10;

void fragment() {
	float centro = clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0);
	float bordo = pow(centro, 1.7);
	float verticale = 0.30 + 0.70 * sin(clamp(UV.y, 0.0, 1.0) * PI);
	ALBEDO = colore.rgb;
	ALPHA = bordo * verticale * intensita;
}
