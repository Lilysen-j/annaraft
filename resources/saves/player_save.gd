extends Resource
class_name PlayerSave
# player save file
## player position
@export var player_position:Vector3
## hp of player
@export var hp:float = 100.0
## inventory open or not
@export var is_inventory_open:bool = false
## currently_selected item, uses currently_selected_index
@export var currently_selected:ItemStorage
## currently selected index of item
@export var currently_selected_index:int
## array of inventory
@export var inventory:Array[ItemStorage]
## are they crafting or not
@export var player_is_crafting:bool = false
## if near crafting table or not
@export var player_is_near_crafting_table:bool = false
## first person or third person boolean
@export var player_first_person:bool = true
## the name of player
@export var name:PackedStringArray
## current_velocity of player for saving
@export var current_velocity:Vector3
## pronouns 
@export var pronouns:PackedStringArray
## species effects most hp, speed  inventory_size and jump
@export var species:int = 0
## difficulty of player, basically when dead, stuff happen 
@export var difficulty:int = 0
## sixe of inventory in slots
@export var inventory_size:int = 20
## how fast the player moves, a block in a second so 5 for a block
@export var speed:int = 5
## how far the player jumps, 5 is one block
@export var jump:int = 5
## mana amount
@export var mana:float = 10
## WHERE YOU START IN THE INVENTORY
@export var inventory_start:int = 0

func _init() -> void:
	create_an_functioonal_inventory()
func create_an_functioonal_inventory() -> void:
	inventory.resize(inventory_size)
	for i in inventory.size():
		var slot:ItemStorage = ItemStorage.new()
		slot.data = load("res://resources/items/air.tres")
		inventory[i] = slot
