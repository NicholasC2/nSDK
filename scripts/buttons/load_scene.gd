extends Button
class_name LoadSceneButton

@export_file("*.tscn") var scene_path: String;
@export var loading_screen: bool;

func _pressed() -> void:
	get_tree().paused = false;
	PauseMenu.paused = false;
	
	if scene_path.is_empty():
		push_error("No scene assigned!")
		return

	if loading_screen:
		SceneLoader.load_scene(scene_path)
	else:
		get_tree().change_scene_to_file(scene_path)
