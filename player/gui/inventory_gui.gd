extends Control
class_name InventoryGui
var inventoryData

#func _ready() -> void:
	#GlobalUI.showed_inventory.connect(open_inventory)
	#GlobalUI.closed_inventory.connect(close_inventory)
	
func open_inventory(data,invSize:int) -> void:
	inventoryData = data
	show()
	for i in invSize:
		var currentItem = data[i]
func close_inventory() -> void:
	hide()
