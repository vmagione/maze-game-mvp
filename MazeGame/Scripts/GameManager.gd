extends Node

signal level_changed(level_num: int)
signal objectives_updated(remaining: int)

const TOTAL_LEVELS: int = 5

var current_level: int = 1
var objectives_remaining: int = 4
var _floor_positions: Array[Vector3] = []

func _ready() -> void:
	pass

func start_game() -> void:
	current_level = 1
	objectives_remaining = 4
	get_tree().change_scene_to_file("res://MazeGame/Scenes/Game.tscn")

func load_level(level_num: int) -> void:
	current_level = level_num
	objectives_remaining = 4
	emit_signal("level_changed", current_level)
	get_tree().change_scene_to_file("res://MazeGame/Scenes/Game.tscn")

func restart_level() -> void:
	get_tree().reload_current_scene()

func objective_collected() -> void:
	objectives_remaining -= 1
	emit_signal("objectives_updated", objectives_remaining)

func load_next_level() -> void:
	var next = current_level + 1
	if next > TOTAL_LEVELS:
		next = 1
	load_level(next)

func get_level_data() -> Dictionary:
	match current_level:
		1: return Level1Data.get_data()
		2: return Level2Data.get_data()
		3: return Level3Data.get_data()
		4: return Level4Data.get_data()
		5: return Level5Data.get_data()
	return Level1Data.get_data()

func set_floor_positions(positions: Array[Vector3]) -> void:
	_floor_positions = positions

func get_floor_positions() -> Array[Vector3]:
	return _floor_positions
