extends Node
## this class makes chunks out of surface tool, whichs makes faces for effiecentcy
class_name ChunkMaker
## contains all generated and currently in use chunks,
@export var container:Node3D 
## the material the chunks will use, set albedo to vertex color to see color
@export var chunkMaterial:StandardMaterial3D
## size of chunks in blocks to determine what a chunk is dimensionallu

@export var noise:FastNoiseLite = FastNoiseLite.new()

signal chunk_done

## makes chunk data out of ints, many ints into a 1d array
func make_chunk_data(world:Dictionary,chunkPos:Vector3i):
	var data:Array[int]
	data.resize( World.chunkSize.x  *  World.chunkSize.y  *  World.chunkSize.z )
	for z in range(World.chunkSize.z):
		for x in range(World.chunkSize.x):
			var gX = x + (chunkPos.x * World.chunkSize.x)
			var gZ = z + (chunkPos.z * World.chunkSize.z)
			var height = noise.get_noise_2d(gX,gZ) * 8 + 32
				#flat
				#if gY <= 0:
					#set_chunk_data_index(data,x,y,z,1)
				#else:
					#set_chunk_data_index(data,x,y,z,0)
				
				# one block test
				#if gX == 8 && gY == 0 && gZ == 8:
					#set_chunk_data_index(data,x,y,z,1)
				#else:
						#set_chunk_data_index(data,x,y,z,0)
				#noise
			for y in range(World.chunkSize.y):
				var gY = y + (chunkPos.y * World.chunkSize.y)
				if gY >= height + 120 && gY <= height + 125:
					set_chunk_data_index(data,x,y,z,[4,0].pick_random())
				elif gY <= height &&  gY >= height - 6:
					set_chunk_data_index(data,x,y,z,[2,3,4,5].pick_random())
				elif gY <= height - 7 &&  gY >= height - 30:
					set_chunk_data_index(data,x,y,z,8)
				elif gY <= height - 30 && gY >= height - 60:
					set_chunk_data_index(data,x,y,z,2)
				else:
					set_chunk_data_index(data,x,y,z,0)
	world.get_or_add(chunkPos,data)
		

## makes a chunk from a position, usually based off chunksize
## returns node that contains chunk so you can delete it once it goes out of scope
## this is the visual of the chunk
func make_chunk_visual(world:Dictionary, chunkData:Array[int],pos:Vector3i) -> Node3D:
	## node that contains the data for the chunk
	var chunk:Node3D = Node3D.new()
	## the mesh instance, what allows you to see the chunks
	var meshInstance:MeshInstance3D = MeshInstance3D.new()
	var st:SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	chunk.position = Vector3i(pos) * World.chunkSize
	print("made chunk at " + str(pos))
	for i in range(chunkData.size()):
		if chunkData[i]:
			var blockPosition = get_chunk_block_data_position(i)
			make_block(world,pos,chunkData,st,blockPosition)
		elif chunkData[i] == 0:
			pass
	st.set_material(chunkMaterial)
	st.generate_normals()
	var mesh:ArrayMesh = st.commit()
	var staticBody:StaticBody3D = StaticBody3D.new()
	var collisionShape:CollisionShape3D = CollisionShape3D.new()
	meshInstance.position = Vector3.ZERO
	meshInstance.mesh = mesh
	meshInstance.extra_cull_margin = 10.0
	collisionShape.shape = mesh.create_trimesh_shape()
	staticBody.add_child(collisionShape)
	container.add_child(chunk)
	chunk.add_child(meshInstance)
	chunk.add_child(staticBody)
	chunk_done.emit()
	return chunk
	

func make_block(world:Dictionary, chunkPos:Vector3i, chunkData:Array[int], st:SurfaceTool, pos:Vector3i) -> void:
	var blockData:int = chunkData[get_chunk_data_index(pos.x, pos.y, pos.z)]
	if blockData == 0: return

	# Helper to check if a position is air
	var _is_air = func(p: Vector3i, cp: Vector3i):
		# 1. Check if the neighbor coordinate is OUT of the current chunk bounds
		if p.x < 0 or p.x >= World.chunkSize.x or \
		   p.y < 0 or p.y >= World.chunkSize.y or \
		   p.z < 0 or p.z >= World.chunkSize.z:
			
			# Calculate which neighbor chunk this block belongs to
			var nChunk = cp + Vector3i(
				-1 if p.x < 0 else (1 if p.x >= World.chunkSize.x else 0),
				-1 if p.y < 0 else (1 if p.y >= World.chunkSize.y else 0),
				-1 if p.z < 0 else (1 if p.z >= World.chunkSize.z else 0)
			)
			
			if not world.has(nChunk): return true
			
			var nData = world[nChunk]
			# Wrap coordinates for the neighbor chunk
			var localP = Vector3i(posi(p.x, World.chunkSize.x), posi(p.y, World.chunkSize.y), posi(p.z, World.chunkSize.z))
			return nData[get_chunk_data_index(localP.x, localP.y, localP.z)] == 0
		
		# 2. If it is INSIDE, just check the current chunk data
		return chunkData[get_chunk_data_index(p.x, p.y, p.z)] == 0

	# Directions: 0:Top, 1:Bottom, 2:Right, 3:Left, 4:Back, 5:Front
	var neighbors = [pos+Vector3i.UP, pos+Vector3i.DOWN, pos+Vector3i.RIGHT, pos+Vector3i.LEFT, pos+Vector3i.BACK, pos+Vector3i.FORWARD]
	for i in range(6):
		if _is_air.call(neighbors[i], chunkPos):
			make_face(st, pos, i, blockData)

