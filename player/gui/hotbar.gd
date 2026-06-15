extends CanvasLayer

@export var hotbarGui:HBoxContainer
var hotbarSlotGuis:Array = []
func _ready() -> void:
	for i in 10:
		var hotbarSlotScene = preload("res://player/gui/hotbar_slot.tscn").instantiate()
		hotbarSlotGuis.append(hotbarSlotScene)
		hotbarGui.add_child(hotbarSlotScene)
		
