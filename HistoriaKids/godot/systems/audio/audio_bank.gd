class_name AudioBank
extends RefCounted

## Registro centrale dei suoni. I file sono OGG Vorbis in assets/audio/.
## UI/SFX/passi: Kenney CC0 (vedi assets/audio/licenses/ e AUDIO_LICENSES.csv).
## Musica, ambienti, versi animali e alcuni SFX: generati da tools/genera_audio.py.
## I suoni aggiuntivi Kenney (Impact, Interface, UI SFX, RPG Audio) sono in
## assets/audio/kenney/ e arricchiscono varianti e rumori ambientali.

const DIR := "res://assets/audio/"

const UI_FILES := {
	"ui_click": [
		"ui/click_001.ogg", "kenney/ui/click_002.ogg", "kenney/ui/click_003.ogg",
		"kenney/ui/click_004.ogg", "kenney/ui/click_005.ogg",
		"kenney/notifications/click1.ogg", "kenney/notifications/click2.ogg",
		"kenney/notifications/click3.ogg",
	],
	"ui_open": [
		"ui/open_001.ogg", "kenney/ui/open_002.ogg", "kenney/ui/open_003.ogg",
		"kenney/ui/open_004.ogg",
	],
	"ui_close": [
		"ui/close_001.ogg", "kenney/ui/close_002.ogg", "kenney/ui/close_003.ogg",
		"kenney/ui/close_004.ogg",
	],
	"ui_confirm": [
		"ui/confirmation_001.ogg", "ui/confirmation_002.ogg",
		"kenney/ui/confirmation_003.ogg", "kenney/ui/confirmation_004.ogg",
	],
	"ui_confirm2": ["ui/confirmation_002.ogg", "kenney/ui/confirmation_004.ogg"],
	"ui_error": [
		"ui/error_003.ogg", "kenney/ui/error_001.ogg", "kenney/ui/error_002.ogg",
		"kenney/ui/error_004.ogg", "kenney/ui/error_005.ogg", "kenney/ui/error_006.ogg",
		"kenney/ui/error_007.ogg", "kenney/ui/error_008.ogg",
	],
	"ui_back": [
		"ui/back_001.ogg", "kenney/ui/back_002.ogg", "kenney/ui/back_003.ogg",
		"kenney/ui/back_004.ogg",
	],
	"ui_select": [
		"ui/select_001.ogg", "kenney/ui/select_002.ogg", "kenney/ui/select_003.ogg",
		"kenney/ui/select_004.ogg", "kenney/ui/select_005.ogg",
		"kenney/ui/select_006.ogg", "kenney/ui/select_007.ogg",
		"kenney/ui/select_008.ogg",
	],
	"ui_pluck": ["ui/pluck_001.ogg", "kenney/ui/pluck_002.ogg"],
	"ui_bong": ["ui/bong_001.ogg"],
	"ui_toggle": [
		"ui/toggle_001.ogg", "kenney/ui/toggle_002.ogg", "kenney/ui/toggle_003.ogg",
		"kenney/ui/toggle_004.ogg",
	],
	"ui_drop": [
		"ui/drop_001.ogg", "kenney/ui/drop_002.ogg", "kenney/ui/drop_003.ogg",
		"kenney/ui/drop_004.ogg",
	],
	"ui_page": ["ui/bookFlip1.ogg", "kenney/rpg/bookFlip2.ogg", "kenney/rpg/bookFlip3.ogg"],
	"ui_book_open": ["ui/bookOpen.ogg"],
	"ui_book_close": ["ui/bookClose.ogg"],
	"ui_coins": ["ui/handleCoins.ogg", "kenney/rpg/handleCoins2.ogg"],
	"ui_rollover": [
		"kenney/notifications/rollover1.ogg", "kenney/notifications/rollover2.ogg",
		"kenney/notifications/rollover3.ogg", "kenney/notifications/rollover4.ogg",
		"kenney/notifications/rollover5.ogg", "kenney/notifications/rollover6.ogg",
	],
	"ui_scroll": [
		"kenney/ui/scroll_001.ogg", "kenney/ui/scroll_002.ogg",
		"kenney/ui/scroll_003.ogg", "kenney/ui/scroll_004.ogg",
		"kenney/ui/scroll_005.ogg",
	],
	"ui_switch": [
		"kenney/ui/switch_001.ogg", "kenney/ui/switch_002.ogg",
		"kenney/ui/switch_003.ogg", "kenney/ui/switch_004.ogg",
		"kenney/ui/switch_005.ogg", "kenney/ui/switch_006.ogg",
		"kenney/ui/switch_007.ogg",
	],
	"ui_tick": ["kenney/ui/tick_001.ogg", "kenney/ui/tick_002.ogg", "kenney/ui/tick_004.ogg"],
	"ui_question": [
		"kenney/ui/question_001.ogg", "kenney/ui/question_002.ogg",
		"kenney/ui/question_003.ogg", "kenney/ui/question_004.ogg",
	],
	"ui_glass": [
		"kenney/ui/glass_001.ogg", "kenney/ui/glass_002.ogg", "kenney/ui/glass_003.ogg",
	],
	"ui_glitch": ["kenney/ui/glitch_001.ogg", "kenney/ui/glitch_002.ogg"],
	"ui_mouse_click": ["kenney/notifications/mouseclick1.ogg"],
	"ui_mouse_release": ["kenney/notifications/mouserelease1.ogg"],
}

