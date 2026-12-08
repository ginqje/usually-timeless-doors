extends SceneTree

const LAB := preload("res://scenes/development/advanced_movement_test.tscn")
const PLAYER := preload("res://scenes/shared/player/player.gd")

class HeadlessPlayer extends "res://scenes/shared/player/player.gd":
	var test_input_available := true

	func is_gameplay_input_available() -> bool:
		return test_input_available and not _recovery_locked

var _failures := 0
var _lab: Node
var _player: PLAYER
var _recovery: EnvironmentRecovery
var _recoveries: Array[String] = []
var _graphical := false
var _capture_dir := ""


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_graphical = DisplayServer.get_name() != "headless"
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		_capture_dir = args[0]
	root.size = Vector2i(1280, 720)
	_lab = LAB.instantiate()
	var display := _lab.get_node("Display") as RetroDisplay
	_player = display.get_node("Surface/World/Player")
	if not _graphical:
		_player.set_script(HeadlessPlayer)
	else:
		_player.set_process_unhandled_input(false)
	root.add_child(_lab)
	_recovery = display.world.get_node("Recovery")
	if _graphical:
		for tick in range(60):
			await physics_frame
			if root.has_focus():
				break
		# Simulate the same click a player uses to recapture the game window.
		_player.set_process_unhandled_input(true)
		_player._release_mouse()
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = root.get_visible_rect().get_center()
		click.pressed = true
		root.push_input(click, true)
		click = click.duplicate()
		click.pressed = false
		root.push_input(click, true)
		_player.set_process_unhandled_input(false)
		_expect(_player.is_gameplay_input_available(), "captured mouse in graphics window")
	_recovery.recovered.connect(func(reason: String) -> void: _recoveries.append(reason))
	await _ticks(12)
	_expect(display.world.size == Vector2i(640, 360), "360p world")
	_expect(display.profile.quantization and not display.profile.dithering, "approved color defaults")
	_expect(display.environment.fog_enabled, "approved fog default")
	var dot := _lab.get_node("Indicator/Dot") as Control
	var prompt := _lab.get_node("Indicator/Prompt") as Label
	_expect(dot.get_global_rect().get_center().is_equal_approx(root.get_visible_rect().get_center()), "centered aiming dot")
	_expect(prompt.visible and prompt.text == "[E] Change color", "interaction prompt aligned at entry")
	var sample := display.world.get_node("Sample")
	_send(KEY_E, true)
	_send(KEY_E, false)
	await _ticks(2)
	_expect(sample._active, "interaction changes the fixture")
	await _capture("movement_lab")
	await _check_walk_sprint_and_jump()
	await _check_slopes()
	await _check_obstacle_and_drop()
	await _check_recovery()
	_expect(sample._active, "recoveries preserve scene and fixture state")
	if _failures == 0:
		print("PASS: Advanced movement, slopes, recovery, rendering defaults and interaction. Graphical mode: ", _graphical)
	quit(0 if _failures == 0 else 1)


func _check_walk_sprint_and_jump() -> void:
	await _place(Vector3(6.5, 0.1, 10))
	_send(KEY_W, true)
	await _ticks(22)
	_expect(absf(_speed() - 3.5) < 0.02 and _player.is_on_floor(), "approved walk speed")
	_send(KEY_SHIFT, true, KEY_LOCATION_RIGHT)
	await _ticks(12)
	_expect(absf(_speed() - 3.5) < 0.02, "right Shift is unbound")
	_send(KEY_SHIFT, false, KEY_LOCATION_RIGHT)
	_send(KEY_SHIFT, true, KEY_LOCATION_LEFT)
	await _ticks(1)
	_expect(_speed() > 3.5 and _speed() < 4.0, "smooth sprint acceleration")
	await _ticks(15)
	_expect(absf(_speed() - 5.5) < 0.02, "left Shift sprint speed")
	_send(KEY_D, true)
	await _ticks(22)
	_expect(absf(_speed() - 5.5) < 0.03 and absf(_player.velocity.x + _player.velocity.z) < 0.03, "normalized diagonal sprint")
	_send(KEY_SHIFT, false, KEY_LOCATION_LEFT)
	await _ticks(1)
	_expect(_speed() < 5.5 and _speed() > 3.5, "smooth sprint release")
	await _ticks(18)
	_expect(absf(_speed() - 3.5) < 0.02, "walking speed restored")
	_send(KEY_W, false)
	_send(KEY_D, false)
	await _ticks(18)

	await _place(Vector3(3, 0.1, 10))
	_send(KEY_W, true)
	await _ticks(16)
	var base := _player.position.y
	_send(KEY_SPACE, true)
	await _ticks(1)
	_expect(_player.velocity.y > 3.0 and not _player.is_on_floor(), "grounded jump")
	_send(KEY_W, false)
	await _ticks(6)
	_expect(absf(_speed() - 3.5) < 0.04, "jump carries horizontal momentum")
	_send(KEY_SPACE, false)
	_send(KEY_SPACE, true)
	await _ticks(1)
	_expect(_player.velocity.y < 3.0, "second midair press cannot restart jump")
	var peak := _player.position.y
	for tick in range(75):
		await physics_frame
		peak = maxf(peak, _player.position.y)
	_expect(absf(peak - base - 0.8) < 0.08, "jump height %.3f m" % (peak - base))
	_expect(_player.is_on_floor(), "held Space does not jump again after landing")
	_send(KEY_SPACE, false)
	_expect(_recoveries.is_empty(), "ordinary jump does not trigger recovery")


