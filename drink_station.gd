extends Control

# Each drink is a list of steps, in order
const RECIPES = {
	"Espresso": ["espresso"],
	"Americano": ["espresso", "water"],
	"Latte": ["espresso", "milk"],
}

var current_order := ""
var cup: Array = []
var has_cup := false
var money := 0

@onready var order_label = $OrderLabel
@onready var cup_label = $CupLabel
@onready var money_label = $MoneyLabel
@onready var cup_texture = $Cup/Sprite2D
@onready var cup_area = $Cup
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

func new_order():
	cup_texture.visible = false
	current_order = RECIPES.keys().pick_random()
	order_label.text = "Order: " + current_order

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
	update_labels()
	update_cup_sprite()

func serve():
	if not has_cup:
		return
	if cup == RECIPES[current_order]:
		money += 5
		print("Correct!")
	else:
		# decide if a wrong order should remove money or just receive 0
		# could also be random ( "I want a refund")
		#money -= 2
		print("Wrong drink!")
	has_cup = false
	cup.clear()
	new_order()
	update_labels()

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
	money_label.text = "£" + str(money)
	
func update_cup_sprite():
	if cup == ["espresso"]:
		cup_texture.frame = 1
	elif cup == ["espresso", "water"]:
		cup_texture.frame = 2
	elif cup == ["espresso", "milk"]:
		cup_texture.frame = 3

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
			"EspressoZone":
				add_ingredient("espresso")
			"MilkZone":
				add_ingredient("milk")
			"WaterZone":
				add_ingredient("water")
			"BinZone":
				bin_cup()
	cup_area.position = cup_start_pos  # snap back
