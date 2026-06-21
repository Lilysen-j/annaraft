extends Resource
class_name RecipeData
## 
enum Grid {
	TOP_LEFT = 0,    TOP_MID = 1,    TOP_RIGHT = 2,
	MID_LEFT = 3,    CENTER = 4,     MID_RIGHT = 5,
	BTM_LEFT = 6,    BTM_MID = 7,    BTM_RIGHT = 8
}
@export_category("Required")
## slots that are active
@export var activeRecipeSlots:Array[bool] = [
	false,false,false,
	false,false,false,
	false,false,false
	]
@export var requiredItems:Array[ItemData] = [
	null,null,null,
	null,null,null,
	null,null,null,
]

@export var requiredAmount:Array[int] = [
	0,0,0,
	0,0,0,
	0,0,0,
]
@export_category("Output")
@export var outputItem:ItemData = load("res://resources/items/air.tres")
@export var outputAmount:int = 1

## gets ItemStorage and amount
func get_output_item() -> ItemStorage:
	var outputItemStorage:ItemStorage = ItemStorage.new()
	outputItemStorage.data = outputItem
	outputItemStorage.amount = outputAmount
	return outputItemStorage
