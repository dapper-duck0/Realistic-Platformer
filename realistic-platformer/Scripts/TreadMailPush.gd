extends Area2D

@export var speed: float = 240
@export var right: bool = true

func _physics_process(delta: float) -> void:
	for body in get_overlapping_bodies():
		if body.name == "Player":
			body.extra_force = speed
			print(body.extra_force)

func _on_body_exited(body: Node2D):
	if body.name == "Player":
		if right:
			while body.extra_force > 0:
				await get_tree().create_timer(0.01).timeout
				body.extra_force -= 2.0
		elif not right:
			while body.extra_force < 0:
				await get_tree().create_timer(0.01).timeout
				body.extra_force += 2.0
		body.extra_force = 0 
		
		
		
		
		
