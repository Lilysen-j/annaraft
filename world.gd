extends Node3D
class_name World
@export var player: Player
@export var material: StandardMaterial3D
@export var chunkSize: Vector3i = Vector3i(16, 128, 16)
@export var renderDistance: int = 4

const WORLDSIZE: Vector2i = Vector2i(256, 256)
@export var seedName:String = "ANNARAFT"
# stores MeshInstance3D
var loadedChunks: Array
var biome_noise := FastNoiseLite.new()
var tickTimer := Timer.new()
@export var tileSize:Vector2 = Vector2(16,16)
func _ready():
	biome_noise.seed = seedName.hash()
	biome_noise.frequency = 0.01
	tickTimer.timeout.connect(tick)
	add_child(tickTimer)
	get_tree().create_timer(0.5).timeout.connect(
		func():
			tickTimer.start(1.0)
			)
	make_chunk(Vector3.ZERO,biome_noise)
func tick():
	snap_player_chunk_coords()

func snap_player_chunk_coords():
	player.playerChunkCords.x = snappedi(player.playerChunkCords.x, chunkSize.x)
	player.playerChunkCords.y = snappedi(player.playerChunkCords.y, chunkSize.y)
	player.playerChunkCords.z = snappedi(player.playerChunkCords.z, chunkSize.z)
	
func _on_character_body_3d_changed_player_chunk_coords() -> void:
	var iterator:int = 0;
	var noises:Array[FastNoiseLite] = []
	for i in randi() * 5:
		noises.append(FastNoiseLite.new())
	for i in noises.size():
		iterator += 1
	noises[iterator].seed = seedName.hash()
	noises[iterator].frequency = randf() * 1
	noises[iterator].noise_type = [FastNoiseLite.TYPE_CELLULAR,FastNoiseLite.TYPE_PERLIN,FastNoiseLite.TYPE_SIMPLEX,FastNoiseLite.TYPE_SIMPLEX_SMOOTH,FastNoiseLite.TYPE_VALUE,FastNoiseLite.TYPE_VALUE_CUBIC].pick_random()
	noises[iterator].fractal_type = [FastNoiseLite.FRACTAL_FBM,FastNoiseLite.FRACTAL_NONE,FastNoiseLite.FRACTAL_PING_PONG,FastNoiseLite.FRACTAL_RIDGED,FastNoiseLite.DOMAIN_WARP_FRACTAL_INDEPENDENT,FastNoiseLite.DOMAIN_WARP_BASIC_GRID,FastNoiseLite.DOMAIN_WARP_SIMPLEX,FastNoiseLite.DOMAIN_WARP_SIMPLEX_REDUCED,FastNoiseLite.DOMAIN_WARP_FRACTAL_PROGRESSIVE,FastNoiseLite.DOMAIN_WARP_FRACTAL_NONE].pick_random()
	for x in range(-renderDistance,renderDistance):
		for z in range(-renderDistance,renderDistance):
			make_chunk(Vector3(x,0,z),noises.pick_random())
			
func make_chunk(pos:Vector3,noise:FastNoiseLite) -> void:
	var multimesh:MultiMesh = MultiMesh.new()
	multimesh.use_colors = true
	multimesh.mesh = BoxMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	var chunk:Chunk = Chunk.new()
	var meshInstance:MultiMeshInstance3D = MultiMeshInstance3D.new()
	var static_body := StaticBody3D.new()
	meshInstance.add_child(static_body)
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3.ONE
	for z in range(chunkSize.z):
		for y in range(chunkSize.y):
			for x in range(chunkSize.x):
				var noise_pos = noise.get_noise_3d(x,y,z)
				if noise_pos > 0.1:
					chunk.blocks[Vector3(x + pos.x + noise_pos,y +pos.y+noise_pos , z + pos.z +noise_pos)] = 0
					var col_shape := CollisionShape3D.new()
					col_shape.shape = box_shape
					col_shape.position = Vector3(x + pos.x + noise_pos,y +pos.y+noise_pos , z + pos.z +noise_pos)
					static_body.add_child(col_shape)
	multimesh.instance_count = chunk.blocks.size()
	for i in range(chunk.blocks.size()):
		multimesh.set_instance_transform(i,Transform3D(Basis(),chunk.blocks.keys().get(i)))
		multimesh.set_instance_color(i,Color( floorf(chunk.blocks.keys().get(i).x),floorf(chunk.blocks.keys().get(i).y),floorf(chunk.blocks.keys().get(i).z)))
	
	meshInstance.multimesh = multimesh
	meshInstance.material_override = material
	add_child(meshInstance)
	loadedChunks.append(meshInstance)
