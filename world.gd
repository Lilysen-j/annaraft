extends Node3D
class_name World

@export var player: Player
@export var material: StandardMaterial3D
@export var chunkSize: Vector3 = Vector3(12, 48, 12)
@export var renderDistance: int = 4
const WORLDSIZE: Vector2 = Vector2(256, 256)

# FIXED MATH: (Chunks) * (Blocks) * (Scale) = 768.0
@onready var WORLD_LIMIT: float = WORLDSIZE.x * chunkSize.x * 0.25 

var seedName: String = "ANNARAFT"
var loadedChunks: Dictionary = {}
var noise = FastNoiseLite.new()
var biome_noise = FastNoiseLite.new()
var tickTimer = Timer.new()

func _ready():
	noise.seed = seedName.hash()
	biome_noise.seed = seedName.hash()
	biome_noise.frequency = 0.01 
	
	tickTimer.timeout.connect(tick)
	add_child(tickTimer)
	# Start with a slight delay so the engine can breathe
	get_tree().create_timer(0.5).timeout.connect(func(): tickTimer.start(1.0))



func tick():
	@warning_ignore("narrowing_conversion")
	player.position.x = posmod(player.position.x, WORLD_LIMIT)
	@warning_ignore("narrowing_conversion")
	player.position.z = posmod(player.position.z, WORLD_LIMIT)

	player.playerChunkCords = (player.position / (chunkSize * 0.25)).floor()
	var p_pos = Vector3i(floor(player.position.x / (chunkSize.x * 0.25)),0,floor(player.position.z / (chunkSize.z * 0.25)))

# wrap chunk coords instead of player
	p_pos.x = posmod(p_pos.x, int(WORLDSIZE.x))
	p_pos.z = posmod(p_pos.z, int(WORLDSIZE.y))

	player.playerChunkCords = p_pos
	for x in range(-renderDistance, renderDistance + 1):
		for z in range(-renderDistance, renderDistance + 1):
			var v_pos = p_pos + Vector3i(x, 0, z)
			if not loadedChunks.has(v_pos):
				# Mark as loading so we don't start 50 threads for one chunk
				loadedChunks[v_pos] = null 
				WorkerThreadPool.add_task(create_chunk_task.bind(v_pos))

	# Cleanup: Remove chunks that are too far away
	var chunks_to_remove = []
	for pos in loadedChunks.keys():
		if loadedChunks[pos] != null and pos.distance_to(p_pos) > renderDistance + 2:
			chunks_to_remove.append(pos)
	
	for pos in chunks_to_remove:
		loadedChunks[pos].queue_free()
		loadedChunks.erase(pos)

func create_chunk_task(v_pos: Vector3i):
	@warning_ignore("narrowing_conversion")
	var d_pos = Vector3i(posmod(v_pos.x, WORLDSIZE.x), 0, posmod(v_pos.z, WORLDSIZE.y))
	var data = PackedInt32Array()
	data.resize(int(chunkSize.x * chunkSize.y * chunkSize.z))

	for x in chunkSize.x:
		for z in chunkSize.z:
			var gx = (d_pos.x * chunkSize.x) + x
			var gz = (d_pos.z * chunkSize.z) + z
			var b_val = biome_noise.get_noise_2d(gx, gz)
			
			var h_mult = 20.0 if b_val > 0.3 else 8.0
			var h = int((noise.get_noise_2d(gx, gz) + 1.0) * h_mult) + 5
			
			for y in h:
				var idx = x + (int(chunkSize.x) * z) + (int(chunkSize.x * chunkSize.z) * y)
				data[idx] = 2 if (y == h-1 and b_val > 0.4) else 1

	call_deferred("finalize_chunk", v_pos, data)

func finalize_chunk(v_pos: Vector3i, data: PackedInt32Array):
func finalize_chunk(v_pos: Vector3i, data: PackedInt32Array):

	var st = SurfaceTool.new()

	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(material)

	for x in chunkSize.x:
		for y in chunkSize.y:
			for z in chunkSize.z:

				var idx = x + (
					chunkSize.x * z
				) + (
					chunkSize.x * chunkSize.z * y
				)

				if data[idx] == 0:
					continue

				draw_visible_faces(
					st,
					data,
					Vector3i(x, y, z)
				)

	st.generate_normals()

	var mesh_inst = MeshInstance3D.new()

	mesh_inst.mesh = st.commit()
	mesh_inst.scale = Vector3.ONE * 0.25
	mesh_inst.position = Vector3(v_pos) * chunkSize * 0.25

	add_child(mesh_inst)

	mesh_inst.create_trimesh_collision()

	loadedChunks[v_pos] = mesh_inst
func get_block(data, x, y, z):

	if x < 0 or y < 0 or z < 0:
		return 0

	if x >= chunkSize.x:
		return 0

	if y >= chunkSize.y:
		return 0

	if z >= chunkSize.z:
		return 0

	var idx = x + (chunkSize.x * z) + (chunkSize.x * chunkSize.z * y)

	return data[idx]
func draw_visible_faces(st, data, pos):

	var dirs = [
		Vector3i(0,1,0),
		Vector3i(0,-1,0),
		Vector3i(0,0,1),
		Vector3i(0,0,-1),
		Vector3i(-1,0,0),
		Vector3i(1,0,0)
	]

	var faces = [
		[3,2,6,7],
		[0,4,5,1],
		[4,7,6,5],
		[0,1,2,3],
		[0,3,7,4],
		[1,5,6,2]
	]

	var verts = [
		Vector3(0,0,0),
		Vector3(1,0,0),
		Vector3(1,1,0),
		Vector3(0,1,0),
		Vector3(0,0,1),
		Vector3(1,0,1),
		Vector3(1,1,1),
		Vector3(0,1,1)
	]

	for i in 6:

		var n = pos + dirs[i]

		if get_block(data, n.x, n.y, n.z) == 0:

			var f = faces[i]

			for t in [0,1,2,0,2,3]:
				st.add_vertex(pos + verts[f[t]])
func set_block(world_pos: Vector3, new_id: int):
	# 1. Convert world position to block units (account for 0.25 scale)
	var voxel_pos = (world_pos / 0.25).floor()
	
	# 2. Find which chunk this voxel belongs to
	var chunk_pos = (voxel_pos / chunkSize).floor()
	var v_chunk_pos = Vector3i(chunk_pos)
	
	# 3. Find the local position within that chunk
	var local_pos = Vector3i(
		posmod(int(voxel_pos.x), int(chunkSize.x)),
		posmod(int(voxel_pos.y), int(chunkSize.y)),
		posmod(int(voxel_pos.z), int(chunkSize.z))
	)
	
	if loadedChunks.has(v_chunk_pos) and loadedChunks[v_chunk_pos] != null:
		# Note: We need a way to store/update the data array. 
		# For now, let's assume you've added a 'data' variable to your finalize_chunk logic
		# Better yet, let's keep it simple: rebuild the chunk at that position.
		update_chunk_at(v_chunk_pos, local_pos, new_id)

func update_chunk_at(v_pos: Vector3i, local_pos: Vector3i, new_id: int):
	# This part is tricky with threading. To keep it "Your Style" and simple:
	# We find the chunk, change one number in its data, and tell it to re-draw.
	# For a true voxel engine, you'd store 'data' in the loadedChunks dictionary.
	pass # I will explain how to structure the data storage below.
