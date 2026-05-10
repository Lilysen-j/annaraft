extends Node3D
## the world, main class of game apart from menu
class_name World
@export var chunkMaker:ChunkMaker
var loadedChunks:Dictionary[Vector3i,Node3D] = {}
func _ready():
	print("World gen start")
	chunkMaker.make_chunk(Vector3.ZERO)