func _check_slopes() -> void:
	for slope in [[-17.0, 15], [-10.0, 30], [-3.0, 45]]:
		await _place(Vector3(slope[0], 0.1, -5.8))
		_send(KEY_W, true)
		await _ticks(58)
		_expect(_player.position.y > 0.35 and _player.is_on_floor(), "walk up %d°: %s" % [slope[1], _player.position])
		_expect(absf(_player.get_real_velocity().length() - 3.5) < 0.12, "uphill speed %d°" % slope[1])
		_send(KEY_W, false)
		await _ticks(18)
		var stop := _player.position
		await _ticks(25)
		_expect(_player.is_on_floor() and _player.position.distance_to(stop) < 0.01, "stationary slope %d°" % slope[1])
		_send(KEY_S, true)
		for tick in range(23):
			await physics_frame
			if not _player.is_on_floor():
				_expect(false, "continuous downhill contact on %d°" % slope[1])
				break
		_expect(_player.position.y < stop.y - 0.12, "walk down %d°" % slope[1])
		_send(KEY_S, false)

	for slope in [[4.0, 50], [11.0, 60], [18.0, 90]]:
		await _place(Vector3(slope[0], 0.1, -5.8))
		_send(KEY_W, true)
		await _ticks(54)
		_expect(_player.position.y < 0.14 and _player.is_on_floor(), "reject %d°: %s" % [slope[1], _player.position])
		_send(KEY_SPACE, true)
		var peak := _player.position.y
		for tick in range(80):
			await physics_frame
			peak = maxf(peak, _player.position.y)
		_expect(peak < 0.95, "no upward boost against %d°" % slope[1])
		_expect(_player.position.y < 0.14 and _player.is_on_floor(), "jump cannot climb %d°" % slope[1])
		_send(KEY_SPACE, false)
		_send(KEY_W, false)

	_player.walkable_slope_degrees = 25.0
	await _place(Vector3(-10, 0.1, -5.8))
	_send(KEY_W, true)
	await _ticks(58)
	_expect(_player.position.y < 0.14, "configurable slope limit rejects 30°")
	_send(KEY_W, false)
	_player.walkable_slope_degrees = 45.0


func _check_obstacle_and_drop() -> void:
	await _place(Vector3(-5, 0.1, 1.8))
	_send(KEY_W, true)
	await _ticks(14)
	_send(KEY_SPACE, true)
	await _ticks(2)
	_send(KEY_SPACE, false)
	await _ticks(65)
	_expect(_player.position.z < -1.0 and _player.is_on_floor(), "jump clears the low block and lands")
	_send(KEY_W, false)

	await _place(Vector3(14, 1.68, 10))
	_expect(_player.is_on_floor() and _player.position.y > 1.5, "safe-drop platform supports the player")
	_send(KEY_D, true)
	await _ticks(95)
	_expect(_player.position.x > 16.5 and absf(_player.position.y) < 0.02 and _player.is_on_floor(),
		"safe drop lands back on the courtyard")
	_expect(_recoveries.is_empty(), "safe drop does not trigger recovery")
	_send(KEY_D, false)


