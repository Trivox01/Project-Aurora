class_name HealthComponent
extends Node

signal health_changed(current_value: int)
signal damage_taken(amount: int)
signal healed(amount: int)
signal died()

@export var max_health: int = 3
@export var invulnerability_duration: float = 0.5

var current_health: int
var is_dead: bool = false
var is_invulnerable: bool = false
var _invulnerability_timer: Timer


func _ready() -> void:
	current_health = max_health
	if invulnerability_duration > 0.0:
		_invulnerability_timer = Timer.new()
		_invulnerability_timer.one_shot = true
		_invulnerability_timer.timeout.connect(_on_invulnerability_timer_timeout)
		add_child(_invulnerability_timer)


func take_damage(amount: int = 1) -> void:
	if is_dead or is_invulnerable:
		return
	current_health = maxi(0, current_health - amount)
	health_changed.emit(current_health)
	damage_taken.emit(amount)
	if current_health <= 0:
		is_dead = true
		died.emit()
	elif invulnerability_duration > 0.0:
		_start_invulnerability()


func heal(amount: int = 1) -> void:
	if is_dead:
		return
	var previous := current_health
	current_health = mini(max_health, current_health + amount)
	if current_health != previous:
		health_changed.emit(current_health)
		healed.emit(amount)


func is_alive() -> bool:
	return not is_dead


func reset() -> void:
	current_health = max_health
	is_dead = false
	is_invulnerable = false
	health_changed.emit(current_health)


func _start_invulnerability() -> void:
	is_invulnerable = true
	_invulnerability_timer.start(invulnerability_duration)


func _on_invulnerability_timer_timeout() -> void:
	is_invulnerable = false
