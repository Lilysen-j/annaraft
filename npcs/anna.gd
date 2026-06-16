extends CharacterBody3D
## the guide npc from annaraft, the viedo game
class_name AnnaGuideNpc
## where spawn position is, like where it spawns
@export var spawnPosition:Vector3i
## if special npc, dont disappear when unloading
@export var isSpecialNpc:bool = false
signal send_message(mes:String)
var messages:Array[String] = ["!"]
var currentMessage:String
func _ready() -> void:
	position.y = 64
	
func reset_to_home() -> void:
	global_position = spawnPosition
	velocity = Vector3.ZERO

func make_new_message() -> void:
	currentMessage = messages.pick_random()
	
func interact() -> void:
	send_message.emit(currentMessage)
