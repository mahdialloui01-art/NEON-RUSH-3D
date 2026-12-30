extends CharacterBody3D
class_name ShadowEnemy

signal died

var health := 60
var speed := 2.4
var attack_timer := 0.0
var gravity := 22.0
var player: Node3D

func _ready() -> void:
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
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("7b2638")
	mat.metallic = 0.25
	mesh.material_override = mat
	add_child(mesh)

func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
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
	health -= amount
	if health <= 0:
		died.emit()
		queue_free()
