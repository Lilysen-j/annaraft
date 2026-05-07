extends CharacterBody3D
class_name Player

@export var camera:Camera3D
@export var sensitivity:int = 40
@export var world:World
var playerChunkCords:Vector3 = Vector3.ZERO
@export var SPEED:int = 2
@export var JUMP:int = 5
@onready var raycast:RayCast3D = camera.get_node("RayCast3D")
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
	if event is InputEventMouseButton and event.pressed:
		if raycast.is_colliding():
			var hit_pos = raycast.get_collision_point()
			var hit_normal = raycast.get_collision_normal()
			
			if event.button_index == MOUSE_BUTTON_LEFT:
				# BREAKING: Move slightly INSIDE the block so we hit the data
				var break_pos = hit_pos - (hit_normal * 0.1)
				world.set_block(break_pos, 0) # 0 = Air
				
			elif event.button_index == MOUSE_BUTTON_RIGHT:
				# PLACING: Move slightly OUTSIDE the block into empty space
				var place_pos = hit_pos + (hit_normal * 0.1)
				world.set_block(place_pos, 1) # 1 = Stone (or your active block)
