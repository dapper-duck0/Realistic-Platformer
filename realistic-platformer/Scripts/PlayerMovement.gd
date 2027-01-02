extends CharacterBody2D

# ==========================================
# STATES
# ==========================================

enum PlayerState {
	IDLE,
	WALKING,
	SPRINTING,
}

var state: PlayerState = PlayerState.IDLE


# ==========================================
# NODES
# ==========================================

@onready var CoyoteTimer: Timer = $CoyoteTimer
@onready var JumpBufferTimer: Timer = $JumpBufferTimer
@onready var Collision: CollisionShape2D = $CollisionShape2D
@onready var Sprite: Sprite2D = $Sprite2D
@onready var PlayerAnim: AnimationPlayer = $AnimationPlayer
@onready var StatamaBar: ProgressBar = $StatamaBar
var footsteps: AudioStreamPlayer

# ==========================================
# MOVEMENT SETTINGS
# ==========================================

@export var jump_height: float = -500.0 #-350
@export var max_fall_hieght = 280
var fall_hieght = max_fall_hieght

var dead = false
var gravity: float = 9.0
var stamina: float = 100.0
var starting_y: float
var ending_y: float
var target_velocity: float
var extra_force = 0.0

const PIECE = preload("res://Assets/Sprites/Blood.png")
var shadderAmount = 45

const MAX_GRAVITY: float = 13.0

@export var max_speed: float = 200.0
@export var acceleration: float = 50.0
@export var friction: float = 50.0


# ==========================================
# STATE MODIFIERS
# ==========================================

const SPRINT_MULTIPLIER: float = 2.0

var coyote_time_activated: bool = false
var x_input: float = 0.0

# Legs broken check
var legs_broken: bool = false
var falling: bool = false
var out_of_statima: bool = false
var jumping: bool = false
var was_in_air: bool = false

# ==========================================
# READY
# ==========================================

func _ready() -> void:
	starting_y = position.y
	ending_y = position.y
	
	var p = AudioStreamPlayer.new()
	add_child(p)
	p.bus = "SFX"
	footsteps = p
	footsteps.stream = load("res://Assets/Sounds/PlayerSounds/Steps.mp3")
	footsteps.play()
	footsteps.volume_db = -100
	
# ==========================================
# INPUT
# ==========================================


func update_death():
	dead = true
	PlayerAnim.current_animation = "Die"
	vertexExplode()
	SoundManager.stop_all()
	SoundManager.play("res://Assets/Sounds/DeathSoundPlayer/splat-impact.mp3")

func heal_legs() -> void:
	legs_broken = false
	Collision.scale *= 2
	jump_height -= 30
	SoundManager.play("res://Assets/Sounds/PlayerSounds/Heal.mp3")
	
	
func break_legs() -> void:
	if not legs_broken and not dead:
		legs_broken = true
		jump_height += 30
		Collision.scale /= 2
		narrator_yelling()
		print("Legs Broken: ", legs_broken)
	elif legs_broken:
		update_death()
		var audio_bank = [
		"res://Assets/Sounds/DeathSounds/1.mp3"
		]
	
		SoundManager.play(audio_bank[0])
		
		await get_tree().create_timer(2).timeout
		get_tree().reload_current_scene()
func _input(event: InputEvent) -> void:

	if event.is_action_pressed("legsbreak") and !event.is_echo():
		if legs_broken:
			heal_legs()
		else:
			break_legs()
			
# ==========================================
# PHYSICS
# ==========================================

func vertexExplode():
	
	var parent = get_parent()
	var holder = parent.get_parent() 
	var center = global_position

	for i in shadderAmount:
		var piece = RigidBody2D.new()
		piece.mass = 0.2
		piece.collision_layer = 2
		piece.collision_mask = 1 | 2

		var sprite = Sprite2D.new()
		sprite.scale = Vector2.ONE * 2
		sprite.texture = PIECE
		piece.add_child(sprite)

		var shape = CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		shape.shape.size = PIECE.get_size()/20
		piece.add_child(shape)

		var offset = (Vector2(i % 5 - 2, i / 5 - 2) * PIECE.get_size())/20
		piece.position = holder.to_local(center + offset) if holder is Node2D else center + offset
		piece.linear_velocity = offset.normalized() * randf_range(100, 250)
		holder.add_child.call_deferred(piece)



func _physics_process(delta: float) -> void:

	# Get movement input
	
	x_input = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")

	if dead:
		handle_gravity(delta)
		move_and_slide()
		return

	# Update player state
	update_state()

	# Apply movement
	handle_movement(delta)

	# Handle gravity
	handle_gravity(delta)

	# Handle jumping
	handle_jump()
	
	# Handle statima bar
	handle_stamina()
	
	# Update animation
	update_animation()

	move_and_slide()
	
	check_fall_damage()
# ==========================================
# STATE MANAGEMENT
# ==========================================

func update_state() -> void:

	var new_state: PlayerState 
	
	if Input.is_action_pressed("sprint") and not out_of_statima:
		new_state = PlayerState.SPRINTING
		fall_hieght = max_fall_hieght + 120 ## 400

	elif x_input != 0:
		new_state = PlayerState.WALKING
		fall_hieght = max_fall_hieght ## 280
	else:
		new_state = PlayerState.IDLE
		fall_hieght = max_fall_hieght ## 280

	# Only update when the state actually changes
	if state != new_state:
		change_state(new_state)
	

func change_state(new_state: PlayerState) -> void:

	state = new_state

	print("Player State: ", PlayerState.keys()[state])


# ==========================================
# MOVEMENT
# ==========================================

