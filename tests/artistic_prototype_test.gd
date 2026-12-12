extends SceneTree

const PROTOTYPE := preload("res://scenes/development/artistic_prototype.tscn")
const PLAYER := preload("res://scenes/shared/player/player.gd")
const GLAZED_GRID := preload("res://assets/art_prototype/textures/glazed_grid.png")
const HERRINGBONE := preload("res://assets/art_prototype/textures/herringbone.png")
const TYPE_COMPARE := preload("res://scenes/development/art_prototype/type_compare.gd")
const VIEWS := [
	["Familiar", "a_familiar_unfamiliarity", Vector3(0.3, 0.06, -4.0), 10.0, 1.0],
	["Monument", "b_impossible_monument", Vector3(-0.6, 0.06, -7.1), 4.0, 12.0],
	["Quiet", "c_quiet_dream", Vector3(2.0, 0.06, -4.5), -4.0, 5.0],
	["Broken", "d_broken_logic", Vector3(0.5, 0.06, -2.9), 2.0, 6.0],
]

class FixturePlayer extends "res://scenes/shared/player/player.gd":
	# OS focus can change while scripted shots run. Keep the gameplay input gate
	# deterministic here. The rendering and movement suites exercise real capture.
	func is_gameplay_input_available() -> bool:
		return not _recovery_locked

	func _apply_mouse_look(_mouse_delta: Vector2) -> void:
		pass


var _failures := 0
var _graphical := false
var _capture_path := ""
var _scene: Node
var _player: PLAYER
var _rig: Node3D
var _display: RetroDisplay


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_graphical = DisplayServer.get_name() != "headless"
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		_capture_path = args[0]
	root.size = Vector2i(1280, 720)
	_scene = PROTOTYPE.instantiate()
	_display = _scene.get_node("Display")
	_player = _display.get_node("Surface/World/Player")
	_player.set_script(FixturePlayer)
	_player.set_process_unhandled_input(false)
	root.add_child(_scene)
	_rig = _player.get_node("CameraRig")
	await _ticks(12)
	_expect(_player.is_on_floor(), "grounded at atrium entry")
	_expect(GLAZED_GRID.get_size() == Vector2(32, 32) and HERRINGBONE.get_size() == Vector2(32, 32),
		"original small textures loaded")
	_expect(_display.world.size == Vector2i(640, 360), "360p default")
	_expect(_display.profile.quantization and not _display.profile.dithering
		and _display.environment.fog_enabled and _display.profile.color_levels == 32, "approved effects")
	for marker in _scene.recovery.safe_points:
		_expect(_player.recovery_pose_is_clear(marker.global_transform), "usable recovery marker " + marker.name)
	_check_entrance_joins()
	await _capture("atrium")
	if _graphical and not _capture_path.is_empty():
		_place(Vector3(0.8, 0.06, -4.5), 0.0, -8.0)
		_key(KEY_W, true)
		for frame in range(90):
			_rig.rotation_degrees.y = lerpf(-40.0, 18.0, frame / 89.0)
			await _capture("motion_atrium_%03d" % frame)
		_key(KEY_W, false)

	_place(Vector3(-1.4, 0.06, -1.12), 0.0, 0.0)
	await _ticks(8)
	var prompt := _scene.get_node("Indicator/Prompt") as Label
	var ray := _rig.get_node("Camera3D/InteractionRay") as InteractionRay
	_expect(prompt.get_theme_font("font") == TYPE_COMPARE.PIXEL_OPERATOR, "primary interface uses Pixel Operator")
	_expect(prompt.visible and prompt.text == "[E] Change lamp color",
		"lamp prompt through camera ray at %s, collider %s" % [_player.position, ray.get_collider()])
	await _capture("pixel_operator_prompt")
	var use_lamp := InputEventKey.new()
	use_lamp.keycode = KEY_E
	use_lamp.pressed = true
	root.push_input(use_lamp, true)
	use_lamp = use_lamp.duplicate()
	use_lamp.pressed = false
	root.push_input(use_lamp, true)
	await _ticks(4)
	_expect(_scene._lamp_cool, "existing interaction action changes the lamp")

	_place(Vector3(0, 0.06, -4), 0.0, 0.0)
	_key(KEY_W, true)
	await _ticks(195)
	_key(KEY_W, false)
	_expect(_scene._zone == 1 and _player.is_on_floor()
		and _player.position.z < -14.3, "walk from atrium through A without teleporting")

	_key(KEY_Q, true)
	_key(KEY_Q, false)
	_key(KEY_T, true)
	_key(KEY_T, false)
	_key(KEY_G, true)
	_key(KEY_G, false)
	_expect(not _display.profile.quantization and _display.profile.dithering
		and not _display.environment.fog_enabled, "independent effect controls")
	for key in [KEY_Q, KEY_T, KEY_G]:
		_key(key, true)
		_key(key, false)

	for index in range(VIEWS.size()):
		var shot: Array = VIEWS[index]
		var study := _display.world.get_node(shot[0]) as Node3D
		_place(study.to_global(shot[2]), study.global_rotation_degrees.y + shot[3], shot[4])
		await _ticks(8)
		_expect(_scene._zone == index + 1 and _player.is_on_floor(), "floor and light zone for " + shot[0])
		await _capture(shot[1])
		if _graphical and not _capture_path.is_empty():
			_display.profile.preset = RetroProfile.Preset.NATIVE
			_display.refresh()
			await _ticks(3)
			await _capture(shot[1] + "_native")
			_display.profile.preset = RetroProfile.Preset.MEDIUM_360
			_display.refresh()
		if _graphical and not _capture_path.is_empty():
			# Record consecutive rendered frames as the camera translates and turns.
			var sweep_start := _player.position
			_key(KEY_W, true)
			for frame in range(36):
				_rig.rotation_degrees.y = lerpf(-8.0, 12.0, frame / 35.0)
				await _capture("motion_%s_%03d" % [shot[0].to_lower(), frame])
			_key(KEY_W, false)
			_expect(_player.position.distance_to(sweep_start) > 0.5, "camera sweep moved through " + shot[0])
			_rig.rotation = Vector3.ZERO

	var monument := _display.world.get_node("Monument") as Node3D
	_place(monument.to_global(Vector3(-1.8, 0.06, -14.8)), monument.global_rotation_degrees.y, 0.0)
	await _ticks(13)
	_expect(_player.is_on_floor() and _player.position.y > -0.02, "continuous monument deck supports the player at the widening")
	if _graphical and not _capture_path.is_empty():
		_place(monument.to_global(Vector3(-1.5, 0.06, -13.95)), monument.global_rotation_degrees.y, -22.0)
		_key(KEY_W, true)
		for frame in range(36):
			_rig.rotation_degrees.y = lerpf(16.0, -9.0, frame / 35.0)
			await _capture("motion_deck_%03d" % frame)
		_key(KEY_W, false)
		_expect(monument.to_local(_player.position).z < -14.95 and _player.is_on_floor(), "walk across deck widening")
	_place(Vector3(24, 0.06, 10), 0.0, 0.0)
	await _ticks(175)
	_expect(_player.global_position.distance_to(_scene.recovery.safe_points[0].global_position) < 0.12,
		"void fall returns to the atrium")
	_expect(_scene._lamp_cool, "recovery preserves the lamp state")
	await _check_type_and_presets()
	if _failures == 0:
		print("PASS: Artistic prototype startup, traversal, interaction, recovery, four presets and two-font layout. GPU: ", _graphical)
	quit(0 if _failures == 0 else 1)


