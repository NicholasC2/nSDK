extends RigidBody3D
class_name Tool

@export var mesh: Mesh
@export var teleport_on_drop: bool = false
@export var frozen: bool = false

var original_collision_layer: int
var original_collision_mask: int

func _ready() -> void:
	if frozen:
		collision_layer = 2
		collision_mask = 0
	
	original_collision_layer = collision_layer
	original_collision_mask = collision_mask
	freeze = frozen

func equip() -> void:
	visible = false
	freeze = true
	collision_layer = 0
	collision_mask = 0

func unequip(new_pos: Vector3 = Vector3.INF) -> void:
	visible = true
	freeze = frozen
	collision_layer = original_collision_layer
	collision_mask = original_collision_mask

	if new_pos != Vector3.INF:
		global_position = new_pos
