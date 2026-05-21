class_name MemoryEnemy
extends CharacterBody3D

signal player_caught

enum State { WANDER, CHASE, MEMORY_COUNTDOWN }

const SPEED: float = 3.0
const GRAVITY: float = 20.0
const SIGHT_DISTANCE: float = 12.0
const MEMORY_DURATION: float = 4.0
const WANDER_RETARGET_TIME: float = 2.0
const PATH_UPDATE_INTERVAL: float = 0.3

var _nav_agent: NavigationAgent3D
var _player: Node3D
var _state: State = State.WANDER
var _memory_timer: float = 0.0
var _wander_timer: float = 0.0
var _update_timer: float = 0.0
var _last_known_pos: Vector3 = Vector3.ZERO
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	add_to_group("maze_enemies")
	_rng.randomize()
	_nav_agent = $NavigationAgent3D
	_nav_agent.path_desired_distance = 0.5
	_nav_agent.target_desired_distance = 0.5
	_nav_agent.avoidance_enabled = false
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.5, 0.0)
	mat.roughness = 0.6
	$MeshInstance3D.set_surface_override_material(0, mat)

func _physics_process(delta: float) -> void:
	if not _player:
		_player = get_tree().get_first_node_in_group("maze_player")
		if not _player:
			return

	var can_see := _has_line_of_sight()

	match _state:
		State.WANDER:
			if can_see:
				_state = State.CHASE
			else:
				_wander_timer += delta
				if _wander_timer >= WANDER_RETARGET_TIME or _nav_agent.is_navigation_finished():
					_wander_timer = 0.0
					_set_wander_target()

		State.CHASE:
			if not can_see:
				_last_known_pos = _player.global_position
				_state = State.MEMORY_COUNTDOWN
				_memory_timer = 0.0
				_nav_agent.target_position = _last_known_pos
			else:
				_update_timer += delta
				if _update_timer >= PATH_UPDATE_INTERVAL:
					_update_timer = 0.0
					_nav_agent.target_position = _player.global_position

		State.MEMORY_COUNTDOWN:
			if can_see:
				_state = State.CHASE
			else:
				_memory_timer += delta
				if _memory_timer >= MEMORY_DURATION:
					_state = State.WANDER
					_set_wander_target()

	_move(delta)

func _move(_delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 20.0 * _delta
	else:
		velocity.y = 0.0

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
		move_and_slide()
		var flat_vel := Vector3(velocity.x, 0.0, velocity.z)
		if flat_vel.length() > 0.1:
			look_at(global_position + flat_vel, Vector3.UP)
	else:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()

func _has_line_of_sight() -> bool:
	if not _player:
		return false
	var dist := global_position.distance_to(_player.global_position)
	if dist > SIGHT_DISTANCE:
		return false
	var space := get_world_3d().direct_space_state
	var from := global_position + Vector3.UP * 0.5
	var to := _player.global_position + Vector3.UP * 0.5
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	query.exclude = [self]
	var result := space.intersect_ray(query)
	if result.is_empty():
		return true
	return result["collider"] == _player

func _set_wander_target() -> void:
	var positions := GameManager.get_floor_positions()
	if positions.is_empty():
		return
	var idx := _rng.randi() % positions.size()
	_nav_agent.target_position = positions[idx]

func _on_detection_area_body_entered(body: Node3D) -> void:
	if body.is_in_group("maze_player"):
		emit_signal("player_caught")