const SFX_FILES := {
	"item_pickup": [
		"sfx/handleSmallLeather.ogg", "kenney/rpg/handleSmallLeather2.ogg",
		"ui/pluck_001.ogg",
	],
	"item_drop": ["sfx/dropLeather.ogg"],
	"item_equip": ["sfx/beltHandle1.ogg", "kenney/rpg/beltHandle2.ogg"],
	"hammer_hit": [
		"sfx/impactMining_000.ogg", "sfx/impactMining_001.ogg", "sfx/impactMining_002.ogg",
		"kenney/impacts/impactMining_003.ogg", "kenney/impacts/impactMining_004.ogg",
		"kenney/impacts/impactMetal_medium_000.ogg", "kenney/impacts/impactMetal_medium_001.ogg",
	],
	"repair_done": [
		"sfx/impactWood_medium_000.ogg", "ui/confirmation_001.ogg",
		"kenney/impacts/impactMetal_light_000.ogg", "kenney/impacts/impactWood_heavy_003.ogg",
	],
	"axe_chop": [
		"sfx/chop.ogg", "sfx/impactWood_medium_000.ogg", "sfx/impactWood_medium_001.ogg",
		"kenney/impacts/impactWood_heavy_003.ogg", "kenney/impacts/impactWood_heavy_004.ogg",
	],
	"harvest": [
		"sfx/cloth1.ogg", "sfx/cloth2.ogg", "sfx/cloth3.ogg", "kenney/rpg/cloth4.ogg",
	],
	"basket_gather": [
		"sfx/cloth1.ogg", "sfx/cloth2.ogg", "kenney/rpg/cloth3.ogg", "kenney/rpg/cloth4.ogg",
	],
	"bow_shot": ["sfx/sfx_bow_shot.ogg"],
	"target_hit": [
		"sfx/impactSoft_heavy_000.ogg", "sfx/impactSoft_heavy_001.ogg",
		"sfx/impactSoft_heavy_002.ogg", "kenney/impacts/impactSoft_medium_000.ogg",
		"kenney/impacts/impactSoft_medium_001.ogg", "kenney/impacts/impactSoft_medium_002.ogg",
	],
	"torch_ignite": ["sfx/sfx_fire_ignite.ogg"],
	"fire_out": ["sfx/sfx_fire_out.ogg"],
	"water_fill": ["sfx/sfx_water_fill.ogg"],
	"water_pour": ["sfx/sfx_water_pour.ogg"],
	"door_creak": [
		"sfx/doorOpen_1.ogg", "kenney/rpg/doorOpen_2.ogg",
		"kenney/rpg/creak1.ogg", "kenney/rpg/creak2.ogg", "kenney/rpg/creak3.ogg",
	],
	"door_close": [
		"sfx/doorClose_1.ogg", "kenney/rpg/doorClose_2.ogg",
		"kenney/rpg/doorClose_3.ogg", "kenney/rpg/doorClose_4.ogg",
	],
	"plate_click": [
		"sfx/impactPlate_medium_000.ogg", "sfx/impactPlate_medium_001.ogg",
		"kenney/impacts/impactPlate_medium_002.ogg", "kenney/impacts/impactPlate_medium_003.ogg",
		"kenney/impacts/impactPlate_medium_004.ogg", "kenney/impacts/impactTin_medium_000.ogg",
		"kenney/impacts/impactTin_medium_001.ogg",
	],
	"plank_place": [
		"sfx/impactPlank_medium_000.ogg", "sfx/impactPlank_medium_001.ogg",
		"kenney/impacts/impactPlank_medium_002.ogg", "kenney/impacts/impactPlank_medium_003.ogg",
		"kenney/impacts/impactPlank_medium_004.ogg",
	],
	"metal_click": ["sfx/metalClick.ogg", "kenney/impacts/impactMetal_light_001.ogg"],
	"metal_latch": ["sfx/metalLatch.ogg"],
	"stone_drop": [
		"sfx/impactGeneric_light_000.ogg", "sfx/impactGeneric_light_001.ogg",
		"kenney/impacts/impactGeneric_light_002.ogg", "kenney/impacts/impactGeneric_light_003.ogg",
		"kenney/impacts/impactGeneric_light_004.ogg", "kenney/impacts/impactSoft_heavy_003.ogg",
		"kenney/impacts/impactSoft_heavy_004.ogg",
	],
	"wood_hit": [
		"sfx/impactWood_light_000.ogg", "sfx/impactWood_light_001.ogg",
		"kenney/impacts/impactWood_light_002.ogg", "kenney/impacts/impactWood_light_003.ogg",
		"kenney/impacts/impactWood_light_004.ogg", "kenney/impacts/impactWood_medium_003.ogg",
		"kenney/impacts/impactWood_medium_004.ogg",
	],
	"npc_talk": ["ui/pluck_001.ogg", "ui/select_001.ogg", "kenney/ui/pluck_002.ogg"],
	"checkpoint": ["ui/confirmation_002.ogg", "ui/bong_001.ogg"],
	"puzzle_solved": ["ui/confirmation_002.ogg", "ui/bong_001.ogg"],
	"quest_accept": ["ui/confirmation_001.ogg", "kenney/ui/confirmation_003.ogg"],
	"quest_progress": ["ui/select_001.ogg", "kenney/ui/select_002.ogg"],
	"quest_complete": ["ui/confirmation_002.ogg", "ui/pluck_001.ogg", "ui/bong_001.ogg"],
	"medal": ["ui/bong_001.ogg"],
	"chapter": ["ui/confirmation_002.ogg", "ui/bong_001.ogg"],
	"book": ["ui/bookFlip1.ogg", "kenney/rpg/bookFlip2.ogg"],
	# Varianti e suoni d'ambiente (Kenney RPG Audio / Impact Sounds / generati)
	"coin_clink": ["kenney/rpg/handleCoins.ogg", "kenney/rpg/handleCoins2.ogg"],
	"pot_clank": [
		"kenney/rpg/metalPot1.ogg", "kenney/rpg/metalPot2.ogg", "kenney/rpg/metalPot3.ogg",
	],
	"leather_handling": [
		"kenney/rpg/beltHandle2.ogg", "kenney/rpg/clothBelt.ogg",
		"kenney/rpg/clothBelt2.ogg", "kenney/rpg/handleSmallLeather2.ogg",
	],
	"book_flip": ["kenney/rpg/bookFlip2.ogg", "kenney/rpg/bookFlip3.ogg"],
	"knife_slice": ["kenney/rpg/knifeSlice.ogg", "kenney/rpg/knifeSlice2.ogg"],
	"creak_wood": ["kenney/rpg/creak1.ogg", "kenney/rpg/creak2.ogg", "kenney/rpg/creak3.ogg"],
	"bell_impact": [
		"kenney/impacts/impactBell_heavy_000.ogg", "kenney/impacts/impactBell_heavy_001.ogg",
		"kenney/impacts/impactBell_heavy_002.ogg", "kenney/impacts/impactBell_heavy_003.ogg",
	],
	"punch_hit": [
		"kenney/impacts/impactPunch_medium_000.ogg", "kenney/impacts/impactPunch_medium_001.ogg",
		"kenney/impacts/impactPunch_medium_002.ogg",
	],
	"glass_hit": [
		"kenney/impacts/impactGlass_light_000.ogg", "kenney/impacts/impactGlass_light_001.ogg",
		"kenney/impacts/impactGlass_light_002.ogg",
	],
	"soft_land": [
		"kenney/impacts/impactSoft_heavy_000.ogg", "kenney/impacts/impactSoft_heavy_001.ogg",
		"kenney/impacts/impactSoft_heavy_002.ogg",
	],
	"tin_clank": [
		"kenney/impacts/impactTin_medium_000.ogg", "kenney/impacts/impactTin_medium_001.ogg",
		"kenney/impacts/impactTin_medium_002.ogg",
	],
	"metal_hit": [
		"kenney/impacts/impactMetal_light_000.ogg", "kenney/impacts/impactMetal_light_002.ogg",
		"kenney/impacts/impactMetal_light_003.ogg",
	],
	"rumore_uccellino": [
		"sfx/sfx_uccellino_0.ogg", "sfx/sfx_uccellino_1.ogg", "sfx/sfx_uccellino_2.ogg",
	],
	"rumore_gabbiano": ["sfx/sfx_gabbiano_0.ogg", "sfx/sfx_gabbiano_1.ogg"],
	"rumore_foglia": ["sfx/sfx_foglia_0.ogg"],
	"rumore_ramo": ["sfx/sfx_ramo_0.ogg"],
	"rumore_goccia": ["sfx/sfx_goccia_0.ogg"],
	"rumore_fuoco": ["sfx/sfx_fuoco_0.ogg"],
	"rumore_tamburo": ["sfx/sfx_tamburo_lontano_0.ogg"],
	"rumore_campana": ["sfx/sfx_campana_lontana_0.ogg"],
	"rumore_vento": ["sfx/sfx_vento_fischio_0.ogg"],
}

