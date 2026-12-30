extends RigidBody3D
class_name Tool

@export var profile: nInputProfile = preload("res://controls/profile.tres")

const SCREW_IN_ACTION := &"tool_screw_in"
const SCREW_OUT_ACTION := &"tool_screw_out"
const ACTION_ACTION := &"tool_action"

@export var model: Node3D
@export var frozen: bool = false

var is_equipped: bool = false

func update(player: PlayerMovement, delta: float) -> void:
	pass

func _ready() -> void:
	var screw_in := profile.get_action(SCREW_IN_ACTION)
	var screw_out := profile.get_action(SCREW_OUT_ACTION)
	var action := profile.get_action(ACTION_ACTION)
	
	if screw_in:
		screw_in.value_changed.connect(__screw_in_internal)
	
	if screw_out:
		screw_out.value_changed.connect(__screw_out_internal)
	
	if action:
		action.value_changed.connect(__action_internal)
	
	collision_layer = 2 if frozen else 1 + 2
	freeze = frozen


func _exit_tree() -> void:
	var screw_in := profile.get_action(SCREW_IN_ACTION)
	var screw_out := profile.get_action(SCREW_OUT_ACTION)
	var action := profile.get_action(ACTION_ACTION)

	if screw_in and screw_in.value_changed.is_connected(__screw_in_internal):
		screw_in.value_changed.disconnect(__screw_in_internal)

	if screw_out and screw_out.value_changed.is_connected(__screw_out_internal):
		screw_out.value_changed.disconnect(__screw_out_internal)
	
	if action and action.value_changed.is_connected(__action_internal):
		action.value_changed.disconnect(__action_internal)

func __action_internal(value: Vector2) -> void:
	if not is_equipped:
		return

	action(value)


func __screw_in_internal(value: Vector2) -> void:
	if not is_equipped:
		return

	screw_in(value)


func __screw_out_internal(value: Vector2) -> void:
	if not is_equipped:
		return

	screw_out(value)

func action(value: Vector2) -> void:
	pass


func screw_in(value: Vector2) -> void:
	pass


func screw_out(value: Vector2) -> void:
	pass

func equip() -> void:
	pass

func unequip() -> void:
	pass

func __equip_internal() -> void:
	is_equipped = true
	visible = false
	freeze = true
	collision_layer = 0
	
	equip()

func __unequip_internal() -> void:
	is_equipped = false
	visible = true
	freeze = frozen
	
	if frozen:
		collision_layer = 2
	else:
		collision_layer = 1 + 2
	
	unequip()
