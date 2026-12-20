extends TileMapLayer

@export var player: CharacterBody2D
@export var world_seed: int = 1225
@export var seamless_platforms: bool = true

const CHUNK_W := 36
const CHUNK_H := 24
const CELL_W := 18
const CELL_H := 6
const RENDER_RADIUS := 3
const UNLOAD_RADIUS := 6
const SOURCE_ID := 0

const BIOMES := [
	{ "name": "snow", "min_chunks": 0.0, "y_offset": 0 },
	{ "name": "ice", "min_chunks": 2.5, "y_offset": 4 },
	{ "name": "candycane", "min_chunks": 5.0, "y_offset": 4 }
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
		floori(float(tile_pos.x) / CHUNK_W),
		floori(float(tile_pos.y) / CHUNK_H)
	)

func update_chunks() -> void:
	var center := world_to_chunk(player.global_position) if player else Vector2i.ZERO
	for cx in range(center.x - RENDER_RADIUS, center.x + RENDER_RADIUS + 1):
		for cy in range(center.y - RENDER_RADIUS, center.y + RENDER_RADIUS + 1):
			var coord := Vector2i(cx, cy)
			if not generated_chunks.has(coord):
				generate_chunk(coord)
				generated_chunks[coord] = true
	cleanup_far_chunks(center)

func cleanup_far_chunks(center: Vector2i) -> void:
	var to_remove: Array[Vector2i] = []
	for coord: Vector2i in generated_chunks.keys():
		if abs(coord.x - center.x) > UNLOAD_RADIUS or abs(coord.y - center.y) > UNLOAD_RADIUS:
			clear_chunk(coord)
			to_remove.append(coord)
	for coord in to_remove:
		generated_chunks.erase(coord)

func clear_chunk(chunk_coord: Vector2i) -> void:
	var base_tile := Vector2i(chunk_coord.x * CHUNK_W, chunk_coord.y * CHUNK_H)
	for x in range(CHUNK_W):
		for y in range(CHUNK_H):
			erase_cell(base_tile + Vector2i(x, y))

func get_biome_for_distance(dist: float, rng: RandomNumberGenerator) -> Dictionary:
	var blended := dist + rng.randf_range(-0.3, 0.3)
	var chosen := BIOMES[0]
	for b in BIOMES:
		if blended >= b["min_chunks"]:
			chosen = b
	return chosen

func generate_chunk(chunk_coord: Vector2i) -> void:
	if chunk_coord == Vector2i.ZERO:
		place_block_row(Vector2i(-6, 3), 4, 0)
		place_block_row(Vector2i(-15, -3), 3, 0)
		place_block_row(Vector2i(6, -3), 3, 0)
		place_diamond(Vector2i(-1, 9), 0)
		place_diamond(Vector2i(-10, 9), 0)
		place_diamond(Vector2i(8, 9), 0)
		return

	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(chunk_coord.x + world_seed, chunk_coord.y - world_seed))

	var dist := Vector2(chunk_coord).length()
	var biome := get_biome_for_distance(dist, rng)
	var y_off: int = biome["y_offset"]
	var base_tile := Vector2i(chunk_coord.x * CHUNK_W, chunk_coord.y * CHUNK_H)

	for gx in range(2):
		for gy in range(4):
			if dist > 1.5 and rng.randf() < 0.12:
				continue

			var cell_origin := base_tile + Vector2i(gx * CELL_W, gy * CELL_H)
			var snap_y := 0 if rng.randf() < 0.5 else 3

			if rng.randf() < 0.25:
				var d_x := rng.randi_range(1, 4) * 3
				place_diamond(cell_origin + Vector2i(d_x, snap_y), y_off)
			else:
				var max_blocks := 4 if dist < 3.0 else 3
				var count := rng.randi_range(2, max_blocks)
				var max_col := (CELL_W / 3) - count
				var start_x := rng.randi_range(0, max_col) * 3
				place_block_row(cell_origin + Vector2i(start_x, snap_y), count, y_off)

func place_block_row(start: Vector2i, block_count: int, y_offset: int) -> void:
	var total_cols := block_count * 3
	for col in range(total_cols):
		var src_x := col % 3
		if seamless_platforms:
			if col == 0:
				src_x = 0
			elif col == total_cols - 1:
				src_x = 2
			else:
				src_x = 1
		for dy in range(3):
			set_cell(start + Vector2i(col, dy), SOURCE_ID, Vector2i(src_x, dy + y_offset))

func place_diamond(start: Vector2i, y_offset: int) -> void:
	for dx in range(2):
		for dy in range(3):
			set_cell(start + Vector2i(dx, dy), SOURCE_ID, Vector2i(3 + dx, dy + y_offset))
