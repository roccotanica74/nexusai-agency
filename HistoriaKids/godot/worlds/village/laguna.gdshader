shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

// Acqua calma e bassa delle lagune costiere (stagni): verde-turchese,
// leggere increspature, riflesso del cielo.

uniform float tempo = 0.0;
uniform float notte = 0.0;
uniform vec3 colore_basso : source_color = vec3(0.03, 0.13, 0.14);
uniform vec3 colore_medio : source_color = vec3(0.02, 0.10, 0.13);
uniform vec3 colore_cielo : source_color = vec3(0.38, 0.53, 0.69);

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 345.45));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}

float rumore(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = UV * 6.0;
	float t = TIME * 0.6;
	float e = 0.08;
	float n0 = rumore(p + vec2(t * 0.20, t * 0.11)) + 0.5 * rumore(p * 2.3 - vec2(t * 0.16, t * 0.07));
	float nx = rumore(p + vec2(e, 0.0) + vec2(t * 0.20, t * 0.11)) + 0.5 * rumore((p + vec2(e, 0.0)) * 2.3 - vec2(t * 0.16, t * 0.07));
	float nz = rumore(p + vec2(0.0, e) + vec2(t * 0.20, t * 0.11)) + 0.5 * rumore((p + vec2(0.0, e)) * 2.3 - vec2(t * 0.16, t * 0.07));
	vec2 grad = vec2(nx - n0, nz - n0) / e;
	vec3 n_world = normalize(vec3(-grad.x * 0.16, 1.0, -grad.y * 0.16));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_world, 0.0)).xyz);
	float fres = pow(1.0 - clamp(dot(NORMAL, normalize(VIEW)), 0.0, 1.0), 3.0);
	vec3 base = mix(colore_basso, colore_medio, clamp(n0 * 0.5, 0.0, 1.0));
	vec3 riflesso = colore_cielo * mix(1.0, 0.16, notte);
	ALBEDO = base * mix(1.0, 0.45, notte);
	EMISSION = riflesso * fres * 0.035;
	ROUGHNESS = 0.22;
	METALLIC = 0.0;
	SPECULAR = 0.25;
}
