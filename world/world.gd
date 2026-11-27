extends Node3D
## the world, main class of game apart from menu
class_name World
@export var chunkMaker:ChunkMaker
@export var player:Player
@export var renderDistance:Vector3i = Vector3i(2,2,2)
# this is in 1 meter blocks so 1 chunk is 4096 blocks
static var chunkSize:Vector3i = Vector3i(8,8,8)
@export var tickTimer:Timer
var worldSize:Vector3i = Vector3i(8,8,8)
## this is a vector3i and a Array[int]
var world:Dictionary[Vector3i,Array]
var chunkVisuals:Dictionary[Vector3i,Node3D]
var previousChunkPosition = Vector3i.MAX
@export var worldSeed:String = "ANNARAFT"
## combines world seed and local tiime
@export var useLocalTime:bool= true
@export var randomizeSeedWithNumbers:bool = false
@onready var chunkContainer:Node3D = chunkMaker.container
var itemsSpawnedArray:Array[ItemEntity] = []
var loaded_world_data:WorldSave
func _ready():
	GlobalSave.given_data_of_world.connect(give_world_save_data)
	GlobalSave.loaded_world_onto_world.connect(load_world_save_data)
	player.motion_mode = player.MOTION_MODE_FLOATING
	player.block_broken.connect(on_block_broken)
	player.block_placed.connect(on_block_placed)
	print_rich("[wave][color=green]World gen start[color=green][wave]")
	tickTimer.autostart = true
	tickTimer.start()

	if useLocalTime == true:
		chunkMaker.terrarainNoise.seed  = worldSeed.hash() + Time.get_datetime_string_from_system(true,false).hash()
		chunkMaker.moistNoise.seed  = worldSeed.hash() + Time.get_datetime_string_from_system(true,false).hash()
		seed(worldSeed.hash() + Time.get_datetime_string_from_system(true,false).hash())
	else:
		chunkMaker.terrarainNoise.seed = worldSeed.hash()
		chunkMaker.moistNoise.seed = worldSeed.hash()
		
	if randomizeSeedWithNumbers == true:
		chunkMaker.terrarainNoise.seed += randi_range(0, 1000000)
		chunkMaker.moistNoise.seed += randi_range(0, 1000000)
		seed(randi_range(0, 1000000))
	chunkMaker.terrarainNoise.frequency = 0.02
	chunkMaker.moistNoise.frequency = 0.4
	chunkMaker.terrarainNoise.noise_type = FastNoiseLite.TYPE_PERLIN
	chunkMaker.moistNoise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	
	# we have to load the game chunks before spawning the player
	# preferably to a point where the render distance is loaded
	for x in range(-renderDistance.x,renderDistance.x ):
		for y in range(-renderDistance.y,renderDistance.y ):
			for z in range(-renderDistance.z,renderDistance.z ):
				await chunkMaker.chunk_done
	print_rich("[rainbow][b]chunks loaded, player realeased[/b][/rainbow]")
	player.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED

