extends Node

const NAMES := [
	"Comparison atrium", "A   Familiar Unfamiliarity", "B   Impossible Monument",
	"C   Quiet Dream", "D   Broken Logic",
]
const PRESETS := ["240p", "360p", "480p", "Native"]
const LIGHTS := [
	preload("res://scenes/development/art_prototype/atrium_light.tres"),
	preload("res://scenes/development/art_prototype/familiar_light.tres"),
	preload("res://scenes/development/art_prototype/monument_light.tres"),
	preload("res://scenes/development/art_prototype/quiet_light.tres"),
	preload("res://scenes/development/art_prototype/broken_light.tres"),
]
const SUN_COLORS := [Color("#edded0"), Color("#f6e0a7"), Color("#bbc8f4"), Color("#ffe7d4"), Color("#e4af9a")]
const SUN_ENERGIES := [0.6, 0.19, 0.83, 0.47, 0.44]
const SUN_ANGLES := [
	Vector3(-41, -31, 0), Vector3(-56, -21, 0), Vector3(-27, -43, 0),
	Vector3(-29, 148, 0), Vector3(-48, 37, 0),
]
const OPAL := preload("res://assets/art_prototype/materials/opal.tres")
const IRIS := preload("res://assets/art_prototype/materials/iris.tres")
const THRESHOLD := 12.3

var _zone := -1
var _lamp_cool := false
var _recapture_after_typography := false

@onready var display: RetroDisplay = $Display
@onready var recovery: EnvironmentRecovery = $Display/Surface/World/Recovery
@onready var _sky: WorldEnvironment = $Display/Surface/World/Sky
@onready var _sun: DirectionalLight3D = $Display/Surface/World/Sun
@onready var _lamp: CSGCylinder3D = $Display/Surface/World/StudyLamp
@onready var _lamp_light: OmniLight3D = $Display/Surface/World/StudyLamp/Pool
@onready var _status: Label = $Indicator/Status
@onready var _type_compare: Control = $TypeCanvas/Typography


func _ready() -> void:
	var camera := recovery.player.get_node("CameraRig/Camera3D") as Camera3D
	camera.far = 110.0
	display.display_updated.connect(_show_status)
	_set_zone(0)


func _physics_process(_delta: float) -> void:
	var position := recovery.player.global_position
	var zone := 0
	if absf(position.x) > absf(position.z):
		if absf(position.x) > THRESHOLD:
			zone = 2 if position.x > 0.0 else 4
	elif absf(position.z) > THRESHOLD:
		zone = 3 if position.z > 0.0 else 1
	if zone != _zone:
		_set_zone(zone)


func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_TAB, KEY_ESCAPE:
			if event.keycode == KEY_ESCAPE and not _type_compare.visible:
				return
			if not recovery.is_recovering():
				_show_typography(not _type_compare.visible)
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


func _set_zone(zone: int) -> void:
	_zone = zone
	_sky.environment = LIGHTS[zone].duplicate()
	display.environment = _sky.environment
	_sun.light_color = SUN_COLORS[zone]
	_sun.light_energy = SUN_ENERGIES[zone]
	_sun.rotation_degrees = SUN_ANGLES[zone]
	display.refresh()


func _show_status() -> void:
	var states := ["off", "on"]
	_status.text = "%s\n%s   ·   Q color %s   T dither %s   G fog %s" % [
		NAMES[_zone], PRESETS[display.profile.preset], states[int(display.profile.quantization)],
		states[int(display.profile.dithering)], states[int(display.environment.fog_enabled)],
	]


func _show_typography(show: bool) -> void:
	_type_compare.visible = show
	recovery.set_physics_process(not show)
	var player := recovery.player
	if show:
		_recapture_after_typography = player.is_gameplay_input_available()
		player._release_mouse()
		recovery._cancel_manual_hold()
	elif _recapture_after_typography:
		player._capture_mouse()
	player.set_physics_process(not show)
	player.set_process_input(not show)
	player.set_process_unhandled_input(not show)
	var ray := player.get_node("CameraRig/Camera3D/InteractionRay") as InteractionRay
	ray.set_gameplay_input_available(not show and player.is_gameplay_input_available())


func _on_lamp_interacted() -> void:
	_lamp_cool = not _lamp_cool
	_lamp.material = IRIS if _lamp_cool else OPAL
	_lamp_light.light_color = Color("#81e0cc") if _lamp_cool else Color("#ffd5a1")
