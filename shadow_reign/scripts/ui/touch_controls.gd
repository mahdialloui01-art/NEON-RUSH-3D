extends Control
## Touch input adapter. Gameplay scripts consume InputMap actions only.

var _held_actions: Array[String] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_button("◀", Vector2(24.0, -108.0), "move_left", false)
	_add_button("▶", Vector2(112.0, -108.0), "move_right", false)
	_add_button("JUMP", Vector2(-300.0, -108.0), "jump", true)
	_add_button("ATTACK", Vector2(-204.0, -108.0), "attack", true)
	_add_button("DODGE", Vector2(-108.0, -108.0), "dodge", true)

func _add_button(caption: String, offset: Vector2, action: String, right_side: bool) -> void:
	var button := Button.new()
	button.name = "Touch_%s" % action
	button.text = caption
	button.custom_minimum_size = Vector2(82.0, 68.0)
	button.anchor_left = 1.0 if right_side else 0.0
	button.anchor_right = button.anchor_left
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = offset
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color("e6f4ff"))
	button.add_theme_color_override("font_hover_color", Color("ffffff"))
	button.add_theme_color_override("font_pressed_color", Color("16c8ff"))

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.035, 0.055, 0.09, 0.82)
	normal.border_color = Color("287d9b")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(13)
	button.add_theme_stylebox_override("normal", normal)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.04, 0.19, 0.25, 0.94)
	pressed.border_color = Color("16c8ff")
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("hover", normal)

	button.button_down.connect(func() -> void:
		if not _held_actions.has(action):
			_held_actions.append(action)
		Input.action_press(action)
	)
	button.button_up.connect(func() -> void:
		Input.action_release(action)
		_held_actions.erase(action)
	)
	add_child(button)

func _exit_tree() -> void:
	for action in _held_actions:
		Input.action_release(action)
	_held_actions.clear()
