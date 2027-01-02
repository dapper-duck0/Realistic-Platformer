extends Node

const SAVE_PATH := "user://savegame.save"
var currentScene = 0
var unlockedLevels = [true, true, false, false, false, false, false, false, false]
var listOfScenes = [
	"res://Scenes/TitleScreen.tscn",
	 "res://Scenes/LevelOne.tscn", 
	"res://Scenes/LevelTwo.tscn",
	"res://Scenes/LevelThree.tscn"
]

func _ready() -> void:
	load_game()
	
func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_var(unlockedLevels)

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var data = file.get_var()
		if data is Array:
			for i in min(data.size(), unlockedLevels.size()):
				unlockedLevels[i] = data[i]

func loadNextScene():
	currentScene = (currentScene + 1) % listOfScenes.size()  # wraps to the title screen
	unlockedLevels[currentScene] = true
	save_game()
	get_tree().change_scene_to_file.call_deferred(listOfScenes[currentScene])
	
func loadSelectLevel(Level: int):
	currentScene = Level
	get_tree().change_scene_to_file.call_deferred(listOfScenes[Level])

func loadCredits():
	currentScene = 0
	get_tree().change_scene_to_file.call_deferred("res://Scenes/Credits.tscn")

func reloadCurrentScene():
	get_tree().change_scene_to_file.call_deferred(listOfScenes[currentScene])
