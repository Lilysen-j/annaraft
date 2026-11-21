extends RigidBody3D

class_name ItemEntity
@export var itemData:ItemData
@export var sprite3D:Sprite3D
@onready var spinSpeed:int = randi_range(2,8)
func _ready() -> void:
	if itemData != null:
		sprite3D.texture = itemData.texture
	else:
		sprite3D.texture = load("res://icon.svg")

func _process(delta: float) -> void:
	sprite3D.rotate_z(spinSpeed * delta)
	sprite3D.rotate_x(spinSpeed * delta)
	if position.distance_to(get_tree().get_first_node_in_group("player").position) > 50:
		set_physics_process(false)
		hide()
		set_process(false)
	else:
		set_physics_process(true)
		show()
		set_process(true)
		itemData.position = position
