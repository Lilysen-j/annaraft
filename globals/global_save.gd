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
	sended_data_of_player.connect(inworld_based_save_player)
	sended_data_of_world.connect(inworld_based_save_world)
## file that saves player
## lean file saving to user://
## arguments should be PlayerSave, the resource type. not any other things
## NOTE this is for the world not the mainmenu, use mainmenu_based_save_player instead!! 
func inworld_based_save_player(arguments: Array = [])-> void:
	given_data_of_player.emit()
	await given_data_of_player
	print("cycle of  save")
	if arguments[0] is PlayerSave :
		if DirAccess.dir_exists_absolute(player_file_path + arguments[0].name[0]):
			ResourceSaver.save(arguments[0], player_file_path + arguments[0].name[0] + ".anrfplyr",ResourceSaver.FLAG_COMPRESS)
			print("player save sucessful at", arguments[0], player_file_path + arguments[0].name[0] )
		else:
			make_player_folder()
			var file_save_path = player_file_path + arguments[0].player_name[0]
			DirAccess.make_dir_absolute(file_save_path)
			ResourceSaver.save(arguments[0], file_save_path + arguments[0].name[0] + ".anrfplyr",ResourceSaver.FLAG_COMPRESS)
			print("file saved at", arguments[0], file_save_path + arguments[0].name[0])
## NOTE this is for the world not the mainmenu, use mainmenu_based_save_world instead!!
## function that saves world to file
## probably makes a bloated file
## arguments should be WorldSave, the resource type. not any other things
func inworld_based_save_world(arguments: Array = [])-> void:
	
	given_data_of_world.emit()
	await given_data_of_world
	print("cycle of world save")
	if arguments[0] is WorldSave:
		if DirAccess.dir_exists_absolute(world_file_path + arguments[0].world_name):
			ResourceSaver.save(arguments[0], world_file_path + arguments[0].world_name +".anrfwrld",ResourceSaver.FLAG_COMPRESS)
			print("world save sucessful at ", arguments[0], world_file_path + arguments[0].world_name)
		else:
			make_world_folder()
			var file_save_path = world_file_path + arguments[0].world_name
			DirAccess.make_dir_absolute(file_save_path)
			ResourceSaver.save(arguments[0], file_save_path + arguments[0].world_name + ".anrfwrld",ResourceSaver.FLAG_COMPRESS)
			print("file saved at", arguments[0], file_save_path + arguments[0].name[0])
				
			
## NOTE this is for the mainmenu not the world, use inworld_based_save_player instead!!
## file that saves player
## lean file saving to user://
## arguments should be PlayerSave, the resource type. not any other things
func mainmenu_based_save_player(arguments: Array = [])-> void:
	var player_save:PlayerSave = PlayerSave.new()
	print("cycle of  save")
	player_save = arguments[0]
	# not sure why this while loop is here, a fail safe perhaps.
	# no this is a cluster fuck that kills the game when it loops over and over, a trip mine
	if player_save is PlayerSave:
		if DirAccess.dir_exists_absolute(player_file_path + player_save.name[0]):
			ResourceSaver.save(player_save, player_file_path + player_save.name[0] + ".anrfplyr",ResourceSaver.FLAG_COMPRESS)
			print("player save sucessful at ", player_save, player_file_path + player_save.name[0] )
		else:
			make_player_folder()
			var file_save_path = player_file_path + player_save.name[0]
			DirAccess.make_dir_absolute(file_save_path)
			ResourceSaver.save(player_save, file_save_path + player_save.name[0] + ".anrfplyr",ResourceSaver.FLAG_COMPRESS)
			print("file saved at", player_save, file_save_path + player_save.name[0])

## NOTE this is for the mainmenu not the world, use inworld_based_save_world instead!!
## function that saves world to file
## probably makes a bloated file
## arguments should be WorldSave, the resource type. not any other things
func mainmenu_based_save_world(arguments: Array = [])-> void:
	print("world save start")
	if  arguments[0] is WorldSave:
		if DirAccess.dir_exists_absolute(world_file_path +  arguments[0].world_name):
			var resource_file = ResourceSaver.save( arguments[0], world_file_path.path_join( arguments[0].world_name +".anrfwrld"),ResourceSaver.FLAG_COMPRESS)
			if resource_file == OK:
				print("world save sucessful at",  arguments[0], world_file_path +  arguments[0].world_name)
			else:
				print("world save unsuessful at",  arguments[0], world_file_path +  arguments[0].world_name)
		else:
			make_world_folder()
			var file_save_path = world_file_path +  arguments[0].world_name
			DirAccess.make_dir_absolute(file_save_path)
			
			ResourceSaver.save( arguments[0], world_file_path.path_join( arguments[0].world_name +".anrfwrld"),ResourceSaver.FLAG_COMPRESS)
			print("file saved at",  arguments[0], file_save_path +  arguments[0].world_name)
			
			
func get_worlds() -> Array[WorldSave]:
	var user_world_files:Array[WorldSave]
	for i in DirAccess.get_directories_at(world_file_path):
		if DirAccess.dir_exists_absolute(world_file_path+i) == null:
			print("is not made?????",world_file_path+ i)
			DirAccess.make_dir_absolute(world_file_path+i)
		else:
			print("world folder path already exists at" , world_file_path+i)
		for x in DirAccess.get_files_at(world_file_path+i):
			if load(i+x) is WorldSave:
				user_world_files.append(load(i+x))
				print("sueccessfull!!! at",i+x)
			else:
				print("aw dang gir no file??", x)
	return user_world_files

func get_players() -> Array[PlayerSave]:
	var user_player_files:Array[PlayerSave]
	for i in DirAccess.get_directories_at(player_file_path):
		print(i)
		if DirAccess.dir_exists_absolute(player_file_path+i) == null:
			print("is not made?????", player_file_path+i)
			DirAccess.make_dir_absolute(player_file_path+i)
		else:
			print("player folder path already exists at", player_file_path+i)
		for x in DirAccess.get_files_at(player_file_path+i):
			if load(i+x) is PlayerSave:
				user_player_files.append(load(i+x))
				print("sueccessfull!!! at ",i+x)
			else:
				print("aw dang gir no file??", x)
	return user_player_files

func make_world_folder() -> void:
	if not DirAccess.dir_exists_absolute(world_file_path):
		DirAccess.make_dir_absolute(world_file_path)
		print("made worlds folder at ", world_file_path)
	else:
		print("worlds folder already exists")
	
func make_player_folder() -> void:
	if not DirAccess.dir_exists_absolute(player_file_path):
		DirAccess.make_dir_absolute(player_file_path)
		print("made players folder at", player_file_path)
	else:
		print("player folder already exists")
