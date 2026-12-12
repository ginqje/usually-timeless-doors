extends CharacterBody3D

const SPRINT := &"sprint"
const JUMP := &"jump"
const MOVEMENT := [&"move_left", &"move_right", &"move_forward", &"move_backward"]
const PITCH_LIMIT := deg_to_rad(89.0)

@export_range(0.1, 12.0, 0.1, "or_greater", "suffix:m/s") var walking_speed := 3.5
@export_range(0.1, 18.0, 0.1, "or_greater", "suffix:m/s") var sprint_speed := 5.5
@export_range(0.1, 2.0, 0.05, "or_greater", "suffix:m") var jump_height := 0.8
@export_range(0.0, 1.0, 0.05) var air_control := 0.35
@export_range(0.0, 70.0, 1.0, "suffix:°") var walkable_slope_degrees := 45.0:
	set(value):
		walkable_slope_degrees = value
		floor_max_angle = deg_to_rad(value)
@export_range(0.1, 60.0, 0.1, "or_greater", "suffix:m/s²") var acceleration := 18.0
@export_range(0.1, 60.0, 0.1, "or_greater", "suffix:m/s²") var deceleration := 22.0
@export_range(0.01, 1.0, 0.01, "suffix:°/px") var mouse_sensitivity := 0.12
@export_range(30.0, 120.0, 1.0, "suffix:°") var camera_fov := 75.0:
	set(value):
		camera_fov = value
		if is_instance_valid(_camera):
			_camera.fov = value

var _recovery_locked := false
var _narrative_locked := false
var _held_on_narrative_exit: Array[StringName] = []
var _sprint_bindings: Dictionary[int, bool] = {}
var _jump_requested := false

@onready var _capsule: CollisionShape3D = $CollisionShape3D
@onready var _camera_rig: Node3D = $CameraRig
@onready var _camera: Camera3D = $CameraRig/Camera3D
@onready var _interaction_ray: InteractionRay = $CameraRig/Camera3D/InteractionRay


func _ready() -> void:
	floor_max_angle = deg_to_rad(walkable_slope_degrees)
	_camera.fov = camera_fov
	_interaction_ray.add_exception(self)
	get_window().focus_exited.connect(_release_mouse)
	if _narrative_locked:
		_release_mouse()
	else:
		_capture_mouse()


func _exit_tree() -> void:
	_release_mouse()


func _input(event: InputEvent) -> void:
	if _narrative_locked or event.is_echo():
		return
	for index in range(_held_on_narrative_exit.size() - 1, -1, -1):
		var action := _held_on_narrative_exit[index]
		if event.is_action_released(action) and not Input.is_action_pressed(action):
			_held_on_narrative_exit.remove_at(index)
	if event.is_action_pressed(JUMP) and is_gameplay_input_available():
		_jump_requested = true
	if not event.is_action(SPRINT):
		return
	var bindings := InputMap.action_get_events(SPRINT)
	for index in range(bindings.size()):
		var binding := bindings[index]
		if not binding.is_match(event, false):
			continue
		# Godot action matching treats both Shift locations alike.
		if binding is InputEventKey and event is InputEventKey:
			if (binding.location != KEY_LOCATION_UNSPECIFIED
					and event.location != KEY_LOCATION_UNSPECIFIED
					and binding.location != event.location):
				continue
		if event.is_pressed():
			_sprint_bindings[index] = true
		else:
			_sprint_bindings.erase(index)


func _unhandled_input(event: InputEvent) -> void:
	if _narrative_locked:
		return
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event.is_action_pressed(&"ui_cancel"):
			_release_mouse()
		elif not _recovery_locked and event is InputEventMouseMotion:
			_apply_mouse_look(event.screen_relative)
		else:
			return
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_capture_mouse()
	else:
		return
	get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if _recovery_locked or _narrative_locked:
		return

	var grounded := is_on_floor()
	for index in range(_held_on_narrative_exit.size() - 1, -1, -1):
		if not Input.is_action_pressed(_held_on_narrative_exit[index]):
			_held_on_narrative_exit.remove_at(index)
	var input := Vector2.ZERO
	if _held_on_narrative_exit.is_empty():
		input = Input.get_vector(MOVEMENT[0], MOVEMENT[1], MOVEMENT[2], MOVEMENT[3])
	var heading := global_rotation.y + _camera_rig.rotation.y
	var direction := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, heading)
	var speed := sprint_speed if not _sprint_bindings.is_empty() else walking_speed
	var target := Vector2(direction.x, direction.z) * speed
	var horizontal := Vector2(velocity.x, velocity.z)
	var slowing := input.is_zero_approx() or horizontal.dot(target) > target.length_squared()
	var rate := deceleration if slowing else acceleration
	if not grounded:
		rate *= 0.0 if input.is_zero_approx() else air_control
	horizontal = horizontal.move_toward(target, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.y

	var gravity := get_gravity()
	if grounded and _jump_requested:
		velocity.y = sqrt(2.0 * maxf(0.0, -gravity.y) * jump_height)
	elif not grounded:
		velocity += gravity * delta
	_jump_requested = false
	move_and_slide()
	_interaction_ray.set_gameplay_input_available(is_gameplay_input_available())


func is_gameplay_input_available() -> bool:
	return not _recovery_locked and not _narrative_locked and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED


func set_narrative_locked(locked: bool) -> void:
	if _narrative_locked == locked:
		return
	_narrative_locked = locked
	if not is_node_ready():
		return
	if locked:
		_held_on_narrative_exit.clear()
		velocity = Vector3.ZERO
		_release_mouse()
		return
	for action: StringName in MOVEMENT:
		if Input.is_action_pressed(action) and action not in _held_on_narrative_exit:
			_held_on_narrative_exit.append(action)
	if get_window().has_focus():
		_capture_mouse()


func set_recovery_locked(locked: bool) -> void:
	_recovery_locked = locked
	if locked:
		_jump_requested = false
		velocity = Vector3.ZERO
	_interaction_ray.set_gameplay_input_available(is_gameplay_input_available())


func recovery_pose_is_clear(pose: Transform3D) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _capsule.shape
	query.transform = pose * _capsule.transform
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	var space := get_world_3d().direct_space_state
	if not space.intersect_shape(query, 1).is_empty():
		return false
	var support := PhysicsRayQueryParameters3D.create(
		pose.origin, pose.origin + Vector3.DOWN * 0.25, collision_mask, [get_rid()]
	)
	var hit := space.intersect_ray(support)
	return not hit.is_empty() and Vector3(hit.normal).angle_to(Vector3.UP) <= floor_max_angle


func restore_recovery_pose(pose: Transform3D) -> void:
	global_transform = pose
	_camera_rig.rotation = Vector3.ZERO
	velocity = Vector3.ZERO
	apply_floor_snap()
	reset_physics_interpolation()


func _apply_mouse_look(mouse_delta: Vector2) -> void:
	var radians_per_pixel := deg_to_rad(mouse_sensitivity)
	_camera_rig.rotation.y = wrapf(
		_camera_rig.rotation.y - mouse_delta.x * radians_per_pixel, -PI, PI
	)
	_camera_rig.rotation.x = clampf(
		_camera_rig.rotation.x - mouse_delta.y * radians_per_pixel, -PITCH_LIMIT, PITCH_LIMIT
	)


func _capture_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_interaction_ray.set_gameplay_input_available(is_gameplay_input_available())


func _release_mouse() -> void:
	_jump_requested = false
	_sprint_bindings.clear()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_interaction_ray.set_gameplay_input_available(false)
