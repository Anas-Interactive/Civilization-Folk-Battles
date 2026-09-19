#pomysl jest taki zeby po utworzeniu miasto sprawdzalo okolice w danym promieniu
#czy znajduja sie jakies zasoby, jesli tak to wtedy produkcja danego surowca co ture
#zwieksza sie, w miescie mozna budowac budynki za surowce, ktore daja rozne korzysci
#w miescie mozna tez rekrutowac jednostki, wojownikow, pracownikow itd
#po nacisnieciu na miasto ma pojawic sie menu z zbudowanymi  w nim budynkami,
#informacje o produkcji, mozliwosc budowy budynkow i jednostek
#wrogie jednostki moglyby zaatakowac miasto i je zniszczyc jesli jego punkty
#wytrzymalosci spadna do 0.

extends Sprite2D
class_name City

## Emitted when the [City] is destroyed :(
signal destroyed(city:City)
signal owner_changed(city:City)

@onready var name_label:Label=$Label
@onready var fog_disperser:CityFogDisperser=$CityFogDisperser
@onready var fog_disperser_point_light = $CityFogDisperser/PointLight2D
@onready var resource_scan_area:Area2D=$Area2D
@onready var resource_scan_area_shape:CircleShape2D=$Area2D/CollisionShape2D.shape
@onready var city_menu: CanvasLayer = $City_Menu
@onready var flag:Sprite2D=$CityFlag
@onready var health_bar:HealthBar =$HealthBar
var default_city_names = ["Gliwice", "Katowice", "Tychy", "Częstochowa", "Zabrze", "Mikołów", "Chorzów", "Ruda Śląska", "Sosnowiec", "Orzesze"]

@export_category("City")
## The city's name
@export var city_name:String=default_city_names.pick_random()
## Radius of the city's visibility and resource harvesting regions
@export var city_radius:int=5
## The city's HP
@export var city_health:int=100:
	set(value):
		city_health=value
		if health_bar!=null:
			health_bar.update_health_bar(city_health)
	get:
		return city_health
## Maximum city HP
@export var max_city_health:int=100:
	set(value):
		max_city_health=value
		if health_bar!=null:
			health_bar.max_value=max_city_health
	get:
		return max_city_health
## Maximum number of buildings that can be built in this city
@export var building_limit:int=5
## How many units of gold the city produces per turn
@export var gold_production:int=1
## How many units of food the city produces per turn
@export var food_production:int=1
## How many units of wood the city produces per turn
@export var wood_production:int=1
## How many units of stone the city produces per turn
@export var stone_production:int=1
## How many units of steel the city produces per turn
@export var steel_production:int=1
## Status of city
@export var city_level:int=0

@export_storage var city_owner: Player
@export_storage var city_coords: Vector2i
@export_storage var buildings: Array[BuildingBaseClass]=[]
var resource_layer:ResourceLayer
var map_layer:MapLayer
var city_info_arr: Array
 
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !(get_tree().get_first_node_in_group("resource_layer") is ResourceLayer):
		printerr(name+": Resource layer not found")
	else:
		resource_layer=get_tree().get_first_node_in_group("resource_layer")
	map_layer = get_tree().get_first_node_in_group("map_layer") as MapLayer
	
	resource_scan_area_shape.radius=city_radius*MapInfo.CELL_SIZE

	name_label.text=city_name
	if city_owner!=null:#set flag color to match that of the player
		flag.modulate=city_owner.flag_color
	fog_disperser.set_radius(city_radius)
	fog_disperser.set_fog_disperser_enabled(true)
	fog_disperser_point_light.visible = true
	resource_scan_area.force_update_transform()
	
	health_bar.max_value=max_city_health
	health_bar.value = city_health
	call_deferred("recalculate_resource_production")

func take_damage(dmg_points:int, attacking_player: Player = null)->void:
	city_health-=dmg_points
	if city_health<=0:
		if attacking_player != null and attacking_player != city_owner:
			capture(attacking_player)
			return
		var current_player: Player = get_tree().get_first_node_in_group("players").current_player
		current_player.gold += 20
		UISoundPlayer.play_sound(load("res://audio/destroy_building.ogg"))
		destroyed.emit(self)
		queue_free()

func capture(new_owner: Player) -> void:
	city_owner = new_owner
	city_health = max(1, int(max_city_health * 0.5))
	flag.modulate = new_owner.flag_color
	owner_changed.emit(self)
	var user_interface = get_tree().get_first_node_in_group("user_interface")
	if user_interface != null:
		user_interface.update_action_info(city_name + " captured! Production is now yours.", Color(0.45, 1.0, 0.55), 3)

#collect resources produced by the city
#and give them to the city owner
func collect_resources()->void:
	city_owner.gold+=gold_production
	city_owner.wood+=wood_production
	city_owner.stone+=stone_production
	city_owner.steel+=steel_production
	city_owner.food+=food_production
	
#intended to be called at the start of every turn
#to collect resources etc, from owned buildings
func collect_building_boons()->void:
	for building in buildings:
		building.grant_boon(self)

