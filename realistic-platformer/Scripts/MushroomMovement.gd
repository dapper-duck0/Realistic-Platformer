extends RigidBody2D

@export var BaseMoveSpeed = 2.0
@export var playerInput: CharacterBody2D
@export var verticle = false
@export var freezeY = false
var lockedY: float

func _ready() -> void:
	lockedY = global_position.y
	
func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if freezeY:
		state.linear_velocity.y = 0
		state.transform.origin.y = lockedY

func _physics_process(_delta: float) -> void:
	var collision = move_and_collide(Vector2())
	if verticle:
		move_and_collide(transform.y * BaseMoveSpeed)
		collision = move_and_collide(transform.y * BaseMoveSpeed)
		if collision and absf(collision.get_normal().y) > 0.7:
			BaseMoveSpeed *= -1
	else:
		move_and_collide(transform.x * BaseMoveSpeed)
		collision = move_and_collide(transform.x * BaseMoveSpeed)
		if collision and absf(collision.get_normal().x) > 0.7:
			BaseMoveSpeed *= -1
		
