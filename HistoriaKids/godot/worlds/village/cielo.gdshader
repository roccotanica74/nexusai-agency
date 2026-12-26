shader_type sky;

// Cielo dinamico: gradiente giorno/tramonto/notte, sole, luna piena, stelle,
// nuvole procedurali di varie forme (fbm), stella cadente all'orizzonte.

uniform float tempo = 0.0;
uniform vec3 colore_zenit : source_color = vec3(0.12, 0.34, 0.80);
uniform vec3 colore_orizzonte : source_color = vec3(0.58, 0.79, 0.97);
uniform vec3 colore_terra : source_color = vec3(0.22, 0.30, 0.20);
uniform vec3 colore_sole : source_color = vec3(1.0, 0.95, 0.84);
uniform vec3 colore_tramonto : source_color = vec3(1.0, 0.45, 0.18);
uniform vec3 colore_luna : source_color = vec3(0.90, 0.94, 1.0);
uniform vec3 colore_nuv_luce : source_color = vec3(0.98, 0.98, 0.99);
uniform vec3 colore_nuv_ombra : source_color = vec3(0.60, 0.67, 0.78);
uniform vec3 direzione_sole = vec3(0.0, 0.7, 0.7);
uniform vec3 direzione_luna = vec3(0.7, 0.6, -0.3);
uniform float forza_sole = 1.0;
uniform float forza_tramonto = 0.0;
uniform float notte = 0.0;
uniform float stelle = 0.0;
uniform float luna_vis = 0.0;
uniform float copertura = 0.55;
uniform float prestazioni = 0.0;
uniform float stella_attiva = 0.0;
uniform float stella_progresso = 0.0;
uniform vec3 stella_inizio = vec3(0.1, 0.25, 0.96);
uniform vec3 stella_fine = vec3(0.45, 0.07, 0.85);

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 345.45));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}

float hash31(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.11, 0.27, 0.43));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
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

float stelle_campo(vec3 d, float t) {
	float st = 0.0;
	for (int i = 0; i < 3; i++) {
		float sc = 58.0 + 42.0 * float(i);
		vec3 g = d * sc;
		vec3 id = floor(g);
		vec3 f = fract(g) - 0.5;
		float r = hash31(id + float(i) * 19.3);
		float soglia = 0.942 - 0.022 * float(i);
		if (r > soglia) {
			vec3 off = (vec3(hash31(id + 1.7), hash31(id + 5.3), hash31(id + 9.1)) - 0.5) * 0.58;
			float dist = length(f - off);
			float tw = 0.72 + 0.28 * sin(t * (1.2 + r * 2.5) + r * 60.0);
			float brill = pow((r - soglia) / (1.0 - soglia), 2.0);
			st += smoothstep(0.16, 0.0, dist) * tw * (0.35 + 0.85 * brill);
		}
	}
	return st;
}

