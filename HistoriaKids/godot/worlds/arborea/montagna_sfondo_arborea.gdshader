shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

// Montagne di sfondo per l'area di Arborea: stesso stile fotografico della
// Gallura, ma profili/sagome propri (diversi da Torres) con creste piu'
// seghettate, vette multiple e asimmetrie personalizzate.

uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform vec3 tinta : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 foschia_colore : source_color = vec3(0.58, 0.72, 0.87);
uniform float foschia = 0.20;
uniform float luminosita = 1.0;
uniform float contrasto = 1.25;
uniform float saturazione = 1.18;
uniform float lato_fade = 0.16;
uniform float notte = 0.0;

// Profilo della nuova montagna (0 = sagoma originale della foto, 1 = sagoma nuova)
uniform float profilo_forza = 0.0;
uniform float profilo_picchi = 1.0;
uniform float profilo_fase = 0.0;
uniform float profilo_asimmetria = 0.0;
uniform float profilo_frattura = 0.0;
uniform float profilo_altezza = 0.85;
uniform float inverti_uv = 0.0;

void fragment() {
	float ux = UV.x;
	if (inverti_uv > 0.5) {
		ux = 1.0 - ux;
	}
	vec4 c = texture(tex, vec2(ux, UV.y));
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
	if (profilo_forza > 0.01) {
		float u = UV.x;
		float env = pow(max(sin(PI * u), 0.0), 0.50);
		float onde = 0.56
			+ 0.23 * sin(TAU * u * profilo_picchi + profilo_fase)
			+ 0.12 * sin(TAU * u * profilo_picchi * 2.31 + profilo_fase * 1.7)
			+ 0.06 * sin(TAU * u * profilo_picchi * 4.7 + profilo_fase * 0.6);
		// creste seghettate: seconda armonica in valore assoluto (solo Arborea)
		float cresta = 0.085 * pow(abs(sin(TAU * u * (profilo_picchi * 1.6 + 0.9) + profilo_fase * 1.3)), 1.6);
		onde = max(onde - cresta, 0.10);
		float frattura = 1.0 + profilo_frattura * (
			0.5 * sin(TAU * u * (profilo_picchi * 7.3 + 3.0) + profilo_fase * 2.1)
			+ 0.5 * sin(TAU * u * (profilo_picchi * 11.7 + 1.0) + profilo_fase * 0.4));
		float asym = mix(1.0, 0.68 + 0.62 * u, profilo_asimmetria);
		float prof = clamp(env * onde * frattura * asym * profilo_altezza, 0.0, 0.97);
		float h = 1.0 - UV.y;
		float dentro = 1.0 - smoothstep(prof - 0.008, prof + 0.012, h);
		a *= mix(1.0, dentro, clamp(profilo_forza, 0.0, 1.0));
	}
	ALPHA = a;
}
