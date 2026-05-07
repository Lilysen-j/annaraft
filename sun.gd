extends DirectionalLight3D

func _process(delta):
	# Rotates the sun slowly. 0.1 is the speed.
	rotate_x(deg_to_rad(0.1 * delta))
	rotate_y(deg_to_rad(0.1 * delta))
