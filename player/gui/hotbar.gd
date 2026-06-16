extends CanvasLayer

@export var hotbarGui:HBoxContainer
var hotbarSlotGuis:Array[HotbarSlot] = []
@export var displayItemName:Label
@export var hpBar:TextureProgressBar
@export var manaBar:TextureProgressBar
func _ready() -> void:
	GlobalUI.showed_inventory.connect(showing_inventory)
	GlobalUI.closed_inventory.connect(closing_inventory)
	GlobalUI.updated_hotbar.connect(update_hotbar)
	GlobalUI.changed_hp.connect(set_hp_to_bar)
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
		hotbarSlotGuis[i].update_slot()
		if hotbarSlotGuis[i].itemDataStorage.data == null || hotbarSlotGuis[i].itemDataStorage.data.name == "":
			hotbarSlotGuis[i].itemDataStorage.data.texture = null
		else:
			hotbarSlotGuis[i].itemDataStorage.data.texture = hotbarSlotGuis[i].itemDataStorage.data.texture
		if selected == i:
			hotbarSlotGuis[i].selected = true
			if hotbarSlotGuis[i].itemDataStorage.amount != 0:
				displayItemName.text = str(hotbarSlotGuis[i].itemDataStorage.amount)+" "+hotbarSlotGuis[i].itemDataStorage.data.name
				var showTitleTween = create_tween()
				showTitleTween.tween_property(displayItemName,"modulate",Color.WHITE,0)
				var hideTitleTween = create_tween()
				hideTitleTween.tween_property(displayItemName,"modulate",Color.TRANSPARENT,2)
				
		else:
			hotbarSlotGuis[i].selected = false

func set_hp_to_bar(hp:float) -> void:
	hpBar.value = hp
