extends Control

const PAGES: Array[Dictionary] = [
	{
		"title": "Welcome to Civ2025",
		"text": "Build a civilization, explore the map, gather resources, and outlast your rivals.\n\nThis short guide explains the controls and the most important choices on every turn."
	},
	{
		"title": "Read the map",
		"text": "Tap a tile to inspect its terrain and resource.\n\nGreen land is safe for cities. Ocean tiles cannot hold cities. Resource tiles such as forests, stone, ore, wheat, and fish improve what nearby cities produce.\n\nThe dark fog hides unexplored territory. Your cities and units reveal the area around them."
	},
	{
		"title": "Cities and production",
		"text": "Your city produces resources every turn. Tap your city to open its city menu and check its health, radius, production, and buildings.\n\nBuild cities on empty land with no resource and keep them away from other cities. Use buildings to specialize and improve production."
	},
	{
		"title": "Units and actions",
		"text": "Select a unit to see its movement and information. Units can explore, fight, and reveal fog.\n\nOpen the Actions button in the bottom-left to buy actions such as building a city, training units, healing, feeding, trading, or repairing. Actions use energy, so spend it carefully."
	},
	{
		"title": "Take your turn",
		"text": "Plan your moves before pressing the End Turn button.\n\nAt the end of your turn, cities provide resources and the next player acts. Watch the turn label, your energy, and the resource counters at the top of the screen.\n\nExplore, expand, and protect your cities. Good luck!"
	}
]

var page_index := 0

@onready var title_label: Label = $Center/Panel/Margin/Content/Title
@onready var body_label: RichTextLabel = $Center/Panel/Margin/Content/Body
@onready var page_label: Label = $Center/Panel/Margin/Content/Page
@onready var previous_button: Button = $Center/Panel/Margin/Content/Buttons/Previous
@onready var next_button: Button = $Center/Panel/Margin/Content/Buttons/Next

signal closed

func _ready() -> void:
	_show_page()

func open() -> void:
	page_index = 0
	_show_page()
	visible = true

func _show_page() -> void:
	var page := PAGES[page_index]
	title_label.text = page["title"]
	body_label.text = page["text"]
	page_label.text = str(page_index + 1, " / ", PAGES.size())
	previous_button.disabled = page_index == 0
	next_button.text = "Finish" if page_index == PAGES.size() - 1 else "Next"

func _on_previous_pressed() -> void:
	page_index -= 1
	_show_page()

func _on_next_pressed() -> void:
	if page_index == PAGES.size() - 1:
		_on_close_pressed()
		return
	page_index += 1
	_show_page()

func _on_close_pressed() -> void:
	visible = false
	closed.emit()
