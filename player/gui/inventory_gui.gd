extends CanvasLayer
class_name InventoryGui

@export var itemList:ItemList
var dataT:Array[ItemStorage]

func _ready() -> void:
	GlobalUI.showed_inventory.connect(open_inventory)
	GlobalUI.closed_inventory.connect(close_inventory)
	
func open_inventory(data:Array[ItemStorage]) -> void:
	show()
	data = dataT
	for i in data.size():
		itemList.add_item(data[i].data.name,data[i].data.texture)
func close_inventory() -> void:

	for i in dataT.size():
		itemList.remove_item(i)
	hide()
