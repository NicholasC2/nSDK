class_name Save
extends Resource

@export var players: Array[PlayerData] = []
@export var things: PackedScene

func load_save(save: Save) -> void:
	var current_level = await SceneLoader.load_scene("res://level.tscn")

	if current_level == null:
		push_error("Failed to load level")
		return

	var instance = save.things.instantiate()
	current_level.add_child(instance)
