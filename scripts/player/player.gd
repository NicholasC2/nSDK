extends CharacterBody3D
class_name PlayerMovement

@export var collision_shape: CollisionShape3D
@export var camera: Camera3D
@export var raycast: RayCast3D
@export var profile: nInputProfile = preload("res://controls/profile.tres")

@export_group("Equip")
@export var equip_tool_node: Node3D
@export var equip_tool_camera: Camera3D
var equiped_tool: Tool

@export_group("Pickup")
@export var line_mesh: MeshInstance3D
@export var line_color: Color

var immediate_mesh: ImmediateMesh
var holding: Node3D
var holding_position: Vector3
var grab_start_position: Vector3
var grab_start_distance: float

var line_material := StandardMaterial3D.new()
var line_mesh_data := ImmediateMesh.new()

@export_group("Crosshair")
@export var crosshair_object: TextureRect
@export var default: Texture2D
@export var pickup: Texture2D
@export var tool: Texture2D

@export_group("Settings")
@export var strength := 50.0
@export var hold_distance := 3.0
@export var look_sensitivity := 1.0
@export var jump_velocity := 4.5
@export var speed := 3.0
@export var run_multiplier := 2.0
@export var crouch_multiplier := 0.4
@export var gravity := 9.8

enum CrouchState {
	STANDING,
	CROUCHING,
	PRONE
}

const CROUCH_HEIGHT := {
	CrouchState.STANDING: 2.0,
	CrouchState.CROUCHING: 1.2,
	CrouchState.PRONE: 0.5
}

const LOOK_ACTION := &"player_look"
const JUMP_ACTION := &"player_jump"
const CROUCH_ACTION := &"player_crouch"
const RUN_ACTION := &"player_run"
const MOVE_ACTION := &"player_move"
const PICKUP_ACTION := &"player_pickup"
const EQUIP_ACTION := &"player_equip"

const MOVE_RIGHT := &"player_move_right"
const MOVE_LEFT := &"player_move_left"
const MOVE_FORWARD := &"player_move_forward"
const MOVE_BACK := &"player_move_back"

var crouch_state := CrouchState.STANDING
var running := false
var crouch_tween: Tween

func _ready() -> void:
	line_mesh.mesh = line_mesh_data
	line_mesh.top_level = true
	line_mesh.global_position = Vector3.ZERO

	line_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	line_material.vertex_color_use_as_albedo = true
	line_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line_material.cull_mode = BaseMaterial3D.CULL_DISABLED

	line_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	floor_snap_length = 0.3
	
	collision_shape.shape = collision_shape.shape.duplicate()

	var look := profile.get_action(LOOK_ACTION)
	var jump := profile.get_action(JUMP_ACTION)
	var crouch := profile.get_action(CROUCH_ACTION)
	var equip := profile.get_action(EQUIP_ACTION)

	if look:
		look.value_changed.connect(_on_look)

	if jump:
		jump.value_changed.connect(_on_jump)

	if crouch:
		crouch.value_changed.connect(_on_crouch)
	
	if equip:
		equip.value_changed.connect(_on_equip)


func _exit_tree() -> void:
	var look := profile.get_action(LOOK_ACTION)
	var jump := profile.get_action(JUMP_ACTION)
	var crouch := profile.get_action(CROUCH_ACTION)
	var equip := profile.get_action(EQUIP_ACTION)

	if look and look.value_changed.is_connected(_on_look):
		look.value_changed.disconnect(_on_look)

	if jump and jump.value_changed.is_connected(_on_jump):
		jump.value_changed.disconnect(_on_jump)

	if crouch and crouch.value_changed.is_connected(_on_crouch):
		crouch.value_changed.disconnect(_on_crouch)
	
	if equip and equip.value_changed.is_connected(_on_equip):
		equip.value_changed.disconnect(_on_equip)

func draw_grab_line(start: Vector3, end: Vector3) -> void:
	line_mesh_data.clear_surfaces()

	var ratio := clampf(
		start.distance_to(end) / hold_distance,
		0.0,
		1.0
	)

	line_color.a = lerpf(1.0, 0.0, ratio)

	line_mesh_data.surface_begin(Mesh.PRIMITIVE_LINES, line_material)
	line_mesh_data.surface_set_color(line_color)

	line_mesh_data.surface_add_vertex(start)
	line_mesh_data.surface_add_vertex(end)

	line_mesh_data.surface_end()

func _input(event: InputEvent) -> void:
	if not PauseMenu.paused:
		profile.input_handler(event)


func _process(delta: float) -> void:
	equip_tool_camera.transform = camera.transform
	
	Input.mouse_mode = (
		Input.MOUSE_MODE_VISIBLE
		if PauseMenu.paused
		else Input.MOUSE_MODE_CAPTURED
	)
	
	if PauseMenu.paused:
		return
	
	_on_look(profile.get_action_value(LOOK_ACTION), delta)

