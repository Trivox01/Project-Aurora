class_name Checkpoint
extends Area2D


signal activated()

const COLOR_INACTIVE := Color(0.0, 0.8, 0.0, 0.6)
const COLOR_ACTIVE := Color(1.0, 0.8, 0.0, 0.9)

@onready var _visual: ColorRect = $Visual
@onready var _shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	_visual.color = COLOR_INACTIVE
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if body is Player:
		if not CheckpointManager.has_checkpoint() or \
				CheckpointManager.get_respawn_position() != global_position:
			_activate()


func _activate() -> void:
	CheckpointManager.activate(global_position)
	_visual.color = COLOR_ACTIVE
	activated.emit()
