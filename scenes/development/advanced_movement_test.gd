extends Node

@onready var display: RetroDisplay = $Display
@onready var recovery: EnvironmentRecovery = $Display/Surface/World/Recovery
@onready var instructions: Label = $Indicator/Instructions

var _last_recovery := "Ready"


func _ready() -> void:
	display.environment = $Display/Surface/World/Lighting.environment
	display.refresh()


func _process(_delta: float) -> void:
	var player := recovery.player
	var velocity_xz := Vector2(player.get_real_velocity().x, player.get_real_velocity().z)
	var speed := velocity_xz.length()
	var movement := "Airborne"
	if player.is_on_floor():
		if speed > player.walking_speed + 0.2:
			movement = "Grounded · Sprinting"
		else:
			movement = "Grounded · Walking" if speed > 0.05 else "Grounded · Idle"
	if recovery.is_recovering():
		movement = "Recovering"
	instructions.text = ("Movement lab (development only)\n"
		+ "WASD move · Left Shift sprint · Space jump · E interact · Hold R recover\n"
		+ "%s · %.1f m/s · %s\n"
		+ "%d × %d world · Color steps %s · Dither %s · Fog %s") % [
		movement, speed, _last_recovery, display.world.size.x, display.world.size.y,
		"on" if display.profile.quantization else "off",
		"on" if display.profile.dithering else "off",
		"on" if display.environment.fog_enabled else "off",
	]


func _on_recovered(reason: String) -> void:
	_last_recovery = reason
