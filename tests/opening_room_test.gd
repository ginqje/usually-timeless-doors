extends SceneTree

const PREVIEW := preload("res://scenes/timeless_doors/opening_room_preview.tscn")
const PLAYER := preload("res://scenes/shared/player/player.gd")
const TYPEFACE := preload("res://assets/art_prototype/fonts/pixel_operator.ttf")
const WALKTHROUGH := [
	[Vector3(-0.36, 1.65, 1.55), Vector3(0.21, 1.46, -2.5)],
	[Vector3(-0.28, 1.65, 0.35), Vector3(0.51, 1.16, -2.5)],
	[Vector3(0.72, 1.65, -1.35), Vector3(0.53, 1.11, -2.5)],
	[Vector3(1.10, 1.65, -1.50), Vector3(1.98, 0.15, -2.40)],
	[Vector3(0.88, 1.65, -0.50), Vector3(2.0, 2.76, -0.90)],
	[Vector3(0.58, 1.65, 0.65), Vector3(-0.42, 2.63, -0.80)],
	[Vector3(-0.62, 1.65, 1.50), Vector3(-1.94, 1.18, 2.5)],
	[Vector3(-0.85, 1.65, 1.66), Vector3(-1.98, 0.24, -0.2)],
	[Vector3(-0.36, 1.65, 1.55), Vector3(0.21, 1.46, -2.5)],
]

class FixturePlayer extends "res://scenes/shared/player/player.gd":
	# Simulate captured gameplay while the graphical runner resizes its window.
	func is_gameplay_input_available() -> bool:
		return not _recovery_locked

	func _apply_mouse_look(_mouse_delta: Vector2) -> void:
		pass


var _failures := 0
var _scene: Node
var _player: PLAYER
var _entry: Marker3D
var _recovery: EnvironmentRecovery
var _display: RetroDisplay
var _capture_dir := ""
var _recovered := ""


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and DisplayServer.get_name() != "headless":
		_capture_dir = args[0]
	root.size = Vector2i(1280, 720)
	_scene = PREVIEW.instantiate()
	_player = _scene.get_node("Display/Surface/World/Player")
	_player.set_script(FixturePlayer)
	root.add_child(_scene)
	_display = _scene.display
	_recovery = _scene.room.get_node("Recovery")
	_entry = _recovery.get_node("Entry")
	_recovery.recovered.connect(func(reason: String) -> void: _recovered = reason)
	await _ticks(14)
	_expect(_player.is_on_floor() and _player.position.distance_to(_entry.position) < 0.08,
		"spawn settles on its safe marker")
	var camera := _player.get_node("CameraRig/Camera3D") as Camera3D
	var door := _scene.room.get_node("Door") as Node3D
	var toward_door := (door.position - _player.position).normalized()
	_expect((-camera.global_basis.z).dot(toward_door) > 0.999, "initial view faces the only door")
	_expect(_player.recovery_pose_is_clear(_entry.global_transform), "safe marker has valid clearance")
	_expect(_display.world.size == Vector2i(640, 360)
		and _display.profile.quantization and _display.profile.color_levels == 32
		and not _display.profile.dithering and not _display.environment.fog_enabled,
		"approved profile with room-local fog override")
	_check_shell()
	await _check_motion()
	await _check_recovery()
	await _check_presets()
	if not _capture_dir.is_empty():
		await _capture_walkthrough()
	if _failures == 0:
		print("PASS: Opening room entry, sealed shell, door, movement, jump, recovery, UI and presets. GPU: ", not _capture_dir.is_empty())
	quit(0 if _failures == 0 else 1)


func _check_shell() -> void:
	for dir in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK, Vector3.UP, Vector3.DOWN]:
		var hit := _trace(Vector3(0.21, 1.4, 0), dir * 8)
		_expect(not hit.is_empty(), "solid boundary %s" % dir)
	for x in [-0.365, -0.264, -0.12, 0.21, 0.64, 0.684, 0.785]:
		for y in [0.015, 1.08, 2.15, 2.235]:
			_expect(not _trace(Vector3(x, y, -1), Vector3.FORWARD * 3).is_empty(),
				"sealed door aperture at x=%s y=%s" % [x, y])
	var leaf := _trace(Vector3(0.21, 1.4, -1), Vector3.FORWARD * 3)
	_expect(not leaf.is_empty() and leaf.collider.name == &"LeafSolid", "door has its own collider")
	if not leaf.is_empty():
		_expect(leaf.collider.get_node_or_null("Interactable") == null, "door stays inert")


