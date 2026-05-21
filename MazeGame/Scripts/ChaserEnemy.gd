class_name ChaserEnemy
extends CharacterBody3D

signal player_caught

const SPEED: float = 3.5
const GRAVITY: float = 20.0
const PATH_UPDATE_INTERVAL: float = 0.3

var _nav_agent: NavigationAgent3D
var _player: Node3D
var _update_timer: float = 0.0

func _ready() -> void:
	add_to_group("maze_enemies")
	_nav_agent = $NavigationAgent3D
	_nav_agent.path_desired_distance = 0.5
	_nav_agent.target_desired_distance = 0.5
	_nav_agent.avoidance_enabled = false
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.9, 0.1, 0.1)
	mat.roughness = 0.6
	$MeshInstance3D.set_surface_override_material(0, mat)

func _physics_process(delta: float) -> void:
	if not _player:
		_player = get_tree().get_first_node_in_group("maze_player")
		if not _player:
			return

	_update_timer += delta
	if _update_timer >= PATH_UPDATE_INTERVAL:
		_update_timer = 0.0
		_nav_agent.target_position = _player.global_position

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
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

func _on_detection_area_body_entered(body: Node3D) -> void:
	if body.is_in_group("maze_player"):
		emit_signal("player_caught")
