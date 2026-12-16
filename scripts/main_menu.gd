extends Control
class_name MainMenu

@onready var prompt: Control = $PromptWindow
@onready var v_box_container: VBoxContainer = $VBoxContainer
@onready var new_game_settings: VBoxContainer = $NewGameSettings
@onready var logo: TextureRect = $Logo
@onready var tagline: Label = $Tagline
@onready var world_intro: VBoxContainer = $WorldIntro
@onready var players_setup: VBoxContainer = $PlayersSetup
@onready var form_panel: Panel = $FormPanel
@onready var main_menu_panel: PanelContainer = $MenuPanel
@onready var tutorial: Control = $Tutorial
@onready var player_grid: GridContainer = $PlayersSetup/VBoxContainer

@onready var player: SpinBox = $NewGameSettings/Player
@onready var map_size: OptionButton = $NewGameSettings/HBoxContainer2/MapSize
@onready var map_seed: LineEdit = $NewGameSettings/MapSeed

@onready var player_3: VBoxContainer = $PlayersSetup/VBoxContainer/Hbox3
@onready var player_4: VBoxContainer = $PlayersSetup/VBoxContainer/Hbox4

@onready var player_1_name: LineEdit = $PlayersSetup/VBoxContainer/Hbox1/Player1/Player1Name
@onready var player_2_name: LineEdit = $PlayersSetup/VBoxContainer/Hbox2/Player2/Player2Name
@onready var player_3_name: LineEdit = $PlayersSetup/VBoxContainer/Hbox3/Player3/Player3Name
@onready var player_4_name: LineEdit = $PlayersSetup/VBoxContainer/Hbox4/Player4/Player4Name

@onready var player_1_color_picker: ColorRect = $PlayersSetup/VBoxContainer/Hbox1/Player1/Player1ColorPicker
@onready var player_2_color_picker: ColorRect = $PlayersSetup/VBoxContainer/Hbox2/Player2/Player2ColorPicker
@onready var player_3_color_picker: ColorRect = $PlayersSetup/VBoxContainer/Hbox3/Player3/Player3ColorPicker
@onready var player_4_color_picker: ColorRect = $PlayersSetup/VBoxContainer/Hbox4/Player4/Player4ColorPicker


@onready var start: SoundButton = $PlayersSetup/Buttons/Start
@onready var music_player: AudioStreamPlayer = $AudioStreamPlayer

const MAIN_MENU_MUSIC_PATH := "res://audio/main_menu/3. Frostfire.ogg"

var MAIN = load("res://scenes/main.tscn")
var save_path = FilePaths.save_path

enum Prompt_Type {NEW_GAME, LOAD_GAME}
var prompt_type = null
var load_scene = "res://scenes/ui/loading_screen.tscn"
var player_names = []
var colors = []
var guide_for_new_game := false



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ResourceLoader.load_threaded_request(load_scene)
	var main_menu_music := ResourceLoader.load(MAIN_MENU_MUSIC_PATH) as AudioStream
	if main_menu_music == null:
		push_error("Could not load main menu music: " + MAIN_MENU_MUSIC_PATH)
		return

	music_player.stream = main_menu_music
	music_player.volume_db = -15.0
	music_player.play()
	main_menu_panel.visible = true
	v_box_container.visible = true
	logo.visible = true
	tagline.visible = true
	world_intro.visible = main_menu_panel.visible
	prompt.visible = false
	form_panel.visible = false
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	_on_viewport_size_changed()
	$VBoxContainer/NewGame.grab_focus()



func _on_new_game_pressed() -> void:
	main_menu_panel.visible = false
	v_box_container.visible = false
	logo.visible = false
	tagline.visible = false
	world_intro.visible = false
	form_panel.visible = true
	new_game_settings.visible = true

