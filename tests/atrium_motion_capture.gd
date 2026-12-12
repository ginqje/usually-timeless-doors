extends SceneTree

# Graphical diagnostic. Supply an existing output directory after --.
const LAB := preload("res://scenes/development/artistic_prototype.tscn")
const CASES := ["native", "360p", "no_quantization", "no_fog", "no_shadows", "near_02"]
const FRAMES := 32


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not DirAccess.dir_exists_absolute(args[0]) or DisplayServer.get_name() == "headless":
		push_error("Run graphically and supply an existing absolute capture directory after --.")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	var lab := LAB.instantiate()
	root.add_child(lab)
	var display := lab.get_node("Display") as RetroDisplay
	var camera := Camera3D.new()
	display.world.add_child(camera)
	camera.current = true
	camera.far = 110.0
	lab.get_node("Indicator").hide()
	var sun := display.world.get_node("Sun") as DirectionalLight3D
	for variant in CASES:
		display.profile.preset = RetroProfile.Preset.MEDIUM_360 if variant == "360p" else RetroProfile.Preset.NATIVE
		display.profile.quantization = variant != "no_quantization"
		display.profile.distance_fog = variant != "no_fog"
		sun.shadow_enabled = variant != "no_shadows"
		camera.near = 0.2 if variant == "near_02" else 0.05
		display.refresh()
		for frame in range(FRAMES):
			var t := float(frame) / (FRAMES - 1)
			camera.position = Vector3(0.5 + t * 0.75, 1.65, -6.3 - t * 1.75)
			camera.look_at(Vector3(2.3, 1.6, -7.25))
			camera.reset_physics_interpolation()
			await RenderingServer.frame_post_draw
			var target := args[0].path_join("%s_%03d.png" % [variant, frame])
			if root.get_texture().get_image().save_png(target) != OK:
				push_error(target)
				quit(1)
				return
	quit()
