extends Node

@export var world_seed: int = 12345
@export var map_config: MapConfig

@onready var preview: TextureRect = $TextureRect


func _ready() -> void:
	var start_time = Time.get_ticks_msec()
	var generator = MapGenerator.new(world_seed, map_config)
	var data = generator.generate(map_config.map_widht, map_config.map_height)
	
	print("GENERANDO BIOMAS: ", Time.get_ticks_msec() - start_time, " MS")
	
	preview.texture = ImageTexture.create_from_image(build_image(data))


func build_image(data: MapData) -> Image:
	var all_biomes = map_config.get_all_biomes()
	var image = Image.create_empty(data.width, data.height, false, Image.FORMAT_RGB8)
	
	for row in data.height:
		for column in data.width:
			var biome = all_biomes[data.biome_grid.get_value(column, row)]
			image.set_pixel(column, row, biome.debug_color)
	
	for center in data.region_centers:
		image.fill_rect(Rect2i(center - Vector2i(2,2), Vector2i(5,5)), Color.BLACK)
	
	return image







	