func recalculate_resource_production() -> void:
	if resource_layer == null or map_layer == null:
		return
	food_production = 1
	wood_production = 1
	stone_production = 1
	steel_production = 1
	var terrain := str(map_layer.terrain_dict.find_key(map_layer.get_cell_atlas_coords(city_coords)))
	var biome_modifier := get_biome_production_modifier(terrain)
	food_production += biome_modifier["food"]
	wood_production += biome_modifier["wood"]
	stone_production += biome_modifier["stone"]
	steel_production += biome_modifier["steel"]
	gold_production = 1 + biome_modifier["gold"]
	for x in range(-city_radius, city_radius + 1):
		for y in range(-city_radius, city_radius + 1):
			if Vector2(x, y).length() > city_radius:
				continue
			var cell := city_coords + Vector2i(x, y)
			var tile_data: TileData = resource_layer.get_cell_tile_data(cell)
			if tile_data == null:
				continue
			match str(tile_data.get_custom_data("resource_type")):
				"food":
					food_production += 1
				"wood":
					wood_production += 1
				"stone":
					stone_production += 1
				"steel":
					steel_production += 1
	apply_decoration_bonuses()
	food_production = max(food_production, 1)
	wood_production = max(wood_production, 1)
	stone_production = max(stone_production, 1)
	steel_production = max(steel_production, 1)
	gold_production = max(gold_production, 1)

func get_biome_production_modifier(terrain: String) -> Dictionary:
	match terrain:
		"grass":
			return {"gold": 0, "food": 2, "wood": 1, "stone": 0, "steel": 0}
		"desert":
			return {"gold": 1, "food": -1, "wood": -1, "stone": 1, "steel": 0}
		"mountain":
			return {"gold": 0, "food": -1, "wood": -1, "stone": 2, "steel": 1}
		"snow":
			return {"gold": 0, "food": -1, "wood": -1, "stone": 1, "steel": 1}
		_:
			return {"gold": 0, "food": 0, "wood": 0, "stone": 0, "steel": 0}

func apply_decoration_bonuses() -> void:
	if map_layer == null:
		return
	var animal_count := 0
	var village_count := 0
	var food_decoration_count := 0
	var orchard_count := 0
	for decoration in map_layer.get_children():
		if decoration.name != "MapDecoration" or not decoration.has_meta("decoration_type"):
			continue
		var decoration_cell: Vector2i = map_layer.local_to_map(decoration.position)
		if Vector2(decoration_cell - city_coords).length() > city_radius:
			continue
		match str(decoration.get_meta("decoration_type")):
			"cow", "pig", "sheep":
				animal_count += 1
			"village":
				village_count += 1
			"animal_hut", "farm_growing", "farm_ready", "farm_harvested":
				food_decoration_count += 1
			"orchard":
				orchard_count += 1
	food_production += animal_count + food_decoration_count + orchard_count
	wood_production += orchard_count
	gold_production += village_count

func set_city_owner(new_city_owner:Player):
	city_owner=new_city_owner
	flag.modulate=new_city_owner.flag_color
	
func set_city_name(new_city_name: String):
	city_name = new_city_name
	name_label.text = new_city_name
	
func set_city_radius(new_radius: int):
	city_radius = new_radius
	resource_scan_area_shape.radius=city_radius*MapInfo.CELL_SIZE

func restore_saved_health(saved_health: int, saved_max_health: int) -> void:
	max_city_health = saved_max_health
	city_health = saved_health
	if health_bar != null:
		health_bar.max_value = max_city_health
		health_bar.value = city_health
	
#scan city area for resources, check type and increase production for found resources
func _on_area_2d_body_shape_entered(_body_rid: RID, _body: Node2D, _body_shape_index: int, _local_shape_index: int) -> void:
	if resource_layer == null:
		return
	recalculate_resource_production()

func update_city_info() -> void:
	var buildings_gold_production = 0
	var buildings_wood_production = 0
	var buildings_stone_production = 0
	var buildings_steel_production = 0
	var buildings_food_production = 0
	
	for building in buildings:
		buildings_gold_production += building.gold_production
		buildings_wood_production += building.wood_production
		buildings_stone_production += building.stone_production
		buildings_steel_production += building.steel_production
		buildings_food_production += building.food_production
	
	city_info_arr = [
		"City radius: "+str(city_radius), 
		"Biome: "+get_city_terrain_name(),
		"HP: "+str(city_health), 
		"Gold production: "+str(gold_production + buildings_gold_production), 
		"Food production: "+str(food_production + buildings_food_production), 
		"Wood production: "+str(wood_production + buildings_wood_production), 
		"Stone production: "+str(stone_production + buildings_stone_production), 
		"Steel production: "+str(steel_production + buildings_steel_production)
		]
	var i = 0
	for property in city_info_arr:
		city_menu.editTextOfButton(i, str(city_info_arr[i]))
		i+=1	

func get_city_terrain_name() -> String:
	if map_layer == null:
		return "Unknown"
	return str(map_layer.terrain_dict.find_key(map_layer.get_cell_atlas_coords(city_coords))).capitalize()

func _on_touch_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:		
	var current_player: Player = get_tree().get_first_node_in_group("players").current_player
	if event is InputEventScreenTouch and event.is_pressed() and current_player == city_owner:
		#Nadanie nazwy menu - nazwa miasta
		#Oraz dodanie informacji o tym mieście do menu
		city_menu.menuName(city_name)
		recalculate_resource_production()
		update_city_info()
		city_menu.windowPopup()
		if city_level == 2:
			city_menu.disableUpgrade()

## Called when new city first appears on map
func _on_city_fog_disperser_city_entered(coords: Vector2i) -> void:
	var current_player: Player = get_tree().get_first_node_in_group("players").current_player
	var fog_layer: FogThickLayer= get_tree().get_first_node_in_group("fog")
	city_owner.uncovered_cells.append(coords)
	if current_player == city_owner:
		fog_layer.append_uncovered_cells(current_player.uncovered_cells)