const ANIMAL_FILES := {
	"animal_pecora": ["animals/animal_pecora_0.ogg", "animals/animal_pecora_1.ogg"],
	"animal_muflone": ["animals/animal_muflone_0.ogg", "animals/animal_muflone_1.ogg"],
	"animal_cinghiale": ["animals/animal_cinghiale_0.ogg", "animals/animal_cinghiale_1.ogg"],
	"animal_cervo": ["animals/animal_cervo_0.ogg", "animals/animal_cervo_1.ogg"],
}

const FOOTSTEP_FILES := {
	"erba": [
		"footsteps/footstep_grass_000.ogg", "footsteps/footstep_grass_001.ogg",
		"footsteps/footstep_grass_002.ogg", "footsteps/footstep_grass_003.ogg",
		"footsteps/footstep_grass_004.ogg",
	],
	"pietra": [
		"footsteps/footstep_concrete_000.ogg", "footsteps/footstep_concrete_001.ogg",
		"footsteps/footstep_concrete_002.ogg", "footsteps/footstep_concrete_003.ogg",
		"footsteps/footstep_concrete_004.ogg",
	],
	"legno": [
		"footsteps/footstep_wood_000.ogg", "footsteps/footstep_wood_001.ogg",
		"footsteps/footstep_wood_002.ogg", "footsteps/footstep_wood_003.ogg",
		"footsteps/footstep_wood_004.ogg",
	],
	"terra": [
		"footsteps/dirt_00.ogg", "footsteps/dirt_01.ogg", "footsteps/dirt_02.ogg",
		"footsteps/dirt_03.ogg", "footsteps/dirt_04.ogg", "footsteps/dirt_05.ogg",
	],
}

