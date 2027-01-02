extends CanvasLayer

func _ready():
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS

	var shader = Shader.new()
	shader.code = """
shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

void fragment() {
	COLOR = textureLod(screen_texture, SCREEN_UV, 1.5);
}
"""
	var blur = ColorRect.new()
	blur.material = ShaderMaterial.new()
	blur.material.shader = shader
	add_child(blur)
	blur.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center = CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var box = VBoxContainer.new()
	center.add_child(box)

	add_button(box, "Resume", toggle_pause)
	add_button(box, "Reset Level", reset_level)
	add_button(box, "Title Screen", go_to_title)

	hide()

func reset_level():
	toggle_pause()
	SceneManager.reloadCurrentScene()

func add_button(box: VBoxContainer, text: String, action: Callable):
	var button = Button.new()
	button.text = text
	button.pressed.connect(action)
	box.add_child(button)

func toggle_pause():
	visible = not visible
	get_tree().paused = visible

func go_to_title():
	toggle_pause()
	SceneManager.loadSelectLevel(0)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()
