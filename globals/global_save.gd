extends Node
var world_file_path:String = "user://worlds"
var player_file_path:String = "user://players"
signal give_data_of_player
signal give_data_of_world
signal send_data_of_player(player_save:PlayerSave)
signal send_data_of_world(ws:WorldSave)

func player_save()-> void:
	var player_save:PlayerSave = PlayerSave.new()
	await give_data_of_player
	await send_data_of_player
	player_save 
	## put player data transphere
	
	if DirAccess.dir_exists_absolute(player_file_path + player_save.name[0]):
		ResourceSaver.save(player_save, player_file_path + player_save.name[0],ResourceSaver.FLAG_COMPRESS)
	else:
		var file_save_path = DirAccess.open(player_file_path + player_save.player_name[0])
		if DirAccess.get_open_error() == Error.ERR_CANT_OPEN:
			push_error(file_save_path, "is not opening.", DirAccess.get_open_error())
		else:
			ResourceSaver.save(player_save, player_file_path + player_save.name[0],ResourceSaver.FLAG_COMPRESS)
func world_save()-> void:
	var world_save:WorldSave = WorldSave.new()
	await  give_data_of_world
	await  send_data_of_world
	
	## put world data transphere here
	world_save
	if DirAccess.dir_exists_absolute(world_file_path + world_save.world_name):
		ResourceSaver.save(world_save, world_file_path + world_save.world_name,ResourceSaver.FLAG_COMPRESS)
	else:
		var file_save_path = DirAccess.open(world_file_path + world_save.world_name)
		if DirAccess.get_open_error() == Error.ERR_CANT_OPEN:
			push_error(file_save_path, "is not opening.", DirAccess.get_open_error())
		else:
			ResourceSaver.save(world_save, world_file_path + world_save.world_name,ResourceSaver.FLAG_COMPRESS)