# Simple helper for wrapping coordinates
func posi(val: int, size: int) -> int:
	return (val % size + size) % size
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
func make_face(st:SurfaceTool,pos:Vector3, face:int, id:int) -> void:
	var totalTilesX:float = 9.0
	var tileWidth:float = 1.0 / totalTilesX
	var l:float = id * tileWidth
	var r:float = l + tileWidth
	var t:float = 0.0
	var b:float = 1.0

			
	match face:
		# 0: TOP (+Y)
		0:
			st.set_uv(Vector2(r, b)); st.add_vertex(pos + Vector3(1, 1, 1))
			st.set_uv(Vector2(l, b)); st.add_vertex(pos + Vector3(0, 1, 1))
			st.set_uv(Vector2(l, t)); st.add_vertex(pos + Vector3(0, 1, 0))
			
			st.set_uv(Vector2(r, t)); st.add_vertex(pos + Vector3(1, 1, 0))
			st.set_uv(Vector2(r, b)); st.add_vertex(pos + Vector3(1, 1, 1))
			st.set_uv(Vector2(l, t)); st.add_vertex(pos + Vector3(0, 1, 0))

		# 1: BOTTOM (-Y)
		1:
			st.set_uv(Vector2(r, t)); st.add_vertex(pos + Vector3(1, 0, 0))
			st.set_uv(Vector2(l, t)); st.add_vertex(pos + Vector3(0, 0, 0))
			st.set_uv(Vector2(l, b)); st.add_vertex(pos + Vector3(0, 0, 1))
			
			st.set_uv(Vector2(r, b)); st.add_vertex(pos + Vector3(1, 0, 1))
			st.set_uv(Vector2(r, t)); st.add_vertex(pos + Vector3(1, 0, 0))
			st.set_uv(Vector2(l, b)); st.add_vertex(pos + Vector3(0, 0, 1))

		# 2: RIGHT (+X)
		2:
			st.set_uv(Vector2(l, t)); st.add_vertex(pos + Vector3(1, 1, 1))
			st.set_uv(Vector2(r, t)); st.add_vertex(pos + Vector3(1, 1, 0))
			st.set_uv(Vector2(r, b)); st.add_vertex(pos + Vector3(1, 0, 0))
			
			st.set_uv(Vector2(l, b)); st.add_vertex(pos + Vector3(1, 0, 1))
			st.set_uv(Vector2(l, t)); st.add_vertex(pos + Vector3(1, 1, 1))
			st.set_uv(Vector2(r, b)); st.add_vertex(pos + Vector3(1, 0, 0))

		# 3: LEFT (-X)
		3:
			st.set_uv(Vector2(r, t)); st.add_vertex(pos + Vector3(0, 1, 0))
			st.set_uv(Vector2(l, t)); st.add_vertex(pos + Vector3(0, 1, 1))
			st.set_uv(Vector2(l, b)); st.add_vertex(pos + Vector3(0, 0, 1))
			
			st.set_uv(Vector2(r, b)); st.add_vertex(pos + Vector3(0, 0, 0))
			st.set_uv(Vector2(r, t)); st.add_vertex(pos + Vector3(0, 1, 0))
			st.set_uv(Vector2(l, b)); st.add_vertex(pos + Vector3(0, 0, 1))

		# 4: BACK (+Z)
		4:
			st.set_uv(Vector2(r, t)); st.add_vertex(pos + Vector3(0, 1, 1))
			st.set_uv(Vector2(l, t)); st.add_vertex(pos + Vector3(1, 1, 1))
			st.set_uv(Vector2(l, b)); st.add_vertex(pos + Vector3(1, 0, 1))
			
			st.set_uv(Vector2(r, b)); st.add_vertex(pos + Vector3(0, 0, 1))
			st.set_uv(Vector2(r, t)); st.add_vertex(pos + Vector3(0, 1, 1))
			st.set_uv(Vector2(l, b)); st.add_vertex(pos + Vector3(1, 0, 1))


		# 5: FRONT (-Z)
		5:
			st.set_uv(Vector2(l, t)); st.add_vertex(pos + Vector3(1, 1, 0))
			st.set_uv(Vector2(r, t)); st.add_vertex(pos + Vector3(0, 1, 0))
			st.set_uv(Vector2(r, b)); st.add_vertex(pos + Vector3(0, 0, 0))
			
			st.set_uv(Vector2(l, b)); st.add_vertex(pos + Vector3(1, 0, 0))
			st.set_uv(Vector2(l, t)); st.add_vertex(pos + Vector3(1, 1, 0))
			st.set_uv(Vector2(r, b)); st.add_vertex(pos + Vector3(0, 0, 0))

			

## gets index of where data will be, the chunk
func get_chunk_data_index(x:int,y:int,z:int) -> int:
	var lx = posmod(x,World.chunkSize.x)
	var ly = posmod(y,World.chunkSize.y)
	var lz = posmod(z,World.chunkSize.z)
	return lx + (ly * World.chunkSize.x ) + (lz * World.chunkSize.x * World.chunkSize.y)
## sets where a block and it's data will be if calculated
func set_chunk_data_index(data:Array[int],x:int,y:int,z:int,type:int) -> void:
	data[ x + (y * World.chunkSize.x ) + (z * World.chunkSize.x * World.chunkSize.y)] =type
## get block vector3i from index
func get_chunk_block_data_position(index:int) -> Vector3i:
	var bx = index % World.chunkSize.x
	@warning_ignore("integer_division")
	var by = (index / World.chunkSize.x ) % World.chunkSize.y
	@warning_ignore("integer_division")
	var bz = index / (World.chunkSize.x * World.chunkSize.y)
	return Vector3i(bx,by,bz)
