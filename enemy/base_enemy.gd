class_name BaseEnemy
extends CharacterBody2D


signal died()


@export var max_health: int = 1
@export var invulnerability_duration: float = 0.0
@export var enable_loot: bool = true

var health: Node

const _LootDrop = preload("res://loot_drop.gd")


func _ready() -> void:
	_setup_health()


func _setup_health() -> void:
	var health_script := preload("res://health_component.gd")
	health = health_script.new()
	health.max_health = max_health
	health.invulnerability_duration = invulnerability_duration
	add_child(health)
	health.died.connect(_on_base_health_depleted)


func take_damage(amount: int = 1) -> void:
	health.take_damage(amount)


func _on_base_health_depleted() -> void:
	if enable_loot:
		_do_loot_drop()
	died.emit()
	_on_death()


func _do_loot_drop() -> void:
	_LootDrop.spawn(global_position, get_parent())


func _on_death() -> void:
	queue_free()
