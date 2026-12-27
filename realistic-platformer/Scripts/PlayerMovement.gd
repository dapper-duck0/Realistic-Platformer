extends CharacterBody2D

@onready var CoyoteTimer: Timer = $CoyoteTimer
@onready var JumpBufferTimer: Timer = $JumpBufferTimer

var coyote_time_activated: bool = false

var  jump_height: float = -350.0 ##350-
var gravity: float = 9.0
const max_gravity: float = 13

var max_speed: float = 200 ##300-
var acceleration: float = 50 ## 100
const friction: float = 50

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	var x_input: float = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	var velocity_weight: float = delta * (acceleration if x_input else friction)
	velocity.x = lerp(velocity.x, x_input * max_speed, velocity_weight)
	
	if Input.is_action_just_pressed("sprint"):
		max_speed *= 2
		acceleration *= 2
		
	if Input.is_action_just_released("sprint"):
		max_speed /= 2
		acceleration /= 2 
	
	if Input.is_action_just_pressed("legsbreak"):
		max_speed /= 3
		acceleration /= 3 
		jump_height += 50
		$CollisionShape2D.shape.size /= 2
		
	if Input.is_action_just_released("legsbreak"):
		max_speed *= 3
		acceleration *= 3
		jump_height -= 50
		$CollisionShape2D.shape.size *= 2
	
	if is_on_floor():
		coyote_time_activated = false
		gravity = lerp(gravity, 12.0, 12.0 * delta)
	else:
		if CoyoteTimer.is_stopped() and !coyote_time_activated:
			CoyoteTimer.start()
			coyote_time_activated = true
			
		if Input.is_action_just_released("ui_up") or is_on_ceiling():
			velocity.y *= 0.5
			
		gravity = lerp(gravity, max_gravity, 12.0 * delta)
		
	if Input.is_action_just_pressed("ui_up"):
		if JumpBufferTimer.is_stopped():
			JumpBufferTimer.start()
	
	if !JumpBufferTimer.is_stopped() and (!CoyoteTimer.is_stopped() or is_on_floor()):
		velocity.y = jump_height
		JumpBufferTimer.stop()
		CoyoteTimer.stop()
		coyote_time_activated = true
	
	velocity.y += gravity
	
	move_and_slide()
