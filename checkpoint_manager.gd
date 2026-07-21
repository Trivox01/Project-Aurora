extends Node


signal checkpoint_activated(position: Vector2)

var _checkpoint_position: Vector2 = Vector2.ZERO
var _has_checkpoint: bool = false


func activate(position: Vector2) -> void:
	_checkpoint_position = position
	_has_checkpoint = true
	checkpoint_activated.emit(position)


func get_respawn_position() -> Vector2:
	return _checkpoint_position


func has_checkpoint() -> bool:
	return _has_checkpoint


func clear() -> void:
	_checkpoint_position = Vector2.ZERO
	_has_checkpoint = false
