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
@export var chunkOffset:Vector3i = Vector3i(0,4,0)
@export var worldSeed:String = "ANNARAFT"
@export var useLocalTime:bool
func _ready():
	print_rich("[wave][color=green]World gen start[color=green][wave]")
	print(world.keys())

	tickTimer.autostart = true
	tickTimer.start()
	if useLocalTime == true:
		chunkMaker.noise.seed  = worldSeed.hash() + Time.get_datetime_string_from_system(true,false).hash()
	else:
		chunkMaker.noise.seed = worldSeed.hash()
	chunkMaker.noise.noise_type = FastNoiseLite.TYPE_PERLIN

func _on_tick_timer_timeout() -> void:
	var playerChunkPosition:Vector3i = Vector3i(floori(player.position.x / 16),floori(player.position.y / 16),floori(player.position.z /16))
	if previousChunkPosition != playerChunkPosition:
		chunkMaker.noise.frequency = 0.01
	

		previousChunkPosition = playerChunkPosition
		print(playerChunkPosition)
		for x in range(-renderDistance,renderDistance + 1):
			for z in range(-renderDistance,renderDistance + 1):
				for y in range(-renderDistance,renderDistance + 1):
					var chunk:Node3D
					var combinedChunkPosition = Vector3i(x,y,z) + playerChunkPosition + chunkOffset
					if world.has(combinedChunkPosition):
						pass
					else:
						chunkMaker.make_chunk_data(world, combinedChunkPosition)
						var data = world[combinedChunkPosition]
						chunk = chunkMaker.make_chunk(data,combinedChunkPosition)
						
						chunkVisuals.get_or_add(combinedChunkPosition,chunk)
		for i in chunkVisuals.keys():
			if i.distance_to(playerChunkPosition) > renderDistance:
				if chunkVisuals.has(i):
					chunkVisuals[i].queue_free()
					chunkVisuals.erase(i)
				#world.erase(i)
