extends CanvasLayer
@onready var blurRect:ColorRect = $BlurRect
@onready var file_dialog:FileDialog = $SaveLoadDialog
enum LoadSaveEnum {save, load} 
var save_load_state:LoadSaveEnum = LoadSaveEnum.save
func _ready() -> void:
	GlobalUI.showed_menu.connect(on_open_pause_menu)
	GlobalUI.closed_menu.connect(on_close_pause_menu)
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_interact") || event.is_action_pressed("move_break") || event.is_action_pressed("open_menu"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
func on_open_pause_menu() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	self.show()
	var blurtween = blurRect.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	blurtween.tween_property(blurRect,"modulate",Color(1.0, 0.801, 0.826, 0.157),0.5)

func _on_continue_button_pressed() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	GlobalUI.closed_menu.emit()

func _on_options_button_pressed() -> void:
	pass # Replace with function body.


func _on_return_menu_button_pressed() -> void:
	GlobalUI.closed_menu.emit()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://menu.tscn")
	


func _on_return_os_button_pressed() -> void:
	GlobalUI.closed_menu.emit()
	get_tree().quit()
	
func on_close_pause_menu() -> void:
	var blurtween = blurRect.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	blurtween.tween_property(blurRect,"modulate",Color(0.388, 0.388, 0.388, 0.0),0.2)
	await blurtween.finished
	self.hide()
	get_tree().paused = false

	


func _on_save_button_pressed() -> void:
	save_load_state = LoadSaveEnum.save
	file_dialog.show()


func _on_load_button_pressed() -> void:
	save_load_state = LoadSaveEnum.load
	file_dialog.show()


func _on_save_load_dialog_canceled() -> void:
	file_dialog.hide()


func _on_save_load_dialog_confirmed() -> void:
	file_dialog.hide()