func _on_tick_timer_timeout() -> void:
	var playerChunkPosition:Vector3i = Vector3i(floori(player.position.x / float(chunkSize.x)),floori(player.position.y / float(chunkSize.y)),floori(player.position.z /float(chunkSize.z)))
	if previousChunkPosition != playerChunkPosition:
		previousChunkPosition = playerChunkPosition
		print(playerChunkPosition)
		for x in range(-renderDistance.x,renderDistance.x ):
			for y in range(-renderDistance.y,renderDistance.y ):
				for z in range(-renderDistance.z,renderDistance.z ):
					var chunk:Node3D
					var combinedChunkPosition = Vector3i(x,y,z) + playerChunkPosition
					if world.has(combinedChunkPosition):
						if not chunkVisuals.has(combinedChunkPosition):
							var data = world[combinedChunkPosition]
							chunk = chunkMaker.make_chunk_visual(world,data,combinedChunkPosition)
							chunkVisuals.get_or_add(combinedChunkPosition,chunk)
							await get_tree().process_frame
					elif combinedChunkPosition.x >= -worldSize.x && combinedChunkPosition.x <= worldSize.x &&  combinedChunkPosition.y >= -worldSize.y && combinedChunkPosition.y <= worldSize.y && combinedChunkPosition.z >= -worldSize.z && combinedChunkPosition.z <= worldSize.z:
						chunkMaker.make_chunk_data(world, combinedChunkPosition)
						var data = world[combinedChunkPosition]
						chunk = chunkMaker.make_chunk_visual(world,data,combinedChunkPosition)
						await get_tree().process_frame
						chunkVisuals.get_or_add(combinedChunkPosition,chunk)
		var chunkRemove:Array[Vector3i]
		for i in chunkVisuals.keys():
			if abs(i.x - playerChunkPosition.x) > renderDistance.x ||  abs(i.y - playerChunkPosition.y) > renderDistance.y || abs(i.z - playerChunkPosition.z) > renderDistance.z:
				chunkRemove.append(i)
		for i in chunkRemove:
			if chunkVisuals.has(i):
				print("removing chunk at "+ str(i))
				chunkVisuals[i].queue_free()
				chunkVisuals.erase(i)
				#world.erase(i)
	if world.has(playerChunkPosition):
		player_block_check()
	GlobalUI.ticked.emit()



#THIS WAS AI GENERATED FUNCTION, USE AT WILL
func update_chunk_visual(chunk_position: Vector3i):
	if not world.has(chunk_position): return
	
	if chunkVisuals.has(chunk_position):
		var old_chunk = chunkVisuals[chunk_position]
		chunkContainer.remove_child(old_chunk)
		old_chunk.queue_free()
		chunkVisuals.erase(chunk_position)
		
	var data = world[chunk_position]
	var new_visual = chunkMaker.make_chunk_visual(world, data, chunk_position)
	chunkVisuals[chunk_position] = new_visual
# ALSO AI GENERATED
# general rule of thumb, if anything in here uses underscores as variable spaces
# that is ai, or at least has been rewritten by ai
# i use camelCase unless you tell me NOT to use it
func trigger_smart_chunk_updates(cords: Vector3i, chunkPosition: Vector3i) -> void:
	# 1. Always update the chunk the block belongs to
	update_chunk_visual(chunkPosition)
	
	# 2. Use posmod to get correct local chunk coordinates (handles negative positions perfectly)
	var local_x = posmod(cords.x, World.chunkSize.x)
	var local_y = posmod(cords.y, World.chunkSize.y)
	var local_z = posmod(cords.z, World.chunkSize.z)
	
	# 3. Only update neighbors if the block sits on a local boundary edge
	if local_x == 0:
		update_chunk_visual(chunkPosition + Vector3i(-1, 0, 0))
	elif local_x == World.chunkSize.x - 1:
		update_chunk_visual(chunkPosition + Vector3i(1, 0, 0))
		
	if local_y == 0:
		update_chunk_visual(chunkPosition + Vector3i(0, -1, 0))
	elif local_y == World.chunkSize.y - 1:
		update_chunk_visual(chunkPosition + Vector3i(0, 1, 0))
		
	if local_z == 0:
		update_chunk_visual(chunkPosition + Vector3i(0, 0, -1))
	elif local_z == World.chunkSize.z - 1:
		update_chunk_visual(chunkPosition + Vector3i(0, 0, 1))
func on_block_placed(cords:Vector3i,id:String) -> void:
	var chunkPosition:Vector3i = Vector3i(floori(cords.x / float(chunkSize.x)),floori(cords.y / float(chunkSize.y)),floori(cords.z /float(chunkSize.z)))
	var index = chunkMaker.get_chunk_data_index(cords.x,cords.y,cords.z)
	var dataPlace:String = "res://resources/blocks/" +id+".tres"
	var blockId = GlobalData.blockDatabase.find(load(dataPlace))
	world[chunkPosition][index] = blockId
	trigger_smart_chunk_updates(cords,chunkPosition)
	print("at: " + str(chunkPosition) +  "block:" + str(id) +  "placed at:" + str(index))
				
