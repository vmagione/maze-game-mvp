class_name HUD
extends CanvasLayer

@onready var _level_label: Label = $MarginContainer/VBox/LevelLabel
@onready var _obj_label: Label = $MarginContainer/VBox/ObjLabel

func _refresh() -> void:
	_level_label.text = "LEVEL %d" % GameManager.current_level
	_obj_label.text = "OBJECTIVES: %d" % GameManager.objectives_remaining

func _on_objectives_updated(remaining: int) -> void:
	_obj_label.text = "OBJECTIVES: %d" % remaining

func _on_level_changed(level_num: int) -> void:
	_level_label.text = "LEVEL %d" % level_num
