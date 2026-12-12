extends Control

const PIXEL_OPERATOR := preload("res://assets/art_prototype/fonts/pixel_operator.ttf")
const VT323 := preload("res://assets/art_prototype/fonts/vt323_regular.ttf")
const SAMPLES := [
	"Usually Timeless Doors", "Timeless Doors", "Doorless Times",
	"Do you remember anything?", "YES", "NO", "[E] Open door",
	"You will not remember this.", "Do not deny who you are.",
]
const PIXEL_SIZES := [34, 29, 29, 23, 18, 18, 18, 20, 20]
const VT_SIZES := [35, 30, 30, 24, 18, 18, 18, 21, 21]

@onready var _face_rows: HBoxContainer = $Page/Rows/Faces


func _ready() -> void:
	_add_face(_face_rows.get_node("Pixel"), PIXEL_OPERATOR, PIXEL_SIZES)
	_add_face(_face_rows.get_node("VT"), VT323, VT_SIZES)
	resized.connect(_fit_samples)
	_fit_samples()


func _add_face(column: VBoxContainer, font: Font, sizes: Array) -> void:
	for index in range(SAMPLES.size()):
		var sample := Label.new()
		sample.text = SAMPLES[index]
		sample.add_theme_font_override("font", font)
		sample.add_theme_font_size_override("font_size", sizes[index])
		sample.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		sample.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		column.add_child(sample)


func _fit_samples() -> void:
	var scale := clampf(minf(size.x / 1050.0, size.y / 575.0), 0.53, 1.12)
	var columns := [_face_rows.get_node("Pixel"), _face_rows.get_node("VT")]
	for column_index in range(columns.size()):
		var column: VBoxContainer = columns[column_index]
		var sizes := PIXEL_SIZES if column_index == 0 else VT_SIZES
		for index in range(SAMPLES.size()):
			var sample := column.get_child(index + 2) as Label
			sample.add_theme_font_size_override("font_size", roundi(sizes[index] * scale))
			sample.custom_minimum_size.y = roundf((maxi(PIXEL_SIZES[index], VT_SIZES[index]) + 4) * scale)
