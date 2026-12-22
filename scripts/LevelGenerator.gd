extends TileMapLayer

signal player_hit_killbox

@export var player: CharacterBody2D
@export var world_seed: int = 1225
@export var use_random_seed: bool = true
@export var seamless_platforms: bool = true
@export var kill_chunks_down: float = 6.0

@export_group("Spawn Props")
@export var cabin_scene: PackedScene
@export var christmas_tree_scene: PackedScene

@export_group("Powerups")
@export var powerup_pickup_scene: PackedScene
@export var powerup_pool: Array[Resource]
@export_range(0.0, 1.0) var powerup_spawn_chance: float = 0.02

@onready var killzone_visual: Polygon2D = get_node_or_null("KillzoneVisual")

const CHUNK_W := 36
const CHUNK_H := 24
const CELL_W := 18
const CELL_H := 6
const RENDER_RADIUS := 3
const UNLOAD_RADIUS := 6
const SOURCE_ID := 0

const BIOMES := [
	{ "name": "snow", "min_chunks": 0.0, "y_offset": 0, "speed_mult": 1.0 },
	{ "name": "ice", "min_chunks": 2.5, "y_offset": 4, "speed_mult": 1.15 },
	{ "name": "candycane", "min_chunks": 5.0, "y_offset": 8, "speed_mult": 1.3 }
]

var generated_chunks := {}
var last_player_chunk := Vector2i(99999, 99999)
var spawn_props: Array[Node2D] = []
var chunk_powerups := {}

func _ready() -> void:
	clear()
	if use_random_seed:
		randomize()
		world_seed = randi()
	
	if player:
		player.global_position = to_global(map_to_local(Vector2i(18, 10)))

	setup_killzone_visual()
	update_chunks()

func setup_killzone_visual() -> void:
	if not killzone_visual:
		return
	var kill_tile_y := int(kill_chunks_down * CHUNK_H)
	var kill_local_y := map_to_local(Vector2i(0, kill_tile_y)).y
	killzone_visual.polygon = PackedVector2Array([
		Vector2(-4000.0, 0.0),
		Vector2(4000.0, 0.0),
		Vector2(4000.0, 2000.0),
		Vector2(-4000.0, 2000.0)
	])
	killzone_visual.position = Vector2(0.0, kill_local_y)

func _process(_delta: float) -> void:
	if not player:
		return

	if killzone_visual:
		killzone_visual.position.x = to_local(player.global_position).x
	
	var tile_pos := local_to_map(to_local(player.global_position))
	if float(tile_pos.y) >= kill_chunks_down * CHUNK_H:
		player_hit_killbox.emit()
		player.global_position.y = 0.0
		player.velocity.y = 0.0
	
	var current_chunk := world_to_chunk(player.global_position)
	if current_chunk != last_player_chunk:
		last_player_chunk = current_chunk
		update_player_zone_speed(current_chunk)
		update_chunks()

func update_player_zone_speed(chunk_coord: Vector2i) -> void:
	if not player or not ("zone_speed_multiplier" in player):
		return
	var dist := Vector2(chunk_coord).length()
	var chosen := BIOMES[0]
	for b in BIOMES:
		if dist >= b["min_chunks"]:
			chosen = b
	player.zone_speed_multiplier = chosen["speed_mult"]

func reset_world() -> void:
	clear()
	generated_chunks.clear()
	
	for prop in spawn_props:
		if is_instance_valid(prop):
			prop.queue_free()
	spawn_props.clear()

	for coord in chunk_powerups.keys():
		for item in chunk_powerups[coord]:
			if is_instance_valid(item):
				item.queue_free()
	chunk_powerups.clear()
	
	last_player_chunk = Vector2i(99999, 99999)
	
	if use_random_seed:
		world_seed = randi()
	if player:
		player.global_position = to_global(map_to_local(Vector2i(18, 10)))
		player.velocity = Vector2.ZERO
		if "zone_speed_multiplier" in player:
			player.zone_speed_multiplier = BIOMES[0]["speed_mult"]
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

	if chunk_powerups.has(chunk_coord):
		for item in chunk_powerups[chunk_coord]:
			if is_instance_valid(item):
				item.queue_free()
		chunk_powerups.erase(chunk_coord)

func get_biome_for_distance(dist: float, rng: RandomNumberGenerator) -> Dictionary:
	var blended := dist + rng.randf_range(-0.3, 0.3)
	var chosen := BIOMES[0]
	for b in BIOMES:
		if blended >= b["min_chunks"]:
			chosen = b
	return chosen

func generate_chunk(chunk_coord: Vector2i) -> void:
	if chunk_coord == Vector2i.ZERO:
		var platform_start := Vector2i(6, 12)
		place_block_row(platform_start, 8, 0)
		spawn_starting_props(platform_start)
		return

	var rng := RandomNumberGenerator.new()
	rng.seed = hash([world_seed, chunk_coord.x, chunk_coord.y])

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
				var row_start := cell_origin + Vector2i(start_x, snap_y)
				place_block_row(row_start, count, y_off)

				if rng.randf() < powerup_spawn_chance:
					try_spawn_powerup(chunk_coord, row_start, count, rng)

func try_spawn_powerup(chunk_coord: Vector2i, row_start: Vector2i, block_count: int, rng: RandomNumberGenerator) -> void:
	if not powerup_pickup_scene or powerup_pool.is_empty():
		return

	var pickup := powerup_pickup_scene.instantiate() as Area2D
	pickup.data = powerup_pool[rng.randi() % powerup_pool.size()]

	var random_col := rng.randi_range(0, (block_count * 3) - 1)
	var tile_h := float(tile_set.tile_size.y) if tile_set else 16.0
	var top_surface_offset := Vector2(0.0, -tile_h * 0.5)

	pickup.position = map_to_local(row_start + Vector2i(random_col, 0)) + top_surface_offset + Vector2(0.0, -8.0)
	add_child(pickup)

	if not chunk_powerups.has(chunk_coord):
		chunk_powerups[chunk_coord] = []
	chunk_powerups[chunk_coord].append(pickup)

func spawn_starting_props(platform_start: Vector2i) -> void:
	var tile_h := float(tile_set.tile_size.y) if tile_set else 16.0
	var top_surface_offset := Vector2(0.0, -tile_h * 0.5)

	if cabin_scene:
		var cabin := cabin_scene.instantiate() as Node2D
		cabin.position = map_to_local(platform_start + Vector2i(4, 0)) + top_surface_offset
		add_child(cabin)
		spawn_props.append(cabin)

	if christmas_tree_scene:
		var tree := christmas_tree_scene.instantiate() as Node2D
		tree.position = map_to_local(platform_start + Vector2i(19, 0)) + top_surface_offset
		add_child(tree)
		spawn_props.append(tree)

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
