class_name EnemyBullet
extends Area2D


const SPEED := 150.0
const LIFETIME := 3.5

var _direction := Vector2.RIGHT


func _ready() -> void:
	var timer := Timer.new()
	timer.one_shot = true
	timer.wait_time = LIFETIME
	timer.timeout.connect(_on_lifetime_expired)
	add_child(timer)
	timer.start()


func set_direction(dir: Vector2) -> void:
	_direction = dir.normalized()


func _physics_process(delta: float) -> void:
	position += _direction * SPEED * delta


func _draw() -> void:
	draw_circle(Vector2.ZERO, 5.0, Color(1.0, 0.2, 0.2))


func _on_body_entered(body: Node) -> void:
	if body is Player:
		body.take_damage(1)
	if not is_queued_for_deletion():
		queue_free()


func _on_lifetime_expired() -> void:
	queue_free()
