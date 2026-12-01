class_name MissionContext extends Node3D

@onready var _grid_vizualizer: GridVisualizer = %grid_viz
@onready var _tile_type_library : TileTypeLibrary = %tile_type_library
@onready var _camera: Camera3D = %camera


func build() -> void:
	pass
	

func bind_dependences() -> void:
	
	_grid_vizualizer.bind_services(_camera)

	pass

func setup() -> void:
	
	#Todo once we have map size etc. we need to pass that into the grid visualizer
	_grid_vizualizer.setup()
	
	pass
