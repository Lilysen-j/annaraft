extends CharacterBody3D
class_name Player
signal changed_player_chunk_coords
@export var camera:Camera3D
@export var sensitivity:int = 40

var playerChunkCords:Vector3 = Vector3.ZERO:
	set(value):
		if playerChunkCords != value:
			changed_player_chunk_coords.emit()
		playerChunkCords = value
		

@export var SPEED:int = 1
@export var JUMP:int = 2

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	
	var inputVector:Vector2 = Input.get_vector("move_left","move_right","move_up","move_down")
	var inputAxis:float = Input.get_axis("move_jump","move_interact")
	if !is_on_floor() && motion_mode != MotionMode.MOTION_MODE_FLOATING:
			velocity += get_gravity() * delta
	var direction:Vector3 = transform.basis * Vector3(inputVector.x,0,inputVector.y).normalized()
	if inputVector || inputAxis:
		if direction:
			velocity.x =  direction.x * SPEED
			velocity.z =  direction.z * SPEED
		if Input.is_action_just_pressed("move_jump") && is_on_floor():
			velocity.y = JUMP
	else:
		velocity.x = move_toward(velocity.x,0,delta * SPEED)
		velocity.z = move_toward(velocity.z,0,delta * SPEED)
		
	move_and_slide()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
			rotation.y -= event.relative.x / sensitivity
			camera.rotation.x -= event.relative.y / sensitivity
			camera.rotation.x = clamp(camera.rotation.x,deg_to_rad(-90),deg_to_rad(90))
