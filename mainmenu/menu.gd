extends Control
@export var versionlabel:RichTextLabel
@export var versionlabelColor:Color = Color.PALE_GREEN
@export var musicPlayer:AudioStreamPlayer
@export var sfxPlayer:AudioStreamPlayer

@onready var player_v_box_container: VBoxContainer = $WorldPlayerSelection/PLAYINGTHEACTUALGAMESPLIT/PlayerList/PlayerVBoxContainer
@onready var world_v_box_container: VBoxContainer = $WorldPlayerSelection/PLAYINGTHEACTUALGAMESPLIT/WorldList/WorldVBoxContainer

func _ready() -> void:
	var operating_system:String = OS.get_name()
	match operating_system:
		"Windows":
			$OSICON.texture = preload("res://mainmenu/osicons/windowsgicon.jpg")
		"Linux":
			$OSICON.texture = preload("res://mainmenu/osicons/linuxgicon.png")
		"macOS":
			$OSICON.texture = preload("res://mainmenu/osicons/applegicon.png")
		"Web":
			$OSICON.texture = preload("res://mainmenu/osicons/webgicon.png")
	versionlabel.modulate = versionlabelColor
	GlobalSave.make_player_folder()
	GlobalSave.make_world_folder()
func _on_singleplayer_pressed() -> void:
	play_sound([load("res://sfx/Blip4.wav"),load("res://sfx/LongBlip.wav")].pick_random())
	$MainMenuCanvasGroup.hide()
	summon_player_and_world_gui_buttons()
	await get_tree().process_frame
	$WorldPlayerSelection.show()
	
	
func _on_goodbye_pressed() -> void:
	play_sound(load("res://sfx/LongBlip.wav"))
	await get_tree().process_frame
	get_tree().quit()

func _on_audio_stream_player_finished() -> void:
	musicPlayer.play()

func play_sound(sfx:AudioStream) -> void:
	sfxPlayer.stream = sfx
	sfxPlayer.pitch_scale = randf_range(0.4,2.0)
	sfxPlayer.play()

func _on_player_submits_button_pressed() -> void:
	play_sound([load("res://sfx/Blip4.wav"),load("res://sfx/LongBlip.wav")].pick_random())
	await get_tree().process_frame
	var player_save:PlayerSave = PlayerSave.new()
	var player_name:String = %WorldNameLineEdit.text
	if player_name.contains("/") == true:
		player_save.name = str(player_name).split("/",false)
	if player_name.contains(",") == true:
		player_save.name = str(player_name).split(",",false)
	if player_name != "":
		player_save.name.append(player_name)
		
	var player_pronouns:String = %PronounLineEdit2.text
	if player_pronouns.contains(",") == true:
		player_save.pronouns = str(player_pronouns).split(",",false)
	if player_pronouns.contains("/") == true:
		player_save.pronouns = str(player_pronouns).split("/",false)
	if player_pronouns != "":
		player_save.pronouns.append(player_pronouns) 
	player_save.difficulty = %CharacterDiff.get_selected_id()
	player_save.species = %SpeciesDiff.get_selected_id()
	
	GlobalSave.mainmenu_based_save_player([player_save])
	$PlayerEditPanelContainer.hide()
	$WorldPlayerSelection.show()
	summon_player_and_world_gui_buttons()
func _on_world_submits_button_pressed() -> void:
	play_sound([load("res://sfx/Blip4.wav"),load("res://sfx/LongBlip.wav")].pick_random())
	await get_tree().process_frame
	var world_save:WorldSave = WorldSave.new()
	world_save.use_local_time_in_seed = %UseLocalTimeinSeedCheckBox.button_pressed
	world_save.randomize_seed_with_numbers = %RandomizeSeedWithNumbersCheckBox2.button_pressed
	world_save.world_name = %NameLineEdit.text
	world_save.world_seed = %SeedLineEdit2.text
	var rndr_dist:int = %RenderDistSpinBox2.value
	world_save.render_distance = Vector3(rndr_dist,rndr_dist,rndr_dist)
	var chnk_sze = %WorldSpinBox.value
	world_save.chunk_size = Vector3(chnk_sze,chnk_sze,chnk_sze)
	GlobalSave.mainmenu_based_save_world([world_save])
	$WorldEditPanelContainer.hide()
	$WorldPlayerSelection.show()
	summon_player_and_world_gui_buttons()
func _on_start_game_button_pressed() -> void:
	play_sound([load("res://sfx/Blip4.wav"),load("res://sfx/LongBlip.wav")].pick_random())
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://world/world.tscn")
	
func _on_create_new_world_pressed() -> void:
	play_sound([load("res://sfx/Blip4.wav"),load("res://sfx/LongBlip.wav")].pick_random())
	await get_tree().process_frame
	%NameLineEdit.text = ""
	%SeedLineEdit2.text = ""
	$WorldPlayerSelection.hide()
	$WorldEditPanelContainer.show()
	
func _on_create_new_player_pressed() -> void:
	play_sound([load("res://sfx/Blip4.wav"),load("res://sfx/LongBlip.wav")].pick_random())
	await get_tree().process_frame
	%NameLineEdit.text = ""
	%PronounLineEdit2.text = ""
	$WorldPlayerSelection.hide()
	$PlayerEditPanelContainer.show()

func _on_world_player_exit_button_pressed() -> void:
	$WorldPlayerSelection.hide()
	$MainMenuCanvasGroup.show()

func _on_player_edit_exit_button_pressed() -> void:
	$PlayerEditPanelContainer.hide()
	$WorldPlayerSelection.show()

func _on_world_edit_exit_button_pressed() -> void:
	$WorldEditPanelContainer.hide()
	$WorldPlayerSelection.show()

func summon_player_and_world_gui_buttons() -> void:
	for child in player_v_box_container.get_children():
		child.queue_free()
	for child in world_v_box_container.get_children():
		child.queue_free()
	
	var already_exist_player_saves = GlobalSave.get_players()
	for x in already_exist_player_saves:
		var dyn_h_box:HFlowContainer = HFlowContainer.new()
		var player_name:Label = Label.new()
		player_name.text = x.name[0]
		dyn_h_box.add_child(player_name)
		var player_select:CheckBox = CheckBox.new()
		player_select.text = "select"
		dyn_h_box.add_child(player_select)
		player_v_box_container.add_child(dyn_h_box)
		print(str(x) +" made player save_gui")
		
	var already_exist_world_saves = GlobalSave.get_worlds()
	for y in already_exist_world_saves:
		var dyn_h_box:HFlowContainer = HFlowContainer.new()
		var world_name:Label = Label.new()
		world_name.text = y.world_name
		dyn_h_box.add_child(world_name)
		var world_select:CheckBox = CheckBox.new()
		world_select.text = "select"
		dyn_h_box.add_child(world_select)
		world_v_box_container.add_child(dyn_h_box)
		print(str(y) + " made world save gui")
		
