extends HSlider


#@export var audio_bus_name: String
#var audio_bus_id
@export var bus_name := "Master"

func _ready():
	# audio_bus_id = AudioServer.get_bus_index(audio_bus_name)
	min_value = 0.0
	max_value = 1.0
	step = 0.01
	
	var bus = AudioServer.get_bus_index(bus_name)
	value = db_to_linear(AudioServer.get_bus_volume_db(bus))
	if not value_changed.is_connected(_on_value_changed):
		value_changed.connect(_on_value_changed)
	

func _on_value_changed(_new_value: float) -> void:
	var bus = AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(bus, linear_to_db(_new_value))
	AudioServer.set_bus_mute(bus, _new_value < 0.01)
	#var db = linear_to_db(_new_value) #converts linear volume to decibels
	#AudioServer.set_bus_volume_db(audio_bus_id, db)
