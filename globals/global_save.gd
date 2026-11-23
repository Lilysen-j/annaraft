extends Node
var world_file_path:String = "user://worlds/"
var player_file_path:String = "user://players/"
signal given_data_of_player
signal given_data_of_world
signal sended_data_of_player(ps:PlayerSave)
signal sended_data_of_world(ws:WorldSave)

@warning_ignore("unused_signal")
signal loaded_player_into_world(ps:PlayerSave)
@warning_ignore("unused_signal")
signal loaded_world_onto_world(ws:WorldSave)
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
		if DirAccess.dir_exists_absolute(player_file_path ):
			var resource_file = ResourceSaver.save(arguments[0], player_file_path.path_join( arguments[0].name[0] + ".res"),ResourceSaver.FLAG_COMPRESS)
			if resource_file != OK:
				print("player save unsucessfull ay ",  player_file_path.path_join( arguments[0].name[0] + ".res"))
			else:
				print("player save sucessful at",  player_file_path.path_join( arguments[0].name[0] + ".res"))
		else:
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(player_file_path))
			ResourceSaver.save(arguments[0], player_file_path.path_join( arguments[0].name[0]  + ".res"),ResourceSaver.FLAG_COMPRESS)
			print("file saved at", arguments[0], player_file_path.path_join( arguments[0].name[0]  + ".res"))

## NOTE this is for the world not the mainmenu, use mainmenu_based_save_world instead!!
## function that saves world to file
## probably makes a bloated file
## arguments should be WorldSave, the resource type. not any other things
func inworld_based_save_world(arguments: Array = [])-> void:
	given_data_of_world.emit()
	await given_data_of_world
	print("cycle of world save")
	if arguments[0] is WorldSave:
		if DirAccess.dir_exists_absolute(world_file_path):
			var resource_file = ResourceSaver.save( arguments[0], world_file_path.path_join(arguments[0].world_name +".res"),ResourceSaver.FLAG_COMPRESS)
			if resource_file != OK:
				print("world save unsuessful at",  world_file_path.path_join(arguments[0].world_name), error_string(resource_file))
			else:
				print("saving world was a a success!!!", world_file_path.path_join(arguments[0].world_name))
		else:
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(world_file_path))
			ResourceSaver.save(arguments[0], world_file_path.path_join(arguments[0].world_name + ".res"),ResourceSaver.FLAG_COMPRESS)
			print("file saved at", arguments[0], world_file_path.path_join(arguments[0].name[0]))
## REDO THIS PATH JOIN THING LATER NOT NOW
# the time is now to do that path rewrite
## NOTE this is for the mainmenu not the world, use inworld_based_save_player instead!!
## file that saves player
## lean file saving to user://
## arguments should be PlayerSave, the resource type. not any other things
func mainmenu_based_save_player(arguments: Array = [])-> void:

	print("main menu player save start")
	# not sure why this while loop is here, a fail safe perhaps.
	# no this is a cluster fuck that kills the game when it loops over and over, a trip mine
	if arguments[0] is PlayerSave:
		if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(player_file_path)):
			var resource_file = ResourceSaver.save(arguments[0], player_file_path.path_join( arguments[0].name[0] + ".res"),ResourceSaver.FLAG_COMPRESS)
			if resource_file != OK:
				print("player save unsucessfull ay ",  player_file_path.path_join( arguments[0].name[0] + ".res"))
			else:
				print("player save sucessful at",  player_file_path.path_join( arguments[0].name[0] + ".res"))
			print("player save sucessful at ", arguments[0], player_file_path.path_join( arguments[0].name[0]) )
		else:
			ResourceSaver.save(arguments[0], world_file_path.path_join(arguments[0].name[0] + ".res"),ResourceSaver.FLAG_COMPRESS)
			print("file saved at", arguments[0], world_file_path.path_join( arguments[0].name[0]))

## NOTE this is for the mainmenu not the world, use inworld_based_save_world instead!!
## function that saves world to file
## probably makes a bloated file
## arguments should be WorldSave, the resource type. not any other things
func mainmenu_based_save_world(arguments: Array = [])-> void:
	print("main menu world save start")
	if  arguments[0] is WorldSave:
		if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(world_file_path)):
			var resource_file = ResourceSaver.save( arguments[0], world_file_path.path_join(arguments[0].world_name +".res"),ResourceSaver.FLAG_COMPRESS)
			if resource_file != OK:
				print("world save unsuessful at",  world_file_path.path_join(arguments[0].world_name), error_string(resource_file))
			else:
				print("saving world was a a success!!!", world_file_path.path_join(arguments[0].world_name))
		else:
			ResourceSaver.save( arguments[0], world_file_path.path_join( arguments[0].world_name +".res"),ResourceSaver.FLAG_COMPRESS)
			print("file saved at",  arguments[0], world_file_path.path_join(arguments[0].world_name))
			
func get_worlds() -> Array[WorldSave]:
	var user_world_files:Array[WorldSave]
	for x in DirAccess.get_files_at(world_file_path):
		if load(world_file_path.path_join(x)) is WorldSave:
			user_world_files.append(load(world_file_path.path_join(x)))
			print("sueccessfull!!! at",x)
		else:
			print("aw dang gir no file??", x)
	return user_world_files

func get_players() -> Array[PlayerSave]:
	var user_player_files:Array[PlayerSave]
	for x in DirAccess.get_files_at(player_file_path):
		if load(player_file_path.path_join(x)) is PlayerSave:
			user_player_files.append(load(player_file_path.path_join(x)))
			print("sueccessfull!!! at ",player_file_path.path_join(x))
		else:
			print("aw dang gir no file??", player_file_path.path_join(x))
	return user_player_files

func make_world_folder() -> void:
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(world_file_path)):
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(world_file_path))
		print("made worlds folder at ", world_file_path)
	else:
		print("worlds folder already exists")

func make_player_folder() -> void:
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(player_file_path)):
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(player_file_path))
		print("made players folder at", player_file_path)
	else:
		print("player folder already exists")
