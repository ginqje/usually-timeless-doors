extends SceneTree

const OPENING := preload("res://scenes/timeless_doors/opening/opening_sequence.tscn")
const MEMORY := preload("res://scenes/timeless_doors/opening/memory_question.gd")
const PLAYER := preload("res://scenes/shared/player/player.gd")
const TYPEFACE := preload("res://assets/art_prototype/fonts/pixel_operator.ttf")

class HeadlessPlayer extends "res://scenes/shared/player/player.gd":
	# The headless display has no OS pointer to capture.
	func is_gameplay_input_available() -> bool:
		return not _narrative_locked and not _recovery_locked


var _scene: Node
var _memory: MEMORY
var _shade: ColorRect
var _question: Label
var _yes: Button
var _no: Button
var _underline: ColorRect
var _player: PLAYER
var _rig: Node3D
var _display: RetroDisplay
var _recovery: EnvironmentRecovery
var _entry: Marker3D
var _events: Array[bool] = []
var _failures := 0
var _directory := ""
var _graphical := false
var _activations := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	_graphical = DisplayServer.get_name() != "headless"
	if _graphical and not args.is_empty():
		_directory = args[0]
	root.size = Vector2i(1024, 576)
	_scene = OPENING.instantiate()
	_memory = _scene.get_node("MemoryQuestion")
	_scene.door_availability_changed.connect(func(available: bool) -> void: _events.append(available))
	if not _graphical:
		_scene.get_node("RoomPreview/Display/Surface/World/Player").set_script(HeadlessPlayer)
	root.add_child(_scene)
	var preview := _scene.get_node("RoomPreview")
	_player = preview.player
	_display = preview.display
	_recovery = preview.room.get_node("Recovery")
	_entry = _recovery.get_node("Entry")
	_rig = _player.get_node("CameraRig")
	_shade = _memory.get_node("Screen/Shade")
	_question = _memory.get_node("Screen/Content/Lines/Question")
	_yes = _memory.get_node("Screen/Content/Lines/Answers/Yes")
	_no = _memory.get_node("Screen/Content/Lines/Answers/No")
	_underline = _memory.get_node("Screen/Underline")
	_expect(_memory.phase == MEMORY.Phase.APPEARING and _shade.color.a == 1.0
		and _memory.get_node("Screen/Content").modulate.a == 0.0, "initial opaque dark screen")
	_expect(not _scene.door_available and not _player.is_gameplay_input_available()
		and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "pointer free and gameplay initially locked")
	await _check_layout()
	await _check_locked_and_answers()
	await _check_handoff()
	await _check_recovery_and_restart()
	if not _directory.is_empty():
		await _record_opening()
	if _failures == 0:
		print("PASS: Memory question, keyboard/mouse, held input, reveal, gameplay, restart and layout. GPU captures: ",
			not _directory.is_empty())
	quit(0 if _failures == 0 else 1)


func _check_layout() -> void:
	await _await_phase(MEMORY.Phase.CHOOSING)
	_expect(_question.text == "Do you remember anything?" and _yes.text == "YES" and _no.text == "NO",
		"exact script text")
	_expect(_question.get_theme_font("font") == TYPEFACE and _no.get_theme_font("font") == TYPEFACE,
		"Pixel Operator throughout")
	for output in [Vector2i(420, 280), Vector2i(480, 850), Vector2i(1200, 480), Vector2i(1920, 1080)]:
		root.size = output
		await _frames(4)
		var bounds := root.get_visible_rect()
		_expect(bounds.encloses(_question.get_global_rect()) and bounds.encloses(_no.get_global_rect())
			and bounds.encloses(_yes.get_global_rect()), "content fits %s" % output)
		_expect(absf(_underline.get_global_rect().get_center().x - _no.get_global_rect().get_center().x)
			< 1.5, "initial underline centered under NO")
		_expect(_shade.get_global_rect().size.is_equal_approx(bounds.size)
			and _question.get_viewport() == root, "opaque UI covers output viewport")
		if output in [Vector2i(420, 280), Vector2i(1920, 1080)]:
			await _capture("layout_%d" % output.x)
	root.size = Vector2i(1024, 576)
	await _frames(4)
	for preset in range(4):
		_tap(KEY_1 + preset)
		await _frames(3)
		_expect(_display.profile.preset == preset and _display.world.size.y == [240, 360, 480, 576][preset],
			"outer UI stays put at preset %d" % preset)
		await _capture("preset_%d" % preset)
	_tap(KEY_2)


