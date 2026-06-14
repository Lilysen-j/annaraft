extends RigidBody3D

class_name ItemEntity
@export var itemData:ItemData
@export var sprite3D:Sprite3D
@export var spinSpeed:int = 2
func _ready() -> void:
	if itemData != null:
		sprite3D.texture = itemData.texture
	else:
		sprite3D.texture = load("res://icon.svg")

func _process(delta: float) -> void:
	sprite3D.rotate_z(spinSpeed * delta)
