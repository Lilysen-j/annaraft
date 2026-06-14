extends RigidBody3D

class_name ItemEntity
@export var itemData:ItemData
@export var sprite3D:Sprite3D
var spinSpeed:int = 2
func _ready() -> void:
	spinSpeed = randi_range(2,10)
	if itemData != null:
		sprite3D.texture = itemData.texture
	else:
		sprite3D.texture = load("res://icon.svg")

func _process(delta: float) -> void:
	sprite3D.rotate_z(spinSpeed * delta)
	sprite3D.rotate_x(spinSpeed * delta)
