extends Resource
class_name PlayerSave
# player
var player_position:Vector3
var hp:float = 100.0
var is_inventory_open:bool = false
var currently_selected:ItemStorage
var currently_selected_index:int = 0
var inventory:Array[ItemStorage]
var player_is_crafting:bool = false
var player_is_near_crafting_table:bool = false
var player_first_person:bool = true
var name:PackedStringArray
var current_velocity:Vector3
var pronouns:PackedStringArray
var species:int
var difficulty:int
