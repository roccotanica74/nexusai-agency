shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

// Montagne di sfondo da foto reali della Sardegna (Monte Pulchiana, colline del Lago Omodeo):
// ritaglio con alpha, contrasto/colore rinforzati, foschia atmosferica e bordi sfumati.
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec3 tinta : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 foschia_colore : source_color = vec3(0.58, 0.72, 0.87);
uniform float foschia = 0.20;
uniform float luminosita = 1.0;
uniform float contrasto = 1.25;
uniform float saturazione = 1.18;
uniform float lato_fade = 0.16;
uniform float notte = 0.0;

void fragment() {
	vec4 c = texture(tex, UV);
	vec3 col = c.rgb * tinta * luminosita;
	col = (col - 0.5) * contrasto + 0.5;
	float grigio = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(grigio), col, saturazione);
	col = clamp(col, vec3(0.0), vec3(1.25));
	// UV.y = 0 in cima (cielo), 1 in basso (base): v=0 base, v=1 cima
	float v = 1.0 - UV.y;
	float hz = clamp(foschia * (1.20 - 0.80 * v), 0.0, 0.95);
	col = mix(col, foschia_colore, hz);
	// di notte le montagne diventano sagome blu scuro illuminate dalla luna
	vec3 notte_col = col * vec3(0.16, 0.21, 0.34) + vec3(0.008, 0.012, 0.026);
	col = mix(col, notte_col, clamp(notte, 0.0, 1.0));
	ALBEDO = col;
	float a = smoothstep(0.32, 0.62, c.a);
	a *= smoothstep(0.0, lato_fade, UV.x) * smoothstep(0.0, lato_fade, 1.0 - UV.x);
	ALPHA = a;
}