func _check_locked_and_answers() -> void:
	var ray := _rig.get_node("Camera3D/InteractionRay") as InteractionRay
	var leaf := _scene.get_node("RoomPreview").room.get_node("Door/Hinge/LeafSolid") as StaticBody3D
	# Test-only interaction target proves that the real ray remains blocked until the reveal.
	var fixture := Interactable.new()
	fixture.name = "Interactable"
	fixture.interaction_label = "Test only"
	leaf.add_child(fixture)
	fixture.interacted.connect(func() -> void: _activations += 1)
	_player.position.z = -0.8
	var pose := _player.global_transform
	Input.action_press(&"move_forward")
	Input.action_press(&"recover")
	_key(KEY_E, true, _display.world)
	_tap(KEY_SHIFT, _display.world)
	_tap(KEY_SPACE, _display.world)
	_mouse_motion(Vector2(300, -70), _display.world)
	await _frames(132)
	_expect(_player.global_transform.is_equal_approx(pose) and _rig.rotation.is_zero_approx(),
		"move, sprint, jump and look blocked")
	_expect(_activations == 0 and not ray._gameplay_input_available and not _recovery.is_recovering(),
		"interaction and manual recovery blocked")
	_player.position.y = -2.0
	await _frames(36)
	_expect(is_equal_approx(_player.position.y, -2.0) and not _recovery.is_recovering(), "automatic recovery suspended")
	_player.restore_recovery_pose(_entry.global_transform)

	_tap(KEY_D)
	_tap(KEY_RIGHT)
	_expect(_memory.phase == MEMORY.Phase.CHOOSING, "D and right keep NO selected")
	# Confirmation arrives first in this batch. YES still takes precedence.
	_key(KEY_ENTER, true)
	_tap(KEY_A)
	await _frames(7)
	_expect(_memory.phase == MEMORY.Phase.REJECTING and _shade.color.a == 1.0
		and _underline.position.x < _no.position.x + _no.get_parent().get_global_rect().position.x,
		"YES rejection traverses toward YES over the opaque shade")
	_tap(KEY_SPACE)
	_click(_no)
	_tap(KEY_LEFT)
	await _await_phase(MEMORY.Phase.CHOOSING)
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await _frames(3)
	_expect(_events.is_empty() and _shade.color.a == 1.0, "ignored confirmation never queues after rejection")
	_move_pointer(_yes)
	_expect(_memory.phase == MEMORY.Phase.CHOOSING, "hover never commits an answer")
	for attempt in range(3):
		if attempt == 1:
			_tap(KEY_LEFT)
		else:
			_click(_yes)
		_expect(_memory.phase == MEMORY.Phase.REJECTING, "repeatable rejection %d" % attempt)
		await _await_phase(MEMORY.Phase.CHOOSING)
	_expect(_events.is_empty() and not _scene.door_available, "YES never advances")


