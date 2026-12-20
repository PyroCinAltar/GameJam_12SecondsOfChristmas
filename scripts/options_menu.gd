extends Control

@onready var snow_toggle: CheckButton = $MarginContainer/VBoxContainer/SnowToggle

func _ready():
	Music.play_game_music()
	snow_toggle.button_pressed = Snow.enabled
	snow_toggle.toggled.connect(_on_snow_toggle_toggled)

func _on_snow_toggle_toggled(toggled_on: bool):
	Snow.enabled = toggled_on

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
