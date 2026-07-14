extends Node
## this class makes chunks out of surface tool, whichs makes faces for effiecentcy
class_name ChunkMaker
## contains all generated and currently in use chunks,
@export var container:Node3D 
## the material the chunks will use, set albedo to vertex color to see color
@export var chunkMaterial:StandardMaterial3D
## size of chunks in blocks to determine what a chunk is dimensionallu

@export var terrarainNoise:FastNoiseLite = FastNoiseLite.new()
@export var moistNoise:FastNoiseLite = FastNoiseLite.new()
@export var heatNoise:FastNoiseLite = FastNoiseLite.new()
signal chunk_done
@onready var bedrock:int = GlobalData.blockDatabase.find(load("res://resources/blocks/bluest_block.tres"))
@onready var air:int = GlobalData.blockDatabase.find(load("res://resources/blocks/air_block.tres"))
## makes chunk data out of ints, many ints into a 1d array
func make_chunk_data(world:Dictionary,chunkPos:Vector3i):
		var data:Array[int]
		data.resize( World.chunkSize.x  *  World.chunkSize.y  *  World.chunkSize.z )
		for z in range(World.chunkSize.z):
			for x in range(World.chunkSize.x):
				var gX:int = floori(x + (chunkPos.x * World.chunkSize.x))
				var gZ:int = floori(z + (chunkPos.z * World.chunkSize.z))
				var moist:float = moistNoise.get_noise_2d(gX,gZ)
				var heat:float = heatNoise.get_noise_2d(gX,gZ)
				var biome:Dictionary = get_biome(heat,moist)
				var height:int = floori(biome.get("height_amplitude",1.0) + terrarainNoise.get_noise_2d(gX,gZ) * 16 + biome.get("base_height",1.0))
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
					var gY:int = y + (chunkPos.y * World.chunkSize.y)
					
					var blockId:int = air
					var depth:int = height - gY 
					if gY < height:
						if depth == 1:
							blockId = biome["surface"]
						elif depth >= 2 && depth < 6:
							blockId = biome["subsurface"]
						elif depth >= 6 && depth < 16:
							blockId = biome["deep"]
						else :
							blockId = bedrock

					data[ x + (y * World.chunkSize.x ) + (z * World.chunkSize.x * World.chunkSize.y)] =blockId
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
	var st_collision:SurfaceTool = SurfaceTool.new()
	st_collision.begin(Mesh.PRIMITIVE_TRIANGLES)
	chunk.position = Vector3i(pos) * World.chunkSize
	chunk.name = str(pos)
	print("made chunk at " + str(pos))
	for i in range(chunkData.size()):
		var blockPosition:Vector3i = get_chunk_block_data_position(i)
		if chunkData[i] != air:
			make_block(world,pos,chunkData,st,st_collision,blockPosition)
	st.index()
	st.set_material(chunkMaterial)
	st.generate_normals()
	var mesh:ArrayMesh = st.commit()
	var staticBody:StaticBody3D = StaticBody3D.new()
	var collisionShape:CollisionShape3D = CollisionShape3D.new()
	meshInstance.position = Vector3.ZERO
	meshInstance.mesh = mesh
	meshInstance.extra_cull_margin = 10.0
	var collisionMesh:ArrayMesh = st_collision.commit()
	collisionShape.shape = collisionMesh.create_trimesh_shape()
	staticBody.add_child(collisionShape)
	container.add_child(chunk)
	chunk.add_child(meshInstance)
	chunk.add_child(staticBody)
	chunk_done.emit()
	return chunk
