extends TextureButton

@onready var cooldown_label = $CooldownLabel
@onready var slow_down = $SlowDown

func _ready():
	pressed.connect(_on_pressed)

func _process(_delta):
	disabled = not GameState.can_slow_time()
	if GameState.slow_time_left > 0:
		modulate = Color(0.6, 0.85, 1.0)   # blue tint while active
	elif disabled:
		modulate = Color(0.4, 0.4, 0.4)   # greyed out on cooldown
	else:
		modulate = Color.WHITE
	cooldown_label.visible = disabled
	cooldown_label.text = str(ceili(GameState.slow_cooldown_left))
	
func _on_pressed():
	if not GameState.can_slow_time():
		return
	GameState.use_slow_time()
	slow_down.play()
