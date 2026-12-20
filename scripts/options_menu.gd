extends Control

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/menu.tscn")

func _ready():
	Music.play_game_music()
