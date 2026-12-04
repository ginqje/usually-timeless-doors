extends SceneTree

const MOVEMENT_TEST := preload("res://scenes/development/movement_test.tscn")
const PLAYER_SCRIPT := preload("res://scenes/shared/player/player.gd")

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var level := MOVEMENT_TEST.instantiate()
	root.add_child(level)
	var player := level.get_node_or_null("Player") as PLAYER_SCRIPT
	if player == null:
		push_error("Expected the movement test scene to contain the reusable Player.")
		quit(1)
		return

	_check_camera(player)
	await _check_movement(player)
	await _check_corner_and_camera(player)
	if _failures == 0:
		print("PASS: Player setup, movement, floor, wall sliding, corner and camera clearance.")
	quit(0 if _failures == 0 else 1)


func _check_camera(player: PLAYER_SCRIPT) -> void:
	var rig := player.get_node("CameraRig") as Node3D
	var camera := rig.get_node("Camera3D") as Camera3D
	var capsule := (player.get_node("CollisionShape3D") as CollisionShape3D).shape
	_expect(capsule is CapsuleShape3D, "The player has a capsule collider.")
	_expect(camera.is_current(), "The player's camera is active.")
	_expect(is_equal_approx(rig.position.y, 1.65), "The camera is at the intended eye height.")
	_expect(is_equal_approx(camera.fov, 75.0), "The initial vertical FOV is 75 degrees.")
	_expect(camera.keep_aspect == Camera3D.KEEP_HEIGHT, "The camera keeps vertical FOV.")
	_expect(is_equal_approx(player.walking_speed, 3.5), "Default walking speed is 3.5 m/s.")
	_expect(is_equal_approx(player.acceleration, 18.0), "Default acceleration is 18 m/s².")
	_expect(is_equal_approx(player.deceleration, 22.0), "Default deceleration is 22 m/s².")
	_expect(is_equal_approx(player.mouse_sensitivity, 0.12), "Default sensitivity is 0.12°/px.")

	player.camera_fov = 68.0
	_expect(is_equal_approx(camera.fov, 68.0), "Changing the exported FOV updates the camera.")
	player.mouse_sensitivity = 0.2
	player._apply_mouse_look(Vector2(10.0, -10000.0))
	_expect(is_equal_approx(rig.rotation_degrees.y, -2.0), "Yaw uses the exported sensitivity.")
	_expect(is_equal_approx(rig.rotation_degrees.x, 89.0), "Upward pitch stops at 89 degrees.")
	player._apply_mouse_look(Vector2(-10.0, 10000.0))
	_expect(is_equal_approx(rig.rotation_degrees.x, -89.0), "Downward pitch stops at -89 degrees.")


func _check_movement(player: PLAYER_SCRIPT) -> void:
	player.walking_speed = 4.2
	player.acceleration = 12.0
	player.deceleration = 16.0
	var physics_delta := 1.0 / Engine.physics_ticks_per_second

	await _wait_physics_ticks(25)
	_expect(player.is_on_floor(), "Gravity brings the player onto the test floor.")
	_expect(absf(player.position.y) < 0.01, "Player feet rest on the test floor.")

	_set_key(KEY_W, true)
	await _wait_physics_ticks(1)
	_expect(
		is_equal_approx(player.velocity.z, -player.acceleration * physics_delta),
		"Forward motion uses the exported acceleration."
	)
	await _wait_physics_ticks(30)
	_expect(
		is_equal_approx(_horizontal_speed(player), player.walking_speed),
		"Forward speed reaches the configured walking speed, even with the camera tilted."
	)

	_set_key(KEY_D, true)
	await _wait_physics_ticks(30)
	_expect(
		is_equal_approx(_horizontal_speed(player), player.walking_speed)
		and is_equal_approx(player.velocity.x, -player.velocity.z),
		"Diagonal movement is normalized and moves equally along both axes."
	)

	_set_key(KEY_W, false)
	_set_key(KEY_D, false)
	await _wait_physics_ticks(1)
	var braking_speed := player.walking_speed - player.deceleration * physics_delta
	_expect(
		is_equal_approx(_horizontal_speed(player), braking_speed),
		"Releasing movement input uses the exported deceleration."
	)
	await _wait_physics_ticks(20)
	_expect(is_zero_approx(_horizontal_speed(player)), "The player brakes to a complete stop.")

	_set_key(KEY_A, true)
	await _wait_physics_ticks(1)
	_expect(player.velocity.x < 0.0, "A moves the player left.")
	_set_key(KEY_A, false)
	await _wait_physics_ticks(1)

	player.position = Vector3(0.0, 0.05, 12.5)
	player.reset_physics_interpolation()
	_set_key(KEY_S, true)
	await _wait_physics_ticks(65)
	_expect(
		player.is_on_wall() and player.position.z > 13.0 and player.position.z < 13.5,
		"The south wall stops the player capsule."
	)
	_set_key(KEY_S, false)


func _check_corner_and_camera(player: PLAYER_SCRIPT) -> void:
	player.camera_fov = 75.0
	player.position = Vector3(11.25, 0.05, 10.0)
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	_set_key(KEY_D, true)
	_set_key(KEY_S, true)
	await _wait_physics_ticks(42)
	_expect(
		player.is_on_wall() and player.position.x < 11.5 and player.position.z > 11.35,
		"The player slides along the east wall while pressing diagonally into it."
	)
	await _wait_physics_ticks(60)
	_expect(
		player.is_on_floor() and player.position.x > 11.4 and player.position.x < 11.5
		and player.position.z > 13.4 and player.position.z < 13.5,
		"The two walls stop the capsule in the corner while it stays grounded."
	)
	_set_key(KEY_D, false)
	_set_key(KEY_S, false)

	var rig := player.get_node("CameraRig") as Node3D
	rig.rotation_degrees = Vector3(0.0, -135.0, 0.0)
	var camera := rig.get_node("Camera3D") as Camera3D
	var view_size := player.get_viewport().get_visible_rect().size
	for point in [Vector2.ZERO, Vector2(view_size.x, 0.0), view_size, Vector2(0.0, view_size.y)]:
		var near_corner := camera.project_position(point, camera.near)
		_expect(
			near_corner.x < 11.8 and near_corner.z < 13.8,
			"The camera near plane stays on the playable side of the corner walls."
		)


func _set_key(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _wait_physics_ticks(count: int) -> void:
	for _tick in range(count):
		await physics_frame


func _horizontal_speed(player: PLAYER_SCRIPT) -> float:
	return Vector2(player.velocity.x, player.velocity.z).length()


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures += 1
		push_error(description)
