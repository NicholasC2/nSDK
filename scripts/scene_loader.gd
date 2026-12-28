class_name SceneLoader
extends Node

static var scene_path: String
static var progress: float = 0.0
static var is_loading: bool = false

const LOADING_SCREEN := "res://addons/nSDK/menus/loading.tscn"
const MAIN_MENU := "res://menus/main_menu.tscn"


static func load_scene(path: String) -> Node:
	if is_loading:
		push_warning("A scene is already loading")
		return null

	var tree := Engine.get_main_loop() as SceneTree

	scene_path = path
	progress = 0.0
	is_loading = true

	var err := ResourceLoader.load_threaded_request(scene_path)

	if err != OK:
		push_error("Thread request failed: " + scene_path)
		is_loading = false
		return null

	tree.change_scene_to_file(LOADING_SCREEN)
	await tree.scene_changed

	while true:
		var progress_array: Array = []

		var status := ResourceLoader.load_threaded_get_status(
			scene_path,
			progress_array
		)

		if not progress_array.is_empty():
			progress = progress_array[0] * 100.0

		if status == ResourceLoader.THREAD_LOAD_LOADED:
			break

		if status != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			push_error("Failed to load: " + scene_path)
			await _return_to_menu(tree)
			return null

		await tree.process_frame

	var packed_scene := ResourceLoader.load_threaded_get(scene_path) as PackedScene

	if packed_scene == null:
		push_error("Invalid PackedScene: " + scene_path)
		await _return_to_menu(tree)
		return null

	tree.change_scene_to_packed(packed_scene)
	await tree.scene_changed

	progress = 100.0
	is_loading = false

	return tree.current_scene


static func _return_to_menu(tree: SceneTree) -> void:
	tree.change_scene_to_file(MAIN_MENU)
	await tree.scene_changed

	progress = 0.0
	is_loading = false
