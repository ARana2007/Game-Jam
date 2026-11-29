extends Control

# Each drink is a list of steps, in order
const RECIPES = {
	"espresso": ["espresso"],
	"americano": ["espresso", "water"],
	"latte": ["espresso", "milk"],
	"hot chocolate": ["chocolate", "milk"],
	"mocha": ["espresso", "chocolate", "milk"],
	"tea": ["tea bag", "water"]
}

var current_order := ""
var current_syrup := ""
var cup: Array = []
var has_cup := false

const POUR_SOUNDS = {
	"espresso": preload("res://freesound_community-pour-hot-water-in-cup-104070.mp3"),
	"milk": preload("res://dragon-studio-espresso-machine-steaming-milk-494316.mp3"),
	"water": preload("res://freesound_community-pour-hot-water-in-cup-104070.mp3"),
	#"chocolate": preload(""),
	#"vanilla": preload(""),
	#"caramel":preload(""),
}

const POUR_LENGTHS = {
	"espresso": 1.0,
	"milk": 0.8,
	"water": 1.0,
	#"chocolate": 0.6,
	#"vanilla": 0.4,
	#"caramel": 0.4,
}
const FADE_TIME := 0.15
const POUR_BASE_DB := 0.0

var pour_tween: Tween

@onready var order_label = $OrderLabel
@onready var cup_label = $CupLabel
@onready var money_label = $MoneyLabel
@onready var cup_texture = $Cup/Sprite2D
@onready var cup_area = $Cup
@onready var pour_player = $PourSound
var dragging := false
var drag_offset := Vector2.ZERO
var cup_start_pos := Vector2.ZERO

func _ready():
	# Connect each button to a function
	$CupButton.pressed.connect(take_cup)
	$ServeButton.pressed.connect(serve)
	cup_start_pos = cup_area.position
	new_order()
	update_labels()
	
func _process(_delta):
	$TimeLabel.text = "TIME: " + GameState._get_time_string()

func new_order():
	cup_texture.visible = false
	var order = GameState.entered_order
	if order.is_empty():
		order = {"drink": RECIPES.keys().pick_random(), "syrup": "none"}
	current_order = order["drink"]
	current_syrup = order.get("syrup", "none")
	order_label.text = "Order: " + current_order
	if current_syrup != "none":
		order_label.text += " with " + current_syrup + " syrup"
		

func get_recipe() -> Array:
	var recipe = RECIPES.get(current_order, []).duplicate()
	if current_syrup != "none":
		recipe.append(current_syrup)
	return recipe

func take_cup():
	if has_cup:
		return
	has_cup = true
	cup.clear()
	cup_texture.frame = 0
	cup_texture.visible = true
	update_labels()

func add_ingredient(ingredient: String):
	if not has_cup:
		return  # can't pour without a cup!
	cup.append(ingredient)
	play_pour(ingredient)
	update_labels()
	update_cup_sprite()

func serve():
	if not has_cup:
		return
	GameState.made_correctly = (cup == get_recipe())
	has_cup = false
	cup.clear()
	GameState._finish_order()
	#new_order()
	#update_labels()

func bin_cup():
	has_cup = false
	cup.clear()
	cup_texture.visible = false
	update_labels()

func update_labels():
	if has_cup:
		cup_label.text = "Cup: " + ", ".join(cup)
	else:
		cup_label.text = "No cup"
	money_label.text = "£" + str(GameState.money)
	
func update_cup_sprite():
	if cup == ["espresso"]:
		cup_texture.frame = 1
	elif cup == ["espresso", "water"]:
		# americano
		cup_texture.frame = 2
	elif cup == ["espresso", "milk"]:
		# latte
		cup_texture.frame = 3
	elif cup == ["tea bag", "water"]:
		#tea
		cup_texture.frame = 4
	elif cup == ["chocolate", "milk"]:
		# hot chocolate
		cup_texture.frame = 5
	elif cup == ["espresso", "chocolate", "milk"]:
		# mocha
		cup_texture.frame = 6

func _input(event):
	if not has_cup:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var mouse = get_global_mouse_position()
			# Did we click on the cup?
			if cup_texture.get_rect().has_point(cup_texture.to_local(mouse)):
				dragging = true
				drag_offset = cup_area.global_position - mouse
		elif dragging:
			dragging = false
			drop_cup()
	elif event is InputEventMouseMotion and dragging:
		cup_area.global_position = get_global_mouse_position() + drag_offset

func drop_cup():
	var zones = cup_area.get_overlapping_areas()
	if zones.size() > 0:
		match zones[0].name:
			#NEED DROP ZONES FOR CHOCOLATE AND TEABAG
			"EspressoZone":
				add_ingredient("espresso")
			"MilkZone":
				add_ingredient("milk")
			"WaterZone":
				add_ingredient("water")
			"BinZone":
				bin_cup()
			"VanillaZone":
				add_ingredient("vanilla")
			"CaramelZone":
				add_ingredient("caramel")
			"ChocolateZone":
				add_ingredient("chocolate")
			"TeaBagZone":
				add_ingredient("tea bag")
	cup_area.position = cup_start_pos  # snap back
	
func play_pour(ingredient: String):
	if not POUR_SOUNDS.has(ingredient):
		return
	
	if pour_tween:
		pour_tween.kill()
		
	var length = POUR_LENGTHS.get(ingredient, 1.0)
	
	pour_player.volume_db = POUR_BASE_DB
	pour_player.stream = POUR_SOUNDS[ingredient]
	pour_player.play()
	
	pour_tween = create_tween()
	pour_tween.tween_interval(max(length - FADE_TIME, 0.0))
	pour_tween.tween_property(pour_player, "volume_db", -40.0, FADE_TIME)
	pour_tween.tween_callback(pour_player.stop)
		
		
		
		
		
