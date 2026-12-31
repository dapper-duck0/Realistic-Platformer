extends Node

var currentScene = 0
var unlockedLevels = [true, true, false, false]
var listOfScenes = ["res://Scenes/TitleScreen.tscn", "res://Scenes/LevelOne.tscn", "res://Scenes/LevelTwo.tscn","res://Scenes/LevelThree.tscn"]

func loadNextScene():
	currentScene = (currentScene + 1) % listOfScenes.size()  # wraps to the title screen
	unlockedLevels[currentScene] = true
	get_tree().change_scene_to_file.call_deferred(listOfScenes[currentScene])
	
func loadSelectLevel(Level: int):
	currentScene = Level
	get_tree().change_scene_to_file.call_deferred(listOfScenes[Level])

func reloadCurrentScene():
	get_tree().change_scene_to_file.call_deferred(listOfScenes[currentScene])
