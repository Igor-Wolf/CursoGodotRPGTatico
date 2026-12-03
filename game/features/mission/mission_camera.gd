class_name MissionCamera extends Camera3D

@export var speed: float = 25

var _map : MissionMap


var _pan_direction: Vector3
var _rotate_direction : float
var _zoom_direction : float
var _min_pos: Vector3 = Vector3(0,5,0) # construc from map size
var _max_pos: Vector3 = Vector3.ONE * 20


func _ready() -> void:
	position.y = 10.0
	rotation.x = deg_to_rad(-60.0)

func _physics_process(delta)-> void:
	pass
	position = (position\
	 + _zoom_direction * Vector3.DOWN * delta * speed\
	 + _pan_direction.rotated(Vector3.UP, rotation.y) * delta * speed)\
	.clamp(_min_pos, _max_pos)
	rotation.y = rotation.y + _rotate_direction * delta * speed /6	
	
	_pan_direction = Vector3.ZERO
	_rotate_direction = 0
	_zoom_direction = 0

func bind_dependencies(map: MissionMap) -> void:
	_map = map
	
func setup() -> void:
	# ToDO fix if tile size != 1
	_min_pos = Vector3(_map.origin.x, 5, _map.origin.y)
	_max_pos = Vector3(_map.size.x - _map.origin.x,20, _map.size.y - _map.origin.y)

func handle_pan(value: Vector3) -> void:
	_pan_direction = value
	

func handle_rot(value: float) -> void:
	_rotate_direction = value
		
func handle_zoom(value: float) -> void:
	_zoom_direction = value
