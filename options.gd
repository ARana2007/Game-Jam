extends Panel

signal closed

func _ready():
	$BackButton.pressed.connect(func(): closed.emit())
