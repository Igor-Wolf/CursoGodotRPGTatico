class_name GridVisualizer extends MeshInstance3D

signal address_hovered(address: Vector2i)
signal address_clicked(address: Vector2i)

const RAYCAST_LENGTH: float = 1000
const GRID_COLISION_MASK: int = 1 << 3 #8
const NON_TILE: Vector2i= Vector2i.MIN

const TRANSPARENT_IDX :int = 4 #PALETA DO grid viz
const HOVER_IDX : int = 0



@export var cell_size : int = 1
@export var channel_colors: Array[Color]

var _data_image: Image
var _data_texture: ImageTexture
var _shader_material: ShaderMaterial
var _channels: Array[Array]
var _dirty_cells: Dictionary[int, bool]		
var _current_hovered_cell: Vector2i = NON_TILE

var _camera: Camera3D
var _map: MissionMap
var _tile_type_library: TileTypeLibrary

var map_size: Vector2i:
	get: return _map.size
	
var map_origin: Vector2i:
	get: return _map.origin
	
func bind_dependencies(camera: Camera3D, map: MissionMap, tile_type_library: TileTypeLibrary) -> void:
	_camera = camera
	_map = map
	_tile_type_library = tile_type_library

func setup() -> void:
	#Create mesh
	var box_mesh: BoxMesh = BoxMesh.new()
	box_mesh.size = Vector3(map_size.x, 0.1, map_size.y)
	mesh = box_mesh
	
	# Create Colision
	var collision : Area3D = Area3D.new()
	var shape : CollisionShape3D = CollisionShape3D.new()
	var box_shape: BoxShape3D = BoxShape3D.new()
	box_shape.size = box_mesh.size
	shape.shape = box_shape	
	collision.add_child(shape)
	add_child(collision)
	collision.collision_layer = GRID_COLISION_MASK
		
	# Offset
	@warning_ignore("integer_division")
	position = Vector3(map_origin.x + map_size.x / 2.0, 0.5, map_origin.y + map_size.y / 2.0)
	
	_data_image = Image.create_empty(map_size.x, map_size.y, false, Image.FORMAT_RGBA8)
	_data_texture = ImageTexture.create_from_image(_data_image)
	
	_channels = []
	for index in range(channel_colors.size()):
		var arr: Array[bool] = []
		arr.resize(map_size.x * map_size.y)
		_channels.append(arr)
	
	_shader_material = material_override as ShaderMaterial
	_shader_material.set_shader_parameter("color_data_map", _data_texture)
	_shader_material.set_shader_parameter("map_size", map_size)
	_shader_material.set_shader_parameter("cell_size", cell_size)
	_shader_material.set_shader_parameter("map_origin", map_origin)
	
	update_highlights()
	
	
## Clears a specific channel based on integer
func clear_channel(channel_index: int) -> void:
	for index: int in range(map_size.x * map_size.y):
		if _channels[channel_index][index]:
			_dirty_cells.set(index, true)
	_channels[channel_index].fill(false)
	
## Clears all channels
func clear_channels() -> void:
	for i : int in range(_channels.size()):
		clear_channel(i)
	
## Sets highlights on a channel for a given range of addresses
func set_highlight(channel_index: int, addresses: Array[Vector2i], on: bool = true) -> void:
	for address: Vector2i in addresses:
		if GridUtils.is_legal_address(address, map_size, map_origin ):
			var index: int = GridUtils.address_to_index(address, map_size, map_origin)
			if _channels[channel_index][index] != on:
				_channels[channel_index][index] = on
				_dirty_cells.set(index, true)
			
			
## Rerenders with all current channesl
func update_highlights() -> void:
	
	if _dirty_cells.is_empty():
		return
	for index: int in _dirty_cells:
		var colour: Color = Color.TRANSPARENT
		for channel_index: int in range(_channels.size()):
			if _channels[channel_index][index]:
				colour = channel_colors[channel_index]
				break
		_set_cell_color(GridUtils.index_to_address(index, map_size, map_origin), colour)
	_data_texture.update(_data_image)
	_dirty_cells.clear()
		
		
func _set_cell_color(address:Vector2i, color: Color) -> void:
	var tex : Vector2i = address - map_origin
	
	
	if tex.x >= 0 and tex.x < map_size.x and tex.y >= 0 and tex.y < map_size.y:
		_data_image.set_pixel(tex.x, tex.y, color)
	
func _get_touched_tile() -> Vector2i:
	var space_state = get_world_3d().direct_space_state
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	
	var origin : Vector3 = _camera.project_ray_origin(mouse_pos)
	var end : Vector3 = origin + _camera.project_ray_normal(mouse_pos) * RAYCAST_LENGTH
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin , end)
	query.collision_mask = GRID_COLISION_MASK
	query.collide_with_areas = true
	
	var result: Dictionary = space_state.intersect_ray(query)
	if result.has("position"):
		var pos: Vector3 = result["position"]
		var address = GridUtils.position_to_address(pos)
		return address
	return NON_TILE	
		
		

func render_passability() -> void:
	
	for i: int in range(map_size.x * map_size.y):
		var address : Vector2i= GridUtils.index_to_address(i , map_size, map_origin)
		var tile_type_index: int = _map.gridmap.get_cell_item(Vector3i(address.x, 0, address.y))
		
		var channel: int = TRANSPARENT_IDX
		if tile_type_index >= 0:			
			var tile_tipe_name: String = _map.gridmap.mesh_library.get_item_name(tile_type_index)
			var passable: bool = _tile_type_library.get_tile_data(tile_tipe_name).passable
			channel = 2 if passable else 1
		set_highlight(channel,[address], true)
	update_highlights()	
	
	
func handle_hovered(address: Vector2i) -> void:
	set_highlight(HOVER_IDX, [_current_hovered_cell], false)
	_current_hovered_cell = address
	set_highlight(HOVER_IDX, [address], true)
	update_highlights()	


	

	
