class_name PlankBridgeSlot
extends Area3D

## Punto in cui posare la Tavola di legno per creare un ponte (Fase 4).
## Si attiva quando il giocatore con la Tavola equipaggiata preme R vicino.

signal bridge_placed

@export var plank_scene: PackedScene
@export var bridge_size: Vector3 = Vector3(0.48, 0.09, 2.72)
@export var bridge_y_offset: float = 0.045
@export var reward_xp: int = 100

var placed: bool = false
var _ponte: StaticBody3D = null


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	monitoring = true
	add_to_group("plank_slots")
	set_meta("superficie_audio", "legno")


func is_placed() -> bool:
	return placed


func posiziona(player: Node = null) -> bool:
	if placed:
		if Ui != null:
			Ui.show_toast("La tavola e' gia' posizionata qui")
		return false
	if player != null and player.has_method("equip_tool") and str(player.get("equipped_tool")) != "tavola":
		if Ui != null:
			Ui.show_toast("Equipaggia la Tavola per creare il ponte")
		return false
	placed = true
	_ponte = StaticBody3D.new()
	_ponte.name = "PonteTavola"
	_ponte.collision_layer = 1
	_ponte.collision_mask = 0
	add_child(_ponte)
	# collisione scatolare del ponte
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var bs := BoxShape3D.new()
	bs.size = bridge_size
	cs.shape = bs
	cs.position = Vector3(0.0, bridge_y_offset, 0.0)
	_ponte.add_child(cs)
	# modello della tavola ruotato lungo l'asse del torrente (locale X -> Z).
	# OBJ001_wooden_plank.glb (da Desktop\oggetti2): X 1.80 (lunghezza), Y 0.089 (spessore), Z 0.391 (larghezza).
	if plank_scene != null:
		var modello := plank_scene.instantiate() as Node3D
		if modello != null:
			modello.name = "ModelloTavola"
			modello.rotation_degrees.y = 90.0
			modello.scale = Vector3(
				bridge_size.z / 1.8,
				bridge_size.y / 0.089,
				bridge_size.x / 0.391)
			modello.position = Vector3(0.0, bridge_y_offset - bridge_size.y * 0.5, 0.0)
			_ponte.add_child(modello)
	_ponte.set_meta("superficie_audio", "legno")
	AudioManager.play_sfx_3d("plank_place", global_position, "SFX", 3, 0.04, 0.0)
	GameState.award_once("tavola.ponte", reward_xp)
	Quests.notify_event("bridge", "tavola")
	if Ui != null:
		Ui.show_toast("Tavola posizionata: nuovo ponte! (+%d XP)" % reward_xp)
	bridge_placed.emit()
	return true


func rimuovi_ponte() -> void:
	if _ponte != null and is_instance_valid(_ponte):
		_ponte.queue_free()
	_ponte = null
	placed = false
