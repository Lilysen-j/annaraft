extends Control


func _on_singleplayer_pressed() -> void:
	get_tree().change_scene_to_file("res://world.tscn")


func _on_goodbye_pressed() -> void:
	get_tree().quit()
