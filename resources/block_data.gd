extends Resource
## drops entity of ItemData, is litterally a block
class_name BlockData
## this should be ItemData. it cant be anythign else
@export var drops:String
@export var dealsDamage:bool = false
@export var bouncy:float = 0
@export var friction:float = 0
@export var collision:bool = true
@export var visible:bool = true
