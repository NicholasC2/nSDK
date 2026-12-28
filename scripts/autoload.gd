@tool
extends EditorPlugin

const AUTOLOAD_NAME = "nSDK_scene_loader"

func _enable_plugin():
	add_autoload_singleton(AUTOLOAD_NAME, "res://addons/nSDK/scripts/scene_loader.gd")


func _disable_plugin():
	remove_autoload_singleton(AUTOLOAD_NAME)
