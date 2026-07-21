extends Node


signal coins_changed(new_amount: int)
signal score_changed(new_amount: int)
signal level_changed(new_level: int)
signal player_died()
signal enemy_killed()

var coins: int = 0
var score: int = 0
var current_level: int = 1
var death_count: int = 0
var enemies_killed: int = 0


func add_coins(amount: int) -> void:
	if amount <= 0:
		return
	coins += amount
	coins_changed.emit(coins)


func remove_coins(amount: int) -> bool:
	if amount <= 0 or coins < amount:
		return false
	coins -= amount
	coins_changed.emit(coins)
	return true


func add_score(amount: int) -> void:
	if amount <= 0:
		return
	score += amount
	score_changed.emit(score)


func register_enemy_killed() -> void:
	enemies_killed += 1
	enemy_killed.emit()


func register_player_death() -> void:
	death_count += 1
	player_died.emit()


func change_level(level_path: String) -> void:
	current_level += 1
	level_changed.emit(current_level)
	get_tree().change_scene_to_file(level_path)


func change_level_by_number(level_number: int) -> void:
	current_level = level_number
	level_changed.emit(current_level)


func reset_level_data() -> void:
	coins = 0
	score = 0
	enemies_killed = 0
	coins_changed.emit(coins)
	score_changed.emit(score)


func reset_all_data() -> void:
	reset_level_data()
	current_level = 1
	death_count = 0
	level_changed.emit(current_level)
