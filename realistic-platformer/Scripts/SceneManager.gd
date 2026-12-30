extends Node

var currentScene = 0
var listOfScenes = ["res://Scenes/TitleScreen.tscn", "res://Scenes/TestLevel.tscn", "res://Scenes/PlayerMovement.tscn"]

func loadNextScene():
	currentScene = (currentScene + 1) % listOfScenes.size()  # wraps to the title screen
	get_tree().change_scene_to_file.call_deferred(listOfScenes[currentScene])

func reloadCurrentScene():
	get_tree().change_scene_to_file.call_deferred(listOfScenes[currentScene])
