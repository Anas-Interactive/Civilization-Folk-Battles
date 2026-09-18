extends Node

@onready var unitlayer: UnitLayer = get_node("/root/Main/Map/UnitLayer")

var units: Array[BaseUnit] = [
	preload("res://scenes/Units/Archer.tscn").instantiate(),
	preload("res://scenes/Units/ArchMage.tscn").instantiate(),
	preload("res://scenes/Units/Cavalry.tscn").instantiate(),
	preload("res://scenes/Units/Crossbowman.tscn").instantiate(),
	preload("res://scenes/Units/Halberdman.tscn").instantiate(),
	preload("res://scenes/Units/Mage.tscn").instantiate(),
	preload("res://scenes/Units/Scout.tscn").instantiate(),
	preload("res://scenes/Units/Shieldman.tscn").instantiate(),
	preload("res://scenes/Units/Spearman.tscn").instantiate(),
	preload("res://scenes/Units/Warrior.tscn").instantiate()
]

var unit:BaseUnit
var city: City


func get_unit_cost(unt: BaseUnit) -> Dictionary:
	return {"gold": unt.cost_gold, "food": unt.cost_food}
	
func can_player_afford_unit(cost:Dictionary) -> bool:
	if city == null:
		return false
	if city.city_owner == null:
		return false
	var player = city.city_owner
	if(player.gold >= cost["gold"] and player.food >= cost["food"]):
		return true
	else:
		return false

func can_player_recruit_unit(unt:BaseUnit) -> bool:
	if(can_player_afford_unit(get_unit_cost(unt))):
		return true
	return false

func recruit_unit(unt:BaseUnit) -> bool:
	var origin := unitlayer.local_to_map(unitlayer.to_local(city.position))
	var spawn_offsets: Array[Vector2i] = [
		Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 0),
		Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)
	]
	var target_position: Vector2i
	var found_spawn_position := false
	for offset: Vector2i in spawn_offsets:
		var candidate: Vector2i = origin + offset
		if unitlayer.is_cell_free(candidate) and unitlayer.is_cell_not_city(candidate):
			target_position = candidate
			found_spawn_position = true
			break
	if not found_spawn_position:
		return false

	unitlayer.pos_clicked = target_position
	match unt.unit_name:
		"Archer": unitlayer.spawn_archer()
		"Arch Mage": unitlayer.spawn_archmage()
		"Cavalry": unitlayer.spawn_cavalry()
		"Crossbowman": unitlayer.spawn_crossbowman()
		"Halberdman": unitlayer.spawn_halberdman()
		"Mage": unitlayer.spawn_mage()
		"Scout": unitlayer.spawn_scout()
		"Shieldman": unitlayer.spawn_shieldman()
		"Spearman": unitlayer.spawn_spearman()
		"Warrior": unitlayer.spawn_warrior()
	expenses(unt)
	unitlayer.pos_clicked = origin
	return true

func expenses(unt:BaseUnit):
	var cost:Dictionary = get_unit_cost(unt)
	city.city_owner.gold -= cost["gold"]
	city.city_owner.food -= cost["food"]
