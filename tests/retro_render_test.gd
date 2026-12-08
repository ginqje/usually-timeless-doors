extends SceneTree

const LAB := preload("res://scenes/development/retro_render_test.tscn")
const DISPLAY := preload("res://scenes/shared/rendering/retro_display.tscn")
const PALETTE_SHADER := preload("res://scenes/shared/rendering/palette_flat.gdshader")
const PALETTE := ["fcf434", "ffffff", "9c59d1", "2c2c2c"]

var _failures := 0
var _capture_dir := ""


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		_capture_dir = args[0]
	var profile := RetroProfile.new()
	_expect(profile.internal_size(Vector2i(1920, 1080)) == Vector2i(640, 360), "360p default")
	_expect(profile.internal_size(Vector2i(1000, 700)) == Vector2i(514, 360), "aspect rounding")
	_expect(profile.internal_size(Vector2i(160, 90)) == Vector2i(160, 90), "small output cap")
	_expect(profile.internal_size(Vector2i.ZERO) == Vector2i(2, 2), "minimum viewport size")
	profile.set("preset", 99)
	_expect(profile.preset == RetroProfile.Preset.MEDIUM_360, "invalid preset fallback")
	_expect(profile.quantization and not profile.dithering and profile.distance_fog, "approved default effects")
	profile.color_levels = 0
	_expect(profile.color_levels == 2, "color level lower bound")

	root.size = Vector2i(1280, 720)
	var lab := LAB.instantiate()
	root.add_child(lab)
	var display := lab.get_node("Display") as RetroDisplay
	var player := display.world.get_node("Player")
	# Make every capture use the same view even if the desktop pointer moves.
	player.set_process_unhandled_input(false)
	var graphical := DisplayServer.get_name() != "headless"
	for index in range(4):
		_key(KEY_1 + index)
		await _settle()
		var height: int = [240, 360, 480, 720][index]
		_expect(display.world.size == Vector2i(roundi(height * 16.0 / 9.0), height), "preset %d" % index)
		_expect((display.surface.size * display.surface.scale).is_equal_approx(display.size), "full coverage")
		if graphical:
			await _capture("preset_%d" % index)
	_key(KEY_2)
	await _settle()
	var prompt := lab.get_node("Indicator/Prompt") as Label
	var dot := lab.get_node("Indicator/Dot") as ColorRect
	_expect(dot.get_viewport() == root and prompt.get_viewport() == root, "output-resolution UI")
	_expect(dot.get_global_rect().get_center().is_equal_approx(root.get_visible_rect().get_center()), "aim alignment")
	var ray := display.world.get_node("Player/CameraRig/Camera3D/InteractionRay") as InteractionRay
	if graphical:
		player.set_process_unhandled_input(true)
		player._release_mouse()
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = root.get_visible_rect().get_center()
		click.pressed = true
		root.push_input(click, true)
		click.pressed = false
		root.push_input(click, true)
		_expect(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "click recaptures through the display")
		var motion := InputEventMouseMotion.new()
		motion.screen_relative = Vector2(10, 0)
		root.push_input(motion, true)
		var rig := player.get_node("CameraRig") as Node3D
		_expect(is_equal_approx(rig.rotation_degrees.y, -1.2), "unscaled mouse look")
		rig.rotation = Vector3.ZERO
		player.set_process_unhandled_input(false)
	else:
		player.set_physics_process(false)
		ray.set_gameplay_input_available(true)
	await _settle()
	_expect(prompt.visible and prompt.text == "[E] Change color", "center ray acquires sample")
	var sample := display.world.get_node("Sample")
	var was_active: bool = sample._active
	_key(KEY_E)
	await _settle()
	_expect(sample._active != was_active, "interaction input reaches the world")
	_key(KEY_E)
	await _settle()

	var keys := [KEY_T, KEY_Q, KEY_T, KEY_Q]
	for i in range(keys.size()):
		_key(keys[i])
		await _settle()
		var q := display.profile.quantization
		var d := display.profile.dithering
		_expect(q == (i == 0 or i == 3) and d == (i < 2), "independent effect switches")
		_expect((display.surface.material != null) == (q or d), "processing bypass")
		if graphical:
			await _capture("color_%d_%d" % [int(q), int(d)])
	_expect(lab.environment.fog_enabled, "fog defaults on in lab")
	_key(KEY_G)
	await _settle()
	_expect(not lab.environment.fog_enabled, "independent fog toggle")
	_key(KEY_G)
	await _settle()
	if graphical:
		await _capture("fog")
	root.size = Vector2i(1000, 700)
	await _settle()
	_expect(display.world.size == Vector2i(514, 360), "live resize")
	if graphical:
		await _capture("resized")
	root.size = Vector2i(2304, 1296)
	await _settle()
	_expect(display.world.size == Vector2i(640, 360), "360p on a large output")
	if graphical:
		await _capture("large_360")
	_key(KEY_4)
	await _settle()
	_expect(display.world.size == root.size, "native at large output size")
	_expect(dot.get_global_rect().get_center().is_equal_approx(root.get_visible_rect().get_center()), "large output aim alignment")
	if graphical:
		await _capture("large_native")
	lab.queue_free()
	await process_frame
	await process_frame
	if graphical:
		await _check_palette()
	if _failures == 0:
		print("PASS: Retro rendering, controls, UI and interaction. Graphical mode: ", graphical)
	quit(0 if _failures == 0 else 1)


func _check_palette() -> void:
	root.size = Vector2i(960, 480)
	var display := DISPLAY.instantiate() as RetroDisplay
	display.profile.preserve_palette = true
	display.profile.quantization = true
	display.profile.dithering = true
	display.environment = Environment.new()
	root.add_child(display)
	_expect(not display.environment.fog_enabled, "strict palette overrides default fog")
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 2.0
	camera.position.z = 2.0
	display.world.add_child(camera)
	for i in range(PALETTE.size()):
		var swatch := MeshInstance3D.new()
		var mesh := QuadMesh.new()
		mesh.size = Vector2(1.002, 2.01)
		swatch.mesh = mesh
		var ink := ShaderMaterial.new()
		ink.shader = PALETTE_SHADER
		ink.set_shader_parameter("ink", Color(PALETTE[i]))
		swatch.material_override = ink
		swatch.position.x = i - 1.5
		display.world.add_child(swatch)
	await _settle()
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var colors := {}
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			colors[image.get_pixel(x, y).to_rgba32()] = true
	_expect(colors.size() == 4, "exactly four rendered colors, found %d" % colors.size())
	for hex in PALETTE:
		_expect(colors.has(Color(hex).to_rgba32()), "exact RGB " + hex)
	await _capture("palette")


func _capture(label: String) -> void:
	await RenderingServer.frame_post_draw
	if not _capture_dir.is_empty():
		var path := _capture_dir.path_join(label + ".png")
		_expect(root.get_texture().get_image().save_png(path) == OK, "capture " + label)


func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event, true)


func _settle() -> void:
	for frame in range(4):
		await physics_frame


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures += 1
		push_error(description)
