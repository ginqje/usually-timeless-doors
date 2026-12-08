class_name RetroProfile
extends Resource

enum Preset { LOW_240, MEDIUM_360, HIGH_480, NATIVE }
const HEIGHTS := [240, 360, 480]

@export var preset: Preset = Preset.MEDIUM_360:
	set(value):
		if value < Preset.LOW_240 or value > Preset.NATIVE:
			preset = Preset.MEDIUM_360
		else:
			preset = value
@export var quantization := true
@export var dithering := false
@export var distance_fog := true
@export_range(2, 256) var color_levels := 32:
	set(value):
		color_levels = clampi(value, 2, 256)
@export var preserve_palette := false


func internal_size(output: Vector2i) -> Vector2i:
	var safe_size := output.max(Vector2i(2, 2))
	if preset == Preset.NATIVE:
		return safe_size
	var height := mini(HEIGHTS[preset], safe_size.y)
	return Vector2i(maxi(2, roundi(float(safe_size.x) * height / safe_size.y)), height)
