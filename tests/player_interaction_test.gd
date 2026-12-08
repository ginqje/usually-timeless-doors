extends SceneTree

const TEST_SCENE := preload("res://scenes/development/interaction_test.tscn")
const PLAYER_SCRIPT := preload("res://scenes/shared/player/player.gd")

var _failures := 0
var _activations := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var level := TEST_SCENE.instantiate()
	root.add_child(level)

	var player := level.get_node("Player") as PLAYER_SCRIPT
	var ray := player.get_node("CameraRig/Camera3D/InteractionRay") as InteractionRay
	var prompt := level.get_node("InteractionIndicator/Prompt") as Label
	var color_block := level.get_node("ColorBlock/Interactable") as Interactable
	color_block.interacted.connect(func() -> void: _activations += 1)
	level.get_node("DisabledBlock/Interactable").interacted.connect(
		func() -> void: _activations += 1
	)
	level.get_node("ObstructedBlock/Interactable").interacted.connect(
		func() -> void: _activations += 1
	)

	await _wait_physics_ticks(20)
	player.set_physics_process(false)
	# The headless display driver never reports an OS pointer as captured.
	ray.set_gameplay_input_available(true)

	await _check_target_and_input(player, ray, prompt, color_block)
	await _check_obstructions_and_bindings(level, player, prompt)
	await _check_narrow_passage(player)

	if _failures == 0:
		print("PASS: Interaction range, occlusion, input, prompt state, and narrow passage.")
	quit(0 if _failures == 0 else 1)


func _check_target_and_input(
	player: PLAYER_SCRIPT, ray: InteractionRay, prompt: Label, color_block: Interactable
) -> void:
	_place_player(player, -4.5, 3.2)
	await _wait_physics_ticks(2)
	_expect_hidden(prompt, "The default range excludes the distant block.")
	await _press_interact()
	_expect(_activations == 0, "The distant block cannot be activated.")

	ray.interaction_distance = 3.0
	await _wait_physics_ticks(2)
	_expect_prompt(prompt, "[E] Change color")
	ray.interaction_distance = 2.5
	_place_player(player, -4.5, 2.3)
	await _wait_physics_ticks(2)
	_expect_prompt(prompt, "[E] Change color")

	_send_interact(true)
	await _wait_physics_ticks(2)
	_send_interact(true, true)
	await _wait_physics_ticks(2)
	_send_interact(false)
	await _wait_physics_ticks(2)
	_expect(_activations == 1, "One E press activates once across key echo and release.")
	await _press_interact()
	_expect(_activations == 2, "A separate E press activates again.")

	_send_interact(true)
	player._release_mouse()
	_expect_hidden(prompt, "Releasing the mouse clears the prompt immediately.")
	await _wait_physics_ticks(2)
	_send_interact(false)
	await _press_interact()
	_expect(_activations == 2, "Released input cancels queued presses and rejects new ones.")
	ray.set_gameplay_input_available(true)
	await _wait_physics_ticks(2)
	_expect_prompt(prompt, "[E] Change color")

	color_block.enabled = false
	await _wait_physics_ticks(2)
	_expect_hidden(prompt, "Disabling the current target clears the prompt.")
	color_block.enabled = true
	await _wait_physics_ticks(2)
	_expect_prompt(prompt, "[E] Change color")
	color_block.queue_free()
	await _wait_physics_ticks(2)
	_expect_hidden(prompt, "Freeing the current target clears the prompt.")


func _check_obstructions_and_bindings(level: Node, player: PLAYER_SCRIPT, prompt: Label) -> void:
	_place_player(player, 1.5, 2.0)
	await _wait_physics_ticks(2)
	_expect_hidden(prompt, "An object authored as disabled has no prompt.")
	await _press_interact()
	_expect(_activations == 2, "A disabled object cannot be activated.")

	_place_player(player, 4.5, 2.0)
	await _wait_physics_ticks(2)
	_expect_hidden(prompt, "The solid obstruction hides the prompt for the block behind it.")
	await _press_interact()
	_expect(_activations == 2, "A solid obstruction prevents activation.")

	_place_player(player, 4.5, -2.0)
	var rig := player.get_node("CameraRig") as Node3D
	rig.rotation.y = PI
	await _wait_physics_ticks(2)
	_expect_prompt(prompt, "[E] Change hidden block color")
	await _press_interact()
	_expect(_activations == 3, "The obstructed object works when approached from its open side.")

	var action := InteractionRay.INTERACT_ACTION
	var original_bindings := InputMap.action_get_events(action)
	InputMap.action_erase_events(action)
	var replacement := InputEventKey.new()
	replacement.keycode = KEY_F
	InputMap.action_add_event(action, replacement)

	rig.rotation.y = 0.0
	_place_player(player, -1.5, 2.0)
	await _wait_physics_ticks(2)
	_expect_prompt(prompt, "[F] Toggle state")
	var state := level.get_node("StateBlock/Label3D") as Label3D
	await _press_interact()
	_expect(state.text == "STATE: OFF", "The old binding no longer activates the object.")
	await _press_interact(KEY_F)
	_expect(state.text == "STATE: ON", "The new binding activates the state fixture.")

	InputMap.action_erase_events(action)
	for binding in original_bindings:
		InputMap.action_add_event(action, binding)
	rig.rotation.y = PI
	await _wait_physics_ticks(2)
	_expect_hidden(prompt, "Looking away clears the prompt.")
	rig.rotation.y = 0.0


func _check_narrow_passage(player: PLAYER_SCRIPT) -> void:
	_place_player(player, 0.12, -2.5)
	player.set_physics_process(true)
	var walk := InputEventKey.new()
	walk.physical_keycode = KEY_W
	walk.pressed = true
	Input.parse_input_event(walk)
	Input.flush_buffered_events()
	await _wait_physics_ticks(110)
	_expect(
		player.position.z < -7.8 and is_equal_approx(player.position.x, 0.12)
		and player.is_on_floor(),
		"The player traverses the 0.96 m passage off-center without losing floor contact."
	)
	walk = walk.duplicate() as InputEventKey
	walk.pressed = false
	Input.parse_input_event(walk)
	Input.flush_buffered_events()


func _place_player(player: PLAYER_SCRIPT, x: float, z: float) -> void:
	player.position = Vector3(x, 0.05, z)
	player.reset_physics_interpolation()


func _press_interact(key: Key = KEY_E) -> void:
	_send_interact(true, false, key)
	await _wait_physics_ticks(2)
	_send_interact(false, false, key)
	await _wait_physics_ticks(2)


func _send_interact(pressed: bool, echo := false, key: Key = KEY_E) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = pressed
	event.echo = echo
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _wait_physics_ticks(count: int) -> void:
	for _tick in range(count):
		await physics_frame


func _expect_prompt(prompt: Label, expected: String) -> void:
	_expect(prompt.visible and prompt.text == expected, "Expected prompt %s." % expected)


func _expect_hidden(prompt: Label, description: String) -> void:
	_expect(not prompt.visible and prompt.text.is_empty(), description)


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures += 1
		push_error(description)
