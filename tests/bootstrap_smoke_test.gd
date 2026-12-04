extends SceneTree

const EXPECTED_TEXT := "Usually Timeless Doors\nStage 0.1 bootstrap"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var main_scene_path: String = ProjectSettings.get_setting("application/run/main_scene", "")
	if main_scene_path.is_empty():
		_fail("Project has no configured main scene.")
		return

	var main_scene := load(main_scene_path) as PackedScene
	if main_scene == null or not main_scene.can_instantiate():
		_fail("Could not instantiate the main scene at %s." % main_scene_path)
		return

	var bootstrap := main_scene.instantiate()
	root.add_child(bootstrap)

	var launch_status := bootstrap.get_node_or_null("LaunchStatus") as Label
	if not bootstrap is Control or launch_status == null:
		_fail("Expected a Control with a LaunchStatus Label in the main scene.")
		return
	if not launch_status.is_visible_in_tree() or launch_status.text != EXPECTED_TEXT:
		_fail("Expected a visible LaunchStatus Label with the Stage 0.1 launch message.")
		return

	print("PASS: Stage 0.1 bootstrap scene and launch message.")
	quit(0)


func _fail(message: String) -> void:
	push_error("Bootstrap smoke test failed: %s" % message)
	quit(1)
