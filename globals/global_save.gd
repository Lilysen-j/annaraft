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
	print("cycle of  save")
	player_save  = arguments[0]
	while FileAccess.file_exists(player_file_path +  player_save.name[0]) != true:
		if DirAccess.dir_exists_absolute(player_file_path + player_save.name[0]):
			ResourceSaver.save(player_save, player_file_path + player_save.name[0],ResourceSaver.FLAG_COMPRESS)
			print("player save sucessful {0} {1}", player_save, player_file_path + player_save.name[0])
		else:
			make_player_folder()
			var file_save_path = player_file_path + player_save.player_name[0]
			DirAccess.make_dir_absolute(file_save_path)
			ResourceSaver.save(player_save, file_save_path + player_save.name[0],ResourceSaver.FLAG_COMPRESS)
			print("{0} file saved", player_save, file_save_path + player_save.name[0])
## function that saves world to file
## probably makes a bloated file
## arguments should be WorldSave, the resource type. not any other things
func save_world(arguments: Array = [])-> void:
	var world_save:WorldSave = WorldSave.new()
	given_data_of_world.emit()
	await given_data_of_world
	print("cycle of world save")
	world_save = arguments[0]
	
	while FileAccess.file_exists(world_file_path + world_save.world_name) != true:
		if DirAccess.dir_exists_absolute(world_file_path + world_save.world_name):
			ResourceSaver.save(world_save, world_file_path + world_save.world_name,ResourceSaver.FLAG_COMPRESS)
			print("world save sucessful {0} {1}", world_save, world_file_path + world_save.world_name)
		else:
			make_world_folder()
			var file_save_path = world_file_path + world_save.world_name
			DirAccess.make_dir_absolute(file_save_path)
			ResourceSaver.save(world_save, file_save_path + world_save.world_name,ResourceSaver.FLAG_COMPRESS)
			print("{0} file saved", world_save, file_save_path + world_save.name[0])
func get_worlds() -> Array[WorldSave]:
	var user_world_files:Array[WorldSave]
	for i in DirAccess.get_directories_at(world_file_path):
		if DirAccess.dir_exists_absolute(world_file_path+i) == null:
			print("{0} is not made?????",world_file_path+ i)
			DirAccess.make_dir_absolute(world_file_path+i)
		for x in DirAccess.get_files_at(world_file_path+i):
			if load(i+x) is WorldSave:
				user_world_files.append(load(i+x))
				print("sueccessfull!!! at {0}",i+x)
	return user_world_files

func get_players() -> Array[PlayerSave]:
	var user_player_files:Array[PlayerSave]
	for i in DirAccess.get_directories_at(player_file_path):
		if DirAccess.dir_exists_absolute(player_file_path+i) == null:
			print("{0} is not made?????", player_file_path+i)
			DirAccess.make_dir_absolute(player_file_path+i)
		for x in DirAccess.get_files_at(player_file_path+i):
			if load(i+x) is PlayerSave:
				user_player_files.append(load(i+x))
				print("sueccessfull!!! at {0}",i+x)
	return user_player_files

func make_world_folder() -> void:
	DirAccess.make_dir_absolute(world_file_path)
	print("made world folder at {0}", world_file_path)
	
func make_player_folder() -> void:
	DirAccess.make_dir_absolute(player_file_path)
	
	print("made players folder at {0}", player_file_path)
