extends MenuButton

@export var playButton: Button
var current: int

func _ready():
	var popup = get_popup()
	popup.add_item("Level One", 0)
	popup.add_item("Level Two", 1)
	popup.add_item("Level Three", 2)
	popup.add_item("Level Four", 3)
	popup.add_item("Level Five", 4)
	popup.add_item("Level Six", 5)
	popup.add_item("Level Seven", 6)
	popup.add_item("Level Eight", 7)
	popup.id_pressed.connect(_on_item_pressed)
	popup.about_to_popup.connect(levelCheck)
	popup.about_to_popup.connect(limitHight, CONNECT_DEFERRED)
	levelCheck()

func limitHight():
	var popup = get_popup()
	popup.min_size = Vector2i.ZERO
	popup.max_size = Vector2i(1000, 400)
	popup.size.y = 150
	print("min: ", popup.min_size, " max: ", popup.max_size, " size: ", popup.size)

func _on_item_pressed(id: int):
	playButton.selected = id + 1
	current = id + 1

func levelCheck():
	var levels = get_popup()
	for i in levels.item_count:
		var level = levels.get_item_id(i) + 1
		levels.set_item_disabled(i, not SceneManager.unlockedLevels[level])
