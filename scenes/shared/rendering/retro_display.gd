class_name RetroDisplay
extends Control

signal display_updated

const EXACT_PALETTE := preload("res://scenes/shared/rendering/exact_palette.gdshader")

@export var profile: RetroProfile = RetroProfile.new():
	set(value):
		profile = value if value != null else RetroProfile.new()
var environment: Environment

var _palette_material := ShaderMaterial.new()

@onready var surface: SubViewportContainer = $Surface
@onready var world: SubViewport = $Surface/World
@onready var _color_material: ShaderMaterial = surface.material


func _ready() -> void:
	_palette_material.shader = EXACT_PALETTE
	get_window().size_changed.connect(refresh)
	resized.connect(refresh)
	refresh()


func refresh() -> void:
	if not is_node_ready():
		return
	var output := Vector2i((size * get_global_transform_with_canvas().get_scale()
		* get_viewport().get_stretch_transform().get_scale()).round())
	world.size = profile.internal_size(output)
	surface.size = Vector2(world.size)
	surface.scale = size / Vector2(world.size)
	if environment != null:
		environment.fog_enabled = profile.distance_fog and not profile.preserve_palette
	if profile.preserve_palette:
		surface.material = _palette_material
	elif not (profile.quantization or profile.dithering):
		surface.material = null
	else:
		_color_material.set_shader_parameter("quantize", profile.quantization)
		_color_material.set_shader_parameter("dither", profile.dithering)
		_color_material.set_shader_parameter("levels", float(profile.color_levels))
		surface.material = _color_material
	display_updated.emit()
