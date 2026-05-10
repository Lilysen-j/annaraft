extends Node3D
## the world, main class of game apart from menu
class_name World
## the player
@export var player: Player
## material of chunk
@export var material: StandardMaterial3D
@export var seedName:String = "ANNARAFT"

var tickTimer := Timer.new()

@export var terrain:VoxelTerrain
func _ready():
	terrain.material_override = material

	

#	pass
