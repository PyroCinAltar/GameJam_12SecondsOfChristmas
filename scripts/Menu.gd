extends Control

@onready var name_input: LineEdit = $MarginContainer/VBoxContainer/NameInput

func _ready():
	Music.play_menu_music()
	name_input.text = Leaderboard.player_name

func _on_name_input_text_changed(new_text: String):
	Leaderboard.player_name = new_text

func _on_play_pressed():
	get_tree().change_scene_to_file("res://scenes/game_scene.tscn")

func _on_leaderboard_pressed():
	get_tree().change_scene_to_file("res://scenes/leaderboard_menu.tscn")

func _on_options_pressed():
	get_tree().change_scene_to_file("res://scenes/options_menu.tscn")

func _on_quit_pressed():
	get_tree().quit()
