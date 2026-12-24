class_name DialogueBox
extends PanelContainer
## Shows a JSON dialogue: typewriter text, choices,
## translations, portraits and conditions.

signal dialogue_finished
signal line_shown(id: String)

@export var chars_per_second := 40.0
@export var advance_action := "ui_accept"
@export var language := "en"
@export var fallback_language := "en"

## Game state used by "if" and "set" in the JSON.
var variables: Dictionary = {}

var _lines: Dictionary = {}
var _current: Dictionary = {}
var _progress := 0.0
var _portrait := TextureRect.new()
var _name := Label.new()
var _text := RichTextLabel.new()
var _choices := VBoxContainer.new()

func _ready() -> void:
	var row := HBoxContainer.new()
	add_child(row)
	_portrait.custom_minimum_size = Vector2(96, 96)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(_portrait)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(box)
	_text.fit_content = true
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	for node in [_name, _text, _choices]:
		box.add_child(node)
	if _current.is_empty():
		hide()

## Loads a file and starts from the given line. Returns false on error.
func start(path: String, from := "start") -> bool:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or not data.has(from):
		push_error("DialogueBox: bad file or missing line '%s': %s" % [from, path])
		return false
	_lines = data
	show()
	_show_line(from)
	return true

func _show_line(id: String) -> void:
	if id.is_empty() or not _lines.has(id):
		if not id.is_empty():
			push_warning("DialogueBox: unknown line '%s'" % id)
		_current = {}
		hide()
		dialogue_finished.emit()
		return
	_current = _lines[id]
	var changes: Dictionary = _current.get("set", {})
	for key in changes:
		variables[key] = changes[key]
	_name.text = _translate(_current.get("name", ""))
	_text.text = _translate(_current.get("text", ""))
	var portrait: String = _current.get("portrait", "")
	_portrait.texture = load(portrait) if not portrait.is_empty() else null
	_portrait.visible = _portrait.texture != null
	_text.visible_characters = 0
	_progress = 0.0
	for child in _choices.get_children():
		_choices.remove_child(child)
		child.queue_free()
	line_shown.emit(id)

func _process(delta: float) -> void:
	if _current.is_empty() or _text.visible_characters == -1:
		return
	_progress += delta * chars_per_second
	_text.visible_characters = int(_progress)
	if _progress >= _text.get_total_character_count():
		_reveal()

func _reveal() -> void:
	_text.visible_characters = -1
	for choice in _current.get("choices", []):
		if not _check(str(choice.get("if", ""))):
			continue
		var button := Button.new()
		button.text = _translate(choice.get("text", "..."))
		button.pressed.connect(_show_line.bind(str(choice.get("next", ""))))
		_choices.add_child(button)
	if _choices.get_child_count() > 0:
		_choices.get_child(0).grab_focus()

## A value is either a string or {"en": "...", "ru": "..."}.
func _translate(value: Variant) -> String:
	if value is Dictionary:
		return str(value.get(language, value.get(fallback_language, "")))
	return str(value)

## Evaluates a condition such as "gold >= 10". Empty means true.
func _check(condition: String) -> bool:
	if condition.is_empty():
		return true
	var expression := Expression.new()
	if expression.parse(condition, PackedStringArray(variables.keys())) != OK:
		push_warning("DialogueBox: bad condition '%s'" % condition)
		return false
	var result: Variant = expression.execute(variables.values(), null, false)
	if expression.has_execute_failed():
		push_warning("DialogueBox: cannot evaluate '%s'" % condition)
		return false
	return bool(result)

## Finishes typing, or goes to the next line if there are no choices.
func advance() -> void:
	if _current.is_empty():
		return
	if _text.visible_characters != -1:
		_reveal()
	elif _choices.get_child_count() == 0:
		_show_line(str(_current.get("next", "")))

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(advance_action):
		get_viewport().set_input_as_handled()
		advance()
