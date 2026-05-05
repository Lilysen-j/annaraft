extends CharacterBody3D
class_name Player

@export var camera:Camera3D
@export var sensitivity:int = 40
var playerChunkCords:Vector3i = Vector3i.ZERO
const SPEED = 10

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	
	var inputVector:Vector2 = Input.get_vector("move_left","move_right","move_up","move_down")
	var direction:Vector3 = transform.basis * Vector3(inputVector.x,0,inputVector.y).normalized()
	if Input.is_action_just_pressed("move_left") || Input.is_action_just_pressed("move_right") || Input.is_action_just_pressed("move_up") || Input.is_action_just_pressed("move_down") || Input.is_action_just_pressed("move_jump") || Input.is_action_just_pressed("move_interact"):
		if direction:
			velocity =  direction * SPEED
		if Input.is_action_just_pressed("move_jump") && is_on_floor():
			velocity.y = SPEED * delta
	else:
		velocity = velocity.move_toward(Vector3(0,0,0),delta * SPEED) 
	move_and_slide()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
			rotation.y -= event.relative.x / sensitivity
			camera.rotation.x -= event.relative.y / sensitivity
			camera.rotation.x = clamp(camera.rotation.x,deg_to_rad(-90),deg_to_rad(90))
