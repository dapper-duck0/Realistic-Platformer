extends Area2D
@export var Type: String
@export var RespondLocation: Vector2

func _ready():
	body_entered.connect(_body_entered)


func _body_entered(body: Node2D):
	if body.name != "Player":
		return
	if body.dead == false:
		SoundManager.stop_all()
		body.update_death()
		mocking_Death()
		await get_tree().create_timer(4.0).timeout
		get_tree().reload_current_scene.call_deferred()
	
func mocking_Death():
	var audio_bank = [
		"res://Assets/Sounds/DeathSounds/1.mp3"
	]
	if Type == "Pit":
		audio_bank.append("res://Assets/Sounds/DeathSounds/2.mp3")
		audio_bank.append("res://Assets/Sounds/DeathSounds/3.mp3")
		audio_bank.append("res://Assets/Sounds/DeathSounds/4.mp3")
	if Type == "Wrong":
		audio_bank.remove_at(0)
		audio_bank.append("res://Assets/Sounds/DeathSounds/3.mp3")
		audio_bank.append("res://Assets/Sounds/DeathSounds/2.mp3")
	if Type == "Saw":
		audio_bank.remove_at(0)
		audio_bank.append("res://Assets/Sounds/sawDeath/saw1.mp3")
		audio_bank.append("res://Assets/Sounds/sawDeath/saw2.mp3")
	if Type == "Shroom":
		pass
	if Type == "Win":
		SceneManager.currentScene = 0
		get_tree().change_scene_to_file.call_deferred("res://Scenes/TitleScreen.tscn")
	SoundManager.play(audio_bank.pick_random())
