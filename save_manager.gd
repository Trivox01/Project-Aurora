class_name SaveManager
extends RefCounted

const SAVE_PATH := "user://save.dat"


static func save_game(data: Dictionary) -> bool:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		printerr("SaveManager: Failed to open file for writing.")
		return false
	file.store_string(JSON.stringify(data, "\t"))
	return true


static func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		printerr("SaveManager: Failed to open file for reading.")
		return {}
	var json := JSON.new()
	var error := json.parse(file.get_as_text())
	if error != OK:
		printerr("SaveManager: JSON parse error: ", json.get_error_message())
		return {}
	if typeof(json.data) != TYPE_DICTIONARY:
		printerr("SaveManager: Invalid save data format.")
		return {}
	return json.data as Dictionary


static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


static func delete_save() -> void:
	if not has_save():
		return
	var dir := DirAccess.open("user://")
	if dir:
		dir.remove("save.dat")
