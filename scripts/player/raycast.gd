@tool

extends Node3D
class_name PlayerRaycast3D

@export var player: PlayerMovement

@export var ray_distance: float = 3.0:
	set(value):
		ray_distance = value
		update_gizmo()

@export var max_hits: int = 20:
	set(value):
		max_hits = value
		update_gizmo()

var ray_properties: Dictionary = {}

var debug_mesh: ImmediateMesh
var debug_instance: MeshInstance3D
var debug_material: StandardMaterial3D

var first_hit: Dictionary

func _ready() -> void:
	debug_mesh = ImmediateMesh.new()

	debug_instance = MeshInstance3D.new()
	debug_instance.mesh = debug_mesh
	add_child(debug_instance)

	debug_material = StandardMaterial3D.new()
	debug_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	debug_material.albedo_color = Color.GREEN
	debug_material.no_depth_test = true

	update_gizmo()

func update_gizmo() -> void:
	if debug_mesh == null:
		return

	debug_mesh.clear_surfaces()

	debug_mesh.surface_begin(
		Mesh.PRIMITIVE_LINES,
		debug_material
	)

	debug_mesh.surface_add_vertex(Vector3.ZERO)
	debug_mesh.surface_add_vertex(Vector3(0, 0, -ray_distance))

	debug_mesh.surface_end()

func _physics_process(delta: float) -> void:
	player.crosshair_object.texture = player.default_crosshair
	
	var origin = global_position
	var direction = -global_transform.basis.z.normalized()

	var space = get_world_3d().direct_space_state

	var query = PhysicsRayQueryParameters3D.create(
		origin,
		origin + direction * ray_distance
	)
	
	query.collide_with_areas = true
	query.collide_with_bodies = true

	var hit_number = 0
	var excluded = []
	
	first_hit = {}

	ray_properties = {
		"player": player
	}

	while hit_number < max_hits:
		query.exclude = excluded

		var result = space.intersect_ray(query)

		if result.is_empty():
			break

		hit_number += 1

		var hit_position: Vector3 = result.position
		var hit_object = result.collider

		ray_properties.hit_number = hit_number
		ray_properties.result = result
		ray_properties.travelled = origin.distance_to(hit_position)
		
		if hit_number == 0:
			first_hit = ray_properties.duplicate(true)

		if hit_object.has_method("on_ray_hit"):
			hit_object.on_ray_hit(ray_properties)

		excluded.append(hit_object)