func make_block(world:Dictionary, chunkPos:Vector3i, chunkData:Array[int], st:SurfaceTool, collision_st, pos:Vector3i) -> void:
	var current_index: int = pos.x + (pos.y * World.chunkSize.x) + (pos.z * World.chunkSize.x * World.chunkSize.y)
	if current_index < 0 or current_index >= chunkData.size(): return
	
	var block:int = chunkData[current_index]
	if block == air: return
	
	var blockData:BlockData = GlobalData.blockDatabase[block]
	if blockData.visible == false && blockData.collision == false: return

	var sx: int = World.chunkSize.x
	var sy: int = World.chunkSize.y
	var sz: int = World.chunkSize.z
	var xy_stride: int = sx * sy

	var neighbors = [
		Vector3i(pos.x, pos.y + 1, pos.z), # UP
		Vector3i(pos.x, pos.y - 1, pos.z), # DOWN
		Vector3i(pos.x + 1, pos.y, pos.z), # RIGHT
		Vector3i(pos.x - 1, pos.y, pos.z), # LEFT
		Vector3i(pos.x, pos.y, pos.z + 1), # BACK
		Vector3i(pos.x, pos.y, pos.z - 1)  # FORWARD
	]
	
	var chunk_offsets = [
		Vector3i(0, 1, 0),  # UP
		Vector3i(0, -1, 0), # DOWN
		Vector3i(1, 0, 0),  # RIGHT
		Vector3i(-1, 0, 0), # LEFT
		Vector3i(0, 0, 1),  # BACK
		Vector3i(0, 0, -1)  # FORWARD
	]

	for i in range(6):
		var p = neighbors[i]
		var is_transparent: bool = false

		# OUT-OF-BOUNDS NEIGHBOR CHECK
		if p.x < 0 or p.x >= sx or p.y < 0 or p.y >= sy or p.z < 0 or p.z >= sz:
			var nChunk = chunkPos + chunk_offsets[i]
			if not world.has(nChunk) or world[nChunk].is_empty(): 
				is_transparent = true
			else:
				var nData = world[nChunk]
				var lx = posmod(p.x, sx)
				var ly = posmod(p.y, sy)
				var lz = posmod(p.z, sz)
				var n_index = lx + (ly * sx) + (lz * xy_stride)
				
				if n_index >= 0 and n_index < nData.size():
					var n_id = nData[n_index]
					if n_id == air:
						is_transparent = true
					elif n_id >= 0 and n_id < GlobalData.blockDatabase.size():
						is_transparent = !GlobalData.blockDatabase[n_id].visible
					else:
						is_transparent = true
				else:
					is_transparent = true
		
		# INTERNAL NEIGHBOR CHECK
		else:
			var internal_index = p.x + (p.y * sx) + (p.z * xy_stride)
			if internal_index >= 0 and internal_index < chunkData.size():
				var n_id = chunkData[internal_index]
				if n_id == air:
					is_transparent = true
				elif n_id >= 0 and n_id < GlobalData.blockDatabase.size():
					is_transparent = !GlobalData.blockDatabase[n_id].visible
				else:
					is_transparent = true
			else:
				is_transparent = true
			
		if is_transparent == true:
			if blockData.visible == true:
				make_face(st, pos, i, blockData.id)
			if blockData.collision == true:
				make_face(collision_st, pos, i, blockData.id)# Simple helper for wrapping coordinates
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
	var totalTilesY:float = 9.0
	var tileX:int = id % int(totalTilesX)
	@warning_ignore("integer_division")
	var tileY:int = id / int(totalTilesY)
	var tileWidth:float = 1.0 / totalTilesX
	var tileHeight:float = 1.0 / totalTilesY
	var l:float = tileX * tileWidth
	var r:float = l + tileWidth
	var t:float = tileY * tileHeight
	var b:float = t + tileHeight

			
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

## get biome
func get_biome(heat: float, moisture: float) -> Dictionary:
	# Note: Replace the load() paths with your actual block resources for Sand, Snow, etc.
	# Using your existing blocks as fallbacks where applicable.
	
	if heat > 0.2:
		if moisture < -0.2:
			# DESERT
			return {
				"name": "AHHHH Desert",
				"surface": GlobalData.blockDatabase.find(load("res://resources/blocks/red_clay_block.tres")), # Swap with sand later
				"subsurface": GlobalData.blockDatabase.find(load("res://resources/blocks/stone_block.tres")), # Swap with sandstone later\			
				"deep": GlobalData.blockDatabase.find(load("res://resources/blocks/stone_block.tres")),
				"base_height": 4.0,       # Lower baseline
				"height_amplitude": 4.0   # Flatter terrain
			}
		else:
			# JUNGLE / TROPICAL
			return {
				"name": "Warm Jungle",
				"surface": GlobalData.blockDatabase.find(load("res://resources/blocks/greenest_grass_block.tres")),
				"subsurface": GlobalData.blockDatabase.find(load("res://resources/blocks/red_clay_block.tres")), # Swap with dirt later
				"deep": GlobalData.blockDatabase.find(load("res://resources/blocks/stone_block.tres")),
				"base_height": 8.0,
				"height_amplitude": 12.0  # More varied terrain
			}
	elif heat < -0.2:
		# SNOW / TUNDRA
		return {
			"name": "Icy Tundra",
			"surface": GlobalData.blockDatabase.find(load("res://resources/blocks/bluest_block.tres")), # Swap with snow later
			"subsurface": GlobalData.blockDatabase.find(load("res://resources/blocks/stone_block.tres")),
			"deep": GlobalData.blockDatabase.find(load("res://resources/blocks/water_block.tres")),
			"base_height": 12.0,      # Higher baseline
			"height_amplitude": 16.0  # Mountainous
		}
	else:
		# PLAINS / FOREST (Default)
		return {
			"name": "Boring Rolling Hills",
			"surface": GlobalData.blockDatabase.find(load("res://resources/blocks/grass_block.tres")),
			"subsurface": GlobalData.blockDatabase.find(load("res://resources/blocks/dirt_block.tres")), # Swap with dirt later
			"deep": GlobalData.blockDatabase.find(load("res://resources/blocks/stone_block.tres")),
			"base_height": 6.0,
			"height_amplitude": 0.0
		}
