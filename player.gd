extends CharacterBody3D
class_name Player

@export var camera:Camera3D
@export var sensitivity:int = 40

@export var sfxPlayer:AudioStreamPlayer2D
@export var SPEED:int = 5
@export var JUMP:int = 5
@export var raycast:RayCast3D

signal block_broken(pos:Vector3i)
signal block_placed(pos:Vector3i,id:int)
func _ready() -> void:
	GlobalUI.closed_inventory.connect(is_menu_or_inventory_closed)
	GlobalUI.closed_menu.connect(is_menu_or_inventory_closed)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	var inputVector:Vector2 = Input.get_vector("move_left","move_right","move_up","move_down")
	var inputAxis:float = Input.get_axis("move_jump","move_interact")
	var footstepSounds = [load("res://sfx/Mutant1.wav"),load("res://sfx/Mutant2.wav"),load("res://sfx/Mutant3.wav"),load("res://sfx/Mutant.wav")]
	if !is_on_floor() && motion_mode != MotionMode.MOTION_MODE_FLOATING:
			velocity += get_gravity() * delta
	var direction:Vector3 = transform.basis * Vector3(inputVector.x,0,inputVector.y).normalized()
	if inputVector || inputAxis:
		if direction:
			play_sound(footstepSounds.pick_random(),true)
			velocity.x =  direction.x * SPEED
			velocity.z =  direction.z * SPEED
		if Input.is_action_just_pressed("move_jump") && is_on_floor():
			velocity.y = JUMP
			play_sound(load("res://sfx/Mutant1.wav"),true)
	else:
		velocity.x = move_toward(velocity.x,0,delta * SPEED)
		velocity.z = move_toward(velocity.z,0,delta * SPEED)
	move_and_slide()

func _input(event: InputEvent) -> void:
	
	if event.is_action_pressed("open_menu"):
		play_sound(load("res://sfx/LongBlip.wav"))
		GlobalUI.showed_menu.emit()
		
	if event.is_action_pressed("open_inventory"):
		Input.mouse_mode = Input.MOUSE_MODE_CONFINED
		play_sound(load("res://sfx/Blip4.wav"))
		GlobalUI.showed_inventory.emit()
	
	if event.is_action_pressed("move_break"):
		if raycast.is_colliding():
			print("break " + str(raycast.get_collision_point() - (raycast.get_collision_normal() * 0.10)))
			block_broken.emit(raycast.get_collision_point() - (raycast.get_collision_normal() * 0.10))
	if event.is_action_pressed("move_interact"):
		print("place " +str(raycast.get_collision_point() + (raycast.get_collision_normal() * 0.10)))
		block_placed.emit(raycast.get_collision_point() + (raycast.get_collision_normal() * 0.10),0)
	if event is InputEventMouseMotion:
			rotation.y -= event.relative.x / sensitivity
			camera.rotation.x -= event.relative.y / sensitivity
			camera.rotation.x = clamp(camera.rotation.x,deg_to_rad(-90),deg_to_rad(90))

func is_menu_or_inventory_closed() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func play_sound(sfx:AudioStream,pitchRandom:bool = false) -> void:
	sfxPlayer.stream = sfx
	if pitchRandom == true:
		sfxPlayer.pitch_scale = randf_range(0.8,2.0)
	sfxPlayer.play()
