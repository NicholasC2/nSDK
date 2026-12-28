@tool
extends EditorPlugin

const SCENELOADER_AUTOLOAD_NAME = "nSDK_scene_loader"
const SAVEMANAGER_AUTOLOAD_NAME = "nSDK_save_manager"

func _enable_plugin():
	add_autoload_singleton(SCENELOADER_AUTOLOAD_NAME, "res://addons/nSDK/scripts/scene_loader.gd")
	add_autoload_singleton(SAVEMANAGER_AUTOLOAD_NAME, "res://addons/nSDK/scripts/save/manager.gd")


func _disable_plugin():
	remove_autoload_singleton(SCENELOADER_AUTOLOAD_NAME)
	remove_autoload_singleton(SAVEMANAGER_AUTOLOAD_NAME)