func handle_movement(delta: float) -> void:

	var current_speed: float = max_speed
	var current_acceleration: float = acceleration

	# Modify stats based on state
	match state:
		PlayerState.SPRINTING:
			if not out_of_statima:
				current_speed *= SPRINT_MULTIPLIER
				current_acceleration *= SPRINT_MULTIPLIER
				
	if legs_broken:
		current_speed /= SPRINT_MULTIPLIER
		current_acceleration /= SPRINT_MULTIPLIER
		
	# Horizontal movement
	target_velocity = x_input * current_speed + extra_force

	var velocity_weight: float = delta * (
		current_acceleration if x_input != 0 else friction
	)
	
	if x_input != 0 and state == PlayerState.SPRINTING and is_on_floor():
		footsteps.pitch_scale = 1.5
		footsteps.volume_db = 5
	elif x_input != 0 and is_on_floor():
		footsteps.pitch_scale = 1
		footsteps.volume_db = 0
	else:
		footsteps.volume_db = -100.0
	
	Sprite.flip_h = x_input < 0
	
	velocity.x = lerp(
		velocity.x,
		target_velocity,
		clampf(velocity_weight, 0.0, 1.0)
	)

# ==========================================
# GRAVITY
# ==========================================

func check_fall_damage():
	if not is_on_floor():
		if starting_y > global_position.y:	
			starting_y = global_position.y
		if not was_in_air:
			was_in_air = true
	else:
		if was_in_air:
			SoundManager.play("res://Assets/Sounds/PlayerSounds/Land.mp3")
			was_in_air = false
			ending_y = global_position.y
			if (ending_y - starting_y)  > fall_hieght:
				break_legs()
			starting_y = global_position.y

func handle_stamina() -> void:
	if out_of_statima:
		stamina += 0.4
		if stamina >= 100:
			out_of_statima = false
	elif state == PlayerState.SPRINTING:
		stamina -= 1
		if stamina <= 0:
			out_of_statima = true
	else:	
		if stamina < 100:
			stamina += 1
	StatamaBar.value = stamina



func handle_gravity(delta: float) -> void:
	if is_on_floor():
		coyote_time_activated = false
		gravity = lerp(gravity, 12.0, 12.0 * delta)
		if jumping == true:
			ending_y = position.y
			jumping = false

	else:

		# Start coyote timer when leaving ground
		if CoyoteTimer.is_stopped() and !coyote_time_activated:

			CoyoteTimer.start()
			coyote_time_activated = true

		gravity = lerp(gravity, MAX_GRAVITY, 12.0 * delta)

	# Cut jump when releasing jump
	if Input.is_action_just_released("ui_up") and velocity.y < 0:
		velocity.y *= 0.5
	# Stop upward movement against ceiling
	if is_on_ceiling() and velocity.y < 0:
		velocity.y = 0

	# Apply gravity
	if !is_on_floor():
		velocity.y += gravity * 60.0 * delta


# ==========================================
# JUMPING
# ==========================================

func delayed_action() -> void:
	await get_tree().create_timer(1.0).timeout
	PlayerAnim.current_animation = "Falling"

func handle_jump() -> void:

	# Jump buffer
	if Input.is_action_just_pressed("ui_up"):
		JumpBufferTimer.start()

	# Check if jump is available
	var can_jump: bool = is_on_floor() or !CoyoteTimer.is_stopped()

	if !JumpBufferTimer.is_stopped() and can_jump:
		
		velocity.y = jump_height
		starting_y = position.y
		
		JumpBufferTimer.stop()
		CoyoteTimer.stop()

		coyote_time_activated = true
		PlayerAnim.current_animation = "Jump"
		jumping = true
		SoundManager.play("res://Assets/Sounds/PlayerSounds/Jump.mp3")
		
# ==========================================
# ANIMATION
# ==========================================

func narrator_yelling():
	var audio_bank = [
		"res://Assets/Sounds/break leg narrator/1.mp3",
		"res://Assets/Sounds/break leg narrator/2.mp3",
		"res://Assets/Sounds/break leg narrator/3.mp3",
		"res://Assets/Sounds/break leg narrator/4.mp3",
		"res://Assets/Sounds/break leg narrator/5.mp3",
		"res://Assets/Sounds/break leg narrator/6.mp3"
	]
	var scream_bank = [
		"res://Assets/Sounds/DeathSoundPlayer/ScreamTwo.mp3",
		"res://Assets/Sounds/DeathSoundPlayer/ScreamOne.mp3",
		"res://Assets/Sounds/DeathSoundPlayer/ScreamThree.mp3",
	]
	
	var scream_pick = scream_bank.pick_random()
	
	SoundManager.play("res://Assets/Sounds/DeathSoundPlayer/splat-impact.mp3")
	SoundManager.play(scream_bank.pick_random())
	await get_tree().create_timer(1.5).timeout
	
	if not dead:
		SoundManager.play(audio_bank.pick_random())
func update_animation() -> void:
	if is_on_floor() and not jumping and PlayerAnim.current_animation != "Jump":
		match state:	
			PlayerState.IDLE:
				if legs_broken:
					PlayerAnim.current_animation = "IdleCrawl"
				else:	
					PlayerAnim.current_animation = "idle"

			PlayerState.WALKING:
				if legs_broken:
					PlayerAnim.current_animation = "Crawl"
				else:
					PlayerAnim.current_animation = "walk"

			PlayerState.SPRINTING:
				if x_input == 0:
					PlayerAnim.current_animation = "idle"
				elif legs_broken:
					PlayerAnim.current_animation = "Run"
				else:	
					PlayerAnim.current_animation = "RunWalk"
	elif PlayerAnim.current_animation != "Jump":
			PlayerAnim.current_animation = "Falling"
	
