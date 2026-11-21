extends Resource
class_name PlayerSave
# player save file
@export var player_position:Vector3
@export var hp:float = 100.0
@export var is_inventory_open:bool = false
@export var currently_selected:ItemStorage
@export var currently_selected_index:int = 0
@export var inventory:Array[ItemStorage]
@export var player_is_crafting:bool = false
@export var player_is_near_crafting_table:bool = false
@export var player_first_person:bool = true
@export var name:PackedStringArray
@export var current_velocity:Vector3
@export var pronouns:PackedStringArray
@export var species:int = 0
@export var difficulty:int = 0
