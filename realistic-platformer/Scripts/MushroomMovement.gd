extends RigidBody2D

@export var BaseMoveSpeed = 2.0
@export var playerInput: CharacterBody2D

#var velocity

#func _ready():
	#velocity = Vector2(-200, -200).normalized() * BaseMoveSpeed

func _process(_delta: float) -> void:
	#position += transform.x * BaseMoveSpeed
	move_and_collide(transform.x * BaseMoveSpeed)
	#move_and_collide(transform.y / 2)

func _physics_process(_delta: float) -> void:
	var collision = move_and_collide(transform.x * BaseMoveSpeed)
	if collision and absf(collision.get_normal().x) > 0.7:
		BaseMoveSpeed *= -1
		
