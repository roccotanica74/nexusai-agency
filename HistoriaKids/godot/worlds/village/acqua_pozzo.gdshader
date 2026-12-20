shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_disabled, specular_schlick_ggx;

// Acqua della vasca del pozzo: onde stratificate, riflesso di Fresnel,
// trasparente al centro (si intravedono i sassolini) e piu' densa verso il bordo.
uniform vec3 colore_profondo : source_color = vec3(0.010, 0.10, 0.10);
uniform vec3 colore_medio : source_color = vec3(0.022, 0.31, 0.29);
uniform vec3 colore_basso : source_color = vec3(0.070, 0.43, 0.37);
uniform vec3 colore_riflesso : source_color = vec3(0.85, 0.93, 0.96);
uniform float velocita = 0.55;

vec2 warp(vec2 p, float t) {
	return p + 0.18 * vec2(sin(p.y * 1.7 + t * 0.7), cos(p.x * 1.3 - t * 0.6));
}

float wave(vec2 p, float t) {
	float h = 0.0;
	h += sin(dot(p, vec2(2.1, 1.3)) + t) * 0.50;
	h += sin(dot(p, vec2(-1.7, 2.6)) - t * 1.15) * 0.28;
	h += sin(dot(p, vec2(4.3, -3.1)) + t * 1.6) * 0.12;
	h += sin(dot(p, vec2(-7.2, -4.1)) + t * 2.2) * 0.07;
	h += sin(dot(p, vec2(9.4, -6.3)) - t * 2.7) * 0.05;
	return h;
}

float ripple(vec2 p, float t) {
	float h = 0.0;
	h += sin(dot(p, vec2(6.3, 1.9)) + t * 1.5) * 0.5;
	h += sin(dot(p, vec2(-4.7, 7.2)) - t * 1.9) * 0.5;
	h += sin(dot(p, vec2(10.1, -5.4)) + t * 2.5) * 0.35;
	return h;
}

void vertex() {
	VERTEX.y += wave(VERTEX.xz * 0.9, TIME * velocita) * 0.008;
}

void fragment() {
	float t = TIME * velocita;
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	vec2 q = warp(p * 3.0, t);
	float e = 0.05;
	float h0 = wave(q, t);
	float hx = wave(q + vec2(e, 0.0), t);
	float hz = wave(q + vec2(0.0, e), t);
	vec2 grad = vec2(hx - h0, hz - h0) / e;

	vec2 wr = warp(q * 2.3, t * 1.3);
	float r0 = ripple(wr, TIME * 0.8);
	float rx = ripple(warp((q + vec2(e, 0.0)) * 2.3, t * 1.3), TIME * 0.8);
	float rz = ripple(warp((q + vec2(0.0, e)) * 2.3, t * 1.3), TIME * 0.8);
	grad += vec2(rx - r0, rz - r0) / e * 0.26;

	vec3 n_world = normalize(vec3(-grad.x * 0.075, 1.0, -grad.y * 0.075));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_world, 0.0)).xyz);

	float fres = pow(1.0 - clamp(dot(NORMAL, normalize(VIEW)), 0.0, 1.0), 3.0);
	vec3 base = mix(colore_profondo, colore_medio, smoothstep(0.10, 0.70, r));
	base = mix(base, colore_basso, smoothstep(0.68, 0.98, r));

	// riflessi sottili e irregolari (non a pois)
	float g1 = smoothstep(0.80, 0.99, ripple(wr * 1.7 + vec2(t * 0.16, -t * 0.11), t));
	float g2 = smoothstep(0.86, 1.0, ripple(wr * 2.5 + vec2(-t * 0.14, t * 0.19), t * 1.2));
	float luccica = clamp(g1 * 0.5 + g2 * 0.5, 0.0, 1.0);

	ALBEDO = base + vec3(0.018, 0.05, 0.05) * (0.4 + 0.6 * h0);
	EMISSION = colore_riflesso * fres * 0.20 + vec3(0.08, 0.26, 0.24) * luccica * 0.035 * smoothstep(0.0, 0.9, r);
	ROUGHNESS = 0.035;
	METALLIC = 0.0;
	SPECULAR = 0.85;
	ALPHA = mix(0.84, 0.94, smoothstep(0.0, 0.85, r)) + 0.05 * fres;
}
