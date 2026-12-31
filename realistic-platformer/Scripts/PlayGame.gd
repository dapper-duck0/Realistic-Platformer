extends Button

var selected = 1

func _pressed():
	SceneManager.loadSelectLevel(selected)
	
