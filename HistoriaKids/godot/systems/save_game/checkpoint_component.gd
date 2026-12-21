class_name CheckpointComponent
extends Area3D

## Zona di checkpoint: aggiorna il punto di rinascita del giocatore.
## Nessuna penalizzazione: dopo una caduta si torna all'ultimo checkpoint.

signal checkpoint_reached(checkpoint_id: String)

@export var checkpoint_id: String = "checkpoint"
@export var respawn_offset: Vector3 = Vector3(0.0, 0.12, 0.0)
@export var respawn_yaw: float = 0.0
@export var one_shot: bool = true

var _raggiunto: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	body_entered.connect(_on_body_entered)
	_assicura_forma()


func _assicura_forma() -> void:
	if get_node_or_null("Shape") != null:
		return
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var box := BoxShape3D.new()
	box.size = Vector3(3.0, 2.0, 1.2)
	cs.shape = box
	cs.position = Vector3(0.0, 1.0, 0.0)
	add_child(cs)


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	if _raggiunto and one_shot:
		return
	_raggiunto = true
	var punto := global_position + Vector3(0.0, 0.0, 0.0) + respawn_offset
	if body.has_method("imposta_checkpoint"):
		body.call("imposta_checkpoint", punto, respawn_yaw)
	if body.has_method("segna_checkpoint_id"):
		body.call("segna_checkpoint_id", checkpoint_id)
	AudioManager.play_checkpoint()
	if Ui != null:
		Ui.show_toast("Checkpoint raggiunto")
	Quests.notify_event("checkpoint", checkpoint_id)
	checkpoint_reached.emit(checkpoint_id)