void sky() {
	vec3 d = normalize(EYEDIR);
	float y = clamp(d.y, 0.0, 1.0);
	vec3 col = mix(colore_orizzonte, colore_zenit, pow(y, 0.55));
	// sotto l'orizzonte: terreno
	float sotto = smoothstep(0.0, -0.14, d.y);
	col = mix(col, colore_terra, sotto);

	vec3 ds = normalize(direzione_sole);
	float sd = max(dot(d, ds), 0.0);

	// bagliore caldo del tramonto vicino al sole e all'orizzonte
	float fascia = exp(-abs(d.y) * 5.0);
	float caldo = pow(sd, 2.5) * fascia * forza_tramonto;
	col = mix(col, colore_tramonto, clamp(caldo * 0.90, 0.0, 0.88));
	col += colore_tramonto * pow(sd, 18.0) * forza_tramonto * 0.45;

	// disco solare e alone
	float disco_sole = smoothstep(0.99975, 0.99992, sd);
	float alone = pow(sd, 160.0) * 0.35 + pow(sd, 10.0) * 0.10;
	col += colore_sole * (disco_sole * 3.0 + alone) * forza_sole;

	// luna piena con mari e alone
	vec3 dl = normalize(direzione_luna);
	float ml = max(dot(d, dl), 0.0);
	float disco_luna = smoothstep(0.99910, 0.99950, ml);
	if (luna_vis > 0.001) {
		vec3 dx = normalize(cross(vec3(0.0, 1.0, 0.0), dl));
		vec3 dy = cross(dl, dx);
		vec2 muv = vec2(dot(d, dx), dot(d, dy)) / 0.030;
		float rn = 0.56;
		if (prestazioni < 0.5) {
			rn = fbm(muv * 2.4 + vec2(4.1, 2.3));
		}
		float mari = smoothstep(0.44, 0.70, rn) * 0.22;
		vec3 superficie = colore_luna * (1.22 - mari * 0.20);
		col = mix(col, superficie, disco_luna * luna_vis);
		float alone_l = pow(ml, 520.0) * 0.65 + pow(ml, 36.0) * 0.14;
		col += colore_luna * alone_l * luna_vis;
	}

	// stelle (saltate in modalità Prestazioni Web: troppi hash per pixel)
	if (stelle > 0.001 && prestazioni < 0.5) {
		float st = stelle_campo(d, tempo);
		col += vec3(0.88, 0.93, 1.0) * st * stelle * smoothstep(-0.02, 0.10, d.y) * 2.1;
	}

	// nuvole procedurali: versione leggera in Prestazioni, nessuna in Ultra, fbm completo in Normale
	if (copertura > 0.01 && d.y > -0.01 && prestazioni < 1.5) {
		vec2 cuv = d.xz / max(d.y + 0.16, 0.07);
		float fade_oriz = smoothstep(-0.01, 0.10, d.y);
		if (prestazioni > 0.5) {
			float n_web = rumore(cuv * 1.25 + vec2(tempo * 0.0055, tempo * 0.0022));
			float dens_web = smoothstep(1.0 - copertura, 1.0 - copertura + 0.24, n_web * 0.80 + 0.12);
			vec3 col_nuv_web = mix(colore_nuv_ombra, colore_nuv_luce, 0.72);
			col = mix(col, col_nuv_web, dens_web * fade_oriz * 0.85);
		} else {
			cuv = cuv * 0.85 + vec2(tempo * 0.0055, tempo * 0.0022);
			vec2 warp = vec2(fbm(cuv * 0.7 + vec2(2.0, 8.0)), fbm(cuv * 0.7 + vec2(11.0, 4.0))) - 0.5;
			vec2 cuvw = cuv + warp * 0.75;
			float n1 = fbm(cuvw * 1.15);
			float n2 = fbm(cuvw * 3.0 + vec2(3.7, 1.2));
			float forma = n1 * 0.72 + n2 * 0.28;
			float dens = smoothstep(1.0 - copertura, 1.0 - copertura + 0.18, forma);
			float luce_n = fbm((cuvw + ds.xz * 0.32) * 1.15);
			float luce = clamp(0.5 + (forma - luce_n) * 2.6, 0.0, 1.0);
			vec3 col_nuv = mix(colore_nuv_ombra, colore_nuv_luce, luce);
			col = mix(col, col_nuv, dens * fade_oriz * 0.94);
		}
	}

	// stella cadente all'orizzonte (dopo le nuvole, cosi' resta visibile)
	if (stella_attiva > 0.001 && prestazioni < 0.5) {
		vec3 sa = normalize(stella_inizio);
		vec3 sb = normalize(stella_fine);
		float scia = 0.0;
		for (int k = 0; k < 24; k++) {
			float tk = stella_progresso - float(k) * 0.014;
			if (tk > 0.0) {
				vec3 sp = normalize(mix(sa, sb, clamp(tk, 0.0, 1.0)));
				float ang = acos(clamp(dot(d, sp), -1.0, 1.0));
				float w = mix(0.0140, 0.0065, float(k) / 23.0);
				float inten = (1.0 - float(k) / 24.0) * stella_attiva;
				scia = max(scia, smoothstep(w, 0.0, ang) * inten);
			}
		}
		col += vec3(0.95, 0.97, 1.0) * scia * 4.5;
	}

	COLOR = col;
}
