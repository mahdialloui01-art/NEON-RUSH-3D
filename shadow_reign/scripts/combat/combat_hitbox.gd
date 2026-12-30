extends Area3D
## Reusable one-swing hit volume. Damage is applied once per target per activation.

var _damage: int = 0
var _source: Node3D
var _active := false
var _hit_targets: Dictionary = {}

func _ready() -> void:
	collision_layer = 2
	collision_mask = 4
	monitorable = false
	monitoring = false

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.55, 1.45, 2.4)
	collision.shape = shape
	add_child(collision)
	area_entered.connect(_on_area_entered)

func activate(damage: int, source: Node3D) -> void:
	_damage = maxi(0, damage)
	_source = source
	_hit_targets.clear()
	_active = true
	monitoring = true

func deactivate() -> void:
	_active = false
	monitoring = false

func _on_area_entered(area: Area3D) -> void:
	if not _active or _hit_targets.has(area.get_instance_id()):
		return
	if area.has_method("apply_damage"):
		_hit_targets[area.get_instance_id()] = true
		area.apply_damage(_damage, _source)
