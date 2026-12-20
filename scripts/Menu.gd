extends Control

func _on_play_pressed():
	get_tree().change_scene_to_file("res://GameJam_12SecondsOfChristmas/scenes/game_scene.tscn")

func _on_options_pressed():
	get_tree().change_scene_to_file("res://GameJam_12SecondsOfChristmas/scenes/options_menu.tscn")

func _on_quit_pressed():
	get_tree().quit()

func _ready():
	Music.play_menu_music()
