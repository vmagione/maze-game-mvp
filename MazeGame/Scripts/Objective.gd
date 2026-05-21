class_name Objective
extends CharacterBody3D

const SPEED: float = 4.5
const GRAVITY: float = 20.0
const FLEE_DISTANCE: float = 8.0
const UPDATE_INTERVAL: float = 0.4
const WANDER_RETARGET_TIME: float = 2.5

var _nav_agent: NavigationAgent3D
var _player: Node3D
var _update_timer: float = 0.0
var _wander_timer: float = 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	add_to_group("objectives")
	_rng.randomize()
	_nav_agent = $NavigationAgent3D
	_nav_agent.path_desired_distance = 0.4
	_nav_agent.target_desired_distance = 0.4
	_nav_agent.avoidance_enabled = false
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.85, 0.0)
	mat.roughness = 0.4
	mat.metallic = 0.2
	$MeshInstance3D.set_surface_override_material(0, mat)

func _physics_process(delta: float) -> void:
	if not _player:
		_player = get_tree().get_first_node_in_group("maze_player")
		if not _player:
			return

	_update_timer += delta
	_wander_timer += delta

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0

	if _update_timer >= UPDATE_INTERVAL:
		_update_timer = 0.0
		var dist := global_position.distance_to(_player.global_position)
		if dist < FLEE_DISTANCE:
			_flee_from_player()
		elif _nav_agent.is_navigation_finished() or _wander_timer >= WANDER_RETARGET_TIME:
			_wander_timer = 0.0
			_set_random_target()

	if _nav_agent.is_navigation_finished():
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	var next_pos := _nav_agent.get_next_path_position()
	var dir := (next_pos - global_position)
	dir.y = 0.0
	if dir.length() > 0.01:
		dir = dir.normalized()
		velocity.x = dir.x * SPEED
		velocity.z = dir.z * SPEED
	else:
		velocity.x = 0.0
		velocity.z = 0.0
	move_and_slide()

	var angle := Time.get_ticks_msec() * 0.002
	$MeshInstance3D.rotation.y = angle

func _flee_from_player() -> void:
	var positions := GameManager.get_floor_positions()
	if positions.is_empty():
		return
	var best_pos := global_position
	var best_dist := 0.0
	for i in range(8):
		var idx := _rng.randi() % positions.size()
		var candidate := positions[idx]
		var d := candidate.distance_to(_player.global_position)
		if d > best_dist:
			best_dist = d
			best_pos = candidate
	_nav_agent.target_position = best_pos

func _set_random_target() -> void:
	var positions := GameManager.get_floor_positions()
	if positions.is_empty():
		return
	var idx := _rng.randi() % positions.size()
	_nav_agent.target_position = positions[idx]
