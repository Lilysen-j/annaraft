extends Node
@export var ina:int = 2
## NOTE: expand to an actual resource later!! that would be better for you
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
