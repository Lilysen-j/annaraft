extends CanvasLayer
@export var blurRect:ColorRect
@export var container:Container
func _ready() -> void:
	GlobalUI.showed_menu.connect(on_open_pause_menu)
	GlobalUI.closed_menu.connect(on_close_pause_menu)
func on_open_pause_menu() -> void:
	self.show()
	var blurtween = blurRect.create_tween()
	
	blurtween.tween_property(blurRect,"modulate",Color(0.389, 0.389, 0.389, 0.576),2)

func _on_continue_button_pressed() -> void:
	GlobalUI.closed_menu.emit()
	container.hide()

func _on_options_button_pressed() -> void:
	pass # Replace with function body.


func _on_return_menu_button_pressed() -> void:
	GlobalUI.closed_menu.emit()
	get_tree().change_scene_to_file("res://menu.tscn")
	


func _on_return_os_button_pressed() -> void:
	GlobalUI.closed_menu.emit()
	get_tree().quit()
	
func on_close_pause_menu() -> void:
	var blurtween = blurRect.create_tween()
	blurtween.tween_property(blurRect,"modulate",Color(0.388, 0.388, 0.388, 0.0),2)
	self.hide()
	get_tree().paused = false
