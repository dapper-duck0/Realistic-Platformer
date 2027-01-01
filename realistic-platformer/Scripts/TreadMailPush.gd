extends Area2D

@export var speed: float = 240
@export var right: bool = true
var player: CharacterBody2D
var is_touching = false
var speed_decay = false

func _physics_process(delta: float) -> void:
	if not is_touching and speed_decay:
		if right:
			if player.extra_force > 0:	
				player.extra_force -= 3.0
			else:
				player.extra_force = 0 		
				speed_decay = false
		elif not right:
			if player.extra_force < 0:
				player.extra_force += 3.0
			else:
				player.extra_force = 0
				speed_decay = false
		
	
	for body in get_overlapping_bodies():
		if body.name == "Player":
			body.extra_force = speed
			player = body
			if not is_touching:
				is_touching = true

func _on_body_exited(body: Node2D):
	if body.name == "Player":
		speed_decay = true
		is_touching = false	
		
