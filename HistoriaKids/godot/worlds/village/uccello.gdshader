shader_type spatial;
render_mode unshaded, cull_disabled;

// Uccelli e aquile in MultiMesh: il battito delle ali e' calcolato nel vertex shader
// con fase e planata per istanza (INSTANCE_CUSTOM.x = fase, .y = battito 0..1).
uniform vec3 colore : source_color = vec3(0.13, 0.13, 0.15);
uniform float velocita_alettata = 7.0;
uniform float ampiezza = 0.55;

void vertex() {
	float fase = INSTANCE_CUSTOM.x;
	float planata = INSTANCE_CUSTOM.y;
	float x = abs(VERTEX.x);
	float battito = sin(TIME * velocita_alettata + fase + x * 1.4);
	VERTEX.y += battito * x * ampiezza * mix(0.15, 1.0, planata);
	// punte leggermente flesse all'indietro durante il battito
	VERTEX.z += battito * x * 0.10 * planata;
}

void fragment() {
	ALBEDO = colore;
}
