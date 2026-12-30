extends CharacterBody3D
class_name ShadowPlayer

signal health_changed(value: int)
signal defeated
signal combo_changed(value: int)

@export var move_speed := 7.0
@export var jump_velocity := 8.5
@export var dodge_speed := 13.0
@export var max_health := 100
var health := 100
var gravity := 22.0
var facing := 1.0
var attack_cooldown := 0.0
var combo_window := 0.0
var combo_step := 0
var dodge_timer := 0.0
var invulnerable_timer := 0.0
var visual: Node3D

const COMBO_DAMAGE := [20, 25, 35]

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

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	combo_window = maxf(0.0, combo_window - delta)
	if combo_window <= 0.0 and attack_cooldown <= 0.0:
		combo_step = 0
	dodge_timer = maxf(0.0, dodge_timer - delta)
	invulnerable_timer = maxf(0.0, invulnerable_timer - delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	var direction := Input.get_axis("move_left", "move_right")
	if absf(direction) > 0.01:
		facing = signf(direction)
		visual.rotation.y = 0.0 if facing > 0.0 else PI
	if dodge_timer > 0.0:
		velocity.x = facing * dodge_speed
	else:
		velocity.x = direction * move_speed
	velocity.z = 0.0
	move_and_slide()
	if Input.is_action_just_pressed("attack"):
		attack()

func attack() -> void:
	if attack_cooldown > 0.0:
		return
	if combo_window <= 0.0:
		combo_step = 0
	else:
		combo_step = (combo_step + 1) % COMBO_DAMAGE.size()
	var damage: int = COMBO_DAMAGE[combo_step]
	attack_cooldown = 0.28
	combo_window = 0.85
	combo_changed.emit(combo_step + 1)
	var game := get_tree().get_first_node_in_group("game_controller")
	if game:
		game.player_attack(global_position + Vector3(facing * 1.15, 0.9, 0), damage)

func dodge() -> void:
	if dodge_timer <= 0.0:
		dodge_timer = 0.22
		invulnerable_timer = 0.28

func take_damage(amount: int) -> void:
	if invulnerable_timer > 0.0 or health <= 0:
		return
	health = maxi(0, health - amount)
	health_changed.emit(health)
	if health == 0:
		defeated.emit()
