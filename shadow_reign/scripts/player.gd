extends CharacterBody3D
class_name ShadowPlayer

signal health_changed(value: int)
signal defeated
signal combo_changed(value: int)

const HitboxScript = preload("res://scripts/combat/combat_hitbox.gd")
const HurtboxScript = preload("res://scripts/combat/combat_hurtbox.gd")
const AnimationControllerScript = preload("res://scripts/animation/character_animation_controller.gd")
const AnimationControllerScript = preload("res://scripts/animation/character_animation_controller.gd")

enum CombatState { IDLE, MOVE, JUMP, FALL, DODGE, ATTACK, HITSTUN, DEAD }

@export var move_speed := 7.0
@export var jump_velocity := 8.5
@export var dodge_speed := 13.0
@export var max_health := 100
@export var hitstun_duration := 0.18

var health := 100
var gravity := 22.0
var facing := 1.0
var state := CombatState.IDLE
var attack_cooldown := 0.0
var attack_phase_timer := 0.0
var attack_phase := 0
var combo_window := 0.0
var combo_step := 0
var dodge_timer := 0.0
var invulnerable_timer := 0.0
var hitstun_timer := 0.0
var queued_combo := false
var visual: Node3D
var attack_hitbox: Area3D
var animation_controller: Node
var animation_controller: Node

const COMBO_DAMAGE := [20, 25, 35]
const ATTACK_STARTUP := [0.08, 0.10, 0.14]
const ATTACK_ACTIVE := [0.12, 0.13, 0.16]
const ATTACK_RECOVERY := [0.18, 0.20, 0.30]

func _ready() -> void:
	health = max_health
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

	visual = Node3D.new()
	add_child(visual)
	var mesh := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.42
	body_mesh.height = 1.8
	mesh.mesh = body_mesh
	mesh.position.y = 0.9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("202a42")
	material.metallic = 0.55
	material.roughness = 0.32
	mesh.material_override = material
	visual.add_child(mesh)

	# Optional licensed Quaternius hero model; keep capsule as CI-safe fallback.
	var hero_model_path := "res://assets/characters/Elf_Male.glb"
	if ResourceLoader.exists(hero_model_path):
		var hero_scene := load(hero_model_path) as PackedScene
		if hero_scene != null:
			var hero_model := hero_scene.instantiate() as Node3D
			if hero_model != null:
				hero_model.name = "Kael_Quaternius"
				visual.add_child(hero_model)
				animation_controller = AnimationControllerScript.new()
				animation_controller.name = "CharacterAnimationController"
				hero_model.add_child(animation_controller)
				animation_controller.call("configure", hero_model, "res://assets/animations/player/movement/UAL1_Standard.glb")
				mesh.visible = false

	var blade := MeshInstance3D.new()
	var blade_mesh := BoxMesh.new()
	blade_mesh.size = Vector3(0.12, 1.25, 0.12)
	blade.mesh = blade_mesh
	blade.position = Vector3(0.55, 1.0, 0)
	var blade_mat := StandardMaterial3D.new()
	blade_mat.albedo_color = Color("16c8ff")
	blade_mat.emission_enabled = true
	blade_mat.emission = Color("16c8ff")
	blade_mat.emission_energy_multiplier = 1.8
	blade.material_override = blade_mat
	visual.add_child(blade)

	var hurtbox := HurtboxScript.new()
	hurtbox.name = "Hurtbox"
	add_child(hurtbox)
	attack_hitbox = HitboxScript.new()
	attack_hitbox.name = "AttackHitbox"
	add_child(attack_hitbox)

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	combo_window = maxf(0.0, combo_window - delta)
	invulnerable_timer = maxf(0.0, invulnerable_timer - delta)

	if state == CombatState.DEAD:
		return

	if state == CombatState.DODGE:
		dodge_timer -= delta
		velocity.x = facing * dodge_speed
		if dodge_timer <= 0.0:
			state = CombatState.IDLE
	elif state == CombatState.HITSTUN:
		hitstun_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, 24.0 * delta)
		if hitstun_timer <= 0.0:
			state = CombatState.IDLE
	elif state == CombatState.ATTACK:
		_update_attack(delta)
		velocity.x = move_toward(velocity.x, 0.0, 30.0 * delta)
	else:
		_update_movement(delta)

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0

	velocity.z = 0.0
	move_and_slide()
	_update_animation()

