extends Node3D

const RAYCAST_LENGTH: float = 1000
const GRID_COLISION_MASK: int = 1 << 3 #8
const NON_TILE: Vector2i= Vector2i.MIN

@onready var camera: Camera3D = %camera
@onready var cube : MeshInstance3D = %cube

@export var cell_size : int = 1
@export var map_size: Vector2i = Vector2i(20,20)
@export var map_origin : Vector2i = Vector2i(-10,-10)


var cube_address: Vector2i

func _input(event: InputEvent) -> void:
	#Mouse in viewport coordinates
	if event is InputEventMouseButton and event.is_pressed():
		var address = get_touched_tile()
		print(address)
		print(GridUtils.is_legal_address(address,map_size, map_origin))
		cube_address = address
	render_cube()
func _ready() -> void:
	%collision.collision_layer = GRID_COLISION_MASK

func render_cube() -> void:
	cube.position = GridUtils.address_to_position(cube_address)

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
		
		
	
