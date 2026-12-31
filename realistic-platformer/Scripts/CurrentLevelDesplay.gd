extends Node

@export var levelSelection: MenuButton
@onready var children = [get_node("1"), get_node("2"), get_node("3")]

func _ready() -> void:
	levelSelection.get_popup().index_pressed.connect(show_level)
	show_level(0)  # show the first one at the start

func show_level(index: int) -> void:
	for i in children.size():
		children[i].visible = (i == index)
