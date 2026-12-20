shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

// Terreno del Monte Pulchiana visitabile: cupola di granito rosato-ocra con
// macchia e prato sui pendii dolci, roccia nuda su pendii ripidi e alta quota.
// Usa le texture fotografiche del prato e della roccia per integrarsi col resto del mondo.

uniform sampler2D tex_erba : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_roccia : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float forza_roccia = 0.0;
uniform float scala_erba = 0.225;
uniform float scala_roccia = 0.16;
uniform vec3 tinta_erba : source_color = vec3(0.84, 0.89, 0.76);
uniform vec3 tinta_roccia : source_color = vec3(0.66, 0.52, 0.43);

varying vec3 wpos;
varying vec3 wnrm;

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

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	mat2 m = mat2(vec2(1.6, 1.2), vec2(-1.2, 1.6));
	for (int i = 0; i < 4; i++) {
		v += a * rumore(p);
		p = m * p + vec2(3.7, 1.3);
		a *= 0.5;
	}
	return v;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 uv = wpos.xz;
	float n1 = fbm(uv * 0.030);
	float n2 = fbm(uv * 0.140 + vec2(7.3, 2.1));
	float n3 = fbm(uv * 0.850 + vec2(2.7, 5.1));
	float pend = 1.0 - clamp(wnrm.y, 0.0, 1.0);
	float quota = smoothstep(16.0, 44.0, wpos.y);
	float roccia = smoothstep(0.36, 0.68, pend * 1.05 + n1 * 0.22 + quota * 0.18);
	roccia = max(roccia, forza_roccia);
	roccia = clamp(roccia + smoothstep(0.68, 0.82, n2) * 0.16 * (1.0 - forza_roccia), 0.0, 1.0);

	// prato fotografato (stessa texture del suolo del villaggio) con chiazze di macchia
	vec3 te = texture(tex_erba, uv * scala_erba).rgb * tinta_erba;
	vec3 erba = te * mix(0.92, 1.05, n2);
	erba = mix(erba, vec3(0.035, 0.055, 0.025), smoothstep(0.58, 0.84, n1) * 0.28);

	// granito rosato fotografato, con seconda scala per rompere la ripetizione
	vec2 uvr = vec2(wpos.x + wpos.y * 0.45, wpos.z - wpos.y * 0.35) * scala_roccia;
	vec3 tr = texture(tex_roccia, uvr).rgb * tinta_roccia;
	vec3 tr2 = texture(tex_roccia, uvr * 0.37 + vec2(0.31, 0.17)).rgb * tinta_roccia;
	vec3 gran = mix(tr, tr2 * 0.86, smoothstep(0.34, 0.70, n1));
	gran *= 0.90 + 0.22 * n3;
	// muschio e licheni sulle sommita' piatte dei massi
	gran = mix(gran, vec3(0.030, 0.050, 0.022), smoothstep(0.55, 0.80, n2) * smoothstep(0.55, 0.85, wnrm.y) * 0.30);

	vec3 col = mix(erba, gran, roccia);
	ALBEDO = col;
	ROUGHNESS = 0.93;
	METALLIC = 0.0;
	SPECULAR = 0.15;
}
