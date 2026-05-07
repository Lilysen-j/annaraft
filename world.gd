extends Node3D
class_name World

@export var player: Player
@export var material: StandardMaterial3D

@export var chunkSize: Vector3i = Vector3i(12, 48, 12)
@export var renderDistance: int = 4

const WORLDSIZE: Vector2i = Vector2i(256, 256)
const BLOCK_SCALE := 0.25

var seedName := "ANNARAFT"

# stores MeshInstance3D
var loadedChunks: Dictionary = {}

# stores PackedInt32Array
var chunkData: Dictionary = {}

var noise := FastNoiseLite.new()
var biome_noise := FastNoiseLite.new()

var tickTimer := Timer.new()


func _ready():

	noise.seed = seedName.hash()

	biome_noise.seed = seedName.hash()
	biome_noise.frequency = 0.01

	tickTimer.timeout.connect(tick)

	add_child(tickTimer)

	get_tree().create_timer(0.5).timeout.connect(
		func():
			tickTimer.start(1.0)
	)


func tick():

	# player chunk position
	var p_pos := Vector3i(
		floor(player.position.x / (chunkSize.x * BLOCK_SCALE)),
		0,
		floor(player.position.z / (chunkSize.z * BLOCK_SCALE))
	)

	# world wrapping
	p_pos.x = posmod(p_pos.x, WORLDSIZE.x)
	p_pos.z = posmod(p_pos.z, WORLDSIZE.y)

	player.playerChunkCords = p_pos

	# load chunks
	for x in range(-renderDistance, renderDistance + 1):

		for z in range(-renderDistance, renderDistance + 1):

			var v_pos := p_pos + Vector3i(x, 0, z)

			v_pos.x = posmod(v_pos.x, WORLDSIZE.x)
			v_pos.z = posmod(v_pos.z, WORLDSIZE.y)

			if !loadedChunks.has(v_pos):

				loadedChunks[v_pos] = null

				WorkerThreadPool.add_task(
					create_chunk_task.bind(v_pos)
				)

	# unload far chunks
	var remove := []

	for pos in loadedChunks.keys():

		if loadedChunks[pos] == null:
			continue

		if pos.distance_to(p_pos) > renderDistance + 2:
			remove.append(pos)

	for pos in remove:

		loadedChunks[pos].queue_free()

		loadedChunks.erase(pos)
		chunkData.erase(pos)


func create_chunk_task(v_pos: Vector3i):

	var data := PackedInt32Array()

	data.resize(
		chunkSize.x *
		chunkSize.y *
		chunkSize.z
	)

	for x in range(chunkSize.x):

		for z in range(chunkSize.z):

			var gx = (v_pos.x * chunkSize.x) + x
			var gz = (v_pos.z * chunkSize.z) + z

			var biome = biome_noise.get_noise_2d(gx, gz)

			var height_mult = 20.0 if biome > 0.3 else 8.0

			var h = int(
				(noise.get_noise_2d(gx, gz) + 1.0)
				* height_mult
			) + 5

			h = clamp(h, 1, chunkSize.y)

			for y in range(h):

				var idx = get_index(x, y, z)

				data[idx] = 2 if (
					y == h - 1 and biome > 0.4
				) else 1

	call_deferred(
		"finalize_chunk",
		v_pos,
		data
	)


func finalize_chunk(
	v_pos: Vector3i,
	data: PackedInt32Array
):

	# chunk got unloaded before finishing
	if !loadedChunks.has(v_pos):
		return

	chunkData[v_pos] = data

	var st := SurfaceTool.new()

	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(material)

	for x in range(chunkSize.x):

		for y in range(chunkSize.y):

			for z in range(chunkSize.z):

				var idx = get_index(x, y, z)

				if data[idx] == 0:
					continue

				draw_visible_faces(
					st,
					data,
					Vector3i(x, y, z),
					data[idx]
				)

	st.generate_normals()

	var mesh := st.commit()

	var mesh_inst := MeshInstance3D.new()

	mesh_inst.mesh = mesh

	mesh_inst.scale = Vector3.ONE * BLOCK_SCALE

	mesh_inst.position = Vector3(v_pos) * Vector3(chunkSize) * BLOCK_SCALE

	add_child(mesh_inst)

	# collision
	mesh_inst.create_trimesh_collision()

	# replace old chunk mesh if rebuilding
	if loadedChunks[v_pos] != null:
		loadedChunks[v_pos].queue_free()

	loadedChunks[v_pos] = mesh_inst


func get_index(x: int, y: int, z: int) -> int:

	return (
		x +
		(chunkSize.x * z) +
		(chunkSize.x * chunkSize.z * y)
	)


func get_block(
	data: PackedInt32Array,
	x: int,
	y: int,
	z: int
) -> int:

	if x < 0:
		return 0

	if y < 0:
		return 0

	if z < 0:
		return 0

	if x >= chunkSize.x:
		return 0

	if y >= chunkSize.y:
		return 0

	if z >= chunkSize.z:
		return 0

	return data[get_index(x, y, z)]


func draw_visible_faces(
	st: SurfaceTool,
	data: PackedInt32Array,
	pos: Vector3i,
	id: int
):

	var colors = [
		Color(0.84, 0.55, 0.0),
		Color(0.37, 0.12, 0.79),
		Color(0.52, 0.96, 1.0)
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

	st.set_color(colors[id])

	for i in range(6):

		var n = pos + dirs[i]

		# face culling
		if get_block(data, n.x, n.y, n.z) != 0:
			continue

		var f = faces[i]

		for t in [0,1,2,0,2,3]:

			st.add_vertex(
				Vector3(pos) + verts[f[t]]
			)


func set_block(
	world_pos: Vector3,
	new_id: int
):

	var voxel_pos = (
		world_pos / BLOCK_SCALE
	).floor()

	var chunk_pos := Vector3i(
		floor(voxel_pos.x / chunkSize.x),
		floor(voxel_pos.y / chunkSize.y),
		floor(voxel_pos.z / chunkSize.z)
	)

	chunk_pos.x = posmod(
		chunk_pos.x,
		WORLDSIZE.x
	)

	chunk_pos.z = posmod(
		chunk_pos.z,
		WORLDSIZE.y
	)

	if !chunkData.has(chunk_pos):
		return

	var local_pos := Vector3i(
		posmod(voxel_pos.x, chunkSize.x),
		posmod(voxel_pos.y, chunkSize.y),
		posmod(voxel_pos.z, chunkSize.z)
	)

	var data: PackedInt32Array = chunkData[chunk_pos]

	data[
		get_index(
			local_pos.x,
			local_pos.y,
			local_pos.z
		)
	] = new_id

	finalize_chunk(chunk_pos, data)
