extends CharacterBody3D
## TTHE {:AYER OPF THE VIDE O GAME
## THIS IS THERE PHYISCAL WORLD MODEL THING
class_name Player
## THIS IS THE MOST IMPORTANT THING HERE
## I RECOMMEND YOU KEEP MAKING NEW VARIABLES HERE  AS YOU HAVE BEEN DOING BUT 
## SAVE A PARRELE IN PlayerSave WHEN IT NEES TO BE SAVED
@export var loaded_player_save:PlayerSave = PlayerSave.new()
## camera
@export var camera:Camera3D
## sensitivty of camera movement
@export var sensitivity:int = 40
## plays footset sounds, uses play_sound
@export var sfxPlayer:AudioStreamPlayer2D
## how fast the player moves, a block in a second so 5 for a block
@export var SPEED:int = loaded_player_save.speed
## how far the player jumps, 5 is one block
@export var JUMP:int = loaded_player_save.jump
## the break / place raycast
@export var raycast:RayCast3D
## when block breaks, sends position of block breakage
signal block_broken(pos:Vector3i)
## when block places, sends position of block place and id to fill with
signal block_placed(pos:Vector3i,id:int)
@export_category("canvases ui")
## mobile controls, i have added this here as a safegaurd if someone is playing on andriod and the toggle: "visible on mobile" doesnt work.
@export var mobileControlsPathCanvas:CanvasLayer
@export var deathScreen:CanvasLayer
@export var firstPersonHud:CanvasLayer
@export var dialogBox:CanvasLayer
@export_category("inventory")
## the size of inventoryto  in slots, 
@export var inventorySize:int = loaded_player_save.inventory_size
## inventory, just a bunchh of ItemStorage that contains the data
@export var inventory:Array[ItemStorage] = loaded_player_save.inventory
## where you start in the inventory
var inventoryStart:int = loaded_player_save.inventory_start
## currently selected item in hotbar
var currentlySelected:ItemStorage = loaded_player_save.currently_selected
## index of the currently selected in hotpar, usually SET, not by you of cources.
var currentlySelectedIndex:int = 0
var isInventoryOpen:bool = loaded_player_save.is_inventory_open
## when inventory updates
signal updated_inventory(inventory:Array[ItemStorage])
## health
var hp:float = loaded_player_save.hp
## when you jump or is in air, store y
var yFromJump:float
var footstepSounds = [load("res://sfx/Mutant1.wav"),load("res://sfx/Mutant2.wav"),load("res://sfx/Mutant3.wav"),load("res://sfx/Mutant.wav")]
var isCrafting:bool = loaded_player_save.player_is_crafting
var isNearCraftingTable:bool = loaded_player_save.player_is_near_crafting_table
var firstPerson:bool = loaded_player_save.player_first_person
var mana:float = loaded_player_save.mana
var species:int = loaded_player_save.species

func _ready() -> void:
	add_to_group("player")
	await GlobalSave.loaded_player_into_world
	if OS.get_name() == "Android" || OS.get_name() == "iOS":
		mobileControlsPathCanvas.show()
	else:
		mobileControlsPathCanvas.hide()
	currentlySelected = inventory[inventoryStart]
	GlobalUI.closed_inventory.connect(is_menu_or_inventory_closed)
	GlobalUI.closed_menu.connect(is_menu_or_inventory_closed)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	GlobalUI.updated_hotbar.emit(currentlySelectedIndex,inventory)
	GlobalUI.ticked.connect(on_tick)
	GlobalSave.given_data_of_player.connect(give_player_save_data)
	GlobalSave.loaded_player_into_world.connect(load_player_save_data)
	
