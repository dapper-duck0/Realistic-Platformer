extends Node

var currentScene = 0
var unlockedLevels = [1]
var listOfScenes = ["res://Scenes/TitleScreen.tscn", "res://Scenes/LevelOne.tscn", "res://Scenes/LevelTwo.tscn","res://Scenes/LevelThree.tscn", "res://Scenes/TitleScreen.tscn"]

func loadNextScene():
	currentScene = (currentScene + 1) % listOfScenes.size()  # wraps to the title screen
	if currentScene not in unlockedLevels:
		unlockedLevels.append(currentScene)
	get_tree().change_scene_to_file.call_deferred(listOfScenes[currentScene])
	
func loadSelectLevel(Level: int):
	currentScene = Level
	get_tree().change_scene_to_file.call_deferred(listOfScenes[Level])

func reloadCurrentScene():
	get_tree().change_scene_to_file.call_deferred(listOfScenes[currentScene])
