class_name MazeCamera
extends Camera3D

const HEIGHT: float = 22.0
const SMOOTHING: float = 10.0

var _target: Node3D

func _ready() -> void:
	rotation_degrees = Vector3(-90.0, 0.0, 0.0)

func _process(delta: float) -> void:
	if not _target:
		_target = get_tree().get_first_node_in_group("maze_player")
		if not _target:
			return

	global_position.x = lerp(global_position.x, _target.global_position.x, SMOOTHING * delta)
	global_position.z = lerp(global_position.z, _target.global_position.z, SMOOTHING * delta)
	global_position.y = _target.global_position.y + HEIGHT
