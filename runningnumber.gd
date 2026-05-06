extends Node

func _ready() -> void:
	var buildNumber:int = 0
# this project was started on 2025 04 05
	if FileAccess.file_exists("res://buildstats.txt"):
		var fileRead = FileAccess.open("res://buildstats.txt",FileAccess.READ)
		buildNumber = fileRead.get_var()
		buildNumber += 1
		print("run:"+str(buildNumber))
		fileRead.close()
	var fileWrite = FileAccess.open("res://buildstats.txt",FileAccess.WRITE)
	fileWrite.store_var(buildNumber)
	fileWrite.close()
