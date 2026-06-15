extends CharacterBody3D
class_name Player
## camera
@export var camera:Camera3D
## sensitivty of camera movement
@export var sensitivity:int = 40
## plays footset sounds, uses play_sound
@export var sfxPlayer:AudioStreamPlayer2D
## how fast the player moves
@export var SPEED:int = 5
## how far the player jumps
@export var JUMP:int = 5
## the break / place raycast
@export var raycast:RayCast3D

signal block_broken(pos:Vector3i)
signal block_placed(pos:Vector3i,id:int)
@export var mobileControlsPathCanvas:CanvasLayer
@export_category("inventory")
## the size of inventory in slots
@export var inventorySize:int = 20
## inventory, just a bunchh of ItemStorage that contains the data
@export var inventory:Array[ItemStorage]
## where you start in the inventory
@export var inventoryStart:int = 0
var currentlySelected:ItemStorage
var isInventoryOpen:bool = false
signal updated_inventory(inventory:Array[ItemStorage])
func _ready() -> void:
	if OS.get_name() == "Android" || OS.get_name() == "iOS":
		mobileControlsPathCanvas.show()
	else:
		mobileControlsPathCanvas.hide()
	inventory.resize(20)
	for i in inventory.size():
		var slot:ItemStorage = ItemStorage.new()
		slot.data = load("res://resources/items/air.tres")
		inventory[i] = slot
	currentlySelected = inventory[inventoryStart]
	GlobalUI.closed_inventory.connect(is_menu_or_inventory_closed)
	GlobalUI.closed_menu.connect(is_menu_or_inventory_closed)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	if position.y < 0:
		position.y = 40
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
		velocity.x = move_toward(velocity.x,0,delta * SPEED * 10)
		velocity.z = move_toward(velocity.z,0,delta * SPEED * 10)
	move_and_slide()

func _input(event: InputEvent) -> void:
	
	if event.is_action_pressed("open_menu"):
		play_sound(load("res://sfx/LongBlip.wav"))
		GlobalUI.showed_menu.emit()
		
	if event.is_action_pressed("open_inventory"):
		Input.mouse_mode = Input.MOUSE_MODE_CONFINED
		play_sound(load("res://sfx/Blip4.wav"))
		if isInventoryOpen == false:
			isInventoryOpen = true
			GlobalUI.showed_inventory.emit(inventory)
		elif isInventoryOpen == true:
			isInventoryOpen = false
			GlobalUI.closed_inventory.emit()
	if event.is_action_pressed("move_break"):
		if raycast.is_colliding():
			var target = raycast.get_collider()
			if target && target.has_method("take_damage"):
				target.take_damage(currentlySelected.data.attack)
				play_sound(load(["res://sfx/Hit1.wav","res://sfx/Hit.wav"].pick_random()))
			elif target is StaticBody3D:
				play_sound(load("res://sfx/break.wav"))
				var raycastGot:Vector3 = raycast.get_collision_point() - (raycast.get_collision_normal() * 0.1)
				block_broken.emit(Vector3i(floori(raycastGot.x),floori(raycastGot.y), floori(raycastGot.z)))
				
	if event.is_action_pressed("move_interact"):
		if raycast.is_colliding():
			var target = raycast.get_collider()
			if target.has_method("interact"):
				target.interact()
				return

		if currentlySelected != null:
			play_sound(load("res://sfx/place.wav"))
			var raycastGot = raycast.get_collision_point() + (raycast.get_collision_normal() * 0.1)
			block_placed.emit(Vector3i(floori(raycastGot.x),floori(raycastGot.y), floori(raycastGot.z)), inventory[currentlySelected].data)
			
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


func _on_item_detector_area_body_entered(body: Node3D) -> void:
	if body is ItemEntity:
		play_sound(load("res://sfx/Pickup8.wav"),true)
		var new_slot = ItemStorage.new()
		new_slot.data = body.itemData
		if !inventory.has(new_slot) && inventory.size() <= inventorySize:
			if inventory.has(load("res://resources/items/air.tres")):
				inventory[inventory.find(load("res://resources/items/air.tres"))] = new_slot
				updated_inventory.emit(inventory)
				body.queue_free()
		elif inventory.size() <= inventorySize:
			updated_inventory.emit(inventory)
			body.queue_free()
			var foundSlot = inventory[inventory.find(new_slot)]
			foundSlot.amount += 1
			foundSlot.amount = clamp(foundSlot.amount,0,foundSlot.data.stackSize)
		else:
			pass
		print("added" + body.itemData.name + " to inventory")
		
		