func _on_back_pressed() -> void:
	if (players_setup.visible):
		players_setup.visible = false
		new_game_settings.visible = true
		player_3.visible = false
		player_4.visible = false
		player_1_name.text=""
		player_2_name.text=""
		player_3_name.text=""
		player_4_name.text=""
		player_1_color_picker.color = Color.WHITE
		player_2_color_picker.color = Color.WHITE
		player_3_color_picker.color = Color.WHITE
		player_4_color_picker.color = Color.WHITE
	elif(new_game_settings.visible):
		new_game_settings.visible = false
		form_panel.visible = false
		main_menu_panel.visible = true
		v_box_container.visible = true
		logo.visible = true
		tagline.visible = true
		world_intro.visible = main_menu_panel.visible
		player.value = 2
		map_size.selected = 0
		map_seed.text = ""
		
func check_validation_of_players():	
	var unique_player_names = []
	var unique_colors = []

	if player.value <= 2:
		player_names = [str(player_1_name.text), str(player_2_name.text)]
		colors = [player_1_color_picker.color, player_2_color_picker.color]
	elif player.value == 3:
		player_names = [str(player_1_name.text), str(player_2_name.text), str(player_3_name.text)]
		colors = [player_1_color_picker.color, player_2_color_picker.color, player_3_color_picker.color]
	elif player.value >= 4:
		player_names = [str(player_1_name.text), str(player_2_name.text), str(player_3_name.text), str(player_4_name.text)]
		colors = [player_1_color_picker.color, player_2_color_picker.color, player_3_color_picker.color, player_4_color_picker.color]
	
	for player_name in player_names:
		if (player_name.length() < 4):
			start.disabled = true
			break				
		if not unique_player_names.has(player_name):
			unique_player_names.append(player_name)
			
	for player_color in colors:
		if not unique_colors.has(player_color):
			unique_colors.append(player_color)
			
	if unique_colors.size() != colors.size() or unique_player_names.size() != player_names.size():
		start.disabled = true
	else:
		start.disabled = false

func _on_start_pressed() -> void:
	v_box_container.visible = false
	logo.visible = false
	tagline.visible = false
	world_intro.visible = false
	new_game_settings.visible = false
	players_setup.visible = false
	guide_for_new_game = true
	tutorial.open(true)

func _on_next_pressed() -> void:
	check_validation_of_players()
	new_game_settings.visible = false
	logo.visible = false
	form_panel.visible = true
	if (player.value < 2):
		player.value = 2
	if (player.value > 4):
		player.value = 4
	player_grid.columns = 1 if get_viewport_rect().size.x < 800 else 2
		
	if player.value == 3:
		player_3.visible = true
	if player.value == 4:
		player_3.visible = true
		player_4.visible = true
		
	players_setup.visible = true
	
func _on_load_game_pressed() -> void:
	if FileAccess.file_exists(save_path):
		prompt.setPrompt("Do you want to load previous save?")
	else:
		prompt.setPrompt("Game save not found.", true)
	prompt_type = Prompt_Type.LOAD_GAME
	v_box_container.visible = false
	logo.visible = false
	tagline.visible = false
	world_intro.visible = false
	form_panel.visible = false
	main_menu_panel.visible = false
	prompt.visible = true
		
func _on_text_changed(_new_text: String) -> void:
	check_validation_of_players()
	
func _on_color_picker_color_changed() -> void:
	check_validation_of_players()

func _on_map_size_item_selected(index: int) -> void:
	if index == 0:
		player.value = 2
	elif index == 1:
		player.value = 3
	elif index == 2:
		player.value = 4
	check_validation_of_players()

func _on_exit_pressed() -> void:
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	get_tree().quit(0)

func _on_prompt_window_no() -> void:
	form_panel.visible = false
	main_menu_panel.visible = true
	new_game_settings.visible = false
	players_setup.visible = false
	v_box_container.visible = true
	logo.visible = true
	tagline.visible = true
	world_intro.visible = true
	prompt.visible = false
	player_3.visible = false
	player_4.visible = false
	player_1_name.text=""
	player_2_name.text=""
	player_3_name.text=""
	player_4_name.text=""
	player_1_color_picker.color = Color.WHITE
	player_2_color_picker.color = Color.WHITE
	player_3_color_picker.color = Color.WHITE
	player_4_color_picker.color = Color.WHITE
	player.value = 2
	map_size.selected = 0
	map_seed.text = ""

