extends Node
## this class makes chunks out of surface tool, whichs makes faces for effiecentcy
class_name ChunkMaker
## contains all generated and currently in use chunks,
@export var container:Node3D 
## the material the chunks will use, set albedo to vertex color to see color
@export var chunkMaterial:StandardMaterial3D
## size of chunks in blocks to determine what a chunk is dimensionallu

@export var noise:FastNoiseLite = FastNoiseLite.new()

var dataGlobal:Array[int]

## gets index of where data will be, the chunk
func get_chunk_data_index(x:int,y:int,z:int) -> int:
	return x + (z * 16 ) + (y * 16 * 16)
## sets where a block and it's data will be if calculated
func set_chunk_data_index(x:int,y:int,z:int,type:int) -> void:
	dataGlobal[x + (z * 16 ) + (y * 16 * 16)] =type
## get block vector3i from index
func get_chunk_block_data_position(index:int) -> Vector3i:
	var bx = index % 16
	@warning_ignore("integer_division")
	var by = (index / 16 / 16)
	@warning_ignore("integer_division")
	var bz = (index / 16 ) % 16
	return Vector3i(bx,by,bz)
## makes chunk data out of ints, many ints into a 1d array
func make_chunk_data(world:Dictionary,chunkPos:Vector3i):
	dataGlobal.resize(4096)
	for z in range(World.chunkSize.z):
		for y in range(World.chunkSize.y):
			for x in range(World.chunkSize.x):
				var noisePos = noise.get_noise_3d(x + chunkPos.x,y + chunkPos.y,z + + chunkPos.z)
				if noisePos > 0.4:
					set_chunk_data_index(x,y,z,0)
				else:
					set_chunk_data_index(x,y,z,1)

	world.get_or_add(chunkPos,dataGlobal)
		

## makes a chunk from a position, usually based off chunksize
## returns node that contains chunk so you can delete it once it goes out of scope
## this is the visual of the chunk
func make_chunk(pos:Vector3i) -> Node3D:
	## node that contains the data for the chunk
	var chunk:Node3D = Node3D.new()
	## the mesh instance, what allows you to see the chunks
	var meshInstance:MeshInstance3D = MeshInstance3D.new()
	var st:SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	chunk.position = Vector3i(pos) * 16
	for i in range(dataGlobal.size()):
		if dataGlobal[i] == 1:
			var blockPosition = get_chunk_block_data_position(i)
			make_block(st,blockPosition)
		elif dataGlobal[i] == 0:
			pass
	st.generate_normals()
	var mesh:ArrayMesh = st.commit()
	meshInstance.position = pos
	meshInstance.mesh = mesh
	container.add_child(chunk)
	chunk.add_child(meshInstance)
	print("<adee made chunk at" + str(pos))
	return chunk
	

## makes a block
func make_block(st:SurfaceTool, pos:Vector3) -> void:
	var blockColor:Color
	blockColor = Color.ALICE_BLUE
	var directionsSurrounding:Array[Vector3i] = [Vector3i.RIGHT,Vector3i.UP,Vector3i.DOWN,Vector3i.FORWARD,Vector3i.LEFT,Vector3i.BACK]
	for i in directionsSurrounding:
		## prevent out of bounds
		if i.x + pos.x < 0 || i.x + pos.x > 15:
			return
		if i.y + pos.y < 0 || i.y + pos.y > 15:
			return
		if i.z + pos.z < 0 || i.z + pos.z > 15:
			return
		@warning_ignore("narrowing_conversion")
		var neighborBlockData = dataGlobal[get_chunk_data_index(i.x + pos.x, i.y  + pos.y, i.z  + pos.z)]

		if neighborBlockData == 0:
			make_face(st,pos,convert_vector3_to_face(i),blockColor)
			print("made block at " + str(pos))
		elif neighborBlockData == 1:
			pass

func convert_vector3_to_face(direction:Vector3i) -> int:
	match direction:
		Vector3i.RIGHT:
			return 2
		Vector3i.UP:
			return 0
		Vector3i.DOWN:
			return 1
		Vector3i.BACK:
			return 4
		Vector3i.LEFT:
			return 3
		Vector3i.FORWARD:
			return 5
		_:
			return -1
## makes a face from passed in surfacetool
## NOTE: 0 is top, 1 is bottom, 2 is right, 3 is left, 4 is front, 5 is back
func make_face(st:SurfaceTool,pos:Vector3, face:int, color:Color) -> void:
	st.set_color(color)
	st.set_uv(Vector2.ZERO)
	st.set_material(chunkMaterial)
	match face:
		# top
		0:
			st.add_vertex(pos + Vector3(0,1,0))
			st.add_vertex(pos + Vector3(1,1,0))
			st.add_vertex(pos + Vector3(1,1,1))
			st.add_vertex(pos + Vector3(0,1,0))
			st.add_vertex(pos + Vector3(1,1,1))
			st.add_vertex(pos + Vector3(0,1,1))

			
		# bottom
		1:
			st.add_vertex(pos + Vector3(0,0,0))
			st.add_vertex(pos + Vector3(1,0,1))
			st.add_vertex(pos + Vector3(1,0,0))

			st.add_vertex(pos + Vector3(0,0,0))
			st.add_vertex(pos + Vector3(0,0,1))
			st.add_vertex(pos + Vector3(1,0,1))
		# right
		2:
			st.add_vertex(pos + Vector3(1,0,0))
			st.add_vertex(pos + Vector3(1,1,1))
			st.add_vertex(pos + Vector3(1,1,0))
			st.add_vertex(pos + Vector3(1,0,0))
			st.add_vertex(pos + Vector3(1,0,1))
			st.add_vertex(pos + Vector3(1,1,1))

		# left
		3:
			st.add_vertex(pos + Vector3(0,0,0))
			st.add_vertex(pos + Vector3(0,1,1))
			st.add_vertex(pos + Vector3(0,1,0))
			st.add_vertex(pos + Vector3(0,0,0))
			st.add_vertex(pos + Vector3(0,0,1))
			st.add_vertex(pos + Vector3(0,1,1))
		# front?? 
		4:
			st.add_vertex(pos + Vector3(0,0,1))
			st.add_vertex(pos + Vector3(0,1,1))
			st.add_vertex(pos + Vector3(1,1,1))
			st.add_vertex(pos + Vector3(0,0,1))
			st.add_vertex(pos + Vector3(1,1,1))
			st.add_vertex(pos + Vector3(1,0,1))
		# back??
		5:
			st.add_vertex(pos + Vector3(0,0,0))
			st.add_vertex(pos + Vector3(0,1,0))
			st.add_vertex(pos + Vector3(1,1,0))
			st.add_vertex(pos + Vector3(0,0,0))
			st.add_vertex(pos + Vector3(1,1,0))
			st.add_vertex(pos + Vector3(1,0,0))