func _update_animation() -> void:
	if not is_instance_valid(animation_controller):
		return
	match state:
		CombatState.IDLE:
			animation_controller.call("play_clip", &"Idle_Loop")
		CombatState.MOVE:
			animation_controller.call("play_clip", &"Jog_Fwd_Loop" if absf(velocity.x) > move_speed * 0.65 else &"Walk_Loop")
		CombatState.JUMP:
			animation_controller.call("play_clip", &"Jump_Start")
		CombatState.FALL:
			animation_controller.call("play_clip", &"Jump_Loop")
		CombatState.DODGE:
			animation_controller.call("play_clip", &"Roll")
		CombatState.ATTACK:
			animation_controller.call("play_clip", &"Sword_Attack")
		CombatState.HITSTUN:
			animation_controller.call("play_clip", &"Hit_Chest")
		CombatState.DEAD:
			animation_controller.call("play_clip", &"Death01")

func _update_movement(delta: float) -> void:
	# Read the action map here so both physical keys and virtual touch buttons
	# use the exact same dodge path.
	if Input.is_action_just_pressed("dodge"):
		dodge()
		if state == CombatState.DODGE:
			return

	var direction := Input.get_axis("move_left", "move_right")
	if absf(direction) > 0.01:
		facing = signf(direction)
		visual.rotation.y = 0.0 if facing > 0.0 else PI
		velocity.x = direction * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 8.0 * delta)

	# Keep airborne states stable; do not overwrite JUMP with IDLE/MOVE
	# during the rising part of the jump.
	if is_on_floor():
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity
			state = CombatState.JUMP
		elif absf(direction) > 0.01:
			state = CombatState.MOVE
		else:
			state = CombatState.IDLE
	else:
		state = CombatState.JUMP if velocity.y > 0.0 else CombatState.FALL

	if Input.is_action_just_pressed("attack"):
		attack()

func _update_attack(delta: float) -> void:
	attack_phase_timer -= delta
	if attack_phase == 0 and attack_phase_timer <= 0.0:
		attack_hitbox.position = Vector3(facing * 1.05, 0.9, 0.0)
		attack_hitbox.activate(COMBO_DAMAGE[combo_step], self)
		attack_phase = 1
		attack_phase_timer = ATTACK_ACTIVE[combo_step]
	elif attack_phase == 1 and attack_phase_timer <= 0.0:
		attack_hitbox.deactivate()
		attack_phase = 2
		attack_phase_timer = ATTACK_RECOVERY[combo_step]
	elif attack_phase == 2 and attack_phase_timer <= 0.0:
		if queued_combo and combo_step < COMBO_DAMAGE.size() - 1:
			combo_step += 1
			queued_combo = false
			combo_window = 0.85
			combo_changed.emit(combo_step + 1)
			_begin_attack_phase()
		else:
			queued_combo = false
			state = CombatState.IDLE
			if combo_window <= 0.0:
				combo_step = 0

func _begin_attack_phase() -> void:
	attack_phase = 0
	attack_phase_timer = ATTACK_STARTUP[combo_step]
	attack_cooldown = ATTACK_STARTUP[combo_step] + ATTACK_ACTIVE[combo_step] + ATTACK_RECOVERY[combo_step]

func attack() -> void:
	if state == CombatState.DEAD or state == CombatState.DODGE or state == CombatState.HITSTUN:
		return
	if state == CombatState.ATTACK:
		if combo_step < COMBO_DAMAGE.size() - 1 and combo_window > 0.0:
			queued_combo = true
		return
	if attack_cooldown > 0.0:
		return
	if combo_window <= 0.0:
		combo_step = 0
	queued_combo = false
	state = CombatState.ATTACK
	combo_window = 0.85
	combo_changed.emit(combo_step + 1)
	_begin_attack_phase()

func dodge() -> void:
	if state in [CombatState.DEAD, CombatState.DODGE, CombatState.HITSTUN, CombatState.ATTACK]:
		return
	state = CombatState.DODGE
	dodge_timer = 0.22
	invulnerable_timer = 0.28
	attack_hitbox.deactivate()

func take_damage(amount: int) -> void:
	if invulnerable_timer > 0.0 or health <= 0:
		return
	health = maxi(0, health - amount)
	health_changed.emit(health)
	attack_hitbox.deactivate()
	if health == 0:
		state = CombatState.DEAD
		defeated.emit()
		return
	state = CombatState.HITSTUN
	hitstun_timer = hitstun_duration
