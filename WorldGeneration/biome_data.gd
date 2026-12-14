class_name BiomeData
extends Resource

@export var biome_name: StringName = ""
@export var debug_color: Color = Color.WHITE

@export_group("Terrain")
@export var ground: TileTypes.Ground = TileTypes.Ground.GRASS
@export var wall_threshold: float = 0.0

@export_group("Placement")
@export var level: int = 1
@export var density: float = 1.0
@export_range(0.0, 1.0) var min_distance: float = 0.0
@export_range(0.0, 1.0) var max_distance: float = 1.0
