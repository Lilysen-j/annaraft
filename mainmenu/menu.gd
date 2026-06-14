extends Control
@export var versionlabel:RichTextLabel
@export var versionlabelColor:Color = Color.PALE_GREEN
@export var musicPlayer:AudioStreamPlayer
@export var sfxPlayer:AudioStreamPlayer
@export var payLink:LinkButton
func _ready() -> void:
	var operating_system:String = OS.get_name()
	versionlabel.modulate = versionlabelColor
	if operating_system == "Windows" || operating_system == "macOS" || operating_system == "Linux" || operating_system == "BSD" || operating_system == "Android" || operating_system == "iOS":
		payLink.hide()
	elif  operating_system == "Web":
		payLink.show()
func _on_singleplayer_pressed() -> void:
	play_sound([load("res://sfx/Blip4.wav"),load("res://sfx/LongBlip.wav")].pick_random())
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://world/world.tscn")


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
