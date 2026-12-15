class_name MapData
extends RefCounted

const UNASSIGNED_BIOME = 255 # NUMERO DE BYTES

var width: int
var height: int
var world_seed: int

var biome_grid: WorldGrid
var ground_grid: WorldGrid
var wall_grid: WorldGrid

var region_centers: Array[Vector2i] = []
var region_biomes: PackedByteArray = PackedByteArray()

#---------------------------------------------------------------------------------------------------

func _init(initial_width: int, initial_height: int, initial_seed: int) -> void:
	width = initial_width
	height = initial_height
	world_seed = initial_seed
	
	biome_grid = WorldGrid.new(width, height, UNASSIGNED_BIOME)
	ground_grid = WorldGrid.new(width, height, TileTypes.Ground.NONE)
	wall_grid = WorldGrid.new(width, height, TileTypes.Wall.NONE)


func get_center() -> Vector2i:
	return Vector2i(width, height) / 2 # 2 POR QUE ES LA MITAD DEL MUNDO


func get_reference_distance() -> float:
	return minf(width, height) / 2.0


func get_normalized_distance(cell: Vector2i) -> float:
	return (cell - get_center()).length() / get_reference_distance()
















#
