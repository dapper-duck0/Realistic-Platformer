extends Area2D

@export var playerInput: CharacterBody2D
@export var shadderAmount = 25
var velocity = Vector2(-1, -1).normalized()
const PIECE = preload("res://Assets/Sprites/YellowDot.png")
const Mocking = preload("res://Assets/Sounds/Record (online-voice-recorder.com)(1)(1).mp3")


func _ready():
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += velocity * delta


func _on_body_entered(body: Node2D) -> void:
	if body == playerInput:
		vertexExplode.call_deferred()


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
		sprite.texture = PIECE
		piece.add_child(sprite)

		var shape = CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		shape.shape.size = PIECE.get_size()/20
		piece.add_child(shape)

		var offset = (Vector2(i % 5 - 2, i / 5 - 2) * PIECE.get_size())/20
		piece.position = holder.to_local(center + offset) if holder is Node2D else center + offset
		piece.linear_velocity = offset.normalized() * randf_range(100, 250)

		holder.add_child(piece)
		var audio = AudioStreamPlayer.new()
		audio.stream = Mocking
		audio.finished.connect(audio.queue_free)  # clean up when done
		holder.add_child(audio)
		audio.volume_db = -20
		audio.play()
		get_tree().create_timer(4.0).timeout.connect(SceneManager.loadSelectLevel.bind(-1))
	parent.queue_free()  
