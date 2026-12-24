extends Control

func _ready() -> void:
	var box := DialogueBox.new()
	add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	box.language = "ru"
	box.variables = {"gold": 15}
	box.start("res://demo/dialogue.json")
