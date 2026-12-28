class_name SceneLoader
extends Node

static var scene_path: String

static func load_scene(path: String) -> void:
	scene_path = path
	ResourceLoader.load_threaded_request(scene_path)

	var tree := Engine.get_main_loop() as SceneTree
	tree.change_scene_to_file("res://addons/nSDK/menus/loading.tscn")
