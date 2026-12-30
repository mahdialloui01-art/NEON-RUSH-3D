extends Area3D
## Damage receiver attached to an actor. The actor owns health and reactions.

func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	monitorable = true

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.43
	shape.height = 1.7
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)

func apply_damage(amount: int, _source: Node3D = null) -> void:
	var actor := get_parent()
	if is_instance_valid(actor) and actor.has_method("take_damage"):
		actor.take_damage(amount)
