extends RigidBody3D
class_name Tool

@export var mesh: Mesh
@export var frozen: bool = false

func update(player: PlayerMovement, delta: float) -> void:
	pass

func _ready() -> void:
	if frozen:
		collision_layer = 2
	
	collision_layer = 1 | 2
	freeze = frozen

func equip() -> void:
	visible = false
	freeze = true
	collision_layer = 0

func unequip(new_pos: Vector3 = Vector3.INF) -> void:
	visible = true
	freeze = frozen
	
	if not frozen:
		collision_layer = 1 | 2

	if new_pos != Vector3.INF:
		global_position = new_pos
