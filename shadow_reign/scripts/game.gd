extends Node3D
## Composition root with staged boot diagnostics for Android.

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const LevelScript = preload("res://scripts/world/arena_level.gd")
const HUDScript = preload("res://scripts/ui/game_hud.gd")

var player: CharacterBody3D
var enemy: CharacterBody3D
var hud: CanvasLayer
var finished := false

func _ready() -> void:
	_set_boot_status("BOOT 1/6: INPUT")
	await get_tree().process_frame
	_setup_input_actions()
	add_to_group("game_controller")

	_set_boot_status("BOOT 2/6: CAMERA")
	await get_tree().process_frame
	var camera := get_node_or_null("GameplayCamera") as Camera3D
	if camera:
		camera.current = true
		camera.make_current()
	else:
		push_error("SHADOW REIGN: Main GameplayCamera is missing.")
		_set_boot_status("ERROR: CAMERA MISSING")
		return

	_set_boot_status("BOOT 3/6: WORLD")
	await get_tree().process_frame
	var level := LevelScript.new()
	level.name = "ForgottenVillageGreybox"
	add_child(level)

	_set_boot_status("BOOT 4/6: PLAYER")
	await get_tree().process_frame
	_spawn_player()
	if not is_instance_valid(player):
		_set_boot_status("ERROR: PLAYER SPAWN FAILED")
		return

	_set_boot_status("BOOT 5/6: ENEMY")
	await get_tree().process_frame
	_spawn_enemy()
	if not is_instance_valid(enemy):
		_set_boot_status("ERROR: ENEMY SPAWN FAILED")
		return

	_set_boot_status("BOOT 6/6: HUD")
	await get_tree().process_frame
	_spawn_hud()
	if not is_instance_valid(hud):
		_set_boot_status("ERROR: HUD SPAWN FAILED")
		return

	_set_boot_status("READY")
	await get_tree().process_frame
	var boot_diagnostic := get_node_or_null("BootDiagnostic") as CanvasLayer
	if boot_diagnostic:
		boot_diagnostic.visible = false

func _set_boot_status(message: String) -> void:
	var label := get_node_or_null("BootDiagnostic/BootLabel") as Label
	if label:
		label.text = "SHADOW REIGN\n" + message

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
