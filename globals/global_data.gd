extends Node
func _ready() -> void:
	for file in DirAccess.get_files_at("res://resources/blocks/"):
		if file.get_extension() == "tres":
			print("block found " + str(file))
			blockPalette.push_back( load("res://resources/blocks/"+file))
		else:
			print("found something disgusting in res://resources/blocks/")
	# yea they print(blockPalette) correctly
var blockDatabase:Dictionary[int,Dictionary] = {
	0: {"name":"air", "collision":false, "visible":false},
	1: {"name":"alice_blue", "collision":true, "color":Color.ALICE_BLUE, "texture":"none","visible":true},
	2: {"name":"stone", "collision":true, "color":Color.DARK_GRAY, "texture":"none","visible":true},
	3: {"name":"grass", "collision":true, "color":Color.SEA_GREEN, "texture":"none","visible":true},
	4: {"name":"cloud", "collision":false, "color":Color(0.914, 0.969, 0.996, 0.294), "texture":"none","visible":true},
	5: {"name":"greener_grass", "collision":true, "color":Color.LIME_GREEN, "texture":"none","visible":true},
	6: {"name":"greenest_grass", "collision":true, "color":Color.GREEN, "texture":"none","visible":true},
	7: {"name":"greenless_grass", "collision":true, "color":Color.PALE_GREEN, "texture":"none","visible":true},
	8: {"name":"red_clay", "collision":true, "color":Color.TOMATO, "texture":"none","visible":true},
}
## defined in the resource folder, on start up, it is filled with every single block resource in that folder
var blockPalette:Array[BlockData] = []
