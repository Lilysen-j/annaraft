extends CanvasLayer

@export var hotbarGui:HBoxContainer

func _ready() -> void:
	for i in 10:
		hotbarGui.add_child(preload("res://player/gui/hotbar_slot.tscn").instantiate())
