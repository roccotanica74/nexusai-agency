class_name AudioBank
extends RefCounted

## Registro centrale dei suoni. I file sono OGG Vorbis in assets/audio/.
## UI/SFX/passi: Kenney CC0 (vedi AUDIO_LICENSES.csv).
## Musica, ambienti, versi animali e alcuni SFX: generati da tools/genera_audio.py.

const DIR := "res://assets/audio/"

const UI_FILES := {
	"ui_click": ["ui/click_001.ogg"],
	"ui_open": ["ui/open_001.ogg"],
	"ui_close": ["ui/close_001.ogg"],
	"ui_confirm": ["ui/confirmation_001.ogg"],
	"ui_confirm2": ["ui/confirmation_002.ogg"],
	"ui_error": ["ui/error_003.ogg"],
	"ui_back": ["ui/back_001.ogg"],
	"ui_select": ["ui/select_001.ogg"],
	"ui_pluck": ["ui/pluck_001.ogg"],
	"ui_bong": ["ui/bong_001.ogg"],
	"ui_toggle": ["ui/toggle_001.ogg"],
	"ui_drop": ["ui/drop_001.ogg"],
	"ui_page": ["ui/bookFlip1.ogg"],
	"ui_book_open": ["ui/bookOpen.ogg"],
	"ui_book_close": ["ui/bookClose.ogg"],
	"ui_coins": ["ui/handleCoins.ogg"],
}

const SFX_FILES := {
	"item_pickup": ["sfx/handleSmallLeather.ogg", "ui/pluck_001.ogg"],
	"item_drop": ["sfx/dropLeather.ogg"],
	"item_equip": ["sfx/beltHandle1.ogg"],
	"hammer_hit": ["sfx/impactMining_000.ogg", "sfx/impactMining_001.ogg", "sfx/impactMining_002.ogg"],
	"repair_done": ["sfx/impactWood_medium_000.ogg", "ui/confirmation_001.ogg"],
	"axe_chop": ["sfx/chop.ogg", "sfx/impactWood_medium_000.ogg", "sfx/impactWood_medium_001.ogg"],
	"harvest": ["sfx/cloth1.ogg", "sfx/cloth2.ogg", "sfx/cloth3.ogg"],
	"basket_gather": ["sfx/cloth1.ogg", "sfx/cloth2.ogg"],
	"bow_shot": ["sfx/sfx_bow_shot.ogg"],
	"target_hit": ["sfx/impactSoft_heavy_000.ogg", "sfx/impactSoft_heavy_001.ogg", "sfx/impactSoft_heavy_002.ogg"],
	"torch_ignite": ["sfx/sfx_fire_ignite.ogg"],
	"fire_out": ["sfx/sfx_fire_out.ogg"],
	"water_fill": ["sfx/sfx_water_fill.ogg"],
	"water_pour": ["sfx/sfx_water_pour.ogg"],
	"door_creak": ["sfx/doorOpen_1.ogg"],
	"door_close": ["sfx/doorClose_1.ogg"],
	"plate_click": ["sfx/impactPlate_medium_000.ogg", "sfx/impactPlate_medium_001.ogg"],
	"plank_place": ["sfx/impactPlank_medium_000.ogg", "sfx/impactPlank_medium_001.ogg"],
	"metal_click": ["sfx/metalClick.ogg"],
	"metal_latch": ["sfx/metalLatch.ogg"],
	"stone_drop": ["sfx/impactGeneric_light_000.ogg", "sfx/impactGeneric_light_001.ogg"],
	"wood_hit": ["sfx/impactWood_light_000.ogg", "sfx/impactWood_light_001.ogg"],
	"npc_talk": ["ui/pluck_001.ogg", "ui/select_001.ogg"],
	"checkpoint": ["ui/confirmation_002.ogg", "ui/bong_001.ogg"],
	"puzzle_solved": ["ui/confirmation_002.ogg", "ui/bong_001.ogg"],
	"quest_accept": ["ui/confirmation_001.ogg"],
	"quest_progress": ["ui/select_001.ogg"],
	"quest_complete": ["ui/confirmation_002.ogg", "ui/pluck_001.ogg"],
	"medal": ["ui/bong_001.ogg"],
	"chapter": ["ui/confirmation_002.ogg", "ui/bong_001.ogg"],
	"book": ["ui/bookFlip1.ogg"],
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
}

const AMBIENCE_FILES := {
	"prato": "ambience/amb_prato.ogg",
	"torrente": "ambience/amb_torrente.ogg",
	"grotta": "ambience/amb_grotta.ogg",
	"notte": "ambience/amb_notte.ogg",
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
