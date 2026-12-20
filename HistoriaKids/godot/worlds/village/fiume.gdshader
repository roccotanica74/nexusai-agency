shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_disabled, specular_schlick_ggx;

// Fiumi del perimetro: acqua corrente con onde che scorrono lungo il letto,
// riflesso del cielo (Fresnel) e schiuma leggera sulle rive.
uniform vec3 colore_profondo : source_color = vec3(0.010, 0.045, 0.060);
uniform vec3 colore_acqua : source_color = vec3(0.022, 0.125, 0.145);
uniform vec3 colore_riflesso : source_color = vec3(0.52, 0.70, 0.82);
uniform vec3 colore_spuma : source_color = vec3(0.76, 0.84, 0.86);
uniform float velocita = 0.42;

vec2 warp(vec2 p, float t) {
	return p + 0.18 * vec2(sin(p.y * 0.9 + t * 0.5), cos(p.x * 1.2 - t * 0.4));
}

float wave(vec2 p, float t) {
	float h = 0.0;
	h += sin(dot(p, vec2(1.3, 0.7)) + t) * 0.46;
	h += sin(dot(p, vec2(-1.1, 1.8)) - t * 1.1) * 0.30;
	h += sin(dot(p, vec2(2.9, -2.2)) + t * 1.6) * 0.16;
	h += sin(dot(p, vec2(-4.7, -3.4)) + t * 2.2) * 0.09;
	return h;
}

float ripple(vec2 p, float t) {
	float h = 0.0;
	h += sin(dot(p, vec2(3.1, 1.3)) + t * 1.3) * 0.5;
	h += sin(dot(p, vec2(-2.7, 3.9)) - t * 1.6) * 0.5;
	h += sin(dot(p, vec2(5.8, -3.1)) + t * 2.1) * 0.35;
	return h;
}

void vertex() {
	float flusso = TIME * velocita;
	VERTEX.y += wave(vec2(UV.x * 3.0, UV.y * 5.0 - flusso * 1.8), TIME * 0.7) * 0.014;
}

void fragment() {
	float flusso = TIME * velocita;
	vec2 q = vec2(UV.x * 2.4, UV.y * 4.2 - flusso * 1.8);
	q = warp(q, TIME * 0.6);
	float e = 0.07;
	float h0 = wave(q, TIME * 0.8);
	float hx = wave(q + vec2(e, 0.0), TIME * 0.8);
	float hz = wave(q + vec2(0.0, e), TIME * 0.8);
	vec2 grad = vec2(hx - h0, hz - h0) / e;

	vec2 qr = vec2(UV.x * 4.6, UV.y * 7.0 - flusso * 2.6);
	vec2 wr = warp(qr, TIME * 0.9);
	float r0 = ripple(wr, TIME);
	float rx = ripple(wr + vec2(e, 0.0), TIME);
	float rz = ripple(wr + vec2(0.0, e), TIME);
	grad += vec2(rx - r0, rz - r0) / e * 0.20;

	vec3 n_world = normalize(vec3(-grad.x * 0.060, 1.0, -grad.y * 0.060));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_world, 0.0)).xyz);

	float fres = pow(1.0 - clamp(dot(NORMAL, normalize(VIEW)), 0.0, 1.0), 3.0);
	float centro = smoothstep(0.0, 0.42, UV.x) * smoothstep(0.0, 0.42, 1.0 - UV.x);
	vec3 base = mix(colore_profondo, colore_acqua, 0.30 + 0.40 * clamp(h0 * 0.5 + 0.5, 0.0, 1.0));
	base = mix(base * 0.86, base, centro);

	float riva = 1.0 - smoothstep(0.0, 0.055, min(UV.x, 1.0 - UV.x));
	float schiuma = riva * (0.40 + 0.60 * smoothstep(0.10, 0.85, ripple(wr * 1.6 + vec2(0.0, -flusso * 2.2), TIME * 1.2) * 0.5 + 0.5));
	schiuma += 0.06 * smoothstep(0.90, 1.0, ripple(wr * 2.0 + vec2(flusso * 0.3, -flusso * 1.6), TIME * 1.4));

	ALBEDO = base + colore_spuma * schiuma * 0.30;
	EMISSION = colore_riflesso * fres * 0.08 + colore_spuma * schiuma * 0.025;
	ROUGHNESS = 0.09;
	METALLIC = 0.0;
	SPECULAR = 0.72;
	ALPHA = 1.0;
}
