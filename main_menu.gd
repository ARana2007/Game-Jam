extends Control

@onready var main_buttons: VBoxContainer = $MainButtons
@onready var options = $Options

func _ready():
	_show_main_menu()
	options.closed.connect(_show_main_menu)

func _show_main_menu():
	main_buttons.visible = true
	options.visible = false

func _on_start_pressed() -> void:
	GameState.start_game()

func _on_options_pressed() -> void:
	main_buttons.visible = false
	options.visible = true

func _on_exit_pressed() -> void:
	get_tree().quit()
