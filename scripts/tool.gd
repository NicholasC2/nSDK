extends RigidBody3D
class_name Tool

func equip() -> void:
	freeze = true
	collision_layer = 0
	collision_mask = 0

func unequip() -> void:
	freeze = false
	collision_layer = 1
	collision_mask = 1
