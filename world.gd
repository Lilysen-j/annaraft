extends Node3D
## the world, main class of game apart from menu
class_name World
@export var chunkMaker:ChunkMaker
@export var player:Player
@export var renderDistance:int = 4
static var chunkSize:Vector3i = Vector3i(16,16,16)
const worldSize:Vector3i = Vector3i(2,1,2)
## this is a vector3i and a Array[int]
var world:Dictionary[Vector3i,Array]

func _ready():
	print_rich("[wave][color=green]World gen start[color=green][wave]")
	print(world.keys())
	

func _process(_delta: float) -> void:
	var playerChunkPos:Vector3 = Vector3(floori(player.position.x / 16),floori(player.position.y / 16),floori(player.position.z /16))
	print(playerChunkPos)
	for x in range(-renderDistance,renderDistance ):
		for z in range(-renderDistance,renderDistance):
			var chunk:Node3D
			#for y in range(-renderDistance,renderDistance):
			if !world.keys().has(Vector3(x,0,z) + playerChunkPos ):
				chunkMaker.make_chunk_data(world, Vector3(x,0,z) + playerChunkPos)
				chunk = chunkMaker.make_chunk(world,Vector3(x,0,z) + playerChunkPos)
				print("laoded chunk")
				world.get_or_add(Vector3(x,0,z) + playerChunkPos,chunk)
			else:
				#chunk.queue_free()
				world.erase(Vector3(x,0,z) + playerChunkPos)
				print("Deloded chunls" + str(Vector3(x,0,z) + playerChunkPos))



	print(world)