func _process(delta: float) -> void:
	var inputVector:Vector2 = Input.get_vector("move_left","move_right","move_up","move_down")
	var inputAxis:float = Input.get_axis("move_jump","move_interact")
	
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
	if event is InputEventKey and event.is_pressed():
		if event.keycode >= KEY_1 &&  event.keycode <= KEY_9: 
			currentlySelectedIndex = event.keycode - KEY_1
			GlobalUI.updated_hotbar.emit(currentlySelectedIndex,inventory)
		elif event.keycode == KEY_0:
			currentlySelectedIndex = 9
			GlobalUI.updated_hotbar.emit(currentlySelectedIndex,inventory)
		currentlySelected = inventory[currentlySelectedIndex]
	if event.is_action_pressed("open_menu"):
		firstPerson = false
		play_sound(load("res://sfx/LongBlip.wav"))
		GlobalUI.showed_menu.emit()
		
	if event.is_action_pressed("open_inventory"):
		firstPerson = false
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
				var raycastGot:Vector3 = raycast.get_collision_point() - (raycast.get_collision_normal() * 0.5)
				block_broken.emit(Vector3i(floori(raycastGot.x),floori(raycastGot.y), floori(raycastGot.z)))
				
	if event.is_action_pressed("move_interact"):
		if raycast.is_colliding():
			var target = raycast.get_collider()
			if target.has_method("interact"):
				target.interact()
				return
				
			if currentlySelected != null:
				var raycastGot = raycast.get_collision_point() + (raycast.get_collision_normal() * 0.5)
				if currentlySelected.amount > 0:
					block_placed.emit(Vector3i(floori(raycastGot.x),floori(raycastGot.y), floori(raycastGot.z)), currentlySelected.data.places)
					currentlySelected.amount -= 1
					if currentlySelected.amount == 0:
						var turnToAir = ItemStorage.new()
						turnToAir.data = load("res://resources/items/air.tres")
						turnToAir.amount = 0
						inventory[currentlySelectedIndex] = turnToAir
						currentlySelected = inventory[currentlySelectedIndex]
					play_sound(load("res://sfx/place.wav"))
					GlobalUI.updated_hotbar.emit(currentlySelectedIndex,inventory)
					
				else:
					var air = ItemStorage.new()
					air.data = load("res://resources/items/air.tres")
					currentlySelected = air
	if event is InputEventMouseMotion and firstPerson == true:
			rotation.y -= event.relative.x / sensitivity
			camera.rotation.x -= event.relative.y / sensitivity
			camera.rotation.x = clamp(camera.rotation.x,deg_to_rad(-90),deg_to_rad(90))
			
	if firstPerson == true:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func is_menu_or_inventory_closed() -> void:
	firstPerson = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func play_sound(sfx:AudioStream,pitchRandom:bool = false) -> void:
	sfxPlayer.stream = sfx
	if pitchRandom == true:
		sfxPlayer.pitch_scale = randf_range(0.8,2.0)
	sfxPlayer.play()

## on item enter area
func _on_item_detector_area_body_entered(body: Node3D) -> void:
	if not body is ItemEntity:
		return
	elif body is ItemEntity:
		GlobalUI.updated_hotbar.emit(currentlySelectedIndex,inventory)
		var newSlot = ItemStorage.new()
		newSlot.data = body.itemData
		var airslot:int = check_inventory_for_item_index(load("res://resources/items/air.tres"))
		## for the item you grabbed DOES NOT exist in inventory already
		if check_inventory_for_item_exist(newSlot.data) == false:
			print("new item being added. " + str(newSlot))
			print("trie found air at " + str(airslot))
			inventory[airslot].data = newSlot.data
			updated_inventory.emit(inventory)
			print("added " + body.itemData.name + " to inventory")
			body.queue_free()
			play_sound(load("res://sfx/Pickup8.wav"),true)
			GlobalUI.updated_hotbar.emit(currentlySelectedIndex,inventory)
		## if item already exist in inventory
		elif check_inventory_for_item_exist(newSlot.data) == true:
			var whereItem = check_inventory_for_item_index(newSlot.data,true)
			if  inventory[whereItem].amount == inventory[whereItem].data.stackSize:
				print("item being updated. " + str(newSlot))
				airslot = check_inventory_for_item_index(load("res://resources/items/air.tres"))
				print("trie found NEW air at " + str(airslot))
				inventory[airslot].data = newSlot.data
				updated_inventory.emit(inventory)
				print("added " + body.itemData.name + " to inventory")
				body.queue_free()
				play_sound(load("res://sfx/Pickup8.wav"),true)
				GlobalUI.updated_hotbar.emit(currentlySelectedIndex,inventory)
			## less than stackSize
			if inventory[whereItem].amount < inventory[whereItem].data.stackSize:
				inventory[whereItem].amount = clamp(inventory[whereItem].amount + 1,1,inventory[whereItem].data.stackSize + 1)
				inventory[whereItem].data = newSlot.data
				updated_inventory.emit(inventory)
				print("added " + body.itemData.name + " to inventory")
				body.queue_free()
				play_sound(load("res://sfx/Pickup8.wav"),true)
				GlobalUI.updated_hotbar.emit(currentlySelectedIndex,inventory)
				## is stacksize

			if inventory[whereItem].amount > inventory[whereItem].data.stackSize:
				pass
		else:
			pass

	

