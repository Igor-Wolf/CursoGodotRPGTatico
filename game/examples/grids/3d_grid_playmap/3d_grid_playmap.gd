extends MeshInstance3D

const RAYCAST_LENGTH: float = 1000
const GRID_COLISION_MASK: int = 1 << 3 #8
const NON_TILE: Vector2i= Vector2i.MIN

@onready var camera: Camera3D = %camera
@onready var gridmap: GridMap = %gridmap
@onready var tile_lib: TileTypeLibrary = %tile_lib

@export var cell_size : int = 1
@export var map_size: Vector2i = Vector2i(20,20)
@export var map_origin : Vector2i = Vector2i(-10,-10)
@export var channel_colors: Array[Color]

var _data_image: Image
var _data_texture: ImageTexture
var _shader_material: ShaderMaterial
var _channels: Array[Array]
var _dirty_cells: Dictionary[int, bool]

func _ready() -> void:
	setup()
	%debug_rect.texture = _data_texture
	%collision.collision_layer = GRID_COLISION_MASK
	
	render_passability()
	
	
	

func _input(event: InputEvent) -> void:
	#Mouse in viewport coordinates
	if event is InputEventMouseButton and event.is_pressed():
		var address = get_touched_tile()
		clear_channels()
		#set_highlight(2, get_all_tiles_in_range(address, 1.4, 3.4), true)		
		#set_highlight(2, get_tiles_by_shape(address, [Vector2i(0,0), Vector2i(0,1), Vector2i(0,2), Vector2i(1,2) ], randi_range(0, 3)))
		set_highlight(2, get_tile_diagonal_until_stopped(address))
		update_highlights()

		
		

		

func setup() -> void:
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
	
	update_highlights()

	
	
func clear_channel(channel_index: int) -> void:
	for index: int in range(map_size.x * map_size.y):
		if _channels[channel_index][index]:
			_dirty_cells.set(index, true)
	_channels[channel_index].fill(false)
	
func clear_channels() -> void:
	for i : int in range(_channels.size()):
		clear_channel(i)
	
func set_highlight(channel_index: int, addresses: Array[Vector2i], on: bool = true) -> void:
	for address: Vector2i in addresses:
		if GridUtils.is_legal_address(address, map_size, map_origin ):
			var index: int = GridUtils.address_to_index(address, map_size, map_origin)
			if _channels[channel_index][index] != on:
				_channels[channel_index][index] = on
				_dirty_cells.set(index, true)
			
func update_highlights() -> void:
	
	if _dirty_cells.is_empty():
		return
	for index: int in _dirty_cells:
		var colour: Color = Color.TRANSPARENT
		for channel_index: int in range(_channels.size()):
			if _channels[channel_index][index]:
				colour = channel_colors[channel_index]
				break
		set_cell_color(GridUtils.index_to_address(index, map_size, map_origin), colour)
	_data_texture.update(_data_image)
	_dirty_cells.clear()
		
		
		
func set_cell_color(address:Vector2i, color: Color) -> void:
	var tex_x:int = address.x + int(map_size.x / 2.0)
	var tex_y: int = address.y + int(map_size.y / 2.0)
	
	if tex_x >= 0 and tex_x < map_size.x and tex_y >= 0 and tex_y < map_size.y:
		_data_image.set_pixel(tex_x, tex_y, color)
	
func get_touched_tile() -> Vector2i:
	var space_state = get_world_3d().direct_space_state
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	
	var origin : Vector3 = camera.project_ray_origin(mouse_pos)
	var end : Vector3 = origin + camera.project_ray_normal(mouse_pos) * RAYCAST_LENGTH
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin , end)
	query.collision_mask = GRID_COLISION_MASK
	query.collide_with_areas = true
	
	var result: Dictionary = space_state.intersect_ray(query)
	if result.has("position"):
		var position: Vector3 = result["position"]
		var address = GridUtils.position_to_address(position)
		return address
	return NON_TILE	
		
		
	
func render_passability() -> void:
	
	for i: int in range(map_size.x * map_size.y):
		var address : Vector2i= GridUtils.index_to_address(i , map_size, map_origin)
		var tile_type_index: int = gridmap.get_cell_item(Vector3i(address.x, 0, address.y))
		
		var channel = 0
		if tile_type_index >= 0:			
			var tile_tipe_name: String = gridmap.mesh_library.get_item_name(tile_type_index)
			var passable: bool = tile_lib.get_tile_data(tile_tipe_name).passable
			channel = 1 if passable else 2
		set_highlight(channel,[address], true)
	update_highlights()	
		
func get_all_tiles_in_range(origin: Vector2i, min_range: float, max_range: float) -> Array[Vector2i]:
	var predicate: Callable = func(target: Vector2i) -> bool:
		var dist: float = origin.distance_to(target)
		return dist >= min_range and dist <= max_range
		
	#var result : Array[Vector2i] = []
	#for i : int in range(map_size.x * map_size.y):
		#var address: Vector2i = GridUtils.index_to_address(i, map_size, map_origin)
		#if predicate.call(address):
			#result.append(address)
	#return result
	
	var result: Array = range(map_size.x * map_size.y)\
	.map(func(i: int)-> Vector2i: return GridUtils.index_to_address(i, map_size, map_origin))\
	.filter(predicate.call)
	
	return Array(result, TYPE_VECTOR2I, &"", null)

func get_tiles_by_shape(origin: Vector2i, shape: Array[Vector2i], rot: int) -> Array[Vector2i]:
	var transformer: Callable = func(v2i: Vector2i) -> Vector2i:
		var v2: Vector2 = Vector2(v2i).rotated((rot % 4) * PI /2)
		return Vector2i(roundi(v2.x), roundi(v2.y)) + origin
	var result = shape.map(transformer)
	return Array(result, TYPE_VECTOR2I, &"", null)
		
		
func get_tile_diagonal_until_stopped(origin: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	
	var directions: Array[Vector2i] = [Vector2i(1,1), Vector2i(-1,1), Vector2i(1,-1) , Vector2i(-1,-1)]
	
	for direction: Vector2i in directions:
		var current_address: Vector2i = origin + direction
		var current_data: TileTypeEntry = gest_tile_data(current_address)
		while current_data != null:
			if !current_data.passable:
				break
			result.append(current_address)
			current_address += direction
			current_data = gest_tile_data(current_address)
	return result
	
	
func gest_tile_data(address: Vector2i) -> TileTypeEntry:
	
	var tile_type_index: int = gridmap.get_cell_item(Vector3i(address.x, 0, address.y))
		
	if tile_type_index >= 0:			
		var tile_tipe_name: String = gridmap.mesh_library.get_item_name(tile_type_index)
		return tile_lib.get_tile_data(tile_tipe_name)
	return null
	
	
	
