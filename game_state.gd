extends Node

signal money_changed(new_amount)

const game_length = 240.0 # seconds per run
const order_reward = 10 # money for a correct order
const SLOW_DURATION = 10.0 # real seconds the slow-down lasts
const SLOW_COOLDOWN = 60.0 # real seconds before it can be used again

var slow_time_left := 0.0
var slow_cooldown_left := 0.0

var money := 0
var target_money := 50
var time_left := game_length
var running := false
var won := false
var made_correctly := true

var customer_order := {} # customer order
var entered_order := {} # what is entered on registered

var last_customer_sprite := -1

func start_game():
	money = 0
	time_left = game_length
	running = true
	won = false
	made_correctly = true
	customer_order = {}
	entered_order = {}
	slow_time_left = 0.0
	slow_cooldown_left = 0.0
	last_customer_sprite = -1
	get_tree().change_scene_to_file("res://CustomerScreen.tscn")
	
func _process(delta):
	if not running:
		return
	if slow_time_left > 0:
		slow_time_left -= delta#
	if slow_cooldown_left > 0:
		slow_cooldown_left -= delta
		
	var speed := 0.5 if slow_time_left > 0 else 1.0
	time_left -=delta * speed
	if time_left <= 0:
		time_left = 0
		_end_game()

func _end_game():
	if not running:
		return
	running = false
	won = money >= target_money
	print("Game over. Won:", won, "Money ", money)
	get_tree().change_scene_to_file("res://EndGame.tscn")

func _add_money(amount):
	money += amount
	money_changed.emit(money)
	if money >= target_money:
		_end_game()
			
func _finish_order():
	if made_correctly and entered_order == customer_order:
		_add_money(order_reward)
	made_correctly = true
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

func can_slow_time() -> bool:
	return running and slow_cooldown_left <= 0

func use_slow_time():
	if not can_slow_time():
		return
	slow_time_left = SLOW_DURATION
	slow_cooldown_left = SLOW_COOLDOWN