func on_block_broken(cords:Vector3i) -> void:
	var chunkPosition:Vector3i = Vector3i(floori(cords.x / float(chunkSize.x)),floori(cords.y / float(chunkSize.y)),floori(cords.z /float(chunkSize.z)))
	var index = chunkMaker.get_chunk_data_index(cords.x,cords.y,cords.z)
	var droppedDataItem:ItemData
	
	# Fetch drop data before we destroy the block
	var dropName:String = GlobalData.blockDatabase[world[chunkPosition][index]].drops
	if dropName != "":
		if ResourceLoader.exists("res://resources/items/"+dropName+".tres"):
			droppedDataItem = load("res://resources/items/"+dropName+".tres")
		else:
			print(dropName + " does not exist!!")
			droppedDataItem = load("res://resources/items/generic_cube.tres")
		print("spawning itemEntity")
		var itemEntity:ItemEntity = preload("res://item/item_entity.tscn").instantiate()
		itemEntity.itemData = droppedDataItem
		itemEntity.position = Vector3(cords.x + 0.5,cords.y + 0.5,cords.z + 0.5)
		print("item position "+str(itemEntity.position))
		add_child(itemEntity)

	# FORCE Godot to update the dictionary reference by reassigning it entirely
	var chunk_array = world[chunkPosition]
	chunk_array[index] = chunkMaker.air
	world[chunkPosition] = chunk_array 

	trigger_smart_chunk_updates(cords,chunkPosition)
	print("at: " + str(chunkPosition) +  " block: 0 broken at: " + str(index))

func player_block_check() -> void:
	for x in range(3 - player.position.x, player.position.x + 3):
		for y in range(3 - player.position.z, player.position.y + 3):
			for z in range(3 - player.position.z, player.position.z + 3):
				var playerChunkPosition:Vector3i = Vector3i(floori(player.position.x / float(chunkSize.x)),floori(player.position.y / float(chunkSize.y)),floori(player.position.z /float(chunkSize.z)))
				var localBlockPos = chunkMaker.get_chunk_data_index(int(x) % 16,int(y) % 16,int(z) % 16)
				if world.has(playerChunkPosition):
					if world[playerChunkPosition][localBlockPos] == GlobalData.blockDatabase.find(load("res://resources/blocks/crafting_table_block.tres")):
						player.toggle_near_crafting_table()
						player.start_crafting()


func give_world_save_data() -> void:
	var world_save:WorldSave = WorldSave.new()
	world_save.chunk_size = chunkSize
	world_save.render_distance = renderDistance
	world_save.world_seed = worldSeed
	world_save.world_name = worldSeed
	var itemsInWorld:Array[ItemData] = []
	for _a in itemsSpawnedArray:
		itemsInWorld.append(_a.data)
	world_save.items_spawned_array = itemsInWorld 
	world_save.world = world
	GlobalSave.sended_data_of_world.emit([world_save])


func load_world_save_data(world_save:WorldSave) -> void:
	loaded_world_data.chunk_size = world_save.chunk_size
	loaded_world_data.render_distance = world_save.render_distance
	loaded_world_data.world_seed = world_save.world_seed
	loaded_world_data.world_name = world_save.world_name
	for _b in loaded_world_data.items_spawned_array:
		var NewItemEntity:ItemEntity = ItemEntity.new()
		NewItemEntity.itemData = _b
		NewItemEntity.position = _b.position
		itemsSpawnedArray.append(NewItemEntity)
	loaded_world_data.world = world_save.world
	loaded_world_data.randomize_seed_with_numbers = world_save.randomize_seed_with_numbers
	loaded_world_data.use_local_time_in_seed = world_save.use_local_time_in_seed
	loaded_world_data.world_size = world_save.chunk_size
	print("loaded into ", world_save.world_name + "!!!! *savefly*")