func _physics_process(delta: float) -> void:
	if PauseMenu.paused:
		return
	crosshair_object.texture = default

	if raycast.is_colliding():
		var object := raycast.get_collider()

		if (object.is_in_group("pickups") and object is RigidBody3D) or object is Tool:
			if object is Tool:
				crosshair_object.texture = tool
			else:
				crosshair_object.texture = pickup

			if (
				profile.get_action_value(PICKUP_ACTION).length() > 0.5
				and holding == null
				and not object.freeze
			):
				holding = object
				holding_position = holding.to_local(
					raycast.get_collision_point()
				)

				grab_start_distance = global_position.distance_to(
					raycast.get_collision_point()
				)

	if equiped_tool is Tool:
		equiped_tool.update(self, delta)

	if profile.get_action_value(PICKUP_ACTION).length() <= 0.5:
		holding = null

	if holding != null and is_instance_valid(holding):
		var target_position = camera.to_global(
			Vector3(0, 0, -grab_start_distance)
		)
		var current_position = holding.to_global(holding_position)

		var force_distance = target_position - current_position
		var force_offset = current_position - holding.global_position

		var current_distance = global_position.distance_to(
			current_position
		)

		if current_distance > grab_start_distance + hold_distance:
			holding = null
		else:
			var mass_ratio = holding.mass / strength

			var difficulty = 1.0 / (1.0 + pow(mass_ratio, 3.0) * 2.0)

			var spring_strength = 100.0 * holding.mass * difficulty

			var grab_direction := force_distance.normalized()

			var velocity_along_grab = holding.linear_velocity.dot(grab_direction)

			var damping = 4.0 * holding.mass * difficulty

			var spring_force = force_distance * spring_strength
			var damping_force = -grab_direction * velocity_along_grab * damping

			var final_force = spring_force + damping_force

			var max_force := strength * 9.8
			final_force = final_force.limit_length(max_force)

			holding.apply_force(final_force, force_offset)

			draw_grab_line(
				target_position,
				current_position
			)
	else:
		holding = null
		line_mesh_data.clear_surfaces()
	
	if not is_on_floor():
		velocity.y -= gravity * delta

	var move_input := Vector2(
		profile.get_action_value(MOVE_RIGHT).length()
			- profile.get_action_value(MOVE_LEFT).length(),
		profile.get_action_value(MOVE_BACK).length()
			- profile.get_action_value(MOVE_FORWARD).length()
	)

	move_input += profile.get_action_value(MOVE_ACTION)
	move_input = move_input.limit_length(1.0)

	if profile.get_action_value(RUN_ACTION).length() > 0.5:
		running = true
	
	if move_input.length_squared() < 0.2:
		running = false

	var calculated_speed := speed

	if running:
		calculated_speed *= run_multiplier

	if crouch_state != CrouchState.STANDING:
		calculated_speed *= crouch_multiplier

	var direction := transform.basis * Vector3(
		move_input.x,
		0.0,
		move_input.y
	)

	velocity.x = direction.x * calculated_speed
	velocity.z = direction.z * calculated_speed

	move_and_slide()

func _on_equip(value: Vector2) -> void:
	if value.length() <= 0.5:
		return

	if equiped_tool is Tool:
		equiped_tool.__unequip_internal()
		
		for child in equip_tool_node.get_children():
			child.queue_free()
		
		if not equiped_tool.frozen:
			equiped_tool.global_position = raycast.to_global(
				raycast.target_position
			) if not raycast.is_colliding() else raycast.get_collision_point()
			
			if raycast.is_colliding():
				var lowest_point := INF

				for child in equiped_tool.find_children("*", "CollisionShape3D", true, false):
					var collision := child as CollisionShape3D
					var aabb := collision.shape.get_debug_mesh().get_aabb()
					var world_aabb := collision.global_transform * aabb

					lowest_point = min(lowest_point, world_aabb.position.y)

				for child in equiped_tool.find_children("*", "CollisionPolygon3D", true, false):
					var polygon := child as CollisionPolygon3D

					for point in polygon.polygon:
						var world_point := polygon.to_global(Vector3(point.x, point.y, 0))
						lowest_point = min(lowest_point, world_point.y)

				if lowest_point != INF:
					equiped_tool.global_position.y -= lowest_point

	if raycast.is_colliding():
		var object := raycast.get_collider()

		if object is Tool and object != equiped_tool:
			equiped_tool = object
			
			if equiped_tool.model:
				var new_model = equiped_tool.model.duplicate()
				
				new_model.transform = Transform3D.IDENTITY
				new_model.visible = true
				equip_tool_node.add_child(new_model)
				
				if equip_tool_node.has_method("update_render_layer"):
					equip_tool_node.update_render_layer()
			
			equiped_tool.__equip_internal()
		else:
			equiped_tool = null
	else:
		equiped_tool = null

func _on_look(value: Vector2, delta: float = 1.0) -> void:
	rotate_y(-value.x * look_sensitivity * 2.0 * delta)

	camera.rotate_x(-value.y * look_sensitivity * 2.0 * delta)
	camera.rotation.x = clampf(camera.rotation.x, -PI / 2.0, PI / 2.0)

func _on_jump(value: Vector2) -> void:
	if not is_on_floor() or PauseMenu.paused:
		return
	
	if value.length() <= 0.5:
		return

	velocity.y = jump_velocity
	crouch_state = CrouchState.PRONE
	
	_on_crouch(Vector2(1,0))


func _on_crouch(value: Vector2) -> void:
	if PauseMenu.paused:
		return
	
	if value.length() <= 0.5:
		return
	
	running = false

	match crouch_state:
		CrouchState.STANDING:
			crouch_state = CrouchState.CROUCHING
		CrouchState.CROUCHING:
			crouch_state = CrouchState.PRONE
		CrouchState.PRONE:
			crouch_state = CrouchState.STANDING

	if crouch_tween and crouch_tween.is_running():
		crouch_tween.kill()

	crouch_tween = create_tween()
	crouch_tween.set_trans(Tween.TRANS_SINE)
	crouch_tween.set_ease(Tween.EASE_IN_OUT)
	crouch_tween.tween_property(
		collision_shape.shape,
		"height",
		CROUCH_HEIGHT[crouch_state],
		0.15
	)
	
	crouch_tween.tween_property(
		camera,
		"position:y",
		CROUCH_HEIGHT[crouch_state] / 10 / 3,
		0.15
	)
	
