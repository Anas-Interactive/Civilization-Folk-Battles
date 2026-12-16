extends TileMapLayer
class_name MapLayer


var previous_cell:Vector2=Vector2(0,0)
var noise=FastNoiseLite.new()
var decoration_rng := RandomNumberGenerator.new()

const DECORATION_TEXTURES: Dictionary = {
	"cow": preload("res://img/essentials-4xgames-tileset/tile-animal-cow.png"),
	"pig": preload("res://img/essentials-4xgames-tileset/tile-animal-pig.png"),
	"sheep": preload("res://img/essentials-4xgames-tileset/tile-animal-sheep.png"),
	"animal_hut": preload("res://img/essentials-4xgames-tileset/tile-animal-hut.png"),
	"farm_growing": preload("res://img/essentials-4xgames-tileset/tile-farm-growing.png"),
	"farm_ready": preload("res://img/essentials-4xgames-tileset/tile-farm-ready.png"),
	"farm_harvested": preload("res://img/essentials-4xgames-tileset/tile-farm-harvested.png"),
	"orchard": preload("res://img/essentials-4xgames-tileset/tile-orchard.png"),
	"snow_mountain": preload("res://img/essentials-4xgames-tileset/snow-mountain.png"),
	"fish": preload("res://img/essentials-4xgames-tileset/tile-fish.png"),
	"fisherman_boat": preload("res://img/essentials-4xgames-tileset/tile-fisherman-boat.png"),
	"village": preload("res://img/essentials-4xgames-tileset/tile-village.png")
}

@export_category("Map generation")
## Width of the map. Should be divisible by 16
@export_range(MapInfo.CHUNK_SIZE,640,MapInfo.CHUNK_SIZE) var width:int=MapInfo.CHUNK_SIZE*4
## Height of the map. Should be divisible by 16
@export_range(MapInfo.CHUNK_SIZE,640,MapInfo.CHUNK_SIZE)var height:int=MapInfo.CHUNK_SIZE*2
## Simplex noise seed, random by default
@export var map_seed:int=randi()
#terrain types and their position in tile set atlas
var terrain_dict:Dictionary={
	"desert":Vector2i(0,0),
	"grass":Vector2i(1,0),
	"mountain":Vector2i(2,0),
	"snow":Vector2i(3,0),
	"ocean":Vector2i(4,0),
	"empty":Vector2i(-1,-1)}

func _ready() -> void:
	noise.noise_type=FastNoiseLite.TYPE_SIMPLEX
	noise.seed=map_seed
	noise.fractal_octaves=5

func set_seed(new_seed: String) -> void:
	map_seed = hash(new_seed)
	noise.seed= map_seed

func generate_map()->void:
	clear_decorations()
	for x in width:
		for y in height:
			var rand:int=int((noise.get_noise_2d(x,y)+1)*5)%5
			set_cell(Vector2i(x,y),0,Vector2i(rand,0),0)

func generate_decorations(resource_layer: ResourceLayer) -> void:
	decoration_rng.seed = map_seed
	var terrain_by_coords: Dictionary = {}
	for terrain_name in terrain_dict:
		terrain_by_coords[terrain_dict[terrain_name]] = terrain_name

	var resource_by_coords: Dictionary = {}
	for resource_name in resource_layer.resource_dict:
		resource_by_coords[resource_layer.resource_dict[resource_name]] = resource_name

	for x in width:
		for y in height:
			var cell := Vector2i(x, y)
			var tile_data: TileData = get_cell_tile_data(cell)
			if tile_data == null:
				continue
			var terrain: String = str(terrain_by_coords.get(get_cell_atlas_coords(cell), "empty"))
			var resource: String = str(resource_by_coords.get(resource_layer.get_cell_atlas_coords(cell), "empty"))
			if resource != "empty":
				continue
			if terrain != "grass" and terrain != "snow" and terrain != "ocean" and terrain != "desert":
				continue

			var decoration_name: String = choose_decoration(terrain)
			if decoration_name != "":
				add_decoration(cell, DECORATION_TEXTURES[decoration_name] as Texture2D, decoration_name)

func choose_decoration(terrain: String) -> String:
	var roll := decoration_rng.randf()
	if terrain == "ocean":
		if roll < 0.035:
			return "fish"
		if roll < 0.045:
			return "fisherman_boat"
	elif terrain == "grass":
		if roll < 0.035:
			return "cow"
		if roll < 0.065:
			return "pig"
		if roll < 0.09:
			return "sheep"
		if roll < 0.105:
			return "animal_hut"
		if roll < 0.125:
			return "farm_growing"
		if roll < 0.14:
			return "farm_ready"
		if roll < 0.15:
			return "farm_harvested"
		if roll < 0.165:
			return "orchard"
	elif terrain == "snow" and roll < 0.16:
		return "snow_mountain"
	elif terrain == "desert":
		if roll < 0.025:
			return "village"
	return ""

func add_decoration(cell: Vector2i, texture: Texture2D, decoration_type: String) -> void:
	var decoration := Sprite2D.new()
	decoration.name = "MapDecoration"
	decoration.set_meta("decoration_type", decoration_type)
	decoration.texture = texture
	decoration.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	decoration.scale = Vector2(0.5, 0.5)
	decoration.position = map_to_local(cell)
	decoration.z_index = 1
	add_child(decoration)

func clear_decorations() -> void:
	for child in get_children():
		if child.name == "MapDecoration":
			child.queue_free()
					
func reload(saved_map_layer: MapLayer):
	self.noise = saved_map_layer.noise
	self.width = saved_map_layer.width
	self.height = saved_map_layer.height
	self.tile_map_data = saved_map_layer.tile_map_data
	
