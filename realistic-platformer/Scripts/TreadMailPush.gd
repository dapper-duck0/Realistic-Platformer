extends Area2D

@export var speed: float = 240

func _physics_process(delta: float) -> void:
	for body in get_overlapping_bodies():
		if body.name == "Player":
			body.extra_force = speed
			print(body.extra_force)

func _on_body_exited(body: Node2D):
	if body.name == "Player":
		body.extra_force = 0
