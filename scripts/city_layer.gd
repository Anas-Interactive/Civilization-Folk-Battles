extends TileMapLayer
class_name CityLayer
const city_scene = preload("res://scenes/city.tscn")
const MIN_STARTING_CITY_DISTANCE := 5

## Emitted when a city is destroyed
signal city_destroyed()
signal city_owner_changed()

var cities: Array[City] = []
var initial_city_coords: Array[Vector2i] = []

func _ready() -> void:
	child_entered_tree.connect(_city_added)
	child_exiting_tree.connect(_city_removed)

## Called every time a new city is added to tilemap
func _city_added(city: City) -> void:
	await city.ready
	cities.append(city)

## Called every time a city is removed from tilemap
func _city_removed(city: City) -> void:
	cities.erase(city)

## Use this to create and add city from within code
func add_city(coords: Vector2i, city_owner: Player, city_name = "") -> void:
	var new_city: City = city_scene.instantiate()
	add_child(new_city)	
	if city_name != "":
		new_city.set_city_name(city_name)
	new_city.set_city_owner(city_owner)
	new_city.city_coords = coords
	new_city.position = map_to_local(coords)
	_reveal_city_area(new_city)
	new_city.destroyed.connect(_on_city_destroyed)
	new_city.owner_changed.connect(_on_city_owner_changed)

func _reveal_city_area(city: City) -> void:
	for x in range(-city.city_radius, city.city_radius + 1):
		for y in range(-city.city_radius, city.city_radius + 1):
			if Vector2(x, y).length() <= city.city_radius:
				var cell := city.city_coords + Vector2i(x, y)
				if cell not in city.city_owner.uncovered_cells:
					city.city_owner.uncovered_cells.append(cell)

func _on_city_destroyed(city:City):
	await city.tree_exited
	city_destroyed.emit()

func _on_city_owner_changed(_city: City) -> void:
	city_owner_changed.emit()

## Creates the first city for given player
func create_initial_city(map_layer:MapLayer, resource_layer:ResourceLayer, city_owner:Player) -> void:
	var valid_coords: Array[Vector2i] = []
	for x in range(map_layer.width):
		for y in range(map_layer.height):
			var coords := Vector2i(x, y)
			var map_tile = map_layer.terrain_dict.find_key(map_layer.get_cell_atlas_coords(coords))
			var resource = resource_layer.resource_dict.find_key(resource_layer.get_cell_atlas_coords(coords))
			if map_tile == "ocean" or map_tile == "empty" or resource != "empty":
				continue
			if not _is_far_enough_from_starting_cities(coords):
				continue
			valid_coords.append(coords)

	if valid_coords.is_empty():
		push_error("Unable to place starting city: no eligible tile is at least %d tiles from other starting cities." % MIN_STARTING_CITY_DISTANCE)
		return

	var city_coords: Vector2i = valid_coords.pick_random()
	add_city(city_coords, city_owner)
	initial_city_coords.append(city_coords)

func _is_far_enough_from_starting_cities(coords: Vector2i) -> bool:
	var min_distance_squared := MIN_STARTING_CITY_DISTANCE * MIN_STARTING_CITY_DISTANCE
	for existing_coords in initial_city_coords:
		if (coords - existing_coords).length_squared() < min_distance_squared:
			return false
	return true

## Returns city at given position, returns null if no city was found
func get_city_at_position(pos:Vector2)->City:
	var map_pos=local_to_map(pos)
	for city in cities:
		if city!=null and is_instance_valid(city):
			if local_to_map(city.position)==map_pos:
				return city
	return null

## Returns an array of coordinates close to existing cities
func get_coords_around_cities() -> Array[Vector2i]:
	var coords_array: Array[Vector2i]
	for city in cities:
		for x in range(-5, 5):
			for y in range(-5, 5):
				coords_array.append(Vector2i(city.city_coords.x + x, city.city_coords.y + y))
	return coords_array

## Use this to add already created city from within code
func add_existing_city(new_city: City) -> void:
	add_child(new_city)

## Use this to remove all cities (used when loading save)
func clear_cities() -> void:
	for city in self.get_children():
		remove_child(city)
		city.queue_free()
	initial_city_coords.clear()
	
## Called when switching turns to switch fog for cities
func switch_city_fog(currentPlayer: Player) -> void:
	for city in cities:
		if city.city_owner == currentPlayer:
			city.fog_disperser_point_light.visible = true
		else:
			city.fog_disperser_point_light.visible = false

func get_resources_from_cities(currentPlayer: Player) -> void:
	for city in cities:
		if city.city_owner == currentPlayer:
			city.recalculate_resource_production()
			city.collect_resources()
			city.collect_building_boons()

func reload_city(saved_city: City) -> void:
	var players_manager: PlayersManager = get_tree().get_first_node_in_group("players")
	var saved_city_owner: Player = players_manager.players[saved_city.city_owner.player_id]
	add_city(saved_city.city_coords, saved_city_owner, saved_city.city_name)
	var restored_city: City = cities[cities.size()-1]
	restored_city.set_city_radius(saved_city.city_radius)
	restored_city.building_limit = saved_city.building_limit
	restored_city.buildings = saved_city.buildings
	restored_city.city_level = saved_city.city_level
	restored_city.fog_disperser.set_radius(saved_city.city_radius)
	restored_city.texture = saved_city.texture
	restored_city.call_deferred(
		"restore_saved_health",
		saved_city.city_health,
		saved_city.max_city_health
	)
