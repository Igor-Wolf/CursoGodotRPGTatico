class_name MissionContext extends Node3D

@onready var _grid_vizualizer: GridVisualizer = %grid_viz
@onready var _tile_type_library : TileTypeLibrary = %tile_type_library

var mission: MissionData
var _map: MissionMap
var _camera: MissionCamera

var _input: MissionInput


func build() -> void:
	
	_map = mission.map_scene.instantiate()
	add_child(_map)
	
	_input = MissionInput.new()
	add_child(_input)
	
	_camera = MissionCamera.new()
	add_child(_camera)

func bind_dependences() -> void:
	
	_input.bind_dependencies(_camera)
	_grid_vizualizer.bind_dependencies(_camera, _map, _tile_type_library)
	
	_camera.bind_dependencies(_map)

	pass

func setup() -> void:
	
	#Todo once we have map size etc. we need to pass that into the grid visualizer
	_grid_vizualizer.setup()
	_grid_vizualizer.render_passability()
	
	_camera.setup()
	
	
	
	
	_input.camera_pan_requested.connect(_camera.handle_pan)
	_input.camera_zoom_requested.connect(_camera.handle_zoom)
	_input.camera_rot_requested.connect(_camera.handle_rot)
	
	_input.grid_cursor_position_changed.connect(_grid_vizualizer.handle_hovered)

	
