class_name MazePlayer
extends CharacterBody3D

signal caught_by_enemy

const SPEED: float = 5.0
const GRAVITY: float = 20.0

var _game_active: bool = true

func _ready() -> void:
	add_to_group("maze_player")
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.15, 0.45, 1.0)
	mat.roughness = 0.6
	$MeshInstance3D.set_surface_override_material(0, mat)

func _physics_process(delta: float) -> void:
	if not _game_active:
		velocity = Vector3.ZERO
		return

	var dir := Vector3.ZERO
	if Input.is_action_pressed("maze_move_up"):
		dir.z -= 1.0
	if Input.is_action_pressed("maze_move_down"):
		dir.z += 1.0
	if Input.is_action_pressed("maze_move_left"):
		dir.x -= 1.0
	if Input.is_action_pressed("maze_move_right"):
		dir.x += 1.0

	if dir.length() > 0.0:
		dir = dir.normalized()

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0

	velocity.x = dir.x * SPEED
	velocity.z = dir.z * SPEED
	move_and_slide()

	if dir.length() > 0.0:
		var look_target := global_position + Vector3(dir.x, 0.0, dir.z)
		look_at(look_target, Vector3.UP)

func set_game_active(active: bool) -> void:
	_game_active = active

func _on_detection_area_body_entered(body: Node3D) -> void:
	if body.is_in_group("objectives"):
		GameManager.objective_collected()
		body.queue_free()
