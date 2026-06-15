extends CanvasLayer
class_name InventoryGui

@export var itemList:ItemList
var dataT:Array[ItemStorage]

func _ready() -> void:
	GlobalUI.showed_inventory.connect(open_inventory)
	GlobalUI.closed_inventory.connect(close_inventory)
	
func open_inventory(data:Array[ItemStorage]) -> void:
	show()
	dataT = data
	for i in data.size():
		if data[i].data == load("res://resources/items/air.tres"):
			continue
			
		itemList.add_item(data[i].data.name +" "+ str(data[i].amount)  ,data[i].data.texture)
		itemList.set_item_metadata(i,data[i].data.description + " " + str(data[i].data.attack) + " ATK")
func close_inventory() -> void:
	itemList.clear()
	hide()
