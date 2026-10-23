extends Resource
class_name RecipeData
## THIS IS TERRARIA STYLED NOT MINECRAFT STYLED
@export_category("Required")

@export var requiredItems:Array[ItemData] = []

@export var requiredAmount:Array[int] = []
@export_category("Output")
@export var outputItem:Array[ItemData] = [load("res://resources/items/air.tres")]
@export var outputAmount:Array[int] = [1]

## gets Array[ItemStorage] and amounts
func get_output_items() -> Array[ItemStorage]:
	var outputItemStorage:Array[ItemStorage] = [ItemStorage.new()]
	for i in outputItem:
		var itemStorageEdit:ItemStorage = ItemStorage.new()
		itemStorageEdit.amount =  outputAmount[i]
		itemStorageEdit.data = outputItem[i]
		outputItemStorage.append(itemStorageEdit)
	return outputItemStorage
