extends CanvasLayer

@export var hotbarGui:HBoxContainer
var hotbarSlotGuis:Array[HotbarSlot] = []
@export var displayItemName:Label
func _ready() -> void:
	GlobalUI.showed_inventory.connect(showing_inventory)
	GlobalUI.closed_inventory.connect(closing_inventory)
	GlobalUI.updated_hotbar.connect(update_hotbar)
	for i in 10:
		var hotbarSlotScene = preload("res://player/gui/hotbar_slot.tscn").instantiate()
		hotbarSlotGuis.append(hotbarSlotScene)
		hotbarGui.add_child(hotbarSlotScene)

func showing_inventory(_inventory) -> void:
	hide()
	

func closing_inventory() -> void:
	show()

func update_hotbar(currentSelected:int,inventory) -> void:
	for i in hotbarSlotGuis.size():
		hotbarSlotGuis[i].itemDataStorage = inventory[i]
	change_selected(currentSelected)
func change_selected(selected:int) -> void:
	for i in hotbarSlotGuis.size():
		if selected == i:
			hotbarSlotGuis[i].selected = true
			var showTitleTween = create_tween()
			showTitleTween.tween_property(displayItemName,"modulate",Color.WHITE,0)
			var hideTitleTween = create_tween()
			hideTitleTween.tween_property(displayItemName,"modulate",Color.TRANSPARENT,2)
			hotbarSlotGuis[i].update_slot()
		else:
			hotbarSlotGuis[i].selected = false
			hotbarSlotGuis[i].update_slot()
