class_name ShooterEnemy
extends "res://enemy/base_enemy.gd"


const FIRE_RATE := 1.5
const VISION_RANGE := 200.0

var _player: Node2D
var _bullet_scene: PackedScene
var _fire_timer: Timer
var _can_fire := true


func _ready() -> void:
	max_health = 1
	invulnerability_duration = 0.0
	super()
	_player = _find_player()
	_bullet_scene = preload("res://enemy/enemy_bullet.tscn")
	_fire_timer = Timer.new()
	_fire_timer.one_shot = true
	_fire_timer.wait_time = FIRE_RATE
	_fire_timer.timeout.connect(_on_fire_cooldown_end)
	add_child(_fire_timer)


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_player):
		return

	var dist_sq := global_position.distance_squared_to(_player.global_position)
	if dist_sq < VISION_RANGE * VISION_RANGE:
		if _can_fire:
			_fire()
	else:
		_can_fire = true
		if not _fire_timer.is_stopped():
			_fire_timer.stop()


func _fire() -> void:
	_can_fire = false
	var dir := (_player.global_position - global_position).normalized()
	var bullet := _bullet_scene.instantiate()
	bullet.global_position = global_position
	bullet.set_direction(dir)
	get_parent().add_child(bullet)
	_fire_timer.start()


func _on_fire_cooldown_end() -> void:
	_can_fire = true


func _draw() -> void:
	var points := PackedVector2Array([Vector2(-12, -18), Vector2(12, -18), Vector2(18, 0), Vector2(12, 18), Vector2(-12, 18), Vector2(-18, 0)])
	draw_colored_polygon(points, Color(0.8, 0.2, 0.2))


func _on_death() -> void:
	set_physics_process(false)
	queue_free()
