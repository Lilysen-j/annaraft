extends TextureRect
class_name HotbarSlot
@export var itemDataStorage:ItemStorage = ItemStorage.new()
@export var icon:TextureRect
@export var amountLabel:Label
@export var selected:bool = false
const unselectedHotbarSlot = preload("res://images/hotbar_textures/hotbarunslected.png")
const selectedHotbarSlot = preload("res://images/hotbar_textures/hotbarslected.png")
func _ready() -> void:
	if itemDataStorage.data != null:
		icon.texture = itemDataStorage.data.texture
		if itemDataStorage.amount != 0:
			amountLabel.text = str(itemDataStorage.amount)
	else:
		itemDataStorage.data = load("res://resources/items/air.tres")
	update_slot()
func update_slot() -> void:
	if selected == true:
		texture = selectedHotbarSlot
	elif selected == false:
		texture = unselectedHotbarSlot
		icon.tooltip_text = itemDataStorage.data.description
	if itemDataStorage.data == load("res://resources/items/air.tres"):
		icon.texture = null
	icon.texture = itemDataStorage.data.texture
	amountLabel.text = str(itemDataStorage.amount)
