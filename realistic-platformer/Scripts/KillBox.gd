extends Area2D
@export var Player: CharacterBody2D
@export var Type: String
@export var RespondLocation: Vector2

func _ready():
	body_entered.connect(_body_entered)

func _body_entered(body: Node2D):
	print(body, " / ", Player)
	if body is TileMapLayer:
		return
	if body.name == "Player":
		body.update_death()
		await mocking_Death()
	get_tree().reload_current_scene()
	
func mocking_Death():
	var audio_bank = [
		preload("res://Assets/Sounds/DeathSounds/1.mp3")
	]
	if Type == "Pit":
		audio_bank.append(preload("res://Assets/Sounds/DeathSounds/2.mp3"))
		audio_bank.append(preload("res://Assets/Sounds/DeathSounds/3.mp3"))
		audio_bank.append(preload("res://Assets/Sounds/DeathSounds/4.mp3"))
	if Type == "Wrong":
		audio_bank.remove_at(0)
		audio_bank.append(preload("res://Assets/Sounds/DeathSounds/3.mp3"))
		audio_bank.append(preload("res://Assets/Sounds/DeathSounds/2.mp3"))
	if Type == "Saw":
		audio_bank.remove_at(0)
		audio_bank.append(preload("res://Assets/Sounds/DeathSounds/3.mp3"))
		audio_bank.append(preload("res://Assets/Sounds/DeathSounds/2.mp3"))
	var audio = AudioStreamPlayer.new()
	audio.stream = audio_bank.pick_random()
	audio.volume_db = +8
	audio.finished.connect(audio.queue_free)
	add_child(audio)
	SoundMangement.play_after_current(audio)
	await audio.finished
