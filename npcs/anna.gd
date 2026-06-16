extends CharacterBody3D
## the guide npc from annaraft, the viedo game
class_name AnnaGuideNpc
## where spawn position is, like where it spawns
@export var spawnPosition:Vector3i
## if special npc, dont disappear when unloading
@export var isSpecialNpc:bool = false
## send message in signal
@export var sprite:Sprite3D
signal sended_message(mes:String,personName:String)

var messages:Array[String] = ["You should use your blocks to build a statue of me.", "You're not good enough for me!", "Your better protect me.", "Don't punch me.", "*Anna kicks some rocks near you*"]
var personName:String = ["Anna","Annalith","Ann"].pick_random()
var currentMessage:String

func _ready() -> void:
	GlobalUI.end_dialog.connect(ended_dialog)
	add_to_group("specialNpcs")
	position.y = 64
	
func _process(delta: float) -> void:
	if !is_on_floor():
		velocity.y += get_gravity().y * delta
	else:
		velocity.y = 0
	if position.y < 0:
		position = spawnPosition
	move_and_slide()
func reset_to_home() -> void:
	global_position = spawnPosition
	velocity = Vector3.ZERO

func make_new_message() -> void:
	currentMessage = messages.pick_random()
	
func interact() -> void:
	make_new_message()
	sended_message.emit(currentMessage,personName)
	sprite.texture = preload("res://npcs/annatalkanimatedtexture.tres")
	GlobalUI.start_dialog.emit(personName,currentMessage)

func ended_dialog() -> void:
	sprite.texture = preload("res://images/npc_textures/annastand.png")
