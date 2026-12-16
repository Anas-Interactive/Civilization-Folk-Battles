extends Control

signal closed
signal completed

const PAGES: Array[Dictionary] = [
	{
		"title": "Build your civilization",
		"body": "Grow your cities, explore the land, and outlast your rivals. A player wins when every opposing city has been captured or destroyed."
	},
	{
		"title": "Your turn and your resources",
		"body": "Use your turn to explore, build, recruit, and take actions. Actions spend energy. When you end your turn, your cities produce resources and play passes to the next player."
	},
	{
		"title": "Explore the world",
		"body": "Move units across highlighted tiles to reveal the fog-covered map. Look for useful terrain and nearby resources before choosing where to expand."
	},
	{
		"title": "Found a city",
		"body": "Choose the Build City action, then double-tap revealed, empty land. Ocean tiles and occupied locations cannot hold a city. A strong location pays off for many turns."
	},
	{
		"title": "Plan your economy",
		"body": "Terrain and nearby deposits shape a city's income. Forests help with wood, wheat and animals with food, stone and ore with materials, and villages with gold."
	},
	{
		"title": "Build and recruit",
		"body": "Open a city to construct buildings or recruit units. Buildings cost resources but can improve the city's production. Keep a balanced economy so you can afford future plans."
	},
	{
		"title": "Fight for the map",
		"body": "Use your units to defend your cities, attack enemy forces, and capture rival cities. Scout ahead, protect valuable settlements, and spend energy where it matters most."
	}
]

@onready var progress_label: Label = $Center/Panel/Content/Progress
@onready var title_label: Label = $Center/Panel/Content/TopRow/Title
@onready var heading_label: Label = $Center/Panel/Content/Heading
@onready var body_label: Label = $Center/Panel/Content/Body
@onready var back_button: Button = $Center/Panel/Content/Navigation/Back
@onready var skip_button: Button = $Center/Panel/Content/Navigation/Skip
@onready var next_button: Button = $Center/Panel/Content/Navigation/Next
@onready var panel: PanelContainer = $Center/Panel
@onready var content: VBoxContainer = $Center/Panel/Content
@onready var close_button: Button = $Center/Panel/Content/TopRow/Close
@onready var navigation: HBoxContainer = $Center/Panel/Content/Navigation

var page_index := 0
var opened_for_new_game := false

func _ready() -> void:
	_update_page()
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	_on_viewport_size_changed()

func open(for_new_game: bool = false) -> void:
	page_index = 0
	opened_for_new_game = for_new_game
	skip_button.visible = for_new_game
	visible = true
	_update_page()
	_on_viewport_size_changed()
	next_button.grab_focus()

func _update_page() -> void:
	if not is_node_ready():
		return

	var page: Dictionary = PAGES[page_index]
	progress_label.text = "PAGE %d OF %d" % [page_index + 1, PAGES.size()]
	heading_label.text = page["title"]
	body_label.text = page["body"]
	back_button.disabled = page_index == 0

	if page_index == PAGES.size() - 1:
		next_button.text = "Continue" if opened_for_new_game else "Finish"
	else:
		next_button.text = "Next"

func _on_viewport_size_changed() -> void:
	if not is_node_ready():
		return

	var viewport_size := get_viewport_rect().size
	var is_compact := viewport_size.x < 700.0
	panel.custom_minimum_size = Vector2(
		minf(720.0, maxf(320.0, viewport_size.x - 32.0)),
		minf(500.0, maxf(360.0, viewport_size.y - 32.0))
	)
	body_label.custom_minimum_size.y = maxf(80.0, minf(220.0, viewport_size.y - 340.0))
	content.add_theme_constant_override("separation", 8 if is_compact else 16)
	navigation.add_theme_constant_override("separation", 8 if is_compact else 12)
	close_button.custom_minimum_size = Vector2(76 if is_compact else 112, 44 if is_compact else 52)
	back_button.custom_minimum_size = Vector2(80 if is_compact else 150, 44 if is_compact else 56)
	next_button.custom_minimum_size = Vector2(120 if is_compact else 200, 44 if is_compact else 56)
	skip_button.custom_minimum_size = Vector2(120 if is_compact else 150, 44 if is_compact else 56)
	skip_button.visible = opened_for_new_game and not is_compact
	heading_label.add_theme_font_size_override("font_size", 24 if is_compact else 34)
	title_label.add_theme_font_size_override("font_size", 26 if is_compact else 40)
	body_label.add_theme_font_size_override("font_size", 16 if is_compact else 24)
	progress_label.add_theme_font_size_override("font_size", 16 if is_compact else 22)
	close_button.add_theme_font_size_override("font_size", 18 if is_compact else 24)
	back_button.add_theme_font_size_override("font_size", 18 if is_compact else 24)
	next_button.add_theme_font_size_override("font_size", 18 if is_compact else 24)
	skip_button.add_theme_font_size_override("font_size", 18 if is_compact else 24)

func _on_back_pressed() -> void:
	if page_index > 0:
		page_index -= 1
		_update_page()

func _on_next_pressed() -> void:
	if page_index < PAGES.size() - 1:
		page_index += 1
		_update_page()
		return

	completed.emit()
	_dismiss()

func _on_skip_pressed() -> void:
	completed.emit()
	_dismiss()

func _on_close_pressed() -> void:
	_dismiss()

func _dismiss() -> void:
	visible = false
	closed.emit()