## our "has" function  because the resources dont come from gdscript??
## returns true if found in inventory
## stack is if check for slots for stackSize or the maximum size, returns true if not
func check_inventory_for_item_exist(item:ItemData) -> bool:
	for i in inventory.size():
		if inventory[i].data == item:
			return true
	return false
	
## our "find" function similar to "check_inventory_for_item_exist" because the resources dont come from gdscript??
## returns the index of the data
func check_inventory_for_item_index(item:ItemData, belowStack:bool = false) -> int:
	if belowStack == true:
		for i in inventory.size():
			if inventory[i].data == item && inventory[i].amount < inventory[i].data.stackSize:
				return i
	else:
		for i in inventory.size():
			if inventory[i].data == item:
				return i
	return -1
func take_damage(damage:float) -> void:
	hp -= damage
	play_sound([load("res://sfx/Hurt2.wav"),load("res://sfx/Hurt.wav")].pick_random(),true)
	if hp <= 0:
		play_sound(load("res://sfx/dieth.wav"))
		die()

func on_tick() -> void:
	if hp < 50.0:
		hp += 1
		GlobalUI.changed_hp.emit(hp)
	if position.y < -40:
		position.y = 200
		yFromJump = position.y
	if !is_on_floor():
		if position.y > yFromJump:
			yFromJump = position.y
	else:
		var fallDistance = yFromJump - position.y
		if fallDistance > 5:
			take_damage(yFromJump - position.y)
			GlobalUI.changed_hp.emit(hp)
		yFromJump = position.y
		
func die() -> void:
	firstPerson = false
	deathScreen.show()
	firstPersonHud.hide()
	Input.mouse_mode = Input.MouseMode.MOUSE_MODE_VISIBLE
	if OS.get_name() == "Android" || OS.get_name() == "iOS":
		mobileControlsPathCanvas.hide()
	Engine.time_scale = 0.1
	print("player dead!!")
	

## function to start crafting proccess
func start_crafting() -> void:
	isCrafting = true
	isNearCraftingTable = true
	GlobalUI.is_crafting.emit(isCrafting,isNearCraftingTable)

## to toggle the isNearCraftingTable boolean
func toggle_near_crafting_table() -> void:
	match  isNearCraftingTable:
		false:
			isNearCraftingTable = true
		true:
			isNearCraftingTable = false
		_:
			isNearCraftingTable = false

func _on_respawn_button_pressed() -> void:
	firstPerson = true
	deathScreen.hide()
	firstPersonHud.show()
	if OS.get_name() == "Android" || OS.get_name() == "iOS":
		mobileControlsPathCanvas.show()
	position = Vector3(0,100,0)
	hp = 100
	Engine.time_scale = 1

func _on_return_menu_button_2_pressed() -> void:
	get_tree().change_scene_to_file("res://mainmenu/menu.tscn")

func give_player_save_data() -> void:
	var player_save:PlayerSave = PlayerSave.new()
	player_save.currently_selected = currentlySelected
	player_save.currently_selected_index = currentlySelectedIndex
	player_save.hp = hp
	player_save.inventory = inventory
	player_save.is_inventory_open = isInventoryOpen
	player_save.name[0] = name
	player_save.player_first_person = firstPerson
	player_save.player_is_crafting = isCrafting
	player_save.player_is_near_crafting_table = isNearCraftingTable
	player_save.player_position = position
	player_save.current_velocity = velocity
	GlobalSave.sended_data_of_player.emit(player_save)

func load_player_save_data(player_save:PlayerSave) -> void:
	loaded_player_save.currently_selected = player_save.currently_selected 
	loaded_player_save.currently_selected_index = player_save.currently_selected_index 
	loaded_player_save.hp = player_save.hp 
	loaded_player_save.inventory = player_save.inventory
	loaded_player_save.is_inventory_open = player_save.is_inventory_open 
	loaded_player_save.name = player_save.name
	loaded_player_save.player_first_person = player_save.player_first_person
	loaded_player_save.player_is_crafting = player_save.player_is_crafting 
	loaded_player_save.player_is_near_crafting_table = player_save.player_is_near_crafting_table 
	loaded_player_save.player_position = player_save.player_position 
	loaded_player_save.current_velocity = player_save.current_velocity 	
	position = loaded_player_save.player_position
	velocity = loaded_player_save.current_velocity
