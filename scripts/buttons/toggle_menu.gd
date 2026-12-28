extends Button
class_name ToggleMenuButton

@export var menu: Control

func _pressed() -> void:
	var tab_container = menu.get_parent()

	if tab_container is TabContainer:
		if tab_container.visible and tab_container.current_tab == menu.get_index():
			tab_container.hide()
		else:
			tab_container.current_tab = menu.get_index()
			tab_container.show()
	else:
		menu.visible = not menu.visible
