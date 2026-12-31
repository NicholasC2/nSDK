extends Pickup
class_name PickupTool

var original_collision_layer: float = 0
var is_equipped: bool = false

func update(player: PlayerMovement, delta: float) -> void:
	pass

func on_targeted(properties: Dictionary):
	var player: PlayerMovement = properties.player
	
	if player.input_handler.get_action_value(player.EQUIP_ACTION).length() > 0.5:
		player.equip_tool(self)

func action() -> void:
	pass

func screw_in() -> void:
	pass

func screw_out() -> void:
	pass

func equip() -> void:
	is_equipped = true
	freeze = true
	original_collision_layer = collision_layer
	collision_layer = 0

func unequip() -> void:
	is_equipped = false
	freeze = false
	collision_layer = original_collision_layer
