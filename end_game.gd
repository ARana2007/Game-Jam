extends Control

@onready var result_label = %ResultLabel
@onready var money_label = %MoneyLabel
@onready var win_sound = %WinSound
@onready var lose_sound = %LoseSound

func _ready():
	
	if GameState.won:
		result_label.text = "Shift Complete!"
		result_label.modulate = Color(0.5, 1, 0.5)
		win_sound.play()
	else:
		result_label.text = "Time's Up: Shift Failed"
		result_label.modulate = Color(1, 0.5, 0.5)
		lose_sound.play()
	
	money_label.text = "Earned £%d / £%d" % [GameState.money, GameState.target_money]
	
	%PlayAgainButton.pressed.connect(_on_play_again)
	%MenuButton.pressed.connect(_on_menu)
	
func _on_play_again():
	GameState.start_game()

func _on_menu():
	get_tree().change_scene_to_file("res://main_menu.tscn")
	
