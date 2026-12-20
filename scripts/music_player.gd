extends Node

const MENU_MUSIC = preload("res://GameJam_12SecondsOfChristmas/audio/menu_music.mp3")
const GAME_MUSIC = preload("res://GameJam_12SecondsOfChristmas/audio/game_music.ogg")

@onready var player: AudioStreamPlayer = $Player

func play_menu_music():
	_play(MENU_MUSIC)

func play_game_music():
	_play(GAME_MUSIC)

func stop_music():
	player.stop()

func _play(stream: AudioStream):
	if player.stream == stream and player.playing:
		return
	player.stream = stream
	player.play()
