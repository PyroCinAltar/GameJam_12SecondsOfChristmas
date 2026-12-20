extends Node2D

@export var player: CharacterBody2D
@export var timer_label: Label
@export var distance_label: Label
@export var game_over_label: Label

const ROUND_TIME := 12.0
var time_left := ROUND_TIME
var max_distance := 0.0
var score := 0
var is_game_over := false
var submitted := false

func _ready() -> void:
	Music.play_game_music()

func add_score(amount: int) -> void:
	score += amount

func _process(delta: float) -> void:
	if is_game_over:
		if Input.is_key_pressed(KEY_R):
			get_tree().reload_current_scene()
		elif Input.is_key_pressed(KEY_L):
			get_tree().change_scene_to_file("res://scenes/leaderboard_menu.tscn")
		return

	time_left = max(0.0, time_left - delta)
	if timer_label:
		timer_label.text = "%.2f" % time_left

	if player:
		var current_dist := player.global_position.length() / 48.0
		if current_dist > max_distance:
			max_distance = current_dist
		if distance_label:
			distance_label.text = "Distance: %dm (Best: %dm)" % [int(current_dist), int(max_distance)]

	if time_left <= 0.0:
		end_round()

func end_round() -> void:
	is_game_over = true
	if player:
		player.set_physics_process(false)
	if game_over_label:
		game_over_label.text = "TIME'S UP!\nFurthest Distance: %dm\nSubmitting score..." % int(max_distance)
		game_over_label.visible = true

	if not submitted:
		submitted = true
		var final_score := score if score > 0 else int(max_distance) * 10
		await Leaderboard.submit_run(final_score, max_distance)
		if game_over_label:
			game_over_label.text = "TIME'S UP!\nFurthest Distance: %dm\nR = Restart   L = Leaderboard" % int(max_distance)
