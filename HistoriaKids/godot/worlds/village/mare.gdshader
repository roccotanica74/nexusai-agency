shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

// Mare realistico: turchese vicino alla riva, blu profondo al largo,
// onde animate, riflesso del cielo, schiuma sulla battigia e sulle creste.

uniform float tempo = 0.0;
uniform float notte = 0.0;
uniform vec3 colore_bassa : source_color = vec3(0.06, 0.33, 0.35);
uniform vec3 colore_media : source_color = vec3(0.018, 0.19, 0.29);
uniform vec3 colore_profondo : source_color = vec3(0.006, 0.07, 0.18);
uniform vec3 colore_cielo : source_color = vec3(0.45, 0.62, 0.80);
uniform vec3 colore_schiuma : source_color = vec3(0.82, 0.88, 0.90);

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 345.45));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}

float rumore(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float onda(vec2 p, float t) {
	float h = 0.0;
	h += sin(dot(p, vec2(0.9, 1.4)) + t * 1.1) * 0.48;
	h += sin(dot(p, vec2(-1.6, 0.7)) - t * 1.5) * 0.30;
	h += sin(dot(p, vec2(2.6, -2.2)) + t * 2.0) * 0.15;
	h += sin(dot(p, vec2(-3.9, -3.1)) + t * 2.6) * 0.08;
	return h;
}

void vertex() {
	vec4 wp = MODEL_MATRIX * vec4(VERTEX, 1.0);
	float prof = COLOR.r;
	float amp = mix(0.018, 0.055, prof);
	VERTEX.y += (sin(wp.x * 0.09 + TIME * 1.1) + sin(wp.z * 0.13 - TIME * 1.4) * 0.6) * amp;
}

void fragment() {
	float prof = COLOR.r;
	float riva = COLOR.g;
	vec2 q = vec2(UV.x * 0.09, UV.y * 0.11);
	float t = TIME;
	float e = 0.08;
	float h0 = onda(q, t);
	float hx = onda(q + vec2(e, 0.0), t);
	float hz = onda(q + vec2(0.0, e), t);
	vec2 grad = vec2(hx - h0, hz - h0) / e;
	// increspature fini
	vec2 qr = q * 5.5 + vec2(t * 0.12, -t * 0.09);
	float r0 = rumore(qr);
	float rx = rumore(qr + vec2(e, 0.0));
	float rz = rumore(qr + vec2(0.0, e));
	grad += vec2(rx - r0, rz - r0) / e * 0.55;

	vec3 n_world = normalize(vec3(-grad.x * 0.10, 1.0, -grad.y * 0.10));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_world, 0.0)).xyz);

	float fres = pow(1.0 - clamp(dot(NORMAL, normalize(VIEW)), 0.0, 1.0), 3.2);
	vec3 base = mix(colore_profondo, colore_media, smoothstep(0.0, 0.48, prof));
	base = mix(base, colore_bassa, smoothstep(0.40, 0.94, prof));
	// ondulazione di colore (bassi fondali piu' chiari)
	base *= 0.86 + 0.20 * clamp(h0 * 0.5 + 0.5, 0.0, 1.0);

	float creste = smoothstep(0.62, 0.96, onda(q * 1.8 + vec2(0.0, t * 0.06), t * 1.25) * 0.5 + 0.5);
	float frangenti = smoothstep(0.55, 0.95, rumore(vec2(UV.x * 2.2, UV.y * 0.9 - t * 0.25)));
	float schiuma = creste * frangenti * 0.30 * smoothstep(0.05, 0.45, prof);
	schiuma += riva * (0.18 + 0.50 * smoothstep(0.30, 0.88, rumore(vec2(UV.x * 3.0, UV.y * 1.3 - t * 0.45))));
	schiuma = clamp(schiuma, 0.0, 1.0);

	vec3 riflesso = colore_cielo * mix(1.0, 0.16, notte);
	ALBEDO = base * mix(1.0, 0.45, notte) + colore_schiuma * schiuma * 0.32;
	EMISSION = riflesso * fres * 0.06 + colore_schiuma * schiuma * 0.03 * mix(1.0, 0.25, notte);
	ROUGHNESS = 0.21;
	METALLIC = 0.0;
	SPECULAR = 0.22;
}
