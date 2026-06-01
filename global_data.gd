extends Node

## NOTE: expand to an actual resource later!! that would be better for you
var blockDatabase:Dictionary[int,Dictionary] = {
	0: {"name":"air", "collision":false, "visible":false},
	1: {"name":"alice_blue", "collision":true, "color":Color.ALICE_BLUE, "texture":"none","visible":true},
	2: {"name":"stone", "collision":true, "color":Color.DARK_GRAY, "texture":"none","visible":true},
	3: {"name":"cloud", "collision":false, "color":Color.WHITE, "texture":"none","visible":true},
}
