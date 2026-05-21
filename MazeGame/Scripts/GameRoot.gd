extends Node3D

@onready var _nav_region: NavigationRegion3D = $NavRegion
@onready var _entities: Node3D = $Entities
@onready var _player: CharacterBody3D = $Entities/Player
@onready var _hud: CanvasLayer = $HUD
@onready var _level_complete: CanvasLayer = $LevelComplete

const CHASER_SCENE := preload("res://MazeGame/Scenes/ChaserEnemy.tscn")
const MEMORY_SCENE := preload("res://MazeGame/Scenes/MemoryEnemy.tscn")
const OBJECTIVE_SCENE := preload("res://MazeGame/Scenes/Objective.tscn")

var _maze_builder: MazeBuilder
var _level_data: Dictionary

func _ready() -> void:
	_level_data = GameManager.get_level_data()

	_maze_builder = MazeBuilder.new()
	add_child(_maze_builder)
	_maze_builder.build(_level_data["grid"], _nav_region)

	GameManager.set_floor_positions(_maze_builder.get_floor_positions())
	GameManager.objectives_remaining = _level_data["objective_spawns"].size()

	GameManager.objectives_updated.connect(_hud._on_objectives_updated)
	GameManager.objectives_updated.connect(_on_objectives_updated)
	GameManager.level_changed.connect(_hud._on_level_changed)
	_hud._refresh()
	_level_complete.visible = false

	var spawn := _level_data["player_spawn"] as Vector2i
	_player.global_position = _maze_builder.grid_to_world(spawn.x, spawn.y) + Vector3(0.0, 0.5, 0.0)

	_nav_region.bake_navigation_mesh(false)
	_spawn_entities.call_deferred()

func _spawn_entities() -> void:
	for spawn in _level_data["enemy_spawns"]:
		_spawn_enemy(spawn)
	for obj_pos in _level_data["objective_spawns"]:
		_spawn_objective(obj_pos as Vector2i)

func _spawn_enemy(spawn: Dictionary) -> void:
	var enemy: CharacterBody3D
	if spawn["type"] == "chaser":
		enemy = CHASER_SCENE.instantiate()
	else:
		enemy = MEMORY_SCENE.instantiate()
	_entities.add_child(enemy)
	var pos := spawn["pos"] as Vector2i
	enemy.global_position = _maze_builder.grid_to_world(pos.x, pos.y) + Vector3(0.0, 0.5, 0.0)
	enemy.player_caught.connect(GameManager.restart_level)

func _spawn_objective(grid_pos: Vector2i) -> void:
	var obj := OBJECTIVE_SCENE.instantiate()
	_entities.add_child(obj)
	obj.global_position = _maze_builder.grid_to_world(grid_pos.x, grid_pos.y) + Vector3(0.0, 0.4, 0.0)

func _on_objectives_updated(remaining: int) -> void:
	if remaining <= 0:
		_player.set_game_active(false)
		_level_complete.show_complete(GameManager.current_level)
