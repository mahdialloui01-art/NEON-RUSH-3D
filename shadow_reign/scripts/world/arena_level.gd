extends Node3D
## Greybox level module. Replace these blockout meshes with licensed, authored art
## without changing the gameplay scene contract.

func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_architecture()
	_build_lighting()
	_build_camera()

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("090d17")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("71809e")
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)

func _build_ground() -> void:
	var body := StaticBody3D.new()
	body.name = "GroundCollision"
	body.position.y = -0.25
	add_child(body)

	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(26.0, 0.5, 6.0)
	shape_node.shape = shape
	body.add_child(shape_node)

	var floor := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = shape.size
	floor.mesh = mesh
	floor.material_override = _material(Color("171d2a"), 0.82, 0.08)
	body.add_child(floor)

func _build_architecture() -> void:
	# Deterministic blockout layout: no random geometry or runtime art dependency.
	for i in range(8):
		var x := -10.5 + float(i) * 3.0
		var height := [3.8, 2.7, 4.4, 3.1, 4.1, 2.9, 4.5, 3.4][i]
		_add_box("RuinedPier_%02d" % i, Vector3(0.72, height, 0.9),
			Vector3(x, height * 0.5 - 0.22, -2.0), Color("242b3b"))

	_add_box("RearWall", Vector3(25.0, 5.0, 0.65),
		Vector3(0.0, 2.25, -3.25), Color("111827"))
	_add_box("BrokenLintel_Left", Vector3(4.2, 0.55, 0.9),
		Vector3(-8.4, 4.3, -2.5), Color("303345"))
	_add_box("BrokenLintel_Right", Vector3(3.0, 0.45, 0.9),
		Vector3(8.8, 3.8, -2.5), Color("303345"))

	# Distant silhouettes create depth while keeping the combat plane readable.
	for i in range(5):
		var x := -9.0 + float(i) * 4.5
		_add_box("DistantRuins_%02d" % i, Vector3(2.4, 6.5, 0.35),
			Vector3(x, 2.8, -5.0), Color("0d1422"))

func _build_lighting() -> void:
	var key := DirectionalLight3D.new()
	key.name = "MoonKeyLight"
	key.rotation_degrees = Vector3(-42.0, -28.0, 0.0)
	key.light_color = Color("9db8df")
	key.light_energy = 0.72
	key.shadow_enabled = false
	add_child(key)

	for x in [-7.5, 0.0, 7.5]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x, 3.0, -1.2)
		lamp.light_color = Color("2a9dc7")
		lamp.light_energy = 0.48
		lamp.omni_range = 5.0
		lamp.shadow_enabled = false
		add_child(lamp)

func _build_camera() -> void:
	var camera := Camera3D.new()
	camera.name = "GameplayCamera"
	camera.position = Vector3(0.0, 5.0, 16.0)
	camera.rotation_degrees = Vector3(-11.0, 0.0, 0.0)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 13.5
	add_child(camera)
	camera.make_current()

func _add_box(node_name: String, dimensions: Vector3, at: Vector3, tint: Color) -> void:
	var node := MeshInstance3D.new()
	node.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	node.mesh = mesh
	node.position = at
	node.material_override = _material(tint, 0.9, 0.0)
	add_child(node)

func _material(tint: Color, roughness_value: float, metallic_value: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = roughness_value
	mat.metallic = metallic_value
	return mat
