extends CheckButton

func _on_toggled(toggled_on: bool) -> void:
	if toggled_on == true:
		get_window().mode = Window.MODE_FULLSCREEN
	else:
		get_window().mode = Window.MODE_WINDOWED
