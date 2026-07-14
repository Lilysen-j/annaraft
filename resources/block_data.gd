extends Resource
## drops entity of ItemData, is litterally a block
class_name BlockData
## this should be ItemData. it cant be anythign else
@export var drops:String
@export var dealsDamage:bool = false
@export var damageAmount:float = 1.5
@export var bouncy:float = 0
@export var friction:float = 0
@export var collision:bool = true
@export var visible:bool = true
@export var liquid:bool = false
@export var swimabble:bool = false
## how fast a block breaks in seconds
@export var breakSpeed:float = 10.0
@export var id:int = 0
