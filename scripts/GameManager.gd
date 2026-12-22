extends Node2D

@export var player: CharacterBody2D
@export var timer_label: Label
@export var score_label: Label
@export var game_over_label: Label

const ROUND_TIME := 12.0
const TILE_SIZE := 48.0
const POINTS_PER_UNIT := 10.0

var time_left := ROUND_TIME
var start_pos := Vector2.ZERO
var max_dist := 0.0
var max_cardinal_dist := 0.0
var score := 0
var visual_score := 0
var is_game_over := false
var submitted := false

func _ready() -> void:
	Music.play_game_music()
	if player:
		start_pos = player.global_position

func add_score(amount: int) -> void:
	score += amount

func _process(delta: float) -> void:
	if is_game_over:
		if Input.is_key_pressed(KEY_R):
			get_tree().reload_current_scene()
		elif Input.is_key_pressed(KEY_L):
			get_tree().change_scene_to_file("res://scenes/leaderboard_menu.tscn")
		elif Input.is_key_pressed(KEY_M):
			get_tree().change_scene_to_file("res://scenes/menu.tscn")
		return

	time_left = max(0.0, time_left - delta)
	if timer_label:
		timer_label.text = "%.2f" % time_left

	if player:
		var dist_x := absf(player.global_position.x - start_pos.x) / TILE_SIZE
		var dist_y := absf(player.global_position.y - start_pos.y) / TILE_SIZE
		var cardinal_dist := dist_x + dist_y

		if dist_x > max_dist:
			max_dist = dist_x

		if cardinal_dist > max_cardinal_dist:
			max_cardinal_dist = cardinal_dist

		var target_score := score + int(max_cardinal_dist * POINTS_PER_UNIT)
		if visual_score < target_score:
			visual_score += 1

		if score_label:
			score_label.text = "Score: %d" % visual_score

	if time_left <= 0.0:
		end_round()

func end_round() -> void:
	is_game_over = true
	if player:
		player.set_physics_process(false)
		var anim := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if anim:
			anim.play("idle")

	var final_score := score + int(max_cardinal_dist * POINTS_PER_UNIT)
	if score_label:
		score_label.text = "Score: %d" % final_score
	if game_over_label:
		game_over_label.text = "TIME'S UP!\nFinal Score: %d (Max Dist: %dm)\nSubmitting score..." % [final_score, int(max_dist)]
		game_over_label.visible = true

	if not submitted:
		submitted = true
		await Leaderboard.submit_run(final_score, max_dist)
		if game_over_label:
			game_over_label.text = "TIME'S UP!\nFinal Score: %d (Max Dist: %dm)\nR = Restart   L = Leaderboard   M = Main Menu" % [final_score, int(max_dist)]
