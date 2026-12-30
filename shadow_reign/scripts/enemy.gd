extends CharacterBody3D
class_name ShadowEnemy

signal died
signal health_changed(value: int)

const HitboxScript = preload("res://scripts/combat/combat_hitbox.gd")
const HurtboxScript = preload("res://scripts/combat/combat_hurtbox.gd")
const AnimationControllerScript = preload("res://scripts/animation/character_animation_controller.gd")

enum AIState { IDLE, CHASE, TELEGRAPH, ATTACK, RECOVERY, HITSTUN, DEAD }

@export var max_health := 60
@export var chase_speed := 2.4
@export var attack_range := 1.25
@export var attack_damage := 10
@export var telegraph_duration := 0.42
@export var recovery_duration := 0.55

var health := 60
var gravity := 22.0
var state := AIState.IDLE
var state_timer := 0.0
var attack_cooldown := 0.45
var hit_flash_timer := 0.0
var facing := -1.0
var body_material: StandardMaterial3D
var player: Node3D
var attack_hitbox: Area3D
var animation_controller: Node
var enemy_visual: Node3D

func _ready() -> void:
	health = max_health
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.48
	shape.height = 1.7
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)

	var mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.48
	capsule.height = 1.7
	mesh.mesh = capsule
	mesh.position.y = 0.85
	body_material = StandardMaterial3D.new()
	body_material.albedo_color = Color("7b2638")
	body_material.metallic = 0.25
	body_material.emission_enabled = true
	body_material.emission = Color("4a1020")
	body_material.emission_energy_multiplier = 0.35
	mesh.material_override = body_material
	add_child(mesh)

	# Optional licensed Quaternius enemy model; retain capsule fallback for CI.
	var enemy_model_path := "res://assets/characters/Orc_Male.glb"
	if ResourceLoader.exists(enemy_model_path):
		var enemy_scene := load(enemy_model_path) as PackedScene
		if enemy_scene != null:
			var enemy_model := enemy_scene.instantiate() as Node3D
			if enemy_model != null:
				enemy_model.name = "HollowGuard_Quaternius"
				enemy_visual = enemy_model
				add_child(enemy_model)
				animation_controller = AnimationControllerScript.new()
				animation_controller.name = "CharacterAnimationController"
				enemy_model.add_child(animation_controller)
				animation_controller.call("configure", enemy_model, "res://assets/animations/player/movement/UAL1_Standard.glb")
				mesh.visible = false

	var hurtbox := HurtboxScript.new()
	hurtbox.name = "Hurtbox"
	add_child(hurtbox)
	attack_hitbox = HitboxScript.new()
	attack_hitbox.name = "AttackHitbox"
	add_child(attack_hitbox)

func _physics_process(delta: float) -> void:
	if state == AIState.DEAD:
		_update_animation()
		state_timer -= delta
		if state_timer <= 0.0:
			queue_free()
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	state_timer = maxf(0.0, state_timer - delta)
	hit_flash_timer = maxf(0.0, hit_flash_timer - delta)
	if hit_flash_timer <= 0.0:
		body_material.emission_energy_multiplier = 0.35

	match state:
		AIState.IDLE, AIState.CHASE:
			_update_pursuit()
		AIState.TELEGRAPH:
			velocity.x = move_toward(velocity.x, 0.0, 28.0 * delta)
			body_material.emission_energy_multiplier = 1.2 + absf(sin(Time.get_ticks_msec() * 0.018)) * 1.0
			if state_timer <= 0.0:
				_start_attack()
		AIState.ATTACK:
			velocity.x = 0.0
			if state_timer <= 0.0:
				attack_hitbox.deactivate()
				state = AIState.RECOVERY
				state_timer = recovery_duration
		AIState.RECOVERY:
			velocity.x = move_toward(velocity.x, 0.0, 20.0 * delta)
			if state_timer <= 0.0:
				state = AIState.CHASE
				attack_cooldown = 0.28
		AIState.HITSTUN:
			velocity.x = move_toward(velocity.x, 0.0, 20.0 * delta)
			if state_timer <= 0.0:
				state = AIState.CHASE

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
		AIState.IDLE, AIState.RECOVERY:
			animation_controller.call("play_clip", &"Idle_Loop")
		AIState.CHASE:
			animation_controller.call("play_clip", &"Jog_Fwd_Loop")
		AIState.TELEGRAPH:
			animation_controller.call("play_clip", &"Sword_Idle")
		AIState.ATTACK:
			animation_controller.call("play_clip", &"Sword_Attack", 0.08, true)
		AIState.HITSTUN:
			animation_controller.call("play_clip", &"Hit_Chest")
		AIState.DEAD:
			animation_controller.call("play_clip", &"Death01")

func _update_pursuit() -> void:
	if not is_instance_valid(player):
		state = AIState.IDLE
		velocity.x = move_toward(velocity.x, 0.0, 8.0)
		return
	var dx := player.global_position.x - global_position.x
	if absf(dx) > 0.01:
		facing = signf(dx)
		if is_instance_valid(enemy_visual):
			enemy_visual.rotation.y = 0.0 if facing > 0.0 else PI
	if absf(dx) > attack_range:
		state = AIState.CHASE
		velocity.x = facing * chase_speed
	else:
		velocity.x = 0.0
		if attack_cooldown <= 0.0:
			state = AIState.TELEGRAPH
			state_timer = telegraph_duration
			body_material.emission_energy_multiplier = 1.5
		else:
			state = AIState.IDLE

func _start_attack() -> void:
	if not is_instance_valid(player):
		state = AIState.CHASE
		return
	var dx := player.global_position.x - global_position.x
	if absf(dx) > attack_range + 0.35:
		state = AIState.CHASE
		return
	facing = signf(dx) if not is_zero_approx(dx) else facing
	attack_hitbox.position = Vector3(facing * 1.0, 0.85, 0.0)
	attack_hitbox.activate(attack_damage, self)
	attack_cooldown = 1.15
	state = AIState.ATTACK
	state_timer = 0.16
	body_material.emission_energy_multiplier = 2.2

func take_damage(amount: int) -> void:
	if health <= 0 or state == AIState.DEAD:
		return
	health = maxi(0, health - amount)
	health_changed.emit(health)
	attack_hitbox.deactivate()
	hit_flash_timer = 0.12
	body_material.emission_energy_multiplier = 2.0
	if health == 0:
		state = AIState.DEAD
		state_timer = 1.15
		attack_hitbox.deactivate()
		died.emit()
		return
	state = AIState.HITSTUN
	state_timer = 0.18
	velocity.x = -facing * 1.8
