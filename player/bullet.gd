class_name Bullet
extends RigidBody2D


const _BaseEnemy = preload("res://enemy/base_enemy.gd")


@onready var animation_player := $AnimationPlayer as AnimationPlayer


func destroy() -> void:
	animation_player.play(&"destroy")


func _on_body_entered(body: Node) -> void:
	if body is _BaseEnemy:
		(body as _BaseEnemy).take_damage(1)
