extends Node

@export var cell_size: float =32
@export var current_sprite_address: Vector2i = Vector2i(3,3)
@export var map_size: Vector2i = Vector2i(8,8)
@export var data_items: Array[ExampleGridItem]

@export var example_sprite: PackedScene


var data: Array[bool]


func _ready() -> void:
	data=[]
	data.resize(map_size.x * map_size.y)
	
	var grid_item_1 : ExampleGridItem= ExampleGridItem.new()
	grid_item_1.address = Vector2i(2,2)
	grid_item_1.color = Color.BLUE_VIOLET
	data_items.append(grid_item_1)
	
	var grid_item_2 = ExampleGridItem.new()
	grid_item_2.address = Vector2i(3,6)
	grid_item_2.color = Color.RED
	data_items.append(grid_item_2)
	

func _input(event: InputEvent) -> void:
	# Mouse in viewport coordinates.
	if event is InputEventMouseButton and event.is_pressed():
		var address: Vector2i = position_to_address(event.position)
		if is_legal_address(address):				
			var index: int = address_to_index(address)
			print(index)
			data[index] = true
			rerender_grid()
			
		print("Address", address)
		
func rerender_grid() -> void:
	clear()
	for i: int in range(data.size()):
		if data[i]:
			var address: Vector2i = index_to_address(i)
			var position: Vector2 = address_to_position(address)
			var sprite: Sprite2D = example_sprite.instantiate()
			add_child(sprite)
			sprite.position = position
			
	for item: ExampleGridItem in data_items:
		var position: Vector2 = address_to_position(item.address)
		var sprite: Sprite2D = example_sprite.instantiate()
		sprite.modulate = item.color
		add_child(sprite)
		sprite.position = position
			
	
func clear() -> void:
	for child : Node in get_children():
		child.queue_free()
	
func position_to_address(position: Vector2) -> Vector2i:
	return Vector2i(floori(position.x / cell_size) , floori(position.y / cell_size)) 

func address_to_position(address: Vector2i) -> Vector2:
	return address * cell_size
	
func address_to_index(address: Vector2i) -> int:
	return address.y  * map_size.x + address.x

func index_to_address(index: int) -> Vector2i:
	return Vector2i(index % map_size.x, index/map_size.x)
	
func is_legal_address(address: Vector2i) -> bool:
	return address.x >= 0\
		and address.x < map_size.x\
		and address.y >= 0\
		and address.y < map_size.y
