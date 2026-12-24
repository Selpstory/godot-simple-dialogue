# Simple Dialogue (Godot 4)

Dialogues from JSON: typewriter effect, choices, translations, portraits, conditions.

![Demo](demo.gif)

## Install
Copy `addons/simple_dialogue` into your project, then enable it in Project Settings → Plugins.
Or open this folder as a project and press F5 to see the demo.

## Use
```gdscript
var box := DialogueBox.new()
add_child(box)
box.dialogue_finished.connect(func(): print("done"))
box.start("res://demo/dialogue.json")
```

## Format
Each key is a line id; `start` is the first one.
Fields: `name`, `text`, `next`, `portrait` (image path), `set` (variables to change), `choices` (list of `text`, `next`, optional `if`). No `next` ends the dialogue.

- Translations: `"text": {"en": "Hi", "ru": "Привет"}`, then `box.language = "ru"`.
- Conditions: `box.variables = {"gold": 15}` and `"if": "gold >= 10"`.
- Use dialogue files you trust: conditions are evaluated as Godot expressions.

When exporting a game, add `*.json` to the non-resource export filter.

## License
MIT
