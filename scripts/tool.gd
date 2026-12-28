extends RigidBody3D
class_name Tool

@export var mesh: Mesh
@export var teleport_on_drop: bool = false

var original_collision_layer: int
var original_collision_mask: int

func equip() -> void:
	original_collision_layer = collision_layer
	original_collision_mask = collision_mask
	
	visible = false
	freeze = true
	collision_layer = 0
	collision_mask = 0

func unequip(new_pos: Vector3 = Vector3.INF) -> void:
	visible = true
	freeze = false
	collision_layer = original_collision_layer
	collision_mask = original_collision_mask

	if new_pos != Vector3.INF:
		global_position = new_pos