func _check_recovery() -> void:
	await _place(Vector3(4, 0.1, 11))
	var hint := _lab.get_node("RecoveryOverlay/Hint") as Label
	var shade := _lab.get_node("RecoveryOverlay/Shade") as ColorRect
	var entry := _recovery.safe_points[0]
	entry.rotation.y = 0.65
	_send(KEY_R, true)
	await _ticks(48)
	_expect(hint.visible and hint.text.begins_with("Hold R"), "visible, bound hold indicator")
	await _capture("hold_to_recover")
	_send(KEY_R, false)
	await _ticks(3)
	_expect(not hint.visible and _recoveries.is_empty(), "early release cancels recovery")
	_set_gameplay_available(false)
	_send(KEY_R, true)
	await _ticks(130)
	_set_gameplay_available(true)
	await _ticks(130)
	_expect(not hint.visible and _recoveries.is_empty(), "released input blocks recovery and requires a fresh press")
	_send(KEY_R, false)
	await _ticks(2)

	_send(KEY_R, true)
	await _ticks(115)
	_expect(not _recovery.is_recovering() and _recoveries.is_empty(), "manual hold lasts two seconds")
	await _ticks(13)
	_expect(_recovery.is_recovering() and shade.color.a > 0.2, "manual hold starts fade")
	await _capture("recovery_fade")
	var locked_position := _player.position
	_send(KEY_W, true)
	_send(KEY_E, true)
	_send(KEY_E, false)
	await _ticks(2)
	_expect(_player.position.is_equal_approx(locked_position), "movement stays locked during fade")
	_send(KEY_W, false)
	await _ticks(9)
	_expect(_recoveries == ["Manual recovery"], "manual recovery occurs once")
	_expect(_player.global_position.distance_to(entry.global_position) < 0.09, "safe entry position restored")
	_expect(absf(_player.global_rotation.y - 0.65) < 0.001 and _player.velocity.is_zero_approx(), "safe yaw and zero velocity")
	await _ticks(135)
	_expect(not _recovery.is_recovering() and shade.color.a == 0.0 and _recoveries.size() == 1, "fade clears without repeat while held")
	_send(KEY_R, false)
	await _ticks(2)

	await _place(Vector3(24, 13, 10))
	await _ticks(215)
	_expect(_recoveries.size() == 2 and _recoveries.back() == "Prolonged fall", "default prolonged fall recovery")
	await _ticks(35)

	_recovery.recover_from_prolonged_fall = false
	_recovery.use_vertical_bounds = false
	await _place(Vector3(24, 13, 10))
	await _ticks(210)
	_expect(_recoveries.size() == 2 and _player.position.y < -35.0, "intentional fall override")

	# Re-enabling bounds should recover even with the prolonged fall rule off.
	# A marker inside solid ground is rejected, and a marker owned by another
	# environment is skipped, even when the two environments share a viewport.
	var foreign := Marker3D.new()
	_recovery.get_parent().add_child(foreign)
	foreign.position = Vector3(8, 0.08, 11)
	_recovery.safe_points.insert(0, foreign)
	entry.position.y = -0.5
	var fallback: Marker3D = _recovery.safe_points.back()
	_recovery.use_vertical_bounds = true
	_recovery.vertical_bounds.x = -15.0
	await _ticks(55)
	_expect(_recoveries.size() == 3 and _recoveries.back() == "Outside safe bounds", "enabled vertical boundary recovers")
	_expect(_player.global_position.distance_to(fallback.global_position) < 0.1, "blocked and foreign markers skipped")
	await _ticks(45)
	_expect(_recoveries.size() == 3 and _player.is_on_floor(), "successful recovery settles without a loop")


func _place(position: Vector3) -> void:
	_player.global_position = position
	_player.global_rotation = Vector3.ZERO
	_player.velocity = Vector3.ZERO
	_player.reset_physics_interpolation()
	await _ticks(12)


func _set_gameplay_available(enabled: bool) -> void:
	if not _graphical:
		(_player as HeadlessPlayer).test_input_available = enabled
	elif enabled:
		_player._capture_mouse()
	else:
		_player._release_mouse()


func _speed() -> float:
	return Vector2(_player.velocity.x, _player.velocity.z).length()


func _send(code: Key, pressed: bool, location: KeyLocation = KEY_LOCATION_UNSPECIFIED) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.location = location
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _ticks(count: int) -> void:
	for tick in range(count):
		await physics_frame


func _capture(name: String) -> void:
	if _graphical and not _capture_dir.is_empty():
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		_expect(image.save_png(_capture_dir.path_join(name + ".png")) == OK, "capture " + name)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error(message)
