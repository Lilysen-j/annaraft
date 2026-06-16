extends CharacterBody3D
## a npc
class_name GenericNpc

## if special npc, dont disappear when unloading
@export var isSpecialNpc:bool = false
signal send_message(mes:String,name:String)
var messages:Array[String] = ["!"]
var currentMessage:String
func _ready() -> void:
	position.y = 64
	
func reset_to_home() -> void:
	velocity = Vector3.ZERO

func make_new_message() -> void:
	currentMessage = messages.pick_random()
	
func interact() -> void:
	send_message.emit(currentMessage)
