extends Slider
class_name AudioSlider

@export var label: Label;
@export var bus_name: String = "Master"
var bus_index: int = -1

func _ready() -> void:
	bus_index = AudioServer.get_bus_index(bus_name)
	
	var new_value = round(AudioServer.get_bus_volume_linear(bus_index) * 50)
	
	if(label):
		label.text = str(int(new_value))+"%"
	
	set_value_no_signal(new_value)

func _value_changed(new_value: float) -> void:
	if bus_index == -1:
		return
	
	if(label):
		label.text = str(int(new_value))+"%"

	AudioServer.set_bus_volume_linear(bus_index, new_value / 50)