func _check_motion() -> void:
	Input.action_press(&"move_forward")
	var walk_peak := 0.0
	for tick in range(24):
		await physics_frame
		walk_peak = maxf(walk_peak, Vector2(_player.velocity.x, _player.velocity.z).length())
	Input.action_release(&"move_forward")
	_expect(is_equal_approx(walk_peak, 3.5), "shared walking speed reached")
	for yaw in [0.0, 90.0, 180.0, 270.0, 38.7, 321.3, 141.3, 218.7]:
		_place(Vector3(0.21 if yaw == 0.0 else 0.0, 0.06, 0), yaw)
		await _ticks(10)
		_press_key(_display.world, KEY_SHIFT, true, KEY_LOCATION_LEFT)
		Input.action_press(&"move_forward")
		var launch := _player.position
		var sprint_peak := 0.0
		for tick in range(90):
			if tick == 32:
				_press_key(_display.world, KEY_SPACE, true)
			if tick == 33:
				_press_key(_display.world, KEY_SPACE, false)
			await physics_frame
			sprint_peak = maxf(sprint_peak, Vector2(_player.velocity.x, _player.velocity.z).length())
			var p := _player.position
			_expect(absf(p.x) < 1.97 and absf(p.z) < 2.49 and p.y > -0.02 and p.y < 0.92,
				"capsule stays enclosed at yaw %s" % yaw)
		_expect(sprint_peak > 5.4 and _player.position.distance_to(launch) > 1.5
			and _player.is_on_floor(), "sprint and landing along yaw %s" % yaw)
		Input.action_release(&"move_forward")
		_press_key(_display.world, KEY_SHIFT, false, KEY_LOCATION_LEFT)
	_place(Vector3(0, 0.06, 0), 0.0)
	await _ticks(10)
	_press_key(_display.world, KEY_SPACE, true)
	_press_key(_display.world, KEY_SPACE, false)
	var high := 0.0
	for tick in range(70):
		await physics_frame
		high = maxf(high, _player.position.y)
	_expect(high > 0.75 and high < 0.9 and _player.is_on_floor(), "free jump has ceiling clearance and lands")


func _check_recovery() -> void:
	var hint := _scene.get_node("RecoveryOverlay/Hint") as Label
	_expect(hint.get_theme_font("font") == TYPEFACE and hint.get_viewport() == root,
		"Pixel Operator recovery hint uses the output viewport")
	_place(Vector3(1.2, 0.06, -1.3), 120.0)
	await _ticks(12)
	Input.action_press(&"recover")
	await _ticks(36)
	_expect(hint.visible, "manual recovery hold appears")
	await _ticks(124)
	Input.action_release(&"recover")
	_expect(_recovered == "Manual recovery" and _player.position.distance_to(_entry.position) < 0.08,
		"manual recovery returns to the same entry")
	_expect(not hint.visible and is_equal_approx(_player.rotation.y, _entry.rotation.y), "recovery restores facing")
	# A forced invalid height exercises the safety layer without an actual exit.
	_place(Vector3(0, -1.2, 0), 0.0)
	await _ticks(40)
	_expect(_recovered == "Outside safe bounds" and _player.position.distance_to(_entry.position) < 0.08,
		"bad height recovers to the same room")


func _check_presets() -> void:
	for preset in range(4):
		_press_key(root, KEY_1 + preset, true)
		_press_key(root, KEY_1 + preset, false)
		await _ticks(2)
		_expect(_display.profile.preset == preset and _display.world.size.y == [240, 360, 480, 720][preset],
			"review shortcut %d selects the intended preset" % (preset + 1))


func _capture_walkthrough() -> void:
	var footage_camera := Camera3D.new()
	footage_camera.fov = 75.0
	_display.world.add_child(footage_camera)
	footage_camera.current = true
	footage_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for preset in [RetroProfile.Preset.MEDIUM_360, RetroProfile.Preset.NATIVE]:
		_display.profile.preset = preset
		_display.refresh()
		footage_camera.global_transform = (_player.get_node("CameraRig/Camera3D") as Camera3D).global_transform
		var title := "360p" if preset == RetroProfile.Preset.MEDIUM_360 else "native"
		await _capture("entry_" + title)
		var frame := 0
		for index in range(WALKTHROUGH.size() - 1):
			var start: Array = WALKTHROUGH[index]
			var finish: Array = WALKTHROUGH[index + 1]
			for step in range(30):
				var fraction := smoothstep(0.0, 1.0, step / 30.0)
				footage_camera.position = start[0].lerp(finish[0], fraction)
				footage_camera.look_at(start[1].lerp(finish[1], fraction))
				await _capture("%s_%03d" % [title, frame])
				frame += 1


func _capture(label: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	_expect(frame.save_png(_capture_dir.path_join(label + ".png")) == OK, "capture " + label)


func _trace(start: Vector3, ray: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(start, start + ray, 1, [_player.get_rid()])
	return _display.world.find_world_3d().direct_space_state.intersect_ray(query)


func _place(point: Vector3, yaw: float) -> void:
	_player.restore_recovery_pose(Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)), point))


func _press_key(viewport: Viewport, code: Key, pressed: bool, location: KeyLocation = KEY_LOCATION_UNSPECIFIED) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.location = location
	event.pressed = pressed
	viewport.push_input(event, true)


func _ticks(count: int) -> void:
	for tick in range(count):
		await physics_frame


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		push_error(message)
