extends Control

@onready var score_list: ItemList = $Tabs/Score/List
@onready var dist_list: ItemList = $Tabs/Distance/List

func _ready() -> void:
	var player_name: String = Leaderboard.player_name
	if player_name.strip_edges() == "":
		player_name = "Anonymous"
		Leaderboard.player_name = player_name

	await Talo.players.identify("username", player_name)

	await _fill(score_list, "high_score")
	await _fill(dist_list, "distance")

func _fill(list: ItemList, board: String) -> void:
	list.clear()
	var res = await Talo.leaderboards.get_top_entries(board, 10)
	if res == null:
		list.add_item("Could not load " + board)
		push_warning("get_top_entries failed for: " + board)
		return
	if res.top_entries.is_empty():
		list.add_item("No entries yet")
		return
	for e in res.top_entries:
		list.add_item("%d. %s - %d" % [e.position + 1, e.player_alias.identifier, e.score])

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
