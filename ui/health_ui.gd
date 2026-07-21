class_name HealthUI
extends CanvasLayer

@onready var _progress_bar := $MarginContainer/ProgressBar as ProgressBar
@onready var _label := $MarginContainer/Label as Label

var _health_ref


func setup(health_node: Node) -> void:
	_health_ref = health_node
	if _health_ref == null:
		return
	_health_ref.health_changed.connect(_on_health_changed)
	_update_display()


func _on_health_changed(_value: int = 0) -> void:
	_update_display()


func _update_display() -> void:
	if _health_ref == null:
		return
	var current_value: int = _health_ref.current_health
	var max_value: int = _health_ref.max_health
	if _progress_bar:
		_progress_bar.max_value = max_value
		_progress_bar.value = current_value
	if _label:
		_label.text = "%d / %d" % [current_value, max_value]
