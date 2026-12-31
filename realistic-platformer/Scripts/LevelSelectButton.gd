extends MenuButton

@export var playButton: Button
var current: int

func _ready():
	var popup = get_popup()
	popup.add_item("Level One", 0)
	popup.add_item("Level Two", 1)
	popup.add_item("Level Three", 2)
	popup.id_pressed.connect(_on_item_pressed)
	popup.about_to_popup.connect(levelCheck)
	levelCheck()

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
	var levels = get_popup()
	for i in levels.item_count:
		var level = levels.get_item_id(i) + 1
		levels.set_item_disabled(i, not SceneManager.unlockedLevels[level])
