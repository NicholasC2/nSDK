class_name Crosshair
extends RayCast3D

static var looking_at = null;

func _process(_delta):
	if is_colliding():
		looking_at = get_collider()
