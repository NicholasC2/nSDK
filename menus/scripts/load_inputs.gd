class_name LoadInputs
extends Control

@export var inputs: Container
@export var PROFILE: nInputProfile = preload("res://controls/profile.tres")

func _ready() -> void:
	PROFILE.load_user_map()
	
	for category in PROFILE.categories:
		var container := FoldableContainer.new()
		container.title = category.display_name
		container.folded = true

		var vbox := VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		for action in category.actions:
			var hbox := HBoxContainer.new()
			hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL

			var label := Label.new()
			label.text = action.display_name
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hbox.add_child(label)

			for input in action.inputs:
				hbox.add_child(_build_input_button(input))

			var button := Button.new()
			button.text = "+"
			hbox.add_child(button)

			vbox.add_child(hbox)

		container.add_child(vbox)
		inputs.add_child(container)

func _build_input_button(input: nInputEvent) -> Control:
	return nInputEventDisplay.new(input)
