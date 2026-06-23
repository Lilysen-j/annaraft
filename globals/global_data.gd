extends Node
func _ready() -> void:
	load_block_files()
	load_item_files()
	load_recipe_files()
func load_block_files() -> void:
	for file in DirAccess.get_files_at("res://resources/blocks/"):
		var exportFile:String = file.trim_suffix(".remap")
		if exportFile.get_extension() == "tres":
			print("block found " + str(exportFile))
			print("id:" + str(blockDatabase.size()))
			blockDatabase.push_back(load("res://resources/blocks/"+exportFile))
		else:
			print("found something disgusting in res://resources/blocks/")
			

func load_item_files() -> void:
	for file in DirAccess.get_files_at("res://resources/items/"):
		var exportFile:String = file.trim_suffix(".remap")
		if exportFile.get_extension() == "tres":
			print("item found " + str(exportFile))
			itemDatabase.push_back( load("res://resources/items/"+exportFile))
		else:
			print("found something disgusting in res://resources/items/")
			
			
func load_recipe_files() -> void:
	for file in DirAccess.get_files_at("res://resources/recipes/"):
		var exportFile:String = file.trim_suffix(".remap")
		if exportFile.get_extension() == "tres":
			print("recipe found " + str(exportFile))
			recipeDatabase.push_back( load("res://resources/recipes/"+exportFile))
		else:
			print("found something disgusting in res://resources/recipes/")
			
	# yea they print(blockPalette) correctly
## defined in the resource folder, on start up, it is filled with every single block resource in that folder
var blockDatabase:Array[BlockData] = []
## defined in the resource folder, on start up, it is filled with every single item resource in that folder
var itemDatabase:Array[ItemData] = []
## defined in the resource folder, on start up, it is filledwith every single resource in that folder
var recipeDatabase:Array[RecipeData] = []
