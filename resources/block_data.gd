extends Resource
## drops entity of itemdata, is litterally a block
class_name BlockData
@export var drops:ItemData
@export var blockTexture: Texture2D
@export var dealsDamage:bool = false
@export var bouncy:float = 0
@export var friction:float = 0
@export var collision:bool = true
@export var visible:bool = false
