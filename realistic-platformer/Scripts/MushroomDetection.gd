extends Area2D

@onready var Player = get_parent().playerInput

func _ready():
	body_entered.connect(_body_entered)

func _body_entered(body: Node2D):
	if body == Player:
		powerUp()

func powerUp():
	get_parent().queue_free()
