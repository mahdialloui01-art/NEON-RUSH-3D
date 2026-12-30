extends Node
class_name CharacterAnimationController
## Copies named clips from a GLB animation pack onto a character with a matching skeleton hierarchy.
## The Standard pack is in-place; gameplay code remains responsible for CharacterBody3D movement.

var animation_player: AnimationPlayer
var target_root: Node3D
var current_clip: StringName = &""

func configure(character_root: Node3D, animation_source_path: String) -> bool:
	target_root = character_root
	var packed := load(animation_source_path) as PackedScene
	if packed == null:
		push_warning("Animation source could not be loaded: %s" % animation_source_path)
		return false

	var source_instance := packed.instantiate()
	var source_player := _find_animation_player(source_instance)
	if source_player == null:
		push_warning("No AnimationPlayer found in animation source: %s" % animation_source_path)
		source_instance.free()
		return false

	var merged_library := AnimationLibrary.new()
	var clip_count := 0
	for library_name in source_player.get_animation_library_list():
		var source_library := source_player.get_animation_library(library_name)
		if source_library == null:
			continue
		for clip_name in source_library.get_animation_list():
			var source_animation := source_library.get_animation(clip_name)
			if source_animation == null:
				continue
			var destination_name: StringName = clip_name
			if merged_library.has_animation(destination_name):
				destination_name = StringName("%s_%s" % [library_name, clip_name])
			var add_result := merged_library.add_animation(destination_name, source_animation.duplicate(true))
			if add_result == OK:
				clip_count += 1

	source_instance.free()
	if clip_count == 0:
		push_warning("Animation source contains no importable clips: %s" % animation_source_path)
		return false

	animation_player = AnimationPlayer.new()
	animation_player.name = "RuntimeAnimationPlayer"
	animation_player.root_node = NodePath("..")
	target_root.add_child(animation_player)
	var library_result := animation_player.add_animation_library("", merged_library)
	if library_result != OK:
		push_warning("Could not attach animation library. Error: %s" % library_result)
		animation_player.queue_free()
		animation_player = null
		return false

	_validate_track_targets()
	return true

func play_clip(requested_name: StringName, blend_time: float = 0.12, restart: bool = false) -> void:
	if not is_instance_valid(animation_player):
		return
	var resolved_name := _resolve_clip_name(requested_name)
	if resolved_name == &"":
		return
	if resolved_name == current_clip and not restart:
		return
	current_clip = resolved_name
	animation_player.play(resolved_name, blend_time, 1.0, restart)

func stop() -> void:
	if is_instance_valid(animation_player):
		animation_player.stop()
	current_clip = &""

func has_clip(requested_name: StringName) -> bool:
	return _resolve_clip_name(requested_name) != &""

func _resolve_clip_name(requested_name: StringName) -> StringName:
	if not is_instance_valid(animation_player):
		return &""
	if animation_player.has_animation(requested_name):
		return requested_name
	var requested_text := String(requested_name)
	for available_name in animation_player.get_animation_list():
		var available_text := String(available_name)
		if available_text.ends_with("/" + requested_text) or available_text.ends_with("_" + requested_text):
			return available_name
	return &""

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _validate_track_targets() -> void:
	if not is_instance_valid(animation_player) or target_root == null:
		return
	var checked := 0
	var unresolved := 0
	for clip_name in animation_player.get_animation_list():
		var animation := animation_player.get_animation(clip_name)
		if animation == null:
			continue
		for track_index in animation.get_track_count():
			var track_path := animation.track_get_path(track_index)
			var node_path := track_path.get_concatenated_names()
			if node_path.is_empty() or node_path == ".":
				continue
			checked += 1
			if target_root.get_node_or_null(NodePath(node_path)) == null:
				unresolved += 1
	if unresolved > 0:
		push_warning("Animation track path check: %d/%d node paths did not resolve under %s. Verify imported GLB hierarchy." % [unresolved, checked, target_root.name])
	else:
		print("Animation track path check passed: %d paths on %s." % [checked, target_root.name])
