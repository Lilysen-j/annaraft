extends Resource
## this is a save for the entire world
## NOTE: THIS USES SNAKE_CASE EXCLUSIVLY
class_name WorldSave

# world
@export var world:Dictionary[Vector3i,Array]
@export var render_distance:Vector3i = Vector3i(2,2,2)
# this is in 1 meter blocks so 1 chunk is 4096 blocks
@export var chunk_size:Vector3i = Vector3i(8,8,8)
@export var world_seed:String = "ANNARAFT"
@export var items_spawned_array:Array[ItemData] = []
@export var world_name:String = "plus"
@export var use_local_time_in_seed:bool= false
@export var randomize_seed_with_numbers:bool = false
@export var world_size:Vector3i = Vector3i(8,8,8)
