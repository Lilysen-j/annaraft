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
func _on_singleplayer_pressed() -> void:
	play_sound([load("res://sfx/Blip4.wav"),load("res://sfx/LongBlip.wav")].pick_random())
	$MainMenuCanvasGroup.hide()
	
	var already_exist_player_saves = GlobalSave.get_players()
	for x in already_exist_player_saves:
		var dyn_h_box:HFlowContainer = HFlowContainer.new()
		var player_name:Label = Label.new()
		player_name.text = x.name
		dyn_h_box.add_child(player_name)
		player_v_box_container.add_child(dyn_h_box)
	GlobalSave.get_worlds()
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
	$PlayerEditPanelContainer.hide()
	$WorldPlayerSelection.show()

func _on_world_submits_button_pressed() -> void:
	play_sound([load("res://sfx/Blip4.wav"),load("res://sfx/LongBlip.wav")].pick_random())
	await get_tree().process_frame
	$WorldEditPanelContainer.hide()
	$WorldPlayerSelection.show()

func _on_start_game_button_pressed() -> void:
	play_sound([load("res://sfx/Blip4.wav"),load("res://sfx/LongBlip.wav")].pick_random())
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://world/world.tscn")
	


func _on_create_new_world_pressed() -> void:
	play_sound([load("res://sfx/Blip4.wav"),load("res://sfx/LongBlip.wav")].pick_random())
	await get_tree().process_frame
	$WorldEditPanelContainer/VBoxContainer/NameLineEdit.text = ""
	$WorldEditPanelContainer/VBoxContainer/SeedLineEdit2.text = ""
	$WorldPlayerSelection.hide()
	$WorldEditPanelContainer.show()

func _on_create_new_player_pressed() -> void:
	play_sound([load("res://sfx/Blip4.wav"),load("res://sfx/LongBlip.wav")].pick_random())
	await get_tree().process_frame
	$PlayerEditPanelContainer/VBoxContainer/NameLineEdit.text = ""
	$PlayerEditPanelContainer/VBoxContainer/PronounLineEdit2.text = ""
	$WorldPlayerSelection.hide()
	$PlayerEditPanelContainer.show()
