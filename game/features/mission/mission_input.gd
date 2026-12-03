class_name MissionInput extends Node3D

signal camera_pan_requested(direction: Vector3)
signal camera_zoom_requested(value: float)
signal camera_rot_requested(value: float)

signal grid_cursor_position_changed(address: Vector2i)


const RAYCAST_LENGTH : float = 1000
const CURSOR_SPEED: float = 10.0

var _camera: MissionCamera
var grid_cursor_position: Vector2
var grid_cursor_address:Vector2i:
	get: return Vector2i(roundi(grid_cursor_position.x), roundi(grid_cursor_position.y))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		handle_cursor_moved()


func _physics_process(delta: float) -> void:
	
	var camera_pan: Vector3 = Vector3.ZERO
	if Input.is_action_pressed(&"secondary_axis_up"):
		camera_pan += Vector3.FORWARD
	if Input.is_action_pressed(&"secondary_axis_down"):
		camera_pan += Vector3.BACK
	if Input.is_action_pressed(&"secondary_axis_right"):
		camera_pan += Vector3.RIGHT
	if Input.is_action_pressed(&"secondary_axis_left"):
		camera_pan += Vector3.LEFT
		
	if camera_pan != Vector3.ZERO:		
		camera_pan_requested.emit(camera_pan)

	var camera_zoom : float = 0
	
	# Zoom scroll mouse
	if Input.is_action_just_pressed(&"tertiary_axis_scroll_up"):
		camera_zoom += 1.0 
	if Input.is_action_just_pressed(&"tertiary_axis_scroll_down"):
		camera_zoom -= 1.0 
	
	# Zoom teclado
	
	if Input.is_action_pressed(&"tertiary_axis_up"):
		camera_zoom += 1.0 
	if Input.is_action_pressed(&"tertiary_axis_down"):
		camera_zoom -= 1.0 
		
	if camera_zoom != 0:
		camera_zoom_requested.emit(camera_zoom)


		

	var camera_rot: float = 0	
	if Input.is_action_pressed(&"tertiary_axis_right"):
		camera_rot += 1.0		
	if Input.is_action_pressed(&"tertiary_axis_left"):
		camera_rot -= 1.0
		
	if camera_rot != 0:
		camera_rot_requested.emit(camera_rot)
		
		
		
	var cursor_delta : Vector2 = Vector2.ZERO
	if Input.is_action_pressed(&"primary_axis_up"):
		cursor_delta += Vector2.UP
		
	if Input.is_action_pressed(&"primary_axis_down"):
		cursor_delta += Vector2.DOWN 
	if Input.is_action_pressed(&"primary_axis_right"):
		cursor_delta += Vector2.RIGHT 	
	if Input.is_action_pressed(&"primary_axis_left"):
		cursor_delta += Vector2.LEFT 
		
	if cursor_delta != Vector2.ZERO:
		grid_cursor_position += cursor_delta.rotated(-_camera.rotation.y) * delta * CURSOR_SPEED
		
		grid_cursor_position_changed.emit(grid_cursor_address)
		
func bind_dependencies(camera: MissionCamera)-> void:
	_camera = camera

		
func handle_cursor_moved() -> void:
	# Do a raycast	
	var result : Dictionary = mission_raycast()
	
	#Handle possibility of non-grid collision when we have to -- use layers
	if result.has("position"):
		var pos: Vector3 = result["position"]
		var address = GridUtils.position_to_address(pos)
		grid_cursor_position = address
		grid_cursor_position_changed.emit(address)
	
		
		
func mission_raycast() -> Dictionary:
	var space_state = get_world_3d().direct_space_state
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	
	var origin : Vector3 = _camera.project_ray_origin(mouse_pos)
	var end : Vector3 = origin + _camera.project_ray_normal(mouse_pos) * RAYCAST_LENGTH
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin , end)
	query.collision_mask = GridVisualizer.GRID_COLISION_MASK
	query.collide_with_areas = true
	
	var result: Dictionary = space_state.intersect_ray(query)
	return result
