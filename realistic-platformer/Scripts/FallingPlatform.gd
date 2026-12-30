extends Area2D

var states = [
	preload("res://Assets/Sprites/fallingPlatformArt/pixil-frame-0.png"),
	preload("res://Assets/Sprites/fallingPlatformArt/pixil-frame-1.png"),
	preload("res://Assets/Sprites/fallingPlatformArt/pixil-frame-2.png"),
	preload("res://Assets/Sprites/fallingPlatformArt/pixil-frame-3.png")
]
@export var timeToWait = 0.25
@export var waitMultiplyer = 5

@onready var body_shape: CollisionShape2D = $"../../CollisionShape2D"

var currentState = 0
var time_on = 0.0
var time_off = 0.0

func _physics_process(delta: float) -> void:
	if something_is_on():
		time_off = 0.0
		time_on += delta
		if time_on >= timeToWait:  # waited long enough
			updateState()
			time_on = 0.0
	else:
		time_on = 0.0
		time_off += delta
		if time_off >= timeToWait * waitMultiplyer and currentState == states.size() - 1:
			get_parent().texture = states[0]
			currentState = 0
			set_body_on(true)

func something_is_on() -> bool:
	for body in get_overlapping_bodies():
		if body == owner or owner.is_ancestor_of(body):
			continue
		if body is TileMapLayer or body is TileMap:
			continue
		return true
	return false

func set_body_on(on: bool):
	body_shape.set_deferred("disabled", not on)

func updateState():
	if currentState < states.size() - 1:
		currentState += 1
		get_parent().texture = states[currentState]
		if currentState == states.size() - 1:
			set_body_on(false)

func _ready():
	body_exited.connect(_on_body_exited)

func _on_body_exited(body: Node2D):
	if body == owner or owner.is_ancestor_of(body):
		return
	if body is TileMapLayer or body is TileMap:
		return
	updateState()
