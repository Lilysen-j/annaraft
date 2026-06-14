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
@export_enum("melee","ranged","craft") var itemType:String = "craft"
@export var description:String
@export var custom:Dictionary = {}
