class_name MapConfig
extends Resource

#region - MAPCONFIG VARIABLES
@export_group("Size")
@export var map_widht: int = 900
@export var map_height: int = 900

@export_group("Biomes")
@export var spawn_biome: BiomeData
@export var biomes: Array[BiomeData] = []

@export_group("Biome Layout")
@export var max_placement_attempts: int = 200
@export_range(0.0, 0.5) var edge_margin: float = 0.0
@export_range(0.0, 0.5) var min_region_separation: float = 0.15

@export_group("Border Warp")
@export var border_warp_frequency: float = 0.015
@export_range(0.0, 0.2) var border_warp_amount: float = 0.05
#endregion

#---------------------------------------------------------------------------------------------------

#region - MAPCONFIG FUNCS
func get_all_biomes() -> Array[BiomeData]:
	var all_biomes: Array[BiomeData] = [spawn_biome]
	all_biomes.append_array(biomes)
	return all_biomes
