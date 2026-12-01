class_name GridUtils

static func position_to_address(position: Vector3, cell_size: int = 1) -> Vector2i:
	return Vector2i(floori(position.x / cell_size) , floori(position.z / cell_size)) 

static func address_to_position(address: Vector2i, cell_size: int = 1) -> Vector3:
	return Vector3(address.x, 0, address.y) * cell_size

static func is_legal_address(address: Vector2i, map_size: Vector2i, map_origin: Vector2i) -> bool:
	return address.x >= map_origin.x\
		and address.x < map_size.x + map_origin.x\
		and address.y >= map_origin.y\
		and address.y < map_size.y + map_origin.y


static func address_to_index(address: Vector2i, map_size: Vector2i , map_origin: Vector2i) -> int:
	return ((address.y  - map_origin.y)  * map_size.x) + address.x - map_origin.x

static func index_to_address(index: int, map_size: Vector2i , map_origin: Vector2i) -> Vector2i:
	return Vector2i(index % map_size.x + map_origin.x, (index/map_size.x) + map_origin.y)
	
