extends Node

const PLAYER := preload("res://scenes/shared/player/player.gd")
const PRESETS := [
	RetroProfile.Preset.LOW_240,
	RetroProfile.Preset.MEDIUM_360,
	RetroProfile.Preset.HIGH_480,
	RetroProfile.Preset.NATIVE,
]

@onready var display: RetroDisplay = $Display
@onready var room: Node3D = $Display/Surface/World/OpeningRoom
@onready var player: PLAYER = $Display/Surface/World/Player


func _ready() -> void:
	var recovery := room.get_node("Recovery") as EnvironmentRecovery
	var entry := room.get_node("Recovery/Entry") as Marker3D
	recovery.player = player
	recovery.hold_changed.connect($RecoveryOverlay.set_hold)
	recovery.fade_changed.connect($RecoveryOverlay.set_fade)
	player.global_transform = entry.global_transform
	player.reset_physics_interpolation()
	display.environment = (room.get_node("RoomLight") as WorldEnvironment).environment
	display.refresh()


func _unhandled_key_input(event: InputEvent) -> void:
	# Preset shortcuts belong to this direct review scene.
	var key := event as InputEventKey
	if not key.pressed or key.echo or key.keycode < KEY_1 or key.keycode > KEY_4:
		return
	display.profile.preset = PRESETS[key.keycode - KEY_1]
	display.refresh()
	get_viewport().set_input_as_handled()