const MUSIC_FILES := {
	"esplorazione": "music/mus_esplorazione.ogg",
	"villaggio": "music/mus_villaggio.ogg",
	"mistero": "music/mus_mistero.ogg",
	"pericolo": "music/mus_pericolo.ogg",
	"notte": "music/mus_notte.ogg",
	"ricompensa": "music/mus_ricompensa.ogg",
	## Stinger breve di scoperta (riusa il brano di ricompensa senza loop).
	"scoperta": "music/mus_ricompensa.ogg",
	## Nuovi brani per area, zona e scena.
	"menu": "music/mus_menu.ogg",
	"gallura": "music/mus_gallura.ogg",
	"gallura_villaggio": "music/mus_gallura_villaggio.ogg",
	"torres": "music/mus_torres.ogg",
	"torres_villaggio": "music/mus_torres_villaggio.ogg",
	"arborea": "music/mus_arborea.ogg",
	"arborea_villaggio": "music/mus_arborea_villaggio.ogg",
	"calari": "music/mus_calari.ogg",
	"calari_villaggio": "music/mus_calari_villaggio.ogg",
	"spiaggia": "music/mus_spiaggia.ogg",
	"pozzo": "music/mus_pozzo.ogg",
	"pioggia": "music/mus_pioggia.ogg",
}

