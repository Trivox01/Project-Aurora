extends SceneTree


func _init() -> void:
	var _sm = preload("res://save_manager.gd")
	print("=== SaveManager Test ===")
	
	var test_data := {
		"coins": 50,
		"score": 1200,
		"death_count": 3,
		"current_level": 2
	}
	
	print("Test data: ", test_data)
	
	var save_ok := _sm.save_game(test_data)
	print("Save successful: ", save_ok)
	assert(save_ok, "Save should succeed")
	
	var has := _sm.has_save()
	print("Has save file: ", has)
	assert(has, "Save file should exist")
	
	var loaded := _sm.load_game()
	print("Loaded data: ", loaded)
	assert(loaded.size() > 0, "Loaded data should not be empty")
	assert(loaded.get("coins") == 50, "Coins should match")
	assert(loaded.get("score") == 1200, "Score should match")
	assert(loaded.get("death_count") == 3, "Death count should match")
	assert(loaded.get("current_level") == 2, "Level should match")
	
	_sm.delete_save()
	print("Save deleted")
	
	has = _sm.has_save()
	print("Has save after deletion: ", has)
	assert(not has, "Save should not exist after deletion")
	
	print("=== All tests passed! ===")
	quit()
