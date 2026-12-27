extends RigidBody2D

@export var BaseMoveSpeed = 5.0
@export var playerInput = CharacterBody2D

var velocity

func _ready():
	velocity = Vector2(-200, -200).normalized() * BaseMoveSpeed

func _process(_delta: float) -> void:
	position += transform.x * BaseMoveSpeed
	position += transform.y / 2

func _physics_process(delta: float) -> void:
	var collision = move_and_collide(velocity * delta)
	if collision:
		BaseMoveSpeed = BaseMoveSpeed * -1
	if collision and collision.get_collider() == playerInput:
		queue_free()
		
