class_name TileTypeLibrary extends Node

@export var tiles: Dictionary[String, TileTypeEntry]

func get_tile_data(key: String) -> TileTypeEntry:
	if not tiles.has(key):
		print("No key found for " + key)
		return null
	return tiles[key]
	
