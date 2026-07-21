class_name LootDrop
extends Node

const COIN_1_CHANCE := 70
const COIN_2_CHANCE := 20
const HEALTH_CHANCE := 8

const COIN_SCENE = preload("res://level/coin.tscn")
const HEALTH_SCENE = preload("res://items/health_pickup.tscn")
const RARE_SCENE = preload("res://items/rare_item.tscn")


static func spawn(position: Vector2, parent: Node) -> void:
	var roll := randi() % 100

	if roll < COIN_1_CHANCE:
		_spawn_coin(position, parent, 1)
	elif roll < COIN_1_CHANCE + COIN_2_CHANCE:
		_spawn_coin(position, parent, 2)
	elif roll < COIN_1_CHANCE + COIN_2_CHANCE + HEALTH_CHANCE:
		_spawn_health(position, parent)
	else:
		_spawn_rare(position, parent)


static func _spawn_coin(position: Vector2, parent: Node, amount: int) -> void:
	var coin = COIN_SCENE.instantiate()
	coin.value = amount
	coin.global_position = position
	parent.add_child(coin)


static func _spawn_health(position: Vector2, parent: Node) -> void:
	var item = HEALTH_SCENE.instantiate()
	item.global_position = position
	parent.add_child(item)


static func _spawn_rare(position: Vector2, parent: Node) -> void:
	var item = RARE_SCENE.instantiate()
	item.global_position = position
	parent.add_child(item)
