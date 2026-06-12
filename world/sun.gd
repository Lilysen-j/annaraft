extends DirectionalLight3D

func _on_tick_timer_timeout() -> void:
	rotate_x(deg_to_rad(0.6))
