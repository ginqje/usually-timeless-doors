extends SceneTree

const REFERENCE_SIZE := Vector2(1152.0, 648.0)
const WINDOW_SIZES := [
	Vector2i(640, 360),
	Vector2i(1152, 648),
	Vector2i(500, 800),
	Vector2i(1600, 700),
	Vector2i(2304, 1296),
	Vector2i(3840, 2160),
]
const MOVEMENT_SCENE := preload("res://scenes/development/movement_test.tscn")
const INTERACTION_SCENE := preload("res://scenes/development/interaction_test.tscn")

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_expect(
		root.content_scale_mode == Window.CONTENT_SCALE_MODE_CANVAS_ITEMS,
		"The UI draws at the window's output resolution."
	)
	_expect(ProjectSettings.get_setting("display/window/dpi/allow_hidpi"), "HiDPI is enabled.")

	var movement := MOVEMENT_SCENE.instantiate()
	root.add_child(movement)
	var movement_instructions := movement.get_node("TestOverlay/Instructions") as Label
	for resolution: Vector2i in WINDOW_SIZES:
		await _resize_window(resolution)
		_check_instructions(movement_instructions, resolution)
	movement.queue_free()
	await process_frame

	var interaction := INTERACTION_SCENE.instantiate()
	root.add_child(interaction)
	var indicator := interaction.get_node("InteractionIndicator")
	var instructions := indicator.get_node("Instructions") as Label
	var prompt := indicator.get_node("Prompt") as Label
	var dot := indicator.get_node("Dot") as ColorRect
	indicator.set_prompt("Change hidden block color")

	for resolution: Vector2i in WINDOW_SIZES:
		await _resize_window(resolution)
		_check_instructions(instructions, resolution)
		_check_indicator(prompt, dot, resolution)

	await _resize_window(Vector2i(1152, 648))
	var text_bounds := prompt.get_global_rect()
	var ui_transform := root.get_stretch_transform()
	root.scaling_3d_scale = 0.5
	await process_frame
	_expect(
		root.get_stretch_transform() == ui_transform and prompt.get_global_rect() == text_bounds,
		"Reducing 3D resolution preserves the UI transform and layout."
	)
	root.scaling_3d_scale = 1.0

	if _failures == 0:
		print("PASS: Development UI layout at six window sizes and independent 3D scaling.")
	quit(0 if _failures == 0 else 1)


func _resize_window(resolution: Vector2i) -> void:
	root.size = resolution
	await process_frame
	await process_frame


func _check_instructions(instructions: Label, resolution: Vector2i) -> void:
	_expect(
		instructions.get_theme_font_size("font_size") == 26,
		"Development instructions use larger text at %s." % resolution
	)
	_expect(
		root.get_visible_rect().encloses(instructions.get_global_rect()),
		"Development instructions are inside the viewport at %s." % resolution
	)
	_expect(
		instructions.size.y >= instructions.get_line_count() * instructions.get_line_height(),
		"Development instructions have room for all lines at %s." % resolution
	)


func _check_indicator(prompt: Label, dot: ColorRect, resolution: Vector2i) -> void:
	var viewport_rect := root.get_visible_rect()
	var prompt_rect := prompt.get_global_rect()
	var dot_rect := dot.get_global_rect()
	var scale_factor := root.get_stretch_transform().get_scale()
	var reference_ratio := Vector2(resolution) / REFERENCE_SIZE
	var expected_scale := minf(reference_ratio.x, reference_ratio.y)
	# Pixel rounding on non-reference aspect ratios can shift the outer edge by one pixel.
	var pixel_error := (scale_factor - Vector2.ONE * expected_scale).abs() * viewport_rect.size
	_expect(
		pixel_error.x <= 1.0 and pixel_error.y <= 1.0,
		"The canvas scales from the reference size at %s (edge error: %s px)."
		% [resolution, pixel_error]
	)
	_expect(
		prompt.visible and prompt.text == "[E] Change hidden block color"
		and prompt.get_theme_font_size("font_size") == 30,
		"The interaction key and contextual label use larger text at %s." % resolution
	)
	_expect(
		viewport_rect.encloses(prompt_rect) and prompt_rect.position.y > viewport_rect.get_center().y
		and is_equal_approx(prompt_rect.get_center().x, viewport_rect.get_center().x)
		and prompt.get_line_count() == 1 and prompt.size.y >= prompt.get_line_height(),
		"The full prompt is visible below the center at %s." % resolution
	)
	_expect(
		dot_rect.size.is_equal_approx(Vector2(4.0, 4.0))
		and dot_rect.get_center().is_equal_approx(viewport_rect.get_center()),
		"The aiming dot stays compact and centered at %s." % resolution
	)


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures += 1
		push_error(description)
