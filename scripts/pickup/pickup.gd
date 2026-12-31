extends RigidBody3D
class_name Pickup

var set_crosshair: bool
@export var crosshair_texture: Texture2D = preload("res://addons/nSDK/assets/crosshairs/pickup.png")

func on_ray_hit(properties: Dictionary):
	if not properties.has("hit_pickup"):
		properties.hit_pickup = true
		
		on_targeted(properties)
		
		var player: PlayerMovement = properties.player
		
		player.crosshair_object.texture = crosshair_texture
		
		if player.input_handler.get_action_value(player.PICKUP_ACTION).length() > 0.5 && not player.holding:
			player.holding = self
			player.holding_position = to_local(properties.result.position)
			player.holding_distance = properties.travelled

func on_targeted(properties: Dictionary):
	pass
