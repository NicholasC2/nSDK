class_name SaveManager
extends Node

static func load_save(save: Save) -> void:
	var current_level = await SceneLoader.load_scene("res://level.tscn") as Level

	if current_level == null:
		push_error("Failed to load level")
		return

	current_level.player_data = save.player_data
	current_level.time = save.time

	var instance = save.save.instantiate()
	current_level.add_child(instance)
