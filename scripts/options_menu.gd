extends Control

@onready var volume_toggle: CheckButton = $MarginContainer/VBoxContainer/Volume
@onready var snow_toggle: CheckButton = $MarginContainer/VBoxContainer/SnowToggle

func _ready():
	Music.play_game_music()
	volume_toggle.button_pressed = not AudioServer.is_bus_mute(0)
	volume_toggle.toggled.connect(_on_volume_toggled)

	snow_toggle.button_pressed = Snow.enabled
	snow_toggle.toggled.connect(_on_snow_toggle_toggled)

func _on_volume_toggled(toggled_on: bool):
	AudioServer.set_bus_mute(0, not toggled_on)

func _on_snow_toggle_toggled(toggled_on: bool):
	Snow.enabled = toggled_on

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
