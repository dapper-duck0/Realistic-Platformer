extends Node

var current: AudioStreamPlayer

func play(player: AudioStreamPlayer):
	current = player
	player.play()

func play_after_current(player: AudioStreamPlayer):
	if is_instance_valid(current) and current.playing:
		await current.finished
	play(player)
