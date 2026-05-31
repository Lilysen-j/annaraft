extends Control
@export var versionlabel:RichTextLabel
@export var versionlabelColor:Color = Color.ALICE_BLUE
@export var musicPlayer:AudioStreamPlayer
func _ready() -> void:
	versionlabel.modulate = versionlabelColor
	
func _on_singleplayer_pressed() -> void:
	get_tree().change_scene_to_file("res://world.tscn")


func _on_goodbye_pressed() -> void:
	get_tree().quit()


func _on_audio_stream_player_finished() -> void:
	musicPlayer.play()
