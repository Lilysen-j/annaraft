extends Node3D
## the world, main class of game apart from menu
class_name World
@export var chunkMaker:ChunkMaker
@export var player:Player
@export var renderDistance:int = 4
static var chunkSize:Vector3i = Vector3i(16,16,16)
@export var tickTimer:Timer
const worldSize:Vector3i = Vector3i(2,1,2)
## this is a vector3i and a Array[int]
var world:Dictionary[Vector3i,Array]
var chunkVisuals:Dictionary[Vector3i,Node3D]
var previousChunkPosition = Vector3i.MAX
func _ready():
	print_rich("[wave][color=green]World gen start[color=green][wave]")
	print(world.keys())
	tickTimer.autostart = true
	tickTimer.start()



func _on_tick_timer_timeout() -> void:

	var playerChunkPosition:Vector3i = Vector3i(floori(player.position.x / 16),floori(player.position.y / 16),floori(player.position.z /16))
	if previousChunkPosition != playerChunkPosition:
		chunkMaker.noise.frequency = 0.01
		chunkMaker.noise.noise_type = FastNoiseLite.TYPE_CELLULAR
		previousChunkPosition = playerChunkPosition
		print(playerChunkPosition)
		for x in range(-renderDistance,renderDistance + 1):
			for z in range(-renderDistance,renderDistance + 1):
				var chunk:Node3D
				#for y in range(-renderDistance,renderDistance):
				if world.keys().has(Vector3i(x,0,z) + playerChunkPosition):
					pass
				else:
					chunkMaker.make_chunk_data(world, Vector3i(x,0,z) + playerChunkPosition)
					chunk = chunkMaker.make_chunk(Vector3i(x,0,z) + playerChunkPosition)
					print("laoded chunk")
					chunkVisuals.get_or_add(Vector3i(x,0,z) + playerChunkPosition,chunk)
	tickTimer.start()
