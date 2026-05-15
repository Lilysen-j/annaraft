extends Node
## this class makes chunks out of surface tool, whichs makes faces for effiecentcy
class_name ChunkMaker
## contains all generated and currently in use chunks,
@export var container:Node3D 
## the material the chunks will use, set albedo to vertex color to see color
@export var chunkMaterial:StandardMaterial3D
## size of chunks in blocks to determine what a chunk is dimensionallu
var chunkSize:Vector3i = Vector3i(16,16,16)
@export var noise:FastNoiseLite = FastNoiseLite.new()
## chunkposition of chunk
## first in array is type of block in it, that determines color / texture
## second in array is face direction
var data:Dictionary[Vector3i,Array] = {}
## this is the data genreator of the chunk
func make_chunk_data():
	noise.noise_type = [noise.TYPE_CELLULAR,noise.TYPE_PERLIN].pick_random()
	for z in range(chunkSize.z):
		for x in range(chunkSize.x):
			for y in range(chunkSize.y):
				var noisePos = noise.get_noise_3d(x,y,z)
				var direction:int = 0
				var directionArray =  [Vector3.BACK,Vector3.FORWARD,Vector3.LEFT,Vector3.RIGHT,Vector3.UP,Vector3.DOWN]
				for i in directionArray:
					if data.get( i * floori(noisePos),[0,0])[0] == 0:
						match  direction:
							Vector3.BACK:
								direction = 5
							Vector3.FORWARD:
								direction = 4
							Vector3.LEFT:
								direction = 3
							Vector3.RIGHT:
								direction = 2
							Vector3.DOWN:
								direction = 1
							Vector3.UP:
								direction = 0
							_:
								direction = 7
						data.get_or_add(floori(noisePos),[1,direction])
					else: 
						data.get_or_add(floori(noisePos),[-1,direction])
					
	print("made chunk data")
## makes a chunk from a position, usually based off chunksize
## returns node that contains chunk so you can delete it once it goes out of scope
## this is the visual of the chunk
func make_chunk(pos:Vector3i) -> Node3D:
	make_chunk_data()
	## node that contains the data for the chunk
	var chunk:Node3D = Node3D.new()
	## the mesh instance, what allows you to see the chunks
	var meshInstance:MeshInstance3D = MeshInstance3D.new()
	var st:SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	chunk.position = pos
	for i in data:
			make_block(st,i,data.get(i)[1],data.get(i)[0])

	st.generate_normals()
	var mesh:ArrayMesh = st.commit()
	meshInstance.position = pos
	meshInstance.mesh = mesh
	container.add_child(chunk)
	chunk.add_child(meshInstance)
	print("<adee made chunk")
	return chunk
## makes a block
func make_block(st:SurfaceTool, pos:Vector3,face:int,color:int) -> void:
	var blockColor:Color
	match color:
		0:
			blockColor = Color.WHEAT
		1:
			blockColor = Color.ALICE_BLUE
	make_face(st,pos,face,blockColor)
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
