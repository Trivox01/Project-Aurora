class_name FlyingEnemy
extends "res://enemy/base_enemy.gd"


enum State {
	PATROL,
	CHASE,
	DEAD,
}

const FLY_SPEED := 40.0
const CHASE_SPEED := 55.0
const CHASE_RANGE := 120.0
const PATROL_RANGE := 40.0

var _state := State.PATROL
var _move_direction := -1.0
var _patrol_origin_x: float
var _player: Node2D


func _ready() -> void:
	max_health = 1
	invulnerability_duration = 0.0
	super()
	_patrol_origin_x = global_position.x
	_player = _find_player()


func _find_player() -> Node2D:
	var tree := get_tree()
	if not tree:
		return null
	for child in tree.root.get_children():
		var result = _find_player_recursive(child)
		if result:
			return result
	return null


func _find_player_recursive(node: Node) -> Node2D:
	if node is Player:
		return node as Node2D
	for child in node.get_children():
		var result = _find_player_recursive(child)
		if result:
			return result
	return null


func _draw() -> void:
	var points := PackedVector2Array([Vector2(0, -18), Vector2(18, 0), Vector2(0, 18), Vector2(-18, 0)])
	draw_colored_polygon(points, Color(0.2, 0.8, 0.2))


func _physics_process(_delta: float) -> void:
	if _state == State.DEAD:
		return

	var player_detected := false
	var player_x: float

	if is_instance_valid(_player):
		var dist_sq := global_position.distance_squared_to(_player.global_position)
		if dist_sq < CHASE_RANGE * CHASE_RANGE:
			player_detected = true
			player_x = _player.global_position.x

	if player_detected:
		_state = State.CHASE
		_move_direction = 1.0 if global_position.x < player_x else -1.0
		velocity.x = _move_direction * CHASE_SPEED
	else:
		if _state == State.CHASE:
			_state = State.PATROL

		if _move_direction > 0 and global_position.x >= _patrol_origin_x + PATROL_RANGE:
			_move_direction = -1.0
		elif _move_direction < 0 and global_position.x <= _patrol_origin_x - PATROL_RANGE:
			_move_direction = 1.0
		velocity.x = _move_direction * FLY_SPEED

	velocity.y = 0.0

	move_and_slide()

	if velocity.x > 0.0:
		scale.x = 1.0
	elif velocity.x < 0.0:
		scale.x = -1.0


func _on_death() -> void:
	_state = State.DEAD
	velocity = Vector2.ZERO
	queue_free()
