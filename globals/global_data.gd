extends Node
func _ready() -> void:
	load_block_files()
	load_item_files()

func load_block_files() -> void:
	for file in DirAccess.get_files_at("res://resources/blocks/"):
		if file.get_extension() == "tres":
			print("block found " + str(file))
			blockDatabase.push_back( load("res://resources/blocks/"+file))
		else:
			print("found something disgusting in res://resources/blocks/")
			

func load_item_files() -> void:
	for file in DirAccess.get_files_at("res://resources/items/"):
		if file.get_extension() == "tres":
			print("item found " + str(file))
			itemDatabase.push_back( load("res://resources/items/"+file))
		else:
			print("found something disgusting in res://resources/items/")
	# yea they print(blockPalette) correctly
## defined in the resource folder, on start up, it is filled with every single block resource in that folder
var blockDatabase:Array[BlockData] = []
## defined in the resource folder, on start up, it is filled with every single item resource in that folder
var itemDatabase:Array[ItemData] = []
