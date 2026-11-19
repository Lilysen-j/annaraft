extends Node
var world_file_path:String = "user://worlds/"
var player_file_path:String = "user://players/"
signal given_data_of_player
signal given_data_of_world
signal sended_data_of_player(ps:PlayerSave)
signal sended_data_of_world(ws:WorldSave)

var current_player:PlayerSave
var current_world:WorldSave
func _ready() -> void:
	sended_data_of_player.connect(save_player)
	sended_data_of_world.connect(save_world)
## file that saves player
## lean file saving to user://
## arguments should be PlayerSave, the resource type. not any other things
func save_player(arguments: Array = [])-> void:
	var player_save:PlayerSave = PlayerSave.new()
	given_data_of_player.emit()
	await given_data_of_player
	await sended_data_of_player
	player_save  = arguments[0]
	
	if DirAccess.dir_exists_absolute(player_file_path + player_save.name[0]):
		ResourceSaver.save(player_save, player_file_path + player_save.name[0],ResourceSaver.FLAG_COMPRESS)
	else:
		var file_save_path = DirAccess.open(player_file_path + player_save.player_name[0])
		if DirAccess.get_open_error() == Error.ERR_CANT_OPEN:
			push_error(file_save_path, "is not opening.", DirAccess.get_open_error())
		else:
			ResourceSaver.save(player_save, player_file_path + player_save.name[0],ResourceSaver.FLAG_COMPRESS)
## function that saves world to file
## probably makes a bloated file
## arguments should be WorldSave, the resource type. not any other things
func save_world(arguments: Array = [])-> void:
	var world_save:WorldSave = WorldSave.new()
	given_data_of_world.emit()
	await  given_data_of_world
	await  sended_data_of_world
	world_save = arguments[0]
	
	if DirAccess.dir_exists_absolute(world_file_path + world_save.world_name):
		ResourceSaver.save(world_save, world_file_path + world_save.world_name,ResourceSaver.FLAG_COMPRESS)
	else:
		var file_save_path = DirAccess.open(world_file_path + world_save.world_name)
		if DirAccess.get_open_error() == Error.ERR_CANT_OPEN:
			push_error(file_save_path, "is not opening.", DirAccess.get_open_error())
		else:
			ResourceSaver.save(world_save, world_file_path + world_save.world_name,ResourceSaver.FLAG_COMPRESS)

func get_worlds() -> Array[WorldSave]:
	var user_world_files:Array[WorldSave]
	for i in DirAccess.get_directories_at(player_file_path):
		for x in DirAccess.get_files_at(i):
			if load(i+x) is WorldSave:
				user_world_files.append(load(i+x))
	return user_world_files

func get_players() -> Array[PlayerSave]:
	
	var user_player_files:Array[PlayerSave]
	for i in DirAccess.get_directories_at(player_file_path):
		for x in DirAccess.get_files_at(i):
			if load(i+x) is PlayerSave:
				user_player_files.append(load(i+x))
	return user_player_files
