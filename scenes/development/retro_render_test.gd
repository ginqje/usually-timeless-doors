extends Node

@onready var display: RetroDisplay = $Display
@onready var environment: Environment = $Display/Surface/World/Environment.environment
@onready var instructions: Label = $Indicator/Instructions


func _ready() -> void:
	display.display_updated.connect(_show_status)
	display.environment = environment
	display.refresh()


func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_1, KEY_2, KEY_3, KEY_4:
			display.profile.preset = (event.keycode - KEY_1) as RetroProfile.Preset
		KEY_Q:
			display.profile.quantization = not display.profile.quantization
		KEY_T:
			display.profile.dithering = not display.profile.dithering
		KEY_G:
			display.profile.distance_fog = not display.profile.distance_fog
		_:
			return
	display.refresh()
	get_viewport().set_input_as_handled()


func _show_status() -> void:
	var presets := ["240p", "360p", "480p", "Native"]
	var states := ["off", "on"]
	instructions.text = "Rendering lab   ·   1–4: %s   ·   %d × %d\nQ: color steps %s    T: dither %s    G: fog %s" % [
		presets[display.profile.preset], display.world.size.x, display.world.size.y,
		states[int(display.profile.quantization)], states[int(display.profile.dithering)],
		states[int(environment.fog_enabled)]
	]
