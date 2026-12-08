extends CanvasLayer

@onready var _shade: ColorRect = $Shade
@onready var _hint: Label = $Hint


func set_fade(opacity: float) -> void:
	_shade.color.a = opacity


func set_hold(progress: float) -> void:
	_hint.visible = progress > 0.0
	if not _hint.visible:
		return
	var prompts := InputMap.action_get_events(EnvironmentRecovery.RECOVER_ACTION)
	var binding := prompts[0].as_text() if not prompts.is_empty() else "Recover"
	_hint.text = "Hold %s to recover   %d%%" % [binding, floori(progress * 100.0)]
