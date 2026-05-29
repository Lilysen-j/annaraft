extends Node3D
## the world, main class of game apart from menu
class_name World
@export var chunkMaker:ChunkMaker
@export var player:Player
@export var renderDistance:int = 4
static var chunkSize:Vector3i = Vector3i(16,16,16)
const worldSize:Vector3i = Vector3i(2,1,2)
var loadedChunks:Dictionary[Vector3i,Node3D] = {}
var world:Dictionary = {}
func _ready():
	print("World gen start")
	setup_world_array()
	#chunkMaker.make_chunk(world,Vector3.ZERO)
	
	
func setup_world_array() -> void:
	for z in range(worldSize.z):
		for y in range(worldSize.y):
			for x in range(worldSize.x):
				world.get_or_add(Vector3i(x,y,z))
				
	print(world.keys())
## for right now this will be herem move later

func _process(_delta: float) -> void:
	var playerChunkPos:Vector3 = Vector3(floori(player.position.x / 16),floori(player.position.y / 16),floori(player.position.z /16))
	print(playerChunkPos)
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