const AMBIENCE_FILES := {
	"prato": "ambience/amb_prato.ogg",
	"torrente": "ambience/amb_torrente.ogg",
	"grotta": "ambience/amb_grotta.ogg",
	"notte": "ambience/amb_notte.ogg",
	"mare": "ambience/amb_mare.ogg",
	"vento": "ambience/amb_vento.ogg",
	"bosco": "ambience/amb_bosco.ogg",
	"villaggio": "ambience/amb_villaggio.ogg",
	"pozzo": "ambience/amb_pozzo.ogg",
	"pioggia": "ambience/amb_pioggia.ogg",
}

## Rumori ambientali one-shot (3D attorno al giocatore) per zona.
const RUMORI_ZONA := {
	"villaggio": [
		"creak_wood", "pot_clank", "plank_place", "wood_hit", "coin_clink",
		"rumore_fuoco", "rumore_tamburo", "rumore_campana",
	],
	"foresta": ["rumore_uccellino", "rumore_foglia", "rumore_ramo", "wood_hit"],
	"bosco": ["rumore_uccellino", "rumore_foglia", "rumore_ramo"],
	"montagna": ["rumore_vento", "rumore_ramo", "rumore_tamburo", "rumore_uccellino"],
	"spiaggia": ["rumore_gabbiano", "rumore_foglia"],
	"nuraghe": ["rumore_vento", "rumore_tamburo", "rumore_campana", "rumore_ramo"],
	"mistero": ["rumore_vento", "rumore_campana", "rumore_tamburo"],
	"pozzo": ["rumore_goccia", "rumore_vento", "rumore_campana"],
	"torrente": ["rumore_goccia", "rumore_uccellino", "rumore_foglia"],
	"esplorazione": ["rumore_uccellino", "rumore_foglia", "rumore_vento"],
	"playground": ["rumore_uccellino", "rumore_foglia", "rumore_ramo"],
	"silenzio": [],
}


static func _with_dir(paths: Array) -> Array:
	var out: Array = []
	for p in paths:
		out.append(DIR + str(p))
	return out


static func paths(id: String) -> Array:
	if UI_FILES.has(id):
		return _with_dir(UI_FILES[id])
	if SFX_FILES.has(id):
		return _with_dir(SFX_FILES[id])
	if ANIMAL_FILES.has(id):
		return _with_dir(ANIMAL_FILES[id])
	return []


static func all_ids() -> Array:
	var out: Array = []
	for k in UI_FILES.keys():
		out.append(k)
	for k in SFX_FILES.keys():
		if not (k in out):
			out.append(k)
	for k in ANIMAL_FILES.keys():
		if not (k in out):
			out.append(k)
	return out


static func footstep_paths(surface: String) -> Array:
	if FOOTSTEP_FILES.has(surface):
		return _with_dir(FOOTSTEP_FILES[surface])
	return _with_dir(FOOTSTEP_FILES["erba"])


static func music_path(state: String) -> String:
	if MUSIC_FILES.has(state):
		return DIR + str(MUSIC_FILES[state])
	return ""


static func ambience_path(id: String) -> String:
	if AMBIENCE_FILES.has(id):
		return DIR + str(AMBIENCE_FILES[id])
	return ""


static func rumori_zona(zona: String) -> Array:
	if RUMORI_ZONA.has(zona):
		return RUMORI_ZONA[zona] as Array
	return RUMORI_ZONA["esplorazione"] as Array


static func rumori_tutti_ids() -> Array:
	var out: Array = []
	for z in RUMORI_ZONA.keys():
		for id_v in (RUMORI_ZONA[z] as Array):
			var id_s := str(id_v)
			if not (id_s in out):
				out.append(id_s)
	return out
