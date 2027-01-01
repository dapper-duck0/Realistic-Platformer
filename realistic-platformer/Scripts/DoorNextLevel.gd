extends Area2D

var bodyHere = false
@export var player: CharacterBody2D
@export var img: Texture2D

var popup: CanvasGroup
var tween: Tween

func _ready():
	if not body_entered.is_connected(_body_entered):
		body_entered.connect(_body_entered)
	if not body_exited.is_connected(_body_exited):
		body_exited.connect(_body_exited)

func _process(delta):
	if bodyHere:
		if Input.is_key_pressed(KEY_E) and not player.dead and player.is_on_floor():
			update_scene()

func _body_entered(body: Node2D):
	if body == player:
		phase_ui()
		bodyHere = true

func _body_exited(body: Node2D):
	if body == player:
		bodyHere = false
		fade_popup(0.0)

func phase_ui():
	if popup == null:  # only build it the first time
		popup = CanvasGroup.new()
		popup.modulate.a = 0.0

		var shadow = Sprite2D.new()
		shadow.texture = img
		shadow.position = Vector2(6, 6)
		shadow.modulate = Color(0, 0, 0, 0.5)
		popup.add_child(shadow)  # added first, so it draws behind

		var picture = Sprite2D.new()
		picture.texture = img
		popup.add_child(picture)
		popup.position = Vector2(0, -149.032)
		popup.scale = Vector2(1.5, 1.5)
		add_child(popup)

	fade_popup(1.0)

func fade_popup(target: float):
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(popup, "modulate:a", target, 0.5)

func update_scene():
	SceneManager.loadNextScene()
