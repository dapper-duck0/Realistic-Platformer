extends Button

func _pressed() -> void:
	SceneManager.save_game()
	get_tree().quit()
	
