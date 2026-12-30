extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")

var player: CharacterBody3D
var enemy: CharacterBody3D
var health_label: Label
var status_label: Label
var kills := 0
var finished := false

func _ready() -> void:
	_setup_input_actions()
	add_to_group("game_controller")
	_build_world()
	_spawn_player()
	_spawn_enemy()
	_build_hud()

func _setup_input_actions() -> void:
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_left", KEY_LEFT)
	_add_key_action("move_right", KEY_D)
	_add_key_action("move_right", KEY_RIGHT)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("attack", KEY_J)
	_add_key_action("dodge", KEY_K)
	_add_key_action("dodge", KEY_SHIFT)
	_add_key_action("restart", KEY_R)

func _add_key_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var key_event := InputEventKey.new()
	key_event.physical_keycode = keycode
	InputMap.action_add_event(action_name, key_event)

func _build_world() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("11131b")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("8794b5")
	environment.ambient_light_energy = 0.55
	world.environment = environment
	add_child(world)
	var floor_body := StaticBody3D.new()
	floor_body.position.y = -0.25
	add_child(floor_body)
	var floor_shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(24, 0.5, 5)
	floor_shape.shape = box_shape
	floor_body.add_child(floor_shape)
	var floor_mesh := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = box_shape.size
	floor_mesh.mesh = box_mesh
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color("20212b")
	floor_mat.roughness = 0.88
	floor_mesh.material_override = floor_mat
	floor_body.add_child(floor_mesh)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48, -25, 0)
	light.light_energy = 1.2
	add_child(light)
	for i in range(7):
		var pillar := MeshInstance3D.new()
		var pillar_mesh := BoxMesh.new()
		pillar_mesh.size = Vector3(0.55, randf_range(2.2, 4.0), 0.65)
		pillar.mesh = pillar_mesh
		pillar.position = Vector3(-9.0 + i * 3.0, pillar_mesh.size.y * 0.5 - 0.2, -1.6)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("252b3b")
		pillar.material_override = mat
		add_child(pillar)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 5.4, 15)
	camera.rotation_degrees = Vector3(-12, 0, 0)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 13.5
	camera.current = true
	add_child(camera)

func _spawn_player() -> void:
	player = PlayerScript.new()
	player.position = Vector3(-4, 0, 0)
	add_child(player)
	player.health_changed.connect(_on_health_changed)
	player.defeated.connect(_on_player_defeated)

func _spawn_enemy() -> void:
	enemy = EnemyScript.new()
	enemy.position = Vector3(4, 0, 0)
	enemy.player = player
	add_child(enemy)
	enemy.died.connect(_on_enemy_died)

func player_attack(origin: Vector3, damage: int) -> void:
	if finished or not is_instance_valid(enemy):
		return
	if absf(enemy.global_position.x - origin.x) <= 1.5:
		enemy.take_damage(damage)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	health_label = Label.new()
	health_label.text = "HEALTH 100"
	health_label.position = Vector2(28, 22)
	health_label.add_theme_font_size_override("font_size", 26)
	health_label.add_theme_color_override("font_color", Color("dce5f2"))
	root.add_child(health_label)
	status_label = Label.new()
	status_label.text = "SHADOW REIGN  •  THE FORGOTTEN VILLAGE"
	status_label.position = Vector2(28, 62)
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.add_theme_color_override("font_color", Color("16c8ff"))
	root.add_child(status_label)
	_add_touch_button(root, "◀", Vector2(24, -112), "move_left")
	_add_touch_button(root, "▶", Vector2(104, -112), "move_right")
	_add_touch_button(root, "JUMP", Vector2(-270, -112), "jump")
	_add_touch_button(root, "ATTACK", Vector2(-170, -112), "attack")
	_add_touch_button(root, "DODGE", Vector2(-90, -112), "dodge")

func _add_touch_button(parent: Control, caption: String, offset: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(76, 64)
	button.anchor_left = 0.0 if offset.x >= 0 else 1.0
	button.anchor_right = button.anchor_left
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = offset
	button.add_theme_font_size_override("font_size", 16)
	parent.add_child(button)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("dodge") and is_instance_valid(player):
		player.dodge()
	if event.is_action_pressed("restart") and finished:
		get_tree().reload_current_scene()

func _on_health_changed(value: int) -> void:
	health_label.text = "HEALTH %d" % value

func _on_player_defeated() -> void:
	_finish("YOU HAVE FALLEN  •  PRESS R TO RESTART")

func _on_enemy_died() -> void:
	kills += 1
	_finish("VICTORY  •  THE SHADOW HAS FALLEN")

func _finish(message: String) -> void:
	finished = true
	status_label.text = message