func _check_handoff() -> void:
	_key(KEY_SPACE, true)
	await _await_phase(MEMORY.Phase.DISMISSING)
	_expect(_shade.color.a == 1.0 and not _scene.door_available, "text disappears before the room appears")
	_tap(KEY_ENTER)
	await _await_phase(MEMORY.Phase.REVEALING)
	await _frames(28)
	_expect(_shade.color.a > 0.2 and _shade.color.a < 0.9 and not _player.is_gameplay_input_available()
		and not _scene.door_available, "room fades while controls stay locked")
	await _await_phase(MEMORY.Phase.COMPLETE)
	if _graphical and root.has_focus():
		_expect(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "focused window captures on reveal completion")
	await _frames(24)
	_expect(_events == [true] and _scene.door_available and _player.is_on_floor(), "one availability change after full reveal")
	_expect(_player.position.distance_to(_entry.position) < 0.09
		and is_equal_approx(_player.rotation.y, _entry.rotation.y) and _rig.rotation.is_zero_approx(),
		"held movement and confirmation leave entry pose intact")
	_expect(not _recovery.is_recovering(), "held recovery does not rearm at handoff")
	Input.action_release(&"move_forward")
	Input.action_release(&"recover")
	_key(KEY_SPACE, false)
	_key(KEY_E, false, _display.world)
	await _frames(5)
	Input.action_press(&"move_forward")
	await _frames(28)
	Input.action_release(&"move_forward")
	_expect(_player.position.distance_to(_entry.position) > 0.6, "fresh movement works after reveal")
	if _graphical:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			_mouse_button(Vector2(400, 250), true, root)
			_mouse_button(Vector2(400, 250), false, root)
		_expect(_player.is_gameplay_input_available(), "gameplay is enabled")
		_tap(KEY_ESCAPE, _display.world)
		_expect(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "Escape releases the pointer")
		_mouse_button(Vector2(400, 250), true, root)
		_mouse_button(Vector2(400, 250), false, root)
		_expect(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "gameplay click recaptures")
	var pose := Transform3D(Basis.IDENTITY, Vector3(0.21, 0.06, -1.0))
	_player.restore_recovery_pose(pose)
	await _frames(12)
	_expect(_activations == 0, "stale interaction did not reach the door on reveal")
	_tap(KEY_E, _display.world)
	await _frames(4)
	_expect(_activations == 1, "fresh interaction works through the existing ray")
	_scene.get_node("RoomPreview").room.get_node("Door/Hinge/LeafSolid/Interactable").queue_free()


func _check_recovery_and_restart() -> void:
	Input.action_press(&"recover")
	await _frames(158)
	Input.action_release(&"recover")
	_expect(_player.position.distance_to(_entry.position) < 0.09 and _events == [true]
		and _memory.phase == MEMORY.Phase.COMPLETE, "ordinary recovery reuses entry without replay")
	_scene.restart_opening()
	_expect(_events == [true, false] and _memory.phase == MEMORY.Phase.APPEARING
		and _shade.color.a == 1.0 and not _player.is_gameplay_input_available(), "explicit restart locks and re-covers")
	await _await_phase(MEMORY.Phase.CHOOSING)
	_click(_no)
	await _await_phase(MEMORY.Phase.COMPLETE)
	_expect(_events == [true, false, true], "fresh mouse confirmation after explicit restart")


func _record_opening() -> void:
	_scene.restart_opening()
	for index in range(270):
		match index:
			42: _tap(KEY_A)
			51: _tap(KEY_ENTER)
			80: _click(_yes)
			119: _tap(KEY_LEFT)
			159: _click(_no)
			247: Input.action_press(&"move_forward")
			264: Input.action_release(&"move_forward")
		await _capture("sequence_%03d" % index)
	_expect(_memory.phase == MEMORY.Phase.COMPLETE, "recording reaches gameplay")


func _capture(name: String) -> void:
	if not _directory.is_empty():
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		_expect(frame.save_png(_directory.path_join(name + ".png")) == OK, "capture " + name)


func _await_phase(target: MEMORY.Phase) -> void:
	for frame in range(100):
		if _memory.phase == target:
			return
		await process_frame
	_expect(false, "reached phase %s" % MEMORY.Phase.keys()[target])


func _frames(count: int) -> void:
	for frame in range(count):
		await process_frame


func _tap(code: Key, viewport: Viewport = root) -> void:
	_key(code, true, viewport)
	_key(code, false, viewport)


func _key(code: Key, pressed: bool, viewport: Viewport = root) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	viewport.push_input(event, true)


func _click(button: Button) -> void:
	_move_pointer(button)
	var point := button.get_global_rect().get_center()
	_mouse_button(point, true, root)
	_mouse_button(point, false, root)


func _move_pointer(button: Button) -> void:
	var event := InputEventMouseMotion.new()
	event.position = button.get_global_rect().get_center()
	event.global_position = event.position
	root.push_input(event, true)


func _mouse_motion(relative: Vector2, viewport: Viewport) -> void:
	var event := InputEventMouseMotion.new()
	event.relative = relative
	event.screen_relative = relative
	viewport.push_input(event, true)


func _mouse_button(point: Vector2, pressed: bool, viewport: Viewport) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = point
	event.global_position = point
	event.pressed = pressed
	viewport.push_input(event, true)


func _expect(condition: bool, label: String) -> void:
	if not condition:
		_failures += 1
		push_error(label)
