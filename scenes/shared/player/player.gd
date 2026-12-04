extends CharacterBody3D

const PITCH_LIMIT := deg_to_rad(89.0)

@export_range(0.1, 12.0, 0.1, "or_greater", "suffix:m/s") var walking_speed := 3.5
@export_range(0.1, 60.0, 0.1, "or_greater", "suffix:m/s²") var acceleration := 18.0
@export_range(0.1, 60.0, 0.1, "or_greater", "suffix:m/s²") var deceleration := 22.0
@export_range(0.01, 1.0, 0.01, "suffix:°/px") var mouse_sensitivity := 0.12
@export_range(30.0, 120.0, 1.0, "suffix:°") var camera_fov := 75.0:
	set(value):
		camera_fov = value
		if is_instance_valid(_camera):
			_camera.fov = value

@onready var _camera_rig: Node3D = $CameraRig
@onready var _camera: Camera3D = $CameraRig/Camera3D
@onready var _interaction_ray: InteractionRay = $CameraRig/Camera3D/InteractionRay


func _ready() -> void:
	_camera.fov = camera_fov
	_interaction_ray.add_exception(self)
	get_window().focus_exited.connect(_release_mouse)
	_capture_mouse()


func _exit_tree() -> void:
	_release_mouse()


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event.is_action_pressed(&"ui_cancel"):
			_release_mouse()
		elif event is InputEventMouseMotion:
			_apply_mouse_look(event.screen_relative)
		else:
			return
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_capture_mouse()
	else:
		return
	get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_backward")
	var heading := global_rotation.y + _camera_rig.rotation.y
	var direction := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, heading)
	var target := Vector2(direction.x, direction.z) * walking_speed
	var horizontal := Vector2(velocity.x, velocity.z)
	var rate := deceleration if input.is_zero_approx() else acceleration
	horizontal = horizontal.move_toward(target, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.y

	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	_interaction_ray.set_gameplay_input_available(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)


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
	_interaction_ray.set_gameplay_input_available(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)


func _release_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_interaction_ray.set_gameplay_input_available(false)
