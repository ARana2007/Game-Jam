extends Node

signal time_up
signal money_changed(new_amount)

const game_length = 240.0 # seconds per run
const order_reward = 10 # money for a correct order

var money := 0
var target_money := 50
var time_left := game_length
var running := false
var won := false

var customer_order := {} # customer order
var entered_order := {} # what is entered on registered

func start_game():
	money = 0
	time_left = game_length
	running = true
	won = false
	customer_order = {}
	entered_order = {}
	get_tree().change_scene_to_file("res://CustomerScreen.tscn")
	
func _process(delta):
	if not running:
		return
	time_left -=delta
	if time_left <= 0:
		time_left = 0
		_end_game()

func _end_game():
	if not running:
		return
	won = money >= target_money
	print("Game over. Won:", won, "Money ", money)
	# change_scene_to_file("res://EndScreen.tcsn")

func _add_money(amount):
	money += amount
	money_changed.emit(money)
	if money >= target_money:
		_end_game()
			
func _finish_order():
	if entered_order == customer_order:
		_add_money(order_reward)
	if running:
		get_tree().change_scene_to_file("res://CustomerScreen.tscn")	

func _get_time_string() -> String:
	var seconds := int(round(time_left))
	return "%d:%02d" % [seconds / 60, seconds % 60]

func _finish_order_test():
	if entered_order == customer_order:
		_add_money(order_reward)
	else:
		print("Wrong order. Wanted ", customer_order, " got ", entered_order)
