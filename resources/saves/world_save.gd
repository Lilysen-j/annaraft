extends Resource
## this is both a save for the entire world and the player
## NOTE: THIS USES SNAKE_CASE EXCLUSIVLY
class_name WorldSave

# world
var world:Dictionary[Vector3i,Array]
var render_distance:Vector3i = Vector3i(2,2,2)
# this is in 1 meter blocks so 1 chunk is 4096 blocks
var chunk_size:Vector3i = Vector3i(8,8,8)
var world_seed:String = "ANNARAFT"
var items_spawned_array:Array[ItemEntity] = []
var world_name:String = ""
var use_local_time_in_seed:bool= false
var randomize_seed_with_numbers:bool = false
