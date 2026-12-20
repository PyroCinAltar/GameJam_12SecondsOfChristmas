extends Node

var player_name: String = ""

func submit_run(score: int, distance: float) -> void:
	if player_name.strip_edges() == "":
		player_name = "Anonymous"

	await Talo.players.identify("username", player_name)

	var score_result = await Talo.leaderboards.add_entry("high_score", score)
	var dist_result = await Talo.leaderboards.add_entry("distance", int(distance))

	print("Score submitted: ", score_result)
	print("Distance submitted: ", dist_result)
