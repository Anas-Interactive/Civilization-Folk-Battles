extends Control

@onready var world: Node2D = $World
@onready var terrain: TileMapLayer = $World/Terrain
@onready var resources: TileMapLayer = $World/Resources
@onready var decorations: Node2D = $World/Decorations

var world_origin := Vector2.ZERO

func _ready() -> void:
	_build_world()
	_position_world()
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	_animate_world()

func _build_world() -> void:
	var elevation_noise := FastNoiseLite.new()
	elevation_noise.seed = 2025
	elevation_noise.frequency = 0.09
	elevation_noise.fractal_octaves = 3

	var climate_noise := FastNoiseLite.new()
	climate_noise.seed = 4701
	climate_noise.frequency = 0.065

	var resource_noise := FastNoiseLite.new()
	resource_noise.seed = 3197
	resource_noise.frequency = 0.16
	resource_noise.fractal_octaves = 2

	var rng := RandomNumberGenerator.new()
	rng.seed = 2025

	for x in range(-18, 18):
		for y in range(-14, 14):
			var cell := Vector2i(x, y)
			var elevation := elevation_noise.get_noise_2d(x, y)
			var climate := climate_noise.get_noise_2d(x + 120, y - 70)
			var terrain_id := 1

			if elevation < -0.18:
				terrain_id = 4
			elif elevation > 0.5:
				terrain_id = 2
			elif climate < -0.55:
				terrain_id = 3
			elif climate > 0.55:
				terrain_id = 0

			terrain.set_cell(cell, 0, Vector2i(terrain_id, 0))

			var resource_cluster := clampf((resource_noise.get_noise_2d(x, y) + 1.0) * 0.5, 0.0, 1.0)
			var resource_chance := lerpf(0.04, 0.19, resource_cluster)
			if terrain_id == 2:
				resource_chance = minf(resource_chance + 0.04, 0.24)

			if rng.randf() <= resource_chance:
				resources.set_cell(cell, 0, Vector2i(_choose_resource(terrain_id, rng), 0))
				continue

			_add_scenery(cell, terrain_id, rng)

func _choose_resource(terrain_id: int, rng: RandomNumberGenerator) -> int:
	match terrain_id:
		0:
			return 4 if rng.randf() < 0.5 else 7
		1:
			return [0, 2, 5, 8][rng.randi_range(0, 3)]
		2:
			return 10
		3:
			return [1, 3, 6][rng.randi_range(0, 2)]
		4:
			return 9
		_:
			return 9

func _add_scenery(cell: Vector2i, terrain_id: int, rng: RandomNumberGenerator) -> void:
	var roll := rng.randf()
	var options: Array[String] = []

	match terrain_id:
		0:
			if roll < 0.022:
				options = ["village"]
		1:
			if roll < 0.018:
				options = ["cow", "pig", "sheep"]
			elif roll < 0.042:
				options = ["farm_growing", "farm_ready", "farm_harvested"]
			elif roll < 0.052:
				options = ["animal_hut", "orchard"]
		3:
			if roll < 0.022:
				options = ["snow_mountain", "sheep"]
		4:
			if roll < 0.018:
				options = ["fisherman_boat"]

	if options.is_empty():
		return

	var decoration_type := options[rng.randi_range(0, options.size() - 1)]
	var decoration := Sprite2D.new()
	decoration.name = "MenuScenery"
	decoration.texture = MapLayer.DECORATION_TEXTURES[decoration_type] as Texture2D
	decoration.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	decoration.scale = Vector2(0.5, 0.5)
	decoration.position = terrain.map_to_local(cell)
	decorations.add_child(decoration)

func _position_world() -> void:
	world_origin = get_viewport_rect().size * 0.5
	world.position = world_origin
	world.scale = Vector2(1.5, 1.5)

func _animate_world() -> void:
	var tween := create_tween().set_loops()
	tween.tween_property(world, "position", world_origin + Vector2(12, -8), 24.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(world, "position", world_origin, 24.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_viewport_size_changed() -> void:
	_position_world()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_node_ready():
		_position_world()
