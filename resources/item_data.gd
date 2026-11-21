extends Resource
## data for item
class_name ItemData
@export var name:String = ""
## texture
@export var texture:Texture2D
## attack, how it deals
@export var attack:float = 0
## stack of size
@export var stackSize:int = 16
## places BlockData
@export var places:String
## Projectile
@export_enum("melee","ranged","tool","craft") var itemType:String = "craft"
@export var description:String
@export var custom:Dictionary = {}
## how fast this item breaks a block, this is used exponentially to break something 
## so exp(breakTier - breakSpeed)
@export var breakTier:float = 1.0
## where the thing is in the world
@export var position:Vector3
