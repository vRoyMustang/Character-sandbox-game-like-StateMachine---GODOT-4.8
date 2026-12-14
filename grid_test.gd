extends Node

func check(condition: bool, description: String):
	if condition:
		print("OK     - ", description)
	else:
		print("FAILED - ", description)

func test_world_grid():
	var grid = WorldGrid.new(10, 5)   # 10 columns, 5 rows
	
	check(grid.cells.size() == 50, "a 10x5 grid has 50 cells")
	check(grid.get_value(3, 2) == 0, "a new cell is 0")
	
	grid.set_value(3, 2, 7)
	check(grid.get_value(3, 2) == 7, "a written value reads back the same")
	check(grid.get_value(2, 3) == 0, "(2,3) is untouched: column and row are not mixed up")
	check(grid.get_value(4, 2) == 0, "the horizontal neighbor is untouched")
	check(grid.get_value(3, 3) == 0, "the vertical neighbor is untouched")
	
	check(grid.is_inside(9, 4), "the last cell exists")
	check(not grid.is_inside(10, 0), "column 10 does not exist")
	check(not grid.is_inside(0, 5), "row 5 does not exist")
	check(not grid.is_inside(-1, 0), "a negative column does not exist")
	
	var filled_grid = WorldGrid.new(4, 4, 9)
	check(filled_grid.get_value(3, 3) == 9, "the initial value applies to every cell")
	

func test_map_data():
	var data = MapData.new(900, 900, 12345)
	
	check(data.width == 900 and data.height == 900, "the size is stored as a parameter")
	check(data.get_center() == Vector2i(450, 450), "the center of 900x900 is (450, 450)")
	check(data.biome_grid.get_value(0, 0) == MapData.UNASSIGNED_BIOME, "biomes start unassigned")
	check(data.ground_grid.get_value(899, 899) == TileTypes.Ground.NONE, "ground starts empty")
	check(data.wall_grid.get_value(450, 450) == TileTypes.Wall.NONE, "walls start empty")
	
	var small_data = MapData.new(300, 300, 1)
	check(small_data.ground_grid.cells.size() == 90000, "another map size works the same")
	check(small_data.get_center() == Vector2i(150, 150), "the center adapts to the size")


func _ready():
	test_world_grid()
	test_map_data()