func _on_prompt_window_yes() -> void:
	prompt.visible = false
	match prompt_type:
		Prompt_Type.LOAD_GAME:
			var main_scene = MAIN.instantiate()
			main_scene.isLoading = true
			get_tree().root.add_child(main_scene)
			get_tree().root.remove_child(self)
		Prompt_Type.NEW_GAME:
			var main_scene = MAIN.instantiate()
			main_scene.isLoading = false
			
			if map_size.get_selected_id() == 0:
				main_scene.mapHeight = 48
				main_scene.mapWidth = 48
			elif map_size.get_selected_id() == 1:
				main_scene.mapHeight = 64
				main_scene.mapWidth = 64
			elif map_size.get_selected_id() == 2:
				main_scene.mapHeight = 84
				main_scene.mapWidth = 84
				
			var new_seed = map_seed.text
			if (new_seed == ""):
				new_seed = str(RandomNumberGenerator.new().randi())
			
			main_scene.selectedSeed = new_seed
			main_scene.numberOfPlayers = int(player.value)
			main_scene.playerNames = player_names
			main_scene.playerColors = colors
			get_tree().root.add_child(main_scene)
			get_tree().root.remove_child(self)


func _on_credits_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/credits_screen.tscn")

func _on_how_to_play_pressed() -> void:
	tutorial.open()

func _on_guide_completed() -> void:
	if not guide_for_new_game:
		return

	guide_for_new_game = false
	prompt.setPrompt("Are you ready to start your new game?")
	prompt_type = Prompt_Type.NEW_GAME
	prompt.visible = true

func _on_guide_closed() -> void:
	if not guide_for_new_game:
		return

	guide_for_new_game = false
	players_setup.visible = true

func _on_viewport_size_changed() -> void:
	var is_compact := get_viewport_rect().size.x < 800

	if is_compact:
		$MenuPanel.anchor_left = 0.03
		$MenuPanel.anchor_right = 0.97
		$MenuPanel.anchor_top = 0.04
		$MenuPanel.anchor_bottom = 0.96
		$Logo.anchor_left = 0.2
		$Logo.anchor_right = 0.8
		$Logo.anchor_top = 0.02
		$Logo.anchor_bottom = 0.23
		$Tagline.anchor_left = 0.06
		$Tagline.anchor_right = 0.94
		$Tagline.anchor_top = 0.22
		$Tagline.anchor_bottom = 0.29
		world_intro.visible = false
		v_box_container.anchor_left = 0.08
		v_box_container.anchor_right = 0.92
		v_box_container.anchor_top = 0.30
		v_box_container.anchor_bottom = 0.92
		form_panel.anchor_left = 0.03
		form_panel.anchor_right = 0.97
		new_game_settings.anchor_left = 0.06
		new_game_settings.anchor_right = 0.94
		players_setup.anchor_left = 0.06
		players_setup.anchor_right = 0.94
	else:
		$MenuPanel.anchor_left = 0.035
		$MenuPanel.anchor_right = 0.36
		$MenuPanel.anchor_top = 0.055
		$MenuPanel.anchor_bottom = 0.945
		$Logo.anchor_left = 0.065
		$Logo.anchor_right = 0.33
		$Logo.anchor_top = 0.035
		$Logo.anchor_bottom = 0.29
		$Tagline.anchor_left = 0.045
		$Tagline.anchor_right = 0.35
		$Tagline.anchor_top = 0.265
		$Tagline.anchor_bottom = 0.33
		world_intro.visible = main_menu_panel.visible
		v_box_container.anchor_left = 0.055
		v_box_container.anchor_right = 0.34
		v_box_container.anchor_top = 0.34
		v_box_container.anchor_bottom = 0.92
		form_panel.anchor_left = 0.16
		form_panel.anchor_right = 0.84
		new_game_settings.anchor_left = 0.20
		new_game_settings.anchor_right = 0.80
		players_setup.anchor_left = 0.20
		players_setup.anchor_right = 0.80

	player_grid.columns = 1 if is_compact else 2
