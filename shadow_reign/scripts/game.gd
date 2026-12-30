extends Node3D
## Composition root: owns gameplay actors and connects independent systems.

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const LevelScript = preload("res://scripts/world/arena_level.gd")
const HUDScript = preload("res://scripts/ui/game_hud.gd")

var player: CharacterBody3D
var enemy: CharacterBody3D
var hud: CanvasLayer
var finished := false

func _ready() -> void:
	_setup_input_actions()
	add_to_group("game_controller")

	var level := LevelScript.new()
	level.name = "ForgottenVillageGreybox"
	add_child(level)

	_spawn_player()
	_spawn_enemy()
	_spawn_hud()
	_activate_gameplay_camera(level)

func _activate_gameplay_camera(level: Node3D) -> void:
	# Reassert the camera only after the complete scene tree has entered the
	# viewport. This avoids a blank Android frame when a camera is created by
	# a dynamically-added level node during _ready().
	var camera := level.get_node_or_null("GameplayCamera") as Camera3D
	if camera == null:
		camera = Camera3D.new()
		camera.name = "GameplayCamera"
		add_child(camera)
	camera.position = Vector3(0.0, 6.0, 18.0)
	camera.look_at(Vector3(0.0, 1.0, 0.0), Vector3.UP)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 13.5
	camera.near = 0.1
	camera.far = 120.0
	camera.current = true
	camera.make_current()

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

func _spawn_player() -> void:
	player = PlayerScript.new()
	player.name = "Kael"
	player.position = Vector3(-4.0, 0.0, 0.0)
	add_child(player)
	player.health_changed.connect(_on_health_changed)
	player.defeated.connect(_on_player_defeated)

func _spawn_enemy() -> void:
	enemy = EnemyScript.new()
	enemy.name = "HollowGuard"
	enemy.position = Vector3(4.0, 0.0, 0.0)
	enemy.player = player
	add_child(enemy)
	enemy.died.connect(_on_enemy_died)

func _spawn_hud() -> void:
	hud = HUDScript.new()
	hud.name = "GameHUD"
	add_child(hud)
	hud.restart_requested.connect(_restart_encounter)
	hud.set_health(player.health, player.max_health)

func player_attack(origin: Vector3, damage: int) -> void:
	if finished or not is_instance_valid(enemy):
		return
	if absf(enemy.global_position.x - origin.x) <= 1.5:
		enemy.take_damage(damage)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("dodge") and is_instance_valid(player):
		player.dodge()
	if event.is_action_pressed("restart") and finished:
		_restart_encounter()

func _on_health_changed(value: int) -> void:
	if is_instance_valid(hud):
		hud.set_health(value, player.max_health)

func _on_player_defeated() -> void:
	_finish("KAEL HAS FALLEN")

func _on_enemy_died() -> void:
	_finish("THE HOLLOW GUARD IS DEFEATED")

func _finish(message: String) -> void:
	if finished:
		return
	finished = true
	if is_instance_valid(hud):
		hud.show_result(message)

func _restart_encounter() -> void:
	get_tree().reload_current_scene()
