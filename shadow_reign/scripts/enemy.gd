extends CharacterBody3D
class_name ShadowEnemy

signal died
signal health_changed(value: int)

@export var max_health := 60
var health := 60
var speed := 2.4
var attack_timer := 0.0
var gravity := 22.0
var hit_flash_timer := 0.0
var body_material: StandardMaterial3D
var player: Node3D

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

func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	hit_flash_timer = maxf(0.0, hit_flash_timer - delta)
	if hit_flash_timer <= 0.0:
		body_material.emission_energy_multiplier = 0.35
	if not is_instance_valid(player):
		velocity.x = move_toward(velocity.x, 0.0, speed)
	else:
		var dx := player.global_position.x - global_position.x
		if absf(dx) > 1.15:
			velocity.x = signf(dx) * speed
		else:
			velocity.x = 0.0
			if attack_timer <= 0.0:
				attack_timer = 1.1
				if player.has_method("take_damage"):
					player.take_damage(10)
	if not is_on_floor():
		velocity.y -= gravity * delta
	move_and_slide()

func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(0, health - amount)
	health_changed.emit(health)
	hit_flash_timer = 0.12
	body_material.emission_energy_multiplier = 2.0
	if health == 0:
		died.emit()
		queue_free()
