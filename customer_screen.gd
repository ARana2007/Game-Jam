extends Control

const Drinks = ["latte", "americano", "espresso", "hot chocolate", "mocha", "tea"]
const Syrups = ["vanilla", "caramel"]
const No_Syrup_Drinks = ["tea", "hot chocolate"]

const test_mode := false

var entered = {}

# References to UI elements in the scene for updating orders, money, and timer displays
@onready var drink_buttons = %DrinkButtons
@onready var syrup_buttons = %SyrupButtons
@onready var order_display = %OrderDisplay
@onready var order_text = %OrderText
@onready var money_label = %MoneyLabel
@onready var time_label = %TimeLabel
@onready var options_menu = %OptionsMenu
@onready var click_sound = %ClickSound
@onready var customer_sprite = %Customer

const Customer_Sheet = preload("res://character_9-16.png")
const Sheet_Columns := 12
const Sheet_Rows := 7
const Customer_Frames = [1, 4, 7, 10]

func _ready():
	if not GameState.running:
		GameState.start_game()
	for button in drink_buttons.get_children():
		var value = button.text.to_lower()
		button.pressed.connect(_on_drink_pressed.bind(value))
	
	for button in syrup_buttons.get_children():
		var value = button.text.to_lower().replace(" syrup", "").strip_edges()
		button.pressed.connect(_on_syrup_pressed.bind(value))
		
	%ClearButton.pressed.connect(_on_clear_pressed)
	%ConfirmButton.pressed.connect(_on_confirm_pressed)
	
	options_menu.visible = false
	options_menu.closed.connect(_on_options_closed)
	%OptionsButton.pressed.connect(_on_options_pressed)
	
	var all_buttons = []
	all_buttons.append_array(drink_buttons.get_children())
	all_buttons.append_array(syrup_buttons.get_children())
	all_buttons.append(%ClearButton)
	all_buttons.append(%ConfirmButton)
	
	for button in all_buttons:
		button.pressed.connect(_play_click)
	
	new_customer()
	
func _process(_delta):
	money_label.text = "MONEY: £%d / %d" % [GameState.money, GameState.target_money]
	time_label.text = "TIME: " + GameState._get_time_string()
	time_label.modulate = Color.RED if GameState.time_left <= 10 else Color.WHITE
		
		
func new_customer():
	pick_customer_sprite()
	var drink = Drinks.pick_random()
	var syrup = "none"
	
	# Gives eligible drinks a 50% chance of being assigned a random syrup
	if drink not in No_Syrup_Drinks and randf() < 0.5:
		syrup = Syrups.pick_random()
	
	GameState.customer_order = {"drink": drink, "syrup": syrup}
	
	if syrup == "none":
		order_text.text = "Hi, can I get a  %s  please?" %drink
	else:
		order_text.text = "Hi, can I get a  %s  with  %s  syrup please?" % [drink, syrup]
	
	entered = {"syrup": "none"}
	_update_display()			
			
func _on_drink_pressed(drink):
	entered["drink"] = drink
	_update_display()
		
func _on_syrup_pressed(syrup):
	if entered.get("syrup", "none") == syrup:
		entered["syrup"] = "none"
	else:
		entered["syrup"] = syrup
	_update_display()
		
func _on_clear_pressed():
	entered = {"syrup": "none"}
	_update_display()
		
func _on_confirm_pressed():
	if not entered.has("drink"):
		order_display.text = "Pick a drink!"
		return 
			
	GameState.entered_order = entered.duplicate()
			
	if test_mode:
		GameState._finish_order_test()
	else:
		get_tree().change_scene_to_file("res://drink_station.tscn")
		
func _update_display():
	var drink = entered.get("drink", "-")
	var syrup = entered.get("syrup", "none")
	order_display.text = "Order: %s | Syrup: %s" % [drink, syrup]
	_highlight_selected()
					
func _highlight_selected():
	for button in drink_buttons.get_children():
		var selected = button.text.to_lower() == entered.get("drink", "")
		button.modulate = Color(1, 0.85, 0.4) if selected else Color.WHITE
						
	for button in syrup_buttons.get_children():
		var value = button.text.to_lower().replace (" syrup", "").strip_edges()
		var selected = value == entered.get("syrup", "none")
		button.modulate = Color(1, 0.85, 0.4) if selected else Color.WHITE
		
func _on_options_pressed():
	options_menu.visible = true
	get_tree().paused = true #pauses game

func _on_options_closed():
	options_menu.visible = false
	get_tree().paused = false

func _play_click():
	click_sound.pitch_scale = randf_range(0.95, 1.05) # variation in pitch so it doesn't sound repetitive
	click_sound.play()

func pick_customer_sprite():
	var index = (GameState.last_customer_sprite + 1) % Customer_Frames.size()
	GameState.last_customer_sprite = index
	
	var frame = Customer_Frames[index]
	var cell_w = floori(Customer_Sheet.get_width() / float(Sheet_Columns))
	var cell_h = floori(Customer_Sheet.get_height() / float(Sheet_Rows))
	var col = frame % Sheet_Columns
	var row = floori(frame / float(Sheet_Columns))
	
	#Creates Atlas Texture which lets us display only a specific section of sprite sheet
	var atlas = AtlasTexture.new()
	atlas.atlas = Customer_Sheet
	atlas.region = Rect2(col * cell_w, row * cell_h, cell_w, cell_h)
	customer_sprite.texture = atlas
	
	
	
	
