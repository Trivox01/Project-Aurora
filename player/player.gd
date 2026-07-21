class_name Player
extends CharacterBody2D

const _BaseEnemy = preload("res://enemy/base_enemy.gd")

@warning_ignore("unused_signal")
signal coin_collected()

const WALK_SPEED = 300.0
const ACCELERATION_SPEED = WALK_SPEED * 6.0
const JUMP_VELOCITY = -725.0
## Maximum speed at which the player can fall.
const TERMINAL_VELOCITY = 700
const KNOCKBACK_FORCE := 400.0

## The player listens for input actions appended with this suffix.[br]
## Used to separate controls for multiple players in splitscreen.
@export var action_suffix: String = ""

var gravity: int = ProjectSettings.get(&"physics/2d/default_gravity")
var health: Node
var _is_dead: bool = false
var _double_jump_charged: bool = false

@onready var platform_detector := $PlatformDetector as RayCast2D
@onready var animation_player := $AnimationPlayer as AnimationPlayer
@onready var shoot_timer := $ShootAnimation as Timer
@onready var sprite := $Sprite2D as Sprite2D
@onready var jump_sound := $Jump as AudioStreamPlayer2D
@onready var gun: Gun = sprite.get_node(^"Gun")
@onready var camera := $Camera as Camera2D


func _ready() -> void:
	_setup_health_component()
	_setup_damage_detector()


func _setup_health_component() -> void:
	var health_script := preload("res://health_component.gd")
	health = health_script.new()
	health.max_health = 5
	health.invulnerability_duration = 1.0
	add_child(health)
	health.died.connect(_on_player_died)


func _setup_damage_detector() -> void:
	var hurt_box := Area2D.new()
	hurt_box.name = "HurtBox"
	hurt_box.position = Vector2(0, -14)
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(42, 54)
	hurt_box.add_child(shape)
	hurt_box.collision_layer = 0
	hurt_box.set_collision_mask_value(2, true)
	add_child(hurt_box)
	hurt_box.body_entered.connect(_on_hurt_box_body_entered)


func take_damage(amount: int = 1) -> void:
	health.take_damage(amount)


func _on_hurt_box_body_entered(body: Node) -> void:
	if body is _BaseEnemy:
		var enemy := body as _BaseEnemy
		var knockback_dir = (global_position - enemy.global_position).normalized()
		velocity = knockback_dir * KNOCKBACK_FORCE
		take_damage(1)


func _on_player_died() -> void:
	_is_dead = true
	velocity = Vector2.ZERO
	if animation_player.has_animation("death"):
		animation_player.play("death")
	await get_tree().create_timer(1.0).timeout

	if CheckpointManager.has_checkpoint():
		global_position = CheckpointManager.get_respawn_position()
		health.reset()
		_is_dead = false
	else:
		get_tree().reload_current_scene()


func _physics_process(delta: float) -> void:
	if _is_dead:
		return
	if is_on_floor():
		_double_jump_charged = true
	if Input.is_action_just_pressed("jump" + action_suffix):
		try_jump()
	elif Input.is_action_just_released("jump" + action_suffix) and velocity.y < 0.0:
		# The player let go of jump early, reduce vertical momentum.
		velocity.y *= 0.6
	# Fall.
	velocity.y = minf(TERMINAL_VELOCITY, velocity.y + gravity * delta)

	var direction := Input.get_axis("move_left" + action_suffix, "move_right" + action_suffix) * WALK_SPEED
	velocity.x = move_toward(velocity.x, direction, ACCELERATION_SPEED * delta)

	if not is_zero_approx(velocity.x):
		if velocity.x > 0.0:
			sprite.scale.x = 1.0
		else:
			sprite.scale.x = -1.0

	floor_stop_on_slope = not platform_detector.is_colliding()
	move_and_slide()

	var is_shooting: bool = false
	if Input.is_action_just_pressed("shoot" + action_suffix):
		is_shooting = gun.shoot(sprite.scale.x)

	var animation := get_new_animation(is_shooting)
	if animation != animation_player.current_animation and shoot_timer.is_stopped():
		if is_shooting:
			shoot_timer.start()
		animation_player.play(animation)


func get_new_animation(is_shooting: bool = false) -> String:
	var animation_new: String
	if is_on_floor():
		if absf(velocity.x) > 0.1:
			animation_new = "run"
		else:
			animation_new = "idle"
	else:
		if velocity.y > 0.0:
			animation_new = "falling"
		else:
			animation_new = "jumping"
	if is_shooting:
		animation_new += "_weapon"
	return animation_new


func try_jump() -> void:
	if is_on_floor():
		jump_sound.pitch_scale = 1.0
	elif _double_jump_charged:
		_double_jump_charged = false
		velocity.x *= 2.5
		jump_sound.pitch_scale = 1.5
	else:
		return
	velocity.y = JUMP_VELOCITY
	jump_sound.play()
