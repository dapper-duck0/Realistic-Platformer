extends Area2D

@onready var Player = get_parent().playerInput
@export var shadderAmount = 15
var velocity = Vector2(-1, -1).normalized()
const PIECE = preload("res://Assets/Sprites/RedDot.png")

func _ready():
	body_entered.connect(_body_entered)

func _body_entered(body: Node2D):
	if body == Player and body.legs_broken:
		powerUp(body)

func powerUp(player: Node2D):
	vertexExplode.call_deferred()
	player.heal_legs()
	get_parent().queue_free()
	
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
		holder.add_child(piece)
