extends Node
## this class makes chunks out of surface tool, whichs makes faces for effiecentcy
class_name ChunkMaker
## contains all generated and currently in use chunks,
@export var container:Node3D 
## the material the chunks will use, set albedo to vertex color to see color
@export var chunkMaterial:StandardMaterial3D
## size of chunks in blocks to determine what a chunk is dimensionallu

@export var noise:FastNoiseLite = FastNoiseLite.new()
## chunkposition of chunk
## first in array is type of block in it, that determines color / texture
## second in array is face direction

## this is the data genreator of the chunk
func set_chunk_data_index(data:Array[int],x:int,y:int,z:int,type:int) -> void:
	data.set(x + (z * 16 ) + (y * 16 * 16),type)
func make_chunk_data(world:Dictionary,chunkPos:Vector3i):
	var data:Array[int] = []
	data.resize(4096)
	noise.noise_type = [noise.TYPE_PERLIN].pick_random()
	noise.frequency = 0.2
	for z in range(World.chunkSize.z):
		for y in range(World.chunkSize.y):
			for x in range(World.chunkSize.x):
				var noisePos = noise.get_noise_3d(x,y,z)
				if noisePos > 0.4:
					set_chunk_data_index(data,x,y,z,0)
				else:
					set_chunk_data_index(data,x,y,z,1)

	world.get_or_add(chunkPos,data)
		

## makes a chunk from a position, usually based off chunksize
## returns node that contains chunk so you can delete it once it goes out of scope
## this is the visual of the chunk
func make_chunk(world:Dictionary,pos:Vector3i) -> Node3D:
	## node that contains the data for the chunk
	var chunk:Node3D = Node3D.new()
	## the mesh instance, what allows you to see the chunks
	var meshInstance:MeshInstance3D = MeshInstance3D.new()
	var st:SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	chunk.position = pos * World.chunkSize.x
	for i in world:
			make_block(st,world[i]["position"],i["color"])
			
	st.generate_normals()
	var mesh:ArrayMesh = st.commit()
	meshInstance.position = pos
	meshInstance.mesh = mesh
	container.add_child(chunk)
	chunk.add_child(meshInstance)
	print("<adee made chunk")
	return chunk
## makes a block
func make_block(st:SurfaceTool, pos:Vector3,color:int) -> void:
	var blockColor:Color
	match color:
		0:
			blockColor = Color.WHEAT
		1:
			blockColor = Color.ALICE_BLUE
	for i in 5:
		make_face(st,pos,i,blockColor)
	#print("made block at " + str(pos))
	
## makes a face from passed in surfacetool
## NOTE: 0 is top, 1 is bottom, 2 is right, 3 is left, 4 is front, 5 is back
func make_face(st:SurfaceTool,pos:Vector3, face:int, color:Color) -> void:
	st.set_color(color)
	st.set_uv(Vector2.ZERO)
	st.set_material(chunkMaterial)
	match face:
		# top
		0:
			st.add_vertex(pos + Vector3(0,0,0))
			st.add_vertex(pos + Vector3(1,0,0))
			st.add_vertex(pos + Vector3(1,0,1))
			st.add_vertex(pos + Vector3(0,0,0))
			st.add_vertex(pos + Vector3(1,0,1))
			st.add_vertex(pos + Vector3(0,0,1))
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
			st.add_vertex(pos + Vector3(1,1,0))
			st.add_vertex(pos + Vector3(1,1,1))
			st.add_vertex(pos + Vector3(1,0,0))
			st.add_vertex(pos + Vector3(1,1,1))
			st.add_vertex(pos + Vector3(1,0,1))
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
			st.add_vertex(pos + Vector3(1,1,0))
			st.add_vertex(pos + Vector3(0,1,0))
			st.add_vertex(pos + Vector3(0,0,0))
			st.add_vertex(pos + Vector3(1,0,0))
			st.add_vertex(pos + Vector3(1,1,0))
