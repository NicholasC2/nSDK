extends CanvasLayer
class_name PauseMenu

static var paused: bool = false

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		pause(not paused)

func pause(value: bool):
	paused = value
	get_tree().paused = value

	if paused:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		show()
	else:
		hide()

func _on_resume_pressed():
	pause(false)
