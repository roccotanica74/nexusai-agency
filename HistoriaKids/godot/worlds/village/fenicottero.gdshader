shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// Fenicotteri: colore per vertice; le ali (|x| > 0.16) sbattono nel vertex shader.
uniform float fase = 0.0;
uniform float velocita = 5.0;
uniform float ampiezza = 0.80;

varying vec3 vcol;

void vertex() {
	vec3 c = COLOR.rgb;
	vcol = c;
	float x = abs(VERTEX.x);
	float ala = smoothstep(0.14, 0.28, x);
	VERTEX.y += sin(TIME * velocita + fase + x * 0.8) * x * ampiezza * ala;
}

void fragment() {
	ALBEDO = vcol;
	ROUGHNESS = 0.85;
	METALLIC = 0.0;
	SPECULAR = 0.20;
}
