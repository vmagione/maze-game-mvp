class_name MazeBuilder
extends Node

const CELL_SIZE: float = 2.0
const WALL_HEIGHT: float = 2.0

var _floor_positions: Array[Vector3] = []

func build(grid: Array, nav_region: NavigationRegion3D) -> void:
	_floor_positions.clear()
	var rows = grid.size()
	var cols = grid[0].size()

	var wall_mat := _make_material(Color(0.4, 0.45, 0.55))
	var floor_mat := _make_material(Color(0.08, 0.22, 0.08))

	for row in range(rows):
		for col in range(cols):
			if grid[row][col] == 1:
				_build_wall(col, row, nav_region, wall_mat)
			else:
				_floor_positions.append(grid_to_world(col, row))

	_build_floor(cols, rows, nav_region, floor_mat)

	var nav_mesh := NavigationMesh.new()
	nav_mesh.agent_radius = 0.4
	nav_mesh.agent_height = 1.0
	nav_mesh.agent_max_climb = 0.1
	nav_mesh.agent_max_slope = 5.0
	nav_mesh.cell_size = 0.25
	nav_mesh.cell_height = 0.25
	nav_mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_MESH_INSTANCES
	nav_mesh.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	nav_region.navigation_mesh = nav_mesh

func _build_wall(col: int, row: int, parent: Node3D, mat: StandardMaterial3D) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	parent.add_child(body)
	body.global_position = Vector3(col * CELL_SIZE, WALL_HEIGHT * 0.5, row * CELL_SIZE)

	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(CELL_SIZE, WALL_HEIGHT, CELL_SIZE)
	shape.shape = box_shape
	body.add_child(shape)

	var mesh_inst := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = Vector3(CELL_SIZE, WALL_HEIGHT, CELL_SIZE)
	mesh_inst.mesh = box_mesh
	mesh_inst.set_surface_override_material(0, mat)
	body.add_child(mesh_inst)

func _build_floor(cols: int, rows: int, parent: Node3D, mat: StandardMaterial3D) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	parent.add_child(body)
	body.position = Vector3((cols - 1) * CELL_SIZE * 0.5, -0.05, (rows - 1) * CELL_SIZE * 0.5)

	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(cols * CELL_SIZE, 0.1, rows * CELL_SIZE)
	shape.shape = box_shape
	body.add_child(shape)

	var mesh_inst := MeshInstance3D.new()
	var plane := BoxMesh.new()
	plane.size = Vector3(cols * CELL_SIZE, 0.1, rows * CELL_SIZE)
	mesh_inst.mesh = plane
	mesh_inst.set_surface_override_material(0, mat)
	body.add_child(mesh_inst)

func grid_to_world(col: int, row: int) -> Vector3:
	return Vector3(col * CELL_SIZE, 0.0, row * CELL_SIZE)

func get_floor_positions() -> Array[Vector3]:
	return _floor_positions

func _make_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	return mat
