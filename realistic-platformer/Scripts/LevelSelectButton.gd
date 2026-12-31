extends MenuButton

@export var playButton: Button
var current: int

func _ready():
	var popup = get_popup()
	popup.add_item("Level One", 0)
	popup.add_item("Level Two", 1)
	popup.add_item("Level Three", 2)
	popup.id_pressed.connect(_on_item_pressed)

func _on_item_pressed(id: int):
	match id:
		0:
			playButton.selected = 1
			current = 1
		1:
			playButton.selected = 2
			current = 2
		2:
			playButton.selected = 3
			current = 3

func levelCheck():
	SceneManager.unlockedLevels[0]