func _check_entrance_joins() -> void:
	var atrium := _display.world.get_node("Atrium")
	for entry in ["PassageA", "PassageB", "PassageC", "PassageD"]:
		var passage := atrium.get_node(entry)
		for side in ["Left", "Right"]:
			var wall := passage.get_node(side + "TunnelWall") as CSGBox3D
			var screen := passage.get_node(side + "Screen") as CSGBox3D
			var wall_end := wall.position.z + wall.size.z * 0.5
			var screen_start := screen.position.z - screen.size.z * 0.5
			_expect(is_equal_approx(wall_end, screen_start), "%s %s wall meets its screen at one edge" % [entry, side])


func _check_type_and_presets() -> void:
	_expect(TYPE_COMPARE.PIXEL_OPERATOR.get_font_name() == "Pixel Operator", "authentic Pixel Operator face loads")
	_expect(TYPE_COMPARE.VT323.get_font_name() == "VT323", "authentic VT323 face loads")
	var typography := _scene.get_node("TypeCanvas/Typography") as Control
	var familiar := _display.world.get_node("Familiar") as Node3D
	_place(familiar.to_global(VIEWS[0][2]), 10.0, 1.0)
	await _ticks(8)
	for index in range(4):
		_key(KEY_1 + index, true)
		_key(KEY_1 + index, false)
		await _ticks(3)
		_expect(_display.world.size.y == [240, 360, 480, 720][index], "world preset %d" % index)
		await _capture("world_%d" % index)
		_key(KEY_TAB, true)
		_key(KEY_TAB, false)
		await _ticks(3)
		_expect(typography.visible and typography.get_viewport() == root, "type uses output-resolution canvas")
		_expect(not _player.is_physics_processing(), "type comparison suspends movement")
		_check_columns(typography)
		if index == 1:
			await _capture("typography")
		_key(KEY_TAB, true)
		_key(KEY_TAB, false)
		await _ticks(3)

	_key(KEY_TAB, true)
	_key(KEY_TAB, false)
	for output in [Vector2i(720, 480), Vector2i(2304, 1296)]:
		root.size = output
		await _ticks(8)
		_check_columns(typography)
		_expect(typography.get_global_rect().size.is_equal_approx(root.get_visible_rect().size),
			"type fills output after resize")
		await _capture("type_%d" % output.x)
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	_expect(not typography.visible and _player.is_physics_processing(), "Esc closes specimen and restores controls")


func _check_columns(typography: Control) -> void:
	var left := typography.get_node("Page/Rows/Faces/Pixel") as VBoxContainer
	var right := typography.get_node("Page/Rows/Faces/VT") as VBoxContainer
	for index in range(TYPE_COMPARE.SAMPLES.size()):
		var a := left.get_child(index + 2) as Label
		var b := right.get_child(index + 2) as Label
		_expect(a.text == b.text and a.text == TYPE_COMPARE.SAMPLES[index], "identical type sample")
		_expect(is_equal_approx(a.global_position.y, b.global_position.y),
			"specimen rows are aligned")
		for sample: Label in [a, b]:
			var font := sample.get_theme_font("font")
			var size := sample.get_theme_font_size("font_size")
			_expect(font.get_string_size(sample.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= sample.size.x + 0.5
				and sample.get_global_rect().end.y <= typography.size.y, "specimen fits: " + sample.text)


func _place(position: Vector3, yaw: float, pitch: float) -> void:
	_player.position = position
	_player.rotation_degrees.y = yaw
	_player.velocity = Vector3.ZERO
	_rig.rotation_degrees = Vector3(pitch, 0, 0)
	_player.reset_physics_interpolation()


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _capture(name: String) -> void:
	if _graphical and not _capture_path.is_empty():
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		_expect(image.save_png(_capture_path.path_join(name + ".png")) == OK, "capture " + name)


func _ticks(count: int) -> void:
	for tick in range(count):
		await physics_frame


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error(message)
