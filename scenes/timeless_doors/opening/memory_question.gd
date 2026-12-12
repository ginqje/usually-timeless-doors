extends CanvasLayer

signal finished

enum Phase { APPEARING, CHOOSING, REJECTING, DISMISSING, REVEALING, COMPLETE }

const APPEAR_SECONDS := 0.50
const REJECT_SECONDS := 0.34
const DISMISS_SECONDS := 0.38
const REVEAL_SECONDS := 1.00
const SELECTED := Color("#EEEEEE")
const UNSELECTED := Color("#777777")
const HOVER := Color("#AAAAAA")
const YES_KEYS := [KEY_A, KEY_LEFT]
const NO_KEYS := [KEY_D, KEY_RIGHT]
const CONFIRM_KEYS := [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]

var phase := Phase.APPEARING
var _elapsed := 0.0
var _confirmation_queued := false
var _held_keys: Dictionary[Key, bool] = {}
var _yes_hovered := false

@onready var _screen: Control = $Screen
@onready var _shade: ColorRect = $Screen/Shade
@onready var _content: CenterContainer = $Screen/Content
@onready var _lines: VBoxContainer = $Screen/Content/Lines
@onready var _question: Label = $Screen/Content/Lines/Question
@onready var _answers: HBoxContainer = $Screen/Content/Lines/Answers
@onready var _yes: Button = $Screen/Content/Lines/Answers/Yes
@onready var _no: Button = $Screen/Content/Lines/Answers/No
@onready var _underline: ColorRect = $Screen/Underline


func _ready() -> void:
	_screen.resized.connect(_resize_content)
	_lines.item_rect_changed.connect(_update_selection)
	_yes.item_rect_changed.connect(_update_selection)
	_no.item_rect_changed.connect(_update_selection)
	get_window().focus_exited.connect(_clear_held_keys)
	_yes.button_down.connect(_attempt_yes)
	_no.button_down.connect(_queue_no)
	_yes.mouse_entered.connect(_set_yes_hover.bind(true))
	_yes.mouse_exited.connect(_set_yes_hover.bind(false))
	_resize_content()
	restart()


func restart() -> void:
	set_process(true)
	_screen.show()
	_shade.color.a = 1.0
	_content.modulate.a = 0.0
	_underline.color.a = 0.0
	_confirmation_queued = false
	_held_keys.clear()
	for key: Key in YES_KEYS + NO_KEYS + CONFIRM_KEYS:
		if Input.is_key_pressed(key):
			_held_keys[key] = true
	_enter_phase(Phase.APPEARING)


func _input(event: InputEvent) -> void:
	if phase == Phase.COMPLETE or not event is InputEventKey:
		return
	var key: Key = event.keycode
	if key not in YES_KEYS and key not in NO_KEYS and key not in CONFIRM_KEYS:
		return
	get_viewport().set_input_as_handled()
	if not event.pressed:
		_held_keys.erase(key)
		return
	if event.echo or _held_keys.has(key):
		return
	_held_keys[key] = true
	if key in YES_KEYS:
		_attempt_yes()
	elif key in NO_KEYS and phase == Phase.CHOOSING:
		_update_selection()
	elif key in CONFIRM_KEYS:
		_queue_no()


func _process(delta: float) -> void:
	_elapsed += delta
	match phase:
		Phase.APPEARING:
			_set_text_opacity(smoothstep(0.0, APPEAR_SECONDS, _elapsed))
			if _elapsed >= APPEAR_SECONDS:
				_enter_phase(Phase.CHOOSING)
		Phase.CHOOSING:
			if _confirmation_queued:
				_enter_phase(Phase.DISMISSING)
		Phase.REJECTING:
			_update_selection()
			if _elapsed >= REJECT_SECONDS:
				_enter_phase(Phase.CHOOSING)
		Phase.DISMISSING:
			_set_text_opacity(1.0 - smoothstep(0.0, DISMISS_SECONDS, _elapsed))
			if _elapsed >= DISMISS_SECONDS:
				_enter_phase(Phase.REVEALING)
		Phase.REVEALING:
			_shade.color.a = 1.0 - smoothstep(0.0, REVEAL_SECONDS, _elapsed)
			if _elapsed >= REVEAL_SECONDS:
				_enter_phase(Phase.COMPLETE)
				_screen.hide()
				set_process(false)
				finished.emit()


func _enter_phase(next: Phase) -> void:
	phase = next
	_elapsed = 0.0
	_confirmation_queued = false
	var accepts_pointer := phase == Phase.CHOOSING or phase == Phase.REJECTING
	_yes.mouse_filter = Control.MOUSE_FILTER_STOP if accepts_pointer else Control.MOUSE_FILTER_IGNORE
	_no.mouse_filter = _yes.mouse_filter
	_update_selection()


func _attempt_yes() -> void:
	if phase == Phase.CHOOSING:
		_enter_phase(Phase.REJECTING)


func _queue_no() -> void:
	# Resolve once per frame. A YES attempt in this same input batch cancels it.
	if phase == Phase.CHOOSING:
		_confirmation_queued = true


func _clear_held_keys() -> void:
	_held_keys.clear()
	_confirmation_queued = false


func _set_yes_hover(hovered: bool) -> void:
	_yes_hovered = hovered
	_update_selection()


func _set_text_opacity(alpha: float) -> void:
	_content.modulate.a = alpha
	_underline.color.a = alpha


func _resize_content() -> void:
	var unit := clampf(minf(_screen.size.x / 720.0, _screen.size.y / 460.0), 0.46, 1.55)
	_lines.add_theme_constant_override("separation", roundi(18 * unit))
	_answers.add_theme_constant_override("separation", roundi(32 * unit))
	_question.add_theme_font_size_override("font_size", roundi(37 * unit))
	for button in [_yes, _no]:
		button.add_theme_font_size_override("font_size", roundi(27 * unit))
		button.custom_minimum_size = Vector2(80, 38) * unit
	_underline.size = Vector2(24, 2) * unit
	_update_selection()


func _update_selection() -> void:
	var toward_yes := 0.0
	if phase == Phase.REJECTING:
		if _elapsed < 0.10:
			toward_yes = smoothstep(0.0, 0.10, _elapsed)
		elif _elapsed < 0.16:
			toward_yes = 1.0 + 0.05 * smoothstep(0.10, 0.16, _elapsed)
		else:
			toward_yes = 1.05 * (1.0 - smoothstep(0.16, REJECT_SECONDS, _elapsed))
	var yes_color := HOVER if _yes_hovered else UNSELECTED
	_set_face_color(_yes, yes_color.lerp(SELECTED, clampf(toward_yes, 0.0, 1.0)))
	_set_face_color(_no, SELECTED.lerp(UNSELECTED, clampf(toward_yes, 0.0, 1.0)))
	var no_rect := _no.get_global_rect()
	var yes_rect := _yes.get_global_rect()
	var center := no_rect.get_center().lerp(yes_rect.get_center(), toward_yes)
	_underline.position = (Vector2(center.x - _underline.size.x * 0.5, no_rect.end.y - 2.0)).round()


func _set_face_color(button: Button, color: Color) -> void:
	for state in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color"]:
		button.add_theme_color_override(state, color)
