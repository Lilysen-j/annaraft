extends Node
## this class makes chunks out of surface tool, whichs makes faces for effiecentcy
class_name ChunkMaker
## contains all generated and currently in use chunks,
@export var container:Node3D 
## the material the chunks will use, set albedo to vertex color to see color
@export var chunkMaterial:StandardMaterial3D
## size of chunks in blocks to determine what a chunk is dimensionallu
var chunkSize:Vector3i = Vector3i(16,16,16)



## makes a chunk from a position, usually based off chunksize
## returns node that contains chunk so you can delete it once it goes out of scope
func make_chunk(pos:Vector3i) -> Node3D:
	## node that contains the data for the chunk
	var chunk:Node3D = Node3D.new()
	## the mesh instance, what allows you to see the chunks
	var meshInstance:MeshInstance3D = MeshInstance3D.new()
	var st:SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	chunk.position = pos
	for z in range(chunkSize.z):
		for x in range(chunkSize.x):
			make_block(st,Vector3(x,0,z),Color.ALICE_BLUE)
	st.generate_normals()
	var mesh:ArrayMesh = st.commit()
	meshInstance.position = pos
	meshInstance.mesh = mesh
	container.add_child(chunk)
	chunk.add_child(meshInstance)
	return chunk
## makes a block
func make_block(st:SurfaceTool, pos:Vector3,color:Color) -> void:
	make_face(st,pos,2,color)
	print("made block at " + str(pos))
	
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
