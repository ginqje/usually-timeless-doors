extends CanvasLayer

@onready var _prompt: Label = $Prompt


func set_prompt(label: String) -> void:
	_prompt.visible = not label.is_empty()
	var binding := _key_label() if _prompt.visible else ""
	_prompt.text = "[%s] %s" % [binding, label] if not binding.is_empty() else label


func _key_label() -> String:
	for event in InputMap.action_get_events(InteractionRay.INTERACT_ACTION):
		if event is InputEventKey:
			if event.key_label != KEY_NONE:
				return event.as_text_key_label()
			if event.keycode != KEY_NONE:
				return event.as_text_keycode()
			return event.as_text_physical_keycode()
	return ""
