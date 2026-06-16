extends CanvasLayer
@export var dialogLabel:RichTextLabel
@export var namelabel:RichTextLabel
func _ready() -> void:
	GlobalUI.start_dialog.connect(start_dialog)

func start_dialog(pName:String,pText:String) -> void:
	show()
	dialogLabel.text = pText
	dialogLabel.visible_characters = 0
	for i in pText.length():
		dialogLabel.visible_characters += i
		await get_tree().process_frame
	namelabel.text = pName
func end_dialog() -> void:
	GlobalUI.end_dialog.emit()
	hide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("open_menu") || event.is_action_pressed("open_inventory"):
		end_dialog()
func _on_close_button_pressed() -> void:
	end_dialog()
