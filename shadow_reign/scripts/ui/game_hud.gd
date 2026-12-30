extends CanvasLayer
## Presentation-only HUD. It does not own or mutate gameplay state.

signal restart_requested

var _health_bar: ProgressBar
var _health_value: Label
var _status: Label
var _restart_button: Button

const TouchControls = preload("res://scripts/ui/touch_controls.gd")

func _ready() -> void:
	var root := Control.new()
	root.name = "HUDRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	var chapter := Label.new()
	chapter.text = "IRADOR  /  THE FORGOTTEN VILLAGE"
	chapter.position = Vector2(28.0, 20.0)
	chapter.add_theme_font_size_override("font_size", 16)
	chapter.add_theme_color_override("font_color", Color("65d9ff"))
	root.add_child(chapter)

	_health_bar = ProgressBar.new()
	_health_bar.position = Vector2(28.0, 50.0)
	_health_bar.size = Vector2(250.0, 18.0)
	_health_bar.min_value = 0.0
	_health_bar.max_value = 100.0
	_health_bar.value = 100.0
	_health_bar.show_percentage = false
	root.add_child(_health_bar)

	_health_value = Label.new()
	_health_value.text = "VITALITY  100 / 100"
	_health_value.position = Vector2(28.0, 73.0)
	_health_value.add_theme_font_size_override("font_size", 13)
	_health_value.add_theme_color_override("font_color", Color("dce5f2"))
	root.add_child(_health_value)

	_status = Label.new()
	_status.text = "THE RUINS ARE SILENT"
	_status.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_status.position = Vector2(-190.0, 108.0)
	_status.size = Vector2(380.0, 32.0)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.add_theme_font_size_override("font_size", 18)
	_status.add_theme_color_override("font_color", Color("d5e6f5"))
	root.add_child(_status)

	_restart_button = Button.new()
	_restart_button.text = "RESTART ENCOUNTER"
	_restart_button.position = Vector2(0.0, 154.0)
	_restart_button.size = Vector2(220.0, 48.0)
	_restart_button.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_restart_button.position.x = -110.0
	_restart_button.visible = false
	_restart_button.pressed.connect(func() -> void: restart_requested.emit())
	root.add_child(_restart_button)

	var touch := TouchControls.new()
	root.add_child(touch)

func set_health(current: int, maximum: int) -> void:
	if not is_instance_valid(_health_bar):
		return
	_health_bar.max_value = maxf(1.0, float(maximum))
	_health_bar.value = clampf(float(current), 0.0, float(maximum))
	_health_value.text = "VITALITY  %d / %d" % [current, maximum]

func show_result(message: String) -> void:
	_status.text = message
	_restart_button.visible = true

func set_status(message: String) -> void:
	_status.text = message
