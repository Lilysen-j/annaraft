extends Node3D
## the world, main class of game apart from menu
class_name World
@export var chunkMaker:ChunkMaker
@export var player:Player
@export var renderDistance:int = 4

const worldSize:int = 128
var loadedChunks:Dictionary[Vector3i,Node3D] = {}

func _ready():
	print("World gen start")
	chunkMaker.make_chunk(Vector3.ZERO)
	
	

func _process(_delta: float) -> void:
	var playerChunkPos:Vector3 = Vector3(snappedi(player.position.x,16),snappedi(player.position.y,16),snappedi(player.position.z,16)) / 16
	#print(playerChunkPos)
	
	#for x in range(-renderDistance,renderDistance ):
		#for z in range(-renderDistance,renderDistance):
			#for y in range(-renderDistance,renderDistance):
				#if loadedChunks.has(Vector3(x,y,z) + playerChunkPos ) == false:
					#var chunk = chunkMaker.make_chunk(Vector3(x,y,z) + playerChunkPos)
					#print("laoded chunk")
					#loadedChunks.get_or_add(Vector3(x,y,z) + playerChunkPos,chunk)
				#elif loadedChunks.has(Vector3(x,y,z) + playerChunkPos * renderDistance):
					#loadedChunks.get(Vector3(x,y,z) + playerChunkPos).queue_free()
					#loadedChunks.erase(Vector3(x,y,z) + playerChunkPos)
					#print("Deloded chunls")
