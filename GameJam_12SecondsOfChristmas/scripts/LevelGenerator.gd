extends TileMapLayer

@export var player: CharacterBody2D
@export var world_seed: int = 1225

const CHUNK_TILES := 12
const CELL_TILES := 4
const RENDER_RADIUS := 2
const SOURCE_ID := 1

const BIOMES := [
	{
		"name": "snow",
		"min_chunks": 0.0,
		"left": Vector2i(0, 0),
		"mid": Vector2i(0, 0),
		"right": Vector2i(0, 0)
	},
	{
		"name": "ice",
		"min_chunks": 4.0,
		"left": Vector2i(0, 1),
		"mid": Vector2i(0, 1),
		"right": Vector2i(0, 1)
	},
	{
		"name": "candycane",
		"min_chunks": 8.0,
		"left": Vector2i(0, 1),
		"mid": Vector2i(0, 1),
		"right": Vector2i(0, 1)
	}
]

var generated_chunks := {}
var last_player_chunk := Vector2i(99999, 99999)

func _ready() -> void:
	update_chunks()

func _process(_delta: float) -> void:
	if not player:
		return
	var current_chunk := world_to_chunk(player.global_position)
	if current_chunk != last_player_chunk:
		last_player_chunk = current_chunk
		update_chunks()

func world_to_chunk(world_pos: Vector2) -> Vector2i:
	var tile_pos := local_to_map(to_local(world_pos))
	return Vector2i(
		floori(float(tile_pos.x) / CHUNK_TILES),
		floori(float(tile_pos.y) / CHUNK_TILES)
	)

func update_chunks() -> void:
	var center := world_to_chunk(player.global_position) if player else Vector2i.ZERO
	for cx in range(center.x - RENDER_RADIUS, center.x + RENDER_RADIUS + 1):
		for cy in range(center.y - RENDER_RADIUS, center.y + RENDER_RADIUS + 1):
			var coord := Vector2i(cx, cy)
			if not generated_chunks.has(coord):
				generate_chunk(coord)
				generated_chunks[coord] = true

func get_biome_for_distance(dist: float, rng: RandomNumberGenerator) -> Dictionary:
	var blended_dist := dist + rng.randf_range(-0.4, 0.4)
	var chosen := BIOMES[0]
	for biome in BIOMES:
		if blended_dist >= biome["min_chunks"]:
			chosen = biome
	return chosen

func generate_chunk(chunk_coord: Vector2i) -> void:
	if chunk_coord == Vector2i.ZERO:
		var start_biome := BIOMES[0]
		place_platform(Vector2i(-3, 2), 6, start_biome)
		place_platform(Vector2i(-6, -2), 3, start_biome)
		place_platform(Vector2i(3, -2), 3, start_biome)
		place_platform(Vector2i(-2, 6), 4, start_biome)
		return

	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(chunk_coord.x + world_seed, chunk_coord.y - world_seed))

	var dist_from_origin := Vector2(chunk_coord).length()
	var biome := get_biome_for_distance(dist_from_origin, rng)
	var base_tile := chunk_coord * CHUNK_TILES
	var cells_per_side := CHUNK_TILES / CELL_TILES

	for gx in range(cells_per_side):
		for gy in range(cells_per_side):
			if dist_from_origin > 2.0 and rng.randf() < 0.15:
				continue

			var max_len := 4 if dist_from_origin < 4.0 else 3
			var min_len := 3 if dist_from_origin < 3.0 else 2
			var plat_len := rng.randi_range(min_len, max_len)

			var jitter_x := rng.randi_range(0, max(0, CELL_TILES - plat_len))
			var jitter_y := rng.randi_range(0, CELL_TILES - 2)

			var start_tile := base_tile + Vector2i(gx * CELL_TILES + jitter_x, gy * CELL_TILES + jitter_y)
			place_platform(start_tile, plat_len, biome)

func place_platform(start: Vector2i, length: int, biome: Dictionary) -> void:
	for i in range(length):
		var atlas: Vector2i = biome["mid"]
		if i == 0:
			atlas = biome["left"]
		elif i == length - 1:
			atlas = biome["right"]
		print("set_cell -> pos:", start + Vector2i(i, 0), " src:", SOURCE_ID, " atlas:", atlas)
		set_cell(start + Vector2i(i, 0), SOURCE_ID, atlas)
