class_name WorldGrid
extends RefCounted

var world_width: int
var world_height: int
var cells: PackedByteArray

#---------------------------------------------------------------------------------------------------

func _init(initial_width: int, initial_height: int, initial_value: int = 0) -> void:
	world_width = initial_width
	world_height = initial_height
	cells.resize(world_width * world_height)
	cells.fill(initial_value)


func get_value(column: int, row: int) -> int:
	return cells[row * world_width + column] # CONVERTIMOS UNA POSICION EN UN INDICE DENTRO DEL GRID


func set_value(column: int, row: int, value: int):
	assert(value >= 0 and value <= 255, "VALOR DEBE ALCANZAR EN UN BYTE (0-255)")
	cells[row * world_width + column] = value


func is_inside(column: int, row: int) -> bool: # COMPROBAR SI LA CASILLA YA EXISTE EN EL GRID
	return column >= 0 and column < world_width and row >= 0 and row < world_height
