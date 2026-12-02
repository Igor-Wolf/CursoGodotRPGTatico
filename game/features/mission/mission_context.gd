class_name MissionContext extends Node3D

@onready var _grid_vizualizer: GridVisualizer = %grid_viz
@onready var _tile_type_library : TileTypeLibrary = %tile_type_library
@onready var _camera: Camera3D = %camera

var mission: MissionData
var _map: MissionMap


func build() -> void:
	
	_map = mission.map_scene.instantiate()
	add_child(_map)
	

func bind_dependences() -> void:
	
	_grid_vizualizer.bind_dependencies(_camera, _map, _tile_type_library)

	pass

func setup() -> void:
	
	#Todo once we have map size etc. we need to pass that into the grid visualizer
	_grid_vizualizer.setup()
	_grid_vizualizer.render_passability()
	
	pass
