extends Control
@export var versionlabel:RichTextLabel
@export var versionlabelColor:Color = Color.PALE_GREEN
@export var musicPlayer:AudioStreamPlayer
@export var sfxPlayer:AudioStreamPlayer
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
	$PlayerEditPanelContainer.hide()


func _on_world_submits_button_pressed() -> void:
	$WorldEditPanelContainer.hide()


func _on_start_game_button_pressed() -> void:
	play_sound([load("res://sfx/Blip4.wav"),load("res://sfx/LongBlip.wav")].pick_random())
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://world/world.tscn")
	
