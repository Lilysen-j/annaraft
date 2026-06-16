extends CharacterBody3D
## the guide npc from annaraft, the viedo game
class_name AnnaGuideNpc
## where spawn position is, like where it spawns
@export var spawnPosition:Vector3i
## if special npc, dont disappear when unloading
@export var isSpecialNpc:bool = false
## send message in signal
signal send_message(mes:String)

var messages:Array[String] = ["You should use your blocks to build a statue of me.", "You're not good enough for me!", "Your better protect me.", "Don't punch me.", "*Anna kicks some rocks near you*"]

var currentMessage:String

func _ready() -> void:
	position.y = 64
	
func _process(delta: float) -> void:
	if !is_on_floor():
		velocity.y += get_gravity().y * delta
	else:
		velocity.y = 0
		
	move_and_slide()
func reset_to_home() -> void:
	global_position = spawnPosition
	velocity = Vector3.ZERO

func make_new_message() -> void:
	currentMessage = messages.pick_random()
	
func interact() -> void:
	send_message.emit(currentMessage)
